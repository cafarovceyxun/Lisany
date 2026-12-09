# Lisany

Mədinə kursu ardıcıllığı ilə ərəb dili öyrənmə app-ı — izahlar Azərbaycan dilində, Quran nümunələri real
qari səsi ilə. **Tam pulsuz və reklamsızdır** (bu, istifadə olunan Quran məlumatlarının lisenziya şərtidir).

*Lisany is a free, ad-free app for learning Arabic, following the Madinah course sequence, with explanations
in Azerbaijani. iOS and Android (Flutter).*

- Məxfilik siyasəti: https://lisany.cafarovceyxun.com/privacy
- Dəstək: https://lisany.cafarovceyxun.com/support

## Quruluş

| Qovluq | Nə var |
|---|---|
| `app/` | Flutter app (iOS + Android) |
| `content/` | Xam mənbə məlumatı (`raw/`, dəyişdirilmir), app paketlərini quran skriptlər (`tools/`) — bax `content/SOURCES.md` |
| `backend/` | Self-host Supabase: miqrasiyalar, SQL testləri, server konfiqurasiyası — bax `backend/README.md` |
| `admin/` | Buraxılış/versiya idarəsi üçün statik admin paneli |
| `store/` | App Store mətnləri, checklist, ekran görüntüləri |

## İşə salmaq

```bash
cd app
flutter pub get
flutter run
```

Hesab, sinxron və yeniləmə sistemi backend ünvanı ilə qurulanda işləyir
(`--dart-define=UPDATE_API_URL=... --dart-define=UPDATE_API_KEY=...`); onsuz app oflayn rejimdə tam işləyir.
Testlər: `flutter analyze && flutter test`.

## Mənbələr və lisenziyalar

| Nə | Mənbə | Lisenziya / şərt |
|---|---|---|
| Quran mətni | [Tanzil.net](https://tanzil.net) — Uthmani 1.0.2 | CC BY 3.0 — mətn dəyişdirilmədən verilir |
| Quran tərcüməsi (az) | Mürşüd Yusifoğlu (AnaMuslim layihəsi vasitəsilə) | Tərcüməçiyə məxsusdur — bu repo onu yenidən istifadəyə vermir |
| Söz morfologiyası | [Quranic Arabic Corpus](https://corpus.quran.com) | GNU GPL; qeyri-kommersiya, mənbə göstərilir |
| Ayə qiraəti | Abdullah Bəsfər — [EveryAyah](https://everyayah.com) | Pulsuz istifadə |
| Söz-söz qiraət | [Quran.com](https://quran.com) audio CDN | Quran.com şərtləri |
| Dərs cümlələrinin səsi | Google Cloud Text-to-Speech (Chirp3-HD Erinome səsi) | Google Cloud şərtləri (yaradılan səs istifadəçiyə məxsusdur) |
| Şriftlər | Amiri Quran, Noto Naskh Arabic, Inter | SIL OFL 1.1 (`app/assets/google_fonts/OFL-*.txt`) |
| Lüğət şəkilləri | Layihə üçün yaradılıb (Gemini) | — |

Dərs məzmunu (izahlar, nümunə cümlələr, təmrinlər) Mədinə kursunun **qrammatika ardıcıllığını** izləyir,
amma kitabların mətnini köçürmür — cümlələr layihə üçün yazılıb.

## Lisenziya

Kod: **GNU GPL v3.0** — bax [`LICENSE`](LICENSE). Copyright © 2026 cafarovceyxun.

Kodu dəyişdirib paylayan öz versiyasının mənbəyini də eyni lisenziya ilə açmalıdır. Yuxarıdakı cədvəldəki
məlumat və səslər (Quran mətni, tərcümə, qiraət, şriftlər və s.) bu lisenziyaya daxil deyil — öz mənbələrinin
şərtləri ilə gəlir.
