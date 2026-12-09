#!/usr/bin/env python3
"""Quran səslərini content/audio/-ya endirir (davam etdirilə bilər).

  ayah: EveryAyah — Abdullah Basfar 64kbps   → audio/ayah/basfar/SSSAAA.mp3   (6236)
  wbw:  Quran.com CDN — söz-söz              → audio/wbw/SSS/SSS_AAA_WWW.mp3  (77 429)

Söz mövqeləri content/raw/wbw_az.json.gz-dən götürülür (Quran.com nömrələməsi,
ayə sonu işarəsi xaric). Artıq endirilmiş fayllar ötürülür.

  python3 -I content/tools/fetch_audio.py [ayah|wbw|all] [--only S:A,S:A]
"""

import gzip
import json
import sys
import time
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
AUDIO = ROOT / "content" / "audio"
WORKERS = 8
UA = "Mozilla/5.0 (Arabic-learning app content fetch)"


def jobs(kind, only):
    verses = json.load(gzip.open(ROOT / "content" / "raw" / "wbw_az.json.gz"))["verses"]
    for key in sorted(verses, key=lambda k: (int(k[:-3]), int(k[-3:]))):
        s, a = int(key[:-3]), int(key[-3:])
        if only and (s, a) not in only:
            continue
        if kind in ("ayah", "all"):
            name = f"{s:03d}{a:03d}.mp3"
            yield (f"https://everyayah.com/data/Abdullah_Basfar_64kbps/{name}",
                   AUDIO / "ayah" / "basfar" / name)
        if kind in ("wbw", "all"):
            entry = verses[key]
            n = sum(1 for k in entry if entry[k][1])
            for w in range(1, n + 1):
                name = f"{s:03d}_{a:03d}_{w:03d}.mp3"
                yield (f"https://audio.qurancdn.com/wbw/{name}",
                       AUDIO / "wbw" / f"{s:03d}" / name)


def fetch(job):
    url, dest = job
    if dest.exists() and dest.stat().st_size > 0:
        return "skip", 0
    dest.parent.mkdir(parents=True, exist_ok=True)
    for attempt in range(4):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": UA})
            with urllib.request.urlopen(req, timeout=30) as r:
                data = r.read()
            is_mp3 = data[:3] == b"ID3" or (len(data) > 1 and data[0] == 0xFF and data[1] & 0xE0 == 0xE0)
            if not is_mp3:
                return f"notmp3 {url}", 0
            tmp = dest.with_suffix(".part")
            tmp.write_bytes(data)
            tmp.rename(dest)
            return "ok", len(data)
        except urllib.error.HTTPError as e:
            if e.code == 404:
                return f"404 {url}", 0
            time.sleep(2 ** attempt)
        except Exception:
            time.sleep(2 ** attempt)
    return f"fail {url}", 0


def main():
    kind = sys.argv[1] if len(sys.argv) > 1 else "all"
    only = set()
    if "--only" in sys.argv:
        for p in sys.argv[sys.argv.index("--only") + 1].split(","):
            s, a = p.split(":")
            only.add((int(s), int(a)))
    todo = list(jobs(kind, only))
    print(f"{kind}: {len(todo)} fayl", flush=True)
    done = got = 0
    errors = []
    t0 = time.time()
    with ThreadPoolExecutor(WORKERS) as ex:
        for status, size in ex.map(fetch, todo):
            done += 1
            got += size
            if status not in ("ok", "skip"):
                errors.append(status)
            if done % 1000 == 0 or done == len(todo):
                print(f"{done}/{len(todo)}  {got / 1e6:.0f} MB  {time.time() - t0:.0f}s  xəta: {len(errors)}",
                      flush=True)
    (AUDIO / f"errors_{kind}.txt").write_text("\n".join(errors))
    print(f"bitdi: xəta {len(errors)} (audio/errors_{kind}.txt)")


if __name__ == "__main__":
    main()
