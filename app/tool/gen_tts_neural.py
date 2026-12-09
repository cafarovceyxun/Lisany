#!/usr/bin/env python3
"""Dərs cümlələri üçün neyron ərəb səsi (ar-SA HamedNeural / ZariyahNeural).

Microsoft neyron səsləri ərəbcə cümlə sonunda vəqf (sükun) etdiyi üçün son
hərəkəni/tənvini udur (بَيْتٌ → beyt, ذَلِكَ → zəlik). Bu skript son hərəkəli
sözlərin ardına izhar hərfli köməkçi söz ("هُنَا") əlavə edib WordBoundary vaxt
damğası ilə dəqiq kəsir — nəticədə bütün son hərəkələr və tənvinlər tam oxunur.

İşlətmə:
  python3 tool/gen_tts_neural.py
"""
import asyncio
import json
import math
import re
import struct
import subprocess
import tempfile
import wave
from pathlib import Path

import edge_tts

ROOT = Path(__file__).resolve().parent.parent
TTS_DIR = ROOT / "assets" / "audio" / "tts"
MANIFEST = json.loads((TTS_DIR / "manifest.json").read_text(encoding="utf-8"))

# course.dart-dakı qadın ('f') nümunələri.
FEMALE_TEXTS = {
    "هَذَا بَحْرٌ.",
    "هَذَا نَجْمٌ.",
    "هَذَا رَجُلٌ.",
    "نَعَمْ، هَذَا وَلَدٌ.",
    "لَا، هَذَا قَلَمٌ.",
    "هَذَا حَجَرٌ.",
    "ذَلِكَ نَهَرٌ.",
    "لَا، ذَلِكَ حِمَارٌ.",
    "نَعَمْ، هَذَا بَابٌ.",
    "ذَلِكَ رَجُلٌ، وَهَذَا مَسْجِدٌ.",
}

# Son hərəkə/tənvin (fəthə, zəmmə, kəsrə, tənvinlər).
_FINAL_VOWEL_RE = re.compile(r"[\u064b-\u0650]$")
_TRAILING_PUNCT_RE = re.compile(r"([.؟!]+)$")
_DUMMY = "هُنَا"


def _prepare_speech(text: str) -> tuple[str, bool]:
    """Köməkçi söz lazımdırsa (speech_text, True) qaytarır."""
    # Mətnin ortasındakı fasilə vergülü tənvinin udulmasına səbəb olmasın.
    clean = text.replace("رَجُلٌ،", "رَجُلٌ")
    m = _TRAILING_PUNCT_RE.search(clean)
    punct = m.group(1) if m else ""
    body = clean[: m.start()] if m else clean
    if _FINAL_VOWEL_RE.search(body):
        return f"{body} {_DUMMY}{punct}", True
    return clean, False


def _slice_wav(wav_in: Path, wav_out: Path, cut_sec: float) -> None:
    with wave.open(str(wav_in), "rb") as r:
        sr = r.getframerate()
        n = min(r.getnframes(), max(1, int(cut_sec * sr)))
        raw = r.readframes(n)
    samples = list(struct.unpack(f"<{n}h", raw))
    fade = min(int(0.018 * sr), len(samples))
    for i in range(len(samples) - fade, len(samples)):
        t = (len(samples) - 1 - i) / max(fade, 1)
        samples[i] = int(samples[i] * (0.5 - 0.5 * math.cos(math.pi * t)))
    # Sonda 50ms sakitlik (kəskin bitməsin).
    samples.extend([0] * int(0.05 * sr))
    with wave.open(str(wav_out), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(sr)
        w.writeframes(struct.pack(f"<{len(samples)}h", *samples))


async def _gen_one(fname: str, text: str, tmp: Path) -> None:
    voice = "ar-SA-ZariyahNeural" if text in FEMALE_TEXTS else "ar-SA-HamedNeural"
    speech, has_dummy = _prepare_speech(text)
    mp3 = tmp / f"{fname}.mp3"
    out = TTS_DIR / fname

    comm = edge_tts.Communicate(
        speech, voice=voice, rate="-8%", boundary="WordBoundary"
    )
    bounds: list[tuple[str, float, float]] = []
    with open(mp3, "wb") as f:
        async for chunk in comm.stream():
            if chunk["type"] == "audio":
                f.write(chunk["data"])
            elif chunk["type"] == "WordBoundary":
                bounds.append(
                    (chunk["text"], chunk["offset"] / 1e7, chunk["duration"] / 1e7)
                )

    if has_dummy and len(bounds) >= 2:
        prev_end = bounds[-2][1] + bounds[-2][2]
        dummy_start = bounds[-1][1]
        cut_sec = min(prev_end + 0.008, max(prev_end - 0.005, dummy_start - 0.006))
        wav_raw = tmp / f"{fname}_raw.wav"
        wav_cut = tmp / f"{fname}_cut.wav"
        subprocess.run(
            ["afconvert", "-f", "WAVE", "-d", "LEI16@24000", "-c", "1", str(mp3), str(wav_raw)],
            check=True,
        )
        _slice_wav(wav_raw, wav_cut, cut_sec)
        src = wav_cut
    else:
        src = mp3

    subprocess.run(
        ["afconvert", "-f", "m4af", "-d", "aac", "-b", "64000", str(src), str(out)],
        check=True,
    )
    tag = "cut" if has_dummy else "raw"
    print(f"OK {fname} ({voice.split('-')[-1]}, {tag}): {text} [{out.stat().st_size}B]")


async def main() -> None:
    sem = asyncio.Semaphore(4)
    with tempfile.TemporaryDirectory() as d:
        tmp = Path(d)

        async def bounded(k: str, v: str) -> None:
            async with sem:
                await _gen_one(k, v, tmp)

        await asyncio.gather(*(bounded(k, v) for k, v in MANIFEST.items()))
    print(f"Hazır: {len(MANIFEST)} fayl")


if __name__ == "__main__":
    asyncio.run(main())
