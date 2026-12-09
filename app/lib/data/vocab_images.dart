// AVTOMATİK YARADILIB — əl ilə dəyişmə.
// Mənbə: content/vocab_images/manifest.json
// Yenidən yarat: python3 content/tools/build_vocab_images.py

/// Lüğət sözünün şəkli: vocab id → asset yolu.
/// `// yoxla` — Gemini şəkli insan yoxlaması üçün işarələyib (needs_audit).
const vocabImages = <String, String>{
  'lex:ab': 'assets/vocab/ab.jpg', // أَبٌ · yoxla
  'lex:abyad': 'assets/vocab/abyad.jpg', // أَبْيَضُ
  'lex:ahmar': 'assets/vocab/ahmar.jpg', // أَحْمَرُ
  'lex:ahsan': 'assets/vocab/ahsan.jpg', // أَحْسَنُ
  'lex:akbar': 'assets/vocab/akbar.jpg', // أَكْبَرُ
  'lex:akh': 'assets/vocab/akh.jpg', // أَخٌ · yoxla
  'lex:akhdar': 'assets/vocab/akhdar.jpg', // أَخْضَرُ
  'lex:ala': 'assets/vocab/ala.jpg', // عَلَى
  'lex:alim': 'assets/vocab/alim.jpg', // عَالِمٌ · yoxla
  'lex:amama': 'assets/vocab/amama.jpg', // أَمَامَ
  'lex:arbaah': 'assets/vocab/arbaah.jpg', // أَرْبَعَةٌ · yoxla
  'lex:ard': 'assets/vocab/ard.jpg', // أَرْضٌ
  'lex:asfar': 'assets/vocab/asfar.jpg', // أَصْفَرُ
  'lex:asharah': 'assets/vocab/asharah.jpg', // عَشَرَةٌ · yoxla
  'lex:aswad': 'assets/vocab/aswad.jpg', // أَسْوَدُ
  'lex:ayah': 'assets/vocab/ayah.jpg', // آيَةٌ · yoxla
  'lex:ayn': 'assets/vocab/ayn.jpg', // عَيْنٌ · yoxla
  'lex:azim': 'assets/vocab/azim.jpg', // عَظِيمٌ
  'lex:bab': 'assets/vocab/bab.jpg', // بَابٌ
  'lex:bad': 'assets/vocab/bad.jpg', // بَعْضُ
  'lex:bada': 'assets/vocab/bada.jpg', // بَعْدَ
  'lex:bahr': 'assets/vocab/bahr.jpg', // بَحْرٌ
  'lex:baid': 'assets/vocab/baid.jpg', // بَعِيدٌ
  'lex:balad': 'assets/vocab/balad.jpg', // بَلَدٌ · yoxla
  'lex:bayt': 'assets/vocab/bayt.jpg', // بَيْتٌ
  'lex:bint': 'assets/vocab/bint.jpg', // بِنْتٌ · yoxla
  'lex:dakhala': 'assets/vocab/dakhala.jpg', // دَخَلَ
  'lex:darajah': 'assets/vocab/darajah.jpg', // دَرَجَةٌ
  'lex:dhahaba': 'assets/vocab/dhahaba.jpg', // ذَهَبَ
  'lex:dunya': 'assets/vocab/dunya.jpg', // دُنْيَا
  'lex:fajr': 'assets/vocab/fajr.jpg', // فَجْرٌ
  'lex:faqir': 'assets/vocab/faqir.jpg', // فَقِيرٌ
  'lex:fi': 'assets/vocab/fi.jpg', // فِي
  'lex:ghani': 'assets/vocab/ghani.jpg', // غَنِيٌّ · yoxla
  'lex:ghurfah': 'assets/vocab/ghurfah.jpg', // غُرْفَةٌ
  'lex:hadith': 'assets/vocab/hadith.jpg', // حَدِيثٌ · yoxla
  'lex:hajar': 'assets/vocab/hajar.jpg', // حَجَرٌ
  'lex:hakim': 'assets/vocab/hakim.jpg', // حَكِيمٌ
  'lex:haqq': 'assets/vocab/haqq.jpg', // حَقٌّ
  'lex:hikmah': 'assets/vocab/hikmah.jpg', // حِكْمَةٌ · yoxla
  'lex:himar': 'assets/vocab/himar.jpg', // حِمَارٌ · yoxla
  'lex:huda': 'assets/vocab/huda.jpg', // هُدًى
  'lex:ibn': 'assets/vocab/ibn.jpg', // ابْنٌ · yoxla
  'lex:ila': 'assets/vocab/ila.jpg', // إِلَى
  'lex:ilm': 'assets/vocab/ilm.jpg', // عِلْمٌ · yoxla
  'lex:imraah': 'assets/vocab/imraah.jpg', // امْرَأَةٌ · yoxla
  'lex:inda': 'assets/vocab/inda.jpg', // عِنْدَ
  'lex:ithnan': 'assets/vocab/ithnan.jpg', // اثْنَانِ · yoxla
  'lex:jabal': 'assets/vocab/jabal.jpg', // جَبَلٌ
  'lex:jadid': 'assets/vocab/jadid.jpg', // جَدِيدٌ
  'lex:jamal': 'assets/vocab/jamal.jpg', // جَمَلٌ · yoxla
  'lex:jamil': 'assets/vocab/jamil.jpg', // جَمِيلٌ
  'lex:jannah': 'assets/vocab/jannah.jpg', // جَنَّةٌ
  'lex:kabir': 'assets/vocab/kabir.jpg', // كَبِيرٌ
  'lex:kalimah': 'assets/vocab/kalimah.jpg', // كَلِمَةٌ · yoxla
  'lex:karim': 'assets/vocab/karim.jpg', // كَرِيمٌ
  'lex:kathir': 'assets/vocab/kathir.jpg', // كَثِيرٌ
  'lex:khalfa': 'assets/vocab/khalfa.jpg', // خَلْفَ
  'lex:khamsah': 'assets/vocab/khamsah.jpg', // خَمْسَةٌ · yoxla
  'lex:kharaja': 'assets/vocab/kharaja.jpg', // خَرَجَ
  'lex:khayr': 'assets/vocab/khayr.jpg', // خَيْرٌ
  'lex:kitab': 'assets/vocab/kitab.jpg', // كِتَابٌ · yoxla
  'lex:kull': 'assets/vocab/kull.jpg', // كُلُّ
  'lex:lawn': 'assets/vocab/lawn.jpg', // لَوْنٌ
  'lex:layl': 'assets/vocab/layl.jpg', // لَيْلٌ
  'lex:libas': 'assets/vocab/libas.jpg', // لِبَاسٌ
  'lex:lughah': 'assets/vocab/lughah.jpg', // لُغَةٌ · yoxla
  'lex:ma': 'assets/vocab/ma.jpg', // مَاءٌ
  'lex:maa': 'assets/vocab/maa.jpg', // مَعَ
  'lex:madinah': 'assets/vocab/madinah.jpg', // مَدِينَةٌ
  'lex:makkah': 'assets/vocab/makkah.jpg', // مَكَّةُ
  'lex:mal': 'assets/vocab/mal.jpg', // مَالٌ · yoxla
  'lex:malik': 'assets/vocab/malik.jpg', // مَلِكٌ
  'lex:marfu': 'assets/vocab/marfu.jpg', // مَرْفُوعٌ
  'lex:masjid': 'assets/vocab/masjid.jpg', // مَسْجِدٌ
  'lex:miftah': 'assets/vocab/miftah.jpg', // مِفْتَاحٌ
  'lex:min': 'assets/vocab/min.jpg', // مِنْ
  'lex:misr': 'assets/vocab/misr.jpg', // مِصْرُ
  'lex:mumin': 'assets/vocab/mumin.jpg', // مُؤْمِنٌ
  'lex:muslim': 'assets/vocab/muslim.jpg', // مُسْلِمٌ
  'lex:mutahhar': 'assets/vocab/mutahhar.jpg', // مُطَهَّرٌ
  'lex:nahar': 'assets/vocab/nahar.jpg', // نَهَرٌ
  'lex:nahar_day': 'assets/vocab/nahar_day.jpg', // نَهَارٌ
  'lex:najm': 'assets/vocab/najm.jpg', // نَجْمٌ
  'lex:naqah': 'assets/vocab/naqah.jpg', // نَاقَةٌ · yoxla
  'lex:nar': 'assets/vocab/nar.jpg', // نَارٌ
  'lex:nas': 'assets/vocab/nas.jpg', // نَاسٌ · yoxla
  'lex:nasr': 'assets/vocab/nasr.jpg', // نَصْرٌ
  'lex:nimah': 'assets/vocab/nimah.jpg', // نِعْمَةٌ
  'lex:nur': 'assets/vocab/nur.jpg', // نُورٌ
  'lex:qabla': 'assets/vocab/qabla.jpg', // قَبْلَ
  'lex:qadim': 'assets/vocab/qadim.jpg', // قَدِيمٌ
  'lex:qalam': 'assets/vocab/qalam.jpg', // قَلَمٌ
  'lex:qalb': 'assets/vocab/qalb.jpg', // قَلْبٌ
  'lex:qalil': 'assets/vocab/qalil.jpg', // قَلِيلٌ
  'lex:qamar': 'assets/vocab/qamar.jpg', // قَمَرٌ
  'lex:qarib': 'assets/vocab/qarib.jpg', // قَرِيبٌ
  'lex:qaryah': 'assets/vocab/qaryah.jpg', // قَرْيَةٌ
  'lex:qasr': 'assets/vocab/qasr.jpg', // قَصْرٌ
  'lex:qawm': 'assets/vocab/qawm.jpg', // قَوْمٌ · yoxla
  'lex:qayyim': 'assets/vocab/qayyim.jpg', // قَيِّمٌ
  'lex:rahmah': 'assets/vocab/rahmah.jpg', // رَحْمَةٌ
  'lex:rajul': 'assets/vocab/rajul.jpg', // رَجُلٌ · yoxla
  'lex:rijl': 'assets/vocab/rijl.jpg', // رِجْلٌ
  'lex:saa': 'assets/vocab/saa.jpg', // سَاعَةٌ · yoxla
  'lex:sabah': 'assets/vocab/sabah.jpg', // سَبْعَةٌ · yoxla
  'lex:sabil': 'assets/vocab/sabil.jpg', // سَبِيلٌ
  'lex:safinah': 'assets/vocab/safinah.jpg', // سَفِينَةٌ
  'lex:saghir': 'assets/vocab/saghir.jpg', // صَغِيرٌ
  'lex:sahib': 'assets/vocab/sahib.jpg', // صَاحِبٌ
  'lex:salah': 'assets/vocab/salah.jpg', // صَلَاةٌ
  'lex:salam': 'assets/vocab/salam.jpg', // سَلَامٌ
  'lex:salih': 'assets/vocab/salih.jpg', // صَالِحٌ
  'lex:sama': 'assets/vocab/sama.jpg', // سَمَاءٌ
  'lex:sanah': 'assets/vocab/sanah.jpg', // سَنَةٌ
  'lex:sarir': 'assets/vocab/sarir.jpg', // سَرِيرٌ
  'lex:shahar': 'assets/vocab/shahar.jpg', // شَهْرٌ · yoxla
  'lex:shajarah': 'assets/vocab/shajarah.jpg', // شَجَرَةٌ
  'lex:shams': 'assets/vocab/shams.jpg', // شَمْسٌ
  'lex:sirat': 'assets/vocab/sirat.jpg', // صِرَاطٌ
  'lex:sittah': 'assets/vocab/sittah.jpg', // سِتَّةٌ · yoxla
  'lex:suq': 'assets/vocab/suq.jpg', // سُوقٌ
  'lex:taam': 'assets/vocab/taam.jpg', // طَعَامٌ
  'lex:tahta': 'assets/vocab/tahta.jpg', // تَحْتَ
  'lex:tariq': 'assets/vocab/tariq.jpg', // طَرِيقٌ
  'lex:thalathah': 'assets/vocab/thalathah.jpg', // ثَلَاثَةٌ · yoxla
  'lex:thamaniyah': 'assets/vocab/thamaniyah.jpg', // ثَمَانِيَةٌ · yoxla
  'lex:thamar': 'assets/vocab/thamar.jpg', // ثَمَرٌ
  'lex:tisah': 'assets/vocab/tisah.jpg', // تِسْعَةٌ · yoxla
  'lex:udhun': 'assets/vocab/udhun.jpg', // أُذُنٌ · yoxla
  'lex:uhibbu': 'assets/vocab/uhibbu.jpg', // أُحِبُّ
  'lex:ukht': 'assets/vocab/ukht.jpg', // أُخْتٌ · yoxla
  'lex:umm': 'assets/vocab/umm.jpg', // أُمٌّ · yoxla
  'lex:wahid': 'assets/vocab/wahid.jpg', // وَاحِدٌ · yoxla
  'lex:walad': 'assets/vocab/walad.jpg', // وَلَدٌ · yoxla
  'lex:wasi': 'assets/vocab/wasi.jpg', // وَاسِعٌ
  'lex:yad': 'assets/vocab/yad.jpg', // يَدٌ
  'lex:yawm': 'assets/vocab/yawm.jpg', // يَوْمٌ
  'lex:zulmah': 'assets/vocab/zulmah.jpg', // ظُلْمَةٌ
};
