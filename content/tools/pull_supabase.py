import json, os, sys, urllib.request
# AnaMuslim Supabase-in ünvanı və publishable açarı mühitdən gəlir (repo açıqdır):
#   SB_URL=https://<ref>.supabase.co SB_KEY=... python3 -I content/tools/pull_supabase.py <out>
URL = os.environ["SB_URL"].rstrip("/") + "/rest/v1/"
KEY = os.environ["SB_KEY"]
OUT = sys.argv[1]
TABLES = {
  "hadith_volume": "slug", "hadith_book": "slug", "hadith_chapter": "slug",
  "hadith_sub_chapter": "slug", "hadith": "id",
  "quran_translation_books": "slug", "quran_translations_data": "id",
}
for t, order in TABLES.items():
    rows, off = [], 0
    while True:
        req = urllib.request.Request(f"{URL}{t}?select=*&order={order}.asc",
            headers={"apikey": KEY, "Authorization": f"Bearer {KEY}",
                     "Range-Unit": "items", "Range": f"{off}-{off+999}"})
        try:
            page = json.load(urllib.request.urlopen(req, timeout=60))
        except urllib.error.HTTPError as e:
            print(t, "HTTP", e.code); break
        rows += page
        if len(page) < 1000: break
        off += 1000
    json.dump(rows, open(os.path.join(OUT, f"{t}.json"), "w"), ensure_ascii=False)
    print(f"{t}: {len(rows)}")
