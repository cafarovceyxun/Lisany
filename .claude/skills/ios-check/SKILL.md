---
name: ios-check
description: Flutter dəyişikliyini iOS simulyatorunda həqiqətən açıb görmək üçün — panel aç, `flutter build ios --simulator` ilə qur, işə sal, dəyişən ekranın görüntüsünü al. "analyze + test yaşıldır" UI üçün kifayət deyil; ekran/naviqasiya/audio/şrift/RTL dəyişikliyindən sonra işlət.
---

# /ios-check — ekranı simulyatorda gör

## Niyə

Analiz və testlər keçdiyi halda yalnız ekranda görünən xətalar:

- ərəb mətninin istiqaməti (RTL), hərəkələrin kəsilməsi, şriftin yüklənməməsi;
- overflow (sarı-qara zolaq), kiçik ekranda sığmayan kartlar;
- asset yolu səhvi (audio/şrift `pubspec.yaml`-da qeyd olunmayıb) — runtime-da çıxır.

## Ardıcıllıq

**1. ƏVVƏLCƏ paneli aç** (build-dən əvvəl — ucuzdur, istifadəçi prosesi izləsin):

`mcp__Claude_Code_iOS_Simulator__control` → `action: "attach"` (cihaz: **iPhone 18 Pro Max**).
Özün simulyator boot etmə — `attach` edir.

**2. Qur:**

```bash
cd /Users/macbook/Desktop/Arabic/app && export PATH="$HOME/development/flutter/bin:$PATH" && flutter build ios --simulator --debug
```

CocoaPods yoxdur, iOS build SPM ilə gedir — `pod install` təklif etmə.

**3. İşə sal.** `control` → `action: "launch"`,
`app_path: /Users/macbook/Desktop/Arabic/app/build/ios/iphonesimulator/Runner.app`.

**4. Gör.** `control` → `action: "screenshot"`. Dəyişdirdiyin ekrana `tap`/`swipe` ilə naviqasiya
et və **həmin ekranın** görüntüsünü al — başlanğıc ekranı sübut deyil.

## Layihə məlumatları

| | |
|---|---|
| Flutter app | `/Users/macbook/Desktop/Arabic/app` |
| iOS bundle ID | `com.cafarovceyxun.lisany` |
| Android applicationId | `com.cafarovceyxun.lisany` |

## Nəticəni necə hesabat ver

- Ekranı **görmüsənsə** — "simulyatorda yoxlandı" de və nəyi gördüyünü yaz.
- Build keçib, ekranı açmamısansa — bunu açıq de. "Testlər yaşıldır" ilə qarışdırma.
- Çökmə/boş ekran olsa: `xcrun simctl spawn booted log stream --level debug --predicate 'process == "Runner"'`.
