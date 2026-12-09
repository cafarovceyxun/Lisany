// Məzmun modelinin sinifləri və dərs siyahısı. Dərslərin özü: course.dart.

class Example {
  final String id, ar, az, voice; // voice: 'm' (sual) | 'f' (cavab)
  const Example(this.id, this.ar, this.az, this.voice);
}

class Vocab {
  final String id, ar, az, root;
  final String? plural;

  /// Quranda təxmini işlənmə sayı (content/tools/quran_counts.py).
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

/// Kitab 1-in dərs sayı. Kitab 2-nin dərsləri ümumi nömrə ilə davam edir
/// (Kitab 2 · Dərs 1 = n 24): irəliləyiş, səhvlər və təmrin id-ləri (`q24_01`)
/// bu ümumi nömrə ilə saxlanır, ekranda isə kitab daxilindəki nömrə göstərilir.
const book1Lessons = 23;

/// Dərsin kitabı (1 və ya 2).
int bookOf(int n) => n <= book1Lessons ? 1 : 2;

/// Kitab daxilindəki nömrə (Mədinə kitabındakı dərs nömrəsi).
int lessonInBook(int n) => n <= book1Lessons ? n : n - book1Lessons;

/// Ekrandakı ad: Kitab 1 → "Dərs 5", Kitab 2 → "Kitab 2 · Dərs 1".
String lessonLabel(int n) =>
    bookOf(n) == 1 ? 'Dərs $n' : 'Kitab ${bookOf(n)} · Dərs ${lessonInBook(n)}';

/// Hazır dərslərin mövzuları (Mədinə metodu ardıcıllığı): Kitab 1 — 23 dərs,
/// Kitab 2 — hazır olan dərslər.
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
];

const quranTotalWords = 77429;

final _harakat = RegExp('[ؐ-ًؚ-ٰٟۖ-ۭ]');

/// Hərəkələri silir. YALNIZ dərs mətni üçün — Quran mətninə tətbiq edilmir.
String stripHarakat(String s) => s.replaceAll(_harakat, '');
