import json
def C(i,pa,o,tr,h,f,label=None,kind="choice"):
    d={"id":i,"kind":kind}
    if label: d["label"]=label
    d.update({"promptAr":pa,"options":o,"answer":0,"hint":h,"focus":f,"tr":tr}); return d
def E(i,pa,o,tr,h,f): return C(i,pa,o,tr,h,f,kind="ending")
def L(i,pa,o,h,f): return {"id":i,"kind":"listen","promptAr":pa,"options":o,"answer":0,"hint":h,"focus":f}
def O(i,az,o,ans,h,f): return {"id":i,"kind":"order","promptAz":az,"options":o,"orderAnswer":ans,"hint":h,"focus":f}
def P(i,label,o,h,f,az=None,ar=None):
    d={"id":i,"kind":"pick","label":label}
    if az: d["promptAz"]=az
    if ar: d["promptAr"]=ar
    d.update({"options":o,"answer":0,"hint":h,"focus":f}); return d
def M(i,pairs): return {"id":i,"kind":"match","pairs":pairs}

lessons={}
# ---------------- 47
l4=[
C("q47_46","فِي الْقَرْيَةِ ___ بَيْتًا.",["أَحَدَ عَشَرَ","إِحْدَى عَشْرَةَ"],"Kənddə on bir ev var.","بَيْتٌ kişi cinsindədir: أَحَدَ عَشَرَ; qadın cinsində إِحْدَى عَشْرَةَ olardı.",["أَحَدَ عَشَرَ","بَيْتٌ"],"Kişi cinsi ilə 11"),
E("q47_47","رَأَيْتُ فِي السُّوقِ ثَلَاثِينَ ___",["حِمَارًا","حِمَارٌ","حِمَارٍ"],"Bazarda otuz eşşək gördüm.","Onluqdan sonra sayılan təkdə və mənsubdur — حِمَارًا.",["ثَلَاثُونَ","حِمَارٌ"]),
E("q47_48","فِي السُّوقِ أَلْفُ ___",["جَمَلٍ","جَمَلًا","جَمَلٌ"],"Bazarda min dəvə var.","أَلْفٌ izafə qurur: sayılan təkdə və məcrurdur — أَلْفُ جَمَلٍ.",["أَلْفٌ","جَمَلٌ"]),
E("q47_49","قَرَأْتُ سِتَّةَ عَشَرَ ___",["كِتَابًا","كِتَابٌ","كِتَابٍ"],"On altı kitab oxudum.","11–19-dan sonra sayılan təkdə və mənsubdur — كِتَابًا.",["سِتَّةٌ","كِتَابٌ"]),
C("q47_50","فِي الْبَحْرِ ___ سَفِينَةً.",["سِتَّ عَشْرَةَ","سِتَّةَ عَشَرَ"],"Dənizdə on altı gəmi var.","سَفِينَةٌ qadın cinsindədir: təklik əks cinsdə olmur (سِتَّ), عَشْرَةَ qadın formasındadır.",["سِتٌّ","سَفِينَةٌ"],"Qadın isimlə 16"),
C("q47_51","رَأَيْتُ ___ رَجُلًا فِي الْمَسْجِدِ.",["اثْنَيْ عَشَرَ","اثْنَا عَشَرَ"],"Məsciddə on iki kişi gördüm.","Tamamlıq mənsubdur: 12-də اثْنَا → اثْنَيْ olur, عَشَرَ dəyişmir.",["اثْنَا عَشَرَ","رَجُلٌ"],"Mənsub halda 12"),
C("q47_52","ذَهَبْتُ إِلَى السُّوقِ مَعَ ___ رَجُلًا.",["عِشْرِينَ","عِشْرُونَ"],"Bazara iyirmi kişi ilə getdim.","مَعَ-dən sonra məcrur halda onluq ـِينَ ilə bitir: عِشْرُونَ → عِشْرِينَ.",["عِشْرُونَ","مَعَ","رَجُلٌ"],"Onluq cərrdə"),
C("q47_53","قَرَأَتِ الْبِنْتُ ___ آيَةً.",["تِسْعَ عَشْرَةَ","تِسْعَةَ عَشَرَ"],"Qız on doqquz ayə oxudu.","آيَةٌ qadın cinsindədir: تِسْعَ عَشْرَةَ.",["تِسْعَةَ عَشَرَ","آيَةٌ","بِنْتٌ"],"Qadın isimlə 19"),
L("q47_54","فِي الْبَيْتِ ثَلَاثُونَ كِتَابًا وَأَرْبَعُونَ قَلَمًا.",["Evdə otuz kitab və qırx qələm var.","Evdə qırx kitab və otuz qələm var.","Evdə otuz kitab var."],"ثَلَاثُونَ — otuz, أَرْبَعُونَ — qırx; kitab otuz, qələm qırxdır.",["ثَلَاثُونَ","أَرْبَعُونَ"]),
L("q47_55","رَأَيْتُ إِحْدَى عَشْرَةَ سَفِينَةً فِي الْبَحْرِ.",["Dənizdə on bir gəmi gördüm.","Dənizdə on iki gəmi gördüm.","Gəmidə on bir kişi gördüm."],"إِحْدَى عَشْرَةَ — on bir (qadın cinsi); سَفِينَةً — gəmi, فِي الْبَحْرِ — dənizdə.",["أَحَدَ عَشَرَ","سَفِينَةٌ"]),
O("q47_56","Evdə on bir otaq var.",["فِي","الْبَيْتِ","إِحْدَى","عَشْرَةَ","غُرْفَةً","أَحَدَ"],"فِي الْبَيْتِ إِحْدَى عَشْرَةَ غُرْفَةً","غُرْفَةٌ qadındır: إِحْدَى عَشْرَةَ; sayılan təkdə və mənsubdur.",["أَحَدَ عَشَرَ","غُرْفَةٌ"]),
O("q47_57","Dənizdə on doqquz gəmi var.",["فِي","الْبَحْرِ","تِسْعَ","عَشْرَةَ","سَفِينَةً","تِسْعَةَ"],"فِي الْبَحْرِ تِسْعَ عَشْرَةَ سَفِينَةً","سَفِينَةٌ qadındır: تِسْعَ عَشْرَةَ.",["تِسْعَةَ عَشَرَ","سَفِينَةٌ"]),
O("q47_58","Bizim min kitabımız var.",["عِنْدَنَا","أَلْفُ","كِتَابٍ","كِتَابًا"],"عِنْدَنَا أَلْفُ كِتَابٍ","أَلْفُ + təkdə məcrur isim (izafə).",["أَلْفٌ","كِتَابٌ"]),
M("q47_59",{"اثْنَا عَشَرَ":"on iki","أَرْبَعُونَ":"qırx","مِائَةٌ":"yüz","أَلْفٌ":"min"}),
P("q47_60","Ərəbcəsini seç",["أَلْفٌ","مِائَةٌ","عِشْرُونَ"],"أَلْفٌ — min; مِائَةٌ — yüz.",["أَلْفٌ","مِائَةٌ"],az="min"),
]
l5=[
C("q47_61","إِنَّ فِي السَّنَةِ ___ شَهْرًا وَفِي الْبَيْتِ ___ غُرْفَةً.",["اثْنَيْ عَشَرَ ... إِحْدَى عَشْرَةَ","اثْنَا عَشَرَ ... إِحْدَى عَشْرَةَ","اثْنَيْ عَشَرَ ... أَحَدَ عَشَرَ"],"Həqiqətən, ildə on iki ay var, evdə isə on bir otaq var.","إِنَّ-dən sonra 12 mənsub olur: اثْنَيْ عَشَرَ; غُرْفَةٌ qadındır — إِحْدَى عَشْرَةَ.",["إِنَّ","اثْنَا عَشَرَ","أَحَدَ عَشَرَ","غُرْفَةٌ"],"İki boşluq"),
C("q47_62","رَأَيْتُ ___ رَجُلًا وَ___ امْرَأَةً.",["ثَلَاثَةَ عَشَرَ ... ثَلَاثِينَ","ثَلَاثَ عَشْرَةَ ... ثَلَاثِينَ","ثَلَاثَةَ عَشَرَ ... ثَلَاثُونَ"],"On üç kişi və otuz qadın gördüm.","رَجُلٌ kişidir — ثَلَاثَةَ عَشَرَ; ثَلَاثُونَ tamamlıqda ثَلَاثِينَ olur.",["ثَلَاثُونَ","رَجُلٌ","امْرَأَةٌ"],"Kişi və qadın"),
C("q47_63","كَانَ فِي الْقَرْيَةِ ___ رَجُلًا.",["عِشْرُونَ","عِشْرِينَ"],"Kənddə iyirmi kişi var idi.","كَانَ-ın ismi mərfudur: فِي الْقَرْيَةِ xəbərdir, عِشْرُونَ isə ismdir.",["كَانَ","عِشْرُونَ","قَرْيَةٌ"],"كَانَ-dan sonra"),
C("q47_64","يَعْلَمُ الْوَلَدُ أَنَّ فِي الْبَيْتِ ___ كِتَابًا.",["ثَلَاثِينَ","ثَلَاثُونَ"],"Oğlan bilir ki, evdə otuz kitab var.","أَنَّ-dən sonra isim mənsub olur: ثَلَاثُونَ → ثَلَاثِينَ.",["أَنَّ","ثَلَاثُونَ","كِتَابٌ"],"أَنَّ-dən sonra"),
C("q47_75","رَأَيْتُ ___ امْرَأَةً فِي السُّوقِ.",["اثْنَتَيْ عَشْرَةَ","اثْنَتَا عَشْرَةَ","اثْنَيْ عَشَرَ","اثْنَا عَشَرَ"],"Bazarda on iki qadın gördüm.","امْرَأَةٌ qadındır, tamamlıq mənsubdur: اثْنَتَيْ عَشْرَةَ.",["اثْنَا عَشَرَ","امْرَأَةٌ","سُوقٌ"],"Qadın isimlə 12"),
E("q47_65","إِنَّ عِنْدَهُ ___ جَمَلًا.",["ثَلَاثِينَ","ثَلَاثُونَ"],"Həqiqətən, onun otuz dəvəsi var.","إِنَّ-nin ismi mənsubdur: ثَلَاثِينَ.",["إِنَّ","ثَلَاثُونَ","جَمَلٌ"]),
E("q47_66","عِنْدِي مِائَةُ جَمَلٍ وَأَلْفُ ___",["نَاقَةٍ","نَاقَةً","نَاقَةٌ"],"Mənim yüz dəvəm və min dişi dəvəm var.","أَلْفٌ izafə qurur: sayılan təkdə və məcrurdur — نَاقَةٍ.",["مِائَةٌ","أَلْفٌ","نَاقَةٌ"]),
E("q47_67","فِي الْبَلَدِ اثْنَتَا عَشْرَةَ ___",["مَدِينَةً","مَدِينَةٌ","مَدِينَةٍ"],"Ölkədə on iki şəhər var.","Sayılan isim 11–19-dan sonra təkdə və mənsubdur — مَدِينَةً.",["اثْنَا عَشَرَ","مَدِينَةٌ","بَلَدٌ"]),
L("q47_68","كَانَ فِي الْقَرْيَةِ ثَلَاثَةَ عَشَرَ رَجُلًا وَعِشْرُونَ امْرَأَةً.",["Kənddə on üç kişi və iyirmi qadın var idi.","Kənddə on üç qadın və iyirmi kişi var idi.","Kənddə on üç kişi və iyirmi qadın var."],"كَانَ — «var idi» (keçmiş); رَجُلًا — kişi, امْرَأَةً — qadın.",["كَانَ","ثَلَاثَةَ عَشَرَ"] if False else ["كَانَ","تِسْعَةَ عَشَرَ","عِشْرُونَ"]),
L("q47_69","قَرَأَ الْوَلَدُ أَرْبَعَ عَشْرَةَ آيَةً ثُمَّ ذَهَبَ إِلَى الْبَيْتِ.",["Oğlan on dörd ayə oxudu, sonra evə getdi.","Oğlan on dörd ayə oxudu, sonra evdən çıxdı.","Oğlan qırx ayə oxudu, sonra evə getdi."],"أَرْبَعَ عَشْرَةَ — on dörd (qadın cinsi), أَرْبَعُونَ isə qırxdır; إِلَى الْبَيْتِ — evə.",["قَرَأَ","ذَهَبَ","أَرْبَعُونَ"]),
O("q47_70","Mənim on üç kitabım var idi.",["كَانَ","عِنْدِي","ثَلَاثَةَ","عَشَرَ","كِتَابًا","ثَلَاثَ"],"كَانَ عِنْدِي ثَلَاثَةَ عَشَرَ كِتَابًا","كِتَابٌ kişi cinsindədir: ثَلَاثَةَ عَشَرَ; sayılan təkdə və mənsubdur.",["كَانَ","عَشَرَةٌ","كِتَابٌ"]),
O("q47_71","Oğlan iyirmi qələm götürdü.",["أَخَذَ","الْوَلَدُ","عِشْرِينَ","قَلَمًا","عِشْرُونَ"],"أَخَذَ الْوَلَدُ عِشْرِينَ قَلَمًا","Onluq tamamlıqdır, ona görə ـِينَ ilə gəlir; sayılan təkdə və mənsubdur.",["أَخَذَ","عِشْرُونَ","قَلَمٌ"]),
O("q47_72","Şəhərdə on iki məscid və iyirmi bazar var.",["فِي","الْمَدِينَةِ","اثْنَا","عَشَرَ","مَسْجِدًا","وَعِشْرُونَ","سُوقًا","اثْنَيْ"],"فِي الْمَدِينَةِ اثْنَا عَشَرَ مَسْجِدًا وَعِشْرُونَ سُوقًا","Burada saylar mübtədadır (mərfu): اثْنَا عَشَرَ və عِشْرُونَ; sayılanlar təkdə və mənsubdur.",["اثْنَا عَشَرَ","عِشْرُونَ","مَسْجِدٌ","سُوقٌ"]),
M("q47_73",{"ثَلَاثُونَ":"otuz","أَحَدَ عَشَرَ":"on bir","تِسْعَةَ عَشَرَ":"on doqquz","مِائَةٌ":"yüz"}),
P("q47_74","Qadın cinsini seç",["خَمْسَ عَشْرَةَ","خَمْسَةَ عَشَرَ","عِشْرُونَ"],"Qadın isimlə 13–19-da təklik əks cinsdə olmur, عَشْرَةَ isə qadın formasındadır: خَمْسَ عَشْرَةَ.",["خَمْسٌ","عَشْرٌ"],az="on beş (qadın cinsində)"),
]
lessons["47"]={"level4":l4,"level5":l5}

# ---------------- 48
l4=[
C("q48_46","يَكُونُ الْوَلَدُ ___ فِي الْبَيْتِ.",["سَعِيدًا","سَعِيدٌ"],"Oğlan evdə xoşbəxt olur.","يَكُونُ-in xəbəri mənsubdur — سَعِيدًا.",["يَكُونُ","سَعِيدٌ"],"يَكُونُ-in xəbəri"),
C("q48_47","___ سَعِيدًا فِي بَيْتِكَ.",["كُنْ","كَانَ"],"Evində xoşbəxt ol.","«Ol» əmri كُنْ-dir; كَانَ keçmiş zamandır («idi»).",["كُنْ","سَعِيدٌ"],"«Ol» əmri"),
C("q48_48","مَا زَالَ ___ صَغِيرًا.",["أَخُوهُ","أَخَاهُ","أَخِيهِ"],"Qardaşı hələ də balacadır.","مَا زَالَ-ın ismi mərfudur: أَخٌ izafədə mərfu halda أَخُو olur — أَخُوهُ.",["مَا زَالَ","أَخٌ","صَغِيرٌ"],"أَخٌ mərfu halda"),
C("q48_49","رَأَيْتُ ___ فِي السُّوقِ.",["أَخَاكَ","أَخُوكَ"],"Qardaşını bazarda gördüm.","Tamamlıq mənsubdur: أَخٌ izafədə mənsub halda أَخَا olur — أَخَاكَ.",["أَخٌ","سُوقٌ"],"أَخٌ mənsub halda"),
E("q48_50","ذَهَبَ الْوَلَدُ مَعَ ___",["أَبِيهِ","أَبُوهُ","أَبَاهُ"],"Oğlan atası ilə getdi.","مَعَ-dən sonra isim məcrurdur: أَبٌ izafədə məcrur halda أَبِي olur — أَبِيهِ.",["مَعَ","أَبٌ","وَلَدٌ"]),
E("q48_51","أَصْبَحَ الْبَيْتُ ___",["قَدِيمًا","قَدِيمٌ","قَدِيمٍ"],"Ev köhnə oldu.","أَصْبَحَ-ın xəbəri mənsubdur — قَدِيمًا.",["أَصْبَحَ","قَدِيمٌ","بَيْتٌ"]),
E("q48_52","كَانَ أَبُوكَ ___",["سَعِيدًا","سَعِيدٌ","سَعِيدٍ"],"Atan xoşbəxt idi.","كَانَ-ın xəbəri mənsubdur — سَعِيدًا.",["كَانَ","أَبٌ","سَعِيدٌ"]),
L("q48_53","كُنَّا نَذْهَبُ إِلَى الْمَسْجِدِ مَعَ أَبِينَا.",["Atamızla birlikdə məscidə gedərdik.","Atamızla birlikdə məscidə getdik.","Atamız məscidə gedərdi."],"كُنَّا + muzari — keçmişdə təkrarlanan hərəkət (gedərdik); كُنَّا «biz» deməkdir.",["كُنَّا","أَبٌ","مَسْجِدٌ"]),
L("q48_54","أَصْبَحَ الْقَصْرُ قَدِيمًا.",["Saray köhnə oldu.","Saray köhnədir.","Saray yeni oldu."],"أَصْبَحَ — «oldu»; قَدِيمًا — köhnə.",["أَصْبَحَ","قَصْرٌ","قَدِيمٌ"]),
O("q48_55","Kənddə yaşayardım.",["كُنْتُ","أَسْكُنُ","فِي","قَرْيَةٍ","كُنَّا"],"كُنْتُ أَسْكُنُ فِي قَرْيَةٍ","كُنْتُ + muzari — keçmişdə təkrarlanan hərəkət; فِي-dən sonra məcrur.",["كُنْتُ","قَرْيَةٌ"]),
O("q48_56","Qardaşın hələ də xəstədir.",["مَا","زَالَ","أَخُوكَ","مَرِيضًا","أَخَاكَ"],"مَا زَالَ أَخُوكَ مَرِيضًا","مَا زَالَ-ın ismi mərfu (أَخُوكَ), xəbəri mənsubdur (مَرِيضًا).",["مَا زَالَ","أَخٌ","مَرِيضٌ"]),
O("q48_57","Oğlan xoşbəxt oldu.",["أَصْبَحَ","الْوَلَدُ","سَعِيدًا","سَعِيدٌ"],"أَصْبَحَ الْوَلَدُ سَعِيدًا","أَصْبَحَ-ın ismi mərfu, xəbəri mənsubdur.",["أَصْبَحَ","وَلَدٌ","سَعِيدٌ"]),
M("q48_58",{"كُنْتُمْ":"idiniz","سَعِيدٌ":"xoşbəxt","تُرَابٌ":"torpaq, toz","كُنْ":"ol"}),
P("q48_59","Şəxs formasını seç",["كُنَّا","كُنْتُمْ","كُنْتُ"],"كُنَّا — «idik» (biz); كُنْتُمْ — «idiniz»; كُنْتُ — «idim».",["كُنَّا","كُنْتُمْ","كُنْتُ"],az="idik"),
C("q48_60","أَصْبَحَتِ الْبِنْتُ ___",["سَعِيدَةً","سَعِيدًا"],"Qız xoşbəxt oldu.","Xəbər mənsubdur və ismə cinsdə uyğundur: بِنْتٌ qadındır — سَعِيدَةً.",["أَصْبَحَ","سَعِيدٌ","بِنْتٌ"],"Xəbər ismə uyğun"),
]
l5=[
C("q48_61","كَانَ ___ يَأْمُرُ ___ بِالصَّلَاةِ.",["أَبُوكَ ... أَخَاكَ","أَبَاكَ ... أَخَاكَ","أَبُوكَ ... أَخُوكَ"],"Atan qardaşına namazı əmr edərdi.","كَانَ-ın ismi mərfudur: أَبُوكَ; يَأْمُرُ-un tamamlığı mənsubdur: أَخَاكَ.",["كَانَ","يَأْمُرُ","أَبٌ","أَخٌ"],"İki boşluq"),
C("q48_62","أَصْبَحَ ___ غَنِيًّا وَمَا زَالَ ___ كَرِيمًا.",["الرَّجُلُ ... أَخُوهُ","الرَّجُلَ ... أَخُوهُ","الرَّجُلُ ... أَخَاهُ"],"Kişi varlı oldu, qardaşı isə hələ də səxavətlidir.","أَصْبَحَ və مَا زَالَ-ın ismləri mərfudur: الرَّجُلُ، أَخُوهُ.",["أَصْبَحَ","مَا زَالَ","غَنِيٌّ","كَرِيمٌ","أَخٌ"],"İki boşluq"),
C("q48_63","إِنَّ ___ لَا يَزَالُ مَرِيضًا.",["أَخَاكَ","أَخُوكَ"],"Həqiqətən, qardaşın hələ də xəstədir.","إِنَّ-dən sonra isim mənsubdur: أَخَاكَ.",["إِنَّ","أَخٌ","مَرِيضٌ"],"إِنَّ + أَخٌ"),
C("q48_64","لَمْ يَكُنْ أَبُوكَ ___",["كَاذِبًا","كَاذِبٌ"],"Atan yalançı deyildi.","لَمْ يَكُنْ-in xəbəri mənsubdur — كَاذِبًا.",["لَمْ","يَكُنْ","أَبٌ","كَاذِبٌ"],"لَمْ يَكُنْ"),
C("q48_65","لَنْ ___ الْمُؤْمِنُ كَاذِبًا.",["يَكُونَ","يَكُونُ","يَكُنْ","كُنْ"],"Mömin heç vaxt yalançı olmayacaq.","لَنْ-dən sonra muzari mənsub olur: يَكُونَ.",["لَنْ","يَكُونُ","مُؤْمِنٌ","كَاذِبٌ"],"لَنْ-dən sonra"),
E("q48_66","كَانَ الْوَلَدُ يَذْهَبُ إِلَى بَيْتِ ___",["أَخِيهِ","أَخُوهُ","أَخَاهُ"],"Oğlan qardaşının evinə gedərdi.","إِلَى-dən sonra isim məcrurdur: أَخٌ izafədə məcrur halda أَخِي olur — أَخِيهِ.",["كَانَ","أَخٌ","بَيْتٌ"]),
E("q48_67","مَا زَالَتِ السَّفِينَةُ ___",["كَبِيرَةً","كَبِيرَةٌ","كَبِيرَةٍ","كَبِيرًا"],"Gəmi hələ də böyükdür.","Xəbər mənsub və ismə cinsdə uyğundur: سَفِينَةٌ qadındır — كَبِيرَةً.",["مَا زَالَ","سَفِينَةٌ","كَبِيرٌ"]),
E("q48_68","جَاءَ أَخُو الْوَلَدِ وَسَأَلَ عَنْ ___",["أَبِيهِ","أَبُوهُ","أَبَاهُ"],"Oğlanın qardaşı gəldi və atasını soruşdu.","عَنْ-dən sonra isim məcrurdur: أَبِيهِ.",["جَاءَ","سَأَلَ","أَبٌ","أَخٌ"]),
L("q48_69","إِنَّ أَخَاكَ لَا يَزَالُ فِي الْبَيْتِ.",["Həqiqətən, qardaşın hələ də evdədir.","Həqiqətən, qardaşın evdə idi.","Qardaşın evdən çıxdı."],"لَا يَزَالُ — «hələ də»; إِنَّ — «həqiqətən».",["إِنَّ","أَخٌ","بَيْتٌ"]),
L("q48_70","كُنْتُمْ تَشْكُرُونَ اللَّهَ فِي كُلِّ حَالٍ.",["Hər halda Allaha şükür edərdiniz.","Hər halda Allaha şükür etdiniz.","Hər halda Allaha şükür edirik."],"كُنْتُمْ — «idiniz»; kontekstdə كَانَ + muzari — təkrarlanan hərəkət («edərdiniz»).",["كُنْتُمْ","يَشْكُرُ","كُلُّ","حَالٌ"]),
O("q48_71","Qardaşım hələ də Quran oxuyur.",["مَا","زَالَ","أَخِي","يَقْرَأُ","الْقُرْآنَ","أَخُو"],"مَا زَالَ أَخِي يَقْرَأُ الْقُرْآنَ","مَا زَالَ-dan sonra isim (أَخِي) mərfudur; xəbər muzari felidir.",["مَا زَالَ","أَخٌ","يَقْرَأُ","قُرْآنٌ"]),
O("q48_72","Qardaşım varlı və xoşbəxt oldu.",["أَصْبَحَ","أَخِي","غَنِيًّا","وَسَعِيدًا","أَخُو"],"أَصْبَحَ أَخِي غَنِيًّا وَسَعِيدًا","أَصْبَحَ-ın xəbərləri mənsubdur: غَنِيًّا وَسَعِيدًا.",["أَصْبَحَ","أَخٌ","غَنِيٌّ","سَعِيدٌ"]),
O("q48_73","Qardaşın hələ də balacadır.",["لَا","يَزَالُ","أَخُوكَ","صَغِيرًا","أَخَاكَ"],"لَا يَزَالُ أَخُوكَ صَغِيرًا","لَا يَزَالُ-ın ismi mərfu (أَخُوكَ), xəbəri mənsubdur.",["مَا زَالَ","أَخٌ","صَغِيرٌ"]),
M("q48_74",{"تُرَابٌ":"torpaq, toz","يَأْمُرُ":"əmr edir","يَكُونُ":"olur, olacaq","كُنْ":"ol"}),
P("q48_75","Cərr formasını seç",["أَبِيكَ","أَبُوكَ","أَبَاكَ"],"إِلَى-dən sonra məcrur: أَبٌ izafədə məcrur halda أَبِي olur — أَبِيكَ.",["أَبٌ","إِلَى"],az="إِلَى + atan (məcrur halda)"),
]
lessons["48"]={"level4":l4,"level5":l5}

# ---------------- 49
l4=[
P("q49_46","Muzarisini seç",["يَبْدَأُ","يَبْدِأُ","يَبْدُأُ"],"Məhmuz fel adi qaydada hallanır: بَدَأَ — يَبْدَأُ.",["بَدَأَ"],ar="بَدَأَ"),
P("q49_47","Muzarisini seç",["يَرِثُ","يَوْرِثُ","يَرَثُ"],"Misal fel muzaridə و-nu itirir: وَرِثَ — يَرِثُ.",["وَرِثَ"],ar="وَرِثَ"),
C("q49_48","___ الرَّجُلُ ابْنَهُ كِتَابًا.",["يَهَبُ","يَهِبُ"],"Kişi oğluna kitab bağışlayır.","وَهَبَ — يَهَبُ: و düşür, ه boğaz hərfi olduğundan fəthə gəlir.",["وَهَبَ"],"«Bağışlayır» mənasında"),
C("q49_49","___ الرَّجُلُ الْوَلَدَ عَنِ الْمِفْتَاحِ.",["سَأَلَ","وَصَلَ"],"Kişi oğlandan açar haqqında soruşdu.","سَأَلَ — «soruşdu» (məhmuz fel); وَصَلَ — «çatdı».",["سَأَلَ","وَصَلَ","مِفْتَاحٌ"],"«Soruşdu» mənasında"),
C("q49_50","___ الْمَرْأَةُ إِلَى الْمَدِينَةِ.",["وَصَلَتِ","وَصَلَ"],"Qadın şəhərə çatdı.","Fail qadındır (الْمَرْأَةُ) — felə ت əlavə olunur: وَصَلَتِ.",["وَصَلَ","امْرَأَةٌ","مَدِينَةٌ"],"Qadın fail"),
C("q49_51","___ الْقَلَمَ يَا وَلَدُ.",["خُذْ","يَأْخُذُ"],"Qələmi götür, ey oğlan.","Əmrdə أَخَذَ-ın həmzəsi düşür: خُذْ; يَأْخُذُ xəbər formasıdır.",["أَخَذَ","خُذْ","قَلَمٌ","وَلَدٌ"],"Əmr forması"),
E("q49_52","وَضَعَ الْوَلَدُ الْقَلَمَ عَلَى ___",["الْبَابِ","الْبَابُ","الْبَابَ"],"Oğlan qələmi qapının üstünə qoydu.","عَلَى-dən sonra isim məcrurdur — الْبَابِ.",["وَضَعَ","عَلَى","بَابٌ"]),
E("q49_53","أَمَرَ الْمَلِكُ ___",["الرَّجُلَ","الرَّجُلُ","الرَّجُلِ"],"Padşah kişiyə əmr etdi.","Tamamlıq mənsubdur — الرَّجُلَ.",["أَمَرَ","مَلِكٌ","رَجُلٌ"]),
E("q49_54","وَرِثَ الْوَلَدُ ___ مِنْ أَبِيهِ",["مَالًا","مَالٌ","مَالٍ"],"Oğlan atasından mal miras aldı.","Tamamlıq qeyri-müəyyən və mənsubdur — مَالًا.",["وَرِثَ","مَالٌ","أَبٌ"]),
L("q49_55","وَعَدَ الرَّجُلُ ابْنَهُ بِقَلَمٍ جَدِيدٍ.",["Kişi oğluna yeni qələm vəd etdi.","Kişi oğluna yeni qələm aldı.","Kişi oğluna yeni qələm vəd edir."],"وَعَدَ — «vəd etdi» (keçmiş); muzari يَعِدُ olardı («vəd edir»).",["وَعَدَ","قَلَمٌ","جَدِيدٌ"]),
L("q49_56","قَرَأْتُ الْكِتَابَ ثُمَّ وَضَعْتُهُ عَلَى السَّرِيرِ.",["Kitabı oxudum, sonra onu çarpayının üstünə qoydum.","Kitabı oxudum, sonra onu çarpayının altına qoydum.","Kitabı oxuyuram, sonra onu çarpayının üstünə qoyacağam."],"عَلَى — «üstünə»; قَرَأْتُ və وَضَعْتُ keçmiş zamandır, ـتُ — «mən».",["قَرَأَ","وَضَعَ","سَرِيرٌ"]),
O("q49_57","Qadın evə çatdı.",["وَصَلَتِ","الْمَرْأَةُ","إِلَى","الْبَيْتِ","وَصَلَ"],"وَصَلَتِ الْمَرْأَةُ إِلَى الْبَيْتِ","Qadın fail üçün وَصَلَتِ; إِلَى-dən sonra məcrur.",["وَصَلَ","امْرَأَةٌ","بَيْتٌ"]),
O("q49_58","Atamdan yol haqqında soruşdum.",["سَأَلْتُ","أَبِي","عَنِ","الطَّرِيقِ","أَبُو"],"سَأَلْتُ أَبِي عَنِ الطَّرِيقِ","سَأَلَ + تُ = سَأَلْتُ; عَنْ-dən sonra məcrur — الطَّرِيقِ.",["سَأَلَ","أَبٌ","طَرِيقٌ"]),
O("q49_59","Kitabı götür və onu çarpayının üstünə qoy.",["خُذِ","الْكِتَابَ","وَضَعْهُ","عَلَى","السَّرِيرِ","السَّرِيرَ"],"خُذِ الْكِتَابَ وَضَعْهُ عَلَى السَّرِيرِ","Əmrdə أَخَذَ → خُذْ, وَضَعَ → ضَعْ (و və həmzə düşür); عَلَى-dən sonra məcrur.",["أَخَذَ","وَضَعَ","كِتَابٌ","سَرِيرٌ"]),
M("q49_60",{"أَمَرَ":"əmr etdi","أَذِنَ":"icazə verdi","وَرِثَ":"miras aldı","وَهَبَ":"bağışladı"}),
]
l5=[
C("q49_61","___ الرَّجُلُ الْكِتَابَ وَ___ الْوَلَدُ الْقَلَمَ.",["يَأْخُذُ ... يَجِدُ","يَأْخُذُ ... يَوْجِدُ","يَخُذُ ... يَجِدُ"],"Kişi kitabı götürür, oğlan isə qələmi tapır.","أَخَذَ — يَأْخُذُ (məhmuz, adi); وَجَدَ — يَجِدُ (misal, و düşür).",["أَخَذَ","وَجَدَ","كِتَابٌ","قَلَمٌ"],"«Götürür» və «tapır»"),
C("q49_62","قَرَأَتِ الْبِنْتُ ___ وَوَضَعَتْهُ عَلَى ___.",["الْكِتَابَ ... السَّرِيرِ","الْكِتَابُ ... السَّرِيرِ","الْكِتَابَ ... السَّرِيرَ"],"Qız kitabı oxudu və onu çarpayının üstünə qoydu.","Tamamlıq mənsubdur: الْكِتَابَ; عَلَى-dən sonra məcrur: السَّرِيرِ.",["قَرَأَ","وَضَعَ","عَلَى","بِنْتٌ"],"İki boşluq"),
C("q49_63","الْبِنْتُ لَا ___ الْقَلَمَ عَلَى السَّرِيرِ.",["تَجِدُ","يَجِدُ","تَوْجِدُ"],"Qız qələmi çarpayının üstündə tapmır.","Fail qadındır — muzari ت ilə başlayır; misal fel olduğu üçün و düşür: تَجِدُ.",["وَجَدَ","بِنْتٌ","قَلَمٌ"],"Qadın fail, misal fel"),
C("q49_64","لَنْ ___ الرَّجُلُ الْكِتَابَ.",["يَجِدَ","يَجِدُ","يَجِدْ"],"Kişi kitabı heç vaxt tapmayacaq.","لَنْ-dən sonra muzari mənsub olur: يَجِدَ.",["لَنْ","وَجَدَ","كِتَابٌ"],"لَنْ-dən sonra"),
C("q49_65","إِنَّ ___ يَسْأَلُ ___ عَنِ الطَّرِيقِ.",["الرَّجُلَ ... الْوَلَدَ","الرَّجُلُ ... الْوَلَدَ","الرَّجُلَ ... الْوَلَدُ"],"Həqiqətən, kişi oğlandan yol haqqında soruşur.","إِنَّ-nin ismi mənsubdur (الرَّجُلَ); يَسْأَلُ-un tamamlığı da mənsubdur (الْوَلَدَ).",["إِنَّ","سَأَلَ","رَجُلٌ","وَلَدٌ"],"İki boşluq"),
E("q49_66","كَانَ الرَّجُلُ يَعِدُ ___ بِالْمَالِ.",["ابْنَهُ","ابْنُهُ","ابْنِهِ"],"Kişi oğluna mal vəd edərdi.","يَعِدُ-un tamamlığı mənsubdur — ابْنَهُ.",["كَانَ","وَعَدَ","ابْنٌ","مَالٌ"]),
E("q49_67","يَقْرَأُ الْوَلَدُ الْكِتَابَ ثُمَّ يَضَعُهُ عَلَى ___",["السَّرِيرِ","السَّرِيرُ","السَّرِيرَ"],"Oğlan kitabı oxuyur, sonra onu çarpayının üstünə qoyur.","عَلَى-dən sonra isim məcrurdur — السَّرِيرِ.",["قَرَأَ","وَضَعَ","سَرِيرٌ"]),
E("q49_68","وَصَلَ الرَّجُلُ إِلَى بَيْتِ ___",["أَخِيهِ","أَخُوهُ","أَخَاهُ"],"Kişi qardaşının evinə çatdı.","إِلَى بَيْتِ-dən sonra məcrur: أَخٌ izafədə məcrur halda أَخِي olur — أَخِيهِ.",["وَصَلَ","أَخٌ","بَيْتٌ"]),
L("q49_69","كَانَ الرَّجُلُ يَأْخُذُ الْقَلَمَ وَيَكْتُبُ فِي الْكِتَابِ.",["Kişi qələmi götürüb kitabda yazardı.","Kişi qələmi götürüb kitabı oxuyardı.","Kişi qələmi götürüb kitabda yazdı."],"كَانَ + muzari — təkrarlanan hərəkət («yazardı»); فِي الْكِتَابِ — kitabda.",["كَانَ","أَخَذَ","كَتَبَ"]),
L("q49_70","لَمْ يَجِدِ الْوَلَدُ الْمِفْتَاحَ فَسَأَلَ أَبَاهُ.",["Oğlan açarı tapmadı və atasından soruşdu.","Oğlan açarı tapdı və atasından soruşdu.","Oğlan açarı tapmır, atasından soruşur."],"لَمْ يَجِدْ — «tapmadı» (inkar); سَأَلَ — «soruşdu».",["لَمْ","وَجَدَ","سَأَلَ","أَبٌ"]),
O("q49_71","Qız kitabı götürdü və onu oxudu.",["أَخَذَتِ","الْبِنْتُ","الْكِتَابَ","وَقَرَأَتْهُ","أَخَذَ"],"أَخَذَتِ الْبِنْتُ الْكِتَابَ وَقَرَأَتْهُ","Qadın fail üçün أَخَذَتِ; ـهُ əvəzliyi kitaba aiddir.",["أَخَذَ","قَرَأَ","بِنْتٌ","كِتَابٌ"]),
O("q49_72","Qadın qələmi götürəcək, sonra onu çarpayının üstünə qoyacaq.",["سَوْفَ","تَأْخُذُ","الْمَرْأَةُ","الْقَلَمَ","ثُمَّ","تَضَعُهُ","عَلَى","السَّرِيرِ","يَأْخُذُ"],"سَوْفَ تَأْخُذُ الْمَرْأَةُ الْقَلَمَ ثُمَّ تَضَعُهُ عَلَى السَّرِيرِ","سَوْفَ gələcəyi bildirir; وَضَعَ → تَضَعُ (و düşür); عَلَى-dən sonra məcrur.",["سَوْفَ","أَخَذَ","وَضَعَ","امْرَأَةٌ","سَرِيرٌ"]),
O("q49_73","Kişi şəhərə çatmadı.",["لَمْ","يَصِلِ","الرَّجُلُ","إِلَى","الْمَدِينَةِ","يَصِلُ"],"لَمْ يَصِلِ الرَّجُلُ إِلَى الْمَدِينَةِ","لَمْ-dən sonra muzari məczum olur; وَصَلَ — يَصِلُ (و düşür).",["لَمْ","وَصَلَ","رَجُلٌ","مَدِينَةٌ"]),
M("q49_74",{"وَجَدَ":"tapdı","أَمَرَ":"əmr etdi","وَضَعَ":"qoydu","سَأَلَ":"soruşdu"}),
P("q49_75","Əmr formasını seç",["خُذْ","يَأْخُذُ","أَخَذَ"],"Əmrdə أَخَذَ-ın həmzəsi düşür: خُذْ («götür»).",["أَخَذَ","خُذْ"],az="götür"),
]
lessons["49"]={"level4":l4,"level5":l5}

# fix ordering of level5 47 by id
for k in lessons:
    for lv in ("level4","level5"):
        lessons[k][lv].sort(key=lambda e:e["id"])

tr={}
tr47={"q47_01":"Mənim on bir kitabım var.","q47_02":"Mənim otuz qələmim var.","q47_06":"Kənddə on beş ağac var.","q47_07":"İyirmi kişi gördüm.","q47_09":"Məsciddə on üç kişi var.","q47_12":"İldə on iki ay var.","q47_14":"Ölkədə on üç kənd var.","q47_16":"Məsciddə on bir kişi var.","q47_17":"Onun qırx dəvəsi var.","q47_21":"On iki kitab oxudum.","q47_22":"Otuz qadın gördüm.","q47_26":"Evdə on iki otaq var.","q47_27":"Mənim yüz kitabım var.","q47_29":"Kənddə otuz qadın var.","q47_31":"Həqiqətən, ildə on iki ay var.","q47_32":"Həqiqətən, kənddə iyirmi kişi var.","q47_35":"Kənddə on dörd ağac var.","q47_36":"Mənim yüz qələmim var.","q47_39":"Kaş ki, mənim iyirmi kitabım olaydı.","q47_40":"Onun otuz dəvəsi və qırx dişi dəvəsi var.","q47_43":"Şəhərdə on doqquz məscid var."}
tr48={"q48_01":"Mömin doğru danışan olur.","q48_02":"Ev hələ də böyükdür.","q48_06":"Doğru danışan ol.","q48_07":"Kişi varlı oldu.","q48_09":"Qardaşım bazara gedərdi.","q48_12":"Ev hələ də böyükdür.","q48_13":"Oğlan hələ də balacadır.","q48_16":"Mömin doğru danışan olur.","q48_17":"Saray hələ də gözəldir.","q48_21":"Qardaşım hələ də xəstədir.","q48_22":"Oğlan böyüdü.","q48_26":"Kişi oğluna namazı əmr edərdi.","q48_27":"Məscid hələ də yaxındır.","q48_29":"Siz doğru danışanlar idiniz.","q48_31":"Kişi kasıb idi, sonra varlı oldu.","q48_32":"İki kişi hələ də balacadır.","q48_35":"Oğlanın atası gəldi.","q48_36":"Qardaşının yanına getdim.","q48_39":"Həqiqətən, mömin yalançı olmaz.","q48_40":"Şəhər böyük oldu.","q48_41":"Atan hələ də məsciddədir.","q48_44":"Siz qafil idiniz."}
tr49={"q49_02":"Oğlan kitabı oxudu.","q49_03":"Oğlan atasından soruşdu.","q49_07":"Oğlan açarı tapmır.","q49_08":"Kişi açarı tapdı.","q49_12":"Kişi şəhərə çatdı.","q49_15":"Namaz başladı.","q49_17":"Kişi yolu tapmır.","q49_18":"Oğlan qələmi götürür.","q49_22":"Kişi evə çatır.","q49_23":"Kişi oğluna vəd edir.","q49_27":"Oğlan kişidən soruşdu.","q49_29":"Oğlan qələmi çarpayının üstünə qoyur.","q49_31":"Oğlan atasından yol haqqında soruşdu.","q49_32":"Kişi yeni bir kitab tapdı.","q49_35":"Kişi evdə açarı tapmır.","q49_36":"Mömin Quran oxuyur.","q49_39":"Kişi kitabı çarpayının üstünə qoydu.","q49_41":"İki kişi məscidə çatdı.","q49_43":"Qadın qardaşından soruşur."}
for t in (tr47,tr48,tr49): tr.update(t)
json.dump({"lessons":lessons,"tr":tr},open("/Users/macbook/Desktop/Lisany-agentler/scratchpad/l45/out_b2_unit8.json","w"),ensure_ascii=False,indent=1)
