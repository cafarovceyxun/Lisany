# Serverdə işləyir (create_admin.sh göndərir): admin paneli hesabını yaradır və ya parolunu dəyişir.
#   sudo python3 -I /tmp/lisany_create_admin.py <email>    # parol stdin-dən (heç vaxt argv-də deyil)
#   sudo python3 -I /tmp/lisany_create_admin.py --check    # parolsuz: auth admin API-yə çatırıqmı
#   sudo python3 -I /tmp/lisany_create_admin.py --lock <email>  # parolu heç kimin bilmədiyi təsadüfi dəyərlə əvəz et
import json
import secrets
import re
import subprocess
import sys
import urllib.error
import urllib.request

ENV = '/opt/lisany/.env'
EMAIL_RE = re.compile(r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')


def env(key):
    with open(ENV) as f:
        for line in f:
            if line.startswith(key + '='):
                return line.split('=', 1)[1].strip().strip('"').strip("'")
    sys.exit(f'{key} {ENV}-də yoxdur')


def psql(sql, **params):
    args = ['docker', 'exec', '-i', 'lisany-db', 'psql', '-U', 'supabase_admin', '-d', 'postgres',
            '-v', 'ON_ERROR_STOP=1', '-qAt']
    for k, v in params.items():
        args += ['-v', f'{k}={v}']
    r = subprocess.run(args, input=sql, capture_output=True, text=True)
    if r.returncode:
        sys.exit('SQL xətası: ' + r.stderr.strip())
    return r.stdout.strip()


def auth_base():
    ip = subprocess.run(
        ['docker', 'inspect', '-f', '{{range .NetworkSettings.Networks}}{{.IPAddress}} {{end}}', 'lisany-auth'],
        capture_output=True, text=True, check=True).stdout.split()
    if not ip:
        sys.exit('lisany-auth konteynerinin IP-si tapılmadı')
    return f'http://{ip[0]}:9999'


def call(method, path, body=None):
    key = env('SERVICE_ROLE_KEY')
    req = urllib.request.Request(
        auth_base() + path, method=method,
        data=None if body is None else json.dumps(body).encode(),
        headers={'Authorization': 'Bearer ' + key, 'apikey': key, 'Content-Type': 'application/json'})
    try:
        with urllib.request.urlopen(req, timeout=20) as r:
            return r.status, json.loads(r.read() or b'{}')
    except urllib.error.HTTPError as e:
        try:
            msg = json.loads(e.read() or b'{}')
        except ValueError:
            msg = {}
        return e.code, msg


def lock(email):
    """Admin parolunu təsadüfi dəyərlə əvəz edir (heç yerə yazılmır) — giriş yalnız açarla qalır.
    Hesabda giriş açarı yoxdursa etmir: yoxsa panelə yeganə yol SSH olardı."""
    uid = psql("""select u.id from auth.users u join public.lisany_admins a on a.user_id = u.id
                  where lower(u.email) = :'email';""", email=email)
    if not uid:
        sys.exit('Bu e-poçtla admin yoxdur')
    keys = psql("select count(*) from auth.webauthn_credentials where user_id = :'uid';", uid=uid)
    if keys == '0':
        sys.exit('Hesabda giriş açarı yoxdur — əvvəl paneldə açar əlavə et və onunla girişi yoxla')
    status, res = call('PUT', f'/admin/users/{uid}', {'password': secrets.token_urlsafe(48)})
    if status != 200:
        sys.exit(f'Auth xətası {status}: {res.get("msg") or res.get("error_code") or res}')
    # Parolla açılmış köhnə sessiyalar da getsin (passkey sessiyaları yenidən giriş istəyəcək — normaldır).
    psql("delete from auth.sessions where user_id = :'uid';", uid=uid)
    print(f'{email}: parol bağlandı ({keys} giriş açarı var), bütün sessiyalar bağlandı')


def main():
    if len(sys.argv) == 3 and sys.argv[1] == '--lock':
        return lock(sys.argv[2].strip().lower())
    if len(sys.argv) != 2:
        sys.exit('İstifadə: create_admin.py <email> | --check | --lock <email>')

    if sys.argv[1] == '--check':
        status, _ = call('GET', '/admin/users?page=1&per_page=1')
        admins = psql('select count(*) from public.lisany_admins;')
        keys = psql("""select coalesce(string_agg(u.email || ': ' || (select count(*) from auth.webauthn_credentials c
                       where c.user_id = u.id) || ' açar', ', '), '-')
                       from auth.users u join public.lisany_admins a on a.user_id = u.id;""")
        print(f'auth admin API: {status}, admin sayı: {admins} ({keys})')
        sys.exit(0 if status == 200 else 1)

    email = sys.argv[1].strip().lower()
    if not EMAIL_RE.match(email) or email.endswith('@lisany.invalid'):
        sys.exit('E-poçt düzgün deyil')
    password = sys.stdin.read()
    if len(password) < 12:
        sys.exit('Parol ən azı 12 simvol olmalıdır')

    uid = psql("select id from auth.users where lower(email) = :'email';", email=email)
    if uid:
        status, res = call('PUT', f'/admin/users/{uid}', {'password': password})
        action = 'parol dəyişdi'
    else:
        # before_user_created hook-u yalnız siyahıdakı e-poçtu buraxır; hesab yarananda siyahıdan çıxır,
        # yoxsa həmin e-poçtla açıq qeydiyyat qapısı açıq qalardı.
        psql("insert into public.lisany_admin_emails (email) values (:'email') on conflict do nothing;", email=email)
        try:
            status, res = call('POST', '/admin/users',
                               {'email': email, 'password': password, 'email_confirm': True})
        finally:
            psql("delete from public.lisany_admin_emails where email = :'email';", email=email)
        action = 'hesab yarandı'
    if status not in (200, 201):
        sys.exit(f'Auth xətası {status}: {res.get("msg") or res.get("message") or res.get("error_code") or res}')

    psql("""insert into public.lisany_admins (user_id)
            select id from auth.users where lower(email) = :'email'
            on conflict do nothing;""", email=email)
    ok = psql("""select count(*) from public.lisany_admins a join auth.users u on u.id = a.user_id
                 where lower(u.email) = :'email';""", email=email)
    if ok != '1':
        sys.exit('Hesab var, amma admin siyahısına düşmədi')
    print(f'{email}: {action}, admin paneli girişi hazırdır')


main()
