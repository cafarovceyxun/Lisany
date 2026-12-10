import json
def ch(label,pa,opts,tr,hint,focus,kind="choice"):
    d={"kind":kind,"promptAr":pa,"options":opts,"answer":0,"hint":hint,"focus":focus,"tr":tr}
    if label: d["label"]=label
    return d
def en(pa,opts,tr,hint,focus): return ch(None,pa,opts,tr,hint,focus,"ending")
def li(pa,opts,hint,focus): return {"kind":"listen","promptAr":pa,"options":opts,"answer":0,"hint":hint,"focus":focus}
def od(az,opts,ans,hint,focus): return {"kind":"order","promptAz":az,"options":opts,"orderAnswer":ans,"hint":hint,"focus":focus}
def ma(p): return {"kind":"match","pairs":p}
def pk(w,opts,hint,focus): return {"kind":"pick","label":"Cəmini seç","promptAr":w,"options":opts,"answer":0,"hint":hint,"focus":focus}

L={}
# ---------------- Dərs 16
L4=[
ch("Cansız cəm: yaxın","___ الْأَبْوَابُ الْكَبِيرَةُ فِي الْمَسْجِدِ.",["هَذِهِ","هَؤُلَاءِ","هَذَا"],"Bu böyük qapılar məscidin içindədir.","الْأَبْوَابُ cansız cəmdir — tək qadın işarəsi هَذِهِ işlənir, هَؤُلَاءِ yox.",["هَذِهِ","بَابٌ","كَبِيرٌ","مَسْجِدٌ"]),
ch("Cansız cəm: uzaq","___ الْأَنْهَارُ قَرِيبَةٌ مِنَ الْقَرْيَةِ.",["تِلْكَ","أُولَئِكَ","ذَلِكَ"],"O çaylar kəndə yaxındır.","الْأَنْهَارُ cansız cəmdir — uzaq üçün تِلْكَ işlənir.",["تِلْكَ","نَهَرٌ","قَرِيبٌ","قَرْيَةٌ"]),
ch("Cansız cəm üçün əvəzlik","أَيْنَ الْأَحْجَارُ الصَّغِيرَةُ؟ ___ تَحْتَ الْمَاءِ.",["هِيَ","هُمْ","هُنَّ","هُوَ"],"Kiçik daşlar haradadır? Onlar suyun altındadır.","الْأَحْجَارُ cansız cəmdir — əvəzliyi هِيَ olur (هُمْ، هُنَّ yox).",["هِيَ","حَجَرٌ","تَحْتَ","مَاءٌ"]),
ch("Sifət uyğunluğu","تِلْكَ السُّفُنُ ___ وَقَدِيمَةٌ.",["كَبِيرَةٌ","كَبِيرٌ","كَبِيرُونَ"],"O gəmilər böyük və köhnədir.","السُّفُنُ cansız cəmdir — sifət tək qadın olur: كَبِيرَةٌ.",["تِلْكَ","سَفِينَةٌ","كَبِيرٌ","قَدِيمٌ"]),
en("تِلْكَ النُّجُومُ فِي السَّمَاءِ ___.",["بَعِيدَةٌ","بَعِيدَةً","بَعِيدَةٍ"],"O ulduzlar səmada uzaqdır.","Xəbər mərfudur — tənvinli damma (ـٌ): بَعِيدَةٌ.",["تِلْكَ","نَجْمٌ","سَمَاءٌ","بَعِيدٌ"]),
en("هَذِهِ الْكُتُبُ عَلَى الْحَجَرِ ___.",["الْكَبِيرِ","الْكَبِيرُ","الْكَبِيرَ"],"Bu kitablar böyük daşın üstündədir.","عَلَى-dən sonra الْحَجَرِ məcrurdur, sifəti də məcrur olur: الْكَبِيرِ.",["هَذِهِ","كِتَابٌ","عَلَى","حَجَرٌ","كَبِيرٌ"]),
en("أَيْنَ مِفْتَاحُ ___ الْقَدِيمِ؟",["الْبَابِ","الْبَابُ","الْبَابَ"],"Köhnə qapının açarı haradadır?","مِفْتَاحُ müzafdır — müzaf ileyh الْبَابِ məcrur (ـِ) olur.",["أَيْنَ","مِفْتَاحٌ","بَابٌ","قَدِيمٌ"]),
li("هَذِهِ الْأَبْوَابُ جَدِيدَةٌ وَتِلْكَ الْبُيُوتُ قَدِيمَةٌ.",["Bu qapılar yenidir, o evlər isə köhnədir.","O qapılar yenidir, bu evlər isə köhnədir.","Bu qapılar köhnədir, o evlər isə yenidir."],"هَذِهِ yaxın (bu), تِلْكَ uzaq (o); جَدِيدَةٌ yeni, قَدِيمَةٌ köhnə deməkdir.",["هَذِهِ","تِلْكَ","جَدِيدٌ","قَدِيمٌ"]),
li("أَيْنَ الْقُصُورُ الْكَبِيرَةُ؟ هِيَ بَعِيدَةٌ.",["Böyük saraylar haradadır? Onlar uzaqdır.","Böyük saray haradadır? O uzaqdır.","Böyük saraylar haradadır? Onlar yaxındır."],"الْقُصُورُ cansız cəmdir, هِيَ ilə əvəzlənir; بَعِيدَةٌ uzaq deməkdir.",["أَيْنَ","هِيَ","بَعِيدٌ","كَبِيرٌ"]),
li("لِمَنْ تِلْكَ الْأَقْلَامُ؟ هِيَ لِلْعَالِمِ.",["O qələmlər kimindir? Onlar alimindir.","Bu qələmlər kimindir? Onlar alimindir.","O qələm kimindir? O, alimindir."],"تِلْكَ الْأَقْلَامُ — «o qələmlər»; لِلْعَالِمِ — alimindir.",["لِمَنْ","تِلْكَ","قَلَمٌ","عَالِمٌ"]),
od("Bu böyük bazarlar köhnədir.",["الْكَبِيرَةُ","قَدِيمَةٌ","الْأَسْوَاقُ","هَذِهِ","قَدِيمٌ"],"هَذِهِ الْأَسْوَاقُ الْكَبِيرَةُ قَدِيمَةٌ","Cansız cəm: هَذِهِ + isim + sifət + xəbər, hamısı tək qadın formasında.",["هَذِهِ","سُوقٌ","كَبِيرٌ","قَدِيمٌ"]),
od("Bu qələmlər kiçik, o kitablar isə böyükdür.",["هَذِهِ","الْأَقْلَامُ","صَغِيرَةٌ","وَتِلْكَ","الْكُتُبُ","كَبِيرَةٌ","كَبِيرٌ"],"هَذِهِ الْأَقْلَامُ صَغِيرَةٌ وَتِلْكَ الْكُتُبُ كَبِيرَةٌ","Hər iki xəbər tək qadındır: صَغِيرَةٌ، كَبِيرَةٌ.",["هَذِهِ","تِلْكَ","قَلَمٌ","كِتَابٌ","صَغِيرٌ","كَبِيرٌ"]),
od("Bu böyük kitablar kimindir?",["الْكَبِيرَةُ؟","الْكُتُبُ","هَذِهِ","لِمَنْ","هَؤُلَاءِ"],"لِمَنْ هَذِهِ الْكُتُبُ الْكَبِيرَةُ؟","الْكُتُبُ cansız cəmdir — هَذِهِ işlənir, هَؤُلَاءِ yox.",["لِمَنْ","هَذِهِ","كِتَابٌ","كَبِيرٌ"]),
ma({"مَالٌ":"mal, sərvət","بَلَدٌ":"ölkə, yurd","حَدِيثٌ":"söz, xəbər, hədis","مَلِكٌ":"hökmdar, padşah"}),
pk("بَابٌ",["أَبْوَابٌ","بَابَاتٌ","بُوبُونَ"],"Qırıq cəm: بَابٌ → أَبْوَابٌ (qapılar).",["بَابٌ"]),
]
L5=[
ch("Yaxın və uzaq","___ الْجِبَالُ قَرِيبَةٌ وَ___ الْقُصُورُ بَعِيدَةٌ.",["هَذِهِ ... تِلْكَ","هَذِهِ ... أُولَئِكَ","هَؤُلَاءِ ... أُولَئِكَ","هَذَا ... ذَلِكَ"],"Bu dağlar yaxındır, o saraylar uzaqdır.","Dağlar və saraylar cansız cəmdir — yaxın üçün هَذِهِ, uzaq üçün تِلْكَ.",["هَذِهِ","تِلْكَ","جَبَلٌ","قَصْرٌ"]),
ch("Əvəzlik və məcrur isim","أَيْنَ الْأَقْلَامُ؟ ___ عَلَى ___ الْجَدِيدِ.",["هِيَ ... الْكِتَابِ","هُنَّ ... الْكِتَابِ","هِيَ ... الْكِتَابُ"],"Qələmlər haradadır? Onlar yeni kitabın üstündədir.","الْأَقْلَامُ cansız cəmdir — هِيَ; عَلَى-dən sonra isim və sifəti məcrurdur: الْكِتَابِ الْجَدِيدِ.",["هِيَ","عَلَى","كِتَابٌ","جَدِيدٌ"]),
ch("İki nisbi əvəzlik","الْكُتُبُ ___ فِي الْمَسْجِدِ قَدِيمَةٌ وَالْأَقْلَامُ ___ عَلَى الْحَجَرِ جَدِيدَةٌ.",["الَّتِي ... الَّتِي","الَّذِي ... الَّتِي","الَّتِي ... الَّذِي"],"Məsciddəki kitablar köhnədir, daşın üstündəki qələmlər isə yenidir.","Hər iki isim cansız cəmdir — tək qadın nisbi əvəzliyi الَّتِي işlənir.",["الَّتِي","كِتَابٌ","قَلَمٌ","حَجَرٌ"]),
ch("İnsan yoxsa cansız?","تِلْكَ الْقُصُورُ ___ وَأُولَئِكَ الْمُؤْمِنُونَ ___.",["كَبِيرَةٌ ... صَالِحُونَ","كَبِيرُونَ ... صَالِحُونَ","كَبِيرَةٌ ... صَالِحَةٌ"],"O saraylar böyükdür, o möminlər isə salehdir.","Saraylar cansızdır → tək qadın (كَبِيرَةٌ); möminlər insandır → cəm (صَالِحُونَ).",["تِلْكَ","أُولَئِكَ","قَصْرٌ","مُؤْمِنٌ","صَالِحٌ"]),
en("أَبْوَابُ تِلْكَ ___ قَدِيمَةٌ.",["الْمَدِينَةِ","الْمَدِينَةُ","الْمَدِينَةَ"],"O şəhərin qapıları köhnədir.","أَبْوَابُ müzafdır — müzaf ileyh الْمَدِينَةِ məcrur (ـِ) olur.",["بَابٌ","تِلْكَ","مَدِينَةٌ","قَدِيمٌ"]),
en("هَذِهِ الْكُتُبُ فِي بَيْتِ ___ الصَّالِحِ.",["الرَّجُلِ","الرَّجُلُ","الرَّجُلَ"],"Bu kitablar saleh kişinin evindədir.","بَيْتِ müzafdır — الرَّجُلِ müzaf ileyh olaraq məcrurdur; sifət الصَّالِحِ də məcrurdur.",["هَذِهِ","كِتَابٌ","بَيْتٌ","رَجُلٌ","صَالِحٌ"]),
en("تِلْكَ الطُّرُقُ إِلَى ___ بَعِيدَةٌ.",["الْقَرْيَةِ","الْقَرْيَةُ","الْقَرْيَةَ"],"Kəndə gedən o yollar uzaqdır.","إِلَى ön qoşmadır — ondan sonra isim məcrur (ـِ) olur.",["تِلْكَ","طَرِيقٌ","إِلَى","قَرْيَةٌ"]),
li("هَؤُلَاءِ الْمُسْلِمُونَ فِي الْمَسْجِدِ وَتِلْكَ الْكُتُبُ عَلَى الْحَجَرِ.",["Bu müsəlmanlar məsciddədir, o kitablar isə daşın üstündədir.","O müsəlmanlar məsciddədir, bu kitablar isə daşın üstündədir.","Bu müsəlman məsciddədir, o kitab isə daşın üstündədir."],"هَؤُلَاءِ insan cəmi üçündür (bu), تِلْكَ cansız cəm üçün uzaq işarədir (o).",["هَؤُلَاءِ","تِلْكَ","مُسْلِمٌ","كِتَابٌ"]),
li("أَيْنَ الْأَنْهَارُ الْكَبِيرَةُ؟ هِيَ أَمَامَ الْقَرْيَةِ.",["Böyük çaylar haradadır? Onlar kəndin qarşısındadır.","Böyük çaylar haradadır? Onlar kəndin arxasındadır.","Böyük çay haradadır? O, kəndin qarşısındadır."],"أَمَامَ — «qarşısında», خَلْفَ — «arxasında»; الْأَنْهَارُ cəmdir.",["أَيْنَ","هِيَ","أَمَامَ","قَرْيَةٌ"]),
li("هَذِهِ الْكُتُبُ لِلْعَالِمِ وَتِلْكَ الْأَقْلَامُ لِلْمَلِكِ.",["Bu kitablar alimindir, o qələmlər isə hökmdarındır.","Bu kitablar hökmdarındır, o qələmlər isə alimindir.","Bu kitab alimindir, o qələm isə hökmdarındır."],"لِلْعَالِمِ — alimindir, لِلْمَلِكِ — hökmdarındır; هَذِهِ yaxın, تِلْكَ uzaqdır.",["هَذِهِ","تِلْكَ","عَالِمٌ","مَلِكٌ"]),
od("Bu yeni qələmlər çoxdur."[:0]+"Bu kitablar köhnədir, o qələmlər isə yenidir.",["هَذِهِ","الْكُتُبُ","قَدِيمَةٌ","وَتِلْكَ","الْأَقْلَامُ","جَدِيدَةٌ","جَدِيدٌ"],"هَذِهِ الْكُتُبُ قَدِيمَةٌ وَتِلْكَ الْأَقْلَامُ جَدِيدَةٌ","Cansız cəmin xəbəri tək qadındır: قَدِيمَةٌ، جَدِيدَةٌ.",["هَذِهِ","تِلْكَ","كِتَابٌ","قَلَمٌ","قَدِيمٌ","جَدِيدٌ"]),
od("Daşın üstündəki kitablar köhnədir.",["الْكُتُبُ","الَّتِي","عَلَى","الْحَجَرِ","قَدِيمَةٌ","الَّذِي"],"الْكُتُبُ الَّتِي عَلَى الْحَجَرِ قَدِيمَةٌ","Cansız cəmdən sonra tək qadın nisbi əvəzliyi gəlir: الَّتِي.",["الَّتِي","كِتَابٌ","عَلَى","حَجَرٌ","قَدِيمٌ"]),
od("O böyük saraylar kimindir?",["لِمَنْ","تِلْكَ","الْقُصُورُ","الْكَبِيرَةُ؟","أُولَئِكَ"],"لِمَنْ تِلْكَ الْقُصُورُ الْكَبِيرَةُ؟","الْقُصُورُ cansız cəmdir — uzaq üçün تِلْكَ, sifət الْكَبِيرَةُ.",["لِمَنْ","تِلْكَ","قَصْرٌ","كَبِيرٌ"]),
ma({"قَوْمٌ":"qövm, xalq","قَلْبٌ":"qəlb, ürək","عِلْمٌ":"elm, bilik","لُغَةٌ":"dil"}),
pk("جَبَلٌ",["جِبَالٌ","جَبَلُونَ","جَبَلَاتٌ"],"Qırıq cəm: جَبَلٌ → جِبَالٌ (dağlar).",["جَبَلٌ"]),
]
L["16"]=(L4,L5)

# ---------------- Dərs 17
L4=[
ch("Cansız cəm + sifət","فِي تِلْكَ الْمَدِينَةِ قُصُورٌ ___.",["جَمِيلَةٌ","جَمِيلٌ","جَمِيلُونَ"],"O şəhərdə gözəl saraylar var.","قُصُورٌ cansız cəmdir — sifəti tək qadın olur: جَمِيلَةٌ.",["تِلْكَ","مَدِينَةٌ","قَصْرٌ","جَمِيلٌ"]),
ch("İzafət + xəbər","أَبْوَابُ ذَلِكَ الْبَيْتِ ___.",["صَغِيرَةٌ","صَغِيرٌ","صَغِيرُونَ"],"O evin qapıları kiçikdir.","أَبْوَابُ cansız cəmdir — xəbər tək qadın: صَغِيرَةٌ.",["بَابٌ","ذَلِكَ","بَيْتٌ","صَغِيرٌ"]),
ch("Əvəzlik","الْأَقْلَامُ عَلَى الْكِتَابِ، ___ جَدِيدَةٌ.",["هِيَ","هُمْ","هُنَّ","هُوَ"],"Qələmlər kitabın üstündədir, onlar yenidir.","الْأَقْلَامُ cansız cəmdir — əvəzliyi هِيَ olur.",["هِيَ","قَلَمٌ","عَلَى","جَدِيدٌ"]),
ch("Miqdar sifəti","فِي الْقَرْيَةِ أَشْجَارٌ ___.",["كَثِيرَةٌ","كَثِيرٌ","كَثِيرُونَ"],"Kənddə çoxlu ağaclar var.","أَشْجَارٌ cansız cəmdir — كَثِيرَةٌ tək qadın formasındadır.",["قَرْيَةٌ","شَجَرَةٌ","كَثِيرٌ"]),
en("فِي الْمَسْجِدِ كُتُبٌ ___.",["كَثِيرَةٌ","كَثِيرَةً","كَثِيرَةٍ"],"Məsciddə çoxlu kitablar var.","كُتُبٌ tənvinli damma ilə mərfudur — sifəti də mərfu olur: كَثِيرَةٌ.",["مَسْجِدٌ","كِتَابٌ","كَثِيرٌ"]),
en("أَبْوَابُ ___ الْكَبِيرَةِ جَمِيلَةٌ.",["الْمَدِينَةِ","الْمَدِينَةُ","الْمَدِينَةَ"],"Böyük şəhərin qapıları gözəldir.","أَبْوَابُ müzafdır; sifət الْكَبِيرَةِ məcrurdur, deməli isim də الْمَدِينَةِ olur.",["بَابٌ","مَدِينَةٌ","كَبِيرٌ","جَمِيلٌ"]),
en("الْأَحْجَارُ تَحْتَ ___ كَثِيرَةٌ.",["الشَّجَرَةِ","الشَّجَرَةُ","الشَّجَرَةَ"],"Ağacın altında daşlar çoxdur.","تَحْتَ ön qoşmadır — ondan sonra isim məcrur (ـِ) olur.",["حَجَرٌ","تَحْتَ","شَجَرَةٌ","كَثِيرٌ"]),
li("فِي الْجَنَّةِ سُرُرٌ مَرْفُوعَةٌ وَأَنْهَارٌ كَثِيرَةٌ.",["Cənnətdə hündür taxtlar və çoxlu çaylar var.","Cənnətdə hündür taxtlar və az çaylar var.","Cənnətdə hündür taxt və çoxlu çay var."],"سُرُرٌ və أَنْهَارٌ cəmdir; كَثِيرَةٌ — çox, قَلِيلَةٌ — az.",["جَنَّةٌ","سَرِيرٌ","نَهَرٌ","كَثِيرٌ"]),
li("أَبْوَابُ الْبَيْتِ الْجَدِيدِ جَمِيلَةٌ.",["Yeni evin qapıları gözəldir.","Yeni evin qapısı gözəldir.","Köhnə evin qapıları gözəldir."],"أَبْوَابُ — qapılar (cəm); الْجَدِيدِ — yeni; جَمِيلَةٌ — gözəl.",["بَابٌ","بَيْتٌ","جَدِيدٌ","جَمِيلٌ"]),
li("الْكُتُبُ عَلَى السَّرِيرِ وَالْأَقْلَامُ تَحْتَ السَّرِيرِ.",["Kitablar taxtın üstündə, qələmlər isə taxtın altındadır.","Kitablar taxtın altında, qələmlər isə taxtın üstündədir.","Kitablar və qələmlər taxtın üstündədir."],"عَلَى — üstündə, تَحْتَ — altında.",["كِتَابٌ","قَلَمٌ","سَرِيرٌ","عَلَى","تَحْتَ"]),
od("Böyük məscidin qapıları açıqdır.",["مَفْتُوحَةٌ","الْكَبِيرِ","الْمَسْجِدِ","أَبْوَابُ","الْمَسْجِدُ"],"أَبْوَابُ الْمَسْجِدِ الْكَبِيرِ مَفْتُوحَةٌ","İzafətdə müzaf ileyh məcrurdur (الْمَسْجِدِ), xəbər tək qadındır (مَفْتُوحَةٌ).",["بَابٌ","مَسْجِدٌ","كَبِيرٌ"]),
od("Böyük şəhərin qapıları genişdir.",["أَبْوَابُ","الْمَدِينَةِ","الْكَبِيرَةِ","وَاسِعَةٌ","وَاسِعٌ"],"أَبْوَابُ الْمَدِينَةِ الْكَبِيرَةِ وَاسِعَةٌ","Sifət الْكَبِيرَةِ مَدِينَةٌ-yə aiddir, xəbər isə cəmə uyğun tək qadındır: وَاسِعَةٌ.",["بَابٌ","مَدِينَةٌ","كَبِيرٌ","وَاسِعٌ"]),
od("Cənnətin meyvələri çoxdur və gözəldir.",["ثِمَارُ","الْجَنَّةِ","كَثِيرَةٌ","وَجَمِيلَةٌ","وَجَمِيلٌ"],"ثِمَارُ الْجَنَّةِ كَثِيرَةٌ وَجَمِيلَةٌ","Cansız cəmin hər iki xəbəri tək qadındır: كَثِيرَةٌ، جَمِيلَةٌ.",["جَنَّةٌ","كَثِيرٌ","جَمِيلٌ"]),
ma({"ثَمَرٌ":"meyvə, bəhrə","طَعَامٌ":"yemək, qida","وَاسِعٌ":"geniş","مَرْفُوعٌ":"uca, hündür"}),
pk("قَلَمٌ",["أَقْلَامٌ","قَلَمُونَ","قَلَامٌ"],"Qırıq cəm: قَلَمٌ → أَقْلَامٌ (qələmlər).",["قَلَمٌ"]),
]
L5=[
ch("İnsan və cansız","فِي ذَلِكَ الْبَلَدِ مُسْلِمُونَ ___ وَبُيُوتٌ ___.",["صَالِحُونَ ... وَاسِعَةٌ","صَالِحَةٌ ... وَاسِعُونَ","صَالِحُونَ ... وَاسِعُونَ"],"O ölkədə saleh müsəlmanlar və geniş evlər var.","Müsəlmanlar insandır → ـُونَ; evlər cansız cəmdir → tək qadın.",["بَلَدٌ","مُسْلِمٌ","صَالِحٌ","بَيْتٌ","وَاسِعٌ"]),
ch("İki cansız cəm","هَذِهِ الْقُصُورُ ___ وَتِلْكَ الْأَسْوَاقُ ___.",["قَدِيمَةٌ ... وَاسِعَةٌ","قَدِيمَةٌ ... وَاسِعٌ","قَدِيمُونَ ... وَاسِعَةٌ"],"Bu saraylar köhnədir, o bazarlar isə genişdir.","Hər iki isim cansız cəmdir — hər iki xəbər tək qadındır.",["هَذِهِ","تِلْكَ","قَصْرٌ","سُوقٌ","قَدِيمٌ","وَاسِعٌ"]),
ch("Nisbi əvəzlik","الصُّحُفُ ___ عَلَى السَّرِيرِ مُطَهَّرَةٌ.",["الَّتِي","الَّذِي"],"Taxtın üstündəki səhifələr pakdır.","الصُّحُفُ cansız cəmdir — tək qadın nisbi əvəzliyi الَّتِي işlənir.",["الَّتِي","سَرِيرٌ","مُطَهَّرٌ"]),
ch("Əvəzlik seçimi","أَيْنَ الْأَوْلَادُ؟ ___ فِي الْمَسْجِدِ. وَأَيْنَ الْكُتُبُ؟ ___ فِي الْبَيْتِ.",["هُمْ ... هِيَ","هِيَ ... هُمْ","هُمْ ... هُمْ"],"Oğlanlar haradadır? Onlar məsciddədir. Kitablar haradadır? Onlar evdədir.","Oğlanlar insandır → هُمْ; kitablar cansız cəmdir → هِيَ.",["هُمْ","هِيَ","وَلَدٌ","كِتَابٌ"]),
en("تِلْكَ الْبُيُوتُ الْقَدِيمَةُ فِي ___ الْبَعِيدَةِ.",["الْقَرْيَةِ","الْقَرْيَةُ","الْقَرْيَةَ"],"O köhnə evlər uzaq kənddədir.","فِي-dən sonra isim məcrurdur; sifət الْبَعِيدَةِ də məcrur olduğu üçün isim الْقَرْيَةِ olur.",["تِلْكَ","بَيْتٌ","قَدِيمٌ","قَرْيَةٌ","بَعِيدٌ"]),
en("ثِمَارُ هَذِهِ ___ كَثِيرَةٌ.",["الْأَشْجَارِ","الْأَشْجَارُ","الْأَشْجَارَ"],"Bu ağacların meyvələri çoxdur.","ثِمَارُ müzafdır — müzaf ileyh الْأَشْجَارِ məcrurdur (ـِ).",["هَذِهِ","شَجَرَةٌ","كَثِيرٌ"]),
en("فِي الْجَنَّةِ سُرُرٌ مَرْفُوعَةٌ وَثِمَارٌ ___.",["كَثِيرَةٌ","كَثِيرَةً","كَثِيرَةٍ","كَثِيرٌ"],"Cənnətdə hündür taxtlar və çoxlu meyvələr var.","ثِمَارٌ cansız cəm və qeyri-müəyyəndir — sifəti tənvinli damma ilə tək qadındır: كَثِيرَةٌ.",["جَنَّةٌ","سَرِيرٌ","مَرْفُوعٌ","كَثِيرٌ"]),
li("هَذِهِ الْقُصُورُ قَدِيمَةٌ وَتِلْكَ السُّفُنُ جَدِيدَةٌ وَالْأَسْوَاقُ وَاسِعَةٌ.",["Bu saraylar köhnədir, o gəmilər yenidir, bazarlar isə genişdir.","Bu saraylar yenidir, o gəmilər köhnədir, bazarlar isə genişdir.","Bu saraylar köhnədir, o gəmilər yenidir, bazarlar isə kiçikdir."],"قَدِيمَةٌ — köhnə, جَدِيدَةٌ — yeni, وَاسِعَةٌ — geniş.",["هَذِهِ","تِلْكَ","قَصْرٌ","سَفِينَةٌ","سُوقٌ","وَاسِعٌ"]),
li("أَيْنَ السُّفُنُ الْكَبِيرَةُ؟ هِيَ فِي الْبَحْرِ.",["Böyük gəmilər haradadır? Onlar dənizdədir.","Böyük gəmi haradadır? O, dənizdədir.","Böyük gəmilər haradadır? Onlar çaydadır."],"السُّفُنُ cəmdir (هِيَ — onlar); الْبَحْرِ — dəniz.",["أَيْنَ","سَفِينَةٌ","هِيَ","بَحْرٌ"]),
li("أَبْوَابُ ذَلِكَ الْمَسْجِدِ مَفْتُوحَةٌ وَكُتُبُهُ قَيِّمَةٌ.",["O məscidin qapıları açıqdır, kitabları isə dəyərlidir.","O məscidin qapıları açıqdır, kitabları isə köhnədir.","Bu məscidin qapıları açıqdır, kitabları isə dəyərlidir."],"ذَلِكَ — o, كُتُبُهُ — onun kitabları; قَيِّمَةٌ — dəyərli.",["بَابٌ","ذَلِكَ","مَسْجِدٌ","كِتَابٌ","قَيِّمٌ"]),
od("Bu yeni qələmlər çoxdur.",["الْجَدِيدَةُ","كَثِيرَةٌ","هَذِهِ","الْأَقْلَامُ","كَثِيرٌ"],"هَذِهِ الْأَقْلَامُ الْجَدِيدَةُ كَثِيرَةٌ","Sifət də, xəbər də cansız cəmə uyğun tək qadındır.",["هَذِهِ","قَلَمٌ","جَدِيدٌ","كَثِيرٌ"]),
od("Bu kitablar dəyərlidir, o səhifələr isə pakdır.",["هَذِهِ","الْكُتُبُ","قَيِّمَةٌ","وَتِلْكَ","الصُّحُفُ","مُطَهَّرَةٌ","قَيِّمٌ"],"هَذِهِ الْكُتُبُ قَيِّمَةٌ وَتِلْكَ الصُّحُفُ مُطَهَّرَةٌ","Hər iki xəbər tək qadındır: قَيِّمَةٌ، مُطَهَّرَةٌ.",["هَذِهِ","تِلْكَ","كِتَابٌ","قَيِّمٌ","مُطَهَّرٌ"]),
od("Hökmdarın kitabları dəyərlidir, sarayın qapıları isə böyükdür.",["كُتُبُ","الْمَلِكِ","قَيِّمَةٌ","وَأَبْوَابُ","الْقَصْرِ","كَبِيرَةٌ","قَيِّمٌ"],"كُتُبُ الْمَلِكِ قَيِّمَةٌ وَأَبْوَابُ الْقَصْرِ كَبِيرَةٌ","İzafətdə müzaf ileyh məcrurdur (الْمَلِكِ، الْقَصْرِ); xəbərlər tək qadındır.",["كِتَابٌ","مَلِكٌ","بَابٌ","قَصْرٌ","قَيِّمٌ","كَبِيرٌ"]),
ma({"قَيِّمٌ":"doğru, dəyərli","كَرِيمٌ":"səxavətli, şərəfli","حَكِيمٌ":"hikmətli","فَقِيرٌ":"kasıb, fəqir"}),
pk("حَجَرٌ",["أَحْجَارٌ","حَجَرُونَ","أَحْجُرٌ"],"Qırıq cəm: حَجَرٌ → أَحْجَارٌ (daşlar).",["حَجَرٌ"]),
]
L["17"]=(L4,L5)

# ---------------- Dərs 18
L4=[
ch("İkili işarə (kişi)","___ وَلَدَانِ صَغِيرَانِ.",["هَذَانِ","هَاتَانِ","هَذَا","هَؤُلَاءِ"],"Bu ikisi kiçik oğlandır.","وَلَدَانِ kişi ikilisidir — işarə əvəzliyi هَذَانِ olur.",["هَذَانِ","وَلَدٌ","صَغِيرٌ"]),
ch("İkili işarə (qadın)","___ أُخْتَانِ كَبِيرَتَانِ.",["هَاتَانِ","هَذَانِ","هَذِهِ"],"Bu ikisi böyük bacıdır.","أُخْتَانِ qadın ikilisidir — هَاتَانِ işlənir.",["هَاتَانِ","أُخْتٌ","كَبِيرٌ"]),
ch("İkili sifət","الْكِتَابَانِ ___.",["جَدِيدَانِ","جَدِيدٌ","جَدِيدَةٌ"],"Hər iki kitab yenidir.","الْكِتَابَانِ ikilidir — xəbər də ikili olur: جَدِيدَانِ.",["كِتَابٌ","جَدِيدٌ"]),
ch("İkili isim + sifət","فِي الْبَيْتِ بَابَانِ ___.",["كَبِيرَانِ","كَبِيرٌ","كَبِيرَةٌ"],"Evdə iki böyük qapı var.","بَابَانِ ikilidir — sifəti də ikili olur: كَبِيرَانِ.",["بَيْتٌ","بَابٌ","كَبِيرٌ"]),
en("كَمْ ___ فِي الْمَدِينَةِ الْكَبِيرَةِ؟",["سُوقًا","سُوقٌ","سُوقٍ"],"Böyük şəhərdə neçə bazar var?","كَمْ-dən sonra isim TƏK və tənvinli fəthəli (ـًا) olur: سُوقًا.",["كَمْ","سُوقٌ","مَدِينَةٌ","كَبِيرٌ"]),
en("عِنْدِي ___ كَبِيرَانِ.",["بَيْتَانِ","بَيْتٌ","بَيْتَيْنِ"],"Məndə iki böyük ev var.","بَيْتَانِ mübtədadır — mərfu ikili sonluğu ـَانِ: بَيْتَانِ.",["عِنْدَ","بَيْتٌ","كَبِيرٌ"]),
en("كَمْ ___ فِي السَّمَاءِ؟",["نَجْمًا","نَجْمٌ","نَجْمٍ"],"Səmada neçə ulduz var?","كَمْ + tək isim + ـًا: نَجْمًا.",["كَمْ","نَجْمٌ","سَمَاءٌ"]),
li("هَاتَانِ الْمَدِينَتَانِ كَبِيرَتَانِ وَبَعِيدَتَانِ.",["Bu iki şəhər böyük və uzaqdır.","Bu iki şəhər böyük və yaxındır.","Bu şəhərlər böyük və uzaqdır."],"هَاتَانِ və ـَتَانِ sonluqları qadın ikilisidir (iki şəhər).",["هَاتَانِ","مَدِينَةٌ","كَبِيرٌ","بَعِيدٌ"]),
li("كَمْ كِتَابًا عَلَى السَّرِيرِ؟",["Taxtın üstündə neçə kitab var?","Taxtın üstündə iki kitab var.","Taxtın altında neçə kitab var?"],"كَمْ — neçə? (sual), عَلَى — üstündə.",["كَمْ","كِتَابٌ","عَلَى","سَرِيرٌ"]),
li("لِلْوَلَدِ أُذُنَانِ وَعَيْنَانِ وَرِجْلَانِ.",["Oğlanın iki qulağı, iki gözü və iki ayağı var.","Oğlanın iki qulağı, iki əli və iki ayağı var.","Oğlanın iki qulağı, iki gözü və iki əli var."],"أُذُنَانِ — iki qulaq, عَيْنَانِ — iki göz, رِجْلَانِ — iki ayaq.",["وَلَدٌ","أُذُنٌ","عَيْنٌ","رِجْلٌ"]),
od("Məndə iki yeni qələm var.",["عِنْدِي","قَلَمَانِ","جَدِيدَانِ","جَدِيدٌ"],"عِنْدِي قَلَمَانِ جَدِيدَانِ","İsim və sifət ikilidir: قَلَمَانِ جَدِيدَانِ.",["عِنْدَ","قَلَمٌ","جَدِيدٌ"]),
od("Bu iki ağac kimindir?",["لِمَنْ","هَاتَانِ","الشَّجَرَتَانِ؟","هَذَانِ"],"لِمَنْ هَاتَانِ الشَّجَرَتَانِ؟","شَجَرَتَانِ qadın ikilisidir — هَاتَانِ işlənir.",["لِمَنْ","هَاتَانِ","شَجَرَةٌ"]),
od("Bu şəhərdə neçə məscid var?",["كَمْ","مَسْجِدًا","فِي","هَذِهِ","الْمَدِينَةِ؟","مَسْجِدٌ"],"كَمْ مَسْجِدًا فِي هَذِهِ الْمَدِينَةِ؟","كَمْ cümlənin əvvəlində gəlir, ardınca tək isim ـًا ilə: مَسْجِدًا.",["كَمْ","مَسْجِدٌ","هَذِهِ","مَدِينَةٌ"]),
ma({"يَوْمٌ":"gün","نَهَارٌ":"gündüz","لَيْلٌ":"gecə","سَنَةٌ":"il"}),
pk("يَوْمٌ",["أَيَّامٌ","يَوْمَانِ","يَوْمُونَ"],"Qırıq cəm: يَوْمٌ → أَيَّامٌ (günlər); يَوْمَانِ isə ikilidir (iki gün).",["يَوْمٌ"]),
]
L5=[
ch("İkili xəbər","___ بِنْتَانِ ___.",["هَاتَانِ ... كَبِيرَتَانِ","هَذَانِ ... كَبِيرَانِ","هَاتَانِ ... كَبِيرَانِ"],"Bu ikisi böyük qızdır.","بِنْتَانِ qadın ikilisidir — هَاتَانِ və sifət كَبِيرَتَانِ.",["هَاتَانِ","بِنْتٌ","كَبِيرٌ"]),
ch("كَمْ və cavab","كَمْ ___ عِنْدَكَ؟ عِنْدِي ___ اثْنَانِ.",["أَخًا ... أَخَوَانِ","أَخٌ ... أَخَوَانِ","أَخًا ... أَخَيْنِ"],"Neçə qardaşın var? Məndə iki qardaş var.","كَمْ-dən sonra ـًا (أَخًا); cavabda mübtəda mərfu ikili: أَخَوَانِ.",["كَمْ","أَخٌ","اثْنَانِ","عِنْدَ"]),
ch("Cansız cəm və ikili","الْكُتُبُ ___ وَالْكِتَابَانِ ___.",["جَدِيدَةٌ ... قَدِيمَانِ","جَدِيدَةٌ ... قَدِيمٌ","جَدِيدَانِ ... قَدِيمَانِ"],"Kitablar yenidir, iki kitab isə köhnədir.","الْكُتُبُ cansız cəmdir → tək qadın; الْكِتَابَانِ ikilidir → ـَانِ.",["كِتَابٌ","جَدِيدٌ","قَدِيمٌ"]),
ch("İnsan cəmi və ikili","هَؤُلَاءِ الْأَوْلَادُ ___ وَهَذَانِ الْوَلَدَانِ ___.",["صَالِحُونَ ... صَالِحَانِ","صَالِحُونَ ... صَالِحٌ","صَالِحَانِ ... صَالِحُونَ"],"Bu oğlanlar salehdir, bu iki oğlan da salehdir.","İnsan cəmi → ـُونَ; ikili → ـَانِ.",["هَؤُلَاءِ","هَذَانِ","وَلَدٌ","صَالِحٌ"]),
en("هَاتَانِ ___ جَمِيلَتَانِ.",["قَرْيَتَانِ","قَرْيَتَيْنِ","قَرْيَةٌ","قَرْيَاتٌ"],"Bunlar iki gözəl kənddir.","Qadın ikilisində ة → ت: قَرْيَتَانِ; xəbər mərfudur, ona görə ـَانِ.",["هَاتَانِ","قَرْيَةٌ","جَمِيلٌ"]),
en("الْأَقْلَامُ تَحْتَ ___ الْجَدِيدَيْنِ.",["الْكِتَابَيْنِ","الْكِتَابَانِ","الْكِتَابِ"],"Qələmlər iki yeni kitabın altındadır.","تَحْتَ-dən sonra isim məcrur olur; ikilidə məcrur sonluq ـَيْنِ: الْكِتَابَيْنِ.",["قَلَمٌ","تَحْتَ","كِتَابٌ","جَدِيدٌ"]),
en("كَمْ ___ فِي الْقَصْرِ الْكَبِيرِ؟",["بَابًا","بَابٌ","بَابٍ","أَبْوَابٌ"],"Böyük sarayda neçə qapı var?","كَمْ-dən sonra tək isim ـًا ilə gəlir: بَابًا.",["كَمْ","بَابٌ","قَصْرٌ","كَبِيرٌ"]),
li("هَاتَانِ الْأُخْتَانِ كَبِيرَتَانِ وَهَذَانِ الْأَخَوَانِ صَغِيرَانِ.",["Bu iki bacı böyükdür, bu iki qardaş isə kiçikdir.","Bu iki bacı kiçikdir, bu iki qardaş isə böyükdür.","Bu iki qardaş böyükdür, bu iki bacı isə kiçikdir."],"هَاتَانِ qadın, هَذَانِ kişi ikilisidir: أُخْتَانِ — iki bacı, أَخَوَانِ — iki qardaş.",["هَاتَانِ","هَذَانِ","أُخْتٌ","أَخٌ","كَبِيرٌ","صَغِيرٌ"]),
li("لِلْوَلَدِ يَدَانِ وَرِجْلَانِ وَقَلْبٌ وَاحِدٌ.",["Oğlanın iki əli, iki ayağı və bir ürəyi var.","Oğlanın iki əli, iki ayağı və iki ürəyi var.","Oğlanın bir əli, iki ayağı və bir ürəyi var."],"يَدَانِ — iki əl, رِجْلَانِ — iki ayaq, قَلْبٌ وَاحِدٌ — bir ürək.",["وَلَدٌ","يَدٌ","رِجْلٌ","قَلْبٌ","وَاحِدٌ"]),
li("كَمْ بَابًا فِي الْقَصْرِ؟ فِيهِ بَابَانِ كَبِيرَانِ.",["Sarayda neçə qapı var? Orada iki böyük qapı var.","Sarayda neçə qapı var? Orada iki kiçik qapı var.","Evdə neçə qapı var? Orada iki böyük qapı var."],"الْقَصْرِ — saray, بَابَانِ كَبِيرَانِ — iki böyük qapı.",["كَمْ","بَابٌ","قَصْرٌ","فِيهِ","كَبِيرٌ"]),
od("Bu iki yeni qələm kimindir?",["لِمَنْ","هَذَانِ","الْقَلَمَانِ","الْجَدِيدَانِ؟","هَذِهِ"],"لِمَنْ هَذَانِ الْقَلَمَانِ الْجَدِيدَانِ؟","قَلَمَانِ kişi ikilisidir — هَذَانِ; sifət də ikilidir: الْجَدِيدَانِ.",["لِمَنْ","هَذَانِ","قَلَمٌ","جَدِيدٌ"]),
od("Bu alimin neçə kitabı var?",["كَمْ","كِتَابًا","عِنْدَ","هَذَا","الْعَالِمِ؟","الْعَالِمُ؟"],"كَمْ كِتَابًا عِنْدَ هَذَا الْعَالِمِ؟","عِنْدَ-dən sonra isim məcrurdur: الْعَالِمِ؛ كَمْ-dən sonra isim ـًا ilə gəlir: كِتَابًا.",["كَمْ","كِتَابٌ","عِنْدَ","هَذَا","عَالِمٌ"]),
od("Bu iki oğlan salehdir, bu iki qız isə kiçikdir.",["هَذَانِ","الْوَلَدَانِ","صَالِحَانِ","وَهَاتَانِ","الْبِنْتَانِ","صَغِيرَتَانِ","صَغِيرَانِ"],"هَذَانِ الْوَلَدَانِ صَالِحَانِ وَهَاتَانِ الْبِنْتَانِ صَغِيرَتَانِ","Kişi ikilisi: صَالِحَانِ; qadın ikilisi: صَغِيرَتَانِ.",["هَذَانِ","هَاتَانِ","وَلَدٌ","بِنْتٌ","صَالِحٌ","صَغِيرٌ"]),
ma({"اثْنَانِ":"iki","هَذَانِ":"bu ikisi (kişi)","شَهْرٌ":"ay (təqvim)","نَهَارٌ":"gündüz"}),
pk("رِجْلٌ",["أَرْجُلٌ","رِجْلَانِ","رِجْلُونَ"],"Qırıq cəm: رِجْلٌ → أَرْجُلٌ (ayaqlar); رِجْلَانِ isə ikilidir (iki ayaq).",["رِجْلٌ"]),
]
L["18"]=(L4,L5)

out={"lessons":{},"tr":{}}
for n,(a,b) in L.items():
    for lv,base,qs in(("level4",46,a),("level5",61,b)):
        assert len(qs)==15,(n,lv,len(qs))
        for i,q in enumerate(qs):
            q=dict(q); q["id"]=f"q{n}_{base+i:02d}"
            q={k:q[k] for k in ["id","kind","label","promptAr","promptAz","options","answer","orderAnswer","hint","focus","pairs","tr"] if k in q}
            out["lessons"].setdefault(n,{}).setdefault(lv,[]).append(q)

T={}
T.update({16:{1:"Bu kitablar yenidir.",2:"O saraylar böyükdür.",4:"Qələmlər haradadır? Onlar evdədir.",7:"Bu kişilər salehdir, bu evlər isə köhnədir.",9:"Çaylar böyükdür.",11:"Daşın üstündəki kitablar yenidir.",13:"Bu yollar uzaqdır.",16:"Bu çaylar böyükdür.",17:"Bu müsəlmanlar məsciddədir.",18:"Evlər haradadır? Onlar kənddədir.",19:"Şəhərdəki saraylar böyükdür.",20:"O ağaclar böyükdür.",21:"Bu meyvələr ağacdandır.",22:"Kitablar evdədir.",31:"Saraylar haradadır? Onlar uzaqdır.",32:"O dağlar böyükdür, bu möminlər isə salehdir.",33:"O saraylar kimindir?",34:"Bacılar haradadır? Onlar evdədir.",35:"O saraylar uzaqdır.",36:"Bu kitablar ev sahibinindir.",37:"O çaylar böyük şəhərdədir."},
17:{1:"Onlarda dəyərli kitablar var.",2:"Orada hündür taxtlar var.",4:"Kənddə ağaclar çoxdur.",7:"Dənizdə gəmilər azdır.",9:"Sarayın qapıları böyükdür.",11:"Bunlar pak səhifələrdir.",13:"Səhifələr taxtın üstündədir.",16:"Evdə yeni kitablar var.",17:"Evlərin qapıları kiçikdir.",18:"Yer üzündə çaylar çoxdur.",19:"Bunlar geniş evlərdir.",20:"Kənddə ağaclar çoxdur.",21:"Məscidin qapıları böyükdür.",22:"Bunlar hündür taxtlardır.",31:"O evlər geniş, ağaclar isə çoxdur.",32:"Bu müsəlmanlar salehdir, bu kitablar isə dəyərlidir.",33:"Sarayın qapıları böyükdür, cənnətin taxtları isə hündürdür.",34:"Kənddə az evlər var, onlar kiçikdir.",35:"Yeni evin qapıları böyükdür.",36:"Sarayda çoxlu taxtlar var.",37:"Dağda daşlar çoxdur."},
18:{1:"Məndə iki kitab var.",2:"Səndə neçə qələm var?",4:"Bu ikisi saleh kişidir.",5:"Bu ikisi kiçik qızdır.",9:"Bu ikisi böyük ağacdır.",11:"Evdə neçə qapı var?",13:"Oğlanın iki əli və iki ayağı var.",16:"Məndə iki yeni kitab var.",17:"Bu ikisi böyük qapıdır.",18:"Bu ikisi böyük şəhərdir.",19:"Neçə qardaşın var?",20:"Şəhərdə neçə məscid var?",21:"Mənim iki kiçik qardaşım var.",22:"Kənddə neçə ev var?",31:"Bu kitablar yenidir, bu iki qələm də yenidir.",32:"O ağaclar böyükdür, bu ikisi isə kiçik ağacdır.",33:"Səndə neçə kitab var? Məndə iki kitab var.",34:"İki kənd uzaqdır, evlər isə azdır.",35:"Bu ikisi böyük dənizdir.",36:"Cənnətdə neçə ağac var?",37:"Mənim iki kiçik bacım var."}})
for n,m in T.items():
    for k,v in m.items(): out["tr"][f"q{n}_{k:02d}"]=v
json.dump(out,open("/Users/macbook/Desktop/Lisany-agentler/scratchpad/l45/out_unit6.json","w"),ensure_ascii=False,indent=1)
