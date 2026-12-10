import json
def C(i,label,p,o,a,hint,focus,tr,kind="choice"):
    d={"id":i,"kind":kind}
    if label: d["label"]=label
    d.update({"promptAr":p,"options":o,"answer":a,"hint":hint,"focus":focus,"tr":tr}); return d
def E(i,p,o,a,hint,focus,tr): return C(i,None,p,o,a,hint,focus,tr,"ending")
def L(i,p,o,hint,focus): return {"id":i,"kind":"listen","promptAr":p,"options":o,"answer":0,"hint":hint,"focus":focus}
def O(i,az,o,ans,hint,focus): return {"id":i,"kind":"order","promptAz":az,"options":o,"orderAnswer":ans,"hint":hint,"focus":focus}
def P(i,label,az,o,hint,focus): return {"id":i,"kind":"pick","label":label,"promptAz":az,"options":o,"answer":0,"hint":hint,"focus":focus}
def M(i,pairs): return {"id":i,"kind":"match","pairs":pairs}
def ordtiles(ans,extra): return ans.split(" ")+extra

lessons={}
# ---------------- 53 ----------------
l4=[
C("q53_46","İki qadın — keçmiş zaman","الْمَرْأَتَانِ ___ مِنَ الْمَدِينَةِ وَدَخَلَتَا الْبَيْتَ.",["خَرَجَتَا","خَرَجَتْ"],0,"Fail fellən əvvəl gələndə fel ona uyğunlaşır: iki qadın — qadın ikiliyi خَرَجَتَا.",["خَرَجَ","امْرَأَةٌ","مَدِينَةٌ","دَخَلَ"],"İki qadın şəhərdən çıxdı və evə girdi."),
C("q53_47","İki oğlan — idi","الْوَلَدَانِ ___ فِي الْغُرْفَةِ.",["كَانَا","كَانَتَا"],0,"İki oğlan kişi ikiliyidir: كَانَا. كَانَتَا iki qız üçündür.",["كَانَ","وَلَدٌ","غُرْفَةٌ"],"İki oğlan otaqda idi."),
E("q53_48","أَنْتُمَا ___ إِلَى الْمَدِينَةِ.",["ذَهَبْتُمَا","ذَهَبْتُمْ","ذَهَبَا","ذَهَبْتُنَّ"],0,"أَنْتُمَا (siz ikiniz) üçün keçmiş zaman sonluğu ـتُمَا-dır: ذَهَبْتُمَا.",["أَنْتُمَا","ذَهَبَ","مَدِينَةٌ"],"Siz ikiniz şəhərə getdiniz."),
E("q53_49","هُمَا لَنْ ___ إِلَى السُّوقِ.",["يَذْهَبَا","يَذْهَبَانِ","يَذْهَبُوا","يَذْهَبَانَ"],0,"لَنْ-dən sonra ikilikdə sondakı ن düşür: يَذْهَبَا.",["لَنْ","هُمَا","ذَهَبَ","سُوقٌ"],"O ikisi bazara getməyəcək."),
L("q53_50","الْبِنْتَانِ خَرَجَتَا مِنَ الْغُرْفَةِ وَذَهَبَتَا إِلَى الْمَسْجِدِ.",["İki qız otaqdan çıxdı və məscidə getdi.","İki qız otağa girdi və məsciddən çıxdı.","İki oğlan otaqdan çıxdı və məscidə getdi."],"خَرَجَتَا مِنَ — «ikisi çıxdı», ذَهَبَتَا إِلَى — «ikisi getdi»; الْبِنْتَانِ iki qızdır.",["بِنْتٌ","خَرَجَ","ذَهَبَ","غُرْفَةٌ"]),
L("q53_51","أَنْتُمَا لَا تَذْهَبَانِ إِلَى الْبَيْتِ.",["Siz ikiniz evə getmirsiniz.","Siz ikiniz evə getmədiniz.","O ikisi evə gedir."],"أَنْتُمَا — siz ikiniz; لَا + indiki zaman — inkar: getmirsiniz.",["أَنْتُمَا","ذَهَبَ","بَيْتٌ","لَا"]),
O("q53_52","İki kişi evdən çıxdı və bazara getdi.",ordtiles("الرَّجُلَانِ خَرَجَا مِنَ الْبَيْتِ وَذَهَبَا إِلَى السُّوقِ",["خَرَجَتَا"]),"الرَّجُلَانِ خَرَجَا مِنَ الْبَيْتِ وَذَهَبَا إِلَى السُّوقِ","İki kişi — kişi ikiliyi: خَرَجَا، ذَهَبَا (qadın ikiliyi خَرَجَتَا deyil).",["رَجُلٌ","خَرَجَ","ذَهَبَ","سُوقٌ"]),
O("q53_53","O ikisi evdən çıxmır.",ordtiles("هُمَا لَا يَخْرُجَانِ مِنَ الْبَيْتِ",["يَخْرُجُونَ"]),"هُمَا لَا يَخْرُجَانِ مِنَ الْبَيْتِ","هُمَا (o ikisi) üçün muzari sonluğu ـَانِ-dir: يَخْرُجَانِ.",["هُمَا","خَرَجَ","بَيْتٌ"]),
P("q53_54","Əmr formasını seç","İkiniz yazın!",["اُكْتُبَا","اُكْتُبُوا","اُكْتُبْ","تَكْتُبَانِ"],"Əmrin ikiliyi: اُكْتُبْ-ə ـَا artırılır → اُكْتُبَا (siz ikiniz yazın).",["اُكْتُبْ","أَنْتُمَا"]),
M("q53_55",{"قَالَا":"o ikisi dedi","قَالَتَا":"o ikisi (qadın) dedi","هُمَا":"o ikisi","اِذْهَبَا":"ikiniz gedin"}),
C("q53_56","Siz ikiniz — inkar","أَنْتُمَا لَمْ ___ مِنَ الْبَيْتِ.",["تَخْرُجَا","تَخْرُجَانِ","تَخْرُجُوا"],0,"لَمْ-dən sonra ikilikdə ن düşür: تَخْرُجَا (cəm sonluğu ـُوا deyil).",["لَمْ","أَنْتُمَا","خَرَجَ","بَيْتٌ"],"Siz ikiniz evdən çıxmadınız."),
L("q53_57","هُمَا سَوْفَ يَذْهَبَانِ إِلَى الْمَدِينَةِ.",["O ikisi tezliklə şəhərə gedəcək.","O ikisi şəhərə getdi.","O ikisi şəhərə getmədi."],"سَوْفَ + muzari — gələcək zaman: «gedəcək».",["سَوْفَ","هُمَا","ذَهَبَ","مَدِينَةٌ"]),
O("q53_58","Həqiqətən, iki qadın evə girdi.",ordtiles("إِنَّ الْمَرْأَتَيْنِ دَخَلَتَا الْبَيْتَ",["الْمَرْأَتَانِ"]),"إِنَّ الْمَرْأَتَيْنِ دَخَلَتَا الْبَيْتَ","إِنَّ-dən sonra ikilik isim mənsub olur: الْمَرْأَتَيْنِ (الْمَرْأَتَانِ deyil).",["إِنَّ","امْرَأَةٌ","دَخَلَ","بَيْتٌ"]),
E("q53_59","الْبِنْتَانِ ___ الْبَابَ.",["فَتَحَتَا","فَتَحَا","فَتَحَتْ","فَتَحْتُمَا"],0,"İki qız — qadın ikiliyi: فَتَحَتَا; فَتَحَتْ təkdir.",["فَتَحَ","بِنْتٌ","بَابٌ"],"İki qız qapını açdı."),
L("q53_60","الْوَلَدَانِ كَانَا فِي الْمَسْجِدِ، وَالْبِنْتَانِ كَانَتَا فِي الْبَيْتِ.",["İki oğlan məsciddə, iki qız isə evdə idi.","İki oğlan evdə, iki qız isə məsciddə idi.","İki oğlan məsciddə, iki qız isə evdə olacaq."],"كَانَا — iki oğlan idi; كَانَتَا — iki qız idi; فِي الْمَسْجِدِ — məsciddə.",["كَانَ","وَلَدٌ","بِنْتٌ","مَسْجِدٌ"]),
]
l5=[
C("q53_61","İki qız — iki fel","الْبِنْتَانِ ___ مِنَ الْغُرْفَةِ وَ___ إِلَى الْمَسْجِدِ.",["خَرَجَتَا ... ذَهَبَتَا","خَرَجَا ... ذَهَبَا","خَرَجَتَا ... ذَهَبَا","خَرَجَتْ ... ذَهَبَتْ"],0,"Hər iki fel iki qıza uyğunlaşır: qadın ikiliyi خَرَجَتَا və ذَهَبَتَا.",["بِنْتٌ","خَرَجَ","ذَهَبَ","غُرْفَةٌ"],"İki qız otaqdan çıxdı və məscidə getdi."),
C("q53_62","Siz ikiniz — o ikisi","___ ذَهَبْتُمَا إِلَى السُّوقِ، وَ___ خَرَجَا مِنَ الْبَيْتِ.",["أَنْتُمَا ... هُمَا","هُمَا ... أَنْتُمَا","أَنْتُمَا ... أَنْتُمَا","هُمَا ... هُمَا"],0,"ذَهَبْتُمَا (ـتُمَا) أَنْتُمَا ilə, خَرَجَا isə هُمَا ilə gəlir.",["أَنْتُمَا","هُمَا","ذَهَبَ","خَرَجَ"],"Siz ikiniz bazara getdiniz, o ikisi isə evdən çıxdı."),
C("q53_63","إِنَّ + ikilik","إِنَّ الرَّجُلَيْنِ ___ الْبَيْتَ.",["دَخَلَا","دَخَلَتَا","دَخَلُوا","دَخَلْتُمَا"],0,"الرَّجُلَيْنِ kişi ikiliyidir, III şəxs: دَخَلَا.",["إِنَّ","رَجُلٌ","دَخَلَ","بَيْتٌ"],"Həqiqətən, iki kişi evə girdi."),
C("q53_64","Mənsub + qadın","ذَهَبَتِ الْمَرْأَةُ إِلَى ___ ___.",["الْمَسْجِدِ ... الْكَبِيرِ","الْمَسْجِدَ ... الْكَبِيرَ","الْمَسْجِدِ ... كَبِيرٍ","الْمَسْجِدُ ... الْكَبِيرُ"],0,"إِلَى-dən sonra isim mənsubdur: الْمَسْجِدِ، الْكَبِيرِ.",["إِلَى","امْرَأَةٌ","مَسْجِدٌ","كَبِيرٌ"],"Qadın böyük məscidə getdi."),
E("q53_65","الْوَلَدَانِ لَمْ ___ مِنَ الْمَسْجِدِ.",["يَخْرُجَا","يَخْرُجَانِ","يَخْرُجُوا","يَخْرُجَانَ"],0,"لَمْ-dən sonra ikilikdə ن düşür: يَخْرُجَا.",["لَمْ","وَلَدٌ","خَرَجَ","مَسْجِدٌ"],"İki oğlan məsciddən çıxmadı."),
E("q53_66","أَنْتُمَا ___ الْكِتَابَ.",["قَرَأْتُمَا","قَرَأْتُمْ","قَرَآ","قَرَأَتَا"],0,"أَنْتُمَا (siz ikiniz) üçün keçmiş zaman sonluğu ـتُمَا-dır: قَرَأْتُمَا.",["أَنْتُمَا","قَرَأَ","كِتَابٌ"],"Siz ikiniz kitabı oxudunuz."),
L("q53_67","إِنَّ الْمَرْأَتَيْنِ لَا تَذْهَبَانِ إِلَى السُّوقِ غَدًا، وَهُمَا فِي الْبَيْتِ.",["Həqiqətən, iki qadın sabah bazara getmir, o ikisi evdədir.","Həqiqətən, iki qadın dünən bazara getmədi, o ikisi evdədir.","Həqiqətən, iki qadın sabah bazara gedir, o ikisi evdə deyil."],"لَا تَذْهَبَانِ — getmir (inkar); غَدًا — sabah; فِي الْبَيْتِ — evdə.",["إِنَّ","امْرَأَةٌ","غَدًا","هُمَا"]),
L("q53_68","أَنْتُمَا لَنْ تَذْهَبَا إِلَى الْمَسْجِدِ وَلَكِنَّ الْوَلَدَيْنِ سَوْفَ يَذْهَبَانِ.",["Siz ikiniz məscidə getməyəcəksiniz, amma iki oğlan gedəcək.","Siz ikiniz məscidə getmədiniz, amma iki oğlan gedir.","Siz ikiniz məscidə getməyəcəksiniz, amma iki qız gedəcək."],"لَنْ — gələcək inkarı; سَوْفَ — gələcək; الْوَلَدَيْنِ — iki oğlan.",["لَنْ","سَوْفَ","لَكِنَّ","وَلَدٌ"]),
O("q53_69","İki qız otaqdan çıxdı, siz ikiniz isə məscidə getdiniz.",ordtiles("الْبِنْتَانِ خَرَجَتَا مِنَ الْغُرْفَةِ وَأَنْتُمَا ذَهَبْتُمَا إِلَى الْمَسْجِدِ",["ذَهَبَا"]),"الْبِنْتَانِ خَرَجَتَا مِنَ الْغُرْفَةِ وَأَنْتُمَا ذَهَبْتُمَا إِلَى الْمَسْجِدِ","أَنْتُمَا ilə ذَهَبْتُمَا, iki qızla خَرَجَتَا işlənir.",["بِنْتٌ","أَنْتُمَا","خَرَجَ","ذَهَبَ"]),
O("q53_70","Siz ikiniz bazara getməyəcəksiniz.",ordtiles("أَنْتُمَا لَنْ تَذْهَبَا إِلَى السُّوقِ",["تَذْهَبَانِ"]),"أَنْتُمَا لَنْ تَذْهَبَا إِلَى السُّوقِ","لَنْ-dən sonra ن düşür: تَذْهَبَا.",["لَنْ","أَنْتُمَا","ذَهَبَ","سُوقٌ"]),
O("q53_71","O ikisi evə girmədi.",ordtiles("هُمَا لَمْ يَدْخُلَا الْبَيْتَ",["يَدْخُلْ"]),"هُمَا لَمْ يَدْخُلَا الْبَيْتَ","لَمْ-dən sonra ikilikdə ن düşür: يَدْخُلَا.",["لَمْ","هُمَا","دَخَلَ","بَيْتٌ"]),
P("q53_72","Əmr formasını seç","İkiniz baxın!",["اُنْظُرَا","اُنْظُرُوا","اُنْظُرْ","تَنْظُرَانِ"],"Əmr ikilikdə ـَا ilə bitir: اُنْظُرْ → اُنْظُرَا.",["اُنْظُرْ","أَنْتُمَا"]),
M("q53_73",{"كَانَتَا":"o ikisi (qadın) idi","يَسْجُدَانِ":"o ikisi səcdə edir","تَجْرِيَانِ":"o ikisi (qadın) axır","أَنْتُمَا":"siz ikiniz"}),
C("q53_74","Cins və ikilik","الْبِنْتَانِ ___ فِي الْغُرْفَةِ، وَالْوَلَدَانِ ___ فِي الْمَسْجِدِ.",["كَانَتَا ... كَانَا","كَانَا ... كَانَتَا","كَانَتَا ... كَانَتَا","كَانَا ... كَانَا"],0,"İki qız — كَانَتَا; iki oğlan — كَانَا.",["كَانَ","بِنْتٌ","وَلَدٌ","غُرْفَةٌ"],"İki qız otaqda idi, iki oğlan isə məsciddə idi."),
E("q53_75","الْمَرْأَتَانِ سَوْفَ ___ الْغُرْفَةَ.",["تَدْخُلَانِ","يَدْخُلَانِ","تَدْخُلُ","تَدْخُلُونَ"],0,"Qadın ikiliyinin muzarisi ت ilə başlayır: تَدْخُلَانِ.",["سَوْفَ","امْرَأَةٌ","دَخَلَ","غُرْفَةٌ"],"İki qadın tezliklə otağa girəcək."),
]
lessons["53"]={"level4":l4,"level5":l5}

# ---------------- 54 ----------------
m4=[
C("q54_46","Qadın — qeyri-müəyyən","رَأَيْتُ امْرَأَةً ___ فِي الْمَسْجِدِ.",["صَالِحَةً","صَالِحٌ","صَالِحَةٌ"],0,"Sifət isimlə halda, cinsdə və müəyyənlikdə uyğunlaşır: امْرَأَةً (mənsub, qadın) → صَالِحَةً.",["امْرَأَةٌ","صَالِحٌ","مَسْجِدٌ","ـًا"],"Mən məsciddə saleh bir qadın gördüm."),
C("q54_47","Müəyyən isim","الرَّجُلُ ___ فِي الْمَسْجِدِ.",["الصَّالِحُ","صَالِحًا","صَالِحَةٌ"],0,"Müəyyən isim (الرَّجُلُ) üçün sifət də müəyyən və mərfu olur: الصَّالِحُ.",["رَجُلٌ","صَالِحٌ","الـ"],"Saleh kişi məsciddədir."),
C("q54_48","Qeyri-müəyyən isim","فِي الْبَيْتِ كِتَابٌ ___.",["جَدِيدٌ","الْجَدِيدُ","جَدِيدَةٌ"],0,"كِتَابٌ qeyri-müəyyən və kişi cinsindədir; sifət də eyni: جَدِيدٌ.",["كِتَابٌ","جَدِيدٌ","بَيْتٌ"],"Evdə yeni bir kitab var."),
E("q54_49","ذَهَبَ الْوَلَدُ إِلَى الْمَسْجِدِ ___",["الْكَبِيرِ","الْكَبِيرَ","الْكَبِيرُ","كَبِيرٍ"],0,"إِلَى-dən sonra الْمَسْجِدِ mənsubdur; sifət də müəyyən və mənsub: الْكَبِيرِ.",["إِلَى","مَسْجِدٌ","كَبِيرٌ","الـ"],"Oğlan böyük məscidə getdi."),
E("q54_50","الرَّجُلَانِ ___ فِي الْمَسْجِدِ.",["الصَّالِحَانِ","الصَّالِحِينَ","الصَّالِحُونَ","الصَّالِحَتَانِ"],0,"İkilikdə sifət də ikilikdir; mərfu halda ـَانِ: الصَّالِحَانِ.",["رَجُلٌ","صَالِحٌ","ـَانِ"],"İki saleh kişi məsciddədir."),
L("q54_51","ذَهَبَتِ الْمَرْأَةُ الصَّالِحَةُ إِلَى الْمَدِينَةِ الْكَبِيرَةِ.",["Saleh qadın böyük şəhərə getdi.","Saleh qadın kiçik şəhərə getdi.","Böyük qadın saleh şəhərə getdi."],"الصَّالِحَةُ — الْمَرْأَةُ-yə, الْكَبِيرَةِ — الْمَدِينَةِ-yə aiddir.",["امْرَأَةٌ","صَالِحٌ","مَدِينَةٌ","كَبِيرٌ"]),
L("q54_52","هَذَا كِتَابٌ جَدِيدٌ، وَذَلِكَ كِتَابٌ قَدِيمٌ.",["Bu yeni kitabdır, o isə köhnə kitabdır.","Bu köhnə kitabdır, o isə yeni kitabdır.","Bu yeni kitabdır, o isə böyük kitabdır."],"جَدِيدٌ — yeni, قَدِيمٌ — köhnə; هَذَا — bu, ذَلِكَ — o.",["هَذَا","ذَلِكَ","جَدِيدٌ","قَدِيمٌ"]),
O("q54_53","Mən saleh bir qadın və saleh bir kişi gördüm.",ordtiles("رَأَيْتُ امْرَأَةً صَالِحَةً وَرَجُلًا صَالِحًا",["صَالِحٌ"]),"رَأَيْتُ امْرَأَةً صَالِحَةً وَرَجُلًا صَالِحًا","Sifət isimdən sonra gəlir və onunla uyğunlaşır: صَالِحَةً (qadın), صَالِحًا (kişi).",["امْرَأَةٌ","رَجُلٌ","صَالِحٌ"]),
O("q54_54","Böyük məscid yaxındır.",ordtiles("الْمَسْجِدُ الْكَبِيرُ قَرِيبٌ",["الْكَبِيرَةُ"]),"الْمَسْجِدُ الْكَبِيرُ قَرِيبٌ","الْمَسْجِدُ الْكَبِيرُ — söz birləşməsi (mübtəda), قَرِيبٌ — xəbər.",["مَسْجِدٌ","كَبِيرٌ","قَرِيبٌ"]),
O("q54_55","İki saleh qadın məscidə getdi.",ordtiles("ذَهَبَتِ الْمَرْأَتَانِ الصَّالِحَتَانِ إِلَى الْمَسْجِدِ",["الصَّالِحَانِ"]),"ذَهَبَتِ الْمَرْأَتَانِ الصَّالِحَتَانِ إِلَى الْمَسْجِدِ","Fail fellən sonra gələndə fel təkdə qalır; sifət ikilikdə qadın formasındadır: الصَّالِحَتَانِ.",["ذَهَبَ","امْرَأَةٌ","صَالِحٌ","مَسْجِدٌ"]),
P("q54_56","Qeyri-müəyyən birləşməni seç","iki gözəl qız",["بِنْتَانِ جَمِيلَتَانِ","بِنْتَانِ جَمِيلَانِ","بِنْتَانِ جَمِيلَةٌ","بِنْتٌ جَمِيلَتَانِ"],"İsim ikilikdirsə, sifət də ikilik və eyni cinsdədir: بِنْتَانِ جَمِيلَتَانِ.",["بِنْتٌ","جَمِيلٌ","ـَانِ"]),
M("q54_57",{"كَبِيرٌ":"böyük","صَغِيرٌ":"kiçik","جَدِيدٌ":"yeni","قَدِيمٌ":"köhnə"}),
C("q54_58","İki qız — fel və sifət","الْبِنْتَانِ الصَّغِيرَتَانِ ___ إِلَى الْمَدِينَةِ.",["ذَهَبَتَا","ذَهَبَتْ","ذَهَبَا"],0,"Fail fellən əvvəl gəlir — fel ona uyğunlaşır: iki qız → ذَهَبَتَا.",["بِنْتٌ","صَغِيرٌ","ذَهَبَ","مَدِينَةٌ"],"İki kiçik qız şəhərə getdi."),
E("q54_59","فَتَحَ الرَّجُلُ بَابًا ___",["جَدِيدًا","جَدِيدٌ","جَدِيدٍ","جَدِيدَةً"],0,"بَابًا qeyri-müəyyən, mənsub (məf'ul) və kişi cinsindədir; sifət də eynidir: جَدِيدًا.",["فَتَحَ","بَابٌ","جَدِيدٌ","ـًا"],"Kişi yeni bir qapı açdı."),
L("q54_60","إِنَّ فِي الْمَدِينَةِ مَسْجِدًا جَمِيلًا وَبُيُوتًا كَبِيرَةً.",["Həqiqətən, şəhərdə gözəl bir məscid və böyük evlər var.","Həqiqətən, şəhərdə böyük bir məscid və gözəl evlər var.","Həqiqətən, şəhərdə gözəl bir məscid və böyük bir ev var."],"جَمِيلًا — məscidin, كَبِيرَةً — evlərin sifətidir; بُيُوتًا cəmdir.",["إِنَّ","مَسْجِدٌ","جَمِيلٌ","كَبِيرٌ"]),
]
m5=[
C("q54_61","İsim + sifət","رَأَيْتُ ___ ___ فِي الْمَدِينَةِ.",["بَيْتًا ... كَبِيرًا","بَيْتٌ ... كَبِيرٌ","بَيْتًا ... كَبِيرٌ","بَيْتًا ... كَبِيرَةً"],0,"رَأَيْتُ-dən sonra məf'ul mənsub olur; sifət də eyni halda, eyni cinsdə: بَيْتًا كَبِيرًا.",["بَيْتٌ","كَبِيرٌ","مَدِينَةٌ","ـًا"],"Mən şəhərdə böyük bir ev gördüm."),
C("q54_62","İki isim, iki sifət","قَرَأْتُ كِتَابًا ___ وَرَأَيْتُ مَسْجِدًا ___.",["جَدِيدًا ... كَبِيرًا","جَدِيدٌ ... كَبِيرٌ","جَدِيدًا ... كَبِيرٌ","جَدِيدٍ ... كَبِيرٍ"],0,"İki məf'ul da mənsubdur: كِتَابًا جَدِيدًا، مَسْجِدًا كَبِيرًا.",["قَرَأَ","كِتَابٌ","مَسْجِدٌ","ـًا"],"Mən yeni bir kitab oxudum və böyük bir məscid gördüm."),
C("q54_63","إِنَّ + ikilik sifət","إِنَّ الرَّجُلَيْنِ ___ فِي الْمَسْجِدِ الْكَبِيرِ.",["الصَّالِحَيْنِ","الصَّالِحَانِ","الصَّالِحَتَيْنِ","الصَّالِحِينَ"],0,"إِنَّ-dən sonra ikilik isim ـَيْنِ olur; sifət də: الرَّجُلَيْنِ الصَّالِحَيْنِ.",["إِنَّ","رَجُلٌ","صَالِحٌ","ـَانِ"],"Həqiqətən, iki saleh kişi böyük məsciddədir."),
C("q54_64","Mənsub birləşmə","ذَهَبَتِ الْمَرْأَةُ إِلَى ___ ___.",["الْمَدِينَةِ ... الْجَمِيلَةِ","الْمَدِينَةَ ... الْجَمِيلَةَ","الْمَدِينَةِ ... جَمِيلَةٍ","الْمَدِينَةُ ... الْجَمِيلَةُ"],0,"إِلَى-dən sonra isim mənsubdur; sifət müəyyən, qadın və mənsub: الْجَمِيلَةِ.",["إِلَى","مَدِينَةٌ","جَمِيلٌ","الـ"],"Qadın gözəl şəhərə getdi."),
E("q54_65","كَانَتِ الْبِنْتَانِ ___ فِي الْغُرْفَةِ.",["الصَّغِيرَتَانِ","الصَّغِيرَتَيْنِ","الصَّغِيرَانِ","الصَّغِيرَاتُ"],0,"كَانَتِ-dən sonra فاعل mərfudur: الْبِنْتَانِ; sifət qadın ikiliyi, mərfu: الصَّغِيرَتَانِ.",["كَانَ","بِنْتٌ","صَغِيرٌ","ـَانِ"],"İki kiçik qız otaqda idi."),
E("q54_66","رَأَيْتُ الْبِنْتَيْنِ ___",["الصَّالِحَتَيْنِ","الصَّالِحَتَانِ","الصَّالِحَيْنِ","صَالِحَتَيْنِ"],0,"الْبِنْتَيْنِ müəyyən, mənsub, qadın ikiliyi; sifət də: الصَّالِحَتَيْنِ.",["بِنْتٌ","صَالِحٌ","الـ"],"Mən o iki saleh qızı gördüm."),
L("q54_67","رَأَيْتُ الْمَرْأَةَ الصَّالِحَةَ وَالرَّجُلَ الْكَرِيمَ فِي الْمَسْجِدِ الْجَدِيدِ.",["Mən yeni məsciddə saleh qadını və səxavətli kişini gördüm.","Mən köhnə məsciddə saleh qadını və səxavətli kişini gördüm.","Mən yeni məsciddə səxavətli qadını və saleh kişini gördüm."],"الصَّالِحَةَ — الْمَرْأَةَ-ya, الْكَرِيمَ — الرَّجُلَ-ə, الْجَدِيدِ — الْمَسْجِدِ-ə aiddir.",["امْرَأَةٌ","صَالِحٌ","كَرِيمٌ","جَدِيدٌ"]),
L("q54_68","إِنَّ الْمَدِينَةَ الْجَمِيلَةَ قَرِيبَةٌ، وَلَكِنَّ الْقَرْيَةَ بَعِيدَةٌ.",["Həqiqətən, gözəl şəhər yaxındır, lakin kənd uzaqdır.","Həqiqətən, gözəl şəhər uzaqdır, lakin kənd yaxındır.","Həqiqətən, yaxın şəhər gözəldir, lakin kənd uzaqdır."],"الْجَمِيلَةَ — şəhərin sifəti (birləşmə), قَرِيبَةٌ — xəbər; بَعِيدَةٌ — uzaq.",["إِنَّ","لَكِنَّ","جَمِيلٌ","قَرِيبٌ","بَعِيدٌ"]),
O("q54_69","İki saleh qadın böyük şəhərə getdi.",ordtiles("ذَهَبَتِ الْمَرْأَتَانِ الصَّالِحَتَانِ إِلَى الْمَدِينَةِ الْكَبِيرَةِ",["الصَّالِحَانِ"]),"ذَهَبَتِ الْمَرْأَتَانِ الصَّالِحَتَانِ إِلَى الْمَدِينَةِ الْكَبِيرَةِ","Fel təkdə, sifətlər isimlərə uyğun: الصَّالِحَتَانِ (ikilik), الْكَبِيرَةِ (tək, mənsub).",["ذَهَبَ","امْرَأَةٌ","صَالِحٌ","مَدِينَةٌ","كَبِيرٌ"]),
O("q54_70","Siz ikiniz yeni evə getdiniz.",ordtiles("ذَهَبْتُمَا إِلَى الْبَيْتِ الْجَدِيدِ",["الْجَدِيدَ"]),"ذَهَبْتُمَا إِلَى الْبَيْتِ الْجَدِيدِ","إِلَى-dən sonra mənsub: الْبَيْتِ الْجَدِيدِ (müəyyən + müəyyən sifət).",["أَنْتُمَا","ذَهَبَ","بَيْتٌ","جَدِيدٌ"]),
O("q54_71","Həqiqətən, böyük ev yenidir.",ordtiles("إِنَّ الْبَيْتَ الْكَبِيرَ جَدِيدٌ",["الْكَبِيرُ"]),"إِنَّ الْبَيْتَ الْكَبِيرَ جَدِيدٌ","إِنَّ-dən sonra isim və sifəti mənsub olur: الْبَيْتَ الْكَبِيرَ; xəbər mərfu qalır: جَدِيدٌ.",["إِنَّ","بَيْتٌ","كَبِيرٌ","جَدِيدٌ"]),
P("q54_72","Ərəbcəsini seç","iki kiçik oğlan (müəyyən, mərfu)",["الْوَلَدَانِ الصَّغِيرَانِ","الْوَلَدَانِ صَغِيرَانِ","وَلَدَانِ الصَّغِيرَانِ","الْوَلَدَيْنِ الصَّغِيرَانِ"],"İsim müəyyəndirsə, sifət də müəyyən olur; ikilikdə mərfu: الْوَلَدَانِ الصَّغِيرَانِ.",["وَلَدٌ","صَغِيرٌ","الـ","ـَانِ"]),
M("q54_73",{"صَالِحٌ":"saleh, yaxşı","جَمِيلٌ":"gözəl","كَرِيمٌ":"səxavətli, şərəfli","بَعِيدٌ":"uzaq"}),
L("q54_74","اِذْهَبَا إِلَى الْمَدِينَةِ الْجَمِيلَةِ، فَإِنَّ فِيهَا مَسْجِدًا كَبِيرًا.",["İkiniz gözəl şəhərə gedin, çünki orada böyük məscid var.","İkiniz gözəl şəhərə getdiniz, çünki orada böyük məscid var.","İkiniz böyük şəhərə gedin, çünki orada gözəl məscid var."],"اِذْهَبَا — ikiniz gedin (əmr); الْجَمِيلَةِ — şəhərin, كَبِيرًا — məscidin sifətidir.",["اِذْهَبَا","مَدِينَةٌ","جَمِيلٌ","كَبِيرٌ"]),
C("q54_75","Fel + ikilik sifət","___ الصَّالِحَتَانِ ___ كِتَابًا جَدِيدًا.",["الْبِنْتَانِ ... قَرَأَتَا","الْبِنْتَانِ ... قَرَأَا","الْبِنْتَيْنِ ... قَرَأَتَا","الْبِنْتَانِ ... قَرَأَتْ"],0,"Subyekt mərfu (الْبِنْتَانِ), fel fail-dən sonra ona uyğun: qadın ikiliyi قَرَأَتَا.",["بِنْتٌ","صَالِحٌ","قَرَأَ","جَدِيدٌ"],"İki saleh qız yeni bir kitab oxudu."),
]
lessons["54"]={"level4":m4,"level5":m5}

tr={}
t53="""01 İki qız bazara getdi.
02 İki oğlan getdi.
03 Siz ikiniz getdiniz.
08 İki qız şəhərə gedir.
09 Siz ikiniz bazara gedirsiniz.
12 O ikisi getmir.
14 O ikisi məscidə gedir.
16 İki qadın otağa girdi.
17 İki kişi çıxdı.
21 İki qız evdə idi.
22 İki oğlan gedir.
26 Siz ikiniz evdən çıxdınız.
27 İki qadın daxil olur.
29 Siz ikiniz, məscidə gedin!
31 Həqiqətən, iki oğlan məscidə getdi.
32 İki qadın otaqdan çıxdı.
33 Siz ikiniz bazara getmədiniz.
34 İki qız bazara getməyəcək.
35 İki oğlan getmir.
36 Siz ikiniz çıxdınız.
37 İki qız idi."""
t54="""01 Mən saleh bir kişi gördüm.
02 Bu, böyük bir şəhərdir.
03 Bu, açıq-aydın bir kitabdır.
04 Onlar üçün ağrılı əzab var.
11 Mən böyük evə getdim.
12 Şəhərdə böyük evlər var.
14 İki kiçik oğlan.
16 Allah bağışlayandır, rəhmlidir.
17 Bu, saleh bir qadındır.
18 Mən böyük şəhərə getdim.
19 Mən böyük evlər gördüm.
20 Mən böyük məscidi gördüm.
29 Saleh kişilər məsciddədir.
30 Bu, səxavətli bir bacıdır.
31 Həqiqətən, Allah bağışlayandır, rəhmlidir.
32 Şəhər uzaq deyil.
33 Həqiqətən, şəhərdə böyük evlər var.
34 Kişi böyük evlərə getdi.
35 Mən yeni bir kitab oxudum.
36 İki saleh qadın.
37 Mən iki saleh kişi gördüm."""
for n,t in((53,t53),(54,t54)):
    for line in t.split("\n"):
        k,v=line.split(" ",1); tr[f"q{n}_{k}"]=v
json.dump({"lessons":lessons,"tr":tr},open("/Users/macbook/Desktop/Lisany-agentler/scratchpad/l45/out_b2_unit10.json","w"),ensure_ascii=False,indent=1)
