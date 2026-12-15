#!/usr/bin/env python3
"""Dərs sözləri və cümlələri üçün Gemini 3.8 Flash TTS (ar-001-tutor-1) generatoru.

İstifadə (repo kökündən):
  python3 app/tool/gen_tts_gemini.py              # qalan faylları yaradır (resumable)
  python3 app/tool/gen_tts_gemini.py --force      # hamısını sıfırdan yenidən yaradır
  python3 app/tool/gen_tts_gemini.py --single     # batch olmadan 1-1 yaradır (Paid Tier üçün)
  python3 app/tool/gen_tts_gemini.py --batch      # Batch API (kurs belə yaradılıb, 2026-12-15)
  python3 app/tool/gen_tts_gemini.py --batch --strict --only names.txt   # seçilmiş faylları sərt üslubla

Tier 1-də interaktiv limit gündə 100 sorğudur; `--batch` ona daxil deyil.

Açar `.env` (və ya mühitdəki `GEMINI_API_KEY`) faylından oxunur; heç vaxt çap edilmir.
Çıxış: `content/tts_gemini/<hash>.m4a` (24 kHz mono AAC 64 kbps) — ayrıca qovluq.
"""
from __future__ import annotations

import argparse
import base64
from concurrent.futures import ThreadPoolExecutor, as_completed
import json
import math
import re
import socket
import struct
import subprocess
import sys
import tempfile
import threading
import time
import urllib.error
import urllib.request
import wave
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent.parent
MANIFEST_PATH = REPO_ROOT / "app" / "assets" / "audio" / "tts" / "manifest.json"
OUT_DIR = REPO_ROOT / "content" / "tts_gemini"
PROGRESS_PATH = OUT_DIR / "progress.json"

MODEL = "gemini-3.8-flash-tts"
VOICE = "ar-001-tutor-1"
SAMPLE_RATE = 24000

STYLE = (
    "Slow, calm, crystal-clear Classical Arabic (Fusha) language teacher for beginners. "
    "Pronounce every single diacritic, short vowel ending (harakat), and tanwin fully "
    "and clearly without pausing-omission (waqf). "
    "Leave a very clear, long silence at every <long pause> marker."
)

STYLE_SINGLE = (
    "Slow, calm, crystal-clear Classical Arabic (Fusha) language teacher for beginners. "
    "Pronounce every single diacritic, short vowel ending (harakat), and tanwin fully "
    "and clearly without pausing-omission (waqf)."
)

# Uzun cümlələrdə model son sözü vəqflə bitirirdi (~16%) — təkrar sorğu bu üslubla (`--strict`).
STYLE_STRICT = (
    "Calm, clear Classical Arabic (Fusha) language teacher for beginners, at a slightly slow but natural, "
    "fluent pace, words joined naturally (wasl; hamzat al-wasl inside the sentence is silent). Pronounce every "
    "case ending and tanwin exactly as written. MOST IMPORTANT: the very last word must also be read with its "
    "full written final vowel, exactly as if the sentence continued — never stop on a sukun (no waqf). For "
    "example النَّاسِ ends \"-nāsi\", الْعَرَبِيَّةِ ends \"-iyyati\", مِنْكَ ends \"-ka\"."
)

BATCH_CHUNK = 500

# Arabic base letters (excluding harakat/diacritics and punctuation) for duration sanity check.
_BASE_LETTER_RE = re.compile(r"[\u0621-\u064A\u0671]")
_TRAILING_PUNCT_RE = re.compile(r"[.؟!]+$")


class DailyQuotaError(RuntimeError):
    """Raised when the Free Tier daily request quota (RPD) is exhausted."""


def load_api_key() -> str:
    import os
    env_key = os.environ.get("GEMINI_API_KEY", "").strip()
    if env_key:
        return env_key
    for candidate in [
        REPO_ROOT / ".env",
        Path.home() / ".anamuslim-gemini.env",
    ]:
        if candidate.exists():
            for line in candidate.read_text(encoding="utf-8").splitlines():
                line = line.strip()
                if line.startswith("GEMINI_API_KEY="):
                    val = line.split("=", 1)[1].strip().strip('"').strip("'")
                    if val:
                        return val
    raise RuntimeError("GEMINI_API_KEY tapılmadı (.env və ya GEMINI_API_KEY env var).")


def call_tts_api(key: str, text: str, style: str, rate_delay: float) -> bytes:
    payload = {
        "model": MODEL,
        "input": [{
            "type": "user_input",
            "content": [{
                "type": "text",
                "text": text,
                "annotations": [{
                    "type": "speech_metadata",
                    "style": style,
                }],
            }],
        }],
        "response_format": {"type": "audio"},
        "generation_config": {
            "speech_config": [{"voice": VOICE}],
        },
    }
    raw_body = json.dumps(payload).encode("utf-8")

    for attempt in range(12):
        req = urllib.request.Request(
            "https://generativelanguage.googleapis.com/v1beta/interactions",
            data=raw_body,
            headers={
                "x-goog-api-key": key,
                "Content-Type": "application/json",
            },
            method="POST",
        )
        try:
            with urllib.request.urlopen(req, timeout=120) as resp:
                data = json.loads(resp.read().decode("utf-8"))
            break
        except urllib.error.HTTPError as e:
            body = e.read().decode("utf-8", errors="replace")
            if e.code == 429:
                low = body.lower()
                if "per day" in low or "daily" in low:
                    raise DailyQuotaError(body[:300])
                m = re.search(r"retry in\s+(\d+)", low)
                wait_s = max(int(m.group(1)) + 2, 10) if m else 15
                msg = ""
                try:
                    msg = json.loads(body).get("error", {}).get("message", "")[:140]
                except Exception:
                    msg = body[:120]
                print(f"  [429] {msg} -> {wait_s}s gözlənir ({attempt+1}/12)...", flush=True)
                time.sleep(wait_s)
                continue
            if e.code in (500, 502, 503, 504) and attempt < 5:
                wait_s = 5 * (attempt + 1)
                print(f"  [HTTP {e.code}] {wait_s}s sonra təkrarlanır...", flush=True)
                time.sleep(wait_s)
                continue
            raise RuntimeError(f"HTTP {e.code}: {body[:400]}")
        except (urllib.error.URLError, TimeoutError) as e:
            if isinstance(getattr(e, "reason", None), socket.gaierror):
                raise
            if attempt < 5:
                wait_s = 5 * (attempt + 1)
                print(f"  [NET] {e} — {wait_s}s sonra təkrarlanır...", flush=True)
                time.sleep(wait_s)
                continue
            raise
    else:
        raise RuntimeError("API çağırışı bütün cəhdlərdə uğursuz oldu.")

    audio_b64 = None
    for step in data.get("steps", []):
        if step.get("type") == "model_output":
            for part in step.get("content", []):
                if part.get("type") == "audio" and part.get("data"):
                    audio_b64 = part["data"]
    if not audio_b64:
        for out in data.get("outputs", []):
            if out.get("type") == "audio" and out.get("data"):
                audio_b64 = out["data"]
    if not audio_b64:
        raise RuntimeError(f"Cavabda audio yoxdur: keys={list(data.keys())}")

    if rate_delay > 0:
        time.sleep(rate_delay)

    return base64.b64decode(audio_b64)


def wav_bytes_to_samples(wav_bytes: bytes) -> tuple[int, list[int]]:
    import io
    with wave.open(io.BytesIO(wav_bytes), "rb") as w:
        sr = w.getframerate()
        ch = w.getnchannels()
        sw = w.getsampwidth()
        if ch != 1 or sw != 2:
            raise RuntimeError(f"Gözlənilməz WAV formatı: ch={ch}, sw={sw}, sr={sr}")
        n = w.getnframes()
        samples = list(struct.unpack(f"<{n}h", w.readframes(n)))
    return sr, samples


def trim_and_fade(samples: list[int], sr: int, rms_thresh: float = 220.0) -> list[int]:
    win = int(0.01 * sr)
    n = len(samples)
    if n <= win:
        return samples

    first_i = 0
    for i in range(0, n - win, win):
        seg = samples[i:i + win]
        if math.sqrt(sum(x * x for x in seg) / win) >= rms_thresh:
            first_i = max(0, i - int(0.03 * sr))
            break

    last_i = n
    for i in range(n - win, -1, -win):
        seg = samples[i:i + win]
        if math.sqrt(sum(x * x for x in seg) / win) >= rms_thresh:
            last_i = min(n, i + win + int(0.04 * sr))
            break

    out = samples[first_i:last_i]
    if not out:
        return samples

    # 10ms cosine fade-in and 15ms cosine fade-out
    fi = min(int(0.010 * sr), len(out))
    for k in range(fi):
        out[k] = int(out[k] * 0.5 * (1.0 - math.cos(math.pi * k / max(fi, 1))))
    fo = min(int(0.015 * sr), len(out))
    for k in range(fo):
        idx = len(out) - 1 - k
        out[idx] = int(out[idx] * 0.5 * (1.0 - math.cos(math.pi * k / max(fo, 1))))

    # Small clean padding: 25ms start, 60ms end
    return [0] * int(0.025 * sr) + out + [0] * int(0.060 * sr)


def write_m4a(samples: list[int], sr: int, out_path: Path, tmp_dir: Path) -> None:
    wav_path = tmp_dir / f"{out_path.stem}.wav"
    with wave.open(str(wav_path), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(sr)
        w.writeframes(struct.pack(f"<{len(samples)}h", *samples))

    tmp_m4a = tmp_dir / f"{out_path.stem}.m4a"
    subprocess.run(
        ["afconvert", "-f", "m4af", "-d", "aac", "-b", "64000", str(wav_path), str(tmp_m4a)],
        check=True,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.PIPE,
    )
    wav_path.unlink(missing_ok=True)
    tmp_m4a.replace(out_path)


def split_batch_samples(
    samples: list[int],
    sr: int,
    items: list[tuple[str, str]],
    min_margin: float = 0.25,
) -> list[list[int]] | None:
    """Strictly split a multi-item WAV into len(items) slices using top N-1 silence gaps.

    Returns None if the gap margin or segment durations are not 100% unambiguous.
    """
    n_items = len(items)
    if n_items == 1:
        return [trim_and_fade(samples, sr)]

    win = int(0.02 * sr)
    rms = [
        (i / sr, math.sqrt(sum(x * x for x in samples[i:i + win]) / win))
        for i in range(0, len(samples) - win, win)
    ]
    active = [idx for idx, (_, r) in enumerate(rms) if r >= 250.0]
    if not active:
        return None
    lo, hi = active[0], active[-1]

    gaps: list[tuple[float, float, float]] = []
    in_q = False
    qs = 0.0
    for idx in range(lo, hi + 1):
        t, r = rms[idx]
        if r < 250.0 and not in_q:
            in_q = True
            qs = t
        elif r >= 250.0 and in_q:
            in_q = False
            if t - qs >= 0.14:
                gaps.append((qs, t, t - qs))

    need = n_items - 1
    if len(gaps) < need:
        return None

    by_dur = sorted(gaps, key=lambda g: g[2], reverse=True)
    min_boundary = by_dur[need - 1][2]
    max_internal = by_dur[need][2] if len(by_dur) > need else 0.0

    if min_boundary < 0.72:
        return None
    if min_boundary < max_internal + min_margin:
        return None

    # Sort chosen N-1 boundary gaps chronologically and cut at their midpoints.
    chosen = sorted(by_dur[:need], key=lambda g: g[0])
    cut_times = [0.0] + [(g[0] + g[1]) / 2.0 for g in chosen] + [len(samples) / sr]

    slices: list[list[int]] = []
    for i, (_, text) in enumerate(items):
        s_idx = int(cut_times[i] * sr)
        e_idx = int(cut_times[i + 1] * sr)
        seg = trim_and_fade(samples[s_idx:e_idx], sr)
        dur = len(seg) / sr
        letters = max(2, len(_BASE_LETTER_RE.findall(text)))
        # Sanity bounds: reject tiny fragments or merged multi-sentences
        min_dur = max(0.40, letters * 0.045)
        max_dur = max(3.2, letters * 0.55 + 1.8)
        if dur < min_dur or dur > max_dur:
            return None
        slices.append(seg)

    return slices


def load_progress() -> dict:
    if PROGRESS_PATH.exists():
        return json.loads(PROGRESS_PATH.read_text(encoding="utf-8"))
    return {"model": MODEL, "voice": VOICE, "done": {}}


def save_progress(prog: dict) -> None:
    PROGRESS_PATH.parent.mkdir(parents=True, exist_ok=True)
    PROGRESS_PATH.write_text(
        json.dumps(prog, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )


def classify_items(items: list[tuple[str, str]]) -> tuple[list, list, list]:
    words, simple, complex_ = [], [], []
    for fname, text in items:
        s = text.strip()
        body = _TRAILING_PUNCT_RE.sub("", s)
        if " " not in s:
            words.append((fname, s))
        elif any(ch in body for ch in ("،", "؟", ".", "!")):
            complex_.append((fname, s))
        else:
            simple.append((fname, s))
    return words, simple, complex_


def process_group(
    key: str,
    group: list[tuple[str, str]],
    prog: dict,
    tmp_dir: Path,
    rate_delay: float,
    min_margin: float,
    depth: int = 0,
) -> int:
    """Recursively process a batch; splits cleanly or halves on ambiguity."""
    if not group:
        return 0

    if len(group) == 1:
        fname, text = group[0]
        wav_bytes = call_tts_api(key, text, STYLE_SINGLE, rate_delay)
        sr, samples = wav_bytes_to_samples(wav_bytes)
        seg = trim_and_fade(samples, sr)
        write_m4a(seg, sr, OUT_DIR / fname, tmp_dir)
        prog["done"][fname] = text
        save_progress(prog)
        print(f"  OK [1/1] {fname} ({len(seg)/sr:.2f}s): {text}", flush=True)
        return 1

    sep = " <long pause> <long pause> <long pause> "
    joined = sep.join(text for _, text in group)
    wav_bytes = call_tts_api(key, joined, STYLE, rate_delay)
    sr, samples = wav_bytes_to_samples(wav_bytes)
    slices = split_batch_samples(samples, sr, group, min_margin=min_margin)

    if slices is not None:
        for (fname, text), seg in zip(group, slices):
            write_m4a(seg, sr, OUT_DIR / fname, tmp_dir)
            prog["done"][fname] = text
        save_progress(prog)
        durs = ", ".join(f"{len(s)/sr:.1f}s" for s in slices)
        print(
            f"  OK [batch {len(group)}] total={len(prog['done'])} | durs=[{durs}]",
            flush=True,
        )
        return len(group)

    # Ambiguous split — halve and retry safely (down to 1-by-1).
    print(
        f"  SPLIT-RETRY batch of {len(group)} (depth={depth}) -> splitting in half...",
        flush=True,
    )
    if len(group) <= 3:
        done = 0
        for item in group:
            done += process_group(key, [item], prog, tmp_dir, rate_delay, min_margin, depth + 1)
        return done
    mid = len(group) // 2
    d1 = process_group(key, group[:mid], prog, tmp_dir, rate_delay, min_margin, depth + 1)
    d2 = process_group(key, group[mid:], prog, tmp_dir, rate_delay, min_margin, depth + 1)
    return d1 + d2


def chunked(lst: list, size: int) -> list[list]:
    return [lst[i:i + size] for i in range(0, len(lst), size)]


def _api(key: str, path: str, body: dict | None = None, timeout: int = 300) -> bytes:
    req = urllib.request.Request(
        f"https://generativelanguage.googleapis.com/{path}",
        data=json.dumps(body).encode("utf-8") if body is not None else None,
        headers={"x-goog-api-key": key, "Content-Type": "application/json"},
    )
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        return resp.read()


def run_batch(key: str, todo: list[tuple[str, str]], prog: dict, tmp_dir: Path, style: str) -> list[str]:
    """Batch API: gündəlik sorğu limiti yoxdur, qiyməti yarıdır.

    Interactions API-də batch yoxdur, ona görə generateContent formatıdır: üslub `speechMetadata.style`-dadır
    (`systemInstruction` rədd olunur, üslubsuz isə model cümlələrin ~30%-ni vəqflə bitirir və iki dəfə tez danışır).
    Uğursuz faylların adlarını qaytarır.
    """
    failed: list[str] = []
    for n, grp in enumerate(chunked(todo, BATCH_CHUNK), 1):
        reqs = [{
            "request": {
                "contents": [{"parts": [{"text": text, "speechMetadata": {"style": style}}]}],
                "generationConfig": {
                    "responseModalities": ["AUDIO"],
                    "speechConfig": {"voiceConfig": {"prebuiltVoiceConfig": {"voiceName": VOICE}}},
                },
            },
            "metadata": {"key": fname},
        } for fname, text in grp]
        body = {"batch": {"display_name": f"lisany-tts-{n}",
                          "input_config": {"requests": {"requests": reqs}}}}
        name = json.loads(_api(key, f"v1beta/models/{MODEL}:batchGenerateContent", body))["name"]
        print(f"Batch {n}: {name} ({len(grp)} fayl) — gözlənilir...", flush=True)
        while True:
            d = json.loads(_api(key, f"v1beta/{name}", timeout=60))
            if d.get("done"):
                break
            time.sleep(30)
        resp = d.get("response", {})
        lines = resp.get("inlinedResponses", {}).get("inlinedResponses")
        if lines is None and resp.get("responsesFile"):
            raw = _api(key, f"download/v1beta/{resp['responsesFile']}:download?alt=media", timeout=1800)
            lines = [json.loads(x) for x in raw.decode("utf-8").splitlines() if x.strip()]
        texts = dict(grp)
        got = set()
        for it in lines or []:
            fname = (it.get("metadata") or {}).get("key") or it.get("key")
            try:
                p = it["response"]["candidates"][0]["content"]["parts"][0]["inlineData"]
                sr, samples = wav_bytes_to_samples(base64.b64decode(p["data"]))
                if max((abs(x) for x in samples), default=0) < 2000:
                    raise RuntimeError("demək olar səssiz")
                write_m4a(trim_and_fade(samples, sr), sr, OUT_DIR / fname, tmp_dir)
                prog["done"][fname] = texts[fname]
                got.add(fname)
            except Exception as e:  # noqa: BLE001 — bir faylın xətası qalanını saxlamasın
                print(f"  XƏTA {fname}: {e!r}"[:200], flush=True)
        save_progress(prog)
        failed += [f for f in texts if f not in got]
        print(f"  hazır: {len(got)}/{len(grp)} | cəmi {len(prog['done'])}", flush=True)
    return failed


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--force", action="store_true", help="Hamısını yenidən yarat")
    ap.add_argument("--single", action="store_true", help="Batch olmadan 1-1 yarat")
    ap.add_argument("--workers", type=int, default=1, help="--single üçün paralel işçi sayı")
    ap.add_argument("--delay", type=float, default=20.5, help="Sorğular arası fasilə (san)")
    ap.add_argument("--batch", action="store_true",
                    help="Batch API ilə yarat (gündəlik limitsiz, yarı qiymət) — kurs belə yaradılıb")
    ap.add_argument("--strict", action="store_true", help="--batch-da STYLE_STRICT (vəqfə qarşı sərt üslub)")
    ap.add_argument("--only", type=Path, help="Yalnız bu fayldakı adları (sətir-sətir) yenidən yarat")
    args = ap.parse_args()

    key = load_api_key()
    manifest: dict[str, str] = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    prog = {"model": MODEL, "voice": VOICE, "done": {}} if args.force else load_progress()
    if prog.get("voice") != VOICE or prog.get("model") != MODEL:
        prog = {"model": MODEL, "voice": VOICE, "done": {}}

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    todo = [
        (fname, text)
        for fname, text in manifest.items()
        if prog["done"].get(fname) != text or not (OUT_DIR / fname).exists()
    ]
    if args.only:
        only = {x.strip() for x in args.only.read_text(encoding="utf-8").split() if x.strip()}
        todo = [(f, t) for f, t in manifest.items() if f in only]
    print(
        f"Kurs: {len(manifest)} fayl | Hazır ({VOICE}): {len(manifest) - len(todo)} | Qalan: {len(todo)}",
        flush=True,
    )
    if not todo:
        print("Hamısı hazırdır!", flush=True)
        return 0

    with tempfile.TemporaryDirectory() as td:
        tmp_dir = Path(td)
        try:
            if args.batch:
                failed = run_batch(key, todo, prog, tmp_dir, STYLE_STRICT if args.strict else STYLE_SINGLE)
                if failed:
                    print(f"\nUğursuz {len(failed)} fayl — eyni əmri təkrarla: {' '.join(failed[:20])}", flush=True)
                    return 1
            elif args.single:
                if args.workers <= 1:
                    for item in todo:
                        process_group(key, [item], prog, tmp_dir, args.delay, min_margin=0.25)
                else:
                    lock = threading.Lock()
                    total_n = len(manifest)

                    def run_one(item: tuple[str, str]) -> None:
                        fname, text = item
                        wav_bytes = call_tts_api(key, text, STYLE_SINGLE, args.delay)
                        sr, samples = wav_bytes_to_samples(wav_bytes)
                        seg = trim_and_fade(samples, sr)
                        write_m4a(seg, sr, OUT_DIR / fname, tmp_dir)
                        with lock:
                            prog["done"][fname] = text
                            save_progress(prog)
                            done_n = len(prog["done"])
                            print(
                                f"  OK [{done_n}/{total_n}] {fname} ({len(seg)/sr:.2f}s): {text}",
                                flush=True,
                            )

                    with ThreadPoolExecutor(max_workers=args.workers) as ex:
                        futs = [ex.submit(run_one, item) for item in todo]
                        for fut in as_completed(futs):
                            fut.result()
            else:
                words, simple, complex_ = classify_items(todo)
                print(
                    f"Plan: {len(words)} tək söz (batch=16), "
                    f"{len(simple)} sadə cümlə (batch=12), "
                    f"{len(complex_)} mürəkkəb cümlə (batch=5)",
                    flush=True,
                )
                for grp in chunked(words, 16):
                    process_group(key, grp, prog, tmp_dir, args.delay, min_margin=0.25)
                for grp in chunked(simple, 12):
                    process_group(key, grp, prog, tmp_dir, args.delay, min_margin=0.25)
                for grp in chunked(complex_, 5):
                    process_group(key, grp, prog, tmp_dir, args.delay, min_margin=0.32)
        except DailyQuotaError as e:
            print(f"\n[GÜNLÜK LİMİT] Free Tier RPD bitdi: {e}", flush=True)
            print(
                f"Saxlanıldı: {len(prog['done'])}/{len(manifest)} fayl hazırdır. "
                "Sabah və ya Paid Tier-ə keçib eyni əmri təkrar işlədə bilərsiniz.",
                flush=True,
            )
            return 2

    print(f"\nTAMAMLANDI: {len(prog['done'])}/{len(manifest)} fayl ({VOICE})!", flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
