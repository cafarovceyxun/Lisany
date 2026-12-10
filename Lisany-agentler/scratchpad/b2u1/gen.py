import json
D='/Users/macbook/Desktop/Lisany-agentler/scratchpad/l45/'
def ch(label,p,o,tr,h,f,a=0):
    d={"kind":"choice"}
    if label: d["label"]=label
    d.update(promptAr=p,options=o,answer=a,hint=h,focus=f,tr=tr); return d
def en(p,o,tr,h,f): return {"kind":"ending","promptAr":p,"options":o,"answer":0,"hint":h,"focus":f,"tr":tr}
def li(p,o,f,h="Cümlənin zamanına, şəxsinə və inkar/təsdiq mənasına diqqət et."): return {"kind":"listen","promptAr":p,"options":o,"answer":0,"hint":h,"focus":f}
def orr(az,o,ans,h,f): return {"kind":"order","promptAz":az,"options":o,"orderAnswer":ans,"hint":h,"focus":f}
def pk(label,az,o,h,f): return {"kind":"pick","label":label,"promptAz":az,"options":o,"answer":0,"hint":h,"focus":f}
def ma(pairs): return {"kind":"match","pairs":pairs}

L={}
# ---------- 24
l4=[
ch("إِنَّ-dən sonra isim","إِنَّ ___ الصَّغِيرَ تَحْتَ الشَّجَرَةِ.",["الْوَلَدَ","الْوَلَدُ"],"Həqiqətən, kiçik oğlan ağacın altındadır.","إِنَّ-dən sonra isim mənsub olur: الْوَلَدَ; sifəti də mənsubdur: الصَّغِيرَ.",["إِنَّ","وَلَدٌ","صَغِيرٌ","تَحْتَ","ـَ"]),
ch(None,"لَعَلَّ ___ عِنْدَ أَبِي.",["الرَّجُلَ","الرَّجُلُ"],"Bəlkə kişi atamın yanındadır.","لَعَلَّ də إِنَّ-in bacısıdır: ismi mənsub olur — الرَّجُلَ.",["لَعَلَّ","رَجُلٌ","عِنْدَ","ـَ"]),
ch("\"Kaş ki\" mənasında ədat","___ الْقَصْرَ قَرِيبٌ مِنَ الْمَدِينَةِ.",["لَيْتَ","كَأَنَّ"],"Kaş saray şəhərə yaxın olaydı.","لَيْتَ arzu bildirir (kaş ki); كَأَنَّ isə «sanki» deməkdir. İsim hər ikisindən sonra mənsubdur.",["لَيْتَ","قَصْرٌ","قَرِيبٌ","مَدِينَةٌ"]),
en("إِنَّ الْمَلِكَ الْكَرِيمَ ___",["صَالِحٌ","صَالِحًا","صَالِحٍ"],"Həqiqətən, səxavətli hökmdar salehdir.","إِنَّ-in xəbəri mərfu qalır (ـٌ): صَالِحٌ.",["إِنَّ","مَلِكٌ","كَرِيمٌ","صَالِحٌ","ـٌ"]),
en("كَأَنَّ الْمَاءَ ___",["نُورٌ","نُورًا","نُورٍ"],"Sanki su nurdur.","كَأَنَّ-dan sonra da xəbər mərfudur: نُورٌ.",["كَأَنَّ","مَاءٌ","نُورٌ","ـٌ"]),
en("إِنَّ ___ نُورٌ.",["الْعِلْمَ","الْعِلْمُ","الْعِلْمِ"],"Həqiqətən, elm nurdur.","İsim إِنَّ-dən sonra mənsub olur: الْعِلْمَ.",["إِنَّ","عِلْمٌ","نُورٌ","ـَ"]),
li("إِنَّ الرَّحْمَةَ وَاسِعَةٌ.",["Həqiqətən, rəhmət genişdir.","Həqiqətən, rəhmət azdır.","Bəlkə rəhmət genişdir."],["إِنَّ","رَحْمَةٌ","وَاسِعٌ"]),
li("لَعَلَّ أُخْتِي وَأُمِّي فِي الْقَرْيَةِ.",["Bəlkə bacım və anam kənddədir.","Həqiqətən, bacım və anam kənddədir.","Bəlkə bacım və anam şəhərdədir."],["لَعَلَّ","أُخْتٌ","أُمٌّ","قَرْيَةٌ"]),
li("كَأَنَّهَا شَمْسٌ فِي السَّمَاءِ.",["Sanki o, səmada günəşdir.","Həqiqətən, o, səmada günəşdir.","Sanki o, yerdə günəşdir."],["كَأَنَّ","شَمْسٌ","سَمَاءٌ"]),
orr("Həqiqətən, saleh mömin səxavətlidir.",["إِنَّ","الْمُؤْمِنَ","الصَّالِحَ","كَرِيمٌ","الْمُؤْمِنُ"],"إِنَّ الْمُؤْمِنَ الصَّالِحَ كَرِيمٌ","إِنَّ-dən sonra isim və sifəti mənsubdur, xəbər isə mərfudur.",["إِنَّ","مُؤْمِنٌ","صَالِحٌ","كَرِيمٌ"]),
orr("Kaş ki, böyük məscid yaxın olaydı.",["لَيْتَ","الْمَسْجِدَ","الْكَبِيرَ","قَرِيبٌ","الْمَسْجِدُ"],"لَيْتَ الْمَسْجِدَ الْكَبِيرَ قَرِيبٌ","لَيْتَ-dən sonra isim və sifəti mənsub olur, xəbər mərfudur.",["لَيْتَ","مَسْجِدٌ","كَبِيرٌ","قَرِيبٌ"]),
orr("Həqiqətən, mən səxavətli kişiyəm.",["إِنِّي","رَجُلٌ","كَرِيمٌ","رَجُلًا"],"إِنِّي رَجُلٌ كَرِيمٌ","إِنِّي — «həqiqətən, mən». Xəbər (رَجُلٌ كَرِيمٌ) mərfu qalır.",["إِنَّ","ـِي","رَجُلٌ","كَرِيمٌ"]),
pk("Əvəzlikli forma seç","həqiqətən, o (qadın)",["إِنَّهَا","إِنَّهُ","إِنَّا"],"ـهَا — «o» (qadın); ـهُ kişi, ـنَا isə «biz» deməkdir.",["إِنَّ","ـهَا"]),
pk("«Lakin» mənasında","Ev kiçikdir, ___ gözəldir.",["لَكِنَّهُ","كَأَنَّهُ","لَيْتَهُ"],"لَكِنَّ — «lakin»; cümlənin ortasında gəlir. كَأَنَّ «sanki», لَيْتَ «kaş ki» deməkdir.",["لَكِنَّ","ـهُ","بَيْتٌ"]),
ma({"رَحْمَةٌ":"rəhmət","نُورٌ":"nur","ظُلْمَةٌ":"qaranlıq","وَاسِعٌ":"geniş"}),
]
l5=[
ch(None,"___ الْقَصْرَ كَبِيرٌ، ___ قَدِيمٌ.",["إِنَّ ... لَكِنَّهُ","إِنَّ ... لَكِنَّهَا","لَيْتَ ... لَكِنَّهُ"],"Həqiqətən, saray böyükdür, lakin köhnədir.","İlk boşluqda «həqiqətən» — إِنَّ; saray kişi cinsindədir, ona görə لَكِنَّهُ.",["إِنَّ","لَكِنَّ","قَصْرٌ","كَبِيرٌ","قَدِيمٌ"]),
ch("Əvəzlikli forma","أَيْنَ الْوَلَدُ؟ ___ فِي الْمَسْجِدِ.",["لَعَلَّهُ","لَعَلَّهَا","لَعَلَّكَ"],"Oğlan haradadır? Bəlkə o, məsciddədir.","Oğlan haqqında danışılır — «o» (kişi): ـهُ.",["لَعَلَّ","ـهُ","أَيْنَ","وَلَدٌ","مَسْجِدٌ"]),
ch("Həqiqətən su azdır, lakin xeyir çoxdur","___ الْمَاءَ قَلِيلٌ، ___ الْخَيْرَ كَثِيرٌ.",["إِنَّ ... لَكِنَّ","لَيْتَ ... لَكِنَّ","إِنَّ ... لَيْتَ"],"Həqiqətən, su azdır, lakin xeyir çoxdur.","«Həqiqətən» — إِنَّ, «lakin» — لَكِنَّ; hər ikisindən sonra isim mənsubdur.",["إِنَّ","لَكِنَّ","مَاءٌ","خَيْرٌ","قَلِيلٌ","كَثِيرٌ"]),
ch(None,"إِنَّ الرَّجُلَ الَّذِي فِي الْمَسْجِدِ ___.",["صَالِحٌ","صَالِحًا"],"Həqiqətən, məsciddə olan kişi salehdir.","Xəbər əsas cümlənin sonunda gəlir və mərfu qalır: صَالِحٌ.",["إِنَّ","الَّذِي","رَجُلٌ","مَسْجِدٌ","صَالِحٌ"]),
en("لَعَلَّ الْمِفْتَاحَ تَحْتَ ___",["الْبَابِ","الْبَابُ","الْبَابَ"],"Bəlkə açar qapının altındadır.","تَحْتَ-dən sonra isim məcrur olur: الْبَابِ.",["لَعَلَّ","مِفْتَاحٌ","تَحْتَ","بَابٌ","ـِ"]),
en("إِنَّ فِي الدُّنْيَا ___",["خَيْرًا","خَيْرٌ","خَيْرٍ"],"Həqiqətən, dünyada xeyir var.","Xəbər (فِي الدُّنْيَا) önə keçəndə إِنَّ-in ismi mənsub olur: خَيْرًا.",["إِنَّ","دُنْيَا","خَيْرٌ","ـًا"]),
en("كَأَنَّ الْمَدِينَةَ الْكَبِيرَةَ ___",["بَحْرٌ","بَحْرًا","بَحْرٍ"],"Sanki böyük şəhər dənizdir.","كَأَنَّ-in xəbəri mərfudur: بَحْرٌ.",["كَأَنَّ","مَدِينَةٌ","كَبِيرٌ","بَحْرٌ","ـٌ"]),
li("إِنَّ الرَّجُلَ الَّذِي عِنْدَ الْبَابِ أَخِي.",["Həqiqətən, qapının yanındakı kişi mənim qardaşımdır.","Həqiqətən, qapının arxasındakı kişi mənim qardaşımdır.","Qapının yanındakı kişi mənim atamdır."],["إِنَّ","الَّذِي","رَجُلٌ","عِنْدَ","أَخٌ"]),
li("لَيْتَ لِي بَيْتًا كَبِيرًا فِي مَكَّةَ.",["Kaş ki, Məkkədə mənim böyük bir evim olaydı.","Həqiqətən, Məkkədə mənim böyük evim var.","Kaş ki, Misirdə mənim böyük evim olaydı."],["لَيْتَ","لِـ","بَيْتٌ","كَبِيرٌ","مَكَّةُ"]),
li("الْقَصْرُ جَمِيلٌ، لَكِنَّهُ بَعِيدٌ مِنَ الْمَدِينَةِ.",["Saray gözəldir, lakin şəhərdən uzaqdır.","Saray gözəldir, həm də şəhərə yaxındır.","Saray köhnədir, lakin şəhərdən uzaqdır."],["لَكِنَّ","قَصْرٌ","جَمِيلٌ","بَعِيدٌ","مَدِينَةٌ"]),
orr("Həqiqətən, Allahın rəhməti genişdir.",["إِنَّ","رَحْمَةَ","اللَّهِ","وَاسِعَةٌ","رَحْمَةُ","وَاسِعٌ"],"إِنَّ رَحْمَةَ اللَّهِ وَاسِعَةٌ","İsim (رَحْمَةَ) إِنَّ-dən sonra mənsub olur, ardınca izafə: اللَّهِ; xəbər mərfudur.",["إِنَّ","رَحْمَةٌ","وَاسِعٌ"]),
orr("Həqiqətən, böyük şəhər gözəldir.",["إِنَّ","الْمَدِينَةَ","الْكَبِيرَةَ","جَمِيلَةٌ","الْمَدِينَةُ"],"إِنَّ الْمَدِينَةَ الْكَبِيرَةَ جَمِيلَةٌ","إِنَّ-dən sonra isim və sifəti mənsubdur; xəbər mərfudur.",["إِنَّ","مَدِينَةٌ","كَبِيرٌ","جَمِيلٌ"]),
orr("Sanki o, əzəmətli bir oddur.",["كَأَنَّهَا","نَارٌ","عَظِيمَةٌ","نَارًا"],"كَأَنَّهَا نَارٌ عَظِيمَةٌ","كَأَنَّهَا — «sanki o» (qadın); xəbər mərfu qalır: نَارٌ عَظِيمَةٌ.",["كَأَنَّ","ـهَا","نَارٌ","عَظِيمٌ"]),
pk("Düzgün cümləni seç","Həqiqətən, qapı yenidir.",["إِنَّ الْبَابَ جَدِيدٌ","إِنَّ الْبَابُ جَدِيدٌ","إِنَّ الْبَابَ جَدِيدًا"],"İsim mənsub (الْبَابَ), xəbər isə mərfu (جَدِيدٌ) olmalıdır.",["إِنَّ","بَابٌ","جَدِيدٌ"]),
ma({"عُسْرٌ":"çətinlik","يُسْرٌ":"asanlıq","غَفُورٌ":"bağışlayan","نِعْمَةٌ":"nemət"}),
]
L["24"]=(l4,l5)
# ---------- 25
l4=[
ch("لَيْسَ-in xəbəri","لَيْسَ الْوَلَدُ الصَّغِيرُ ___.",["غَافِلًا","غَافِلٌ"],"Kiçik oğlan qafil deyil.","لَيْسَ-in ismi mərfu qalır, xəbəri isə mənsub olur: غَافِلًا.",["لَيْسَ","وَلَدٌ","صَغِيرٌ","غَافِلٌ","ـًا"]),
ch("Şəxsə uyğun forma","أَنْتَ ___ مِنْ مَكَّةَ.",["لَسْتَ","لَسْتِ","لَسْتُ"],"Sən Məkkədən deyilsən.","أَنْتَ (kişi) üçün لَسْتَ; لَسْتِ qadın, لَسْتُ isə «mən» üçündür.",["لَيْسَ","أَنْتَ","مِنْ","مَكَّةُ"]),
ch("Şəxsə uyğun forma","هُمْ ___ فِي الْقَرْيَةِ.",["لَيْسُوا","لَيْسَتْ","لَسْنَا"],"Onlar kənddə deyillər.","هُمْ (onlar, kişi) üçün لَيْسُوا; لَسْنَا «biz» deməkdir.",["لَيْسَ","هُمْ","قَرْيَةٌ"]),
en("لَيْسَ الْمُؤْمِنُ ___",["كَاذِبًا","كَاذِبٌ","كَاذِبٍ"],"Mömin yalançı deyil.","لَيْسَ-in xəbəri mənsub olur: كَاذِبًا.",["لَيْسَ","مُؤْمِنٌ","كَاذِبٌ","ـًا"]),
en("لَيْسَتِ الْمَرْأَةُ ___",["غَافِلَةً","غَافِلَةٌ","غَافِلٍ"],"Qadın qafil deyil.","لَيْسَتِ-dən sonra xəbər mənsubdur: غَافِلَةً.",["لَيْسَ","امْرَأَةٌ","غَافِلٌ","ـًا"]),
en("لَيْسَ لِأَخِي ___",["بَيْتٌ","بَيْتًا","بَيْتٍ"],"Qardaşımın evi yoxdur.","لَيْسَ لِـ… quruluşunda sahib olunan şey mərfu qalır: بَيْتٌ.",["لَيْسَ","لِـ","أَخٌ","بَيْتٌ","ـٌ"]),
li("لَسْتَ مَرِيضًا، لَكِنَّكَ غَافِلٌ.",["Sən xəstə deyilsən, lakin qafilsən.","Sən xəstəsən, lakin qafil deyilsən.","Mən xəstə deyiləm, lakin qafiləm."],["لَسْتُ","لَكِنَّ","مَرِيضٌ","غَافِلٌ"]),
li("لَيْسَتِ الْمَرْأَةُ فِي الْمَدِينَةِ.",["Qadın şəhərdə deyil.","Qadın şəhərdədir.","Qız şəhərdə deyil."],["لَيْسَ","امْرَأَةٌ","مَدِينَةٌ"]),
li("لَيْسَ لِلرَّجُلِ بَيْتٌ فِي مِصْرَ.",["Kişinin Misirdə evi yoxdur.","Kişinin Misirdə evi var.","Kişi Misirdəki evdə deyil."],["لَيْسَ","لِـ","رَجُلٌ","بَيْتٌ","مِصْرُ"]),
orr("Mən məscidin qarşısında deyiləm.",["لَسْتُ","أَمَامَ","الْمَسْجِدِ","لَسْتَ"],"لَسْتُ أَمَامَ الْمَسْجِدِ","«Mən deyiləm» — لَسْتُ; أَمَامَ-dən sonra isim məcrur olur.",["لَسْتُ","أَمَامَ","مَسْجِدٌ"]),
orr("Sən (qadın) xəstə deyilsən.",["لَسْتِ","مَرِيضَةً","لَسْتَ","مَرِيضًا"],"لَسْتِ مَرِيضَةً","أَنْتِ (qadın) üçün لَسْتِ, xəbər mənsub və qadın cinsində: مَرِيضَةً.",["لَسْتُ","أَنْتِ","مَرِيضٌ"]),
orr("Mənim böyük evim yoxdur.",["لَيْسَ","لِي","بَيْتٌ","كَبِيرٌ","بَيْتًا"],"لَيْسَ لِي بَيْتٌ كَبِيرٌ","لَيْسَ لِي… — «mənim … yoxdur»; isim və sifəti mərfu qalır.",["لَيْسَ","لِـ","بَيْتٌ","كَبِيرٌ"]),
pk("Ərəbcəsini seç","deyilsən (qadın)",["لَسْتِ","لَسْتَ","لَسْتُ"],"أَنْتِ (qadın) üçün لَسْتِ — kəsrə ilə bitir.",["لَيْسَ","أَنْتِ"]),
pk("Düzgün cümləni seç","Ata kasıb deyil.",["لَيْسَ الْأَبُ فَقِيرًا","لَيْسَ الْأَبُ فَقِيرٌ","لَيْسَ الْأَبَ فَقِيرًا"],"لَيْسَ-in ismi mərfu (الْأَبُ), xəbəri mənsub (فَقِيرًا) olur.",["لَيْسَ","أَبٌ","فَقِيرٌ"]),
ma({"غَافِلٌ":"qafil, xəbərsiz","فَقِيرٌ":"kasıb","غَنِيٌّ":"zəngin, varlı","كَاذِبٌ":"yalançı"}),
]
l5=[
ch(None,"___ الْمُؤْمِنُ كَاذِبًا، ___ الْمُؤْمِنَ صَادِقٌ.",["لَيْسَ ... إِنَّ","إِنَّ ... لَيْسَ","لَيْسَ ... لَيْسَ"],"Mömin yalançı deyil; həqiqətən, mömin doğru danışandır.","لَيْسَ-dən sonra isim mərfu (الْمُؤْمِنُ), إِنَّ-dən sonra isə mənsub (الْمُؤْمِنَ) olur.",["لَيْسَ","إِنَّ","مُؤْمِنٌ","كَاذِبٌ","صَادِقٌ"]),
ch(None,"لَيْسَ ___ مَرِيضًا، لَكِنَّ ___ غَافِلٌ.",["الرَّجُلُ ... الرَّجُلَ","الرَّجُلَ ... الرَّجُلُ","الرَّجُلُ ... الرَّجُلُ"],"Kişi xəstə deyil, lakin kişi qafildir.","لَيْسَ-in ismi mərfu, لَكِنَّ-in ismi isə mənsub olur.",["لَيْسَ","لَكِنَّ","رَجُلٌ","مَرِيضٌ","غَافِلٌ"]),
ch("Şəxsə uyğun forma","أَنْتِ ___ ظَالِمَةً، يَا بِنْتُ.",["لَسْتِ","لَسْتَ","لَيْسَتْ"],"Sən zalım deyilsən, ey qız.","أَنْتِ (qadın) üçün لَسْتِ; لَسْتَ kişi üçündür.",["لَيْسَ","أَنْتِ","ظَالِمٌ","بِنْتٌ"]),
ch("بِـ ilə xəbər","لَيْسَ أَخِي ___.",["بِمَرِيضٍ","بِمَرِيضٌ","بِمَرِيضًا"],"Qardaşım xəstə deyil.","بِـ-dan sonra xəbər məcrur olur: بِمَرِيضٍ.",["لَيْسَ","بِـ","أَخٌ","مَرِيضٌ","ـٍ"]),
en("لَيْسَ فِي الْقَرْيَةِ ___",["مَسْجِدٌ","مَسْجِدًا","مَسْجِدٍ"],"Kənddə məscid yoxdur.","Xəbər önə keçsə də لَيْسَ-in ismi mərfu qalır: مَسْجِدٌ.",["لَيْسَ","قَرْيَةٌ","مَسْجِدٌ","ـٌ"]),
en("إِنَّ الْمَلِكَ الْكَرِيمَ لَيْسَ ___",["ظَالِمًا","ظَالِمٌ","ظَالِمٍ"],"Həqiqətən, səxavətli hökmdar zalım deyil.","لَيْسَ-in xəbəri mənsub olur: ظَالِمًا.",["إِنَّ","لَيْسَ","مَلِكٌ","كَرِيمٌ","ظَالِمٌ"]),
en("لَيْتَ الْوَلَدَ لَيْسَ ___",["مَرِيضًا","مَرِيضٌ","مَرِيضٍ"],"Kaş oğlan xəstə olmayaydı.","لَيْسَ-in xəbəri mənsub olur: مَرِيضًا.",["لَيْتَ","لَيْسَ","وَلَدٌ","مَرِيضٌ","ـًا"]),
li("إِنَّ أَخِي لَيْسَ بِغَافِلٍ، لَكِنَّهُ مَرِيضٌ.",["Həqiqətən, qardaşım qafil deyil, lakin xəstədir.","Həqiqətən, qardaşım qafildir, lakin xəstə deyil.","Həqiqətən, atam qafil deyil, lakin xəstədir."],["إِنَّ","لَيْسَ","بِـ","أَخٌ","غَافِلٌ","مَرِيضٌ"]),
li("لَسْتُ ظَالِمًا وَلَسْتُ كَاذِبًا.",["Mən zalım deyiləm və yalançı da deyiləm.","Mən zalımam və yalançıyam.","Sən zalım deyilsən və yalançı da deyilsən."],["لَسْتُ","ظَالِمٌ","كَاذِبٌ"]),
li("لَيْسَتِ الْغُرْفَةُ كَبِيرَةً، لَكِنَّهَا جَمِيلَةٌ.",["Otaq böyük deyil, lakin gözəldir.","Otaq böyükdür, lakin gözəl deyil.","Ev böyük deyil, lakin gözəldir."],["لَيْسَ","لَكِنَّ","غُرْفَةٌ","كَبِيرٌ","جَمِيلٌ"]),
orr("Mən kasıb deyiləm, lakin o kasıbdır.",["لَسْتُ","فَقِيرًا","لَكِنَّهُ","فَقِيرٌ","لَسْتَ"],"لَسْتُ فَقِيرًا لَكِنَّهُ فَقِيرٌ","لَسْتُ-in xəbəri mənsub (فَقِيرًا), لَكِنَّهُ-nin xəbəri isə mərfu (فَقِيرٌ) olur.",["لَسْتُ","لَكِنَّ","ـهُ","فَقِيرٌ"]),
orr("Həqiqətən, mən qafil deyiləm.",["إِنِّي","لَسْتُ","غَافِلًا","غَافِلٌ"],"إِنِّي لَسْتُ غَافِلًا","إِنِّي — «həqiqətən, mən»; لَسْتُ-in xəbəri mənsubdur: غَافِلًا.",["إِنَّ","ـِي","لَسْتُ","غَافِلٌ"]),
orr("Sən zalım deyilsən, lakin qafilsən.",["لَسْتَ","ظَالِمًا","لَكِنَّكَ","غَافِلٌ","لَسْتِ"],"لَسْتَ ظَالِمًا لَكِنَّكَ غَافِلٌ","لَسْتَ (kişi) — xəbər mənsub; لَكِنَّكَ-dan sonra xəbər mərfu: غَافِلٌ.",["لَسْتُ","لَكِنَّ","ـكَ","ظَالِمٌ","غَافِلٌ"]),
pk("Düzgün cümləni seç","Mənim bacım yoxdur.",["لَيْسَ لِي أُخْتٌ","لَيْسَ لِي أُخْتًا","لَسْتُ لِي أُخْتٌ"],"لَيْسَ لِي… quruluşunda isim mərfu qalır: أُخْتٌ.",["لَيْسَ","لِـ","أُخْتٌ"]),
ma({"لَيْسَ":"deyil","صَادِقٌ":"doğru danışan, sadiq","جَاهِلٌ":"cahil, bilməyən","مَرِيضٌ":"xəstə"}),
]
L["25"]=(l4,l5)
# ---------- 26
l4=[
ch("Müqayisə forması","الْأَبُ ___ مِنَ الْوَلَدِ.",["أَكْبَرُ","كَبِيرٌ"],"Ata oğlandan böyükdür.","Müqayisə üçün أَفْعَلُ qəlibi lazımdır: أَكْبَرُ + مِنْ.",["أَكْبَرُ","أَبٌ","وَلَدٌ","مِنْ"]),
ch("مِنْ / مِنَ","الْبَحْرُ أَكْبَرُ ___ النَّهَرِ.",["مِنَ","مِنْ"],"Dəniz çaydan böyükdür.","الـ-dan əvvəl مِنْ → مِنَ olur: مِنَ النَّهَرِ.",["أَكْبَرُ","بَحْرٌ","نَهَرٌ","مِنْ","الـ"]),
ch("Mənaya uyğun forma","الْجَمَلُ أَكْبَرُ مِنَ الْحِمَارِ، وَالْحِمَارُ ___ مِنَ الْجَمَلِ.",["أَصْغَرُ","أَكْبَرُ"],"Dəvə eşşəkdən böyükdür, eşşək isə dəvədən kiçikdir.","Eşşək dəvədən kiçikdir — أَصْغَرُ.",["أَصْغَرُ","أَكْبَرُ","جَمَلٌ","حِمَارٌ"]),
en("الْحِمَارُ أَصْغَرُ مِنَ ___",["الْجَمَلِ","الْجَمَلُ","الْجَمَلَ"],"Eşşək dəvədən kiçikdir.","مِنْ-dən sonra isim məcrur olur: الْجَمَلِ.",["أَصْغَرُ","حِمَارٌ","جَمَلٌ","ـِ"]),
en("الْقَصْرُ أَكْبَرُ مِنَ ___",["الْبَيْتِ","الْبَيْتُ","الْبَيْتَ"],"Saray evdən böyükdür.","مِنَ-dən sonra isim məcrur olur: الْبَيْتِ.",["أَكْبَرُ","قَصْرٌ","بَيْتٌ","ـِ"]),
en("هَذَا أَصْغَرُ ___",["وَلَدٍ","وَلَدٌ","وَلَدًا"],"Bu, ən kiçik oğlandır.","Üstünlük izafə ilə qurulur: أَصْغَرُ + məcrur isim (وَلَدٍ).",["أَصْغَرُ","وَلَدٌ","ـٍ"]),
li("الْأُمُّ أَكْبَرُ مِنَ الْبِنْتِ.",["Ana qızdan böyükdür.","Qız anadan böyükdür.","Ana qızdan kiçikdir."],["أَكْبَرُ","أُمٌّ","بِنْتٌ"]),
li("مَالِي أَقَلُّ مِنْ مَالِهِ.",["Mənim malım onun malından azdır.","Onun malı mənim malımdan azdır.","Mənim malım onun malından çoxdur."],["أَقَلُّ","مَالٌ","ـِي","ـهُ"]),
li("هَذَا أَعْظَمُ قَصْرٍ فِي مِصْرَ.",["Bu, Misirdəki ən əzəmətli saraydır.","Bu saray Misirdən əzəmətlidir.","Bu, Misirdəki ən kiçik saraydır."],["أَعْظَمُ","قَصْرٌ","مِصْرُ"]),
orr("Qardaşım atamdan kiçikdir.",["أَخِي","أَصْغَرُ","مِنْ","أَبِي","صَغِيرٌ"],"أَخِي أَصْغَرُ مِنْ أَبِي","Müqayisə: أَصْغَرُ + مِنْ + isim.",["أَصْغَرُ","أَخٌ","أَبٌ","مِنْ"]),
orr("Bu, kənddəki ən kiçik evdir.",["هَذَا","أَصْغَرُ","بَيْتٍ","فِي","الْقَرْيَةِ","بَيْتٌ"],"هَذَا أَصْغَرُ بَيْتٍ فِي الْقَرْيَةِ","Üstünlük izafə ilə: أَصْغَرُ بَيْتٍ — ikinci söz məcrurdur.",["أَصْغَرُ","بَيْتٌ","قَرْيَةٌ","فِي"]),
orr("Dağ evdən ucadır.",["الْجَبَلُ","أَعْلَى","مِنَ","الْبَيْتِ","الْبَيْتُ"],"الْجَبَلُ أَعْلَى مِنَ الْبَيْتِ","أَعْلَى cinsə görə dəyişmir; الـ-dan əvvəl مِنَ gəlir.",["أَعْلَى","جَبَلٌ","بَيْتٌ","مِنْ"]),
pk("Müqayisə formasını seç","كَثِيرٌ",["أَكْثَرُ","أَقَلُّ","أَكْبَرُ"],"كَثِيرٌ (çox) → أَكْثَرُ (daha çox).",["أَكْثَرُ","كَثِيرٌ"]),
pk("Ərəbcəsini seç","daha sevimli",["أَحَبُّ","أَحْسَنُ","أَعْلَى"],"أَحَبُّ — «daha sevimli»; ikinci və üçüncü kök eyni olduğuna görə birləşir.",["أَحَبُّ"]),
ma({"أَعْلَى":"daha uca","أَقْرَبُ":"daha yaxın","أَعْظَمُ":"daha əzəmətli","أَصْغَرُ":"daha kiçik"}),
]
l5=[
ch(None,"___ الْقَصْرَ أَكْبَرُ ___ الْبَيْتِ.",["إِنَّ ... مِنَ","إِنَّ ... مِنْ","إِنَّ ... عَلَى"],"Həqiqətən, saray evdən böyükdür.","إِنَّ-dən sonra isim mənsubdur (الْقَصْرَ); الـ-dan əvvəl مِنْ → مِنَ.",["إِنَّ","أَكْبَرُ","قَصْرٌ","بَيْتٌ","مِنْ"]),
ch(None,"لَيْسَ ___ أَقْرَبَ مِنَ ___.",["الْمَسْجِدُ ... السُّوقِ","الْمَسْجِدَ ... السُّوقِ","الْمَسْجِدُ ... السُّوقُ"],"Məscid bazardan daha yaxın deyil.","لَيْسَ-in ismi mərfu (الْمَسْجِدُ), مِنَ-dən sonrakı isim məcrur (السُّوقِ) olur.",["لَيْسَ","أَقْرَبُ","مَسْجِدٌ","سُوقٌ","مِنْ"]),
ch("إِنَّ və müqayisə","إِنَّ الْعِلْمَ ___ مِنَ الْمَالِ.",["أَعْظَمُ","أَعْظَمَ","عَظِيمٌ"],"Həqiqətən, elm maldan daha əzəmətlidir.","Xəbər mərfudur, müqayisə üçün isə أَفْعَلُ qəlibi lazımdır: أَعْظَمُ.",["إِنَّ","أَعْظَمُ","عِلْمٌ","مَالٌ","عَظِيمٌ"]),
ch("Müqayisə forması","هِيَ ___ مِنْ أُخْتِهَا.",["أَكْبَرُ","كَبِيرَةٌ","أَكْبَرَةٌ"],"O, bacısından böyükdür.","أَفْعَلُ qadın cinsində də dəyişmir: أَكْبَرُ.",["أَكْبَرُ","هِيَ","أُخْتٌ","ـهَا"]),
en("إِنَّ فِي الْمَدِينَةِ أَكْبَرَ ___",["مَسْجِدٍ","مَسْجِدٌ","مَسْجِدًا"],"Həqiqətən, şəhərdə ən böyük məscid var.","Xəbər önə keçəndə إِنَّ-in ismi (أَكْبَرَ) mənsubdur; ardınca izafə: مَسْجِدٍ.",["إِنَّ","أَكْبَرُ","مَدِينَةٌ","مَسْجِدٌ","ـٍ"]),
en("لَيْسَ الْقَمَرُ ___ مِنَ الشَّمْسِ.",["أَكْبَرَ","أَكْبَرُ","أَكْبَرِ"],"Ay günəşdən böyük deyil.","لَيْسَ-in xəbəri mənsub olur: أَكْبَرَ (fətḥə ilə).",["لَيْسَ","أَكْبَرُ","قَمَرٌ","شَمْسٌ","ـَ"]),
en("لَعَلَّ الْمَدِينَةَ أَقْرَبُ مِنَ ___",["الْقَرْيَةِ","الْقَرْيَةُ","الْقَرْيَةَ"],"Bəlkə şəhər kənddən daha yaxındır.","مِنَ-dən sonra isim məcrur olur: الْقَرْيَةِ.",["لَعَلَّ","أَقْرَبُ","مَدِينَةٌ","قَرْيَةٌ","ـِ"]),
li("لَيْسَ الْحِمَارُ أَكْبَرَ مِنَ الْجَمَلِ.",["Eşşək dəvədən böyük deyil.","Eşşək dəvədən böyükdür.","Dəvə eşşəkdən böyük deyil."],["لَيْسَ","أَكْبَرُ","حِمَارٌ","جَمَلٌ"]),
li("إِنَّ الْقَلْبَ الصَّالِحَ أَعْظَمُ مِنَ الْمَالِ.",["Həqiqətən, saleh qəlb maldan daha əzəmətlidir.","Həqiqətən, saleh qəlb maldan daha azdır.","Həqiqətən, mal saleh qəlbdən daha əzəmətlidir."],["إِنَّ","أَعْظَمُ","قَلْبٌ","صَالِحٌ","مَالٌ"]),
li("لَعَلَّ أُخْتِي أَكْبَرُ مِنْ أَخِي، لَكِنَّهَا لَيْسَتْ أَكْبَرَ مِنْ أُمِّي.",["Bəlkə bacım qardaşımdan böyükdür, lakin anamdan böyük deyil.","Bəlkə bacım qardaşımdan kiçikdir, lakin anamdan böyükdür.","Həqiqətən, bacım qardaşımdan böyükdür, lakin anamdan böyük deyil."],["لَعَلَّ","لَكِنَّ","لَيْسَ","أَكْبَرُ","أُخْتٌ","أَخٌ","أُمٌّ"]),
orr("Həqiqətən, dağ evdən ucadır.",["إِنَّ","الْجَبَلَ","أَعْلَى","مِنَ","الْبَيْتِ","الْجَبَلُ"],"إِنَّ الْجَبَلَ أَعْلَى مِنَ الْبَيْتِ","إِنَّ-dən sonra isim mənsubdur (الْجَبَلَ); xəbər أَعْلَى + مِنَ + məcrur isim.",["إِنَّ","أَعْلَى","جَبَلٌ","بَيْتٌ"]),
orr("Mən atamdan böyük deyiləm.",["لَسْتُ","أَكْبَرَ","مِنْ","أَبِي","أَكْبَرُ","لَسْتَ"],"لَسْتُ أَكْبَرَ مِنْ أَبِي","لَسْتُ-in xəbəri mənsub olur: أَكْبَرَ.",["لَسْتُ","أَكْبَرُ","أَبٌ","مِنْ"]),
orr("Kaş ki, məscid evdən yaxın olaydı.",["لَيْتَ","الْمَسْجِدَ","أَقْرَبُ","مِنَ","الْبَيْتِ","الْمَسْجِدُ"],"لَيْتَ الْمَسْجِدَ أَقْرَبُ مِنَ الْبَيْتِ","لَيْتَ-dən sonra isim mənsub (الْمَسْجِدَ), xəbər mərfudur.",["لَيْتَ","أَقْرَبُ","مَسْجِدٌ","بَيْتٌ"]),
pk("Düzgün cümləni seç","Mən qardaşımdan kiçik deyiləm.",["لَسْتُ أَصْغَرَ مِنْ أَخِي","لَسْتُ أَصْغَرُ مِنْ أَخِي","لَسْتُ أَصْغَرَ مِنَ أَخِي"],"لَسْتُ-dən sonra xəbər mənsubdur (أَصْغَرَ); الـ olmadığı üçün مِنْ yazılır.",["لَسْتُ","أَصْغَرُ","أَخٌ","مِنْ"]),
ma({"أَكْبَرُ":"daha böyük","أَقْرَبُ":"daha yaxın","أَعْظَمُ":"daha əzəmətli","أَقَلُّ":"daha az"}),
]
L["26"]=(l4,l5)

OLDTR={
"24":{"01":"Həqiqətən, ev böyükdür.","02":"Həqiqətən, məscid yaxındır.","06":"Bəlkə qardaşım məsciddədir.","07":"Kaş şəhər yaxın olaydı.","09":"Həqiqətən, o, saleh kişidir.","11":"Həqiqətən, din asanlıqdır.","13":"Həqiqətən, çətinlikdən sonra asanlıq var.","16":"Həqiqətən, şəhər gözəldir.","17":"Həqiqətən, ay gözəldir.","21":"Həqiqətən, o, saleh qadındır.","22":"Bəlkə yemək çoxdur.","26":"Ev kiçikdir, lakin gözəldir.","27":"Həqiqətən, evdə bir kişi var.","31":"Həqiqətən, saleh kişi məsciddədir.","32":"Həqiqətən, anam salehdir.","35":"Sanki gəmi dağdır.","36":"Kaş mənim malım olaydı.","39":"Həqiqətən, o, müsəlmandır.","40":"Həqiqətən, sən alimsən.","43":"Bəlkə qız evdədir."},
"25":{"01":"Ev böyük deyil.","02":"Məscid uzaq deyil.","06":"Mən qafil deyiləm.","07":"Saat yeni deyil.","09":"Kişi yalançı deyil.","11":"O, həqiqətən doğru danışandır, yalançı deyil.","13":"Biz bazarda deyilik.","16":"Yemək az deyil.","17":"Hökmdar zalım deyil.","21":"Ey qız, sən balaca deyilsən.","22":"Şəhər uzaq deyil.","26":"Kitab köhnə deyil.","27":"Anam xəstə deyil.","31":"Alim cahil deyil.","32":"Həqiqətən, qardaşım doğru danışandır, yalançı deyil.","35":"O (qadın) evdə deyil.","36":"Sən zalım deyilsən.","39":"Evdə kişi yoxdur.","40":"Oğlan cahil deyil.","43":"Həqiqətən, kişi salehdir, zalım deyil."},
"26":{"01":"Dağ evdən böyükdür.","02":"Ay günəşdən kiçikdir.","06":"Şəhər kənddən böyükdür.","07":"Günəş aydan böyükdür.","09":"Bu, kənddəki ən böyük evdir.","11":"Dağ ağacdan ucadır.","13":"Mənim malım sənin malından azdır.","16":"Dəniz çaydan böyükdür.","17":"Bazar məsciddən daha yaxındır.","21":"Atam evdəki kişilərin ən böyüyüdür.","22":"Bu, ən böyük evdir.","26":"Səma dağdan ucadır.","27":"Quran kitabların ən əzəmətlisidir.","31":"Günəş yerdən böyükdür.","32":"Qardaşım bacımdan kiçikdir.","35":"Bu ağac o birindən ucadır.","36":"Dəniz çaydan böyükdür.","39":"O, evdəki ən kiçik qızdır.","40":"Quran möminin ən sevimli kitabıdır.","43":"Alim cahildən daha biliklidir."}}
out={"lessons":{},"tr":{}}
for n,(a,b) in L.items():
    for key,arr,base in (("level4",a,46),("level5",b,61)):
        for i,e in enumerate(arr):
            e2={"id":f"q{n}_{base+i:02d}"}; e2.update(e); arr[i]=e2
    out["lessons"][n]={"level4":a,"level5":b}
    for k,v in OLDTR[n].items(): out["tr"][f"q{n}_{k}"]=v
json.dump(out,open(D+'out_b2_unit1.json','w'),ensure_ascii=False,indent=1)
