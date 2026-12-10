import json, random
OUT = "/Users/macbook/Desktop/Lisany-agentler/scratchpad/l45/out_b2_unit5.json"
cnt = [0]
def rot(correct, wrongs):
    opts = list(wrongs); pos = cnt[0] % (len(opts)+1); cnt[0] += 1
    opts.insert(pos, correct); return opts, pos
def C(label, pr, c, w, tr, hint, focus):
    o, a = rot(c, w); d = dict(kind="choice", promptAr=pr, options=o, answer=a, tr=tr, hint=hint, focus=focus)
    if label: d["label"] = label
    return d
def E(pr, c, w, tr, hint, focus):
    o, a = rot(c, w); return dict(kind="ending", promptAr=pr, options=o, answer=a, tr=tr, hint=hint, focus=focus)
def L(pr, c, w, hint, focus):
    o, a = rot(c, w); return dict(kind="listen", promptAr=pr, options=o, answer=a, hint=hint, focus=focus)
def O(az, ans, extra, hint, focus):
    t = ans.split(" ") + extra; random.Random(ans).shuffle(t)
    return dict(kind="order", promptAz=az, options=t, orderAnswer=ans, hint=hint, focus=focus)
def P(label, az, c, w, hint, focus, ar=False):
    o, a = rot(c, w); d = dict(kind="pick", label=label, options=o, answer=a, hint=hint, focus=focus)
    d["promptAr" if ar else "promptAz"] = az; return d
def M(pairs): return dict(kind="match", pairs=pairs)

lessons = {}
def put(n, l4, l5):
    for lv, base, qs in (("level4", 46, l4), ("level5", 61, l5)):
        assert len(qs) == 15, (n, lv, len(qs))
        for i, q in enumerate(qs): q["id"] = f"q{n}_{base+i:02d}"
        lessons.setdefault(str(n), {})[lv] = [ {"id": q["id"], **{k:v for k,v in q.items() if k!="id"}} for q in qs]

# ================= 37 =================
l4 = [
C("Həmzətul-vəsl","تَشْرَبُ: ___","اِشْرَبْ",["اُشْرُبْ"],"Sən içirsən – iç!","Muzaride 2-ci kök hərfin hərəkəsi fəthədir (تَشْرَبُ), ona görə əmrdə həmzətul-vəsl kəsrə alır: اِشْرَبْ.",["يَشْرَبُ"]),
C("Həmzətul-vəsl","تَخْرُجُ: ___","اُخْرُجْ",["اِخْرُجْ"],"Sən çıxırsan – çıx!","Muzaride 2-ci kök hərfin hərəkəsi dammadır (تَخْرُجُ), ona görə əmr اُخْرُجْ kimi dammalı həmzətul-vəslə başlayır.",["يَخْرُجُ"]),
C("Kişiyə müraciət","يَا وَلَدُ، ___ الْمَاءَ.","اِشْرَبِ",["اِشْرَبْ","اِشْرَبِي","اِشْرَبُوا"],"Ey oğlan, suyu iç.","Əmrdən sonra الـ gələndə sukun kəsrəyə keçir: اِشْرَبِ الْمَاءَ. اِشْرَبِي qadına, اِشْرَبُوا isə cəmə aiddir.",["وَلَدٌ","مَاءٌ","يَشْرَبُ"]),
C("Cəmə müraciət","يَا قَوْمُ، ___ إِلَى الْمَسْجِدِ.","اِذْهَبُوا",["اِذْهَبْ","اِذْهَبِي","اِذْهَبْنَ"],"Ey qövm, məscidə gedin.","قَوْمٌ kişilərdən ibarət cəmdir, ona görə əmrə ـُوا artırılır: اِذْهَبُوا.",["قَوْمٌ","ذَهَبَ"]),
E("يَا بِنْتُ، ___ إِلَى السُّوقِ.","اِذْهَبِي",["اِذْهَبْ","اِذْهَبُوا"],"Ey qız, bazara get.","Qadın təkə müraciətdə əmrin sonuna ـِي artırılır: اِذْهَبِي.",["بِنْتٌ","سُوقٌ"]),
E("يَا بَنَاتُ، ___ الْبَابَ.","اِفْتَحْنَ",["اِفْتَحْ","اِفْتَحُوا"],"Ey qızlar, qapını açın.","Qadın cəmində əmr ـْنَ ilə bitir: اِفْتَحْنَ; ـُوا yalnız kişi cəmi üçündür.",["فَتَحَ","بَابٌ"]),
E("اِجْلِسْ فِي ___","الْغُرْفَةِ",["الْغُرْفَةُ","الْغُرْفَةَ"],"Otaqda otur.","فِي ön qoşmadır, ondan sonrakı isim məcrur olur: الْغُرْفَةِ.",["فِي","غُرْفَةٌ"]),
L("يَا بِنْتُ، اِشْرَبِي الْمَاءَ.","Ey qız, suyu iç.",["Ey qız, suyu götür.","Qız suyu içdi."],"اِشْرَبِي qadına əmrdir (iç!), keçmiş zaman «içdi» deyil.",["بِنْتٌ","مَاءٌ"]),
L("اُدْخُلُوا الْغُرْفَةَ وَاجْلِسُوا.","Otağa daxil olun və oturun.",["Otaqdan çıxın və oturun.","Otağa daxil oldular və oturdular."],"اُدْخُلُوا — «daxil olun» (cəmə əmr), اُخْرُجُوا isə «çıxın» olardı.",["دَخَلَ","غُرْفَةٌ"]),
L("يَا أَخِي، اِحْمِلِ الْكِتَابَ إِلَى الْبَيْتِ.","Ey qardaş, kitabı evə daşı.",["Ey qardaş, kitabı evdə oxu.","Qardaşım kitabı evə daşıdı."],"اِحْمِلْ «daşı» deməkdir; إِلَى «-ə» istiqamətini göstərir, fel isə əmrdir.",["أَخٌ","يَحْمِلُ"]),
O("Ey oğlan, suyu iç.","يَا وَلَدُ اِشْرَبِ الْمَاءَ",["اِشْرَبِي"],"Oğlana (kişiyə) əmr sukunlu olur, الـ-dən əvvəl isə kəsrə alır: اِشْرَبِ الْمَاءَ.",["وَلَدٌ","يَشْرَبُ"]),
O("Ey qızlar, məscidə daxil olun.","يَا بَنَاتُ اُدْخُلْنَ الْمَسْجِدَ",["اُدْخُلُوا"],"Qızlara (qadın cəmi) müraciətdə əmr ـْنَ ilə bitir: اُدْخُلْنَ.",["دَخَلَ","مَسْجِدٌ"]),
M({"اُنْظُرْ":"bax","اُسْجُدْ":"səcdə et","خُذْ":"götür","اِصْبِرْ":"səbr et"}),
P("Ərəbcəsini seç","qayıt!","اِرْجِعْ",["اُرْجُعْ","تَرْجِعُ"],"رَجَعَ-in muzarisi يَرْجِعُ (kəsrə), ona görə əmr اِرْجِعْ olur; تَرْجِعُ əmr deyil, muzaridir.",["يَرْجِعُ"]),
P("Əmri seç","Ey qardaşlar, yeyin və için!","يَا إِخْوَانُ، كُلُوا وَاشْرَبُوا",["يَا إِخْوَانُ، كُلْ وَاشْرَبْ","يَا إِخْوَانُ، كُلِي وَاشْرَبِي","يَا إِخْوَانُ، كُلْنَ وَاشْرَبْنَ"],"Kişi cəmi ـُوا alır: كُلُوا وَاشْرَبُوا. Əvvəli həmzə olan أَكَلَ-də həmzə düşür (كُلْ).",["أَكَلَ","يَشْرَبُ"]),
]
l5 = [
C("Əmr və cins","يَا أَخِي، ___ الْبَابَ. يَا أُخْتِي، ___ الْكِتَابَ.","اِفْتَحِ ... خُذِي",["اِفْتَحِي ... خُذْ","اِفْتَحْ ... خُذِي","اِفْتَحِ ... خُذْ"],"Ey qardaş, qapını aç. Ey bacım, kitabı götür.","Qardaşa sukunlu əmr (الـ-dən əvvəl kəsrə): اِفْتَحِ; bacıya ـِي: خُذِي. Variantlarda cins ya da sukun/kəsrə səhvdir.",["أَخٌ","أُخْتٌ","فَتَحَ","خُذْ"]),
C("Səbr","يَا عَبْدُ، ___ إِنَّ النَّصْرَ قَرِيبٌ.","اِصْبِرْ",["اُصْبُرْ","اِصْبِرِي","اِصْبِرُوا"],"Ey qul, səbr et, həqiqətən, zəfər yaxındır.","صَبَرَ-in muzarisi يَصْبِرُ (kəsrə) olduğundan əmr اِصْبِرْ olur, kişi təkdə sukunla.",["عَبْدٌ","نَصْرٌ","قَرِيبٌ","إِنَّ","اِصْبِرْ"]),
C("Qızlara müraciət","يَا بَنَاتُ، ___ الْكَلِمَةَ.","اُكْتُبْنَ",["اُكْتُبْ","اُكْتُبُوا","اُكْتُبِي"],"Ey qızlar, sözü yazın.","بَنَاتٌ qadın cəmidir; əmr ـْنَ ilə bitir (اُكْتُبْنَ). Digər variantlar təkə və ya kişi cəminə uyğundur.",["كَلِمَةٌ","كَتَبَ"]),
C("Mənası: «götür»","يَا أَخِي، ___ الْمِفْتَاحَ وَافْتَحِ الْبَابَ.","خُذِ",["خُذْ","خُذِي","اِئْخُذْ"],"Ey qardaş, açarı götür və qapını aç.","أَخَذَ-də həmzə düşür: خُذْ; الْمِفْتَاحَ gəlir deyə sukun kəsrəyə keçir: خُذِ. خُذِي qadına aiddir.",["مِفْتَاحٌ","خُذْ","بَابٌ"]),
E("اُدْخُلِ ___ وَاسْجُدْ لِلَّهِ.","الْمَسْجِدَ",["الْمَسْجِدُ","الْمَسْجِدِ"],"Məscidə gir və Allaha səcdə et.","اُدْخُلْ keçid felidir, məfulu mənsub olur: الْمَسْجِدَ (ön qoşma yoxdur).",["مَسْجِدٌ","دَخَلَ","اُسْجُدْ"]),
E("يَا أُمِّي، اُنْظُرِي إِلَى ___","السَّمَاءِ",["السَّمَاءُ","السَّمَاءَ"],"Ey ana, səmaya bax.","إِلَى ön qoşmadır, ondan sonra məcrur isim gəlir: السَّمَاءِ. اُنْظُرِي annəyə (qadına) əmrdir.",["سَمَاءٌ","إِلَى","اُنْظُرْ"]),
E("يَا أُخْتِي، ___ مَعَ أُمِّكِ إِلَى السُّوقِ.","اُخْرُجِي",["اُخْرُجْ","اُخْرُجُوا"],"Ey bacım, anan ilə bazara çıx.","Bacıya (qadın təkə) əmr ـِي ilə bitir: اُخْرُجِي; kişi təkdə sonu sukun olardı.",["أُخْتٌ","خَرَجَ","مَعَ"]),
L("يَا أَبِي، خُذِ الْمِفْتَاحَ وَافْتَحِ الْبَابَ.","Ey ata, açarı götür və qapını aç.",["Ey ata, açarı götür və qapını bağla.","Atam açarı götürdü və qapını açdı."],"خُذِ və اِفْتَحِ iki əmrdir; «bağla» deyil, «aç» (فَتَحَ).",["أَبٌ","فَتَحَ"]),
L("يَا إِخْوَانُ، اُنْظُرُوا إِلَى النَّهَرِ، إِنَّهُ وَاسِعٌ.","Ey qardaşlar, çaya baxın, o genişdir.",["Ey qardaşlar, dənizə baxın, o genişdir.","Qardaşlar çaya baxdılar, o genişdir."],"النَّهَرُ «çay»dır, الْبَحْرُ isə «dəniz»; اُنْظُرُوا əmrdir, keçmiş zaman deyil.",["نَهَرٌ","وَاسِعٌ"]),
L("يَا بِنْتُ، اِقْرَئِي الْكِتَابَ وَاكْتُبِي الْكَلِمَةَ.","Ey qız, kitabı oxu və sözü yaz.",["Ey qız, kitabı yaz və sözü oxu.","Ey qızlar, kitabı oxuyun və sözü yazın."],"Ardıcıllığa diqqət: اِقْرَئِي (oxu) əvvəl, اكْتُبِي (yaz) sonra; ـِي təkdir, cəm deyil.",["قَرَأَ","كَتَبَ"]),
O("Ey qızlar, kitabı oxuyun və sözü yazın.","يَا بَنَاتُ اِقْرَأْنَ الْكِتَابَ وَاكْتُبْنَ الْكَلِمَةَ",["وَاكْتُبُوا"],"Qadın cəmində hər iki əmr ـْنَ alır: اِقْرَأْنَ، وَاكْتُبْنَ.",["قَرَأَ","كَتَبَ"]),
O("Ey ata, kitabı götür və məscidə get.","يَا أَبِي خُذِ الْكِتَابَ وَاذْهَبْ إِلَى الْمَسْجِدِ",["خُذْ"],"خُذْ الـ-dən əvvəl خُذِ olur; ikinci əmr وَاذْهَبْ sukunludur.",["أَبٌ","خُذْ","اِذْهَبْ"]),
M({"اُعْبُدْ":"ibadət et","اِقْرَأْ":"oxu","اُكْتُبْ":"yaz","اِذْهَبْ":"get"}),
P("Düzgün cümləni seç","Ey qız, qapını aç.","يَا بِنْتُ، اِفْتَحِي الْبَابَ",["يَا بِنْتُ، اِفْتَحْ الْبَابَ","يَا بِنْتُ، اِفْتَحِ الْبَابَ","يَا بِنْتُ، اِفْتَحُوا الْبَابَ"],"Qıza ـِي ilə əmr verilir: اِفْتَحِي; اِفْتَحِ kişiyə, اِفْتَحُوا isə kişi cəminə aiddir.",["بِنْتٌ","فَتَحَ"]),
P("Əmr felini seç","ibadət et!","اُعْبُدْ",["اِعْبُدْ","تَعْبُدُ"],"عَبَدَ-in muzarisi يَعْبُدُ (damma), buna görə əmr dammalı həmzətul-vəslə başlayır: اُعْبُدْ.",["يَعْبُدُ"]),
]
put(37,l4,l5)

# ================= 38 =================
l4 = [
C("Qadağa","يَا وَلَدُ، لَا ___ إِلَى السُّوقِ.","تَذْهَبْ",["تَذْهَبُ","تَذْهَبَ"],"Ey oğlan, bazara getmə.","لَا النَّاهِيَة felin sonunu cəzm edir: لَا تَذْهَبْ. تَذْهَبُ isə «getmirsən» mənasını verərdi.",["لَا","ذَهَبَ"]),
C("Keçmiş inkarı","لَمْ ___ الرَّجُلُ الْبَابَ.","يَفْتَحِ",["يَفْتَحُ","يَفْتَحَ","فَتَحَ"],"Kişi qapını açmadı.","لَمْ-dən sonra fel cəzm olunur; الـ gələndə sukun kəsrəyə keçir: لَمْ يَفْتَحِ الرَّجُلُ.",["لَمْ","فَتَحَ"]),
C("Gələcək inkarı","الْبِنْتُ لَنْ ___ الْبَابَ.","تَفْتَحَ",["تَفْتَحْ","تَفْتَحُ","يَفْتَحَ"],"Qız qapını açmayacaq.","لَنْ felin sonunu fəthəyə salır: تَفْتَحَ. Fail qız (müənnəs) olduğu üçün fel تـ ilə başlayır.",["لَنْ","بِنْتٌ"]),
C("Cəmə qadağa","يَا قَوْمُ، لَا ___ مِنَ الْبَيْتِ.","تَخْرُجُوا",["تَخْرُجُونَ","تَخْرُجْ","تَخْرُجِي"],"Ey qövm, evdən çıxmayın.","لَا النَّاهِيَة cəzm etdiyi üçün تَخْرُجُونَ-dakı ن düşür: لَا تَخْرُجُوا.",["لَا","خَرَجَ"]),
E("الْبِنْتُ لَمْ ___ إِلَى الْبَيْتِ.","تَرْجِعْ",["تَرْجِعُ","تَرْجِعَ"],"Qız evə qayıtmadı.","لَمْ felə cəzm verir, sonu sukun qalır: لَمْ تَرْجِعْ. Fəthə لَنْ-ə, damma isə inkarsız muzariyə aiddir.",["لَمْ","رَجَعَ"]),
E("أَنْتُمْ لَنْ ___ إِلَى الْمَسْجِدِ.","تَذْهَبُوا",["تَذْهَبُونَ","تَذْهَبَ"],"Siz məscidə getməyəcəksiniz.","لَنْ nasb edir: ـُونَ-dakı ن düşür və ـُوا qalır. تَذْهَبَ isə «sən» (təkdə) üçündür.",["لَنْ","ذَهَبَ"]),
E("لَا تَأْكُلْ مِنَ ___","الشَّجَرَةِ",["الشَّجَرَةُ","الشَّجَرَةَ"],"Ağacdan yemə.","مِنْ ön qoşmadır, ondan sonrakı isim məcrur olur: الشَّجَرَةِ.",["مِنْ","شَجَرَةٌ","يَأْكُلُ"]),
L("لَمْ تَدْخُلِ الْبِنْتُ الْغُرْفَةَ.","Qız otağa girmədi.",["Qız otağa girməyəcək.","Qız otağa girmir."],"لَمْ + cəzm olunmuş fel keçmiş zamanın inkarıdır; gələcək üçün لَنْ lazım olardı.",["لَمْ","دَخَلَ"]),
L("لَنْ يَخْرُجَ الْوَلَدُ مِنَ الْبَيْتِ.","Oğlan evdən çıxmayacaq.",["Oğlan evdən çıxmadı.","Oğlan evdən çıxmır."],"Sonu fəthəli يَخْرُجَ və لَنْ gələcək inkarını göstərir.",["لَنْ","خَرَجَ"]),
L("قَدْ خَرَجَ الْمَلِكُ مِنَ الْقَصْرِ.","Padşah artıq saraydan çıxdı.",["Padşah saraydan çıxmadı.","Padşah saraya girməyəcək."],"قَدْ + keçmiş fel «artıq» mənası verir; inkar yoxdur.",["قَدْ","مَلِكٌ"]),
O("Oğlan sözü yazmadı.","الْوَلَدُ لَمْ يَكْتُبِ الْكَلِمَةَ",["يَكْتُبُ"],"لَمْ cəzm edir, الـ gələndə sukun kəsrəyə keçir: يَكْتُبِ الْكَلِمَةَ.",["لَمْ","كَتَبَ"]),
O("Siz məscidə getməyin.","لَا تَذْهَبُوا إِلَى الْمَسْجِدِ",["تَذْهَبُونَ"],"Qadağada ن düşür: لَا تَذْهَبُوا. تَذْهَبُونَ qadağa yox, xəbərdir («gedirsiniz»).",["لَا","ذَهَبَ"]),
M({"لَمْ":"-mədi (keçmiş inkarı)","لَنْ":"-mayacaq (gələcək inkarı)","قَدْ":"artıq","تَحْزَنْ":"qüssələnmə"}),
P("Gələcək inkarını seç","Qız getməyəcək.","لَنْ تَذْهَبَ الْبِنْتُ",["لَمْ تَذْهَبِ الْبِنْتُ","لَا تَذْهَبُ الْبِنْتُ"],"«Getməyəcək» gələcək inkarıdır — لَنْ + fəthəli fel. لَمْ keçmişi inkar edir.",["لَنْ","ذَهَبَ"]),
P("Cəzm formasını seç","Mən oxumadım.","لَمْ أَقْرَأْ",["لَنْ أَقْرَأَ","لَا أَقْرَأُ"],"«Oxumadım» keçmiş inkardır: لَمْ + cəzm olunmuş أَقْرَأْ.",["لَمْ","قَرَأَ"]),
]
l5 = [
C("İki ədat","الْوَلَدُ ___ يَذْهَبْ إِلَى السُّوقِ وَالْبِنْتُ ___ تَدْخُلَ الْبَيْتَ.","لَمْ ... لَنْ",["لَنْ ... لَمْ","لَمْ ... لَمْ","لَنْ ... لَنْ"],"Oğlan bazara getmədi, qız isə evə girməyəcək.","يَذْهَبْ sukunludur — لَمْ; تَدْخُلَ fəthəlidir — لَنْ. Hər ədat öz hərəkəsini tələb edir.",["لَمْ","لَنْ"]),
C("Qadağa","___ تَحْزَنْ، إِنَّ اللَّهَ مَعَنَا.","لَا",["لَنْ","قَدْ"],"Qüssələnmə, həqiqətən, Allah bizimlədir.","«Qüssələnmə!» qadağadır: لَا + cəzm (تَحْزَنْ). لَنْ fəthə, قَدْ isə marfu fel tələb edir.",["لَا","تَحْزَنْ","مَعَ"]),
C("Qadın təkdə","أَنْتِ لَمْ ___ الْبَيْتَ.","تَدْخُلِي",["تَدْخُلِينَ","تَدْخُلْ","تَدْخُلُوا"],"Sən (qadın) evə girmədin.","أَنْتِ üçün muzari تَدْخُلِينَ-dir; لَمْ cəzm etdiyi üçün ن düşür: تَدْخُلِي.",["أَنْتِ","لَمْ"]),
C("Qadağa","يَا وَلَدُ، لَا ___ بِاللَّهِ.","تُشْرِكْ",["تُشْرِكُ","تُشْرِكَ"],"Ey oğul, Allaha şərik qoşma.","لَا النَّاهِيَة ilə fel sukunlu olur: لَا تُشْرِكْ. Damma xəbər («şərik qoşursan»), fəthə isə لَنْ-ə aiddir.",["لَا","تُشْرِكْ"]),
E("هَذَا الرَّجُلُ الَّذِي لَمْ ___ الْكِتَابَ.","يَقْرَأِ",["يَقْرَأُ","يَقْرَأَ"],"Bu, kitabı oxumayan kişidir.","لَمْ-dən sonra fel cəzm olunur; ardınca الـ gəldiyi üçün sukun kəsrəyə dəyişir: يَقْرَأِ الْكِتَابَ.",["الَّذِي","لَمْ","قَرَأَ"]),
E("لَا تَقْهَرِ ___","الضَّعِيفَ",["الضَّعِيفُ","الضَّعِيفِ"],"Zəifi əzmə.","تَقْهَرْ keçid felidir, məfulu mənsub olur: الضَّعِيفَ.",["تَقْهَرْ","ضَعِيفٌ"]),
E("لَنْ يَذْهَبَ الْقَوْمُ إِلَى ___","الْمَدِينَةِ",["الْمَدِينَةُ","الْمَدِينَةَ"],"Qövm şəhərə getməyəcək.","إِلَى-dən sonra isim məcrur olur: الْمَدِينَةِ; fəthəli يَذْهَبَ isə لَنْ-dən gəlir.",["لَنْ","مَدِينَةٌ","إِلَى"]),
L("لَا تَنْهَرْ أَبَاكَ وَلَا تَقْهَرْ أُمَّكَ.","Atanı azarlama, anani xor görmə.",["Atan səni azarlamır, anan səni xor görmür.","Atanı azarlamadın, ananı da xor görmədin."],"Hər iki لَا qadağa ədatıdır (sukunlu تَنْهَرْ، تَقْهَرْ), xəbər cümləsi deyil.",["تَنْهَرْ","تَقْهَرْ"]),
L("إِنَّ الْقَوْمَ لَنْ يَذْهَبُوا إِلَى السُّوقِ وَلَمْ يَدْخُلُوا الْمَدِينَةَ.","Həqiqətən, qövm bazara getməyəcək və şəhərə girmədi.",["Həqiqətən, qövm bazara getmədi və şəhərə girməyəcək.","Həqiqətən, qövm bazara getmir və şəhərə girmir."],"Birinci hissə لَنْ (gələcək inkarı), ikinci hissə لَمْ (keçmiş inkarı) ilədir.",["لَنْ","لَمْ","إِنَّ"]),
L("يَا أُخْتِي، لَا تَدْخُلِي الْغُرْفَةَ، إِنَّ فِيهَا نَارًا.","Ey bacım, otağa girmə, orada od var.",["Ey bacım, otağa gir, orada od var.","Bacım otağa girmədi, orada od var."],"لَا تَدْخُلِي qadına qadağadır; لَا olmasa «gir» mənası çıxardı.",["لَا","نَارٌ","فِيهَا"]),
O("Qız sözü yazmadı və kitabı oxumadı.","الْبِنْتُ لَمْ تَكْتُبِ الْكَلِمَةَ وَلَمْ تَقْرَأِ الْكِتَابَ",["تَقْرَأُ"],"Hər iki felin əvvəlində لَمْ var, sonu cəzm olunur; الـ gəldiyi üçün kəsrə: تَكْتُبِ، تَقْرَأِ.",["لَمْ","كَتَبَ","قَرَأَ"]),
O("Qövm bazara getməyəcək.","الْقَوْمُ لَنْ يَذْهَبُوا إِلَى السُّوقِ",["يَذْهَبُونَ"],"لَنْ-dən sonra ـُونَ-un ن-i düşür: يَذْهَبُوا; يَذْهَبُونَ olsaydı cümlə səhv olardı.",["لَنْ","قَوْمٌ"]),
M({"تَنْهَرْ":"qovma, azarlama","تُشْرِكْ":"şərik qoşma","تَقْهَرْ":"xor görmə, əzmə","تَقْرَبُوا":"yaxınlaşmayın"}),
P("Düzgün cümləni seç","Sən (qadın) məscidə getməyəcəksən.","لَنْ تَذْهَبِي إِلَى الْمَسْجِدِ",["لَنْ تَذْهَبَ إِلَى الْمَسْجِدِ","لَنْ تَذْهَبِينَ إِلَى الْمَسْجِدِ","لَمْ تَذْهَبِي إِلَى الْمَسْجِدِ"],"Qadın təkdə لَنْ ilə ن düşür: تَذْهَبِي. تَذْهَبَ kişiyə, لَمْ isə keçmişə aiddir.",["لَنْ","ذَهَبَ"]),
P("Qadağanı seç","Qapını açmayın!","لَا تَفْتَحُوا الْبَابَ",["لَا تَفْتَحُونَ الْبَابَ","لَمْ تَفْتَحُوا الْبَابَ","لَنْ تَفْتَحُوا الْبَابَ"],"Qadağa üçün لَا + ن-siz cəzm forması gərəkdir: تَفْتَحُوا. تَفْتَحُونَ isə «açırsınız» deməkdir.",["لَا","فَتَحَ"]),
]
put(38,l4,l5)

# ================= 39 =================
l4 = [
C("Kişi cinsi","هَذَا جَمَلٌ ___.","أَصْفَرُ",["صَفْرَاءُ","صَفْرَاءَ"],"Bu sarı bir dəvədir.","جَمَلٌ müzəkkərdir, sifət də kişi cinsində أَصْفَرُ olur; صَفْرَاءُ qadın formasıdır.",["جَمَلٌ","أَصْفَرُ"]),
C("Qadın cinsi","تِلْكَ سَفِينَةٌ ___.","صَفْرَاءُ",["أَصْفَرُ","صَفْرَاءَ"],"O sarı bir gəmidir.","سَفِينَةٌ müənnəsdir, sifət فَعْلَاءُ vəzninə düşür: صَفْرَاءُ; خəbər marfudur, ـَ yox.",["سَفِينَةٌ","تِلْكَ"]),
C("Cəm","ثِيَابُ الْبِنْتِ ___.","خُضْرٌ",["أَخْضَرُ","خُضْرًا"],"Qızın geyimləri yaşıldır.","Rəngin cəmi فُعْلٌ vəznindədir: خُضْرٌ; xəbər marfu olduğu üçün tənvin ـٌ ilə.",["أَخْضَرُ","خُضْرٌ"]),
C("إِنَّ-nin xəbəri","إِنَّ السَّفِينَةَ ___.","بَيْضَاءُ",["بَيْضَاءَ","أَبْيَضُ","بِيضٌ"],"Gəmi ağdır.","إِنَّ-nin xəbəri marfudur, فَعْلَاءُ qeyri-münsərif olduğu üçün ـُ alır (tənvinsiz): بَيْضَاءُ; سَفِينَةٌ müənnəsdir.",["إِنَّ","سَفِينَةٌ","بَيْضَاءُ"]),
E("تِلْكَ سَاعَةٌ ___","صَفْرَاءُ",["صَفْرَاءٌ","صَفْرَاءَ"],"O sarı bir saatdır.","صَفْرَاءُ qeyri-münsərifdir — tənvin almır, nominativdə ـُ ilə bitir.",["سَاعَةٌ","صَفْرَاءُ"]),
E("هَذَا حِمَارٌ ___","أَسْوَدُ",["أَسْوَدٌ","أَسْوَدَ"],"Bu qara bir eşşəkdir.","أَسْوَدُ də (أَفْعَلُ) qeyri-münsərifdir: tənvinsiz ـُ ilə bitir, xəbər kimi marfudur.",["حِمَارٌ","أَسْوَدُ"]),
E("ثِيَابُ الرَّجُلِ ___","سُودٌ",["سُودًا","سُودٍ"],"Kişinin geyimləri qaradır.","Cəm فُعْلٌ isim kimi tənvin alır; خəbər marfu olduğuna görə ـٌ: سُودٌ.",["أَسْوَدُ","سُودٌ"]),
L("الشَّجَرَةُ خَضْرَاءُ وَالْوَرَقَةُ صَفْرَاءُ.","Ağac yaşıldır, yarpaq isə sarıdır.",["Ağac sarıdır, yarpaq isə yaşıldır.","Ağaclar yaşıldır, yarpaqlar sarıdır."],"خَضْرَاءُ yaşıl, صَفْرَاءُ sarıdır; rənglərin sırasına və təkliyə diqqət et.",["شَجَرَةٌ","أَخْضَرُ"]),
L("لَيْسَ الْجَمَلُ أَسْوَدَ، إِنَّهُ أَبْيَضُ.","Dəvə qara deyil, o ağdır.",["Dəvə qaradır, o ağ deyil.","Dəvə qara deyildi, o ağdır."],"لَيْسَ inkar edir: أَسْوَدَ — qara deyil; إِنَّهُ أَبْيَضُ — o ağdır.",["جَمَلٌ","أَبْيَضُ"]),
L("أَيْنَ الْقَلَمُ الْأَحْمَرُ؟","Qırmızı qələm haradadır?",["Qara qələm haradadır?","Qırmızı qələm necədir?"],"أَيْنَ «haradadır» deməkdir, الْأَحْمَرُ isə qırmızıdır.",["أَيْنَ","أَحْمَرُ"]),
O("Bu qara gəmidir.","هَذِهِ سَفِينَةٌ سَوْدَاءُ",["أَسْوَدُ"],"هَذِهِ müənnəs işarədir, sifət də qadın forması (سَوْدَاءُ) olmalıdır.",["هَذِهِ","سَفِينَةٌ"]),
O("Şəhərin qapısı ağdır.","بَابُ الْمَدِينَةِ أَبْيَضُ",["بَيْضَاءُ"],"بَابٌ müzəkkərdir, ona görə sifət أَبْيَضُ olur, بَيْضَاءُ yox.",["بَابٌ","مَدِينَةٌ","أَبْيَضُ"]),
M({"أَبْيَضُ":"ağ","أَسْوَدُ":"qara","أَخْضَرُ":"yaşıl","أَحْمَرُ":"qırmızı"}),
P("Qadın formasını seç","sarı (qadın cinsi)","صَفْرَاءُ",["أَصْفَرُ","صُفْرٌ"],"Qadın forması أَفْعَلُ → فَعْلَاءُ: أَصْفَرُ → صَفْرَاءُ.",["أَصْفَرُ","صَفْرَاءُ"]),
P("Cəmini seç","أَخْضَرُ","خُضْرٌ",["خَضْرَاءُ","حُمْرٌ"],"Cəm فُعْلٌ vəznindədir: أَخْضَرُ → خُضْرٌ; حُمْرٌ qırmızının cəmidir.",["أَخْضَرُ","خُضْرٌ"],ar=True),
]
l5 = [
C("İki rəng","هَذَا بَابٌ ___ وَهَذِهِ سَاعَةٌ ___.","أَبْيَضُ ... سَوْدَاءُ",["بَيْضَاءُ ... أَسْوَدُ","أَبْيَضُ ... أَسْوَدُ","بَيْضَاءُ ... سَوْدَاءُ"],"Bu ağ qapıdır, bu isə qara saatdır.","بَابٌ müzəkkər (أَبْيَضُ), سَاعَةٌ müənnəs (سَوْدَاءُ) — hər sifət öz ismi ilə cinsdə uyğunlaşır.",["بَابٌ","سَاعَةٌ","أَبْيَضُ"]),
C("لَيْسَ-in xəbəri","لَيْسَ الْجَمَلُ ___.","أَبْيَضَ",["أَبْيَضُ","بَيْضَاءَ","بَيْضَاءُ"],"Dəvə ağ deyil.","لَيْسَ-in xəbəri mənsubdur: أَبْيَضَ (qeyri-münsərif olduğu üçün tənvinsiz ـَ); جَمَلٌ müzəkkərdir.",["لَيْسَ","جَمَلٌ","أَبْيَضُ"]),
C("إِنَّ və cəm","إِنَّ ثِيَابَ الْمَلِكِ ___.","زُرْقٌ",["زُرْقًا","زُرْقٍ","أَزْرَقُ"],"Padşahın geyimləri mavidir.","إِنَّ-nin xəbəri marfudur; rəng cəmi (زُرْقٌ) isim kimi tənvin alır. أَزْرَقُ təkdir, ثِيَابٌ cəm.",["إِنَّ","زُرْقٌ"]),
C("Qadın cinsi","الْبَحْرُ أَزْرَقُ وَالسَّمَاءُ ___.","زَرْقَاءُ",["أَزْرَقُ","زُرْقٌ","زَرْقَاءَ"],"Dəniz mavidir, səma da mavidir.","سَمَاءٌ müənnəsdir, sifət فَعْلَاءُ vəznindədir: زَرْقَاءُ (xəbər marfu, tənvinsiz).",["بَحْرٌ","سَمَاءٌ","زُرْقٌ"]),
E("الشَّمْسُ صَفْرَاءُ وَالْقَمَرُ ___","أَبْيَضُ",["أَبْيَضَ","أَبْيَضٌ"],"Günəş sarıdır, ay isə ağdır.","قَمَرٌ müzəkkərdir, xəbər marfudur; أَبْيَضُ qeyri-münsərif olduğu üçün tənvin almır.",["شَمْسٌ","قَمَرٌ","أَبْيَضُ"]),
E("هَذَا الْبَابُ لَيْسَ ___","أَسْوَدَ",["أَسْوَدُ","أَسْوَدٍ"],"Bu qapı qara deyil.","لَيْسَ-dən sonra xəbər mənsub olur: أَسْوَدَ (tənvinsiz).",["لَيْسَ","أَسْوَدُ"]),
E("إِنَّ النَّارَ ___","حَمْرَاءُ",["حَمْرَاءَ","حَمْرَاءٌ"],"Həqiqətən, od qırmızıdır.","إِنَّ ismi mənsub edir (النَّارَ), xəbəri isə marfudur: حَمْرَاءُ — tənvinsiz.",["إِنَّ","نَارٌ","أَحْمَرُ"]),
L("إِنَّ الْبَحْرَ أَزْرَقُ وَالشَّجَرَةَ خَضْرَاءُ.","Həqiqətən, dəniz mavidir, ağac isə yaşıldır.",["Həqiqətən, dəniz yaşıldır, ağac isə mavidir.","Dəniz mavi deyil, ağac yaşıl deyil."],"أَزْرَقُ — mavi (dəniz), خَضْرَاءُ — yaşıl (ağac); inkar yoxdur.",["بَحْرٌ","شَجَرَةٌ"]),
L("ثِيَابُ الرَّجُلِ بِيضٌ وَثِيَابُ الْمَرْأَةِ سُودٌ.","Kişinin geyimləri ağ, qadının geyimləri qaradır.",["Kişinin geyimləri qara, qadının geyimləri ağdır.","Kişinin geyimləri qırmızı, qadının geyimləri qaradır."],"بِيضٌ ağların, سُودٌ qaraların cəmidir; birincisi kişiyə, ikincisi qadına aiddir.",["بِيضٌ","سُودٌ"]),
L("لَيْسَتِ السَّاعَةُ حَمْرَاءَ، هِيَ صَفْرَاءُ.","Saat qırmızı deyil, sarıdır.",["Saat qırmızıdır, sarı deyil.","Saatlar qırmızı deyil, sarıdır."],"لَيْسَتِ — «deyil»; حَمْرَاءَ — qırmızı, صَفْرَاءُ — sarı; hər ikisi təkdir.",["سَاعَةٌ","صَفْرَاءُ"]),
O("Padşahın sarayı ağdır.","قَصْرُ الْمَلِكِ أَبْيَضُ",["بَيْضَاءُ"],"قَصْرٌ müzəkkərdir, deməli xəbər أَبْيَضُ olur, بَيْضَاءُ yox.",["قَصْرٌ","مَلِكٌ","أَبْيَضُ"]),
O("Qadının geyimləri qaradır.","ثِيَابُ الْمَرْأَةِ سُودٌ",["أَسْوَدُ"],"Geyimlər cəmdir, rəng də cəmdə olur: سُودٌ; təkdə أَسْوَدُ uyğun gəlməz.",["امْرَأَةٌ","سُودٌ"]),
M({"بَيْضَاءُ":"ağ (qadın cinsi)","صَفْرَاءُ":"sarı (qadın cinsi)","بِيضٌ":"ağlar (cəm)","حُمْرٌ":"qırmızılar (cəm)"}),
P("Düzgün cümləni seç","Bu sarı bir ağacdır.","هَذِهِ شَجَرَةٌ صَفْرَاءُ",["هَذِهِ شَجَرَةٌ أَصْفَرُ","هَذَا شَجَرَةٌ صَفْرَاءُ","هَذَا شَجَرَةٌ أَصْفَرُ"],"شَجَرَةٌ müənnəsdir: işarə هَذِهِ, sifət صَفْرَاءُ — hər ikisi qadın cinsindədir.",["شَجَرَةٌ","هَذِهِ","صَفْرَاءُ"]),
P("Ərəbcəsini seç","mavilər (cəm)","زُرْقٌ",["أَزْرَقُ","زَرْقَاءُ"],"Cəm فُعْلٌ vəznindədir: زُرْقٌ; أَزْرَقُ kişi, زَرْقَاءُ qadın təkidir.",["زُرْقٌ"]),
]
put(39,l4,l5)

# ================= 40 =================
l4 = [
C("أَنْ-dən sonra fel","يُرِيدُ الرَّجُلُ أَنْ ___ الْمَسْجِدَ.","يَدْخُلَ",["يَدْخُلُ","يَدْخُلْ"],"Kişi məscidə girmək istəyir.","أَنْ muzarini nasb edir: damma fəthəyə dəyişir — يَدْخُلَ. Sukun (يَدْخُلْ) لَمْ-ə aiddir.",["يُرِيدُ","أَنْ","رَجُلٌ"]),
C("ن düşür","هُمْ يُرِيدُونَ أَنْ ___ الْبَابَ.","يَفْتَحُوا",["يَفْتَحُونَ","يَفْتَحَ","يَفْتَحْ"],"Onlar qapını açmaq istəyirlər.","أَنْ-dən sonra يَفْتَحُونَ-dakı ن düşür: يَفْتَحُوا. Tək يَفْتَحَ isə «o» üçündür.",["أَنْ","فَتَحَ"]),
C("Nasb ədatı","أُرِيدُ ___ أَكْتُبَ كَلِمَةً.","أَنْ",["لَمْ","قَدْ"],"Bir söz yazmaq istəyirəm.","İstək felindən sonra fel «-mək» mənasında أَنْ ilə bağlanır; لَمْ və قَدْ burada uyğun deyil.",["أُرِيدُ","أَنْ"]),
C("Qorxu","الْوَلَدُ يَخَافُ أَنْ ___ إِلَى الْبَيْتِ.","يَرْجِعَ",["يَرْجِعُ","يَرْجِعْ","رَجَعَ"],"Oğlan evə qayıtmaqdan qorxur.","يَخَافُ qorxu felidir; ardınca أَنْ + nasb olunmuş muzari gəlir: يَرْجِعَ.",["يَخَافُ","أَنْ","رَجَعَ"]),
E("أَتُرِيدُ أَنْ ___ الْمَاءَ؟","تَشْرَبَ",["تَشْرَبُ","تَشْرَبْ"],"Su içmək istəyirsən?","أَنْ-dən sonra فعل مضارع fəthə alır: تَشْرَبَ. Sual həmzəsi (أَ) cümləni dəyişmir.",["أَنْ","يَشْرَبُ","مَاءٌ"]),
E("يَنْبَغِي لِلْوَلَدِ أَنْ ___","يَقْرَأَ",["يَقْرَأُ","يَقْرَأْ"],"Oğlanın oxuması lazımdır.","يَنْبَغِي də أَنْ-dən sonra nasb olunmuş fel gətirir: أَنْ يَقْرَأَ.",["يَنْبَغِي","وَلَدٌ","يَقْرَأُ"]),
E("الْمَرْأَةُ تُرِيدُ أَنْ ___ إِلَى السُّوقِ.","تَذْهَبَ",["تَذْهَبُ","تَذْهَبْ"],"Qadın bazara getmək istəyir.","أَنْ felin sonunu fəthəyə salır: تَذْهَبَ. Fail müənnəs olduğu üçün fel تـ ilə başlayır.",["أَنْ","امْرَأَةٌ","ذَهَبَ"]),
L("أُرِيدُ أَنْ أَقْرَأَ الْكِتَابَ الْجَدِيدَ.","Yeni kitabı oxumaq istəyirəm.",["Yeni kitabı oxudum.","Yeni kitabı oxumaq istəmirəm."],"أُرِيدُ أَنْ = «istəyirəm ki / -mək istəyirəm»; inkar ədatı yoxdur.",["أُرِيدُ","قَرَأَ"]),
L("لَا يَسْتَطِيعُ الْوَلَدُ أَنْ يَحْمِلَ الْحَجَرَ.","Oğlan daşı daşıya bilmir.",["Oğlan daşı daşımaq istəyir.","Oğlan daşı daşıya bilmədi."],"لَا يَسْتَطِيعُ — «bacarmır»; keçmiş zaman üçün başqa forma lazım olardı.",["يَسْتَطِيعُ","حَجَرٌ"]),
L("يَنْبَغِي أَنْ تَذْهَبِي إِلَى الْمَدِينَةِ.","Sən (qadın) şəhərə getməlisən.",["Sən (qadın) şəhərə getməyəcəksən.","Sən (qadın) şəhərə gedirsən."],"يَنْبَغِي أَنْ — «lazımdır/yaraşır» mənasındadır; qadına ـِي ilə müraciət olunur.",["يَنْبَغِي","مَدِينَةٌ"]),
O("Kitabı oxumaq istəyirəm.","أُرِيدُ أَنْ أَقْرَأَ الْكِتَابَ",["أَقْرَأُ"],"أَنْ-dən sonra أَقْرَأُ nasb olunur: أَقْرَأَ.",["أُرِيدُ","أَنْ","قَرَأَ"]),
O("Evdən çıxmaq istəmirik.","لَا نُرِيدُ أَنْ نَخْرُجَ مِنَ الْبَيْتِ",["نَخْرُجُ"],"Inkar لَا نُرِيدُ-in əvvəlində durur; نَخْرُجَ isə أَنْ-dən sonra fəthə alır.",["لَا","أَنْ","خَرَجَ"]),
M({"أَنْ":"ki; -mək (məsdər ədatı)","يُرِيدُ":"istəyir","يَنْبَغِي":"lazımdır, yaraşır","أَخَافُ":"qorxuram"}),
P("Düzgün cümləni seç","Evə qayıtmaq istəyirik.","نُرِيدُ أَنْ نَرْجِعَ إِلَى الْبَيْتِ",["نُرِيدُ أَنْ نَرْجِعُ إِلَى الْبَيْتِ","نُرِيدُ أَنْ نَرْجِعْ إِلَى الْبَيْتِ","نُرِيدُ نَرْجِعَ إِلَى الْبَيْتِ"],"Düzgün qaydada أَنْ yazılır və fel fəthəli olur: أَنْ نَرْجِعَ.",["أَنْ","رَجَعَ"]),
P("Düzgün cümləni seç","Siz çıxmaq istəyirsiniz.","تُرِيدُونَ أَنْ تَخْرُجُوا",["تُرِيدُونَ أَنْ تَخْرُجُونَ","تُرِيدُونَ أَنْ تَخْرُجَ","تُرِيدُونَ أَنْ تَخْرُجْ"],"«Siz» üçün أَنْ-dən sonra ن düşür və ـُوا qalır: تَخْرُجُوا.",["أَنْ","خَرَجَ"]),
]
l5 = [
C("İnkar + nasb","أَنَا ___ أَسْتَطِيعُ أَنْ ___ هَذَا الْحَجَرَ.","لَا ... أَحْمِلَ",["لَا ... أَحْمِلُ","لَنْ ... أَحْمِلَ","لَا ... أَحْمِلْ"],"Mən bu daşı daşıya bilmirəm.","أَسْتَطِيعُ-un inkarı sadəcə لَا-dır (fel marfu qalır); ikinci fel isə أَنْ-dən sonra nasb olunur: أَحْمِلَ.",["أَنْ","يَحْمِلُ","لَا"]),
C("Quran","يُرِيدُ اللَّهُ أَنْ ___ عَنْكُمْ.","يُخَفِّفَ",["يُخَفِّفُ","يُخَفِّفْ"],"Allah sizdən (yükü) yüngülləşdirmək istəyir.","أَنْ felin sonunu fəthəyə salır: يُخَفِّفَ. Damma sadə xəbər, sukun isə cəzm formasıdır.",["يُرِيدُ","أَنْ","يُخَفِّفُ","عَنْ"]),
C("ن düşür","الْمُسْلِمُونَ يُرِيدُونَ أَنْ ___ لِلَّهِ.","يَسْجُدُوا",["يَسْجُدُونَ","يَسْجُدَ","يَسْجُدْ"],"Müsəlmanlar Allaha səcdə etmək istəyirlər.","Cəm fail üçün nasbda ـُونَ → ـُوا: يَسْجُدُوا. يَسْجُدَ isə təkdə olardı.",["مُسْلِمٌ","يَسْجُدُ","أَنْ"]),
C("Fel uyğunluğu","الْمَرْأَةُ ___ أَنْ تَدْخُلَ الْبَيْتَ.","تُرِيدُ",["يُرِيدُ","أُرِيدُ","نُرِيدُ"],"Qadın evə girmək istəyir.","Fail الْمَرْأَةُ müənnəsdir, ona görə istək feli də تُرِيدُ olmalıdır; ardınca أَنْ تَدْخُلَ gəlir.",["امْرَأَةٌ","يُرِيدُ","أَنْ"]),
E("أَنْتُمْ لَا تَسْتَطِيعُونَ أَنْ ___ الْحَجَرَ.","تَحْمِلُوا",["تَحْمِلُونَ","تَحْمِلَ"],"Siz daşı daşıya bilmirsiniz.","أَنْ-dən sonra أَنْتُمْ üçün فعل ـُوا ilə bitir (ن düşür): تَحْمِلُوا.",["أَنْتُمْ","يَسْتَطِيعُ","يَحْمِلُ"]),
E("يَنْبَغِي لَكُمْ أَنْ ___ رَبَّكُمْ.","تَعْبُدُوا",["تَعْبُدُونَ","تَعْبُدَ"],"Sizə Rəbbinizə ibadət etmək yaraşır.","لَكُمْ cəm xitabdır; أَنْ-dən sonra فعل ـُوا alır: تَعْبُدُوا.",["يَنْبَغِي","رَبٌّ","يَعْبُدُ"]),
E("أُرِيدُ أَنْ أَنْظُرَ إِلَى ___","الْقَمَرِ",["الْقَمَرَ","الْقَمَرُ"],"Aya baxmaq istəyirəm.","إِلَى-dən sonra isim məcrur olur: الْقَمَرِ; أَنْظُرَ isə أَنْ-ə görə fəthəlidir.",["إِلَى","قَمَرٌ","يَنْظُرُ"]),
L("لَنْ أَسْتَطِيعَ أَنْ أَذْهَبَ إِلَى الْمَدِينَةِ.","Şəhərə gedə bilməyəcəyəm.",["Şəhərə gedə bilmədim.","Şəhərə getmək istəyirəm."],"لَنْ + أَسْتَطِيعَ gələcək inkarıdır (bacarmayacağam).",["لَنْ","يَسْتَطِيعُ"]),
L("وَاللَّهُ يُرِيدُ أَنْ يَتُوبَ عَلَيْكُمْ.","Allah sizin tövbənizi qəbul etmək istəyir.",["Allah sizi cəzalandırmaq istəyir.","Allah sizin tövbənizi qəbul etdi."],"يَتُوبُ عَلَى — tövbəni qəbul edir; يُرِيدُ أَنْ isə «istəyir» deməkdir, keçmiş zaman deyil.",["يَتُوبُ","يُرِيدُ"]),
L("الْمَرْأَةُ تَخَافُ أَنْ تَدْخُلَ الْغُرْفَةَ.","Qadın otağa girməkdən qorxur.",["Qadın otağa girmək istəyir.","Qadın otağa girməkdən qorxmur."],"تَخَافُ — «qorxur»; inkar لَا olmadığı üçün «qorxmur» səhvdir.",["يَخَافُ","غُرْفَةٌ"]),
O("Siz bazara getmək istəyirsiniz?","أَتُرِيدُونَ أَنْ تَذْهَبُوا إِلَى السُّوقِ؟",["تَذْهَبُونَ"],"أَنْ-dən sonra ـُونَ → ـُوا: تَذْهَبُوا; sual həmzəsi (أَ) isə feldən əvvəl yazılır.",["أَنْ","ذَهَبَ"]),
O("Mən evdən çıxmağa qorxuram.","أَخَافُ أَنْ أَخْرُجَ مِنَ الْبَيْتِ",["أَخْرُجُ"],"Qorxu fellərindən sonra أَنْ gəlir, fel fəthə alır: أَخْرُجَ.",["أَخَافُ","أَنْ","بَيْتٌ"]),
M({"يَسْتَطِيعُ":"bacarır, gücü çatır","يَتُوبُ":"tövbə edir","يَهْدِي":"doğru yola yönəldir","يُخَفِّفُ":"yüngülləşdirir"}),
P("Düzgün cümləni seç","Sən (qadın) getmək istəmirsən.","لَا تُرِيدِينَ أَنْ تَذْهَبِي",["لَا تُرِيدِينَ أَنْ تَذْهَبِينَ","لَا تُرِيدِينَ أَنْ تَذْهَبَ","لَا تُرِيدُ أَنْ تَذْهَبِي"],"Qadına həm istək feli (تُرِيدِينَ), həm nasb (تَذْهَبِي) ـِي ilə uyğunlaşır.",["أَنْ","ذَهَبَ"]),
P("Qadağanı seç","Qapını açma!","لَا تَفْتَحِ الْبَابَ",["لَا تَفْتَحُ الْبَابَ","لَنْ تَفْتَحَ الْبَابَ","أَنْ تَفْتَحَ الْبَابَ"],"Qadağa لَا النَّاهِيَة + cəzm forması ilə verilir: لَا تَفْتَحِ (الـ-dən əvvəl kəsrə).",["لَا","فَتَحَ"]),
]
put(40,l4,l5)

# ============ tr for old ============
T = {}
def addtr(n, ids, texts):
    assert len(ids)==len(texts)
    for i,t in zip(ids,texts): T[f"q{n}_{i:02d}"]=t
r = lambda a,b: list(range(a,b+1))
ids37 = r(1,7)+r(16,22)+r(31,37)
addtr(37, ids37, ["Bir söz yaz.","Sən gedirsən – get!","Sən yazırsan – yaz!","Ey Əhməd, evə get.","Ey Fatimə, yaz.","Ey qardaşlar, baxın.","Ey qızlar, səbr edin.",
 "Sən daxil olursan – daxil ol!","Sən səcdə edirsən – səcdə et!","Ey qövm, Rəbbinizə ibadət edin.","Sən götürürsən – götür!","Ey Məryəm, oxu.","Ey qardaşlar, gedin.","Ey oğlan, bax.",
 "Ey ata, mənimlə məscidə get.","Ey ana, qapını aç.","Ey qövm, Allaha səcdə edin.","Siz gedirsiniz – gedin!","Ey oğlan, kitabı oxu.","Ey kişi, aya bax.","Səbr et, həqiqətən, Allah bağışlayandır."])
addtr(38, ids37, ["Yazma!","Oğlan getmədi.","Oğlan getməyəcək.","Kişi artıq getdi.","Getmə!","Yazmadı.","Yazmayacaq.",
 "Getməyin!","Evə girmə.","Mən bir söz yazmadım.","Ey oğlan, getmə.","Girməyin!","Oğlan getmədi.","Kişi girməyəcək.",
 "Ey ata, bazara getmə.","Oğlan bazara getmədi.","Sən evə girməyəcəksən.","Oda yaxınlaşmayın.","Qüssələnmə, həqiqətən, zəfər yaxındır.","Bazara getmə.","Qövm girmədi."])
addtr(39, ids37, ["Bu ağ bir dişi dəvədir.","Bu ağ bir qapıdır.","Ağac yaşıldır.","Bu qara bir qələmdir.","Bu qara saatdır.","Bu qırmızı güldür.","Geyimlər ağdır.",
 "Yarpaq sarıdır.","Oğlanın geyimləri qırmızıdır.","Bu gəmi ağdır.","Yer yaşıldır.","Bu yaşıl bir cənnətdir.","Qapı qaradır.","Onun geyimləri ağdır.",
 "Həqiqətən, ağac yaşıldır.","Yarpaq sarı deyil.","Həqiqətən, geyimlər ağdır.","Bu kor bir qadındır.","Qapı ağdır, saat da ağdır.","Ev qırmızı deyil.","Həqiqətən, dişi dəvə sarıdır."])
addtr(40, ids37, ["Getmək istəyirəm.","Getmək istəyirəm.","Oğlan oxumaq istəyir.","Məscidə getmək istəyirik.","Qız evə girmək istəyir.","Getməlisən.","Girməyə qorxuram.",
 "Qapını açmaq istəyirik.","Onlar getmək istəyirlər.","Sən (qadın) kitabı oxumaq istəyirsən.","Getməlisən.","Onlar getmək istəyirlər.","Sən (qadın) getmək istəyirsən.","Çıxmağa qorxuram.",
 "Ey ata, bazara getmək istəyirəm.","Oğlan kitabı oxuya bilmir.","Allah bizi bağışlamaq istəyir.","Biz bazara getməyəcəyik.","Siz getmək istəyirsiniz.","Sən (qadın) qapını aça bilmirsən.","Kitabı oxumaq istəyirəm."])

json.dump({"lessons":lessons,"tr":T}, open(OUT,"w",encoding="utf-8"), ensure_ascii=False, indent=1)
