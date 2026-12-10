import json
def ch(i,label,pa,opts,a,tr,hint,focus,kind="choice"):
    return dict(id=i,kind=kind,label=label,promptAr=pa,options=opts,answer=a,hint=hint,focus=focus,tr=tr)
def en(*a,**k): return ch(*a,kind="ending",**k)
def ls(i,pa,opts,a,hint,focus):
    return dict(id=i,kind="listen",promptAr=pa,options=opts,answer=a,hint=hint,focus=focus)
def od(i,az,opts,ans,hint,focus):
    return dict(id=i,kind="order",promptAz=az,options=opts,orderAnswer=ans,hint=hint,focus=focus)
def mt(i,pairs): return dict(id=i,kind="match",pairs=pairs)
def pk(i,label,pz,opts,a,hint,focus,pa=None):
    d=dict(id=i,kind="pick",label=label,options=opts,answer=a,hint=hint,focus=focus)
    if pa: d["promptAr"]=pa
    else: d["promptAz"]=pz
    return d

L={}
# ================= 62 =================
l4=[
ch("q62_46","Kişi cəmi üçün mövsulu seç","الْمُؤْمِنُونَ ___ يَخَافُونَ اللَّهَ صَادِقُونَ.",["الَّذِينَ","اللَّاتِي","الَّذِي"],0,"Allahdan qorxan möminlər nicat tapanlar kimi doğru danışandırlar.".replace("Allahdan qorxan möminlər nicat tapanlar kimi doğru danışandırlar.","Allahdan qorxan möminlər doğru danışandırlar."),"الْمُؤْمِنُونَ kişi cəmidir, ona görə mövsul əvəzliyi الَّذِينَ olur.",["الَّذِينَ"]),
ch("q62_47","Qadın cəmi üçün mövsulu seç","النِّسَاءُ ___ يَشْكُرْنَ رَبَّهُنَّ مُؤْمِنَاتٌ.",["اللَّاتِي","الَّذِينَ","اللَّتَانِ"],0,"Rəbbinə şükür edən qadınlar mömin qadınlardır.","Cəm qadın üçün mövsul اللَّاتِي-dir; يَشْكُرْنَ də qadın cəmi felidir.",["اللَّاتِي"]),
ch("q62_48","Qadın təsniyə mövsulunu seç (rəf halı)","الْمَرْأَتَانِ ___ دَخَلَتَا الْمَسْجِدَ صَالِحَتَانِ.",["اللَّتَانِ","اللَّذَانِ","اللَّاتِي"],0,"Məscidə daxil olan iki qadın salehdir.","İki qadın üçün rəf halında təsniyə mövsul اللَّتَانِ olur.",["اللَّتَانِ"]),
ch("q62_49","Ağıllı varlıq üçün ümumi mövsulu seç","أُحِبُّ ___ يَشْكُرُ اللَّهَ.",["مَنْ","مَا","الَّتِي"],0,"Allaha şükür edən kəsi sevirəm.","Şükür edən insan ağıllı varlıqdır, ona görə مَنْ işlənir (مَا ağılsızlar üçündür).",["مَنْ","أُحِبُّ"]),
en("q62_50","يَا أَيُّهَا-dan sonra düzgün sonluğu seç","يَا أَيُّهَا ___، اِتَّقِ اللَّهَ.",["النَّبِيَّ","النَّبِيُّ","النَّبِيِّ"],1,"Ey peyğəmbər, Allahdan qorx.","أَيُّهَا-dan sonra gələn الـ-li isim mərfudur: النَّبِيُّ.",["أَيُّهَا","الـ"]),
en("q62_51","يَا أَيَّتُهَا-dan sonra düzgün sonluğu seç","يَا أَيَّتُهَا ___، اُذْكُرِي رَبَّكِ.",["الْمَرْأَةَ","الْمَرْأَةُ","الْمَرْأَةِ"],1,"Ey qadın, Rəbbini zikr et.","Qadın nidası يَا أَيَّتُهَا-dan sonra isim mərfu olur: الْمَرْأَةُ.",["أَيَّتُهَا","الـ"]),
en("q62_52","Qarşıdakı müəyyən dosta nida (nəkirayi-məqsudə)","يَا ___، اِذْهَبْ إِلَى السُّوقِ.",["صَاحِبُ","صَاحِبًا","صَاحِبٍ"],0,"Ey dost, bazara get.","Qarşıdakı müəyyən şəxsə nida tənvinsiz damma üzərində məbni olur: يَا صَاحِبُ.",["صَاحِبٌ","يَا"]),
ls("q62_53","الْمُسْلِمُونَ الَّذِينَ يَشْكُرُونَ رَبَّهُمْ يُحِبُّونَ الْخَيْرَ.",["Rəbbinə şükür edən müsəlmanlar xeyri sevirlər.","Rəbbinə şükür edən müsəlmanlar xeyri sevmirlər.","Rəbbinə şükür edən müsəlman qadınlar xeyri sevirlər."],0,"الَّذِينَ يَشْكُرُونَ – şükür edən kişilər; يُحِبُّونَ təsdiqdir (inkar yoxdur).",["الَّذِينَ","مُسْلِمٌ"]),
ls("q62_54","يَا أَيَّتُهَا الْمَرْأَةُ، اُشْكُرِي اللَّهَ عَلَى نِعْمَتِهِ.",["Ey qadın, Allaha Onun nemətinə görə şükür et.","Ey kişi, Allaha Onun nemətinə görə şükür et.","Ey qadınlar, Allahın nemətini unutmayın."],0,"يَا أَيَّتُهَا qadına müraciətdir, اُشْكُرِي də qadına yönəlmiş əmrdir.",["أَيَّتُهَا","امْرَأَةٌ"]),
ls("q62_55","الْبِنْتَانِ اللَّتَانِ خَرَجَتَا مِنَ الْغُرْفَةِ أُخْتَانِ.",["Otaqdan çıxan iki qız bacıdır.","Otaqdan çıxan iki oğlan qardaşdır.","Otağa daxil olan qızlar bacılardır."],0,"اللَّتَانِ iki qıza aiddir; خَرَجَتَا – çıxdılar, أُخْتَانِ – iki bacı.",["اللَّتَانِ","أُخْتٌ"]),
od("q62_56","Allahdan qorxan kişilər gəldilər.",["جَاءَ","الرِّجَالُ","الَّذِينَ","يَخَافُونَ","اللَّهَ","اللَّاتِي"],"جَاءَ الرِّجَالُ الَّذِينَ يَخَافُونَ اللَّهَ","Fel cəmdən əvvəl təkdə qalır (جَاءَ), kişi cəmi üçün mövsul الَّذِينَ-dir.",["الَّذِينَ","جَاءَ"]),
od("q62_57","Ey qadın, haqq üzərində səbir et.",["يَا","أَيَّتُهَا","الْمَرْأَةُ","اِصْبِرِي","عَلَى","الْحَقِّ","أَيُّهَا"],"يَا أَيَّتُهَا الْمَرْأَةُ اِصْبِرِي عَلَى الْحَقِّ","Qadına nida يَا أَيَّتُهَا + mərfu isimlə qurulur; əmr də qadın formasındadır: اِصْبِرِي.",["أَيَّتُهَا","حَقٌّ"]),
mt("q62_58",{"الَّذِينَ":"o kəslər ki (kişi cəm)","أَيَّتُهَا":"ey (qadın nida)","نَفْسٌ":"nəfs, can, öz","اللَّذَانِ":"o iki kəs ki (kişi)"}),
pk("q62_59","Məarifənin növü: xüsusi ad","Hansı söz xüsusi addır (الْعَلَمُ)?",["مَكَّةُ","نَهَرٌ","هَذَا"],0,"مَكَّةُ şəhərin xüsusi adıdır; xüsusi ad məarifənin növlərindən biridir.",["مَكَّةُ"]),
pk("q62_60","Düzgün nida ifadəsini seç","Hansı nida ifadəsi düzgündür?",["يَا أَيُّهَا الْمَرْأَةُ","يَا أَيَّتُهَا الْمَرْأَةُ","يَا أَيَّتُهَا الرَّجُلُ"],1,"الْمَرْأَةُ qadındır, ona يَا أَيَّتُهَا işlənir; kişiyə isə يَا أَيُّهَا.",["أَيَّتُهَا","أَيُّهَا"]),
]
l5=[
ch("q62_61","Hər iki boşluğa uyğun mövsulları seç","الرَّجُلُ ___ يَعْمَلُ فِي السُّوقِ وَالْمَرْأَةُ ___ تَعْمَلُ فِي الْبَيْتِ صَالِحَانِ.",["الَّذِي ... الَّتِي","الَّتِي ... الَّذِي","الَّذِينَ ... اللَّاتِي"],0,"Bazarda işləyən kişi və evdə işləyən qadın salehdirlər.","Tək kişi üçün الَّذِي, tək qadın üçün الَّتِي işlənir; cəm formalar tək ismə uyğun deyil.",["الَّذِي","الَّتِي"]),
ch("q62_62","Nida vasitəsini və ismi seç","يَا ___ ___، اُذْكُرْ رَبَّكَ.",["أَيُّهَا ... الْعَبْدُ","أَيَّتُهَا ... الْعَبْدُ","أَيُّهَا ... الْعَبْدَ"],0,"Ey bəndə, Rəbbini zikr et.","Kişi üçün أَيُّهَا lazımdır və ondan sonra gələn isim mərfu olur: الْعَبْدُ.",["أَيُّهَا","عَبْدٌ"]),
ch("q62_63","Ağılsız varlıq üçün mövsulu seç","أَكَلَ الْوَلَدُ ___ وَضَعَتْهُ الْأُمُّ عَلَى السَّرِيرِ.",["مَا","الَّذِينَ","اللَّاتِي"],0,"Oğlan ananın çarpayının üstünə qoyduğunu yedi.","Yeyilən şey ağılsız varlıqdır, ona görə ümumi mövsul مَا işlənir.",["مَا","وَلَدٌ"]),
ch("q62_64","Təsniyə mövsulunun nəsb halını seç","رَأَيْتُ الْبِنْتَيْنِ ___ خَرَجَتَا مِنَ الْبَيْتِ.",["اللَّتَيْنِ","اللَّتَانِ","اللَّذَيْنِ"],0,"Evdən çıxan iki qızı gördüm.","الْبِنْتَيْنِ nəsb halındadır və qadın təsniyədir, mövsul da eyni olmalıdır: اللَّتَيْنِ.",["اللَّتَانِ","بِنْتٌ"]),
en("q62_65","Muzaf münadanın sonluğunu seç","يَا ___ اللَّهِ، اِصْبِرْ.",["عَبْدُ","عَبْدَ","عَبْدِ"],1,"Ey Allahın qulu, səbir et.","İzafəli münada (muzaf) nəsb olunur: يَا عَبْدَ اللَّهِ.",["عَبْدٌ","يَا"]),
en("q62_66","Ümumi müraciətdə düzgün sonluğu seç","يَا ___، لَا تَظْلِمْ أَحَدًا.",["ظَالِمُ","ظَالِمًا","ظَالِمٍ"],1,"Ey zalım, heç kəsə zülm etmə.","Qeyri-müəyyən ümumi müraciətdə (nəkirayi-qeyri-məqsudə) isim mənsub qalır: يَا ظَالِمًا.",["ظَالِمٌ","يَا"]),
ls("q62_67","يَا أَيُّهَا النَّاسُ، اُعْبُدُوا اللَّهَ الَّذِي خَلَقَكُمْ.",["Ey insanlar, sizi yaradan Allaha ibadət edin.","Ey möminlər, Allahdan qorxun və səbr edin.","Ey insan, səni yaradan Allaha ibadət et."],0,"يَا أَيُّهَا النَّاسُ cəmə müraciətdir; اُعْبُدُوا da cəmə əmrdir (tək deyil).",["أَيُّهَا","نَاسٌ"]),
ls("q62_68","الْمَرْأَةُ الَّتِي تَقْرَأُ الْقُرْآنَ فِي الْمَسْجِدِ تُحِبُّ اللَّهَ.",["Məsciddə Quran oxuyan qadın Allahı sevir.","Məsciddə Quran oxuyan qadınlar Allahı sevirlər.","Evdə Quran oxuyan qadın Allahı sevir."],0,"الَّتِي tək qadına aiddir, فِي الْمَسْجِدِ isə «məsciddə» deməkdir.",["الَّتِي","قُرْآنٌ"]),
ls("q62_69","أُحِبُّ مَنْ يَعْمَلُ صَالِحًا وَلَا أُحِبُّ مَنْ يَظْلِمُ النَّاسَ.",["Saleh iş görən kəsi sevirəm, insanlara zülm edəni sevmirəm.","Saleh iş görən kəsi sevmirəm, insanlara zülm edəni sevirəm.","Saleh əməl edənlər insanlara zülm edən kəsi sevmirlər."],0,"Birinci hissə təsdiq, ikinci hissə وَلَا ilə inkardır; فاعل «mən»dir (أُحِبُّ).",["مَنْ","أُحِبُّ"]),
od("q62_70","Allaha ibadət edən iki kişi salehdir.",["الرَّجُلَانِ","اللَّذَانِ","يَعْبُدَانِ","اللَّهَ","صَالِحَانِ","اللَّذَيْنِ"],"الرَّجُلَانِ اللَّذَانِ يَعْبُدَانِ اللَّهَ صَالِحَانِ","Mübtəda الرَّجُلَانِ rəf halındadır, ona uyğun mövsul اللَّذَانِ olur.",["اللَّذَانِ","رَجُلٌ"]),
od("q62_71","Məscidə daxil olan iki qadın gəldi.",["جَاءَتِ","الْمَرْأَتَانِ","اللَّتَانِ","دَخَلَتَا","الْمَسْجِدَ","اللَّذَانِ"],"جَاءَتِ الْمَرْأَتَانِ اللَّتَانِ دَخَلَتَا الْمَسْجِدَ","Fel təsniyə fail-dən əvvəl təkdə qalır (جَاءَتِ), qadın təsniyə mövsulu اللَّتَانِ-dir.",["اللَّتَانِ","جَاءَ"]),
mt("q62_72",{"الَّذِي":"o kəs ki (tək kişi)","الَّتِي":"o kəs ki (tək qadın)","اللَّاتِي":"o qadınlar ki (cəm)","مُتَّقٍ":"müttəqi, Allahdan qorxan"}),
pk("q62_73","Düzgün nida cümləsini seç","Nida baxımından düzgün cümləni seç:",["يَا أَيُّهَا النَّفْسُ، اِصْبِرْ.","يَا أَيَّتُهَا النَّفْسُ، اِصْبِرِي.","يَا أَيَّتُهَا النَّفْسَ، اِصْبِرِي."],1,"النَّفْسُ qadın cinslidir: يَا أَيَّتُهَا + mərfu isim, əmr də qadın formasında (اِصْبِرِي).",["أَيَّتُهَا","نَفْسٌ"]),
pk("q62_74","Məarifə yoxsa nəkirə?","Hansı birləşmə məarifədir (müəyyəndir)?",["كِتَابُ رَجُلٍ","قَلَمُ يُوسُفَ","بَابٌ كَبِيرٌ"],1,"Məarifəyə (xüsusi ad يُوسُفَ) izafə olunan isim müəyyən olur; qalan ikisi nəkirədir.",["يُوسُفُ","قَلَمٌ"]),
pk("q62_75","«Allahı zikr edən qadınlar»","«Allahı zikr edən qadınlar» ifadəsini ərəbcə seç:",["النِّسَاءُ اللَّاتِي يَذْكُرْنَ اللَّهَ","النِّسَاءُ الَّذِينَ يَذْكُرْنَ اللَّهَ","النِّسَاءُ الَّتِي يَذْكُرْنَ اللَّهَ"],0,"Qadın cəmi üçün mövsul اللَّاتِي-dir; الَّذِينَ kişi cəmi, الَّتِي tək qadın üçündür.",["اللَّاتِي","ذَكَرَ"]),
]
L["62"]=(l4,l5)

# ================= 63 =================
l4=[
ch("q63_46","Muzaf olan təsniyəni seç","___ الْمُعَلِّمِ جَدِيدَانِ.",["كِتَابَانِ","كِتَابَا","كِتَابٌ"],1,"Müəllimin iki kitabı yenidir.","Təsniyə muzaf olduqda sondakı ن düşür: كِتَابَانِ ← كِتَابَا الْمُعَلِّمِ.",["مُعَلِّمٌ","ـَانِ"]),
ch("q63_47","Kişi cəmi muzafı (rəf halı)","___ الْقَرْيَةِ يَشْكُرُونَ اللَّهَ.",["طَالِبُونَ","طَالِبُو","طَالِبِي"],1,"Kəndin tələbələri Allaha şükür edirlər.","Düzgün kişi cəmi muzaf olduqda ن düşür; rəf halında ـُو qalır: طَالِبُو.",["طَالِبٌ","ـُونَ"]),
ch("q63_48","Qadın üçün «hər ikisi» + əvəzlik (rəf)","جَاءَتِ الْبِنْتَانِ ___ إِلَى الْبَيْتِ.",["كِلْتَاهُمَا","كِلَاهُمَا","كِلْتَيْهِمَا"],0,"Hər iki qız evə gəldi.","Qadın üçün كِلْتَا işlənir; əvəzliklə rəf halında كِلْتَاهُمَا olur (cərdə كِلْتَيْهِمَا).",["كِلْتَا","بِنْتٌ"]),
ch("q63_49","«Mənim müəllimlərimi» (cəm, nəsb) formasını seç","رَأَيْتُ ___ فِي الْمَسْجِدِ.",["مُعَلِّمِي","مُعَلِّمِيَّ","مُعَلِّمُونِي"],1,"Məsciddə müəllimlərimi gördüm.","Kişi cəmi + ـِي birləşəndə iki ي qovuşur: مُعَلِّمِيَّ (təşdidli). مُعَلِّمِي isə təkdir.",["مُعَلِّمٌ","ـِي"]),
en("q63_50","Muzafun ileyh-in düzgün sonluğunu seç","قَرَأْتُ كِتَابَيِ ___.",["الطَّالِبُ","الطَّالِبِ","الطَّالِبَ"],1,"Tələbənin iki kitabını oxudum.","İzafədə muzafun ileyh həmişə məcrurdur: الطَّالِبِ.",["كِتَابٌ","طَالِبٌ"]),
en("q63_51","كِلَا-dan sonra düzgün forma","كِلَا ___ كَبِيرٌ.",["الْبَابَيْنِ","الْبَابَانِ","الْبَابِ"],0,"Hər iki qapı böyükdür.","كِلَا-dan sonra gələn isim təsniyə cər halındadır: الْبَابَيْنِ (tək isim yox).",["كِلَا","بَابٌ"]),
en("q63_52","بِـ-dən sonra düzgün sonluğu seç","اِئْتِ بِ___ يَا طَالِبُ.",["الْمِفْتَاحِ","الْمِفْتَاحَ","الْمِفْتَاحُ"],0,"Ey tələbə, açarı gətir.","بِـ ön qoşması ismi məcrur edir: بِالْمِفْتَاحِ. اِئْتِ بِـ – «gətir».",["اِئْتِ","مِفْتَاحٌ"]),
ls("q63_53","كِتَابَا الْمُعَلِّمِ الْجَدِيدَانِ عَلَى السَّرِيرِ.",["Müəllimin iki yeni kitabı çarpayının üstündədir.","Müəllimin yeni kitabı çarpayının altındadır.","Müəllimlərin kitabları otaqdadır."],0,"كِتَابَا – iki kitab, عَلَى السَّرِيرِ – çarpayının üstündə.",["كِتَابٌ","سَرِيرٌ"]),
ls("q63_54","يَا مُعَلِّمُ، اِئْتِ بِالْقَلَمِ وَالْوَرَقِ.",["Ey müəllim, qələmi və vərəqi gətir.","Ey tələbə, qələmi və vərəqi gətir.","Ey müəllim, qələmi və kitabı gətir."],0,"يَا مُعَلِّمُ – müəllimə müraciət, اِئْتِ بِ – gətir; وَرَقٌ – vərəq.",["اِئْتِ","مُعَلِّمٌ"]),
ls("q63_55","سَأَلْتُ مُعَلِّمِيَّ عَنِ الْحَقِّ وَالْخَيْرِ.",["Müəllimlərimdən haqq və xeyir barədə soruşdum.","Müəllimimdən haqq və xeyir barədə soruşdum.","Müəllimlər məndən haqq barədə soruşdular."],0,"مُعَلِّمِيَّ (təşdidli) cəm «müəllimlərim» deməkdir; təkdə مُعَلِّمِي olardı.",["مُعَلِّمٌ","ـِي"]),
od("q63_56","Şəhərin tələbələri doğru danışandırlar.",["طَالِبُو","الْمَدِينَةِ","صَادِقُونَ","طَالِبُونَ"],"طَالِبُو الْمَدِينَةِ صَادِقُونَ","Muzaf olan düzgün kişi cəmində ن düşür: طَالِبُو الْمَدِينَةِ; xəbər isə ن ilə qalır.",["طَالِبٌ","مَدِينَةٌ"]),
od("q63_57","İki əlimi göyə uzatdım və Rəbbimə dua etdim.",["مَدَدْتُ","يَدَيَّ","إِلَى","السَّمَاءِ","وَدَعَوْتُ","رَبِّي","يَدَايَ"],"مَدَدْتُ يَدَيَّ إِلَى السَّمَاءِ وَدَعَوْتُ رَبِّي","Nəsb halında təsniyə + ـِي: يَدَيَّ. يَدَايَ yalnız rəf halında işlənir.",["يَدٌ","ـِي"]),
mt("q63_58",{"مُعَلِّمٌ":"müəllim","طَالِبٌ":"tələbə","أَتَى":"gəldi","يَأْتِي":"gəlir"}),
pk("q63_59","Təsniyə rəf + ـِي","«Mənim iki gözüm» (rəf halı) ərəbcə hansıdır?",["عَيْنَايَ","عَيْنَيَّ","عَيْنِي"],0,"Rəf halında təsniyə əlifdən sonra يَ alır: عَيْنَايَ (nəsb-cərdə عَيْنَيَّ).",["عَيْنٌ","ـِي"]),
pk("q63_60","كِلَا + əvəzlik (nəsb)","«İki kişini, hər ikisini gördüm» cümləsinin düzgün yazılışını seç:",["رَأَيْتُ الرَّجُلَيْنِ كِلَاهُمَا.","رَأَيْتُ الرَّجُلَيْنِ كِلَيْهِمَا.","رَأَيْتُ الرَّجُلَيْنِ كِلْتَيْهِمَا."],1,"Əvəzliklə كِلَا təsniyə kimi hallanır; nəsbdə كِلَيْهِمَا. كِلْتَيْهِمَا qadın üçündür.",["كِلَا","رَجُلٌ"]),
]
l5=[
ch("q63_61","Hər iki boşluğa uyğun muzafları seç","___ الْمَدِينَةِ وَ ___ الْقَرْيَةِ مُؤْمِنُونَ.",["مُعَلِّمُو ... طَالِبُو","مُعَلِّمُونَ ... طَالِبُونَ","مُعَلِّمِي ... طَالِبِي"],0,"Şəhərin müəllimləri və kəndin tələbələri möminlərdir.","Mübtəda rəf halındadır və muzaf olduğu üçün ن düşür: مُعَلِّمُو، طَالِبُو.",["مُعَلِّمٌ","طَالِبٌ"]),
ch("q63_62","كِلَا və كِلْتَا əvəzliklə (iki boşluq)","جَاءَ الطَّالِبَانِ ___ وَسَأَلْتُ الْبِنْتَيْنِ ___.",["كِلَاهُمَا ... كِلْتَيْهِمَا","كِلَيْهِمَا ... كِلْتَاهُمَا","كِلَاهُمَا ... كِلْتَاهُمَا"],0,"Hər iki tələbə gəldi və hər iki qızdan soruşdum.","Birinci cümlədə rəf halı (كِلَاهُمَا), ikincidə qız üçün nəsb halı (كِلْتَيْهِمَا) lazımdır.",["كِلَا","كِلْتَا"]),
ch("q63_63","Cəm + ـِي və mövsul","أُحِبُّ ___ الَّذِينَ عَلَّمُونِي الدَّرْسَ.",["مُعَلِّمِيَّ","مُعَلِّمِي","مُعَلِّمِينَ"],0,"Mənə dərsi öyrədən müəllimlərimi sevirəm.","Cəm olduğu üçün مُعَلِّمِيَّ (təşdidli) lazımdır; الَّذِينَ də cəm müəllimlərə uyğundur.",["مُعَلِّمٌ","الَّذِينَ"]),
en("q63_64","اِئْتِ-dən sonra düzgün sonluğu seç","أَخَذَ الطَّالِبُ ___ مِنَ الْمُعَلِّمِ وَأَخَذَ يَكْتُبُ.",["الْقَلَمَ","الْقَلَمُ","الْقَلَمِ"],0,"Tələbə müəllimdən qələmi götürdü və yazmağa başladı.","Birinci أَخَذَ tam feldir («götürdü»), məfulu nəsb olunur: الْقَلَمَ.",["أَخَذَ","قَلَمٌ"]),
en("q63_65","İzafədə cəm muzafından sonrakı ismin sonluğu","نَظَرْتُ إِلَى مُعَلِّمِي ___.",["الْقَرْيَةِ","الْقَرْيَةُ","الْقَرْيَةَ"],0,"Kəndin müəllimlərinə baxdım.","Muzafun ileyh məcrurdur: مُعَلِّمِي الْقَرْيَةِ (nəsb-cər halında cəm muzafı ـِي ilə bitir).",["قَرْيَةٌ","مُعَلِّمٌ"]),
en("q63_66","كِلَا-dan sonra xəbərin sonluğu","كِلَا الرَّجُلَيْنِ ___.",["صَالِحٌ","صَالِحًا","صَالِحٍ"],0,"Hər iki kişi salehdir.","كِلَا mübtədadır (təqdiri rəf), xəbər isə tək və mərfu olur: صَالِحٌ.",["كِلَا","صَالِحٌ"]),
ls("q63_67","سَأَلْتُ مُعَلِّمِي الْقَرْيَةِ عَنْ كِلْتَا الْبِنْتَيْنِ.",["Kəndin müəllimlərindən hər iki qız barədə soruşdum.","Kəndin müəllimləri hər iki qızdan soruşdular.","Kəndin müəlliminə iki qızı göndərdim."],0,"سَأَلْتُ – soruşdum; مُعَلِّمِي الْقَرْيَةِ – kəndin müəllimləri (nəsb), كِلْتَا الْبِنْتَيْنِ – hər iki qız.",["كِلْتَا","سَأَلَ"]),
ls("q63_68","يَا طَالِبُ، اِئْتِ بِالْقَلَمَيْنِ وَأْتِ بِالْوَرَقِ.",["Ey tələbə, iki qələmi gətir və vərəqi də gətir.","Ey müəllim, iki qələmi gətir və vərəqi də gətir.","Ey tələbə, qələmi gətir və iki vərəqi də gətir."],0,"الْقَلَمَيْنِ – iki qələm, الْوَرَقِ – vərəq; يَا طَالِبُ – tələbəyə müraciət.",["اِئْتِ","طَالِبٌ"]),
ls("q63_69","سَمِعْتُ مُعَلِّمِيَّ يَقُولُونَ الْحَقَّ.",["Müəllimlərimin haqqı dediyini eşitdim.","Müəllimimin haqqı dediyini eşitdim.","Müəllimlərimin haqqı demədiyini eşitdim."],0,"مُعَلِّمِيَّ – müəllimlərim (cəm); يَقُولُونَ də cəmdir və təsdiqdir.",["مُعَلِّمٌ","حَقٌّ"]),
od("q63_70","Məscidin iki yeni qapısını açdım.",["فَتَحْتُ","بَابَيِ","الْمَسْجِدِ","الْجَدِيدَيْنِ","بَابَا"],"فَتَحْتُ بَابَيِ الْمَسْجِدِ الْجَدِيدَيْنِ","Nəsb halında təsniyə muzaf ن-sız olur: بَابَيِ. Sifət də təsniyə nəsb-cərdədir: الْجَدِيدَيْنِ.",["بَابٌ","جَدِيدٌ"]),
od("q63_71","Qələmi gətir və vərəqi də gətir.",["اِئْتِ","بِالْقَلَمِ","وَأْتِ","بِالْوَرَقِ","وَاِئْتِ"],"اِئْتِ بِالْقَلَمِ وَأْتِ بِالْوَرَقِ","Bağlayıcı وَ-dan sonra اِئْتِ-in vəsl həmzəsi düşür və وَأْتِ olur.",["اِئْتِ","قَلَمٌ"]),
mt("q63_72",{"أَتَى":"gəldi","يَأْتِي":"gəlir","كِلْتَا":"hər ikisi (qadın)","طَالِبٌ":"tələbə"}),
pk("q63_73","Nəsb halında kişi cəmi muzafı","Nəsb halında kişi cəmi muzafı düzgün olan cümləni seç:",["رَأَيْتُ طَالِبُو الْمَدِينَةِ.","رَأَيْتُ طَالِبِي الْمَدِينَةِ.","رَأَيْتُ طَالِبُونَ الْمَدِينَةِ."],1,"Məful nəsb halındadır, kişi cəmi nəsbdə ـِي alır və muzaf olduğundan ن düşür: طَالِبِي.",["طَالِبٌ","مَدِينَةٌ"]),
pk("q63_74","Məqsur isim + ـِي","«Mənim hidayətim və mənim əsam» sözlərinin düzgün cütünü seç:",["هُدَايَ وَعَصَايَ","هُدَيَّ وَعَصَيَّ","هُدِي وَعَصِي"],0,"Sonu sakin əliflə bitən məqsur isim ـِي-yə qoşulanda ي fəthə alır: هُدَايَ، عَصَايَ.",["هُدًى","عَصًا"]),
pk("q63_75","كِلَا qaydası","Hansı cümlədə كِلَا düzgün işlənib?",["جَاءَ كِلَا الرَّجُلَيْنِ.","جَاءَ كِلَيْ الرَّجُلَيْنِ.","جَاءَ كِلَاهُمَا الرَّجُلَيْنِ."],0,"Açıq isimə izafədə كِلَا dəyişmir; كِلَاهُمَا isə yalnız ismin yerinə (və ya ondan sonra) işlənir.",["كِلَا","رَجُلٌ"]),
]
L["63"]=(l4,l5)

# ================= 64 =================
l4=[
ch("q64_46","Başlanğıc felinin xəbərini seç","شَرَعَ الْوَلَدُ ___ الْقُرْآنَ.",["يَقْرَأُ","أَنْ يَقْرَأَ","قَرَأَ"],0,"Oğlan Quran oxumağa başladı.","Başlanğıc felinin xəbəri أَنْ-siz muzari fel olur: شَرَعَ ... يَقْرَأُ.",["شَرَعَ","يَقْرَأُ"]),
ch("q64_47","Qadın cinsli ismlə xəbərin uyğunluğu","بَدَأَتِ الْبِنْتُ ___ إِلَى الْمُعَلِّمِ.",["تَنْظُرُ","يَنْظُرُ","تَنْظُرَ"],0,"Qız müəllimə baxmağa başladı.","Xəbər olan muzari fel qadın ismə uyğun gəlir (تَنْظُرُ) və mərfu qalır, أَنْ yoxdur.",["بَدَأَ","يَنْظُرُ"]),
ch("q64_48","Kişi cəmi ilə muzari xəbər","أَخَذَ الْمُؤْمِنُونَ ___ اللَّهَ.",["يَذْكُرُونَ","يَذْكُرُ","يَذْكُرَانِ"],0,"Möminlər Allahı zikr etməyə başladılar.","Xəbər olan muzari fel mübtəda ilə uzlaşır: كَثِير möminlər – يَذْكُرُونَ.",["أَخَذَ","ـُونَ"]),
ch("q64_49","Başlanğıc felini seç","___ الرَّجُلُ يَعْمَلُ فِي الْبَيْتِ.",["جَعَلَ","يَجْعَلُ","اِجْعَلْ"],0,"Kişi evdə işləməyə başladı.","Başlanğıc feli yalnız mazi formasında işlənir: جَعَلَ، يَجْعَلُ yox.",["جَعَلَ","يَعْمَلُ"]),
en("q64_50","Başlanğıc felinin ismini seç","طَفِقَ ___ يَشْكُرُ اللَّهَ.",["الْمُسْلِمُ","الْمُسْلِمَ","الْمُسْلِمِ"],0,"Müsəlman Allaha şükür etməyə başladı.","Başlanğıc felinin ismi كَانَ-dəki kimi mərfu olur: الْمُسْلِمُ.",["طَفِقَ","مُسْلِمٌ"]),
en("q64_51","Muzari xəbərin məfulunu seç","بَدَأَتِ الْمَرْأَةُ تَكْتُبُ ___.",["الْجُمْلَةَ","الْجُمْلَةُ","الْجُمْلَةِ"],0,"Qadın cümləni yazmağa başladı.","تَكْتُبُ keçidli feldir, məfulu nəsb olunur: الْجُمْلَةَ.",["جُمْلَةٌ","يَكْتُبُ"]),
en("q64_52","İsmi cümlənin xəbərini seç","الْعِلْمُ ___ لِلْقَلْبِ.",["نُورٌ","نُورًا","نُورٍ"],0,"Elm qəlb üçün nurdur.","İsmi cümlədə xəbər mübtəda kimi mərfudur: نُورٌ.",["عِلْمٌ","نُورٌ"]),
ls("q64_53","شَرَعَ الْمُعَلِّمُ يَكْتُبُ الدَّرْسَ عَلَى الْوَرَقِ.",["Müəllim dərsi vərəqin üzərinə yazmağa başladı.","Müəllim dərsi vərəqdən oxumağa başladı.","Tələbə dərsi vərəqin üzərinə yazmağa başladı."],0,"شَرَعَ ... يَكْتُبُ – yazmağa başladı; الْمُعَلِّمُ – müəllim; عَلَى الْوَرَقِ – vərəqin üzərinə.",["شَرَعَ","وَرَقٌ"]),
ls("q64_54","طَفِقَتِ الْبِنْتَانِ تَنْظُرَانِ إِلَى السَّمَاءِ.",["İki qız göyə baxmağa başladı.","İki qız yerə baxmağa başladı.","Qız göyə baxdı."],0,"طَفِقَتِ ... تَنْظُرَانِ – təsniyə, baxmağa başladılar; السَّمَاءِ – göy.",["طَفِقَ","سَمَاءٌ"]),
ls("q64_55","جَاءَ الرَّجُلُ وَأَخَذَ يَذْكُرُ رَبَّهُ فِي اللَّيْلِ.",["Kişi gəldi və gecə Rəbbini zikr etməyə başladı.","Kişi gəldi və gündüz Rəbbini zikr etməyə başladı.","Kişi gecə Rəbbindən qorxub çıxdı."],0,"أَخَذَ يَذْكُرُ – zikr etməyə başladı; فِي اللَّيْلِ – gecə.",["أَخَذَ","لَيْلٌ"]),
od("q64_56","Möminlər Allaha şükür etməyə başladılar.",["شَرَعَ","الْمُؤْمِنُونَ","يَشْكُرُونَ","اللَّهَ","أَنْ"],"شَرَعَ الْمُؤْمِنُونَ يَشْكُرُونَ اللَّهَ","Başlanğıc felindən sonra xəbər أَنْ-siz muzari olur; fel cəmdən əvvəl təkdə qalır.",["شَرَعَ","يَشْكُرُ"]),
od("q64_57","Müəllim gözəl bir cümlə yazmağa başladı.",["أَخَذَ","الْمُعَلِّمُ","يَكْتُبُ","جُمْلَةً","جَمِيلَةً","كَتَبَ"],"أَخَذَ الْمُعَلِّمُ يَكْتُبُ جُمْلَةً جَمِيلَةً","أَخَذَ burada başlanğıc felidir, xəbəri muzari يَكْتُبُ-dur (mazi كَتَبَ yox).",["أَخَذَ","جُمْلَةٌ"]),
mt("q64_58",{"جُمْلَةٌ":"cümlə","فِعْلٌ":"fel, iş","حَرْفٌ":"hərf, ədat","وَرَقٌ":"yarpaq, vərəq"}),
pk("q64_59","Cümlənin növünü tanı","«الشَّمْسُ سِرَاجٌ فِي السَّمَاءِ» hansı növ cümlədir?",["جُمْلَةٌ اسْمِيَّةٌ","جُمْلَةٌ فِعْلِيَّةٌ","حَرْفٌ"],0,"Cümlə isimlə (الشَّمْسُ) başlayır, ona görə ismi cümlədir.",["جُمْلَةٌ","سِرَاجٌ"]),
pk("q64_60","Başlanğıc feli qaydasına uyğun cümlə","Hansı cümlə başlanğıc feli qaydasına uyğundur?",["أَخَذَ الْوَلَدُ يَكْتُبُ.","أَخَذَ الْوَلَدُ أَنْ يَكْتُبَ.","أَخَذَ الْوَلَدُ كَاتِبًا."],0,"Başlanğıc felinin xəbəri yalnız أَنْ-siz muzari fel olur: أَخَذَ الْوَلَدُ يَكْتُبُ.",["أَخَذَ","يَكْتُبُ"]),
]
l5=[
ch("q64_61","Başlanğıc feli və xəbəri (iki boşluq)","___ الطُّلَّابُ ___ الدَّرْسَ.",["شَرَعَ ... يَقْرَؤُونَ","يَشْرَعُ ... قَرَؤُوا","شَرَعَ ... أَنْ يَقْرَؤُوا"],0,"Tələbələr dərsi oxumağa başladılar.","Başlanğıc feli mazidir (شَرَعَ), xəbəri isə أَنْ-siz muzaridir (يَقْرَؤُونَ).",["شَرَعَ","يَقْرَأُ"]),
ch("q64_62","Təsniyə ilə başlanğıc feli (iki boşluq)","___ الْمُعَلِّمَانِ ___ الْجُمْلَةَ عَلَى الْوَرَقِ.",["أَخَذَ ... يَكْتُبَانِ","أَخَذَا ... يَكْتُبَانِ","أَخَذَ ... يَكْتُبُ"],0,"İki müəllim cümləni vərəqin üzərinə yazmağa başladı.","Fel fail-dən əvvəl təkdə (أَخَذَ), xəbər olan muzari isə təsniyə ilə uzlaşır (يَكْتُبَانِ).",["أَخَذَ","ـَانِ"]),
ch("q64_63","Qadın təsniyə ilə xəbər","طَفِقَتِ الْمَرْأَتَانِ ___ فِي الْمَسْجِدِ.",["تَقْرَآنِ","تَقْرَأُ","أَنْ تَقْرَآ"],0,"İki qadın məsciddə oxumağa başladı.","Xəbər təsniyə qadın ismə uyğun gəlir: تَقْرَآنِ; أَنْ qadağandır.",["طَفِقَ","امْرَأَةٌ"]),
en("q64_64","Tam fel kimi أَخَذَ-in məfulunu seç","أَخَذَ الطَّالِبُ ___ مِنَ الْمُعَلِّمِ وَأَخَذَ يَكْتُبُ.",["الْقَلَمَ","الْقَلَمُ","الْقَلَمِ"],0,"Tələbə müəllimdən qələmi götürdü və yazmağa başladı.","Birinci أَخَذَ tam feldir («götürdü»), məfulu nəsb olunur: الْقَلَمَ.",["أَخَذَ","قَلَمٌ"]),
en("q64_65","Başlanğıc feli: qadın ismi","طَفِقَتِ ___ تَقْرَأُ الْقُرْآنَ.",["الْمَرْأَةُ","الْمَرْأَةَ","الْمَرْأَةِ"],0,"Qadın Quran oxumağa başladı.","Başlanğıc felinin ismi mərfudur: الْمَرْأَةُ; xəbər تَقْرَأُ muzaridir.",["طَفِقَ","امْرَأَةٌ"]),
en("q64_66","İzafədə sonluğu seç","شَرَعَ الْمُعَلِّمُ يَقْرَأُ فِي كِتَابِ ___.",["اللَّهِ","اللَّهُ","اللَّهَ"],0,"Müəllim Allahın kitabından oxumağa başladı.","Muzafun ileyh məcrurdur: كِتَابِ اللَّهِ.",["شَرَعَ","كِتَابٌ"]),
ls("q64_67","شَرَعَ الطُّلَّابُ يَكْتُبُونَ وَأَخَذَ الْمُعَلِّمُ يَقْرَأُ الدَّرْسَ.",["Tələbələr yazmağa, müəllim isə dərsi oxumağa başladı.","Tələbələr dərsi oxumağa, müəllim isə yazmağa başladı.","Tələbələr yazdılar və müəllim dərsi oxudu."],0,"İki başlanğıc feli var (شَرَعَ، أَخَذَ): «başladı»; tələbələr yazır, müəllim oxuyur.",["شَرَعَ","أَخَذَ"]),
ls("q64_68","الْقُرْآنُ سِرَاجٌ لِلْقَلْبِ وَنُورٌ لِلنَّاسِ.",["Quran qəlb üçün çıraq, insanlar üçün nurdur.","Quran qəlbə nur gətirdi, insanlar çıraq yandırdılar.","Qəlb Quran üçün çıraq, insanlar isə nurdur."],0,"Cümlə ismi cümlədir: الْقُرْآنُ mübtəda, سِرَاجٌ وَنُورٌ xəbərdir.",["سِرَاجٌ","نُورٌ"]),
ls("q64_69","طَفِقَ الْكَافِرُ يَنْظُرُ إِلَى النَّارِ وَيَخَافُ.",["Kafir oda baxmağa və qorxmağa başladı.","Kafir odun yanına getdi və qorxmadı.","Mömin cənnətə baxmağa başladı."],0,"طَفِقَ ... يَنْظُرُ – baxmağa başladı; النَّارِ – od, وَيَخَافُ – və qorxur.",["طَفِقَ","نَارٌ"]),
od("q64_70","İki qız Rəbbinə şükür etməyə başladı.",["جَعَلَتِ","الْبِنْتَانِ","تَشْكُرَانِ","رَبَّهُمَا","تَشْكُرُ"],"جَعَلَتِ الْبِنْتَانِ تَشْكُرَانِ رَبَّهُمَا","Qadın təsniyə: fel təkdə qalır (جَعَلَتِ), xəbər olan muzari təsniyə olur (تَشْكُرَانِ).",["جَعَلَ","بِنْتٌ"]),
od("q64_71","İki tələbə cümləni yazmağa başladı.",["بَدَأَ","الطَّالِبَانِ","يَكْتُبَانِ","الْجُمْلَةَ","تَكْتُبَانِ"],"بَدَأَ الطَّالِبَانِ يَكْتُبَانِ الْجُمْلَةَ","Kişi təsniyəsi üçün muzari يَكْتُبَانِ olur (تَكْتُبَانِ qadındır); أَنْ yoxdur.",["بَدَأَ","جُمْلَةٌ"]),
mt("q64_72",{"شَرَعَ":"başladı (başlanğıc feli)","طَفِقَ":"başladı (dərhal)","حَرْفٌ":"hərf, ədat","خَلْقٌ":"yaradılış, məxluq"}),
pk("q64_73","Qaydanı pozan cümləni tap","Hansı cümlə başlanğıc feli qaydasını pozur?",["شَرَعَ الطَّالِبُ يَقْرَأُ.","شَرَعَ الطَّالِبُ أَنْ يَقْرَأَ.","شَرَعَ الطَّالِبُ يَكْتُبُ."],1,"Başlanğıc felinin xəbərində أَنْ qoymaq olmaz, çünki iş artıq başlayıb.",["شَرَعَ","أَنْ"]),
pk("q64_74","Feli cümlə və başlanğıc feli","Hansı cümlədə başlanğıc feli işlənib?",["الطَّالِبُ يَقْرَأُ الدَّرْسَ.","أَخَذَ الطَّالِبُ يَقْرَأُ الدَّرْسَ.","قَرَأَ الطَّالِبُ الدَّرْسَ."],1,"Yalnız ikinci cümlədə أَخَذَ «başladı» mənasında, xəbəri muzari يَقْرَأُ ilə işlənib.",["أَخَذَ","دَرْسٌ"]),
pk("q64_75","Başlanğıc feli yalnız mazi","Başlanğıc feli yalnız mazi formada işlənir. Hansı forma bu qaydaya uyğun DEYİL?",["شَرَعَ","طَفِقَ","يَشْرَعُ"],2,"Başlanğıc felləri yalnız mazi formasındadır; muzari يَشْرَعُ bu mənada işlənmir.",["شَرَعَ","طَفِقَ"]),
]
L["64"]=(l4,l5)

TR={
"q62_01":"Səbir edən müsəlmanlar nicat tapanlardır.","q62_02":"Məscidə daxil olan qadınlar salehdirlər.","q62_03":"Ey kişi, haqq üzərində səbir et.","q62_04":"Ey nəfs, Allaha şükür et.","q62_05":"Ey kişi, evə daxil ol.","q62_06":"Ey mömin, Quranı oxu.",
"q62_16":"Şəhərdə işləyən iki kişi gəldi.","q62_17":"Dərsi oxuyan iki qız bunlardır.","q62_18":"Saleh iş görən kəsi sevirəm.","q62_19":"Ey qafil, Allahı zikr etməyi unutma.","q62_20":"Ey oğlan, kitabını oxu.","q62_21":"Ey müsəlman, Allahı çox zikr et.",
"q62_31":"Məscidə daxil olan iki kişidən soruşdum.","q62_32":"Kənddə olan iki bağa baxdım.","q62_33":"Kitabda yazdığın şeyi oxudum.","q62_34":"Ey elm sahibi, bildiyinlə əməl et.","q62_35":"Ey bəndə, Allahın nemətinə şükür et.","q62_36":"Ey qız, dərsi əzbərlə.",
"q63_01":"Tələbənin iki kitabı yenidir.","q63_02":"Şəhərin müəllimləri doğru danışan alimlərdir.","q63_03":"Hər iki bağ gözəldir.","q63_04":"Məscidin iki qapısı açıqdır.","q63_05":"Hər iki tələbə doğru danışandır.","q63_06":"Kəndin müsəlmanları xeyri sevirlər.",
"q63_16":"Şəhərin müəllimlərindən elm haqqında soruşdum.","q63_17":"Bu, yeriyərkən istifadə etdiyim əsamdır.","q63_18":"Hər iki tələbə məscidə gəldi.","q63_19":"Tələbənin iki kitabını oxudum.","q63_20":"Bunlar mənim iki əlimdir.","q63_21":"Otağa get və qələmi gətir.",
"q63_31":"Hər iki tələbədən kitab haqqında soruşdum.","q63_32":"Səhər hər iki otağı açdım.","q63_33":"Dənizdə hər iki gəmiyə baxdım.","q63_34":"Kasıba kömək üçün iki əlimi uzatdım.","q63_35":"Məsciddə hər iki tələbəyə baxdım.","q63_36":"Müəllimlərim bu gün gəldilər və bizə dərsi öyrətdilər.",
"q64_01":"Tələbə dərsi oxumağa başladı.","q64_02":"Müəllim vərəqin üzərinə yazmağa başladı.","q64_03":"Kişi Rəbbini zikr etməyə başladı.","q64_04":"Tələbə cümləni yazmağa başladı.","q64_05":"Oğlan Quranı dinləməyə başladı.","q64_06":"Elm qaranlıqda çıraqdır.",
"q64_16":"Qız hərfləri yazmağa başladı.","q64_17":"Tələbələr müəllimin sözünü dinləməyə başladılar.","q64_18":"Qadınlar Quran oxumağa başladılar.","q64_19":"Tələbə kitaba baxmağa başladı.","q64_20":"Tələbə vərəqin üzərinə bir cümlə yazdı.","q64_21":"Mömin Allaha Onun nemətinə görə şükür etməyə başladı.",
"q64_31":"Tələbə dərsi vərəqin üzərinə yazmağa başladı.","q64_32":"İki tələbə dərsi birlikdə oxumağa başladı.","q64_33":"Müəllimlər tələbələrə ərəb dilini öyrətməyə başladılar.","q64_34":"Mömin Rəbbinə tövbə etməyə başladı.","q64_35":"Tələbə vərəqi müəllimdən götürdü.","q64_36":"Müsəlmanlar məscidin qapılarını açmağa başladılar.",
}
# fix: tr must be proper (swap ch() arg order: tr, hint)
out={"lessons":{},"tr":TR}
for n,(a,b) in L.items():
    out["lessons"][n]={"level4":a,"level5":b}
import sys
json.dump(out,open("/Users/macbook/Desktop/Lisany-agentler/scratchpad/l45/out_b3_unit3.json","w"),ensure_ascii=False,indent=1)
