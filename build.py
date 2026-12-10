import json, sys
sys.path.insert(0, '.')
from tr_old import TR

def C(p, opts, ans, tr, hint, focus, label=None, kind="choice"):
    d = {"kind": kind}
    if label: d["label"] = label
    d.update(promptAr=p, options=opts, answer=ans, hint=hint, focus=focus, tr=tr)
    return d
def E(p, opts, ans, tr, hint, focus): return C(p, opts, ans, tr, hint, focus, kind="ending")
def L(p, opts, ans, hint, focus):
    return {"kind": "listen", "promptAr": p, "options": opts, "answer": ans, "hint": hint, "focus": focus}
def O(az, opts, oa, hint, focus):
    return {"kind": "order", "promptAz": az, "options": opts, "orderAnswer": oa, "hint": hint, "focus": focus}
def P(label, az, opts, ans, hint, focus, ar=None):
    d = {"kind": "pick", "label": label}
    if ar: d["promptAr"] = ar
    else: d["promptAz"] = az
    d.update(options=opts, answer=ans, hint=hint, focus=focus)
    return d
def M(pairs): return {"kind": "match", "pairs": pairs}

LES = {}

# ================= 68 =================
l4 = [
 C("إِذَا جَاءَ الصَّبَاحُ ___ إِلَى الْمَسْجِدِ.", ["اِذْهَبْ","فَاذْهَبْ"], 1, "Səhər gələndə məscidə get.",
   "Cavab əmrdirsə (tələb), ona فَـ qoşulur: فَاذْهَبْ.", ["إِذَا","اِذْهَبْ"]),
 C("إِذَا كُنْتَ مَعَ اللَّهِ ___ تَخَفْ.", ["لَا","فَلَا","فَهَلْ"], 1, "Allahla olsan, qorxma.",
   "Nəhy (لَا + cəzm) cavab olanda فَـ vacibdir: فَلَا تَخَفْ.", ["إِذَا","تَخَفْ"]),
 C("إِذَا نَصَرْتَ اللَّهَ ___ تَخَافَ أَبَدًا.", ["فَلَنْ","لَنْ","فَلَمْ"], 0, "Allaha yardım etsən, heç vaxt qorxmayacaqsan.",
   "Cavab لَنْ ilə başlayırsa فَـ lazımdır: فَلَنْ تَخَافَ. فَلَمْ-dən sonra isə nəsb yox, cəzm gəlir.", ["لَنْ","أَبَدًا"]),
 E("إِذَا غَفَلَ ___ عَنْ دَرْسِهِ فَلَنْ يَفْهَمَ.", ["الطَّالِبُ","الطَّالِبَ","الطَّالِبِ"], 0, "Tələbə dərsindən qafil olsa, onu başa düşməyəcək.",
   "غَفَلَ felinin faili mərfudur: الطَّالِبُ (damma).", ["إِذَا","طَالِبٌ"]),
 E("إِذَا صَبَرْتَ فَسَوْفَ ___ نِعْمَةَ اللَّهِ.", ["تَجِدُ","تَجِدَ","تَجِدْ"], 0, "Səbir etsən, Allahın nemətini tapacaqsan.",
   "سَوْفَ-dan sonra muzari mərfu qalır: تَجِدُ. Nəsb də, cəzm də yoxdur.", ["سَوْفَ","نِعْمَةٌ"]),
 E("إِذَا شَفَى اللَّهُ ___ فَاشْكُرْ رَبَّكَ.", ["الْمَرِيضَ","الْمَرِيضُ","الْمَرِيضِ"], 0, "Allah xəstəyə şəfa verəndə Rəbbinə şükür et.",
   "شَفَى felinin məfulu mənsubdur: الْمَرِيضَ.", ["شَفَى","مَرِيضٌ"]),
 L("إِذَا جَاءَ الْمُعَلِّمُ فَافْتَحِ الْكِتَابَ.", ["Müəllim gələndə kitabı aç.","Müəllim gələndə kitabı açdı.","Müəllim kitabı açanda gəl."], 0,
   "فَافْتَحِ əmrdir («aç!»), mazi deyil; فَـ tələb cavabının əlamətidir.", ["فَتَحَ","إِذَا"]),
 L("إِذَا صَبَرَ الْعَبْدُ فَمَا ضَلَّ.", ["Qul səbir etsə, azmaz.","Qul səbir etsə, azar.","Qul səbir etməsə, azmaz."], 0,
   "فَمَا ضَلَّ inkar cavabdır: «azmaz». Şərt isə təsdiqdir — səbir etsə.", ["ضَلَّ","إِذَا"]),
 L("إِذَا فَرَغْتَ مِنَ الدَّرْسِ فَلَا تَنْسَ الْقُرْآنَ.", ["Dərsdən boşalanda Quranı unutma.","Dərsdən boşalanda Quranı unutdun.","Dərs bitməsə, Quranı oxu."], 0,
   "فَلَا تَنْسَ nəhydir («unutma»), keçmiş zaman deyil.", ["نَسِيَ","فَرَغَ"]),
 O("Qonaq gələndə qapını aç!", ["إِذَا","جَاءَ","الضَّيْفُ","فَافْتَحِ","الْبَابَ","لَنْ"], "إِذَا جَاءَ الضَّيْفُ فَافْتَحِ الْبَابَ",
   "Əmr cavabı فَـ ilə başlayır: فَافْتَحِ (əmr + فَـ).", ["إِذَا","فَتَحَ","ضَيْفٌ"]),
 O("Səbir etsən, artıq uğur qazanmısan.", ["إِذَا","صَبَرْتَ","فَقَدْ","نَجَحْتَ","قَدْ"], "إِذَا صَبَرْتَ فَقَدْ نَجَحْتَ",
   "قَدْ ilə başlayan cavaba فَـ qoşulur: فَقَدْ نَجَحْتَ.", ["قَدْ","نَجَحَ"]),
 O("Dərsdən boşalanda bazara gedəcəksənmi?", ["إِذَا","فَرَغْتَ","فَهَلْ","تَذْهَبُ","إِلَى","السُّوقِ؟","تَذْهَبْ"], "إِذَا فَرَغْتَ فَهَلْ تَذْهَبُ إِلَى السُّوقِ؟",
   "Sual da tələb sayılır, cavab فَهَلْ ilə başlayır; هَلْ-dən sonra muzari mərfudur: تَذْهَبُ.", ["فَرَغَ","سُوقٌ"]),
 M({"نَجَحَ":"uğur qazandı","اِجْتَهِدْ":"çalış!","سَلَامَةٌ":"salamatlıq","أَلَمٌ":"ağrı, acı"}),
 P("Düzgün cümləni seç","Bitirəndə bağçaya get!",["إِذَا فَرَغْتَ اذْهَبْ إِلَى الْحَدِيقَةِ.","إِذَا فَرَغْتَ فَاذْهَبْ إِلَى الْحَدِيقَةِ.","إِذَا فَرَغْتَ فَذَهَبَ إِلَى الْحَدِيقَةِ."],1,
   "Əmr cavabı olanda فَـ vacibdir: فَاذْهَبْ. فَذَهَبَ mazi və 3-cü şəxsdir, mənanı pozur.", ["إِذَا","حَدِيقَةٌ"]),
 P("Cavabı فَـ-siz düzgün olan cümləni seç",None,["إِذَا جَاءَ الصَّبَاحُ خَرَجَ النَّاسُ.","إِذَا جَاءَ الصَّبَاحُ سَوْفَ يَخْرُجُ النَّاسُ.","إِذَا جَاءَ الصَّبَاحُ لَا تَخْرُجْ."],0,
   "Yalnız adi təsdiq mazi cavab فَـ-siz gəlir. سَوْفَ və nəhy (لَا تَخْرُجْ) فَـ tələb edir.", ["إِذَا","سَوْفَ"]),
]
l4[-1]["promptAz"] = "Cavabı فَـ-siz yazılması düzgün olan cümləni seç:"
l5 = [
 C("إِذَا جَاءَ الصَّبَاحُ ___ الطَّالِبُ، وَإِذَا غَفَلَ ___ يَنْجَحَ.", ["ذَهَبَ ... فَلَنْ","ذَهَبَ ... لَنْ","ذَهَبَ ... فَلَمْ"], 0,
   "Səhər gələndə tələbə gedər, qafil olsa isə uğur qazanmayacaq.",
   "Adi mazi cavabda فَـ yoxdur (ذَهَبَ), لَنْ ilə başlayan cavabda isə vacibdir (فَلَنْ يَنْجَحَ).", ["إِذَا","لَنْ","نَجَحَ"]),
 C("إِذَا صَبَرْتَ ___ اللَّهَ مَعَكَ.", ["فَإِنَّ","فَأَنَّ","إِنَّ"], 0, "Səbir etsən, şübhəsiz Allah səninlədir.",
   "Cavab إِنَّ ilə başlayan ismi cümlədirsə فَـ lazımdır: فَإِنَّ. أَنَّ cümlə başında işlənmir.", ["إِنَّ","إِذَا"]),
 C("إِذَا لَمْ يَقْرَأِ الطَّالِبُ الدَّرْسَ ___ يَنْجَحَ.", ["فَلَنْ","فَسَوْفَ","فَقَدْ"], 0, "Tələbə dərsi oxumasa, uğur qazanmayacaq.",
   "يَنْجَحَ mənsubdur, deməli ondan əvvəl لَنْ gəlməlidir: فَلَنْ. سَوْفَ və قَدْ-dan sonra muzari mərfu olur.", ["لَمْ","لَنْ"]),
 E("إِذَا نَزَلَ الْمَطَرُ فَلَنْ ___ الْوَلَدُ إِلَى السُّوقِ.", ["يَذْهَبَ","يَذْهَبُ","يَذْهَبْ"], 0, "Yağış yağsa, oğlan bazara getməyəcək.",
   "لَنْ muzarini nəsb edir: يَذْهَبَ (fəthə).", ["لَنْ","ذَهَبَ"]),
 E("إِذَا جَاءَ الْمُعَلِّمُ فَسَوْفَ ___ الطُّلَّابُ إِلَى الْغُرْفَةِ.", ["يَدْخُلُ","يَدْخُلَ","يَدْخُلْ"], 0, "Müəllim gələndə tələbələr otağa daxil olacaq.",
   "سَوْفَ-dan sonra muzari dəyişmir, mərfu qalır: يَدْخُلُ. Fel fail-dən əvvəl olduğu üçün təkdədir.", ["سَوْفَ","دَخَلَ"]),
 E("إِذَا غَفَلَ الْعَبْدُ فَإِنَّ ___ غَفُورٌ رَحِيمٌ.", ["اللَّهَ","اللَّهُ","اللَّهِ"], 0, "Qul qafil olsa da, şübhəsiz Allah bağışlayandır, mərhəmətlidir.",
   "إِنَّ-dən sonra isim mənsub olur: اللَّهَ.", ["إِنَّ","غَفُورٌ"]),
 L("إِذَا ذَكَرْتَ اللَّهَ فَلَنْ تَحْزَنَ أَبَدًا.", ["Allahı xatırlasan, heç vaxt qəmlənməyəcəksən.","Allahı xatırlamasan, tezliklə qəmlənəcəksən.","Allahı xatırlayanda qəmlənmə."], 0,
   "فَلَنْ — gələcəkdə inkar: «heç vaxt …mayacaqsan». Nəhy (فَلَا) deyil.", ["لَنْ","ذَكَرَ"]),
 L("إِذَا مَرِضَ الْأَبُ فَهَلْ يَذْهَبُ الْوَلَدُ إِلَى الْبَيْتِ؟", ["Ata xəstələnəndə oğlan evə gedirmi?","Ata xəstələnəndə oğlan evə getdi.","Ata xəstə olmasa, oğlan evə gedər."], 0,
   "فَهَلْ sual bildirir, cümlənin sonunda sual işarəsi var; təsdiq cümləsi deyil.", ["مَرِضَ","هَلْ"] if False else ["مَرِضَ","أَبٌ"]),
 L("إِذَا جَاءَ الْمَطَرُ فَسَأَذْهَبُ إِلَى الْحَدِيقَةِ وَلَنْ أَجْلِسَ فِي الْبَيْتِ.", ["Yağış gələndə bağçaya gedəcəyəm və evdə oturmayacağam.","Yağış gələndə bağçaya getdim və evdə oturdum.","Yağış gəlsə, bağçaya getmərəm və evdə oturaram."], 0,
   "فَسَأَذْهَبُ gələcək («gedəcəyəm»), وَلَنْ أَجْلِسَ gələcək inkardır («oturmayacağam»).", ["سَوْفَ","لَنْ"]),
 O("Yağış yağanda bağçaya gedəcəyəm.", ["إِذَا","نَزَلَ","الْمَطَرُ","فَسَأَذْهَبُ","إِلَى","الْحَدِيقَةِ","سَأَذْهَبُ"], "إِذَا نَزَلَ الْمَطَرُ فَسَأَذْهَبُ إِلَى الْحَدِيقَةِ",
   "سَـ ilə başlayan cavab (təsvif) فَـ tələb edir: فَسَأَذْهَبُ.", ["إِذَا","مَطَرٌ","حَدِيقَةٌ"]),
 O("Xəstələnəndə Allaha dua et!", ["إِذَا","مَرِضْتَ","فَادْعُ","اللَّهَ","فَلَنْ"], "إِذَا مَرِضْتَ فَادْعُ اللَّهَ",
   "Əmr cavabıdır, ona فَـ qoşulur: فَادْعُ (دَعَا → ادْعُ).", ["دَعَا","مَرِضَ"]),
 O("Qonaq gələndə evdən çıxma!", ["إِذَا","جَاءَ","الضَّيْفُ","فَلَا","تَخْرُجْ","مِنَ","الْبَيْتِ","لَنْ"], "إِذَا جَاءَ الضَّيْفُ فَلَا تَخْرُجْ مِنَ الْبَيْتِ",
   "Nəhy cavabı فَلَا ilə başlayır və fel cəzm olunur: تَخْرُجْ.", ["لَا","خَرَجَ","ضَيْفٌ"]) if False else
 O("Qonaq gələndə evdən çıxma!", ["إِذَا","جَاءَ","الضَّيْفُ","فَلَا","تَخْرُجْ","مِنَ","الْبَيْتِ","لَنْ"], "إِذَا جَاءَ الضَّيْفُ فَلَا تَخْرُجْ مِنَ الْبَيْتِ",
   "Nəhy cavabı فَلَا ilə başlayır və fel cəzm olunur: تَخْرُجْ.", ["خَرَجَ","ضَيْفٌ"]),
 M({"صَبَاحٌ":"səhər","مَطَرٌ":"yağış","يَشْفِي":"şəfa verir","رَأْسٌ":"baş"}),
 P("Cavabın növünü seç","Hansı cümlədə فَـ ismi cümlənin (mübtəda + xəbər) başında yazılıb?",["إِذَا نَزَلَ الْمَطَرُ فَالْحَدِيقَةُ خَضْرَاءُ.","إِذَا نَزَلَ الْمَطَرُ فَلَنْ أَخْرُجَ.","إِذَا نَزَلَ الْمَطَرُ فَلَا تَخْرُجْ."],0,
   "Birinci cümlədə فَـ-dən sonra mübtəda (الْحَدِيقَةُ) və xəbər (خَضْرَاءُ) gəlir, yəni ismi cümlədir. Digərlərində لَنْ və nəhy var.", ["إِذَا","حَدِيقَةٌ"]),
 P("Səhv cümləni seç","Hansı cümlədə فَـ çatışmır (səhvdir)?",["إِذَا فَرَغْتَ فَاقْرَأْ.","إِذَا فَرَغْتَ سَأَقْرَأُ.","إِذَا فَرَغْتَ قَرَأْتُ."],1,
   "سَـ ilə başlayan cavaba فَـ qoşulmalıdır: فَسَأَقْرَأُ. Adi mazi cavab (قَرَأْتُ) isə فَـ-siz düzgündür.", ["سَوْفَ","قَرَأَ"]),
]
LES["68"] = (l4, l5)

# ================= 69 =================
l4 = [
 C("___ يَعْمَلْ صَالِحًا يَجِدْ رَحْمَةً.", ["مَنْ","مَتَى","أَيْنَمَا"], 0, "Kim saleh əməl etsə, mərhəmət tapar.",
   "«Kim ki» mənası üçün مَنْ işlənir; مَتَى zamanı, أَيْنَمَا yeri bildirir. İki fel cəzm olunub: يَعْمَلْ، يَجِدْ.", ["مَنْ","عَمِلَ"], label="«Kim ki» mənasını seç"),
 C("___ تَرْجِعْ إِلَى الْبَيْتِ تَجِدْ أَبَاكَ.", ["مَتَى","أَيْنَمَا","لَنْ"], 0, "Evə nə vaxt qayıtsan, atanı taparsan.",
   "«Nə vaxt ki» üçün مَتَى işlənir və iki felin hər biri cəzm olunur: تَرْجِعْ، تَجِدْ.", ["مَتَى","رَجَعَ"], label="«Nə vaxt ki» mənasını seç"),
 C("اِجْلِسْ هُنَا ___ يَأْتِيَ أَخُوكَ.", ["حَتَّى","إِنْ","لَمْ"], 0, "Qardaşın gələnə qədər burada otur.",
   "حَتَّى muzaridən əvvəl «-a qədər» deməkdir və onu nəsb edir: يَأْتِيَ.", ["حَتَّى","أَتَى"]),
 E("إِنْ تَقْرَأِ الْقُرْآنَ ___ خَيْرًا.", ["تَجِدْ","تَجِدُ","تَجِدَ"], 0, "Quran oxusan, xeyir taparsan.",
   "Şərt ədatı إِنْ cavab felini də cəzm edir: تَجِدْ (sukun).", ["إِنْ","وَجَدَ"]),
 E("مَنْ ___ اللَّهَ يَجِدْهُ قَرِيبًا.", ["يَسْأَلْ","يَسْأَلُ","يَسْأَلَ"], 0, "Kim Allahdan diləsə, onu yaxın tapar.",
   "مَنْ şərt fel və cavab feli cəzm edir: يَسْأَلْ … يَجِدْهُ.", ["مَنْ","سَأَلَ"]),
 E("كَمْ ___ تَحْمِلُ فِي الْحَقِيبَةِ؟", ["كِتَابًا","كِتَابٍ","كِتَابٌ"], 0, "Çantada neçə kitab daşıyırsan?",
   "Sual كَمْ-dən sonra tək mənsub isim gəlir: كِتَابًا.", ["كَمْ","كِتَابٌ"]),
 L("إِنْ تَقْرَأِ الْقُرْآنَ تَجِدْ خَيْرًا كَثِيرًا.", ["Quran oxusan, çoxlu xeyir taparsan.","Quran oxudun, çoxlu xeyir tapdın.","Quran oxuma, çünki xeyir azdır."], 0,
   "إِنْ + iki cəzmli fel gələcək şərt bildirir: «oxusan … taparsan».", ["إِنْ","كَثِيرٌ"]),
 L("كَمْ مِنْ نِعْمَةٍ فِي هَذِهِ الدُّنْيَا!", ["Bu dünyada nə qədər nemət var!","Bu dünyada neçə nemət var?","Bu dünyada nemət yoxdur."], 0,
   "كَمْ مِنْ + məcrur isim və nida işarəsi çoxluq (təəccüb) bildirir, sual deyil.", ["كَمْ","نِعْمَةٌ"]),
 L("إِنْ تَرْجِعْ مِنَ الْمَسْجِدِ تَجِدْنِي فِي الْبَيْتِ.", ["Məsciddən qayıtsan, məni evdə taparsan.","Məsciddən qayıtdın, məni evdə tapdın.","Məscidə getsən, məni evdə tapmazsan."], 0,
   "تَرْجِعْ və تَجِدْنِي cəzmli muzaridir, buna görə cümlə şərt-cavabdır, keçmiş deyil.", ["رَجَعَ","وَجَدَ"]),
 O("Kim doğru danışsa, nicat tapar.", ["مَنْ","يَصْدُقْ","يَنْجُ","يَصْدُقُ","يَنْجُو"], "مَنْ يَصْدُقْ يَنْجُ",
   "مَنْ iki felin ikisini də cəzm edir; يَنْجُو naqis feldir, cəzmdə و düşür: يَنْجُ.", ["مَنْ","صَدَقَ","نَجَا"]),
 O("Harada otursan, səninlə otararam.", ["أَيْنَمَا","تَجْلِسْ","أَجْلِسْ","مَعَكَ","تَجْلِسُ"], "أَيْنَمَا تَجْلِسْ أَجْلِسْ مَعَكَ",
   "أَيْنَمَا «harada ki» deməkdir, hər iki fel cəzm olunur: تَجْلِسْ، أَجْلِسْ.", ["أَيْنَمَا","مَعَ"]),
 O("Bu kitabxanada nə qədər kitab var!", ["كَمْ","مِنْ","كِتَابٍ","فِي","هَذِهِ","الْمَكْتَبَةِ","كِتَابٌ"], "كَمْ مِنْ كِتَابٍ فِي هَذِهِ الْمَكْتَبَةِ",
   "Xəbər كَمْ-dən (nida) sonra məcrur isim gəlir: كَمْ مِنْ كِتَابٍ.", ["كَمْ","كِتَابٌ"]),
 M({"مَتَى":"nə vaxt, nə zaman","أَيْنَمَا":"harada olursa","شَرٌّ":"şər, pislik","ذَرَّةٌ":"zərrə"}),
 P("Təsğiri seç","قَلَمٌ (qələm) sözünün təsğir (kiçiltmə) forması hansıdır?",["قُلَيْمٌ","قَالِمٌ","أَقْلَامٌ"],0,
   "Üçhərfli isimlərdə təsğir فُعَيْلٌ vəznindədir: قَلَمٌ → قُلَيْمٌ.", ["قَلَمٌ"]),
 P("Düzgün cümləni seç","Hansı cümlədə şərt və cavab felləri düzgün cəzm olunub?",["مَنْ يَجْتَهِدْ يَنْجَحْ.","مَنْ يَجْتَهِدُ يَنْجَحُ.","مَنْ يَجْتَهِدْ يَنْجَحُ."],0,
   "مَنْ şərt ədatıdır: hər iki fel sukunla cəzm olunur (يَجْتَهِدْ يَنْجَحْ).", ["مَنْ","نَجَحَ"]),
]
l5 = [
 C("___ تَنْصُرُوا اللَّهَ يَنْصُرْكُمْ، وَ___ يَصْبِرْ يَنْجَحْ.", ["إِنْ ... مَنْ","إِذَا ... مَنْ","إِنْ ... إِذَا"], 0,
   "Allaha yardım etsəniz, O sizə yardım edər, kim səbr etsə, uğur qazanar.",
   "إِنْ və مَنْ cəzm ədatlarıdır. إِذَا feli cəzm etmir, ona görə يَصْبِرْ يَنْجَحْ yalnız مَنْ ilə düzgündür.", ["إِنْ","مَنْ","نَصَرَ"]),
 C("نَظَرْتُ إِلَى الْوَلَدِ فَقُلْتُ: ___ قَلَمَكَ!", ["هَا","هَلْ","أَيْنَ"], 0, "Oğlana baxdım və dedim: Al qələmini!",
   "هَا feli-isimdir («al!»), məfulunu nəsb edir: قَلَمَكَ. هَلْ və أَيْنَ-dən sonra isə mənsub isim gəlmir.", ["قَلَمٌ","قَالَ"]),
 C("كَمْ ___ فِي هَذِهِ الْمَدِينَةِ؟", ["قَصْرًا","قَصْرٍ","قَصْرٌ"], 0, "Bu şəhərdə neçə saray var?",
   "Sual كَمْ-dən sonra tək mənsub isim gəlir: قَصْرًا. Məcrur isim yalnız xəbər كَمْ-dədir.", ["كَمْ","قَصْرٌ"], label="Sual: «neçə?»"),
 E("أَيْنَمَا يَذْهَبِ الْمُسْلِمُونَ ___ رَحْمَةَ اللَّهِ.", ["يَجِدُوا","يَجِدُونَ","يَجِدَ"], 0, "Müsəlmanlar hara getsələr, Allahın mərhəmətini taparlar.",
   "Beş fellərdə cəzm nunun düşməsilə olur: يَجِدُونَ → يَجِدُوا.", ["أَيْنَمَا","وَجَدَ"]),
 E("كَمْ مِنْ ___ كَرِيمٍ فِي هَذِهِ الْقَرْيَةِ!", ["رَجُلٍ","رَجُلًا","رَجُلٌ"], 0, "Bu kənddə nə qədər səxavətli kişi var!",
   "مِنْ ön qoşmadır, ondan sonra isim məcrur olur: رَجُلٍ.", ["كَمْ","رَجُلٌ"]),
 E("سَأَعْمَلُ حَتَّى ___ الصَّبَاحُ.", ["يَأْتِيَ","يَأْتِي","يَأْتِ"], 0, "Səhər gələnə qədər işləyəcəyəm.",
   "حَتَّى muzarini nəsb edir: يَأْتِيَ (sonda fəthə). يَأْتِ cəzm formasıdır.", ["حَتَّى","أَتَى"]),
 L("مَنْ يَشْكُرْ رَبَّهُ يَجِدْ نِعْمَةً وَرَحْمَةً.", ["Kim Rəbbinə şükür etsə, nemət və mərhəmət tapar.","Kim Rəbbinə şükür etdi, nemət və mərhəmət tapdı.","Kim Rəbbinə şükür etməsə, nemət və mərhəmət tapmaz."], 0,
   "مَنْ يَشْكُرْ يَجِدْ — iki cəzmli fel təsdiq şərt-cavab verir, inkar yoxdur.", ["مَنْ","شَكَرَ"]),
 L("كَمْ سَاعَةً قَرَأْتَ الْقُرْآنَ أَمْسِ؟", ["Dünən neçə saat Quran oxudun?","Dünən nə qədər saatlar Quran oxudun!","Dünən bir saat Quran oxudum."], 0,
   "كَمْ + mənsub isim (سَاعَةً) və sual işarəsi — sualdır, nida deyil.", ["كَمْ","سَاعَةٌ"]),
 L("اِقْرَأْ هَذَا الْكُتَيِّبَ حَتَّى يَرْجِعَ أَخُوكَ مِنَ السُّوقِ.", ["Qardaşın bazardan qayıdana qədər bu kitabçanı oxu.","Qardaşın bazara gedəndən sonra bu kitabçanı oxu.","Bu kitabçanı qardaşına ver, o bazardan qayıdır."], 0,
   "حَتَّى + يَرْجِعَ «qayıdana qədər» deməkdir; كُتَيِّبٌ kitabçadır (təsğir).", ["حَتَّى","كُتَيِّبٌ"]),
 O("Kitabda nə vaxt oxusan, biləcəksən.", ["مَتَى","تَقْرَأْ","فِي","الْكِتَابِ","تَعْلَمْ","تَعْلَمُ"], "مَتَى تَقْرَأْ فِي الْكِتَابِ تَعْلَمْ",
   "مَتَى hər iki feli cəzm edir: تَقْرَأْ، تَعْلَمْ.", ["مَتَى","كِتَابٌ"]),
 O("Müəllim qayıdana qədər məsciddə oturacağam.", ["سَأَجْلِسُ","فِي","الْمَسْجِدِ","حَتَّى","يَرْجِعَ","الْمُعَلِّمُ","يَرْجِعُ"], "سَأَجْلِسُ فِي الْمَسْجِدِ حَتَّى يَرْجِعَ الْمُعَلِّمُ",
   "حَتَّى muzarini nəsb edir: يَرْجِعَ (يَرْجِعُ yox).", ["حَتَّى","مَسْجِدٌ"]),
 O("Nə qədər kitab oxudum!", ["كَمْ","مِنْ","كِتَابٍ","قَرَأْتُ","كِتَابٌ"], "كَمْ مِنْ كِتَابٍ قَرَأْتُ",
   "Xəbər كَمْ-dən (nida) sonra مِنْ + məcrur isim gəlir: كِتَابٍ.", ["كَمْ","قَرَأَ"]),
 M({"مِثْقَالٌ":"ağırlıq, çəki","كُتَيِّبٌ":"kitabça (təsğir)","حَتَّى":"-ə qədər, hətta","كَمْ":"neçə?"}),
 P("Təsğiri seç","جَمَلٌ (dəvə) sözünün təsğiri hansıdır?",["جُمَيْلٌ","جَامِلٌ","جِمَالٌ"],0,
   "Üçhərfli isim فُعَيْلٌ vəznində kiçildilir: جَمَلٌ → جُمَيْلٌ.", ["جَمَلٌ"]),
 P("Xəbər كَمْ-i seç","Hansı cümlədə كَمْ «nə qədər!» (xəbər) mənasındadır?",["كَمْ كِتَابًا عِنْدَكَ؟","كَمْ مِنْ كِتَابٍ عِنْدِي!","كَمْ طَالِبًا فِي الْغُرْفَةِ؟"],1,
   "Xəbər كَمْ-dən sonra مِنْ + məcrur isim gəlir və cümlə nida ilə bitir. Digər ikisi sualdır (mənsub isim).", ["كَمْ"]),
]
LES["69"] = (l4, l5)

# ================= 70 =================
l4 = [
 C("أَمْسِ ___ الْمُعَلِّمُ الطُّلَّابَ فِي الْغُرْفَةِ.", ["كَلَّمَ","يُكَلِّمُ","كَلِّمْ"], 0, "Dünən müəllim otaqda tələbələrlə danışdı.",
   "أَمْسِ keçmişi bildirir, ona görə mazi فَعَّلَ gəlir: كَلَّمَ.", ["كَلَّمَ","أَمْسِ"]),
 C("وَزْنُ كَلِمَةِ «كَذَّبَ» هُوَ: ___", ["فَعَّلَ","فَعَلَ","فَاعَلَ"], 0, "«Kəzzəbə» sözünün vəzni «fə''ələ»-dir.",
   "Orta kök hərfi şəddəlidir (ذّ), bu II babın (فَعَّلَ) əlamətidir.", ["كَذَّبَ"]),
 C("إِنْ ___ اللَّهَ كُلَّ صَبَاحٍ تَجِدْ سَلَامًا.", ["تُسَبِّحْ","تُسَبِّحُ","تُسَبَّحْ"], 0, "Hər səhər Allahı təsbih etsən, əmin-amanlıq taparsan.",
   "إِنْ-dən sonra fel cəzm olunur: تُسَبِّحْ. تُسَبَّحْ məchuldur («təsbih olunsun»), mənaya uyğun deyil.", ["سَبَّحَ","إِنْ"]),
 E("نَزَّلَ اللَّهُ ___ هُدًى لِلنَّاسِ.", ["الْقُرْآنَ","الْقُرْآنُ","الْقُرْآنِ"], 0, "Allah Quranı insanlar üçün hidayət olaraq endirdi.",
   "نَزَّلَ təsirli feldir, məfulu mənsub olur: الْقُرْآنَ.", ["نَزَّلَ","قُرْآنٌ"]),
 E("يَا أَخِي، بَشِّرِ ___ بِالْجَنَّةِ.", ["الْمُؤْمِنَ","الْمُؤْمِنُ","الْمُؤْمِنِ"], 0, "Ey qardaşım, möminə cənnətlə müjdə ver.",
   "Əmr feli بَشِّرْ məfulu nəsb edir: الْمُؤْمِنَ.", ["بَشَّرَ","مُؤْمِنٌ"]),
 E("تَعْلِيمُ ___ الْعَرَبِيَّةِ نَافِعٌ لِلنَّاسِ.", ["اللُّغَةِ","اللُّغَةَ","اللُّغَةُ"], 0, "Ərəb dilinin öyrədilməsi insanlar üçün faydalıdır.",
   "تَعْلِيمُ mudafdır, ondan sonrakı isim mudaf ilayh kimi məcrur olur: اللُّغَةِ.", ["تَعْلِيمٌ","لُغَةٌ"]),
 L("كَلَّمَ أَبِي الطَّالِبَ بِكَلِمَةٍ طَيِّبَةٍ.", ["Atam tələbə ilə xoş sözlə danışdı.","Tələbə atamla xoş sözlə danışdı.","Atam tələbəyə yeni kitab verdi."], 0,
   "كَلَّمَ — danışdı; fail أَبِي (atam), məful الطَّالِبَ (tələbə).", ["كَلَّمَ","كَلِمَةٌ"]),
 L("سَبِّحِ اللَّهَ صَبَاحًا وَمَسَاءً.", ["Səhər və axşam Allahı təsbih et.","Səhər və axşam Allahı təsbih edir.","Səhər və axşam Allahı təsbih etdi."], 0,
   "سَبِّحْ II babın əmridir, həmzəsiz düzəlir; سَبَّحَ mazi, يُسَبِّحُ muzaridir.", ["سَبَّحَ","صَبَاحًا"]),
 L("يُنَزِّلُ اللَّهُ الْمَطَرَ مِنَ السَّمَاءِ.", ["Allah göydən yağışı hissə-hissə endirir.","Allah göydən yağışı endirdi.","Yağış göydən yerə düşür."], 0,
   "يُنَزِّلُ II babın muzarisidir (şəddə): hissə-hissə endirir, indiki zaman.", ["نَزَّلَ","سَمَاءٌ"]),
 O("Rəbbini təsbih etsən, əmin-amanlıq taparsan.", ["إِنْ","تُسَبِّحْ","رَبَّكَ","تَجِدْ","سَلَامًا","تُسَبِّحُ"], "إِنْ تُسَبِّحْ رَبَّكَ تَجِدْ سَلَامًا",
   "إِنْ iki feli cəzm edir: تُسَبِّحْ، تَجِدْ. II babın muzarisində يُـ/تُـ dammalı, orta hərf kəsrəlidir.", ["إِنْ","سَبَّحَ"]),
 O("Qardaşını xeyirlə müjdələ!", ["بَشِّرْ","أَخَاكَ","بِالْخَيْرِ","بَشَّرَ"], "بَشِّرْ أَخَاكَ بِالْخَيْرِ",
   "II babın əmri فَعِّلْ qəlibindədir: بَشِّرْ. بَشَّرَ mazidir.", ["بَشَّرَ","خَيْرٌ"]),
 O("Rəbbini səhər və axşam təsbih et!", ["سَبِّحْ","رَبَّكَ","صَبَاحًا","وَمَسَاءً","سَبَّحَ"], "سَبِّحْ رَبَّكَ صَبَاحًا وَمَسَاءً",
   "Əmr feli سَبِّحْ cümləni başlayır (II bab, həmzəsiz).", ["سَبَّحَ","مَسَاءً"]),
 M({"نَزَّلَ":"hissə-hissə endirdi","نَزَلَ":"endi, nazil oldu","عَلَّمَ":"öyrətdi","يَعْلَمُ":"bilir"}),
 P("Məsdəri seç","كَذَّبَ felinin məsdəri hansıdır?",["تَكْذِيبٌ","كَاذِبٌ","مُكَذِّبٌ"],0,
   "II babın məsdəri تَفْعِيلٌ qəlibindədir: كَذَّبَ → تَكْذِيبٌ.", ["كَذَّبَ"]),
 P("Vəzni seç","Hansı söz مُفَعَّلٌ vəznindədir?",["مُبَشِّرٌ","مُطَهَّرٌ","تَسْبِيحٌ"],1,
   "مُفَعَّلٌ-da sondan əvvəlki hərf fəthəlidir: مُطَهَّرٌ. مُبَشِّرٌ kəsrəlidir (مُفَعِّلٌ).", ["مُطَهَّرٌ","تَسْبِيحٌ"]),
]
l5 = [
 C("___ الْمُعَلِّمُ الطُّلَّابَ وَ___ اللَّهُ الْقُرْآنَ.", ["عَلَّمَ ... نَزَّلَ","عَلِمَ ... نَزَلَ","عَلَّمَ ... نَزَلَ"], 0, "Müəllim tələbələri öyrətdi və Allah Quranı hissə-hissə endirdi.",
   "Hər iki fel təsirlidir və məfulu var: عَلَّمَ və نَزَّلَ (II bab). نَزَلَ təsirsizdir.", ["عَلَّمَ","نَزَّلَ"]),
 C("إِذَا فَرَغْتَ مِنَ الدَّرْسِ ___ رَبَّكَ.", ["فَسَبِّحْ","سَبِّحْ","فَسَبَّحَ"], 0, "Dərsdən boşalanda Rəbbini təsbih et.",
   "Əmr cavabı olanda فَـ vacibdir: فَسَبِّحْ. فَسَبَّحَ mazidir və mənaya uyğun deyil.", ["إِذَا","سَبَّحَ"]),
 C("كَلِمَةُ «مُبَشِّرٌ» عَلَى وَزْنِ ___", ["مُفَعِّلٌ","مُفَعَّلٌ","تَفْعِيلٌ"], 0, "«Mübəşşir» sözü «müfə''il» vəzni üzərindədir.",
   "İsmu failda sondan əvvəlki hərf kəsrəlidir: مُبَشِّرٌ = مُفَعِّلٌ.", ["بَشَّرَ"]),
 E("أُرِيدُ أَنْ ___ أُمِّي بِالْخَيْرِ.", ["أُبَشِّرَ","أُبَشِّرُ","أُبَشِّرْ"], 0, "Anamı xeyirlə müjdələmək istəyirəm.",
   "أَنْ muzarini nəsb edir: أُبَشِّرَ (fəthə).", ["أَنْ","بَشَّرَ"]),
 E("إِنْ ___ الْمُعَلِّمُ الطَّالِبَ يَسْمَعْ.", ["يُكَلِّمِ","يُكَلِّمُ","يُكَلِّمَ"], 0, "Müəllim tələbə ilə danışsa, o dinləyər.",
   "إِنْ şərt fel cəzm edir: يُكَلِّمْ; iki sakin toqquşduğu üçün (مْ + ال) kəsrə verilir: يُكَلِّمِ.", ["إِنْ","كَلَّمَ"]),
 E("حَمْدُ ___ وَتَسْبِيحُهُ نُورٌ فِي الْقَلْبِ.", ["اللَّهِ","اللَّهُ","اللَّهَ"], 0, "Allaha həmd etmək və Onu təsbih etmək qəlbdə nurdur.",
   "حَمْدُ mudafdır, mudaf ilayh məcrur olur: اللَّهِ.", ["حَمْدٌ","تَسْبِيحٌ"]),
 L("إِذَا بَشَّرْتَ النَّاسَ بِالْخَيْرِ فَسَوْفَ تَجِدُ أَجْرًا.", ["İnsanları xeyirlə müjdələsən, mükafat tapacaqsan.","İnsanları xeyirlə müjdələdin, mükafat tapdın.","İnsanları xeyirlə müjdələmə, mükafat tapacaqsan."], 0,
   "إِذَا + mazi şərt, فَسَوْفَ + muzari gələcək cavabdır: «tapacaqsan». Nəhy yoxdur.", ["بَشَّرَ","سَوْفَ"]),
 L("كَذَّبَ الظَّالِمُونَ بِآيَاتِ اللَّهِ فَلَنْ يُفْلِحُوا أَبَدًا.", ["Zalımlar Allahın ayələrini yalanladılar, buna görə heç vaxt nicat tapmayacaqlar.","Möminlər Allahın ayələrini təsdiq etdilər, buna görə nicat tapdılar.","Zalımlar Allahın ayələrini yalanlamadılar, nicat tapacaqlar."], 0,
   "كَذَّبَ — yalanladı, فَلَنْ يُفْلِحُوا — heç vaxt nicat tapmayacaqlar (gələcək inkar).", ["كَذَّبَ","لَنْ"]),
 L("الْمُعَلِّمُ الصَّادِقُ يُعَلِّمُ طُلَّابَهُ الْخَيْرَ وَيُبَشِّرُهُمْ بِالْجَنَّةِ.", ["Doğruçu müəllim tələbələrinə xeyri öyrədir və onları cənnətlə müjdələyir.","Doğruçu müəllim tələbələrinə xeyri öyrətdi və cənnətə getdi.","Tələbələr doğruçu müəllimdən xeyri öyrəndilər."], 0,
   "يُعَلِّمُ və يُبَشِّرُ II babın muzarisidir: öyrədir və müjdələyir (indiki zaman).", ["عَلَّمَ","بَشَّرَ"]),
 O("Səhər gələndə Rəbbini təsbih et!", ["إِذَا","جَاءَ","الصَّبَاحُ","فَسَبِّحْ","رَبَّكَ","سَبِّحْ"], "إِذَا جَاءَ الصَّبَاحُ فَسَبِّحْ رَبَّكَ",
   "Əmr cavabına فَـ qoşulur: فَسَبِّحْ.", ["إِذَا","سَبَّحَ","صَبَاحٌ"]),
 O("Qardaşına öyrətsən, mükafat qazanarsan.", ["إِنْ","تُعَلِّمْ","أَخَاكَ","تَنَلْ","أَجْرًا","تُعَلِّمُ"], "إِنْ تُعَلِّمْ أَخَاكَ تَنَلْ أَجْرًا",
   "إِنْ şərt və cavab felini cəzm edir: تُعَلِّمْ، تَنَلْ (naqis fel, ا düşür).", ["إِنْ","عَلَّمَ"]),
 O("Müsəlman Allahın kəlməsini heç vaxt yalanlamaz.", ["لَنْ","يُكَذِّبَ","الْمُسْلِمُ","كَلِمَةَ","اللَّهِ","يُكَذِّبُ"], "لَنْ يُكَذِّبَ الْمُسْلِمُ كَلِمَةَ اللَّهِ",
   "لَنْ muzarini nəsb edir: يُكَذِّبَ (II bab muzarisi).", ["لَنْ","كَذَّبَ","كَلِمَةٌ"]),
 M({"حَمْدٌ":"həmd, tərif","تَسْبِيحٌ":"təsbih","مُعَلِّمٌ":"müəllim","مُطَهَّرٌ":"pak, təmizlənmiş"}),
 P("II bab felini seç","Hansı fel II babdandır (فَعَّلَ)?",["كَتَبَ","بَشَّرَ","ذَهَبَ"],1,
   "II babda orta kök hərf şəddəlidir: بَشَّرَ. كَتَبَ və ذَهَبَ mücərrəd üçhərfli felllərdir.", ["بَشَّرَ"]),
 P("Əmr formasını seç","«Müjdələ!» əmrini seç (II bab):",["بَشِّرْ","اُبْشُرْ","بَشَّرَ"],0,
   "II babın əmri فَعِّلْ qəlibindədir və həmzəsizdir: بَشِّرْ.", ["بَشَّرَ"]),
]
LES["70"] = (l4, l5)

# ================= 71 =================
l4 = [
 C("اللَّهُ ___ الْمَطَرَ فَأَحْيَا الْأَرْضَ.", ["أَنْزَلَ","نَزَلَ","يَنْزِلُ"], 0, "Allah yağış endirdi və yeri diriltdi.",
   "Təsirli məna (endirdi) IV bab أَنْزَلَ ilə verilir; نَزَلَ təsirsizdir («endi»).", ["أَنْزَلَ","أَحْيَا"]),
 C("إِنَّ الْمُحْسِنَ ___ عِنْدَ رَبِّهِ.", ["لَكَرِيمٌ","كَرِيمٌ","لِكَرِيمٌ"], 0, "Həqiqətən yaxşılıq edən Rəbbi yanında hörmətlidir.",
   "Təkid üçün xəbərin əvvəlinə fəthəli لَـ (لَامُ الِابْتِدَاءِ) qoşulur: لَكَرِيمٌ.", ["إِنَّ","مُحْسِنٌ","لَـ"] if False else ["إِنَّ","مُحْسِنٌ"], label="Təkid (لَ) ilə seç"),
 C("إِسْمَاعِيلُ ___ إِبْرَاهِيمَ نَبِيٌّ.", ["بْنُ","ابْنُ","ابْنِ"], 0, "İbrahim oğlu İsmail peyğəmbərdir.",
   "İki xüsusi ad arasında ابْنُ-in əlifi düşür: بْنُ, və o birincinin halını alır (mərfu).", ["إِسْمَاعِيلُ","إِبْرَاهِيمُ","نَبِيٌّ"]),
 E("أَكْرَمَ الْمُعَلِّمُ ___ فِي الْمَسْجِدِ.", ["الطَّالِبَ","الطَّالِبُ","الطَّالِبِ"], 0, "Müəllim məsciddə tələbəyə hörmət etdi.",
   "أَكْرَمَ təsirli feldir, məfulu mənsubdur: الطَّالِبَ.", ["أَكْرَمَ","طَالِبٌ"]),
 E("أَوْشَكَ ___ أَنْ يَخْرُجَ مِنَ الْبَيْتِ.", ["الْوَلَدُ","الْوَلَدَ","الْوَلَدِ"], 0, "Oğlan az qala evdən çıxacaqdı.",
   "أَوْشَكَ naqis feldir, ismi mərfudur: الْوَلَدُ; xəbəri أَنْ يَخْرُجَ cümləsidir.", ["أَوْشَكَ","وَلَدٌ"]),
 E("يُوشِكُ الطَّالِبُ أَنْ ___ الدَّرْسَ.", ["يَفْهَمَ","يَفْهَمُ","يَفْهَمْ"], 0, "Tələbə az qala dərsi başa düşəcək.",
   "أَنْ muzarini nəsb edir: يَفْهَمَ (fəthə).", ["أَوْشَكَ","أَنْ"]),
 L("أَرْسَلَ اللَّهُ رَسُولًا إِلَى قَوْمِهِ بِالْهُدَى.", ["Allah qövmünə hidayətlə bir rəsul göndərdi.","Rəsul qövmünə hidayəti öyrətdi.","Allah qövmünə yağış endirdi."], 0,
   "أَرْسَلَ IV bab felidir: «göndərdi»; məful رَسُولًا, بِالْهُدَى — hidayətlə.", ["أَرْسَلَ","رَسُولٌ","قَوْمٌ"]),
 L("يَأْمُرُ الْإِسْلَامُ بِالْإِحْسَانِ إِلَى الْوَالِدَيْنِ.", ["İslam ata-anaya yaxşılıq etməyi əmr edir.","İslam ata-ananı bazara göndərməyi əmr edir.","Ata-ana İslamı oğluna öyrətdi."], 0,
   "الْإِحْسَانِ IV babın məsdəridir (yaxşılıq); الْوَالِدَيْنِ — ata-ana.", ["إِحْسَانٌ","إِسْلَامٌ"]),
 L("لَأَخِي كِتَابٌ جَدِيدٌ فِي حَقِيبَتِهِ.", ["Həqiqətən qardaşımın çantasında yeni kitab var.","Qardaşım yeni kitabı çantasından çıxardı.","Qardaşımın çantasında köhnə kitab yoxdur."], 0,
   "Cümlə başındakı لَـ təkid bildirir («həqiqətən»); kitab çantanın içindədir (فِي).", ["أَخٌ","حَقِيبَةٌ"]),
 O("Kitabı çantadan çıxar və oxu!", ["أَخْرِجِ","الْكِتَابَ","مِنَ","الْحَقِيبَةِ","وَاقْرَأْ","أَخْرَجَ"], "أَخْرِجِ الْكِتَابَ مِنَ الْحَقِيبَةِ وَاقْرَأْ",
   "IV babın əmri أَفْعِلْ qəlibindədir və həmzə qətidir: أَخْرِجْ (əlifin yanındakı kəsrə: أَخْرِجِ الْكِتَابَ).", ["أَخْرَجَ","حَقِيبَةٌ"]),
 O("Yağış yağanda Allah yeri artıq diriltmişdir.", ["إِذَا","نَزَلَ","الْمَطَرُ","فَقَدْ","أَحْيَا","اللَّهُ","الْأَرْضَ","قَدْ"], "إِذَا نَزَلَ الْمَطَرُ فَقَدْ أَحْيَا اللَّهُ الْأَرْضَ",
   "Cavab قَدْ ilə başlayır, ona فَـ qoşulur: فَقَدْ أَحْيَا (IV bab mazisi).", ["قَدْ","أَحْيَا","مَطَرٌ"]) if False else
 O("Yağış yağanda Allah yeri artıq diriltmişdir.", ["إِذَا","نَزَلَ","الْمَطَرُ","فَقَدْ","أَحْيَا","اللَّهُ","الْأَرْضَ","قَدْ"], "إِذَا نَزَلَ الْمَطَرُ فَقَدْ أَحْيَا اللَّهُ الْأَرْضَ",
   "Cavab قَدْ ilə başlayır, ona فَـ qoşulur: فَقَدْ أَحْيَا (IV bab mazisi).", ["قَدْ","أَحْيَا","أَرْضٌ"]),
 O("Ömər ibn Xəttab güclü idi.", ["كَانَ","عُمَرُ","بْنُ","الْخَطَّابِ","قَوِيًّا","ابْنُ"], "كَانَ عُمَرُ بْنُ الْخَطَّابِ قَوِيًّا",
   "İki ad arasında ابْنُ-in əlifi düşür: بْنُ. قَوِيًّا — كَانَ-ın xəbəri, mənsubdur.", ["كَانَ","قَوِيٌّ"]),
 M({"أَحْيَا":"diriltdi","إِسْلَامٌ":"İslam, təslimiyyət","أَطْعَمَ":"yedizdirdi","أَرْسَلَ":"göndərdi"}),
 P("IV babın məsdəri","أَكْرَمَ felinin məsdəri hansıdır?",["إِكْرَامٌ","كَرِيمٌ","مُكْرِمٌ"],0,
   "IV babın məsdəri إِفْعَالٌ qəlibindədir: أَكْرَمَ → إِكْرَامٌ.", ["أَكْرَمَ"]),
 P("أَوْشَكَ-ın işlənməsi","Hansı cümlədə أَوْشَكَ düzgün işlənib?",["أَوْشَكَ الْمَطَرُ أَنْ نَزَلَ مِنَ السَّمَاءِ.","أَوْشَكَ الْمَطَرُ أَنْ يَنْزِلَ مِنَ السَّمَاءِ.","أَوْشَكَ الْمَطَرُ أَنْ يَنْزِلُ مِنَ السَّمَاءِ."],1,
   "أَوْشَكَ-ın xəbəri أَنْ + nəsb olunmuş muzaridir: أَنْ يَنْزِلَ. Mazi və ya mərfu muzari düzgün deyil.", ["أَوْشَكَ","أَنْ"]),
]
l5 = [
 C("___ اللَّهُ الْقُرْآنَ وَ___ الرَّسُولَ بِالْحَقِّ.", ["أَنْزَلَ ... أَرْسَلَ","نَزَلَ ... أَرْسَلَ","أَنْزَلَ ... رَسَلَ"], 0, "Allah Quranı endirdi və Rəsulu haqq ilə göndərdi.",
   "Hər iki fel IV babdandır: أَنْزَلَ (endirdi), أَرْسَلَ (göndərdi). نَزَلَ təsirsizdir, رَسَلَ isə belə işlənmir.", ["أَنْزَلَ","أَرْسَلَ"]),
 C("إِذَا جَاءَكَ الضَّيْفُ ___ وَأَطْعِمْهُ.", ["فَأَكْرِمْهُ","أَكْرِمْهُ","فَاكْرِمْهُ"], 0, "Qonaq sənin yanına gələndə ona hörmət et və yedizdir.",
   "Əmr cavabına فَـ qoşulur, IV babın əmrində isə həmzə qətidir (açılır): فَأَكْرِمْهُ.", ["إِذَا","أَكْرَمَ","أَطْعَمَ"]),
 C("إِنَّ الْإِسْلَامَ ___ دِينُ الرَّحْمَةِ.", ["لَهُوَ","لَهِيَ","لَنْ"], 0, "Həqiqətən İslam mərhəmət dinidir.",
   "إِنَّ-ın xəbərinə təkid üçün لَـ qoşulur: لَهُوَ. İslam (إِسْلَامٌ) müzəkkərdir, ona هُوَ uyğun gəlir.", ["إِنَّ","إِسْلَامٌ","رَحْمَةٌ"]),
 E("أَعْطَى أَخِي الْمُعَلِّمَ ___ جَدِيدًا.", ["قَلَمًا","قَلَمٌ","قَلَمٍ"], 0, "Qardaşım müəllimə yeni qələm verdi.",
   "أَعْطَى iki məful alır, ikinci məful mənsubdur: قَلَمًا.", ["أَعْطَى","قَلَمٌ"]),
 E("يُحِبُّ اللَّهُ ___.", ["الْمُحْسِنِينَ","الْمُحْسِنُونَ","الْمُحْسِنَانِ"], 0, "Allah yaxşılıq edənləri sevir.",
   "Məful cəm müzəkkər salimdirsə, mənsub halda ـِينَ ilə bitir: الْمُحْسِنِينَ.", ["يُحِبُّ","مُحْسِنٌ"]),
 E("قَرَأْتُ كِتَابًا عَنْ عُمَرَ بْنِ ___.", ["الْخَطَّابِ","الْخَطَّابُ","الْخَطَّابَ"], 0, "Ömər ibn Xəttab haqqında kitab oxudum.",
   "عَنْ-dən sonra عُمَرَ məcrurdur və بْنِ, الْخَطَّابِ eyni halı alır (məcrur).", ["عَنْ","كِتَابٌ"]),
 L("لَمُسْلِمٌ صَادِقٌ خَيْرٌ مِنْ رَجُلٍ غَنِيٍّ كَاذِبٍ.", ["Həqiqətən doğruçu müsəlman yalançı zəngin kişidən yaxşıdır.","Həqiqətən zəngin kişi doğruçu müsəlmandan yaxşıdır.","Doğruçu müsəlman zəngin olmayan kişidən pisdir."], 0,
   "لَـ təkid bildirir; خَيْرٌ مِنْ — «-dən yaxşıdır». Yalançı olan zəngin kişidir.", ["مُسْلِمٌ","خَيْرٌ","كَاذِبٌ"]),
 L("أَوْشَكَ الطَّالِبُ أَنْ يَخْرُجَ مِنَ الْغُرْفَةِ فَأَعْطَاهُ الْمُعَلِّمُ كِتَابًا.", ["Tələbə otaqdan çıxmaq üzrə idi ki, müəllim ona kitab verdi.","Tələbə otaqdan çıxdı və müəllim ona kitab verdi.","Müəllim otaqdan çıxmaq üzrə idi ki, tələbə ona kitab verdi."], 0,
   "أَوْشَكَ الطَّالِبُ أَنْ يَخْرُجَ — tələbə çıxmaq üzrədir; kitab verən isə müəllimdir (أَعْطَاهُ الْمُعَلِّمُ).", ["أَوْشَكَ","أَعْطَى"]),
 L("يَا بُنَيَّ أَسْلِمْ لِلَّهِ وَأَحْسِنْ إِلَى النَّاسِ.", ["Ey oğulcuğazım, Allaha təslim ol və insanlara yaxşılıq et.","Ey oğlum, Allaha təslim oldun və insanlara yaxşılıq etdin.","Ey oğulcuğazım, insanlardan uzaq ol və Allaha dua et."], 0,
   "أَسْلِمْ və أَحْسِنْ IV babın əmridir (həmzə qəti): «təslim ol», «yaxşılıq et».", ["أَسْلَمَ","إِحْسَانٌ"]),
 O("Kişi müsəlman olsa, ona hörmət et!", ["إِذَا","أَسْلَمَ","الرَّجُلُ","فَأَكْرِمْهُ","أَكْرِمْهُ"], "إِذَا أَسْلَمَ الرَّجُلُ فَأَكْرِمْهُ",
   "Əmr cavabı فَـ ilə başlayır: فَأَكْرِمْهُ (IV bab əmri, həmzə qəti).", ["إِذَا","أَسْلَمَ","أَكْرَمَ"]),
 O("Həqiqətən sən yaxşılıq edənsən və yalançı deyilsən.", ["لَأَنْتَ","مُحْسِنٌ","وَلَسْتَ","كَاذِبًا","مُحْسِنًا"], "لَأَنْتَ مُحْسِنٌ وَلَسْتَ كَاذِبًا",
   "لَأَنْتَ — təkid لَـ ilə; مُحْسِنٌ خəbərdir (mərfu), لَسْتَ-in xəbəri isə mənsubdur: كَاذِبًا.".replace("خəbərdir","xəbərdir"), ["مُحْسِنٌ","كَاذِبٌ"]),
 O("Ömər ibn Xəttab insanlar arasında hökm verirdi.", ["كَانَ","عُمَرُ","بْنُ","الْخَطَّابِ","يَحْكُمُ","بَيْنَ","النَّاسِ","ابْنُ"], "كَانَ عُمَرُ بْنُ الْخَطَّابِ يَحْكُمُ بَيْنَ النَّاسِ",
   "بْنُ iki ad arasında əlifsiz yazılır; كَانَ + muzari keçmişdə davam edən işi bildirir.", ["كَانَ","يَحْكُمُ","بَيْنَ"]),
 M({"أَكْرَمَ":"hörmət etdi, ikram etdi","أَوْشَكَ":"az qaldı ki","أَعْطَى":"verdi","أَخْرَجَ":"çıxartdı"}),
 P("Əlifin düşməsi","Hansı cümlədə «ibn» düzgün yazılıb?",["جَاءَ عُمَرُ ابْنُ الْخَطَّابِ.","جَاءَ عُمَرُ بْنُ الْخَطَّابِ.","جَاءَ عُمَرُ بْنِ الْخَطَّابِ."],1,
   "İki xüsusi ad arasında əlif düşür və hal birinci adla uyğun gəlir: عُمَرُ بْنُ (mərfu).", ["ابْنٌ"]),
 P("IV babın muzarisi","أَكْرَمَ felinin muzarisi hansıdır?",["يُكْرِمُ","يَكْرُمُ","يُكَرِّمُ"],0,
   "IV babın muzarisi يُفْعِلُ qəlibindədir (həmzə düşür, يُـ dammalı): يُكْرِمُ. يُكَرِّمُ II babdandır.", ["أَكْرَمَ"]),
]
LES["71"] = (l4, l5)

# ---- assemble
out = {"lessons": {}, "tr": dict(TR)}
for n, (a, b) in LES.items():
    for lvname, base, lst in (("level4", 46, a), ("level5", 61, b)):
        for i, q in enumerate(lst):
            q["id"] = f"q{n}_{base+i:02d}"
        # key order
    out["lessons"][n] = {"level4": a, "level5": b}
json.dump(out, open("../out_b3_unit5.json", "w"), ensure_ascii=False, indent=1)
print("written")
