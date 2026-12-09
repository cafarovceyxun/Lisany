#!/usr/bin/env python3
"""Yerli saxta yeniləmə serveri — backend olmadan telefonda uçdan-uca sınaq üçün.

Supabase-in app-ın işlətdiyi üç ünvanını təqlid edir:
  GET /rest/v1/lisany_releases          → dərc olunmuş buraxılış(lar)
  GET /rest/v1/lisany_update_policy     → min_supported_version_code
  GET /storage/v1/object/public/lisany-apk/android/lisany-<code>.apk  (Range dəstəyi ilə)

İşlətmə (telefon USB ilə qoşulu):
  adb reverse tcp:8787 tcp:8787
  python3 -I app/tool/mock_update_server.py --apk dist/android/x.apk --code 3 --name 1.0.2 \
      [--min-supported 0] [--rollout 100] [--note "Yeni dərslər"]
  App build-i: --dart-define=UPDATE_API_URL=http://127.0.0.1:8787 --dart-define=UPDATE_API_KEY=test
"""
import argparse
import hashlib
import json
import os
import re
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

p = argparse.ArgumentParser()
p.add_argument("--apk", required=True)
p.add_argument("--code", type=int, required=True)
p.add_argument("--name", required=True)
p.add_argument("--min-supported", type=int, default=0)
p.add_argument("--rollout", type=int, default=100)
p.add_argument("--note", action="append", default=[])
p.add_argument("--port", type=int, default=8787)
args = p.parse_args()

APK = os.path.abspath(args.apk)
SIZE = os.path.getsize(APK)
h = hashlib.sha256()
with open(APK, "rb") as f:
    for chunk in iter(lambda: f.read(1 << 20), b""):
        h.update(chunk)
SHA = h.hexdigest()
PATH = f"android/lisany-{args.code}.apk"
RELEASE = {
    "version_code": args.code,
    "version_name": args.name,
    "apk_path": PATH,
    "apk_size": SIZE,
    "apk_sha256": SHA,
    "min_sdk": 24,
    "release_notes": args.note or ["Sınaq buraxılışı"],
    "rollout_percent": args.rollout,
    "published_at": "2026-12-08T12:00:00Z",
}
POLICY = {"min_supported_version_code": args.min_supported, "message": None}


class H(BaseHTTPRequestHandler):
    def _json(self, obj):
        body = json.dumps(obj).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        path = self.path.split("?", 1)[0]
        if path == "/rest/v1/lisany_releases":
            return self._json([RELEASE])
        if path == "/rest/v1/lisany_update_policy":
            return self._json([POLICY])
        if path == f"/storage/v1/object/public/lisany-apk/{PATH}":
            start = 0
            m = re.match(r"bytes=(\d+)-", self.headers.get("Range", ""))
            if m:
                start = int(m.group(1))
                if start >= SIZE:
                    self.send_response(416)
                    self.end_headers()
                    return
                self.send_response(206)
                self.send_header("Content-Range", f"bytes {start}-{SIZE - 1}/{SIZE}")
            else:
                self.send_response(200)
            self.send_header("Content-Type", "application/vnd.android.package-archive")
            self.send_header("Content-Length", str(SIZE - start))
            self.end_headers()
            with open(APK, "rb") as f:
                f.seek(start)
                try:
                    for chunk in iter(lambda: f.read(1 << 16), b""):
                        self.wfile.write(chunk)
                except (BrokenPipeError, ConnectionResetError):
                    pass
            return
        self.send_response(404)
        self.end_headers()

    def log_message(self, fmt, *a):
        print(f"{self.command} {self.path.split('?')[0]} {self.headers.get('Range', '')} → {a[1] if len(a) > 1 else ''}", flush=True)


print(f"versionCode {args.code} · {SIZE} bayt · sha256 {SHA[:12]}… · http://127.0.0.1:{args.port}", flush=True)
ThreadingHTTPServer(("127.0.0.1", args.port), H).serve_forever()
