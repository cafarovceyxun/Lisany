---
name: verify
description: Ərəbcə app (Flutter) üçün məcburi yoxlama — `flutter analyze` + `flutter test`, düzgün PATH ilə. app/lib, app/test və ya pubspec.yaml-da hər dəyişiklikdən sonra, işi "bitdi" hesab etməzdən əvvəl işlət.
---

# /verify — analiz + testlər

## Əmr

Flutter SDK PATH-da **deyil** (`~/development/flutter`), ona görə prefiks məcburidir:

```bash
cd /Users/macbook/Desktop/Arabic/app && export PATH="$HOME/development/flutter/bin:$PATH" && flutter analyze && flutter test
```

`pubspec.yaml` dəyişibsə əvvəl `flutter pub get`.

## Nəticəni necə oxu

- **`No issues found!` və `All tests passed!`** → yalnız o zaman "yoxlama keçdi" de.
- Analizdə `info` səviyyəli lint də olsa düzəlt — sayı sıfırda saxlanır.
- **`material.dart` / TextTheme tip toqquşması** → `package:flutter/material.dart` yox,
  `package:material_ui/material_ui.dart` import et (Flutter 3.50, `google_fonts` 9 bunu işlədir).
- **Hər ikisi yaşıldır, amma iş UI-a toxunub** → kifayət deyil. `/ios-check` işlət və ekranı gör.

## Nə etmə

- Nəticəni "yəqin keçər" deyə təxmin etmə — hər iki əmrin çıxışını gör.
- Sınan testi `skip:` ilə və ya silməklə susdurma; lint-i `// ignore:` ilə yalnız səbəbini
  şərhdə yazıb susdur.
- Bu skill commit etmir. Commit-i həmişə istifadəçi özü edir.
