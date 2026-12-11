// Məzmun modelinin sinifləri və dərs siyahısı. Dərslərin özü: course.dart.

class Example {
  final String id, ar, az, voice; // voice: 'm' (sual) | 'f' (cavab)
  const Example(this.id, this.ar, this.az, this.voice);
}

class Vocab {
  final String id, ar, az, root;
  final String? plural;

  /// Quranda işlənmə sayı — Quranic Arabic Corpus-dan (content/quran_counts.json,
  /// content/tools/quran_corpus_counts.py). Əl ilə dəyişmə.
  final int quranCount;
  const Vocab(
    this.id,
    this.ar,
    this.az,
    this.root,
    this.quranCount, {
    this.plural,
  });
}

/// Quran istinadı: mətn heç vaxt burada yazılmır — `QuranRepo`-dan surə:ayə ilə gəlir.
class QuranRef {
  final int surah, ayah;
  final String surahAz;
  final int highlight; // 0-based söz indeksi
  const QuranRef(this.surah, this.ayah, this.surahAz, this.highlight);
  String get ref => '$surah:$ayah';
}

/// `open` — müəllim baxışında ardıcıllıqdan kənar açılmış dərs (hələ keçilməyib).
enum LessonStatus { done, current, open, locked }

class LessonInfo {
  final int n;
  final String? ar, az;
  const LessonInfo(this.n, [this.ar, this.az]);
}

/// Kitab 1-in dərs sayı. Sonrakı kitabların dərsləri ümumi nömrə ilə davam edir
/// (Kitab 2 · Dərs 1 = n 24): irəliləyiş, səhvlər və təmrin id-ləri (`q24_01`)
/// bu ümumi nömrə ilə saxlanır, ekranda isə kitab daxilindəki nömrə göstərilir.
const book1Lessons = 23;

/// Hər kitabın ilk dərsinin ümumi nömrəsi (Kitab 1 → 1, Kitab 2 → 24, …).
const bookFirstLesson = [1, book1Lessons + 1, 55, 72];

/// Dərsin kitabı (1..4).
int bookOf(int n) {
  var b = 1;
  for (var i = 1; i < bookFirstLesson.length; i++) {
    if (n >= bookFirstLesson[i]) b = i + 1;
  }
  return b;
}

/// Kitab daxilindəki nömrə (Mədinə kitabındakı dərs nömrəsi).
int lessonInBook(int n) => n - bookFirstLesson[bookOf(n) - 1] + 1;

/// Ekrandakı ad: Kitab 1 → "Dərs 5", sonrakılar → "Kitab 2 · Dərs 1".
String lessonLabel(int n) =>
    bookOf(n) == 1 ? 'Dərs $n' : 'Kitab ${bookOf(n)} · Dərs ${lessonInBook(n)}';

/// Hazır dərslərin mövzuları (Mədinə metodu ardıcıllığı): Kitab 1 — 23 dərs,
/// Kitab 2 — 31, Kitab 3 — 17, Kitab 4 — 17 dərs.
const lessons = <LessonInfo>[
  LessonInfo(1, 'هَذَا', 'Bu — yaxın üçün işarə'),
  LessonInfo(2, 'ذَلِكَ', 'O — uzaq üçün işarə'),
  LessonInfo(3, 'الـ', 'Müəyyənlik artikli'),
  LessonInfo(4, 'حُرُوفُ الْجَرِّ', 'Ön qoşmalar'),
  LessonInfo(5, 'الإِضَافَةُ', 'İzafət'),
  LessonInfo(6, 'هَذِهِ', 'Qadın cinsi'),
  LessonInfo(7, 'تِلْكَ', 'Uzaq işarə (qadın)'),
  LessonInfo(8, 'الْبَدَلُ', 'İşarə + الـ və məkan'),
  LessonInfo(9, 'النَّعْتُ', 'Sifət və الَّذِي'),
  LessonInfo(10, 'الضَّمَائِرُ الْمُتَّصِلَةُ', 'Mənsubiyyət şəkilçiləri'),
  LessonInfo(11, 'فِيهِ / أُحِبُّ', 'Ön qoşma + əvəzlik'),
  LessonInfo(12, 'أَنْتِ وَالَّتِي', 'Qadına müraciət'),
  LessonInfo(13, 'الْجَمْعُ', 'Cəm və هَؤُلَاءِ'),
  LessonInfo(14, 'أَنْتُمْ وَنَحْنُ', 'Cəm əvəzlikləri və أَيُّ'),
  LessonInfo(15, 'أَنْتُنَّ / قَبْلَ وَبَعْدَ', 'Qadın cəmi və zaman'),
  LessonInfo(16, 'غَيْرُ الْعَاقِلِ', 'Cansız cəm qaydası'),
  LessonInfo(17, 'صِفَةُ غَيْرِ الْعَاقِلِ', 'Cansız cəm və sifət'),
  LessonInfo(18, 'الْمُثَنَّى', 'İkili say və كَمْ'),
  LessonInfo(19, 'الْأَعْدَادُ ٣–١٠', 'Saylar 3–10 (kişi)'),
  LessonInfo(20, 'الْأَعْدَادُ لِلْمُؤَنَّثِ', 'Saylar 3–10 (qadın)'),
  LessonInfo(21, 'كُلُّ وَبَعْضُ', 'Oxu mətni və təkrar'),
  LessonInfo(22, 'الْمَمْنُوعُ مِنَ الصَّرْفِ', 'Qeyri-münsərif isimlər'),
  LessonInfo(23, 'جَرُّ الْمَمْنُوعِ', 'Qeyri-münsərifin cərr halı'),
  // Kitab 2
  LessonInfo(24, 'إِنَّ وَأَخَوَاتُهَا', 'إِنَّ və bacıları'),
  LessonInfo(25, 'لَيْسَ', 'İnkar feli لَيْسَ'),
  LessonInfo(26, 'اسْمُ التَّفْضِيلِ', 'Müqayisə dərəcəsi (أَفْعَلُ)'),
  LessonInfo(27, 'الْفِعْلُ الْمَاضِي', 'Keçmiş zaman feli'),
  LessonInfo(28, 'الْجُمْلَةُ الْفِعْلِيَّةُ', 'Feli cümlə: fail və məful'),
  LessonInfo(29, 'ظَنَّ', 'ظَنَّ: iki məful'),
  LessonInfo(30, 'كَانَ', 'كَانَ — «idi» feli'),
  LessonInfo(31, 'تَصْرِيفُ الْمَاضِي', 'Keçmiş zamanın hallanması'),
  LessonInfo(32, 'نُونُ الْوِقَايَةِ', 'Qoruyucu nun'),
  LessonInfo(33, 'الْمُضَارِعُ', 'Muzari feli'),
  LessonInfo(34, 'سَ وَسَوْفَ', 'Gələcək zaman: سَـ və سَوْفَ'),
  LessonInfo(35, 'إِنَّ وَأَنَّ', 'إِنَّ və أَنَّ'),
  LessonInfo(36, 'تَصْرِيفُ الْمُضَارِعِ', 'Muzarinin hallanması'),
  LessonInfo(37, 'فِعْلُ الْأَمْرِ', 'Əmr feli'),
  LessonInfo(38, 'لَا النَّاهِيَةُ', 'Muzari ədatları, qadağa'),
  LessonInfo(39, 'فَعْلَاءُ وَفُعْلٌ', 'Rəng sifətləri'),
  LessonInfo(40, 'أَنْ وَالْمَصْدَرُ', 'أَنْ və məsdər'),
  LessonInfo(41, 'نَصْبُ الْمُضَارِعِ وَجَزْمُهُ', 'Muzarinin nasb və cəzmi'),
  LessonInfo(42, 'لَنْ', 'لَنْ — gələcəkdə inkar'),
  LessonInfo(43, 'إِعْرَابُ الْمُثَنَّى', 'Təsniyənin hallanması'),
  LessonInfo(44, 'لَمْ وَلَمَّا', 'لَمْ və لَمَّا'),
  LessonInfo(45, 'حَالَاتُ الْمُضَارِعِ', 'Muzarinin üç halı'),
  LessonInfo(46, 'جَمْعُ الْمُذَكَّرِ السَّالِمِ', 'Düzgün kişi cəmi'),
  LessonInfo(47, 'الْأَعْدَادُ ١١–٩٠', 'Saylar 11–90'),
  LessonInfo(48, 'يَكُونُ وَمَا زَالَ', 'كَانَ-ın zamanları, مَا زَالَ'),
  LessonInfo(49, 'الْمَهْمُوزُ وَالْمِثَالُ', 'Məhmuz və misal fellər'),
  LessonInfo(50, 'الْفِعْلُ الْأَجْوَفُ', 'Əcvəf (boş) fellər'),
  LessonInfo(51, 'الْفِعْلُ النَّاقِصُ', 'Naqis fellər'),
  LessonInfo(52, 'الْفِعْلُ الْمُضَاعَفُ', 'Muzaaf (qoşa hərfli) fellər'),
  LessonInfo(53, 'الْمُثَنَّى فِي الْفِعْلِ', 'Fellər təsniyədə'),
  LessonInfo(54, 'النَّعْتُ وَالْمَنْعُوتُ', 'Sifət uzlaşması'),
  // Kitab 3
  LessonInfo(
    55,
    'الْمُعْرَبُ وَالْمَبْنِيُّ',
    'Hallanan və hallanmayan sözlər',
  ),
  LessonInfo(
    56,
    'وَاوُ الْحَالِ وَاسْمُ الْفِعْلِ',
    'Hal vavı, feli isimlər, لَدَى və son cəm',
  ),
  LessonInfo(
    57,
    'الْمَبْنِيُّ لِلْمَجْهُولِ',
    'Məchul fel, naib fail və nisbi sifət',
  ),
  LessonInfo(58, 'اسْمُ الْفَاعِلِ', 'İsmu fail (feli sifət) və Hicaz مَا'),
  LessonInfo(59, 'اسْمُ الْمَفْعُولِ', 'İsmu məful (keçmiş zaman feli sifəti)'),
  LessonInfo(
    60,
    'اسْمَا الزَّمَانِ وَالْمَكَانِ',
    'Zaman və məkan bildirən isimlər',
  ),
  LessonInfo(61, 'اسْمُ الْآلَةِ', 'Alət bildirən isimlər'),
  LessonInfo(
    62,
    'الْمَعْرِفَةُ وَالنَّكِرَةُ',
    'Müəyyənlik və qeyri-müəyyənlik (7 növ)',
  ),
  LessonInfo(
    63,
    'حَذْفُ النُّونِ لِلْإِضَافَةِ',
    'İzafətdə nun-un düşməsi, كِلَا və كِلْتَا',
  ),
  LessonInfo(
    64,
    'الْجُمْلَةُ وَأَنْوَاعُهَا',
    'Cümlə növləri və başlanğıc felləri',
  ),
  LessonInfo(
    65,
    'الْمُبْتَدَأُ وَالْخَبَرُ',
    'Mübtəda, xəbərin növləri və sırası',
  ),
  LessonInfo(
    66,
    'الْمَفْعُولُ فِيهِ (الظَّرْفُ)',
    'Zaman-məkan zərfləri və لَوْ şərt ədatı',
  ),
  LessonInfo(
    67,
    'جَوَازِمُ الْمُضَارِعِ',
    'Muzarini cəzm edən ədatlar və tələbin cavabı',
  ),
  LessonInfo(68, 'إِذَا الشَّرْطِيَّةُ', 'Şərt bildirən إِذَا və cavabda فَـ'),
  LessonInfo(
    69,
    'أَدَوَاتُ الشَّرْطِ الْجَازِمَةُ',
    'İki feli cəzm edən şərt ədatları və كَمْ',
  ),
  LessonInfo(
    70,
    'بَابُ فَعَّلَ وَالْمِيزَانُ الصَّرْفِيُّ',
    'Sarf meyarı (ف ع ل) və فَعَّلَ babı (II bab)',
  ),
  LessonInfo(
    71,
    'بَابُ أَفْعَلَ',
    'أَفْعَلَ babı (IV bab), أَوْشَكَ və لَامُ الِابْتِدَاءِ',
  ),
  // Kitab 4
  LessonInfo(
    72,
    'الْمُتَعَدِّي وَاللَّازِمُ',
    'Təsirli və təsirsiz fellər, təhzir və لَقَدْ',
  ),
  LessonInfo(
    73,
    'بَابُ فَاعَلَ',
    'فَاعَلَ babı (III bab), قَدْ və sürüşmüş لَـ',
  ),
  LessonInfo(
    74,
    'بَابُ تَفَعَّلَ',
    'تَفَعَّلَ babı (V bab), zaman لَمَّا və ixtisas',
  ),
  LessonInfo(
    75,
    'بَابُ تَفَاعَلَ وَلَا النَّافِيَةُ لِلْجِنْسِ',
    'تَفَاعَلَ babı (VI bab), cinsin inkarı لَا və bədəl',
  ),
  LessonInfo(
    76,
    'بَابُ انْفَعَلَ وَلَوْلَا',
    'انْفَعَلَ babı (VII bab), لَوْلَا və təğlib',
  ),
  LessonInfo(
    77,
    'بَابُ افْتَعَلَ وَصِيَغُ الْمُبَالَغَةِ',
    'افْتَعَلَ babı (VIII bab), ibdal və mübaliğə',
  ),
  LessonInfo(
    78,
    'بَابُ افْعَلَّ وَعَسَى',
    'اِفْعَلَّ / اِفْعَالَّ babları, رَأَى və عَسَى',
  ),
  LessonInfo(
    79,
    'بَابُ اسْتَفْعَلَ وَنَوَاصِبُ الْمُضَارِعِ',
    'اِسْتَفْعَلَ babı (X bab), كَيْ, إِذَنْ və جَعَلَ',
  ),
  LessonInfo(
    80,
    'الْفِعْلُ الرُّبَاعِيُّ وَالنِّدَاءُ',
    'Dördköklü (rubai) fellər, ayırıcı əvəzlik və nida',
  ),
  LessonInfo(
    81,
    'الضَّمَائِرُ وَأَقْسَامُهَا',
    'Şəxs əvəzlikləri: bariz, mustətir və إِيَّا',
  ),
  LessonInfo(
    82,
    'الْمَفْعُولُ الْمُطْلَقُ',
    'Məful mutlaq (sərbəst məful) və məsdər növləri',
  ),
  LessonInfo(
    83,
    'الْمَفْعُولُ لِأَجْلِهِ',
    'Səbəb məfulu, bağlayıcı لَا və təhdid ədatları',
  ),
  LessonInfo(
    84,
    'التَّمْيِيزُ وَالتَّعَجُّبُ',
    'Təmyiz (zat və nisbə) və təəccüb cümləsi',
  ),
  LessonInfo(
    85,
    'الْحَالُ وَالصِّفَةُ الْمُشَبَّهَةُ',
    'Hal (tərzi-hərəkət) və sifə müşəbbəhə',
  ),
  LessonInfo(
    86,
    'الِاسْتِثْنَاءُ',
    'İstisna (إِلَّا، غَيْرُ، سِوَى، خَلَا، عَدَا) və أَلَا',
  ),
  LessonInfo(
    87,
    'نُونُ التَّوْكِيدِ',
    'Fellərdə təkid nunu (نَّ / نْ) və بَلْ',
  ),
  LessonInfo(
    88,
    'الْمَمْنُوعُ مِنَ الصَّرْفِ',
    'Qeyri-münsərif isimlər: 1 və 2 illət sistemi',
  ),
];

const quranTotalWords = 77429;

final _harakat = RegExp('[ؐ-ًؚ-ٰٟۖ-ۭ]');

/// Hərəkələri silir. YALNIZ dərs mətni üçün — Quran mətninə tətbiq edilmir.
String stripHarakat(String s) => s.replaceAll(_harakat, '');
