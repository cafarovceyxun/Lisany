// AVTOMATİK YARADILIB — əl ilə dəyişmə.
// Mənbə: content/vocab_images/manifest.json
// Yenidən yarat: python3 content/tools/build_vocab_images.py

/// Lüğət sözünün şəkli: vocab id → asset yolu.
/// `// yoxla` — Gemini şəkli insan yoxlaması üçün işarələyib (needs_audit).
const vocabImages = <String, String>{
  'lex:ab': 'assets/vocab/ab.jpg', // أَبٌ · yoxla
  'lex:abyad': 'assets/vocab/abyad.jpg', // أَبْيَضُ
  'lex:ahada_ashar': 'assets/vocab/ahada_ashar.jpg', // أَحَدَ عَشَرَ
  'lex:ahmar': 'assets/vocab/ahmar.jpg', // أَحْمَرُ
  'lex:ahsan': 'assets/vocab/ahsan.jpg', // أَحْسَنُ
  'lex:akala': 'assets/vocab/akala.jpg', // أَكَلَ · yoxla
  'lex:akbar': 'assets/vocab/akbar.jpg', // أَكْبَرُ
  'lex:akh': 'assets/vocab/akh.jpg', // أَخٌ · yoxla
  'lex:akhdar': 'assets/vocab/akhdar.jpg', // أَخْضَرُ
  'lex:ala': 'assets/vocab/ala.jpg', // عَلَى
  'lex:alf': 'assets/vocab/alf.jpg', // أَلْفٌ
  'lex:alim': 'assets/vocab/alim.jpg', // عَالِمٌ · yoxla
  'lex:amama': 'assets/vocab/amama.jpg', // أَمَامَ
  'lex:arba': 'assets/vocab/arbaah.jpg', // أَرْبَعٌ
  'lex:arbaah': 'assets/vocab/arbaah.jpg', // أَرْبَعَةٌ
  'lex:arbaun': 'assets/vocab/arbaun.jpg', // أَرْبَعُونَ
  'lex:ard': 'assets/vocab/ard.jpg', // أَرْضٌ
  'lex:asa': 'assets/vocab/asa.jpg', // عَصًا
  'lex:asfar': 'assets/vocab/asfar.jpg', // أَصْفَرُ
  'lex:asharah': 'assets/vocab/asharah.jpg', // عَشَرَةٌ
  'lex:ashr': 'assets/vocab/asharah.jpg', // عَشْرٌ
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
  'lex:bana': 'assets/vocab/bana.jpg', // بَنَى · yoxla
  'lex:baydaa': 'assets/vocab/abyad.jpg', // بَيْضَاءُ
  'lex:bayt': 'assets/vocab/bayt.jpg', // بَيْتٌ
  'lex:bid': 'assets/vocab/abyad.jpg', // بِيضٌ
  'lex:bint': 'assets/vocab/bint.jpg', // بِنْتٌ · yoxla
  'lex:dakhala': 'assets/vocab/dakhala.jpg', // دَخَلَ
  'lex:darajah': 'assets/vocab/darajah.jpg', // دَرَجَةٌ
  'lex:dhahaba': 'assets/vocab/dhahaba.jpg', // ذَهَبَ
  'lex:dunya': 'assets/vocab/dunya.jpg', // دُنْيَا
  'lex:fajr': 'assets/vocab/fajr.jpg', // فَجْرٌ
  'lex:fakihatun': 'assets/vocab/fakihatun.jpg', // فَاكِهَةٌ
  'lex:faqir': 'assets/vocab/faqir.jpg', // فَقِيرٌ
  'lex:fataha': 'assets/vocab/fataha.jpg', // فَتَحَ · yoxla
  'lex:fi': 'assets/vocab/fi.jpg', // فِي
  'lex:ghani': 'assets/vocab/ghani.jpg', // غَنِيٌّ · yoxla
  'lex:ghurfah': 'assets/vocab/ghurfah.jpg', // غُرْفَةٌ
  'lex:hadiqa': 'assets/vocab/hadiqa.jpg', // حَدِيقَةٌ
  'lex:hadith': 'assets/vocab/hadith.jpg', // حَدِيثٌ · yoxla
  'lex:hajar': 'assets/vocab/hajar.jpg', // حَجَرٌ
  'lex:haqiba': 'assets/vocab/haqiba.jpg', // حَقِيبَةٌ
  'lex:haqq': 'assets/vocab/haqq.jpg', // حَقٌّ
  'lex:himar': 'assets/vocab/himar.jpg', // حِمَارٌ · yoxla
  'lex:hubb': 'assets/vocab/uhibbu.jpg', // حُبٌّ
  'lex:humr': 'assets/vocab/ahmar.jpg', // حُمْرٌ
  'lex:ibn': 'assets/vocab/ibn.jpg', // ابْنٌ · yoxla
  'lex:ila': 'assets/vocab/ila.jpg', // إِلَى
  'lex:ilm': 'assets/vocab/ilm.jpg', // عِلْمٌ · yoxla
  'lex:imraah': 'assets/vocab/imraah.jpg', // امْرَأَةٌ · yoxla
  'lex:inda': 'assets/vocab/inda.jpg', // عِنْدَ
  'lex:iqra': 'assets/vocab/qaraa.jpg', // اِقْرَأْ · yoxla
  'lex:ishrun': 'assets/vocab/ishrun.jpg', // عِشْرُونَ
  'lex:ithna_ashar': 'assets/vocab/ithna_ashar.jpg', // اثْنَا عَشَرَ
  'lex:ithnan': 'assets/vocab/ithnan.jpg', // اثْنَانِ
  'lex:jabal': 'assets/vocab/jabal.jpg', // جَبَلٌ
  'lex:jadid': 'assets/vocab/jadid.jpg', // جَدِيدٌ
  'lex:jamal': 'assets/vocab/jamal.jpg', // جَمَلٌ · yoxla
  'lex:jamil': 'assets/vocab/jamil.jpg', // جَمِيلٌ
  'lex:jannah': 'assets/vocab/jannah.jpg', // جَنَّةٌ
  'lex:kabir': 'assets/vocab/kabir.jpg', // كَبِيرٌ
  'lex:kalimah': 'assets/vocab/kalimah.jpg', // كَلِمَةٌ · yoxla
  'lex:kataba': 'assets/vocab/kataba.jpg', // كَتَبَ · yoxla
  'lex:kathir': 'assets/vocab/kathir.jpg', // كَثِيرٌ
  'lex:kawkab': 'assets/vocab/kawkab.jpg', // كَوْكَبٌ
  'lex:khalfa': 'assets/vocab/khalfa.jpg', // خَلْفَ
  'lex:khams': 'assets/vocab/khamsah.jpg', // خَمْسٌ
  'lex:khamsah': 'assets/vocab/khamsah.jpg', // خَمْسَةٌ
  'lex:kharaja': 'assets/vocab/kharaja.jpg', // خَرَجَ
  'lex:khayr': 'assets/vocab/khayr.jpg', // خَيْرٌ
  'lex:khudr': 'assets/vocab/akhdar.jpg', // خُضْرٌ
  'lex:kitab': 'assets/vocab/kitab.jpg', // كِتَابٌ · yoxla
  'lex:kull': 'assets/vocab/kull.jpg', // كُلُّ
  'lex:kutayyib': 'assets/vocab/kutayyib.jpg', // كُتَيِّبٌ
  'lex:lawn': 'assets/vocab/lawn.jpg', // لَوْنٌ
  'lex:layl': 'assets/vocab/layl.jpg', // لَيْلٌ
  'lex:libas': 'assets/vocab/libas.jpg', // لِبَاسٌ
  'lex:lughah': 'assets/vocab/lughah.jpg', // لُغَةٌ · yoxla
  'lex:lulu': 'assets/vocab/lulu.jpg', // لُؤْلُؤٌ
  'lex:ma': 'assets/vocab/ma.jpg', // مَاءٌ
  'lex:maa': 'assets/vocab/maa.jpg', // مَعَ
  'lex:madinah': 'assets/vocab/madinah.jpg', // مَدِينَةٌ
  'lex:maghrib': 'assets/vocab/maghrib.jpg', // مَغْرِبٌ
  'lex:makkah': 'assets/vocab/makkah.jpg', // مَكَّةُ
  'lex:mal': 'assets/vocab/mal.jpg', // مَالٌ · yoxla
  'lex:malik': 'assets/vocab/malik.jpg', // مَلِكٌ
  'lex:marfu': 'assets/vocab/marfu.jpg', // مَرْفُوعٌ
  'lex:marid': 'assets/vocab/marid.jpg', // مَرِيضٌ · yoxla
  'lex:mashriq': 'assets/vocab/mashriq.jpg', // مَشْرِقٌ
  'lex:masjid': 'assets/vocab/masjid.jpg', // مَسْجِدٌ
  'lex:matar': 'assets/vocab/matar.jpg', // مَطَرٌ
  'lex:mia': 'assets/vocab/mia.jpg', // مِائَةٌ
  'lex:miftah': 'assets/vocab/miftah.jpg', // مِفْتَاحٌ
  'lex:miknasa': 'assets/vocab/miknasa.jpg', // مِكْنَسَةٌ
  'lex:min': 'assets/vocab/min.jpg', // مِنْ
  'lex:minshar': 'assets/vocab/minshar.jpg', // مِنْشَارٌ
  'lex:mirah': 'assets/vocab/mirah.jpg', // مِرْآةٌ
  'lex:misbah': 'assets/vocab/misbah.jpg', // مِصْبَاحٌ
  'lex:misr': 'assets/vocab/misr.jpg', // مِصْرُ
  'lex:mistara': 'assets/vocab/mistara.jpg', // مِسْطَرَةٌ
  'lex:mizan': 'assets/vocab/mizan.jpg', // مِيزَانٌ
  'lex:mutahhar': 'assets/vocab/mutahhar.jpg', // مُطَهَّرٌ
  'lex:nahar': 'assets/vocab/nahar.jpg', // نَهَرٌ
  'lex:nahar_day': 'assets/vocab/nahar_day.jpg', // نَهَارٌ
  'lex:najm': 'assets/vocab/najm.jpg', // نَجْمٌ
  'lex:nakhl': 'assets/vocab/nakhl.jpg', // نَخْلٌ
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
  'lex:qandil': 'assets/vocab/qandil.jpg', // قِنْدِيلٌ
  'lex:qaraa': 'assets/vocab/qaraa.jpg', // قَرَأَ · yoxla
  'lex:qarib': 'assets/vocab/qarib.jpg', // قَرِيبٌ
  'lex:qaryah': 'assets/vocab/qaryah.jpg', // قَرْيَةٌ
  'lex:qasr': 'assets/vocab/qasr.jpg', // قَصْرٌ
  'lex:qawm': 'assets/vocab/qawm.jpg', // قَوْمٌ · yoxla
  'lex:rahmah': 'assets/vocab/rahmah.jpg', // رَحْمَةٌ
  'lex:rajaa': 'assets/vocab/rajaa.jpg', // رَجَعَ · yoxla
  'lex:rajul': 'assets/vocab/rajul.jpg', // رَجُلٌ · yoxla
  'lex:rama': 'assets/vocab/rama.jpg', // رَمَى · yoxla
  'lex:rijl': 'assets/vocab/rijl.jpg', // رِجْلٌ
  'lex:saa': 'assets/vocab/saa.jpg', // سَاعَةٌ · yoxla
  'lex:sab': 'assets/vocab/sabah.jpg', // سَبْعٌ
  'lex:sabah': 'assets/vocab/sabah.jpg', // سَبْعَةٌ
  'lex:sabil': 'assets/vocab/sabil.jpg', // سَبِيلٌ
  'lex:safinah': 'assets/vocab/safinah.jpg', // سَفِينَةٌ
  'lex:safraa': 'assets/vocab/asfar.jpg', // صَفْرَاءُ
  'lex:saghir': 'assets/vocab/saghir.jpg', // صَغِيرٌ
  'lex:sahib': 'assets/vocab/sahib.jpg', // صَاحِبٌ
  'lex:sahra': 'assets/vocab/sahra.jpg', // صَحْرَاءُ
  'lex:salah': 'assets/vocab/salah.jpg', // صَلَاةٌ
  'lex:salam': 'assets/vocab/salam.jpg', // سَلَامٌ
  'lex:sama': 'assets/vocab/sama.jpg', // سَمَاءٌ
  'lex:sanah': 'assets/vocab/sanah.jpg', // سَنَةٌ
  'lex:sarir': 'assets/vocab/sarir.jpg', // سَرِيرٌ
  'lex:shahar': 'assets/vocab/shahar.jpg', // شَهْرٌ · yoxla
  'lex:shajarah': 'assets/vocab/shajarah.jpg', // شَجَرَةٌ
  'lex:shams': 'assets/vocab/shams.jpg', // شَمْسٌ
  'lex:shariba': 'assets/vocab/shariba.jpg', // شَرِبَ · yoxla
  'lex:siraj': 'assets/vocab/misbah.jpg', // سِرَاجٌ
  'lex:sirat': 'assets/vocab/sirat.jpg', // صِرَاطٌ
  'lex:sitt': 'assets/vocab/sittah.jpg', // سِتٌّ
  'lex:sittah': 'assets/vocab/sittah.jpg', // سِتَّةٌ
  'lex:sud': 'assets/vocab/aswad.jpg', // سُودٌ
  'lex:suq': 'assets/vocab/suq.jpg', // سُوقٌ
  'lex:taam': 'assets/vocab/taam.jpg', // طَعَامٌ
  'lex:tafa': 'assets/vocab/tafa.jpg', // طَافَ · yoxla
  'lex:tahta': 'assets/vocab/tahta.jpg', // تَحْتَ
  'lex:tamr': 'assets/vocab/tamr.jpg', // تَمْرٌ
  'lex:tariq': 'assets/vocab/tariq.jpg', // طَرِيقٌ
  'lex:thalath': 'assets/vocab/thalathah.jpg', // ثَلَاثٌ
  'lex:thalathah': 'assets/vocab/thalathah.jpg', // ثَلَاثَةٌ
  'lex:thalathun': 'assets/vocab/thalathun.jpg', // ثَلَاثُونَ
  'lex:thamaniyah': 'assets/vocab/thamaniyah.jpg', // ثَمَانِيَةٌ
  'lex:thamar': 'assets/vocab/thamar.jpg', // ثَمَرٌ
  'lex:thaqil': 'assets/vocab/thaqil.jpg', // ثَقِيلٌ
  'lex:tisah': 'assets/vocab/tisah.jpg', // تِسْعَةٌ
  'lex:tisata_ashar': 'assets/vocab/tisata_ashar.jpg', // تِسْعَةَ عَشَرَ
  'lex:turab': 'assets/vocab/turab.jpg', // تُرَابٌ
  'lex:udhun': 'assets/vocab/udhun.jpg', // أُذُنٌ · yoxla
  'lex:uhibbu': 'assets/vocab/uhibbu.jpg', // أُحِبُّ
  'lex:ukht': 'assets/vocab/ukht.jpg', // أُخْتٌ · yoxla
  'lex:uktub': 'assets/vocab/kataba.jpg', // اُكْتُبْ · yoxla
  'lex:umm': 'assets/vocab/umm.jpg', // أُمٌّ · yoxla
  'lex:wahid': 'assets/vocab/wahid.jpg', // وَاحِدٌ
  'lex:walad': 'assets/vocab/walad.jpg', // وَلَدٌ · yoxla
  'lex:waraq': 'assets/vocab/waraq.jpg', // وَرَقٌ
  'lex:wasi': 'assets/vocab/wasi.jpg', // وَاسِعٌ
  'lex:yad': 'assets/vocab/yad.jpg', // يَدٌ
  'lex:yaftah': 'assets/vocab/fataha.jpg', // يَفْتَحُ · yoxla
  'lex:yaktub': 'assets/vocab/kataba.jpg', // يَكْتُبُ · yoxla
  'lex:yakul': 'assets/vocab/akala.jpg', // يَأْكُلُ · yoxla
  'lex:yaqra': 'assets/vocab/qaraa.jpg', // يَقْرَأُ · yoxla
  'lex:yarji': 'assets/vocab/rajaa.jpg', // يَرْجِعُ · yoxla
  'lex:yashrab': 'assets/vocab/shariba.jpg', // يَشْرَبُ · yoxla
  'lex:yawm': 'assets/vocab/yawm.jpg', // يَوْمٌ
  'lex:yuhibbu': 'assets/vocab/uhibbu.jpg', // يُحِبُّ
  'lex:zill': 'assets/vocab/zill.jpg', // ظِلٌّ
  'lex:zulmah': 'assets/vocab/zulmah.jpg', // ظُلْمَةٌ
};
