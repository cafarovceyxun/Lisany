# Kitab 2–4 səs paketləri (2026-12-11)

APK-da yalnız Kitab 1-in səsi var (~28 MB). Kitab 2–4-ün dərs cümlələri (TTS) və Quran səsləri (ayə + söz) serverdən
endirilir. Təklif Kitab 1-in son dərsində çıxır, sonra Kitab 2–4 dərsində və ayarlarda sakit «Yüklə» qalır.
App tərəfi: `app/lib/data/audio_packs/`, `app/lib/widgets/audio_pack_ui.dart`.

## Harada durur
Lisany-nin öz saytında, **statik fayl kimi** — yeni marşrut, Caddyfile dəyişikliyi, Supabase bucket və ya R2 lazım deyil.
Mövcud `handle { root * /srv … file_server }` bloku `/audio/…`-nı özü verir:

| Ünvan | Serverdə |
|---|---|
| `https://<domen>/audio/manifest.json` | `/opt/lisany/volumes/web/site/audio/manifest.json` |
| `https://<domen>/audio/tts/<hash>.m4a` | `…/site/audio/tts/` |
| `https://<domen>/audio/ayah/<surə><ayə>.mp3`, `…/wbw/<surə>_<ayə>_<söz>.mp3` | `…/site/audio/ayah/`, `…/wbw/` |

Seçim səbəbi: ~93 MB, açıq məzmun (məxfi deyil), auth lazım deyil; Caddy ETag ilə verir, domen DNS-i zatən proksisizdir.
Supabase storage-ə qoşmaq `FILE_SIZE_LIMIT`/envoy marşrutuna bağlayardı, statik fayl isə heç nəyə toxunmur.

App ünvanı: `UPDATE_API_URL` + `audio/` (APK/hesablarla eyni define). Başqa yerdə yoxlamaq üçün
`--dart-define=AUDIO_PACKS_URL=https://…/audio/` (yerli sınaqda `http://127.0.0.1:<port>/audio/` də olur).
İkisi də boşdursa (backend-siz build) təklif görünmür.

## Paketi qurmaq (lokal)
Mənbə fayllar repoda `app/audio_packs/{tts,ayah,wbw}/`-dadır (Kitab 2–4-ün işlətdiyi səslər; izlənir, APK-ya düşmür).
Kitab 1-in səsi `app/assets/audio/`-dadır.

```bash
export PATH="$HOME/development/flutter/bin:$PATH"
cd app
dart run tool/build_audio_packs.dart stats   # ölçülər, yerində olmayan fayl varmı
dart run tool/build_audio_packs.dart split   # yeni TTS/Quran faylını kitaba görə yerləşdirir (assets ↔ audio_packs)
dart run tool/build_audio_packs.dart build   # app/build/audio_packs/ (git-ignored): manifest.json + fayllar
```

`build` fayllar yerində deyilsə dayanır (əvvəl `split`). Çıxış (2026-12-15, Gemini 3.8 müəllim səsi): Kitab 2 — 1321 fayl 55,2 MB, Kitab 3 — 701 fayl
32,4 MB, Kitab 4 — 773 fayl 36,1 MB; cəmi **2795 fayl, 123,6 MB** (Chirp ilə 92,7 MB idi — müəllim tempi ~2× uzundur), `manifest.json` 259 KB.
Serverdə əvvəlki (Chirp) qovluğun ehtiyatı: `/opt/lisany/volumes/web/audio.bak-2026-12-15` (saytdan kənarda).
Manifest formatı: `{"format":1,"packs":[{"id":"b2","book":2,"files":[["tts/ab12cd34.m4a", bayt, "sha256"], …]}]}`.
App manifestdəki yolu `tts/<8 hex>.m4a | ayah/<6 rəqəm>.mp3 | wbw/<3>_<3>_<3>.mp3` qaydasına görə yoxlayır, başqasını rədd edir.

## Serverə yükləmək (istifadəçi edir)
Qayda: **əvvəl fayllar, manifest ən son** — yoxsa app hələ olmayan faylı manifestdə görər. Əvvəl köhnə qovluğu ehtiyatla.

```bash
# 1) fayllar (manifestsiz; rsync yalnız dəyişəni göndərir)
rsync -av --exclude manifest.json app/build/audio_packs/ lisany:/tmp/audio-new/
ssh lisany 'sudo install -d /opt/lisany/volumes/web/site/audio && \
  sudo rsync -a /tmp/audio-new/ /opt/lisany/volumes/web/site/audio/ && \
  sudo chmod -R a+rX /opt/lisany/volumes/web/site/audio'

# 2) manifest — ən sonda
scp app/build/audio_packs/manifest.json lisany:/tmp/audio-manifest.json
ssh lisany 'sudo install -m 644 /tmp/audio-manifest.json /opt/lisany/volumes/web/site/audio/manifest.json'
```

`rsync` yoxdursa: `scp -r app/build/audio_packs lisany:/tmp/audio-new` və eyni `sudo cp -a`.

Yoxlama (domeni dəyiş):
```bash
curl -sI https://<domen>/audio/manifest.json | head -3                     # 200, application/json
curl -s https://<domen>/audio/manifest.json | python3 -c "import json,sys; m=json.load(sys.stdin); print(len(m['packs']), sum(len(p['files']) for p in m['packs']))"   # 3 2795
curl -sI https://<domen>/audio/tts/$(ls app/build/audio_packs/tts | head -1) | head -3   # 200, audio/mp4
```

## Yeniləmə və tələlər
- **Səs dəyişəndə** (TTS yenidən yaradılıb, fayl adı eyni qalıb): `split` → `build` → yenidən yüklə. Manifestdəki sha256 dəyişir,
  app yalnız o faylı yenidən endirir. Fayl adı = `ttsAsset` hash-i (mətndən), dəyişmir.
- **Yeni dərs/söz əlavə olunanda** `build` onları avtomatik qatır; yenisi manifestdə görünəndə app «qalan N MB» təklif edir.
- **Dərsdən çıxarılan fayl** manifestdən düşür, app növbəti endirmədə telefondakı artığı silir. Serverdəki köhnə faylı
  təmizləmək istəsən `rsync --delete` ilə (yalnız manifest yeniləndikdən sonra).
- **Olmayan fayl 200 qaytarır:** Caddyfile `try_files … /index.html` saytın səhifəsini verir. App buna görə ölçü və sha256
  yoxlayır, uyğunsuz faylı atır — amma fayl yüklənməyibsə xətanı belə görərsən («Serverdəki fayl zədəlidir»).
- **Kitab 1 səsi bura qoyulmur** (app-dadır). Kitab 1 sözü Kitab 2–4-də də işlənirsə app-da qalır (ən kiçik kitab qazanır).
- **Cloudflare proksisi** bu domendə söndürülü saxlanır (boz bulud) — ayrıca limit yoxdur, ən böyük fayl bir neçə yüz KB-dır.
- Endirmə yalnız yoxlanmış faylı `…/audio_packs/` (sənədlər qovluğu) altında saxlayır; iOS-da iCloud ehtiyatına düşmür.
