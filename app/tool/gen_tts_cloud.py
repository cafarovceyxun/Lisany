#!/usr/bin/env python3
"""Dərs sözləri və cümlələri üçün Google Cloud TTS (ar-XA-Chirp3-HD-Erinome) generatoru.

İstifadə (repo kökündən):
  python3 app/tool/gen_tts_cloud.py            # çatışmayan faylları yaradır
  python3 app/tool/gen_tts_cloud.py --force    # hamısını yenidən yaradır
  python3 app/tool/gen_tts_cloud.py --manifest M --out content/tts_cloud_bN   # yalnız M-dəki mətnlər

Açar `.env` (`GOOGLE_CLOUD_TTS_KEY` və ya `GEMINI_API_KEY`) faylından oxunur.
Çıxış: `content/tts_cloud/<hash>.m4a` (24 kHz mono AAC 64 kbps) — ayrıca qovluq.
"""
from __future__ import annotations

import argparse
import base64
from concurrent.futures import ThreadPoolExecutor, as_completed
import io
import json
import math
import os
import shutil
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
OUT_DIR = REPO_ROOT / "content" / "tts_cloud"

VOICE_NAME = "ar-XA-Chirp3-HD-Erinome"
LANGUAGE_CODE = "ar-XA"
SPEAKING_RATE = 0.90
SAMPLE_RATE = 24000
MIN_PEAK = 2000  # bundan sakit fayl səssiz sayılır
MAX_SILENT_RETRIES = 8


def load_api_key() -> str:
    for env_name in ("GOOGLE_CLOUD_TTS_KEY", "GEMINI_API_KEY"):
        val = os.environ.get(env_name, "").strip()
        if val:
            return val
    env_file = REPO_ROOT / ".env"
    if env_file.exists():
        found: dict[str, str] = {}
        for line in env_file.read_text(encoding="utf-8").splitlines():
            line = line.strip()
            if "=" in line and not line.startswith("#"):
                k, v = line.split("=", 1)
                found[k.strip()] = v.strip().strip('"').strip("'")
        for env_name in ("GOOGLE_CLOUD_TTS_KEY", "GEMINI_API_KEY"):
            if found.get(env_name):
                return found[env_name]
    raise RuntimeError("API açarı tapılmadı (.env faylında GOOGLE_CLOUD_TTS_KEY və ya GEMINI_API_KEY).")


def synth_wav_bytes(key: str, text: str) -> bytes:
    url = f"https://texttospeech.googleapis.com/v1/text:synthesize?key={key}"
    payload = {
        "input": {"text": text},
        "voice": {"languageCode": LANGUAGE_CODE, "name": VOICE_NAME},
        "audioConfig": {
            "audioEncoding": "LINEAR16",
            "sampleRateHertz": SAMPLE_RATE,
            "speakingRate": SPEAKING_RATE,
        },
    }
    raw_body = json.dumps(payload).encode("utf-8")

    for attempt in range(8):
        req = urllib.request.Request(
            url,
            data=raw_body,
            headers={"Content-Type": "application/json"},
            method="POST",
        )
        try:
            with urllib.request.urlopen(req, timeout=60) as resp:
                data = json.loads(resp.read().decode("utf-8"))
            return base64.b64decode(data["audioContent"])
        except urllib.error.HTTPError as e:
            body = e.read().decode("utf-8", errors="replace")
            if e.code in (429, 500, 502, 503, 504) and attempt < 7:
                wait_s = min(30, 2 * (attempt + 1))
                print(f"  [HTTP {e.code}] {wait_s}s gözlənir...", flush=True)
                time.sleep(wait_s)
                continue
            raise RuntimeError(f"HTTP {e.code}: {body[:350]}")
        except (urllib.error.URLError, TimeoutError) as e:
            if isinstance(getattr(e, "reason", None), socket.gaierror):
                raise
            if attempt < 7:
                time.sleep(2 * (attempt + 1))
                continue
            raise
    raise RuntimeError("TTS sorğusu bütün cəhdlərdə uğursuz oldu.")


def trim_and_fade(wav_bytes: bytes, rms_thresh: float = 200.0) -> tuple[int, list[int]]:
    with wave.open(io.BytesIO(wav_bytes), "rb") as w:
        sr = w.getframerate()
        n = w.getnframes()
        samples = list(struct.unpack(f"<{n}h", w.readframes(n)))

    win = int(0.01 * sr)
    if len(samples) <= win:
        return sr, samples

    first_i = 0
    for i in range(0, len(samples) - win, win):
        seg = samples[i:i + win]
        if math.sqrt(sum(x * x for x in seg) / win) >= rms_thresh:
            first_i = max(0, i - int(0.03 * sr))
            break

    last_i = len(samples)
    for i in range(len(samples) - win, -1, -win):
        seg = samples[i:i + win]
        if math.sqrt(sum(x * x for x in seg) / win) >= rms_thresh:
            last_i = min(len(samples), i + win + int(0.04 * sr))
            break

    out = samples[first_i:last_i] or samples

    fi = min(int(0.010 * sr), len(out))
    for k in range(fi):
        out[k] = int(out[k] * 0.5 * (1.0 - math.cos(math.pi * k / max(fi, 1))))
    fo = min(int(0.015 * sr), len(out))
    for k in range(fo):
        idx = len(out) - 1 - k
        out[idx] = int(out[idx] * 0.5 * (1.0 - math.cos(math.pi * k / max(fo, 1))))

    return sr, [0] * int(0.025 * sr) + out + [0] * int(0.060 * sr)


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


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--manifest", type=Path, default=MANIFEST_PATH, help="Mənbə manifest.json")
    ap.add_argument("--out", type=Path, default=OUT_DIR, help="Çıxış qovluğu")
    ap.add_argument("--force", action="store_true", help="Hamısını yenidən yarat")
    ap.add_argument("--workers", type=int, default=5, help="Paralel işçi sayı")
    args = ap.parse_args()

    key = load_api_key()
    manifest_path: Path = args.manifest
    out_dir: Path = args.out
    manifest: dict[str, str] = json.loads(manifest_path.read_text(encoding="utf-8"))
    out_dir.mkdir(parents=True, exist_ok=True)
    if manifest_path.resolve() != (out_dir / "manifest.json").resolve():
        shutil.copy2(manifest_path, out_dir / "manifest.json")

    todo = [
        (fname, text)
        for fname, text in manifest.items()
        if args.force or not (out_dir / fname).exists() or (out_dir / fname).stat().st_size < 500
    ]
    total = len(manifest)
    already = total - len(todo)
    print(f"Səs: {VOICE_NAME} | Cəmi: {total} | Hazır: {already} | Qalan: {len(todo)}", flush=True)
    if not todo:
        print("Hamısı hazırdır!", flush=True)
        return 0

    lock = threading.Lock()
    done_count = already
    failed: list[tuple[str, str, str]] = []

    with tempfile.TemporaryDirectory() as td:
        tmp_dir = Path(td)

        def run_one(item: tuple[str, str]) -> None:
            nonlocal done_count
            fname, text = item
            # Chirp3 qısa sözə (məs. فِي) bəzən demək olar səssiz fayl qaytarır
            # (pik ~125, normalda 10 000+) — belə cavabı təkrar istə.
            for _ in range(MAX_SILENT_RETRIES):
                wav_bytes = synth_wav_bytes(key, text)
                sr, samples = trim_and_fade(wav_bytes)
                if max((abs(x) for x in samples), default=0) >= MIN_PEAK:
                    break
            else:
                raise RuntimeError(f"{MAX_SILENT_RETRIES} cəhddə də səssiz cavab gəldi")
            write_m4a(samples, sr, out_dir / fname, tmp_dir)
            with lock:
                done_count += 1
                if done_count % 25 == 0 or done_count == total:
                    print(f"  [{done_count}/{total}] {fname} ({len(samples)/sr:.2f}s): {text}", flush=True)

        with ThreadPoolExecutor(max_workers=args.workers) as ex:
            fut_map = {ex.submit(run_one, item): item for item in todo}
            for fut in as_completed(fut_map):
                item = fut_map[fut]
                try:
                    fut.result()
                except Exception as e:
                    if isinstance(getattr(e, "reason", None), socket.gaierror):
                        raise
                    failed.append((item[0], item[1], str(e)))
                    print(f"  XƏTA {item[0]} ({item[1]}): {e}", flush=True)

    print(f"\nTAMAMLANDI: {done_count}/{total} fayl | Xəta: {len(failed)} | Qovluq: {out_dir}", flush=True)
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
