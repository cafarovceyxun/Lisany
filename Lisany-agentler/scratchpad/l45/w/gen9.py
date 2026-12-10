import json
D="/Users/macbook/Desktop/Lisany-agentler/scratchpad/l45/"
def C(i,label,p,opts,tr,hint,focus): return dict(id=i,kind="choice",label=label,promptAr=p,options=opts,answer=0,hint=hint,focus=focus,tr=tr)
def E(i,label,p,opts,tr,hint,focus): return dict(id=i,kind="ending",label=label,promptAr=p,options=opts,answer=0,hint=hint,focus=focus,tr=tr)
def L(i,p,opts,hint,focus): return dict(id=i,kind="listen",promptAr=p,options=opts,answer=0,hint=hint,focus=focus)
def O(i,az,opts,ans,hint,focus): return dict(id=i,kind="order",promptAz=az,options=opts,orderAnswer=ans,hint=hint,focus=focus)
def M(i,pairs): return dict(id=i,kind="match",pairs=pairs)
def P(i,label,az,opts,hint,focus,ar=None):
    d=dict(id=i,kind="pick",label=label,options=opts,answer=0,hint=hint,focus=focus)
    if ar: d["promptAr"]=ar
    else: d["promptAz"]=az
    return d
R={}
# ---------------- 50
l4=[
C("q50_46","Mən dedim","أَنَا ___ لِأَبِي: هَذَا الْجَمَلُ كَبِيرٌ.",["قُلْتُ","قَالَ","قَالُوا"],"Atama dedim: bu dəvə böyükdür.","أَنَا ilə 1-ci şəxs forması lazımdır: قَالَ → قُلْتُ (əlif düşür, ق-nin hərəkəsi damma olur).",["قُلْتُ","أَنَا","أَبٌ","جَمَلٌ","كَبِيرٌ"]),
E("q50_47","Mən qorxdum","أَنَا خِفْ___ مِنَ النَّارِ.",["تُ","تَ","تِ"],"Mən oddan qorxdum.","أَنَا üçün sonluq ـتُ-dir: خَافَ → خِفْتُ (əlif düşür, kəsrə gəlir).",["خَافَ","أَنَا","نَارٌ"]),
E("q50_48","Siz qalxdınız","أَنْتُمْ قُمْ___ فِي اللَّيْلِ.",["تُمْ","تُ","نَا"],"Siz gecə qalxdınız.","أَنْتُمْ üçün sonluq ـتُمْ-dir; sukunlu sonluqdan əvvəl əlif düşür: قُمْتُمْ.",["قَامَ","أَنْتُمْ","لَيْلٌ"]),
L("q50_49","قُلْنَا لِلْوَلَدِ: اُكْتُبْ هَذَا.",["Oğlana dedik: bunu yaz.","Oğlana dedim: bunu yaz.","Oğlan dedi: bunu yaz."],"قُلْنَا — ـنَا sonluğu «biz dedik» deməkdir.",["قُلْتُ","وَلَدٌ"]),
L("q50_50","مَاتَ الْمَلِكُ فِي الْقَصْرِ.",["Padşah sarayda öldü.","Padşah saraya girdi.","Padşah sarayda yaşayır."],"مَاتَ — «öldü»; 3-cü şəxsdə əlif qalır.",["مَاتَ","مَلِكٌ","قَصْرٌ"]),
O("q50_51","Anana nə dedin?",["مَاذَا","قُلْتَ","لِأُمِّكَ","قُلْتُ"],"مَاذَا قُلْتَ لِأُمِّكَ","«Sən dedin» ـتَ ilə: قُلْتَ. قُلْتُ «mən dedim» deməkdir.",["قُلْتُ","أُمٌّ"]),
O("q50_52","Mən köhnə evi satmadım.",["مَا","بِعْتُ","الْبَيْتَ","الْقَدِيمَ","بَاعَ"],"مَا بِعْتُ الْبَيْتَ الْقَدِيمَ","مَا + keçmiş fel inkar yaradır; «mən satdım» بِعْتُ-dir (بَاعَ → بِعْتُ).",["قُلْتُ","بَيْتٌ","قَدِيمٌ"]),
O("q50_53","Oğlan gecə qalxdımı?",["هَلْ","قَامَ","الْوَلَدُ","فِي","اللَّيْلِ","قُمْتُ"],"هَلْ قَامَ الْوَلَدُ فِي اللَّيْلِ","3-cü şəxs (oğlan) üçün əlif qalır: قَامَ. قُمْتُ «mən qalxdım» olardı.",["قَامَ","وَلَدٌ","لَيْلٌ"]),
M("q50_54",{"طَافَ":"dövrə vurdu","قَامَ":"qalxdı","يَقُولُ":"deyir","مَاتَ":"öldü"}),
P("q50_55","Ərəbcəsini seç","Sən (qadın) qalxdın",["قُمْتِ","قُمْتَ","قَامَتْ"],"«Sən (qadın)» üçün sonluq ـتِ-dir: قُمْتِ.",["قَامَ","أَنْتِ"]),
C("q50_56","Oğlan qorxdu","الْوَلَدُ ___ مِنَ الْبَحْرِ.",["خَافَ","خِفْتُ","خَافُوا"],"Oğlan dənizdən qorxdu.","3-cü şəxs təkdə (oğlan) əlif qalır: خَافَ.",["خَافَ","وَلَدٌ","بَحْرٌ"]),
C("q50_57","Mən qalxıram","أَنَا ___ فِي اللَّيْلِ.",["أَقُومُ","يَقُومُ","تَقُومُ"],"Mən gecə qalxıram.","أَنَا ilə muzari əvvəli أَ- olur: أَقُومُ.",["قَامَ","أَنَا","لَيْلٌ"]),
E("q50_58","Onlar dedilər","هُمْ قَالُ___: لَا.",["وا","تُ","نَ"],"Onlar dedilər: yox.","هُمْ üçün sonluq ـُوا-dır və əlif qalır: قَالُوا.",["قَالَ","هُمْ"]),
L("q50_59","خِفْتُ مِنَ الظُّلْمَةِ فِي اللَّيْلِ.",["Gecə qaranlıqdan qorxdum.","Gecə qaranlıqdan qorxdu.","Gecə qaranlıqda yatdım."],"خِفْتُ — ـتُ sonluğu 1-ci şəxsdir: «qorxdum».",["خَافَ","ظُلْمَةٌ","لَيْلٌ"]),
C("q50_60","Sən (qadın) dedin","أَنْتِ ___ لِأُمِّكِ: أَنَا فِي الْبَيْتِ.",["قُلْتِ","قُلْتَ","قَالَتْ"],"Sən anana dedin: Mən evdəyəm.","أَنْتِ (qadın) üçün sonluq ـتِ-dir: قُلْتِ.",["قُلْتُ","أَنْتِ","أُمٌّ","بَيْتٌ"]),
]
l5=[
C("q50_61","Satmaq","أَنْتُمْ ___ الْجَمَلَ وَنَحْنُ ___ الْحِمَارَ.",["بِعْتُمْ ... بِعْنَا","بِعْنَا ... بِعْتُمْ","بِعْتُ ... بِعْتَ"],"Siz dəvəni satdınız, biz isə eşşəyi satdıq.","أَنْتُمْ → بِعْتُمْ, نَحْنُ → بِعْنَا: sukunlu sonluqdan əvvəl əlif düşür və ب kəsrə alır.",["جَمَلٌ","حِمَارٌ","أَنْتُمْ","نَحْنُ"]),
C("q50_62","Qalxdı","إِنَّ الرَّجُلَ ___ فِي اللَّيْلِ.",["قَامَ","قَامَتْ","قُمْتُ"],"Həqiqətən, kişi gecə qalxdı.","إِنَّ-dən sonra isim mənsub olur (الرَّجُلَ), xəbər isə 3-cü şəxs kişi feli قَامَ-dır.",["إِنَّ","قَامَ","رَجُلٌ","لَيْلٌ"]),
C("q50_63","Satan kişi","الرَّجُلُ الَّذِي ___ الْجَمَلَ أَبِي.",["بَاعَ","بَاعَتْ","بَاعُوا"],"Dəvəni satan kişi atamdır.","الَّذِي təkdə kişi cinsindədir, ona görə fel də təkdə kişi: بَاعَ.",["الَّذِي","رَجُلٌ","جَمَلٌ","أَبٌ"]),
C("q50_64","Qorxmaq","___ الْبِنْتُ مِنَ الْجَمَلِ وَ___ الْوَلَدُ مِنَ الْحِمَارِ.",["خَافَتِ ... خَافَ","خَافَ ... خَافَتِ","خِفْتُ ... خِفْنَا"],"Qız dəvədən, oğlan isə eşşəkdən qorxdu.","Qız üçün خَافَتْ (ال-dən əvvəl خَافَتِ), oğlan üçün خَافَ.",["خَافَ","بِنْتٌ","وَلَدٌ","جَمَلٌ","حِمَارٌ"]),
E("q50_65","Sən (kişi) dedin","أَنْتَ قُلْ___ لِأَخِي: اِذْهَبْ إِلَى الْمَسْجِدِ.",["تَ","تُ","تِ"],"Sən qardaşıma dedin: məscidə get.","أَنْتَ (kişi) üçün sonluq ـتَ-dir: قُلْتَ.",["قُلْتُ","أَنْتَ","أَخٌ","مَسْجِدٌ"]),
E("q50_66","Biz yatmadıq","نَحْنُ مَا نِمْ___ فِي هَذِهِ الْغُرْفَةِ.",["نَا","تُ","تُمْ"],"Biz bu otaqda yatmadıq.","نَحْنُ üçün sonluq ـنَا-dır: نِمْنَا; مَا inkar edir.",["نَحْنُ","غُرْفَةٌ","مَا"]),
E("q50_67","Sən (qadın) qorxdun","أَنْتِ خِفْ___ مِنَ الظُّلْمَةِ.",["تِ","تَ","تُ"],"Sən qaranlıqdan qorxdun.","أَنْتِ (qadın) üçün sonluq ـتِ-dir: خِفْتِ.",["خَافَ","أَنْتِ","ظُلْمَةٌ"]),
L("q50_68","مَا قُلْتُ لِلرَّجُلِ إِلَّا الْحَقَّ.",["Kişiyə yalnız haqqı dedim.","Kişiyə haqqı demədim.","Kişi mənə yalnız haqqı dedi."],"مَا ... إِلَّا «yalnız» deməkdir; قُلْتُ — «dedim».",["قُلْتُ","رَجُلٌ","حَقٌّ"]),
L("q50_69","بِعْنَا الْجَمَلَ فِي السُّوقِ وَرَجَعْنَا إِلَى الْبَيْتِ.",["Dəvəni bazarda satdıq və evə qayıtdıq.","Dəvəni bazarda satdım və evə qayıtdım.","Dəvəni bazarda aldıq və evə qayıtdıq."],"بِعْنَا — «satdıq» (ـنَا), رَجَعْنَا — «qayıtdıq».",["جَمَلٌ","سُوقٌ","رَجَعَ","بَيْتٌ"]),
L("q50_70","خَافَ الرَّجُلُ مِنَ اللَّيْلِ وَنَامَ فِي الْمَسْجِدِ.",["Kişi gecədən qorxdu və məsciddə yatdı.","Kişi gecədən qorxdu və evdə yatdı.","Kişi gecədən qorxmadı və məsciddə yatdı."],"خَافَ — «qorxdu» (təsdiq), نَامَ — «yatdı».",["خَافَ","رَجُلٌ","لَيْلٌ","مَسْجِدٌ"]),
O("q50_71","Sənə kim dedi ki, bu böyük evdir?",["مَنْ","قَالَ","لَكَ:","هَذَا","بَيْتٌ","كَبِيرٌ؟","قُلْتُ"],"مَنْ قَالَ لَكَ: هَذَا بَيْتٌ كَبِيرٌ؟","«Kim dedi» — مَنْ قَالَ (3-cü şəxs, əlif qalır). قُلْتُ «mən dedim» olardı.",["مَنْ","قُلْتُ","بَيْتٌ","كَبِيرٌ"]),
O("q50_72","Biz yalnız haqqı dedik.",["مَا","قُلْنَا","إِلَّا","الْحَقَّ","قُلْتُ"],"مَا قُلْنَا إِلَّا الْحَقَّ","«Biz dedik» — قُلْنَا (ـنَا sonluğu, əlif düşür).",["قُلْتُ","حَقٌّ","نَحْنُ"]),
O("q50_73","Siz qaranlıqdan qorxdunuzmu?",["هَلْ","خِفْتُمْ","مِنَ","الظُّلْمَةِ","خِفْتُ"],"هَلْ خِفْتُمْ مِنَ الظُّلْمَةِ","«Siz» üçün ـتُمْ sonluğu: خِفْتُمْ.",["خَافَ","ظُلْمَةٌ","أَنْتُمْ"]),
M("q50_74",{"قُلْتُ":"dedim","خَافَ":"qorxdu","سَارَ":"yeridi","زَادَ":"artırdı"}),
P("q50_75","Ərəbcəsini seç","Onlar (qadın) dedilər",["قُلْنَ","قُلْتُنَّ","قُلْنَا","قَالَتْ"],"«Onlar (qadın)» üçün sonluq ـنَ-dir: قُلْنَ (əlif düşür).",["قُلْتُ","هُنَّ"]),
]
R["50"]=(l4,l5)
# ---------------- 51
l4=[
C("q51_46","Mən tikdim","أَنَا ___ بَيْتًا كَبِيرًا.",["بَنَيْتُ","بَنَى","بَنَتْ"],"Mən böyük ev tikdim.","Şəxs sonluğu gələndə əsl hərf qayıdır: بَنَى → بَنَيْتُ.",["دَعَا","أَنَا","بَيْتٌ","كَبِيرٌ"]),
C("q51_47","Kişi tikdi","الرَّجُلُ ___ الْمَسْجِدَ الْكَبِيرَ.",["بَنَى","بَنَيْتُ","بَنَتْ"],"Kişi böyük məscidi tikdi.","Kişi 3-cü şəxs təkdədir: بَنَى (sonda əlif maqsura).",["دَعَا","رَجُلٌ","مَسْجِدٌ","كَبِيرٌ"]),
E("q51_48","Onlar yeridilər","هُمْ مَشَ___ إِلَى الْمَسْجِدِ.",["وْا","تُ","تْ"],"Onlar məscidə yeridilər.","Kişi cəmində son hərf düşür və ـَوْا gəlir: مَشَوْا.",["مَشَى","هُمْ","مَسْجِدٌ"]),
E("q51_49","Sən (kişi) unutdun","أَنْتَ نَسِي___ الْقَلَمَ فِي الْغُرْفَةِ.",["تَ","تُ","تِ"],"Sən qələmi otaqda unutdun.","أَنْتَ üçün sonluq ـتَ-dir: نَسِيتَ.",["نَسِيَ","أَنْتَ","قَلَمٌ","غُرْفَةٌ"]),
E("q51_50","Qadın yeridi","الْمَرْأَةُ مَشَ___ فِي السُّوقِ.",["تْ","تُ","تَ"],"Qadın bazarda yeridi.","3-cü şəxs qadında son əlif düşür və ـتْ gəlir: مَشَتْ.",["مَشَى","امْرَأَةٌ","سُوقٌ"]),
L("q51_51","هَدَى اللَّهُ الرَّجُلَ إِلَى الصِّرَاطِ.",["Allah kişini doğru yola yönəltdi.","Kişi Allahı doğru yola yönəltdi.","Allah kişiyə nemət verdi."],"اللَّهُ fail (damma), الرَّجُلَ məfuldur (fəthə): Allah kişini yönəltdi.",["هَدَى","رَجُلٌ","صِرَاطٌ"]),
L("q51_52","نَجَا الرَّجُلُ مِنَ النَّارِ.",["Kişi oddan xilas oldu.","Kişi odun içinə girdi.","Kişi oddan qorxdu."],"نَجَا — «xilas oldu».",["نَجَا","رَجُلٌ","نَارٌ"]),
L("q51_53","رَضِيتُ بِهَذَا الْبَيْتِ.",["Bu evdən razı qaldım.","Bu evdən razı qaldı.","Bu evdən razı deyiləm."],"رَضِيتُ — ـتُ sonluğu: «razı oldum».",["رَضِيَ","بَيْتٌ"]),
O("q51_54","Sən evdə nə unutdun?",["مَاذَا","نَسِيتَ","فِي","الْبَيْتِ","نَسِيتُ"],"مَاذَا نَسِيتَ فِي الْبَيْتِ","«Sən unutdun» — نَسِيتَ (ـتَ). نَسِيتُ «mən unutdum» olardı.",["نَسِيَ","بَيْتٌ"]),
O("q51_55","Mən daşı dənizə atmadım.",["مَا","رَمَيْتُ","الْحَجَرَ","فِي","الْبَحْرِ","رَمَى"],"مَا رَمَيْتُ الْحَجَرَ فِي الْبَحْرِ","مَا + keçmiş fel: inkar. «Mən atdım» — رَمَيْتُ.",["رَمَى","حَجَرٌ","بَحْرٌ"]),
O("q51_56","Kişi Rəbbinə dua etdimi?",["هَلْ","دَعَا","الرَّجُلُ","رَبَّهُ","دَعَوْتُ"],"هَلْ دَعَا الرَّجُلُ رَبَّهُ","3-cü şəxs kişi: دَعَا (sonda əlif). Məfulda رَبَّهُ fəthə alır.",["دَعَا","رَجُلٌ","رَبٌّ"]),
M("q51_57",{"دَعَا":"dua etdi","رَمَى":"atdı","بَنَى":"tikdi","رَضِيَ":"razı oldu"}),
P("q51_58","Ərəbcəsini seç","Sən (qadın) unutdun",["نَسِيتِ","نَسِيتَ","نَسِيَتْ"],"«Sən (qadın)» üçün sonluq ـتِ-dir: نَسِيتِ.",["نَسِيَ","أَنْتِ"]),
C("q51_59","Oğlan yeriyir","الْوَلَدُ ___ إِلَى أُمِّهِ.",["يَمْشِي","أَمْشِي","تَمْشِي"],"Oğlan anasının yanına yeriyir.","Oğlan (3-cü şəxs, kişi) üçün muzari يَ- ilə başlayır: يَمْشِي (sonda ي qalır).",["مَشَى","وَلَدٌ","أُمٌّ"]),
C("q51_60","Mən dua edirəm","أَنَا ___ اللَّهَ فِي الْمَسْجِدِ.",["أَدْعُو","يَدْعُو","نَدْعُو"],"Mən məsciddə Allaha dua edirəm.","أَنَا ilə muzari أَ- ilə başlayır: أَدْعُو (sonda damma + و).",["دَعَا","أَنَا","مَسْجِدٌ"]),
]
l5=[
C("q51_61","Atdı və çağırdı","___ الْوَلَدُ الْحَجَرَ وَ___ الْبِنْتُ أُمَّهَا.",["رَمَى ... دَعَتِ","رَمَتْ ... دَعَا","رَمَيْتُ ... دَعَوْتُ"],"Oğlan daşı atdı, qız isə anasını çağırdı.","Oğlan üçün رَمَى, qız üçün دَعَتْ (ال-dən əvvəl دَعَتِ): qadın cinsində son əlif düşür.",["رَمَى","دَعَا","وَلَدٌ","بِنْتٌ","حَجَرٌ"]),
C("q51_62","Yeridik, dua etdilər","نَحْنُ ___ فِي السُّوقِ وَهُمْ ___ فِي الْمَسْجِدِ.",["مَشَيْنَا ... دَعَوْا","مَشَيْتُ ... دَعَوْنَا","مَشَوْا ... دَعَوْتُمْ"],"Biz bazarda yeridik, onlar isə məsciddə dua etdilər.","نَحْنُ → مَشَيْنَا (əsl ي qayıdır), هُمْ → دَعَوْا (kişi cəmi).",["مَشَى","دَعَا","نَحْنُ","هُمْ","سُوقٌ","مَسْجِدٌ"]),
C("q51_63","Dua etdi","إِنَّ الرَّجُلَ ___ رَبَّهُ فِي اللَّيْلِ.",["دَعَا","دَعَتْ","دَعَوْتُ"],"Həqiqətən, kişi gecə Rəbbinə dua etdi.","إِنَّ-dən sonra الرَّجُلَ mənsubdur; xəbər 3-cü şəxs kişi feli: دَعَا.",["إِنَّ","دَعَا","رَجُلٌ","رَبٌّ","لَيْلٌ"]),
C("q51_64","Unudan qadın","الْمَرْأَةُ الَّتِي ___ الْكِتَابَ بِنْتِي.",["نَسِيَتِ","نَسِيَ","نَسُوا"],"Kitabı unudan qadın qızımdır.","الَّتِي qadın cinsindədir, fel də qadın: نَسِيَتْ (ال-dən əvvəl نَسِيَتِ).",["الَّتِي","نَسِيَ","امْرَأَةٌ","كِتَابٌ","بِنْتٌ"]),
E("q51_65","Onlar (qadın) atdılar","هُنَّ رَمَ___ حَجَرًا.",["يْنَ","وْا","تُ"],"Onlar (qadınlar) daş atdılar.","هُنَّ üçün sonluq ـنَ-dir və əsl ي qayıdır: رَمَيْنَ.",["رَمَى","هُنَّ","حَجَرٌ"]),
E("q51_66","Siz dua etdiniz","أَنْتُمْ دَعَ___ رَبَّكُمْ فِي اللَّيْلِ.",["وْتُمْ","وْتُ","يْتُمْ"],"Siz gecə Rəbbinizə dua etdiniz.","دَعَا kökü و ilə bitir: دَعَوْتُمْ (əsl و qayıdır).",["دَعَا","أَنْتُمْ","رَبٌّ","لَيْلٌ"]),
E("q51_67","Siz unutdunuz","أَنْتُمْ نَسِي___ كِتَابَكُمْ.",["تُمْ","نَا","تُ"],"Siz kitabınızı unutdunuz.","أَنْتُمْ üçün sonluq ـتُمْ-dir: نَسِيتُمْ.",["نَسِيَ","أَنْتُمْ","كِتَابٌ"]),
L("q51_68","لَا أَنْسَى الْيَوْمَ الَّذِي دَخَلْنَا فِيهِ مَكَّةَ.",["Məkkəyə girdiyimiz günü unutmuram.","Məkkəyə girdiyimiz günü unutdum.","Məkkədən çıxdığımız günü unutmuram."],"لَا أَنْسَى — «unutmuram»; دَخَلْنَا — «girdik».",["نَسِيَ","يَوْمٌ","دَخَلَ","مَكَّةُ"]),
L("q51_69","بَنَى أَبِي بَيْتًا كَبِيرًا قَرِيبًا مِنَ الْمَسْجِدِ.",["Atam məscidə yaxın böyük ev tikdi.","Atam məscidə yaxın böyük ev satdı.","Mən məscidə yaxın böyük ev tikdim."],"بَنَى — «tikdi» (3-cü şəxs); أَبِي — «atam».",["بَنَى","أَبٌ","بَيْتٌ","قَرِيبٌ","مَسْجِدٌ"]),
L("q51_70","مَشَيْنَا فِي اللَّيْلِ وَدَعَوْنَا اللَّهَ.",["Gecə yeridik və Allaha dua etdik.","Gecə yeridim və Allaha dua etdim.","Gecə yatdıq və Allaha dua etdik."],"مَشَيْنَا, دَعَوْنَا — ـنَا sonluğu «biz» deməkdir.",["مَشَى","دَعَا","لَيْلٌ"]),
O("q51_71","Gecə Allaha kim dua etdi?",["مَنْ","دَعَا","اللَّهَ","فِي","اللَّيْلِ","دَعَوْتُ"],"مَنْ دَعَا اللَّهَ فِي اللَّيْلِ","«Kim» üçün 3-cü şəxs kişi: دَعَا. دَعَوْتُ «mən dua etdim» olardı.",["مَنْ","دَعَا","لَيْلٌ"]),
O("q51_72","Yeni evi harada tikdin?",["أَيْنَ","بَنَيْتَ","الْبَيْتَ","الْجَدِيدَ","بَنَيْتُ"],"أَيْنَ بَنَيْتَ الْبَيْتَ الْجَدِيدَ","«Sən tikdin» — بَنَيْتَ (ـتَ). بَنَيْتُ «mən tikdim» olardı.",["بَنَى","أَيْنَ","بَيْتٌ","جَدِيدٌ"]),
O("q51_73","Biz yalnız Rəbbimizə dua edirik.",["لَا","نَدْعُو","إِلَّا","رَبَّنَا","دَعَوْنَا"],"لَا نَدْعُو إِلَّا رَبَّنَا","لَا + muzari inkar edir; نَحْنُ üçün muzari نَ- ilə başlayır: نَدْعُو.",["دَعَا","رَبٌّ"]),
M("q51_74",{"دَعَا":"çağırdı","مَشَى":"yeridi","بَنَى":"tikdi","نَجَا":"xilas oldu"}),
P("q51_75","Muzarisini seç",None,["يَبْنِي","يَبْنُو","يَبْنَى"],"بَنَى felinin muzarisi يَبْنِي-dir: sonda ي kəsrədən sonra qalır.",["بَنَى"],ar="بَنَى"),
]
R["51"]=(l4,l5)
# ---------------- 52
l4=[
C("q52_46","Mən uzatdım","أَنَا ___ يَدِي إِلَى الْمَاءِ.",["مَدَدْتُ","مَدَّ","مَدَّتْ"],"Mən əlimi suya uzatdım.","Sonluq sukunlu (ـتُ) olanda idğam pozulur: مَدَّ → مَدَدْتُ.",["مَدَّ","أَنَا","يَدٌ","مَاءٌ"]),
C("q52_47","Biz keçdik","نَحْنُ ___ بِالسُّوقِ.",["مَرَرْنَا","مَرَّ","مَرُّوا"],"Biz bazardan keçdik.","نَحْنُ üçün sonluq ـنَا sukunludur, ona görə hərflər ayrılır: مَرَرْنَا.",["مَرَّ","نَحْنُ","سُوقٌ"]),
C("q52_48","Mən həcc edirəm","أَنَا ___ إِلَى مَكَّةَ فِي هَذِهِ السَّنَةِ.",["أَحُجُّ","يَحُجُّ","تَحُجُّ"],"Mən bu il Məkkəyə həcc edirəm.","Muzaridə idğam daimidir; أَنَا ilə أَحُجُّ.",["حَجَّ","أَنَا","مَكَّةُ","سَنَةٌ"]),
E("q52_49","Sən (qadın) qaytardın","أَنْتِ رَدَدْ___ الْكِتَابَ.",["تِ","تَ","تُ"],"Sən kitabı qaytardın.","أَنْتِ (qadın) üçün sonluq ـتِ-dir: رَدَدْتِ.",["رَدَّ","أَنْتِ","كِتَابٌ"]),
E("q52_50","Onlar keçdilər","هُمْ مَرُّ___ بِالْمَسْجِدِ.",["وا","نَا","تَ"],"Onlar məsciddən keçdilər.","Sonluq hərəkəlidirsə (ـُوا) idğam qalır: مَرُّوا.",["مَرَّ","هُمْ","مَسْجِدٌ"]),
E("q52_51","Mən azdım","أَنَا ضَلَلْ___ الطَّرِيقَ.",["تُ","تَ","تِ"],"Mən yolu azdım.","أَنَا üçün sonluq ـتُ-dir; sukun olduğundan hərflər ayrılır: ضَلَلْتُ.",["ضَلَّ","أَنَا","طَرِيقٌ"]),
L("q52_52","مَدَّ الرَّجُلُ يَدَهُ إِلَى الْبَابِ.",["Kişi əlini qapıya uzatdı.","Mən əlimi qapıya uzatdım.","Kişi qapını açdı."],"مَدَّ — «uzatdı» (3-cü şəxs, idğam).",["مَدَّ","رَجُلٌ","يَدٌ","بَابٌ"]),
L("q52_53","لَا أَمُرُّ بِالسُّوقِ فِي اللَّيْلِ.",["Mən gecə bazardan keçmirəm.","Mən gecə bazardan keçdim.","Biz gecə bazardan keçmirik."],"لَا أَمُرُّ — «keçmirəm»; أَ- 1-ci şəxs təkdir.",["مَرَّ","سُوقٌ","لَيْلٌ"]),
L("q52_54","حَجَجْتَ إِلَى مَكَّةَ فِي هَذِهِ السَّنَةِ.",["Sən bu il Məkkəyə həcc etdin.","Mən bu il Məkkəyə həcc etdim.","Sən bu il Məkkəyə həcc edirsən."],"حَجَجْتَ — ـتَ sonluğu «sən (kişi)» deməkdir, keçmiş zaman.",["حَجَّ","مَكَّةُ","سَنَةٌ"]),
O("q52_55","Kişi salamı qaytarmadı.",["مَا","رَدَّ","الرَّجُلُ","السَّلَامَ","رَدَدْتُ"],"مَا رَدَّ الرَّجُلُ السَّلَامَ","Kişi 3-cü şəxsdir, sonluq hərəkəli olduğundan idğam qalır: رَدَّ.",["رَدَّ","رَجُلٌ","سَلَامٌ"]),
O("q52_56","Kişi Məkkəyə həcc etdimi?",["هَلْ","حَجَّ","الرَّجُلُ","إِلَى","مَكَّةَ","حَجَجْتُ"],"هَلْ حَجَّ الرَّجُلُ إِلَى مَكَّةَ","3-cü şəxs təkdə idğam: حَجَّ. حَجَجْتُ «mən həcc etdim» olardı.",["حَجَّ","رَجُلٌ","مَكَّةُ"]),
O("q52_57","Qələmi kimə qaytardın?",["لِمَنْ","رَدَدْتَ","الْقَلَمَ","رَدَدْتُ"],"لِمَنْ رَدَدْتَ الْقَلَمَ","«Sən qaytardın» — رَدَدْتَ (ـتَ, hərflər ayrılır).",["لِمَنْ","رَدَّ","قَلَمٌ"]),
M("q52_58",{"حَجَّ":"həcc etdi","صَدَّ":"mane oldu","مَرَّ":"keçdi","مَدَّ":"uzatdı"}),
P("q52_59","Ərəbcəsini seç","Mən keçdim",["مَرَرْتُ","مَرَّ","مَرَّتْ"],"1-ci şəxs ـتُ sukunludur, ona görə hərflər ayrılır: مَرَرْتُ.",["مَرَّ","أَنَا"]),
C("q52_60","Qız uzadır","الْبِنْتُ ___ يَدَهَا إِلَى الْبَابِ.",["تَمُدُّ","يَمُدُّ","أَمُدُّ"],"Qız əlini qapıya uzadır.","Qız (3-cü şəxs, qadın) üçün muzari تَ- ilə başlayır: تَمُدُّ.",["مَدَّ","بِنْتٌ","يَدٌ","بَابٌ"]),
]
l5=[
C("q52_61","Qaytarmaq","أَنْتَ ___ الْكِتَابَ وَأَنَا ___ الْقَلَمَ.",["رَدَدْتَ ... رَدَدْتُ","رَدَدْتُ ... رَدَدْتَ","رَدَّ ... رَدَدْنَا"],"Sən kitabı qaytardın, mən isə qələmi qaytardım.","أَنْتَ → رَدَدْتَ, أَنَا → رَدَدْتُ: hər ikisində sukunlu sonluq idğamı pozur.",["رَدَّ","أَنْتَ","أَنَا","كِتَابٌ","قَلَمٌ"]),
C("q52_62","Uzatmaq","___ الْبِنْتُ يَدَهَا وَ___ الْوَلَدُ يَدَهُ.",["مَدَّتْ ... مَدَّ","مَدَّ ... مَدَّتْ","مَدَدْتُ ... مَدَدْتَ"],"Qız əlini uzatdı, oğlan da əlini uzatdı.","3-cü şəxsdə idğam qalır: qız — مَدَّتْ, oğlan — مَدَّ.",["مَدَّ","بِنْتٌ","وَلَدٌ","يَدٌ"]),
C("q52_63","Azdı","إِنَّ الرَّجُلَ ___ فِي الطَّرِيقِ.",["ضَلَّ","ضَلَلْتُ","ضَلَّتْ"],"Həqiqətən, kişi yolda azdı.","إِنَّ-dən sonra الرَّجُلَ mənsub olur; xəbər 3-cü şəxs kişi feli: ضَلَّ.",["إِنَّ","ضَلَّ","رَجُلٌ","طَرِيقٌ"]),
C("q52_64","Qaytaran qadın","الْمَرْأَةُ الَّتِي ___ الْكِتَابَ أُخْتِي.",["رَدَّتِ","رَدَّ","رَدُّوا"],"Kitabı qaytaran qadın bacımdır.","الَّتِي qadın cinsindədir, fel də qadın: رَدَّتْ (ال-dən əvvəl رَدَّتِ).",["الَّتِي","رَدَّ","امْرَأَةٌ","كِتَابٌ","أُخْتٌ"]),
E("q52_65","Onlar (qadın) keçdilər","هُنَّ مَرَرْ___ بِالسُّوقِ.",["نَ","وا","تُ"],"Onlar (qadınlar) bazardan keçdilər.","هُنَّ üçün sonluq ـنَ sukunludur, hərflər ayrılır: مَرَرْنَ.",["مَرَّ","هُنَّ","سُوقٌ"]),
E("q52_66","Siz həcc etdiniz","أَنْتُمْ حَجَجْ___ فِي هَذِهِ السَّنَةِ.",["تُمْ","نَا","تُ"],"Siz bu il həcc etdiniz.","أَنْتُمْ üçün sonluq ـتُمْ-dir: حَجَجْتُمْ.",["حَجَّ","أَنْتُمْ","سَنَةٌ"]),
E("q52_67","Biz qaytarırıq","نَحْنُ نَرُ___ الْكِتَابَ.",["دُّ","دَّ","دِّ"],"Biz kitabı qaytarırıq.","Muzaridə idğam daimidir; mərfu halda şəddə üstündə damma: نَرُدُّ.",["رَدَّ","نَحْنُ","كِتَابٌ"]),
L("q52_68","رَدَّ أَخِي السَّلَامَ وَمَدَّ يَدَهُ.",["Qardaşım salamı cavablandırdı və əlini uzatdı.","Mən salamı cavablandırdım və əlimi uzatdım.","Qardaşım salamı cavablandırdı, amma əlini uzatmadı."],"رَدَّ, مَدَّ — 3-cü şəxs, hər ikisi təsdiqdədir.",["رَدَّ","مَدَّ","أَخٌ","سَلَامٌ"]),
L("q52_69","مَرَرْنَا بِالْمَسْجِدِ الْكَبِيرِ وَدَعَوْنَا اللَّهَ.",["Böyük məsciddən keçdik və Allaha dua etdik.","Böyük məsciddən keçdim və Allaha dua etdim.","Böyük məscidə girdik və Allaha dua etdik."],"مَرَرْنَا — «keçdik»; دَعَوْنَا — «dua etdik».",["مَرَّ","دَعَا","مَسْجِدٌ","كَبِيرٌ"]),
L("q52_70","حَلَّ اللَّيْلُ وَنَامَ الْوَلَدُ.",["Gecə düşdü və oğlan yatdı.","Gündüz düşdü və oğlan yatdı.","Gecə düşdü və oğlan qorxdu."],"حَلَّ اللَّيْلُ — «gecə düşdü»; نَامَ — «yatdı».",["حَلَّ","لَيْلٌ","وَلَدٌ"]),
O("q52_71","Əlini oda kim uzatdı?",["مَنْ","مَدَّ","يَدَهُ","إِلَى","النَّارِ","مَدَدْتُ"],"مَنْ مَدَّ يَدَهُ إِلَى النَّارِ","«Kim uzatdı» — 3-cü şəxs, idğam: مَدَّ. مَدَدْتُ «mən uzatdım» olardı.",["مَنْ","مَدَّ","يَدٌ","نَارٌ"]),
O("q52_72","Gecə bazardan keçdinmi?",["هَلْ","مَرَرْتَ","بِالسُّوقِ","فِي","اللَّيْلِ","مَرَرْتُ"],"هَلْ مَرَرْتَ بِالسُّوقِ فِي اللَّيْلِ","«Sən keçdin» — مَرَرْتَ (ـتَ). مَرَرْتُ «mən keçdim» olardı.",["مَرَّ","سُوقٌ","لَيْلٌ"]),
O("q52_73","Mömin insanları haqdan çevirməz.",["لَا","يَصُدُّ","الْمُؤْمِنُ","النَّاسَ","عَنِ","الْحَقِّ","صَدَّ"],"لَا يَصُدُّ الْمُؤْمِنُ النَّاسَ عَنِ الْحَقِّ","لَا + muzari inkar edir; muzaridə idğam daimidir: يَصُدُّ.",["صَدَّ","مُؤْمِنٌ","نَاسٌ","حَقٌّ"]),
M("q52_74",{"رَدَّ":"qaytardı","مَسَّ":"toxundu","ضَلَّ":"azdı","حَلَّ":"endi, yerləşdi"}),
P("q52_75","Muzarisini seç",None,["يَمُدُّ","يَمَدُّ","يَمِدُّ"],"مَدَّ felinin muzarisi يَمُدُّ-dür: idğam daimidir, 1-ci kök hərf damma alır.",["مَدَّ"],ar="مَدَّ"),
]
R["52"]=(l4,l5)

TR={}
t50="""01|Dedim: bu böyük bir evdir.
02|Mən yatdım.
06|Biz dedik.
09|Kişi deyir: Mən müsəlmanam.
10|Qız dedi.
13|Köhnə evi satdım.
15|Biz dedik: yox.
16|Sən qardaşıma dedin: bu bir evdir.
17|Siz dediniz.
22|Qız dedi: Mən evdəyəm.
25|Oğlan otaqda yatır.
26|Biz yatdıq.
28|Kişilər dedilər: Biz müsəlmanıq.
29|Sən qalxdın.
30|Oğlan gecə qalxır.
31|Sən anama dedin: bu kitab yenidir.
32|O dedi.
36|Sən dəvəni satdın.
39|Biz dedik: Həqiqətən, Allah bağışlayandır.
40|Siz yatdınız.
43|Qadın dedi: Mən möminəm.
45|Biz kitabı satdıq."""
t51="""01|Gecə Allaha dua etdim.
02|Mən atdım.
06|Kişi Rəbbinə dua edir.
07|Onlar dua edirlər.
09|Oğlan daşı atır.
13|Qız anasını çağırdı.
15|Biz dua etdik.
16|Sən Rəbbinə dua etdin.
17|Siz atdınız.
21|Kişi kitabı unutdu.
22|Kişilər unutdular.
25|Mən daşı atıram.
28|Mən qələmi unutdum.
29|O unutdu.
30|Oğlan kitabını unudur.
31|Biz məsciddə Allaha dua etdik.
32|Onlar (qadınlar) atdılar.
36|Qız daşı atdı.
39|Qadın Rəbbinə dua edir.
40|Siz dua etdiniz.
43|Mən məscidə yeridim.
45|Mən bu günü unutmuram."""
t52="""01|Kişi salamı cavablandırdı.
02|Mən qaytardım.
06|Oğlan qələmi qaytarır.
07|Qız qaytardı.
09|Mən daşa toxundum.
13|Biz dəvəni bazara qaytardıq.
14|Onlar qaytardılar.
16|Sən kitabı qaytardın.
17|Siz qaytardınız.
21|Mən kitabı qardaşıma qaytarıram.
22|Oğlan toxunur.
25|Biz daşa toxunduq.
28|Atam Məkkəyə həcc etdi.
29|Biz həcc etdik.
30|Qız suya toxundu.
31|Sən salamı cavablandırdın.
32|Onlar (qadınlar) qaytardılar.
36|Onlar kitabı qardaşıma qaytardılar.
39|Qadın kitabı qaytarır.
40|Sən toxundun.
43|Biz dəvəni qaytarırıq.
45|Biz oda toxunmuruq."""
for n,t in (("50",t50),("51",t51),("52",t52)):
    for line in t.split("\n"):
        k,v=line.split("|"); TR[f"q{n}_{k}"]=v
out={"lessons":{},"tr":TR}
for n,(a,b) in R.items():
    for e in a+b:
        if e["kind"]=="choice" or e["kind"]=="ending": pass
    out["lessons"][n]={"level4":a,"level5":b}
json.dump(out,open(D+"out_b2_unit9.json","w"),ensure_ascii=False,indent=1)
