#!/usr/bin/env python3
"""Lisany backend-inin uçdan-uca yoxlaması (serverdə, sudo ilə):

    sudo python3 -I /tmp/lisany-oracle/smoke_test.py [--base https://<domen>]

Default olaraq lisany-web-ə daxili şəbəkədən gedir (domen lazım deyil). Müvəqqəti test-admin və
test-istifadəçi yaradır, JWT-ni .env-dəki JWT_SECRET ilə özü imzalayır, app və admin panelinin
etdiyi hər addımı HTTP ilə yoxlayır, sonda hamısını silir. Heç bir sirr çap olunmur.
"""
import argparse
import base64
import hashlib
import hmac
import http.client
import json
import os
import random
import subprocess
import sys
import time
import urllib.parse
import uuid

ENV = "/opt/lisany/.env"
p = argparse.ArgumentParser()
p.add_argument("--base")
p.add_argument("--size-mb", type=int, default=135)
args = p.parse_args()


def env(key):
    for line in open(ENV):
        if line.startswith(key + "="):
            return line.split("=", 1)[1].strip()
    raise SystemExit(f"{key} yoxdur")


ANON = env("ANON_KEY")
SECRET = env("JWT_SECRET")
if args.base:
    BASE = args.base.rstrip("/")
else:
    ip = subprocess.check_output(
        ["docker", "inspect", "lisany-web", "--format",
         '{{(index .NetworkSettings.Networks "lisany_edge").IPAddress}}'], text=True).strip()
    BASE = f"http://{ip}"


def sql(q):
    return subprocess.run(["docker", "exec", "-i", "lisany-db", "psql", "-U", "supabase_admin", "-d", "postgres",
                           "-At", "-v", "ON_ERROR_STOP=1"], input=q, text=True, capture_output=True, check=True).stdout


def b64(b):
    return base64.urlsafe_b64encode(b).rstrip(b"=").decode()


def jwt(sub, email, passkey=False):
    now = int(time.time())
    head = b64(json.dumps({"alg": "HS256", "typ": "JWT"}).encode())
    claims = {"sub": sub, "email": email, "role": "authenticated", "aud": "authenticated",
              "iat": now, "exp": now + 3600}
    if passkey:  # is_lisany_admin() admin sessiyasında amr-da passkey tələb edir (2026-12-09)
        claims["amr"] = [{"method": "passkey", "timestamp": now}]
    body = b64(json.dumps(claims).encode())
    sig = b64(hmac.new(SECRET.encode(), f"{head}.{body}".encode(), hashlib.sha256).digest())
    return f"{head}.{body}.{sig}"


def req(method, path, token=None, body=None, headers=None, stream=None, length=None):
    u = urllib.parse.urlsplit(BASE + path)
    C = http.client.HTTPSConnection if u.scheme == "https" else http.client.HTTPConnection
    c = C(u.netloc, timeout=3600)
    h = {"apikey": ANON, "Authorization": f"Bearer {token or ANON}"}
    if body is not None:
        body = json.dumps(body)
        h["Content-Type"] = "application/json"
    h.update(headers or {})
    if stream is not None:
        h["Content-Length"] = str(length)
        c.request(method, u.path + (f"?{u.query}" if u.query else ""), body=stream, headers=h)
    else:
        c.request(method, u.path + (f"?{u.query}" if u.query else ""), body=body, headers=h)
    r = c.getresponse()
    data = r.read()
    c.close()
    try:
        parsed = json.loads(data) if data else None
    except ValueError:
        parsed = data
    return r.status, parsed, dict(r.getheaders())


fails = 0
EMAILS = []  # testdə yaranan Auth istifadəçiləri (sonda silinir)
CROCKFORD = "0123456789ABCDEFGHJKMNPQRSTVWXYZ"


def new_code():
    s = "".join(random.SystemRandom().choice(CROCKFORD) for _ in range(24))
    return "-".join(s[i:i + 4] for i in range(0, 24, 4))


def recovery_email(code):
    """⚠️ app-dakı recoveryEmail() və SQL lisany_recovery_email ilə eyni."""
    n = "".join({"O": "0", "I": "1", "L": "1"}.get(c, c) for c in code.upper() if c.isascii() and c.isalnum())
    return "r-" + hashlib.sha256(n.encode()).hexdigest()[:32] + "@lisany.invalid"


def check(name, ok, detail=""):
    global fails
    fails += 0 if ok else 1
    print(f"{'✓' if ok else '✗'} {name}" + ("" if ok else f"  → {detail}"), flush=True)


ADMIN, USER = str(uuid.uuid4()), str(uuid.uuid4())
CODE = 999000 + int(time.time()) % 1000
PATH = f"android/lisany-{CODE}.apk"
FILE = f"/tmp/lisany-smoke-{CODE}.apk"
UNAME = f"smoke_{CODE}"
inst = "00000000-0000-0000-0000-000000000000"
sql(f"""insert into auth.users (instance_id, id, aud, role, email, created_at, updated_at)
        values ('{inst}', '{ADMIN}', 'authenticated', 'authenticated', 'smoke-admin-{CODE}@lisany.invalid', now(), now()),
               ('{inst}', '{USER}', 'authenticated', 'authenticated', 'smoke-user-{CODE}@lisany.invalid', now(), now());
        insert into public.lisany_admins (user_id) values ('{ADMIN}');""")
TA, TU = jwt(ADMIN, "a", passkey=True), jwt(USER, "u")
print(f"ünvan: {BASE} · test versionCode {CODE}", flush=True)

try:
    s, b, _ = req("GET", "/rest/v1/lisany_update_policy?select=min_supported_version_code&platform=eq.android_apk")
    check("anon siyasəti oxuyur", s == 200 and b == [{"min_supported_version_code": 0}], (s, b))

    row = {"version_code": CODE, "version_name": "0.0.0-smoke", "apk_path": PATH, "apk_size": args.size_mb << 20,
           "apk_sha256": "0" * 64, "release_notes": ["smoke"]}
    pref = {"Prefer": "return=representation"}
    s, b, _ = req("POST", "/rest/v1/lisany_releases", body=row, headers=pref)
    check("anon buraxılış yaza bilmir", s in (401, 403), (s, b))
    s, b, _ = req("POST", "/rest/v1/lisany_releases", TU, row, pref)
    check("adi istifadəçi yaza bilmir (RLS)", s in (401, 403), (s, b))
    s, b, _ = req("PATCH", "/rest/v1/lisany_update_policy?platform=eq.android_apk", TU,
                  {"min_supported_version_code": 5}, pref)
    check("adi istifadəçi siyasəti dəyişə bilmir", s == 200 and b == [], (s, b))

    with open(FILE, "wb") as f:
        f.write(os.urandom(1 << 20) * args.size_mb)
    size = os.path.getsize(FILE)
    # RLS ölçüdən asılı deyil; böyük faylda server bədəni gözləmədən rədd edib bağlantını kəsir.
    s, b, _ = req("POST", f"/storage/v1/object/lisany-apk/{PATH}", TU,
                  headers={"Content-Type": "application/vnd.android.package-archive"}, stream=b"PK", length=2)
    check("adi istifadəçi APK yükləyə bilmir", s in (400, 401, 403), (s, b))
    t0 = time.time()
    with open(FILE, "rb") as f:
        s, b, _ = req("POST", f"/storage/v1/object/lisany-apk/{PATH}", TA,
                      headers={"Content-Type": "application/vnd.android.package-archive", "x-upsert": "true"},
                      stream=f, length=size)
    check(f"admin {args.size_mb} MB APK yükləyir ({time.time() - t0:.1f} s)", s == 200, (s, b))
    s, b, _ = req("POST", f"/storage/v1/object/lisany-apk/android/x.txt", TA, headers={"Content-Type": "text/plain"},
                  stream=b"hi", length=2)
    check("bucket APK-dan başqa tip qəbul etmir", s >= 400, (s, b))

    s, b, _ = req("POST", "/rest/v1/lisany_releases", TA, row, pref)
    check("admin qaralama yaradır", s == 201 and len(b) == 1 and b[0]["status"] == "draft", (s, b))
    q = f"/rest/v1/lisany_releases?select=version_code&version_code=eq.{CODE}"
    s, b, _ = req("GET", q)
    check("anon qaralamanı görmür", s == 200 and b == [], (s, b))
    s, b, _ = req("PATCH", f"/rest/v1/lisany_releases?version_code=eq.{CODE}", TA,
                  {"status": "published", "rollout_percent": 10}, pref)
    check("admin dərc edir (published_at dolur)", s == 200 and len(b) == 1 and b[0]["published_at"], (s, b))
    s, b, _ = req("GET", "/rest/v1/lisany_releases?select=version_code,rollout_percent&platform=eq.android_apk"
                         "&status=eq.published&min_sdk=lte.34&order=version_code.desc&limit=10")
    check("app sorğusu dərc olunmuşu görür", s == 200 and {"version_code": CODE, "rollout_percent": 10} in b, (s, b))
    s, b, _ = req("DELETE", f"/rest/v1/lisany_releases?version_code=eq.{CODE}", TA, headers=pref)
    check("dərc olunmuş silinmir (yalnız dayandırılır)", s == 200 and b == [], (s, b))

    s, _, h = req("HEAD", f"/storage/v1/object/public/lisany-apk/{PATH}")
    check("public APK ünvanı açıqdır", s == 200 and int(h.get("content-length", h.get("Content-Length", 0))) == size,
          (s, h.get("content-length")))
    s, _, h = req("GET", f"/storage/v1/object/public/lisany-apk/{PATH}", headers={"Range": f"bytes={size - 10}-"})
    check("Range ilə davam etmək olur (206)", s == 206, s)

    s, b, _ = req("GET", "/auth/v1/admin/users", TA)
    check("auth admin API bağlıdır", s == 404, s)
    s, b, _ = req("POST", "/auth/v1/signup", body={"email": f"x{CODE}@lisany.invalid", "password": "x" * 16})
    check("açıq qeydiyyat bağlıdır", s >= 400, (s, b))
    s, b, _ = req("GET", "/")
    check("admin paneli açılır", s == 200 and "Lisany".encode() in (b if isinstance(b, bytes) else b""), s)
    s, b, _ = req("GET", "/config.js")
    check("panel config.js var", s == 200, s)

    # ---- hesablar: Supabase Auth (gizli e-poçt = bərpa kodundan) + lisany_* RPC-ləri
    def auth(path, body, ip):
        return req("POST", f"/auth/v1/{path}", body=body, headers={"X-Forwarded-For": ip})

    def signup(code, pw, ip):
        EMAILS.append(recovery_email(code))
        return auth("signup", {"email": recovery_email(code), "password": pw}, ip)

    def login(code, pw, ip):
        return auth("token?grant_type=password", {"email": recovery_email(code), "password": pw}, ip)

    def rpc(fn, tok=None, **a):
        return req("POST", f"/rest/v1/rpc/{fn}", tok, body=a)

    check("hesab: gizli e-poçt app ilə eynidir",
          recovery_email("abcd efgh-jkmn-pqrs-tvwx-yz01") == "r-53357ffdce289003ff56b7708ff908b2@lisany.invalid")
    IP = f"203.0.113.{CODE % 250 + 1}"
    REC = new_code()
    s, b, _ = signup(REC, "parol12345", IP)
    check("hesab: qeydiyyat dərhal sessiya verir (autoconfirm)", s == 200 and "access_token" in (b or {}), (s, b))
    T = (b or {}).get("access_token")
    s, b, _ = rpc("lisany_me", T)
    check("hesab: lisany_me sətri yaradır", s == 200 and (b.get("account") or {}).get("rev") == 0, (s, b))
    s, b, _ = rpc("lisany_update_profile", T, p_username=UNAME, p_share=False, p_leaderboard=True)
    check("hesab: ad qoyulur", s == 200 and (b.get("account") or {}).get("username") == UNAME, (s, b))
    # İrəliləyiş uçdan-uca şifrəlidir (20261208185000_lisany_e2e.sql): əvvəl açarlar, sonra şifrəli mətn +
    # açıq xülasə. Server şifrəni açmır, ona görə burada istənilən qeyri-şəffaf mətn kifayətdir.
    enc = "smoke-" + "A" * 64
    summary = {"lessonsDone": 1, "crowns": 1, "xp": 50, "streak": 1, "lessonLevels": {"1": 3}}
    s, b, _ = rpc("lisany_save_progress", T, p_progress_enc=enc, p_summary=summary, p_base_rev=0)
    check("hesab: açarsız irəliləyiş yazılmır", s == 200 and b == {"error": "no_keys"}, (s, b))
    s, b, _ = rpc("lisany_set_keys", T, p_password="sehv-parol-1", p_key_wrap={"v": 1},
                  p_public_key="A" * 43 + "=", p_private_enc="smoke")
    check("hesab: açar səhv parolla qoyulmur", s == 200 and b == {"error": "bad_credentials"}, (s, b))
    s, b, _ = rpc("lisany_set_keys", T, p_password="parol12345", p_key_wrap={"v": 1},
                  p_public_key="A" * 43 + "=", p_private_enc="smoke")
    check("hesab: açarlar qoyulur", s == 200 and b == {"ok": True}, (s, b))
    s, b, _ = rpc("lisany_save_progress", T, p_progress_enc=enc, p_summary=summary, p_base_rev=0)
    check("hesab: şifrəli irəliləyiş yazılır", s == 200 and b == {"rev": 1}, (s, b))
    s, b, _ = rpc("lisany_save_progress", T, p_progress_enc=enc, p_summary=summary, p_base_rev=0)
    check("hesab: köhnə versiya → conflict (şifrəli nüsxə ilə)",
          s == 200 and b.get("error") == "conflict" and b.get("rev") == 1 and b.get("progress_enc") == enc, (s, b))
    s, b, _ = rpc("lisany_me", T)
    acc = (b or {}).get("account") or {}
    check("hesab: server açıq irəliləyiş saxlamır", acc.get("progress") == {} and acc.get("progress_enc") == enc, (s, b))
    s, b, _ = rpc("lisany_profile", p_username=UNAME)
    check("hesab: paylaşmayan profil görünmür", b == {"error": "not_found"}, (s, b))
    rpc("lisany_update_profile", T, p_username=UNAME, p_share=True, p_leaderboard=True)
    s, b, _ = rpc("lisany_leaderboard", T)
    check("hesab: paylaşanda reytinqdə görünür", s == 200 and (b.get("me") or {}).get("username") == UNAME, (s, b))
    s, b, _ = req("POST", "/auth/v1/passkeys/registration/options", T, body={})
    opts = (b or {}).get("options") or {}
    check("hesab: passkey qeydiyyatı başlayır (rp.id = domen)",
          s == 200 and (opts.get("rp") or {}).get("id") == env("WEBAUTHN_RP_ID") and opts.get("challenge"), (s, b))
    s, b, _ = req("POST", "/auth/v1/passkeys/authentication/options", body={})
    check("hesab: passkey girişi başlayır (anonim)", s == 200 and (b or {}).get("challenge_id"), (s, b))
    s, b, _ = login(REC, "sehv-parol-1", IP)
    check("hesab: səhv parol rədd olunur", s == 400, (s, b))
    s, b, _ = login(REC.lower().replace("-", " "), "parol12345", IP)
    check("hesab: bərpa kodu + parol ilə giriş", s == 200 and "access_token" in (b or {}), (s, b))
    s, b, _ = rpc("lisany_new_recovery_code", T, p_password="parol12345")
    NEW = (b or {}).get("recovery_code")
    check("hesab: yeni bərpa kodu", s == 200 and NEW and NEW != REC, (s, b))
    s, b, _ = login(REC, "parol12345", IP)
    check("hesab: köhnə kod ölür", s == 400, (s, b))
    s, b, _ = login(NEW or "-", "parol12345", IP)
    check("hesab: yeni kod işləyir", s == 200, (s, b))
    s, b, _ = req("GET", "/rest/v1/lisany_accounts?select=progress", T)
    check("hesab: cədvəl birbaşa oxunmur", s in (401, 403), (s, b))
    s, b, _ = rpc("lisany_before_user_created", T, event={})
    check("hesab: hook RPC kimi açılmır", s in (401, 403, 404), (s, b))
    s, b, _ = auth("signup", {"email": f"x{CODE}@example.com", "password": "x" * 16}, IP)
    check("hesab: app-dan kənar e-poçtla qeydiyyat bağlıdır", s == 403 and "signup_closed" in json.dumps(b), (s, b))
    # Hook-un IP limiti (5/saat) real X-Forwarded-For ilə: 1 artıq getdi, daha 4, 6-cı rədd.
    for _ in range(4):
        signup(new_code(), "parol12345", IP)
    s, b, _ = signup(new_code(), "parol12345", IP)
    check("hesab: IP limiti işləyir (X-Forwarded-For)", s == 429 and "rate_limited" in json.dumps(b), (s, b))
    s, b, _ = signup(new_code(), "parol12345", f"198.18.{CODE % 250}.1")
    if args.base:
        # Domen üzərindən supabase-caddy saxta X-Forwarded-For-u atır — real IP (bu server) limitdədir.
        check("hesab: saxta X-Forwarded-For limiti keçmir", s == 429, (s, b))
    else:
        check("hesab: başqa IP bloklanmır", s == 200, (s, b))
    s, b, _ = rpc("lisany_delete_account", T, p_password="sehv-parol-1")
    check("hesab: səhv parolla silinmir", b == {"error": "bad_credentials"}, (s, b))
    s, b, _ = rpc("lisany_delete_account", T, p_password="parol12345")
    check("hesab: silinir", b == {"ok": True}, (s, b))
    s, b, _ = login(NEW or "-", "parol12345", IP)
    check("hesab: silinəndən sonra giriş yoxdur", s == 400, (s, b))
finally:
    s, b, _ = req("DELETE", f"/storage/v1/object/lisany-apk", TA, body={"prefixes": [PATH]})
    in_emails = ",".join(f"'{e}'" for e in EMAILS) or "''"
    sql(f"""delete from auth.users where email in ({in_emails});
            -- test sayğacları (domen rejimində serverin öz IP-si də düşür — son 2 saatın signup-ı)
            delete from public.lisany_rate where bucket like 'signup:%'
              and window_start >= now() - interval '2 hours';
            delete from public.lisany_releases where version_code = {CODE};
            delete from auth.users where id in ('{ADMIN}', '{USER}');""")
    left = sql(f"select (select count(*) from storage.objects where name = '{PATH}') || ' ' || "
               f"(select count(*) from public.lisany_admins where user_id in ('{ADMIN}', '{USER}')) || ' ' || "
               f"(select count(*) from public.lisany_releases where version_code = {CODE}) || ' ' || "
               f"(select count(*) from public.lisany_accounts where username = '{UNAME}') + "
               f"(select count(*) from auth.users where email in ({in_emails}))").strip()
    check("təmizləndi (obyekt, admin, sətir, hesab qalmadı)", left == "0 0 0 0", left)
    if os.path.exists(FILE):
        os.remove(FILE)

print("HAMISI KEÇDİ" if not fails else f"UĞURSUZ: {fails}")
sys.exit(1 if fails else 0)
