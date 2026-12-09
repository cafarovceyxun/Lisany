import 'dart:io';

import 'package:lisany/data/audio.dart';
import 'package:lisany/data/course.dart';
import 'package:lisany/data/quran_repo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Quran paketi: 6236 ayə, tərcümə və söz-söz məna', () async {
    final q = await QuranRepo.load();
    expect(q.length, 6236);

    final a = q.ayah(31, 11)!;
    expect(a.words.first, 'هَٰذَا');
    expect(a.wbw!.first.$1, 'bu');
    expect(a.wbw!.length, a.words.length);
    expect(a.az, isNot(startsWith('-')));

    // Tanzil-in bəsmələ əlavəsi çıxarılıb, ayənin öz mətni qalıb.
    expect(q.ayah(2, 1)!.text, 'الٓمٓ');
    expect(q.ayah(95, 1)!.words.length, 2); // وَٱلتِّينِ وَٱلزَّيْتُونِ
    expect(q.ayah(97, 1)!.words.length, 5);
    expect(q.ayah(1, 1)!.words.first, startsWith('بِسْمِ'));

    // Söz sayı uyğun gəlməyən yeganə ayə: mətn var, söz-söz yoxdur.
    expect(q.ayah(37, 130)!.wbw, isNull);
  });

  test('dərsdəki Quran istinadları mövcuddur, sözbəsöz mənası var və vurğu indeksi düzgündür', () async {
    final q = await QuranRepo.load();
    const expectedWords = <String, String>{
      '31:11': 'هَٰذَا',
      '14:52': 'هَٰذَا',
      '32:6': 'ذَٰلِكَ',
      '76:11': 'ذَٰلِكَ',
      '55:5': 'ٱلشَّمْسُ',
      '1:2': 'ٱلْحَمْدُ',
      '37:43': 'فِى',
      '36:4': 'عَلَىٰ',
      '104:6': 'نَارُ',
      '110:1': 'نَصْرُ',
      '52:14': 'هَٰذِهِ',
      '26:155': 'هَٰذِهِۦ',
      '20:17': 'تِلْكَ',
      '26:2': 'تِلْكَ',
      '106:3': 'هَٰذَا',
      '53:59': 'هَٰذَا',
      '96:4': 'ٱلَّذِى',
      '87:2': 'ٱلَّذِى',
      '94:8': 'رَبِّكَ',
      '52:7': 'رَبِّكَ',
      '18:3': 'فِيهِ',
      '88:12': 'فِيهَا',
      '89:28': 'رَبِّكِ',
      '104:7': 'ٱلَّتِى',
      '44:34': 'هَٰٓؤُلَآءِ',
      '90:18': 'أُو۟لَٰٓئِكَ',
      '38:68': 'أَنتُمْ',
      '68:27': 'نَحْنُ',
      '56:45': 'قَبْلَ',
      '38:88': 'بَعْدَ',
      '81:2': 'ٱلنُّجُومُ',
      '77:10': 'ٱلْجِبَالُ',
      '98:3': 'قَيِّمَةٌ',
      '88:13': 'مَّرْفُوعَةٌ',
      '55:50': 'عَيْنَانِ',
      '55:19': 'ٱلْبَحْرَيْنِ',
      '15:44': 'سَبْعَةُ',
      '11:65': 'ثَلَٰثَةَ',
      '71:15': 'سَبْعَ',
      '89:2': 'عَشْرٍ',
      '55:26': 'كُلُّ',
      '15:17': 'كُلِّ',
      '36:63': 'جَهَنَّمُ',
      '21:60': 'إِبْرَٰهِيمُ',
      '37:109': 'إِبْرَٰهِيمَ',
      '20:24': 'فِرْعَوْنَ',
      // Kitab 2
      '94:6': 'إِنَّ',
      '103:2': 'إِنَّ',
      '88:22': 'لَّسْتَ',
      '95:8': 'أَلَيْسَ',
      '50:16': 'أَقْرَبُ',
      '87:17': 'وَأَبْقَىٰٓ',
      // Kitab 2, bölmə 2–10
      '7:23': 'ظَلَمْنَآ',
      '54:49': 'خَلَقْنَٰهُ',
      '17:81': 'جَآءَ',
      '3:181': 'سَمِعَ',
      '17:102': 'لَأَظُنُّكَ',
      '18:18': 'وَتَحْسَبُهُمْ',
      '78:21': 'كَانَتْ',
      '71:10': 'كَانَ',
      '54:11': 'فَفَتَحْنَآ',
      '21:60@1': 'سَمِعْنَا',
      '26:78': 'خَلَقَنِى',
      '20:46': 'إِنَّنِى',
      '20:46@5': 'أَسْمَعُ',
      '1:5': 'نَعْبُدُ',
      '102:3': 'سَوْفَ',
      '87:6': 'سَنُقْرِئُكَ',
      '19:30': 'إِنِّى',
      '96:14': 'بِأَنَّ',
      '109:2': 'تَعْبُدُونَ',
      '16:74': 'تَعْلَمُونَ',
      '96:3': 'ٱقْرَأْ',
      '20:24@0': 'ٱذْهَبْ',
      '93:9': 'تَقْهَرْ',
      '31:13': 'تُشْرِكْ',
      '20:22': 'بَيْضَآءَ',
      '2:18': 'عُمْىٌ',
      '4:28': 'أَن',
      '19:92': 'أَن',
      '112:3': 'يَلِدْ',
      '106:3@0': 'فَلْيَعْبُدُوا۟',
      '18:67': 'لَن',
      '90:5': 'يَقْدِرَ',
      '55:62': 'جَنَّتَانِ',
      '90:8': 'عَيْنَيْنِ',
      '112:3@0': 'لَمْ',
      '38:8': 'لَّمَّا',
      '2:24': 'وَلَن',
      '3:92': 'تُنفِقُوا۟',
      '2:5': 'ٱلْمُفْلِحُونَ',
      '2:153': 'ٱلصَّٰبِرِينَ',
      '12:4': 'أَحَدَ',
      '74:30': 'تِسْعَةَ',
      '101:4': 'يَكُونُ',
      '26:75': 'كُنتُمْ',
      '70:10': 'يَسْـَٔلُ',
      '27:16': 'وَوَرِثَ',
      '71:10@0': 'فَقُلْتُ',
      '72:19': 'قَامَ',
      '54:10': 'فَدَعَا',
      '72:20': 'أَدْعُوا۟',
      '53:2': 'ضَلَّ',
      '21:83': 'مَسَّنِىَ',
      '20:43': 'ٱذْهَبَآ',
      '55:13': 'تُكَذِّبَانِ',
      '44:2': 'ٱلْمُبِينِ',
      '2:203': 'مَّعْدُودَٰتٍ',
    };
    for (final l in course) {
      for (final r in l.quranRefs) {
        final a = q.ayah(r.surah, r.ayah);
        expect(a, isNotNull, reason: r.ref);
        expect(a!.wbw, isNotNull, reason: '${r.ref} sözbəsöz yoxdur');
        expect(r.highlight, inInclusiveRange(0, a.words.length - 1));
        // Eyni ayə başqa dərsdə başqa sözlə: açar 's:a@vurğu'.
        expect(
          a.words[r.highlight],
          expectedWords['${r.ref}@${r.highlight}'] ?? expectedWords[r.ref],
          reason: r.ref,
        );
      }
    }
  });

  test('dərsdəki ayələrin qiraət və söz səsləri app-a qoşulub', () async {
    final q = await QuranRepo.load();
    for (final r in [for (final l in course) ...l.quranRefs]) {
      final a = q.ayah(r.surah, r.ayah)!;
      expect(
        File(AppAudio.ayahAsset(r.surah, r.ayah)).existsSync(),
        isTrue,
        reason: r.ref,
      );
      for (var w = 1; w <= a.words.length; w++) {
        expect(
          File(AppAudio.wordAsset(r.surah, r.ayah, w)).existsSync(),
          isTrue,
          reason: '${r.ref}:$w',
        );
      }
    }
  });
}
