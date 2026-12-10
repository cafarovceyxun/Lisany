import json
OUT="/Users/macbook/Desktop/Lisany-agentler/scratchpad/l45/out_b2_unit3.json"

def ch(n,pa,opts,tr,hint,focus,label=None,kind="choice"):
    d={"kind":kind}
    if label: d["label"]=label
    d.update({"promptAr":pa,"options":opts,"answer":0,"hint":hint,"focus":focus,"tr":tr})
    return d
def end(pa,opts,tr,hint,focus): return ch(0,pa,opts,tr,hint,focus,kind="ending")
def lis(pa,opts,hint,focus): return {"kind":"listen","promptAr":pa,"options":opts,"answer":0,"hint":hint,"focus":focus}
def order(az,opts,ans,hint,focus): return {"kind":"order","promptAz":az,"options":opts,"orderAnswer":ans,"hint":hint,"focus":focus}
def pick(opts,hint,focus,label,az=None,ar=None):
    d={"kind":"pick","label":label}
    if az: d["promptAz"]=az
    if ar: d["promptAr"]=ar
    d.update({"options":opts,"answer":0,"hint":hint,"focus":focus}); return d
def match(p): return {"kind":"match","pairs":p}

L={}
# ================= LESSON 30 =================
l4=[
 ch(0,"كَانَ الْقَمَرُ ___ فِي السَّمَاءِ.",["جَمِيلًا","جَمِيلٌ"],"Ay səmada gözəl idi.","كَانَ-ın xəbəri mənsub olur: جَمِيلًا (ـًا).",["كَانَ","قَمَرٌ","جَمِيلٌ","ـًا","سَمَاءٌ"],label="Xəbər mənsub olur"),
 ch(0,"___ الْجَمَلُ قَوِيًّا.",["كَانَ","كَانَتْ"],"Dəvə güclü idi.","الْجَمَلُ kişi cinsindədir, ona görə fel də kişi formasındadır: كَانَ.",["كَانَ","جَمَلٌ","قَوِيٌّ"],label="Fel ismə uyğunlaşır"),
 ch(0,"___ أُخْتِي مَرِيضَةً.",["كَانَتْ","كَانَ"],"Bacım xəstə idi.","أُخْتِي qadındır, ona görə fel qadın formasında olur: كَانَتْ.",["كَانَتْ","أُخْتٌ","مَرِيضٌ"],label="Qadın ismi — fel uyğunlaşır"),
 ch(0,"إِنَّ الْمَالَ كَانَ ___.",["كَثِيرًا","كَثِيرٌ"],"Həqiqətən, mal çox idi.","إِنَّ ismi mənsub edir (الْمَالَ), كَانَ isə xəbəri mənsub edir: كَثِيرًا.",["إِنَّ","كَانَ","مَالٌ","كَثِيرٌ","ـًا"]),
 ch(0,"كَانُوا ___ فِي الْمَدِينَةِ.",["صَالِحِينَ","صَالِحُونَ"],"Onlar şəhərdə saleh idilər.","كَانَ-ın xəbəri kişi cəmi olanda mənsubda ـِينَ alır: صَالِحِينَ.",["كَانَ","صَالِحٌ","مَدِينَةٌ","فِي"]),
 end("كَانَ الْمَسْجِدُ ___",["وَاسِعًا","وَاسِعٌ","وَاسِعٍ"],"Məscid geniş idi.","Xəbər mənsubdur — tənvinli fəthə: وَاسِعًا.",["كَانَ","مَسْجِدٌ","وَاسِعٌ","ـًا"]),
 end("كَانَتِ الشَّجَرَةُ ___",["كَبِيرَةً","كَبِيرَةٌ","كَبِيرَةٍ"],"Ağac böyük idi.","Xəbər mənsubdur: كَبِيرَةً (ة üzərində tənvinli fəthə).",["كَانَتْ","شَجَرَةٌ","كَبِيرٌ","ـًا"]),
 end("كُنْتُ رَجُلًا ___",["صَالِحًا","صَالِحٌ","صَالِحٍ"],"Mən saleh bir kişi idim.","رَجُلًا mənsubdur, sifəti də onunla uyğun mənsubdur: صَالِحًا.",["كُنْتُ","رَجُلٌ","صَالِحٌ","ـًا"]),
 lis("كُنْتَ فِي الْبَيْتِ وَكُنْتُ فِي السُّوقِ.",["Sən evdə idin, mən isə bazarda idim.","Sən evdəsən, mən isə bazardayam.","Mən evdə idim, sən isə bazarda idin."],"كُنْتَ — «sən (kişi) idin», كُنْتُ — «mən idim».",["كُنْتُ","بَيْتٌ","سُوقٌ"]),
 lis("كَانَتِ النَّاقَةُ قَوِيَّةً وَكَانَ الْجَمَلُ ضَعِيفًا.",["Dişi dəvə güclü, dəvə isə zəif idi.","Dişi dəvə zəif, dəvə isə güclü idi.","Dişi dəvə güclüdür, dəvə isə zəifdir."],"كَانَتْ / كَانَ — keçmiş zaman (idi); قَوِيَّةً — güclü, ضَعِيفًا — zəif.",["كَانَتْ","نَاقَةٌ","جَمَلٌ","قَوِيٌّ","ضَعِيفٌ"]),
 order("Sən (kişi) bazarda idin.",["كُنْتَ","فِي","السُّوقِ","كُنْتِ"],"كُنْتَ فِي السُّوقِ","كُنْتَ — «sən (kişi) idin»; كُنْتِ qadına aiddir.",["كَانَ","سُوقٌ","فِي"]),
 order("Mən xəstə idim, sən isə güclü idin.",["كُنْتُ","مَرِيضًا","وَكُنْتَ","قَوِيًّا","قَوِيٌّ"],"كُنْتُ مَرِيضًا وَكُنْتَ قَوِيًّا","İki xəbər də كَانَ-dan sonra mənsubdur: مَرِيضًا، قَوِيًّا.",["كُنْتُ","مَرِيضٌ","قَوِيٌّ","وَ","ـًا"]),
 match({"كَانَ":"idi","كُنَّا":"idik","خَائِفٌ":"qorxan","خَبِيرٌ":"xəbərdar"}),
 pick(["كَانَتْ","كَانَ","كُنْتِ","كُنَّا"],"كَانَتْ — «o (qadın) idi»; كَانَ — «o (kişi) idi».",["كَانَتْ","كَانَ"],"Ərəbcəsini seç",az="o (qadın) idi"),
 pick(["قَوِيًّا","قَوِيٌّ","قَوِيٍّ"],"كَانَ-dan sonra xəbər mənsub olur: قَوِيًّا.",["كَانَ","قَوِيٌّ","ـًا"],"Xəbəri seç",ar="كَانَ الْمَلِكُ ___"),
]
l5=[
 ch(0,"___ الْمَرْأَةُ ___.",["كَانَتِ ... غَنِيَّةً","كَانَ ... غَنِيَّةً","كَانَتِ ... غَنِيَّةٌ"],"Qadın zəngin idi.","Qadın ismi üçün fel qadın formasındadır (كَانَتِ), xəbər isə mənsubdur (غَنِيَّةً).",["كَانَتْ","امْرَأَةٌ","غَنِيٌّ","ـًا"],label="Fel və xəbər"),
 ch(0,"إِنَّ ___ كَانَ ___.",["الرَّجُلَ ... كَرِيمًا","الرَّجُلُ ... كَرِيمًا","الرَّجُلَ ... كَرِيمٌ"],"Həqiqətən, kişi səxavətli idi.","إِنَّ ismi mənsub edir (الرَّجُلَ), كَانَ isə xəbəri mənsub edir (كَرِيمًا).",["إِنَّ","كَانَ","رَجُلٌ","كَرِيمٌ","ـًا"],label="إِنَّ + كَانَ"),
 ch(0,"لَكِنَّ الْمَاءَ كَانَ ___.",["قَلِيلًا","قَلِيلٌ"],"Lakin su az idi.","لَكِنَّ ismi mənsub edir (الْمَاءَ), كَانَ xəbəri mənsub edir: قَلِيلًا.",["لَكِنَّ","كَانَ","مَاءٌ","قَلِيلٌ","ـًا"]),
 ch(0,"كُنَّا ___ وَكُنْتُمْ ___.",["ظَالِمِينَ ... غَافِلِينَ","ظَالِمُونَ ... غَافِلِينَ","ظَالِمِينَ ... غَافِلُونَ"],"Biz zalım idik, siz isə qafil idiniz.","كَانَ-ın kişi cəmi xəbəri mənsubda ـِينَ alır: ظَالِمِينَ، غَافِلِينَ.",["كُنَّا","ظَالِمٌ","غَافِلٌ"],label="İki xəbər"),
 end("كَانَ أَخِي ___",["خَبِيرًا","خَبِيرٌ","خَبِيرٍ"],"Qardaşım xəbərdar idi.","Xəbər mənsubdur: خَبِيرًا.",["كَانَ","أَخٌ","خَبِيرٌ","ـًا"]),
 end("كَانَتِ الْبِنْتُ فِي ___",["الْغُرْفَةِ","الْغُرْفَةُ","الْغُرْفَةَ"],"Qız otaqda idi.","فِي-dən sonra isim məcrur olur: الْغُرْفَةِ.",["كَانَتْ","بِنْتٌ","فِي","غُرْفَةٌ","الـ"]),
 end("كَانَ مِفْتَاحُ الْبَابِ ___",["قَدِيمًا","قَدِيمٌ","قَدِيمٍ"],"Qapının açarı köhnə idi.","İsm مِفْتَاحُ-dur (mərfu), xəbər isə mənsub olur: قَدِيمًا.",["كَانَ","مِفْتَاحٌ","بَابٌ","قَدِيمٌ","ـًا"]),
 lis("كَانَ الْمَلِكُ عَالِمًا وَكَانَ النَّاسُ فِي السُّوقِ.",["Hökmdar alim idi, insanlar isə bazarda idilər.","Hökmdar alim idi, insanlar isə evdə idilər.","Hökmdar alimdir, insanlar isə bazardadırlar."],"السُّوقِ — bazar; كَانَ — keçmiş zaman (idi).",["كَانَ","مَلِكٌ","عَالِمٌ","نَاسٌ","سُوقٌ"]),
 lis("لَكِنَّ الْبَيْتَ كَانَ كَبِيرًا.",["Lakin ev böyük idi.","Həqiqətən, ev böyük idi.","Lakin ev böyükdür."],"لَكِنَّ — «lakin», إِنَّ — «həqiqətən»; كَانَ — keçmiş zaman.",["لَكِنَّ","كَانَ","بَيْتٌ","كَبِيرٌ"]),
 lis("كُنَّا فِي الْمَسْجِدِ قَبْلَ الْفَجْرِ.",["Biz sübhdən əvvəl məsciddə idik.","Biz sübhdən sonra məsciddə idik.","Siz sübhdən əvvəl məsciddə idiniz."],"كُنَّا — «biz idik»; قَبْلَ — «əvvəl», بَعْدَ — «sonra».",["كُنَّا","مَسْجِدٌ","قَبْلَ","فَجْرٌ"]),
 order("Sən (qadın) qorxan idin.",["كُنْتِ","خَائِفَةً","خَائِفًا"],"كُنْتِ خَائِفَةً","Qadına müraciətdə كُنْتِ; xəbər qadın formasında mənsubdur: خَائِفَةً.",["كَانَ","خَائِفٌ","ـًا"]),
 order("Həqiqətən, qapı köhnə idi.",["إِنَّ","الْبَابَ","كَانَ","قَدِيمًا","الْبَابُ"],"إِنَّ الْبَابَ كَانَ قَدِيمًا","إِنَّ-dən sonra isim mənsub olur (الْبَابَ), كَانَ-ın xəbəri də mənsubdur (قَدِيمًا).",["إِنَّ","بَابٌ","كَانَ","قَدِيمٌ"]),
 order("Sən zəngin idin, mən isə kasıb idim.",["كُنْتَ","غَنِيًّا","وَكُنْتُ","فَقِيرًا"],"كُنْتَ غَنِيًّا وَكُنْتُ فَقِيرًا","كُنْتَ — «sən (kişi) idin», كُنْتُ — «mən idim»; hər iki xəbər mənsubdur.",["كُنْتُ","غَنِيٌّ","فَقِيرٌ","وَ"]),
 pick(["فَاسِقِينَ","فَاسِقُونَ","فَاسِقًا"],"Kişi cəmi xəbər كَانَ-dan sonra ـِينَ alır: كَانُوا فَاسِقِينَ.",["كَانَ","فَاسِقٌ"],"Xəbəri seç",az="Onlar fasiq idilər: كَانُوا ___"),
 match({"كَانَتْ":"idi (qadın)","كُنْتُ":"idim","قَوِيٌّ":"güclü","فَاسِقٌ":"fasiq, itaətsiz"}),
]
L["30"]={"level4":l4,"level5":l5}

# ================= LESSON 31 =================
l4=[
 ch(0,"___ الْوَلَدُ الطَّعَامَ.",["أَكَلَ","أَكَلْنَ"],"Oğlan yeməyi yedi.","Fail ayrıca isimdirsə (الْوَلَدُ), fel təkdə qalır: أَكَلَ.",["أَكَلَ","وَلَدٌ","طَعَامٌ"]),
 ch(0,"نَحْنُ ___ الْمَاءَ.",["شَرِبْنَا","شَرِبْتُ","شَرِبُوا"],"Biz suyu içdik.","نَحْنُ (biz) üçün sonluq ـنَا-dır: شَرِبْنَا.",["شَرِبَ","نَحْنُ","مَاءٌ"]),
 ch(0,"أَنْتُمْ ___ رَبَّكُمْ.",["ذَكَرْتُمْ","ذَكَرُوا","ذَكَرْتُنَّ"],"Siz (kişilər) Rəbbinizi xatırladınız.","أَنْتُمْ (siz, kişilər) üçün sonluq ـتُمْ-dur: ذَكَرْتُمْ.",["ذَكَرَ","أَنْتُمْ","رَبٌّ"]),
 ch(0,"___ الْمَرْأَةُ فِي الْبَيْتِ.",["عَمِلَتِ","عَمِلَ"],"Qadın evdə işlədi.","Fail qadın olduğu üçün feldə ـَتْ əlavə olunur: عَمِلَتِ (fail ayrıca isimdir, fel təkdə qalır).",["عَمِلَ","امْرَأَةٌ","بَيْتٌ"]),
 ch(0,"هُنَّ ___ مِنَ الْبَيْتِ.",["خَرَجْنَ","خَرَجُوا","خَرَجَتْ"],"Onlar (qadınlar) evdən çıxdılar.","هُنَّ (onlar, qadın) üçün sonluq ـْنَ-dir: خَرَجْنَ.",["خَرَجَ","هُنَّ","بَيْتٌ"]),
 end("أَنَا ___ كِتَابًا",["كَتَبْتُ","كَتَبْتَ","كَتَبْتِ"],"Mən bir kitab yazdım.","أَنَا (mən) üçün sonluq ـتُ-dur: كَتَبْتُ.",["كَتَبَ","أَنَا","كِتَابٌ"]),
 end("هِيَ ___ رَبَّهَا",["شَكَرَتْ","شَكَرْتُ","شَكَرْنَ"],"O (qadın) Rəbbinə şükür etdi.","هِيَ (o, qadın) üçün sonluq ـَتْ-dir: شَكَرَتْ.",["شَكَرَ","هِيَ","رَبٌّ"]),
 end("أَنْتُنَّ ___ فِي الْبَيْتِ",["عَمِلْتُنَّ","عَمِلْتُمْ","عَمِلْنَ"],"Siz (qadınlar) evdə işlədiniz.","أَنْتُنَّ (siz, qadınlar) üçün sonluq ـتُنَّ-dir: عَمِلْتُنَّ.",["عَمِلَ","أَنْتُنَّ","بَيْتٌ"]),
 lis("أَكَلْنَا الطَّعَامَ وَشَرِبْنَا الْمَاءَ.",["Biz yeməyi yedik və suyu içdik.","Mən yeməyi yedim və suyu içdim.","Onlar yeməyi yedilər və suyu içdilər."],"Hər iki fel ـنَا sonluğu ilə — fail «biz»-dir.",["أَكَلَ","شَرِبَ","نَحْنُ"]),
 lis("ذَكَرْتَ رَبَّكَ فِي صَلَاتِكَ.",["Sən (kişi) namazında Rəbbini xatırladın.","Sən (qadın) namazında Rəbbini xatırladın.","Mən namazımda Rəbbimi xatırladım."],"ـتَ — «sən (kişi)», ـتِ — «sən (qadın)», ـتُ — «mən».",["ذَكَرَ","أَنْتَ","رَبٌّ","صَلَاةٌ"]),
 order("Siz (kişilər) Rəbbinizə şükür etdiniz.",["شَكَرْتُمْ","رَبَّكُمْ","شَكَرْتُنَّ"],"شَكَرْتُمْ رَبَّكُمْ","Kişilərə müraciət: ـتُمْ; ـتُنَّ isə qadınlara aiddir.",["شَكَرَ","أَنْتُمْ","رَبٌّ"]),
 order("Onlar (qadınlar) dağdan endilər.",["نَزَلْنَ","مِنَ","الْجَبَلِ"],"نَزَلْنَ مِنَ الْجَبَلِ","Qadınlar cəmi üçün feldə ـْنَ sonluğu işlənir: نَزَلْنَ.",["نَزَلَ","هُنَّ","جَبَلٌ","مِنْ"]),
 match({"ذَكَرَ":"zikr etdi, xatırladı","عَبَدَ":"ibadət etdi, qulluq etdi","قَتَلَ":"öldürdü","رَزَقَ":"ruzi verdi"}),
 pick(["شَكَرْتُمْ","شَكَرْتُنَّ","شَكَرُوا","شَكَرْنَا"],"أَنْتُمْ üçün ـتُمْ: شَكَرْتُمْ.",["شَكَرَ","أَنْتُمْ"],"Düzgün formanı seç",az="siz (kişilər) şükür etdiniz"),
 pick(["عَبَدْتُ","عَبَدْتَ","عَبَدْنَا"],"أَنَا üçün ـتُ: عَبَدْتُ.",["عَبَدَ","أَنَا"],"Düzgün formanı seç",az="mən ibadət etdim"),
]
l5=[
 ch(0,"أَنَا ___ مِنَ الْجَبَلِ وَأَنْتَ ___ الْبَابَ.",["نَزَلْتُ ... فَتَحْتَ","نَزَلْتَ ... فَتَحْتُ","نَزَلْتُ ... فَتَحْتُ"],"Mən dağdan endim, sən isə qapını açdın.","أَنَا → ـتُ (نَزَلْتُ), أَنْتَ → ـتَ (فَتَحْتَ).",["نَزَلَ","فَتَحَ","أَنَا","أَنْتَ"],label="İki şəxs"),
 ch(0,"هُمْ ___ مِنَ الْمَدِينَةِ وَهُنَّ ___ الْبَيْتَ.",["خَرَجُوا ... دَخَلْنَ","خَرَجْنَ ... دَخَلُوا","خَرَجُوا ... دَخَلُوا"],"Onlar (kişilər) şəhərdən çıxdılar, onlar (qadınlar) isə evə daxil oldular.","هُمْ → ـُوا (خَرَجُوا), هُنَّ → ـْنَ (دَخَلْنَ).",["خَرَجَ","دَخَلَ","هُمْ","هُنَّ"],label="Kişilər və qadınlar"),
 ch(0,"كُنَّا فِي الْمَسْجِدِ وَ___ الْحَدِيثَ.",["سَمِعْنَا","سَمِعْتُ","سَمِعُوا"],"Biz məsciddə idik və sözü eşitdik.","Fail yenə «biz»-dir (كُنَّا), ona görə ـنَا: سَمِعْنَا.",["كُنَّا","سَمِعَ","مَسْجِدٌ","حَدِيثٌ"]),
 ch(0,"إِنَّ الْمَرْأَةَ ___ الْبَابَ.",["فَتَحَتِ","فَتَحَ","فَتَحْنَ"],"Həqiqətən, qadın qapını açdı.","Fail təkdə qadındır: feldə ـَتْ əlavə olunur — فَتَحَتِ.",["إِنَّ","امْرَأَةٌ","فَتَحَ","بَابٌ"]),
 ch(0,"نَحْنُ ___ إِلَى الْمَسْجِدِ بَعْدَ الْفَجْرِ.",["ذَهَبْنَا","ذَهَبْتُمْ","ذَهَبُوا"],"Biz sübhdən sonra məscidə getdik.","نَحْنُ (biz) üçün sonluq ـنَا-dır: ذَهَبْنَا.",["ذَهَبَ","نَحْنُ","مَسْجِدٌ","بَعْدَ","فَجْرٌ"]),
 end("أَنْتُنَّ ___ مِنَ الْجَبَلِ",["نَزَلْتُنَّ","نَزَلْتُمْ","نَزَلْنَ"],"Siz (qadınlar) dağdan endiniz.","أَنْتُنَّ (siz, qadınlar) üçün sonluq ـتُنَّ-dir.",["نَزَلَ","أَنْتُنَّ","جَبَلٌ"]),
 end("هُوَ ___ بَابَ الْبَيْتِ",["فَتَحَ","فَتَحَتْ","فَتَحْتُ"],"O (kişi) evin qapısını açdı.","هُوَ (o, kişi) üçün fel sonluqsuz qalır: فَتَحَ.",["فَتَحَ","هُوَ","بَابٌ","بَيْتٌ"]),
 end("أَنْتِ ___ الْحَدِيثَ",["سَمِعْتِ","سَمِعْتَ","سَمِعْتُ"],"Sən (qadın) sözü eşitdin.","أَنْتِ (sən, qadın) üçün sonluq ـتِ-dir: سَمِعْتِ.",["سَمِعَ","أَنْتِ","حَدِيثٌ"]),
 lis("كَانَتِ الْمَرْأَةُ فِي الْبَيْتِ وَسَمِعَتِ الْحَدِيثَ.",["Qadın evdə idi və sözü eşitdi.","Qadın evdədir və sözü eşidir.","Qadınlar evdə idilər və sözü eşitdilər."],"كَانَتِ / سَمِعَتِ — qadın faili, keçmiş zaman, təkdə.",["كَانَتْ","سَمِعَ","امْرَأَةٌ","حَدِيثٌ"]),
 lis("ذَهَبْتُ إِلَى السُّوقِ وَأَخَذْتُ الْمِفْتَاحَ.",["Mən bazara getdim və açarı götürdüm.","Biz bazara getdik və açarı götürdük.","Sən bazara getdin və açarı götürdün."],"Hər iki fel ـتُ sonluğu ilə — fail «mən»-dir.",["ذَهَبَ","أَخَذَ","سُوقٌ","مِفْتَاحٌ"]),
 lis("خَرَجْتُنَّ مِنَ الْمَدِينَةِ.",["Siz (qadınlar) şəhərdən çıxdınız.","Siz (kişilər) şəhərdən çıxdınız.","Onlar (qadınlar) şəhərdən çıxdılar."],"ـتُنَّ — «siz (qadınlar)», ـتُمْ — «siz (kişilər)», ـْنَ — «onlar (qadınlar)».",["خَرَجَ","أَنْتُنَّ","مَدِينَةٌ"]),
 order("Onlar (kişilər) şəhərə daxil oldular.",["دَخَلُوا","الْمَدِينَةَ","دَخَلْنَ"],"دَخَلُوا الْمَدِينَةَ","هُمْ üçün ـُوا: دَخَلُوا; ـْنَ qadınlara aiddir.",["دَخَلَ","هُمْ","مَدِينَةٌ"]),
 order("Mən sözü eşitdim və doğru dedim.",["سَمِعْتُ","الْحَدِيثَ","وَصَدَقْتُ"],"سَمِعْتُ الْحَدِيثَ وَصَدَقْتُ","İki fel də ـتُ sonluğu ilə: «mən».",["سَمِعَ","صَدَقَ","حَدِيثٌ","وَ"]),
 order("Mən xəstə idim və evə qayıtdım.",["كُنْتُ","مَرِيضًا","وَرَجَعْتُ","إِلَى","الْبَيْتِ"],"كُنْتُ مَرِيضًا وَرَجَعْتُ إِلَى الْبَيْتِ","كُنْتُ-un xəbəri mənsubdur (مَرِيضًا); رَجَعْتُ — keçmiş zaman, «mən».",["كُنْتُ","رَجَعَ","مَرِيضٌ","بَيْتٌ","إِلَى"]),
 match({"كَتَبَ":"yazdı","ظَلَمَ":"zülm etdi","شَرِبَ":"içdi","رَجَعَ":"qayıtdı"}),
]
L["31"]={"level4":l4,"level5":l5}

# ================= LESSON 32 =================
l4=[
 ch(0,"___ أَخِي عَنِ الْحَدِيثِ.",["سَأَلَنِي","سَأَلِي"],"Qardaşım məndən o söz barədə soruşdu.","Fellə ـِي arasına qoruyucu nun qoyulur: سَأَلَنِي.",["سَأَلَ","ـِي","أَخٌ","عَنْ","حَدِيثٌ"]),
 ch(0,"هُوَ ___ مِنَ الْبَيْتِ.",["أَخْرَجَنِي","أَخْرَجِي"],"O məni evdən çıxartdı.","Fel kəsrə ilə bitə bilməz, ona görə ـِي-dən əvvəl nun əlavə olunur: أَخْرَجَنِي.",["أَخْرَجَ","ـِي","بَيْتٌ"]),
 ch(0,"رَبِّي ___ الْمَالَ.",["أَعْطَانِي","أَعْطَايَ"],"Rəbbim mənə malı verdi.","أَعْطَى + ـنِي → أَعْطَانِي: qoruyucu nun felin sonunu qoruyur.",["أَعْطَى","ـِي","رَبٌّ","مَالٌ"]),
 ch(0,"___ كُنْتُ غَافِلًا.",["لَكِنَّنِي","لَكِنَّ"],"Lakin mən qafil idim.","لَكِنَّ-dən sonra əvəzlik «mən» gələndə qoruyucu nun əlavə olunur: لَكِنَّنِي.",["لَكِنَّ","ـِي","كُنْتُ","غَافِلٌ"]),
 ch(0,"___ يَا أَخِي.",["نَصَرْتَنِي","نَصَرْتَ","نَصَرْتِنِي"],"Sən mənə kömək etdin, ey qardaşım.","Sən (kişi) → ـتَ, «məni» → ـنِي: نَصَرْتَنِي (نَصَرْتِنِي qadına aiddir).",["نَصَرَ","ـِي","أَنْتَ"],label="«Sən (kişi) mənə kömək etdin»"),
 end("كَأَنَّ___ كُنْتُ صَغِيرًا.",["نِي","ي","نَنِي"],"Sanki mən kiçik idim.","كَأَنَّ + ـِي → كَأَنَّنِي: qoruyucu nun əlavə olunur.",["كَأَنَّ","ـِي","كُنْتُ","صَغِيرٌ"]),
 end("أَنْتِ قَرِيبَةٌ ___",["مِنِّي","مِنِي","مِنْنِي"],"Sən (qadın) mənə yaxınsan.","مِنْ + ـِي → مِنِّي: nun ikiqat olur.",["مِنْ","ـِي","قَرِيبٌ","أَنْتِ"]),
 end("أُخْتِي ___ كَلِمَةً",["عَلَّمَتْنِي","عَلَّمَتِي","عَلَّمَنِي"],"Bacım mənə bir söz öyrətdi.","Fail qadındır (أُخْتِي) — feldə ـَتْ və sonra qoruyucu nun: عَلَّمَتْنِي.",["عَلَّمَ","ـِي","أُخْتٌ","كَلِمَةٌ"]),
 lis("رَحِمَنِي رَبِّي وَنَجَّانِي مِنَ النَّارِ.",["Rəbbim mənə rəhm etdi və məni oddan xilas etdi.","Rəbbim bizə rəhm etdi və bizi oddan xilas etdi.","Mən Rəbbimə rəhm etdim və onu oddan xilas etdim."],"ـنِي — «məni/mənə»: رَحِمَنِي، نَجَّانِي.",["رَحِمَ","نَجَّى","رَبٌّ","نَارٌ"]),
 lis("أَعْطَانِي أَبِي قَلَمًا وَكِتَابًا.",["Atam mənə bir qələm və bir kitab verdi.","Atam məndən bir qələm və bir kitab aldı.","Atam bizə bir qələm və bir kitab verdi."],"أَعْطَانِي — «mənə verdi»; ـنِي «mən»-i bildirir.",["أَعْطَى","أَبٌ","قَلَمٌ","كِتَابٌ"]),
 order("O, mənə bir kitab verdi.",["أَعْطَانِي","كِتَابًا","كِتَابٌ"],"أَعْطَانِي كِتَابًا","أَعْطَانِي — «mənə verdi»; ikinci məfulu mənsubdur: كِتَابًا.",["أَعْطَى","ـِي","كِتَابٌ"]),
 order("Həqiqətən, mən zəifəm.",["إِنَّنِي","ضَعِيفٌ","ضَعِيفًا"],"إِنَّنِي ضَعِيفٌ","إِنَّنِي-dən sonra xəbər mərfudur: ضَعِيفٌ.",["إِنَّ","ـِي","ضَعِيفٌ"]),
 match({"رَحِمَ":"rəhm etdi","أَخْرَجَ":"çıxartdı","أَعْطَى":"verdi","نَجَّى":"xilas etdi, qurtardı"}),
 pick(["رَحِمَنِي","رَحِمَتْنِي","رَحِمَ"],"O (kişi) üçün رَحِمَ + ـنِي → رَحِمَنِي.",["رَحِمَ","ـِي"],"Qoruyucu nunlu formanı seç",az="mənə rəhm etdi (kişi)"),
 pick(["أَطْعَمَنِي","أَطْعَمَتْنِي","أَطْعَمَ"],"Kişi üçün أَطْعَمَ + ـنِي → أَطْعَمَنِي.",["أَطْعَمَ","ـِي"],"Qoruyucu nunlu formanı seç",az="məni yedizdirdi (kişi)"),
]
l5=[
 ch(0,"رَبِّي ___ وَ___ مِنَ النَّارِ.",["هَدَانِي ... نَجَّانِي","هَدَتْنِي ... نَجَّانِي","هَدَانِي ... نَجَّتْنِي"],"Rəbbim məni doğru yola yönəltdi və məni oddan xilas etdi.","رَبِّي kişi cinsindədir, fel də kişi formasında qalır; ـِي-dən əvvəl nun: هَدَانِي، نَجَّانِي.",["نَجَّى","رَبٌّ","ـِي"],label="İki fel"),
 ch(0,"___ ___ غَافِلًا.",["إِنَّنِي ... كُنْتُ","إِنَّنِي ... كَانَ","إِنَّنِي ... كُنْتَ"],"Həqiqətən, mən qafil idim.","إِنَّنِي — «mən»; deməli feli də «mən» formasındadır: كُنْتُ.",["إِنَّ","ـِي","كُنْتُ","غَافِلٌ"],label="إِنَّ + كَانَ"),
 ch(0,"___ كُنْتُ فِي جَنَّةٍ.",["كَأَنَّنِي","كَأَنَّهُ","كَأَنَّكَ"],"Sanki mən bir bağçada idim.","كُنْتُ «mən» feli olduğu üçün kəlmə də «mən» ilə: كَأَنَّنِي.",["كَأَنَّ","ـِي","كُنْتُ","جَنَّةٌ"]),
 ch(0,"أَخِي ___ إِلَى السُّوقِ وَأُخْتِي ___ فِي الْبَيْتِ.",["أَرْسَلَنِي ... أَطْعَمَتْنِي","أَرْسَلَتْنِي ... أَطْعَمَتْنِي","أَرْسَلَنِي ... أَطْعَمَنِي"],"Qardaşım məni bazara göndərdi, bacım isə məni evdə yedizdirdi.","Kişi faili üçün أَرْسَلَنِي, qadın faili üçün أَطْعَمَتْنِي: ـَتْ + qoruyucu nun.",["أَرْسَلَ","أَطْعَمَ","أَخٌ","أُخْتٌ","ـِي"],label="Kişi və qadın faili"),
 ch(0,"اللَّهُ ___ رِزْقًا كَثِيرًا.",["رَزَقَنِي","رَزَقَ","رَزَقَتْنِي"],"Allah mənə çox ruzi verdi.","«Mənə» mənası üçün ـِي lazımdır: رَزَقَنِي; Allah kişi cinsində fel alır.",["رَزَقَ","ـِي","رِزْقٌ","كَثِيرٌ"],label="«Allah mənə çox ruzi verdi»"),
 end("كَانَ أَخِي بَعِيدًا ___",["عَنِّي","عَنِي","عَنْنِي"],"Qardaşım məndən uzaq idi.","عَنْ + ـِي → عَنِّي: nun ikiqat olur.",["كَانَ","أَخٌ","بَعِيدٌ","عَنْ","ـِي"]),
 end("لَكِنَّ___ كُنْتُ خَائِفًا.",["نِي","ي","نَنِي"],"Lakin mən qorxan idim.","لَكِنَّ + ـِي → لَكِنَّنِي: qoruyucu nun.",["لَكِنَّ","ـِي","كُنْتُ","خَائِفٌ"]),
 end("كَانَتْ أُمِّي قَرِيبَةً ___",["مِنِّي","مِنِي","مِنْنِي"],"Anam mənə yaxın idi.","مِنْ + ـِي → مِنِّي: nun ikiqat olur.",["كَانَتْ","أُمٌّ","قَرِيبٌ","مِنْ","ـِي"]),
 lis("عَلَّمَتْنِي أُمِّي كَلِمَةً وَأَطْعَمَتْنِي.",["Anam mənə bir söz öyrətdi və məni yedizdirdi.","Atam mənə bir söz öyrətdi və məni yedizdirdi.","Anam bir söz öyrətdi, mən isə onu yedizdirdim."],"عَلَّمَتْنِي / أَطْعَمَتْنِي — qadın faili (ana) + «mənə/məni».",["عَلَّمَ","أَطْعَمَ","أُمٌّ","كَلِمَةٌ","ـِي"]),
 lis("أَنْتَ بَعِيدٌ عَنِّي وَلَكِنَّنِي قَرِيبٌ مِنْكَ.",["Sən məndən uzaqsan, lakin mən sənə yaxınam.","Sən mənə yaxınsan, lakin mən səndən uzağam.","Sən məndən uzaq idin, lakin mən sənə yaxın idim."],"عَنِّي — «məndən», مِنْكَ — «səndən/sənə»; بَعِيدٌ — uzaq, قَرِيبٌ — yaxın.",["بَعِيدٌ","قَرِيبٌ","عَنْ","مِنْ","لَكِنَّ","ـِي","ـكَ"]),
 lis("كُنْتُ غَافِلًا وَهَدَانِي رَبِّي.",["Mən qafil idim və Rəbbim məni doğru yola yönəltdi.","Mən qafil deyiləm, çünki Rəbbim məni doğru yola yönəltdi.","Sən qafil idin və Rəbbin səni doğru yola yönəltdi."],"كُنْتُ — «idim»; هَدَانِي — «məni doğru yola yönəltdi».",["كُنْتُ","غَافِلٌ","رَبٌّ","ـِي"]),
 order("Həqiqətən, mən qafil idim.",["إِنَّنِي","كُنْتُ","غَافِلًا","غَافِلٌ"],"إِنَّنِي كُنْتُ غَافِلًا","إِنَّنِي + كُنْتُ; كُنْتُ-un xəbəri mənsubdur: غَافِلًا.",["إِنَّ","ـِي","كُنْتُ","غَافِلٌ","ـًا"]),
 order("Sən (kişi) mənə yaxın idin.",["كُنْتَ","قَرِيبًا","مِنِّي","قَرِيبٌ"],"كُنْتَ قَرِيبًا مِنِّي","كُنْتَ-un xəbəri mənsub (قَرِيبًا); «məndən/mənə» — مِنِّي.",["كَانَ","قَرِيبٌ","مِنْ","ـِي"]),
 order("Kaş mən güclü olaydım.",["لَيْتَنِي","كُنْتُ","قَوِيًّا","قَوِيٌّ"],"لَيْتَنِي كُنْتُ قَوِيًّا","لَيْتَ + ـِي → لَيْتَنِي; كُنْتُ-un xəbəri mənsub: قَوِيًّا.",["لَيْتَ","ـِي","كُنْتُ","قَوِيٌّ"]),
 match({"عَلَّمَ":"öyrətdi","أَرْسَلَ":"göndərdi","أَطْعَمَ":"yedizdirdi","خَلَقَ":"yaratdı"}),
]
L["32"]={"level4":l4,"level5":l5}

# ---- ids ----
for n,v in L.items():
    for lv,base in (("level4",46),("level5",61)):
        for i,q in enumerate(v[lv]):
            q["id"]=f"q{n}_{base+i:02d}"
            # id first
            v[lv][i]={"id":q["id"],**{k:x for k,x in q.items() if k!="id"}}

TR={
"q30_01":"Ev böyük idi.","q30_02":"Hava soyuq idi.","q30_06":"Mən qafil idim.","q30_07":"Şəhər gözəl idi.",
"q30_09":"Qız kiçik idi.","q30_12":"Mən qafil idim.","q30_14":"Qız kiçik idi.","q30_16":"Kişi güclü idi.",
"q30_17":"Su az idi.","q30_21":"Sən (qadın) xəstə idin.","q30_22":"Hökmdar zalım idi.","q30_26":"Anam evdə idi.",
"q30_27":"Biz zalım idik.","q30_31":"Qız saleh idi.","q30_32":"Həqiqətən, ev köhnə idi.","q30_33":"Siz fasiq bir xalq idiniz.",
"q30_34":"Qadın doğru danışan idi, kişi isə yalançı idi.","q30_40":"Kişi zəngin idi.","q30_41":"Sən (kişi) doğru danışan idin.","q30_42":"Qızlar evdə idilər.",
"q31_01":"Mən qardaşıma kömək etdim.","q31_02":"Biz kömək etdik.","q31_07":"Qız qapını açdı.","q31_08":"Siz (kişilər) eşitdiniz.",
"q31_10":"Onlar Rəbbinə şükür etdilər.","q31_11":"Mən işlədim.","q31_16":"Sən doğru dedin, ey qardaşım.","q31_17":"O (qadın) endi.",
"q31_21":"Onlar (qadınlar) evdə işlədilər.","q31_22":"Onlar kömək etdilər.","q31_26":"Qızlar dağdan endilər.","q31_27":"Sən (qadın) doğru dedin.",
"q31_31":"Siz (kişilər) qardaşıma kömək etdiniz.","q31_32":"Onlar dağdan endilər.","q31_33":"Siz (qadınlar) qapını açdınız.","q31_34":"Onlar (qadınlar) eşitdilər.",
"q31_42":"Qadın sözü eşitdi.","q31_43":"Sən (kişi) işlədin.",
"q32_01":"Allah məni yaratdı.","q32_02":"Atam məni sevir.","q32_07":"Atam məni bazara göndərdi.","q32_08":"Qardaşım mənə öyrətdi.",
"q32_10":"Həqiqətən, mən müsəlmanam.","q32_14":"Kaş mən saleh olaydım.","q32_15":"Həqiqətən, mən.","q32_16":"Rəbbim məni doğru yola yönəltdi.",
"q32_17":"Anam məni yedizdirdi.","q32_21":"Evim böyükdür.","q32_22":"Kaş mən.","q32_26":"Həqiqətən, mən məsciddəyəm.",
"q32_27":"Allah məni belə etdi.","q32_31":"Rəbbim məni yaratdı.","q32_32":"Qardaşım mənə kömək etdi.","q32_33":"Kaş mən salehlərlə birlikdə olaydım.",
"q32_34":"Sən məndən uzaqsan.","q32_35":"Rəbbim məni doğru yola yönəltdi.","q32_45":"Kitabım böyükdür.",
}
json.dump({"lessons":L,"tr":TR},open(OUT,"w",encoding="utf-8"),ensure_ascii=False,indent=1)
