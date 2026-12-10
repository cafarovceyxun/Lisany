import json, random
D='/Users/macbook/Desktop/Lisany-agentler/scratchpad/l45/'
src=json.load(open(D+'in_b2_unit7.json'))
def shuf(rng,items): 
    items=list(items); rng.shuffle(items); return items
class B:
    def __init__(s,n,base): s.n=n; s.i=base; s.out=[]
    def _id(s):
        r=f"q{s.n}_{s.i:02d}"; s.i+=1; return r
    def ch(s,kind,prompt,correct,wrongs,tr,hint,focus,label=None):
        id=s._id(); rng=random.Random(id)
        opts=shuf(rng,[correct]+wrongs)
        q={"id":id,"kind":kind}
        if label: q["label"]=label
        q.update(promptAr=prompt,options=opts,answer=opts.index(correct),hint=hint,focus=focus,tr=tr)
        s.out.append(q)
    def c(s,*a,**k): s.ch("choice",*a,**k)
    def e(s,*a,**k): s.ch("ending",*a,**k)
    def l(s,prompt,correct,wrongs,hint,focus):
        id=s._id(); rng=random.Random(id)
        opts=shuf(rng,[correct]+wrongs)
        s.out.append({"id":id,"kind":"listen","promptAr":prompt,"options":opts,"answer":opts.index(correct),"hint":hint,"focus":focus})
    def o(s,az,ans,dis,hint,focus):
        id=s._id(); rng=random.Random(id)
        opts=shuf(rng,ans.split(" ")+dis)
        s.out.append({"id":id,"kind":"order","promptAz":az,"options":opts,"orderAnswer":ans,"hint":hint,"focus":focus})
    def m(s,pairs):
        id=s._id(); s.out.append({"id":id,"kind":"match","pairs":pairs})
    def p(s,label,prompt,correct,wrongs,hint,focus,ar=False):
        id=s._id(); rng=random.Random(id)
        opts=shuf(rng,[correct]+wrongs)
        q={"id":id,"kind":"pick","label":label,("promptAr" if ar else "promptAz"):prompt,"options":opts,"answer":opts.index(correct),"hint":hint,"focus":focus}
        s.out.append(q)

lessons={}
# ================= 44 =================
b=B(44,46)
b.c("لَمْ ___ الْبِنْتُ مِنَ الْغُرْفَةِ.","تَخْرُجِ",["تَخْرُجُ","تَخْرُجَ"],"Qız otaqdan çıxmadı.","لَمْ muzarini cəzm edir: تَخْرُجْ. Ardınca الْ gəldiyi üçün sükun kəsrəyə keçir: تَخْرُجِ الْبِنْتُ.",["لَمْ","يَخْرُجُ"],label="لَمْ + qadın feli")
b.c("لَمْ ___ الْوَلَدُ الْكِتَابَ فِي الْبَيْتِ.","يَجِدِ",["يَجِدُ","يَجِدَ"],"Oğlan kitabı evdə tapmadı.","لَمْ-dən sonra cəzm: يَجِدْ; ardınca الْ gəldiyi üçün kəsrə alır: يَجِدِ الْوَلَدُ.",["لَمْ","يَجِدْ"])
b.c("___ يَأْكُلِ الْوَلَدُ الطَّعَامَ.","لَمَّا",["لَنْ","لَيْسَ"],"Oğlan yeməyi hələ yeməyib.","\"Hələ … məyib\" mənası لَمَّا + cəzmli muzari ilə verilir. لَنْ nasb istəyir, لَيْسَ isə fellə işlənmir.",["لَمَّا","يَأْكُلُ"],label="\"Hələ … məyib\" mənasında")
b.e("الْمَرْأَةُ لَمْ ___ شَيْئًا.","تَسْمَعْ",["تَسْمَعُ","تَسْمَعَ"],"Qadın heç nə eşitmədi.","لَمْ-dən sonra muzari cəzm olunur — sonu sükunludur: تَسْمَعْ.",["لَمْ","يَسْمَعُ"])
b.e("أَنْتُمْ لَمْ ___ الطَّعَامَ.","تَأْكُلُوا",["تَأْكُلُونَ","تَأْكُلْ","تَأْكُلَ"],"Siz yeməyi yemədiniz.","Cəm formada cəzmin əlaməti ن-in düşməsidir: تَأْكُلُونَ → لَمْ تَأْكُلُوا.",["لَمْ","يَأْكُلُ"])
b.e("أَنَا لَمْ ___ إِلَى السُّوقِ.","أَذْهَبْ",["أَذْهَبُ","أَذْهَبَ"],"Mən bazara getmədim.","لَمْ-dən sonra muzari sükunla bitir: أَذْهَبْ.",["لَمْ","ذَهَبَ"])
b.l("لَمْ تَشْرَبِ الْبِنْتُ الْمَاءَ.","Qız suyu içmədi.",["Qız suyu içir.","Qız suyu içdi."],"لَمْ + cəzmli muzari = keçmişdə inkar: \"içmədi\".",["لَمْ","يَشْرَبُ"])
b.l("لَمَّا يَسْمَعِ الْوَلَدُ شَيْئًا.","Oğlan hələ heç nə eşitməyib.",["Oğlan heç nə eşitmədi.","Oğlan heç nə eşidir."],"لَمَّا — \"hələ … məyib\": inkar indiyə qədərdir.",["لَمَّا","يَسْمَعُ"])
b.l("لَمْ تَقْرَئِي الْكِتَابَ.","Sən (qadın) kitabı oxumadın.",["Sən (kişi) kitabı oxumadın.","Sən (qadın) kitabı oxuyursan."],"تَقْرَئِي — 2-ci şəxs qadın: ن düşüb, sonda ـِي qalıb; لَمْ ilə keçmiş inkarı.",["لَمْ","يَقْرَأُ"])
b.o("Kişi bazara getmədi.","لَمْ يَذْهَبِ الرَّجُلُ إِلَى السُّوقِ",["يَذْهَبُ"],"لَمْ-dən sonra cəzm: يَذْهَبِ (ardınca الْ gəldiyi üçün kəsrə).",["لَمْ","ذَهَبَ"])
b.o("Biz kitabı oxumadıq.","لَمْ نَقْرَأِ الْكِتَابَ",["نَقْرَأُ"],"لَمْ + نَقْرَأْ (cəzm); ardınca الْ olduğu üçün نَقْرَأِ.",["لَمْ","يَقْرَأُ"])
b.o("Onlar hələ evdən çıxmayıblar.","لَمَّا يَخْرُجُوا مِنَ الْبَيْتِ",["يَخْرُجُونَ"],"لَمَّا da cəzm edir: cəmdə ن düşür — يَخْرُجُوا.",["لَمَّا","يَخْرُجُ"])
b.m({"يَرْحَمْ":"rəhm edir","يَعْلَمْ":"bilir","يَلِدْ":"doğur","يَذُوقُوا":"dadırlar"})
b.p("Keçmişdə inkar","Sən (qadın) getmədin.","لَمْ تَذْهَبِي",["لَمْ تَذْهَبِينَ","لَمْ تَذْهَبْ"],"2-ci şəxs qadında لَمْ-dən sonra ن düşür: تَذْهَبِينَ → تَذْهَبِي.",["لَمْ","ذَهَبَ"])
b.p("Hələ … məyib","Oğlan hələ yeməyib.","لَمَّا يَأْكُلْ",["لَمْ يَأْكُلْ","لَمَّا يَأْكُلُ"],"\"Hələ … məyib\" = لَمَّا + cəzmli muzari (sonu sükun).",["لَمَّا","يَأْكُلُ"])
L4_44=b.out
b=B(44,61)
b.c("الْمُسْلِمُونَ لَمْ ___ إِلَى السُّوقِ وَلَمْ ___ الْبَيْتَ.","يَذْهَبُوا ... يَدْخُلُوا",["يَذْهَبُونَ ... يَدْخُلُونَ","يَذْهَبُوا ... يَدْخُلُونَ","يَذْهَبُونَ ... يَدْخُلُوا"],"Müsəlmanlar bazara getmədilər və evə girmədilər.","Hər iki لَمْ-dən sonra cəm fel cəzm olunur, ن düşür: يَذْهَبُوا، يَدْخُلُوا.",["لَمْ","مُسْلِمٌ"])
b.c("لَمْ ___ الرَّجُلُ الْمَاءَ إِلَى الْبَيْتِ.","يَحْمِلِ",["يَحْمِلْ","يَحْمِلُ","يَحْمِلَ"],"Kişi suyu evə daşımadı.","Cəzm: يَحْمِلْ. Ardınca الْ (الرَّجُلُ) gəldiyi üçün sükun kəsrəyə keçir: يَحْمِلِ الرَّجُلُ.",["لَمْ","يَحْمِلُ"])
b.c("___ يَكُنِ الْوَلَدُ فِي الْبَيْتِ.","لَمْ",["لَنْ","لَيْسَ"],"Oğlan evdə olmadı.","Keçmişdə sadə inkar üçün لَمْ + cəzmli fel: لَمْ يَكُنْ. لَنْ nasb istəyir, لَيْسَ fellə işlənmir.",["لَمْ","يَكُنْ"],label="Sadəcə keçmiş inkarı")
b.c("إِنَّ ___ لَمْ يَذْهَبُوا إِلَى الْمَسْجِدِ.","الرِّجَالَ",["الرِّجَالُ","الرِّجَالِ"],"Həqiqətən, kişilər məscidə getmədilər.","إِنَّ-dən sonra isim mənsub olur: الرِّجَالَ. Ardınca لَمْ يَذْهَبُوا xəbərdir.",["إِنَّ","لَمْ","رَجُلٌ"])
b.e("أَنْتِ لَمْ ___ الْمَسْجِدَ.","تَدْخُلِي",["تَدْخُلِينَ","تَدْخُلْ","تَدْخُلُ"],"Sən (qadın) məscidə girmədin.","2-ci şəxs qadında cəzmin əlaməti ن-in düşməsidir: تَدْخُلِينَ → لَمْ تَدْخُلِي.",["لَمْ","يَدْخُلُ"])
b.e("الرِّجَالُ لَمْ ___ الْبَابَ.","يَفْتَحُوا",["يَفْتَحُونَ","يَفْتَحِ","يَفْتَحَ"],"Kişilər qapını açmadılar.","Fail fe'ldən əvvəl gəldiyi üçün fel cəmdir; cəzmdə ن düşür: يَفْتَحُوا.",["لَمْ","يَفْتَحُ"])
b.e("أَنَا لَمْ ___ هَذَا الْكِتَابَ.","أَقْرَأْ",["أَقْرَأُ","أَقْرَأَ"],"Mən bu kitabı oxumadım.","لَمْ-dən sonra muzari sükunla bitir: أَقْرَأْ.",["لَمْ","يَقْرَأُ"])
b.l("لَمَّا يَشْرَبِ الرِّجَالُ الْمَاءَ.","Kişilər suyu hələ içməyiblər.",["Kişilər suyu içmədilər.","Kişilər suyu içirlər."],"لَمَّا — \"hələ … məyib\"; gözlənti qalır.",["لَمَّا","يَشْرَبُ"])
b.l("ذَهَبَ الْوَلَدُ إِلَى الْمَسْجِدِ وَلَمْ يَرْجِعْ.","Oğlan məscidə getdi və qayıtmadı.",["Oğlan məscidə getmədi və qayıtdı.","Oğlan məscidə gedir və qayıdır."],"ذَهَبَ — getdi; وَلَمْ يَرْجِعْ — qayıtmadı.",["لَمْ","يَرْجِعُ"])
b.l("أَنْتُمْ لَمْ تَعْلَمُوا ذَلِكَ.","Siz onu bilmədiniz.",["Siz onu bilirsiniz.","Sən onu bilmədin."],"تَعْلَمُوا — \"siz\" cəm, ن düşüb: لَمْ ilə inkar.",["لَمْ","يَعْلَمُ"])
b.o("Müsəlmanlar evə girmədilər.","الْمُسْلِمُونَ لَمْ يَدْخُلُوا الْبَيْتَ",["يَدْخُلُونَ"],"Cəm fail əvvəldədir, fel də cəmdir; لَمْ-dən sonra ن düşür: يَدْخُلُوا.",["لَمْ","مُسْلِمٌ"])
b.o("Qadın hələ evə qayıtmayıb.","لَمَّا تَرْجِعِ الْمَرْأَةُ إِلَى الْبَيْتِ",["تَرْجِعُ"],"لَمَّا + cəzmli fel; ardınca الْ gəldiyi üçün تَرْجِعِ.",["لَمَّا","يَرْجِعُ"])
b.o("Sən (qadın) qapını açmadın.","أَنْتِ لَمْ تَفْتَحِي الْبَابَ",["تَفْتَحِينَ"],"2-ci şəxs qadında ن düşür: تَفْتَحِينَ → لَمْ تَفْتَحِي.",["لَمْ","يَفْتَحُ"])
b.m({"لَمْ":"yox, -madı/-mədi","لَمَّا":"hələ … məyib","يَجِدْ":"tapır","يَرْحَمْ":"rəhm edir"})
b.p("Hələ … məyib","Onlar hələ evə girməyiblər.","لَمَّا يَدْخُلُوا الْبَيْتَ",["لَمَّا يَدْخُلُونَ الْبَيْتَ","لَمْ يَدْخُلُوا الْبَيْتَ"],"\"Hələ … məyib\" üçün لَمَّا; cəm fel cəzmdə ن-ni itirir.",["لَمَّا","يَدْخُلُ"])
L5_44=b.out
lessons["44"]={"level4":L4_44,"level5":L5_44}

# ================= 45 =================
b=B(45,46)
b.c("أُرِيدُ أَنْ ___ الْقُرْآنَ.","أَقْرَأَ",["أَقْرَأُ","أَقْرَأْ"],"Quran oxumaq istəyirəm.","أَنْ-dən sonra muzari NASB olur: أَقْرَأَ (fəthə).",["أَنْ","يَقْرَأُ"])
b.c("الْمُؤْمِنُ ___ اللَّهَ.","يَعْبُدُ",["يَعْبُدَ","يَعْبُدْ"],"Mömin Allaha ibadət edir.","Ədat yoxdur, ona görə muzari RAF halındadır: يَعْبُدُ (damma).",["يَعْبُدُ","مُؤْمِنٌ"])
b.c("لَنْ ___ الرِّجَالُ مِنَ الْبَيْتِ.","يَخْرُجَ",["يَخْرُجُ","يَخْرُجْ"],"Kişilər evdən çıxmayacaq.","لَنْ muzarini nasb edir: يَخْرُجَ (fəthə). Qırıq cəm fail olduğu üçün fel təkdə qalır.",["لَنْ","يَخْرُجُ"])
b.e("تُرِيدُ الْمَرْأَةُ أَنْ ___ الطَّعَامَ.","تَأْكُلَ",["تَأْكُلُ","تَأْكُلْ"],"Qadın yeməyi yemək istəyir.","أَنْ-dən sonra nasb: تَأْكُلَ.",["أَنْ","يَأْكُلُ"])
b.e("أَنْتُمْ لَنْ ___ إِلَى السُّوقِ.","تَذْهَبُوا",["تَذْهَبُونَ","تَذْهَبَ","تَذْهَبْ"],"Siz bazara getməyəcəksiniz.","Cəm formada nasb əlaməti ن-in düşməsidir: تَذْهَبُونَ → لَنْ تَذْهَبُوا.",["لَنْ","ذَهَبَ"])
b.e("أَنْتِ لَمْ ___ الْكِتَابَ.","تَكْتُبِي",["تَكْتُبِينَ","تَكْتُبْ","تَكْتُبُ"],"Sən (qadın) kitabı yazmadın.","2-ci şəxs qadında cəzmdə ن düşür: تَكْتُبِينَ → لَمْ تَكْتُبِي.",["لَمْ","يَكْتُبُ"])
b.l("لَنْ تَشْرَبَ الْبِنْتُ الْمَاءَ.","Qız suyu içməyəcək.",["Qız suyu içmədi.","Qız suyu içir."],"لَنْ + nasb (تَشْرَبَ) = gələcəkdə inkar.",["لَنْ","يَشْرَبُ"])
b.l("يُرِيدُ الرَّجُلُ أَنْ يَفْتَحَ الْبَابَ.","Kişi qapını açmaq istəyir.",["Kişi qapını açmadı.","Kişi qapını açmayacaq."],"يُرِيدُ — istəyir; أَنْ يَفْتَحَ — açmaq (nasb).",["أَنْ","يَفْتَحُ"])
b.l("الْمُسْلِمُونَ لَمْ يَأْكُلُوا الطَّعَامَ.","Müsəlmanlar yeməyi yemədilər.",["Müsəlmanlar yeməyi yeməyəcəklər.","Müsəlmanlar yeməyi yeyirlər."],"لَمْ يَأْكُلُوا — keçmiş inkar, ن düşüb.",["لَمْ","يَأْكُلُ"])
b.o("Mən suyu içmək istəyirəm.","أُرِيدُ أَنْ أَشْرَبَ الْمَاءَ",["أَشْرَبُ"],"أَنْ-dən sonra muzari nasb olunur: أَشْرَبَ.",["أَنْ","يَشْرَبُ"])
b.o("Qız kitabı oxumayacaq.","لَنْ تَقْرَأَ الْبِنْتُ الْكِتَابَ",["تَقْرَأُ"],"لَنْ-dən sonra nasb: تَقْرَأَ (fəthə).",["لَنْ","يَقْرَأُ"])
b.o("Qardaşım evə qayıtmadı.","لَمْ يَرْجِعْ أَخِي إِلَى الْبَيْتِ",["يَرْجِعُ"],"لَمْ-dən sonra cəzm: يَرْجِعْ (sükun).",["لَمْ","يَرْجِعُ"])
b.m({"يَقْرَأُ":"oxuyur","يَأْكُلُ":"yeyir","يَشْرَبُ":"içir","يَحْمِلُ":"daşıyır"})
b.p("Gələcəkdə inkar","Qardaşım yeməyəcək.","لَنْ يَأْكُلَ أَخِي",["لَمْ يَأْكُلْ أَخِي","أَخِي يَأْكُلُ"],"لَنْ — gələcək inkarı, muzari nasb olur: يَأْكُلَ.",["لَنْ","يَأْكُلُ"])
b.p("Keçmişdə inkar","Onlar yazmadılar.","لَمْ يَكْتُبُوا",["لَمْ يَكْتُبُونَ","لَنْ يَكْتُبُوا"],"لَمْ keçmiş inkarıdır; cəmdə ن düşür: يَكْتُبُوا.",["لَمْ","يَكْتُبُ"])
L4_45=b.out
b=B(45,61)
b.c("الرِّجَالُ ___ إِلَى الْمَسْجِدِ وَلَنْ ___ إِلَى السُّوقِ.","يَذْهَبُونَ ... يَذْهَبُوا",["يَذْهَبُوا ... يَذْهَبُوا","يَذْهَبُونَ ... يَذْهَبُونَ","يَذْهَبُوا ... يَذْهَبُونَ"],"Kişilər məscidə gedirlər və bazara getməyəcəklər.","Ədat yoxdursa raf: ن qalır (يَذْهَبُونَ); لَنْ-dən sonra nasb: ن düşür (يَذْهَبُوا).",["لَنْ","رَجُلٌ"])
b.c("لَنْ ___ الرَّجُلُ الْمَاءَ وَلَمْ ___ الطَّعَامَ.","يَشْرَبَ ... يَأْكُلِ",["يَشْرَبُ ... يَأْكُلُ","يَشْرَبْ ... يَأْكُلْ","يَشْرَبَ ... يَأْكُلَ"],"Kişi suyu içməyəcək və yeməyi yemədi.","لَنْ nasb edir (يَشْرَبَ), لَمْ cəzm edir (يَأْكُلْ); ardınca الْ gəldiyi üçün sükun kəsrə olur: يَأْكُلِ.",["لَنْ","لَمْ"])
b.c("أَنْتُمْ تُرِيدُونَ أَنْ ___ لِلَّهِ.","تَسْجُدُوا",["تَسْجُدُونَ","تَسْجُدَ","تَسْجُدْ"],"Siz Allaha səcdə etmək istəyirsiniz.","أَنْ-dən sonra nasb; cəmdə ن düşür: تَسْجُدُونَ → تَسْجُدُوا.",["أَنْ","يَسْجُدُ"])
b.c("ذَهَبَتِ الْمَرْأَةُ إِلَى السُّوقِ وَلَمْ ___ إِلَى الْبَيْتِ.","تَرْجِعْ",["تَرْجِعُ","تَرْجِعَ","تَرْجِعِي"],"Qadın bazara getdi və evə qayıtmadı.","لَمْ cəzm edir: تَرْجِعْ. Fail təkdir (الْمَرْأَةُ), ona görə ـِي yoxdur.",["لَمْ","يَرْجِعُ"])
b.e("الْمَلِكُ لَنْ ___ النَّاسَ.","يَظْلِمَ",["يَظْلِمُ","يَظْلِمْ"],"Hökmdar insanlara zülm etməyəcək.","لَنْ-dən sonra nasb: يَظْلِمَ.",["لَنْ","يَظْلِمُ"])
b.e("الْمُؤْمِنُونَ يُرِيدُونَ أَنْ ___ الْمَسْجِدَ.","يَدْخُلُوا",["يَدْخُلُونَ","يَدْخُلَ","يَدْخُلْ"],"Möminlər məscidə girmək istəyirlər.","أَنْ-dən sonra nasb; cəm formada ن düşür: يَدْخُلُوا.",["أَنْ","يَدْخُلُ"])
b.e("أَنْتِ لَمْ ___ إِلَى الْبَيْتِ.","تَرْجِعِي",["تَرْجِعِينَ","تَرْجِعْ","تَرْجِعَ"],"Sən (qadın) evə qayıtmadın.","2-ci şəxs qadında cəzmdə ن düşür: تَرْجِعِينَ → لَمْ تَرْجِعِي.",["لَمْ","يَرْجِعُ"])
b.l("الرِّجَالُ لَنْ يَسْمَعُوا شَيْئًا.","Kişilər heç nə eşitməyəcəklər.",["Kişilər heç nə eşitmədilər.","Kişilər heç nə eşidirlər."],"لَنْ يَسْمَعُوا — gələcək inkar (nasb, ن düşüb).",["لَنْ","يَسْمَعُ"])
b.l("أَنْتُمْ تُرِيدُونَ أَنْ تَذْكُرُوا اللَّهَ.","Siz Allahı zikr etmək istəyirsiniz.",["Siz Allahı zikr etmədiniz.","Siz Allahı zikr etməyəcəksiniz."],"تُرِيدُونَ — istəyirsiniz; أَنْ تَذْكُرُوا — zikr etmək.",["أَنْ","يَذْكُرُ"])
b.l("ذَهَبَتِ الْبِنْتُ إِلَى الْمَدِينَةِ وَلَنْ تَرْجِعَ.","Qız şəhərə getdi və qayıtmayacaq.",["Qız şəhərə getdi və qayıtmadı.","Qız şəhərə gedir və qayıdır."],"وَلَنْ تَرْجِعَ — gələcəkdə qayıtmayacaq.",["لَنْ","يَرْجِعُ"])
b.o("Qadın şəhərə qayıtmayacaq.","لَنْ تَرْجِعَ الْمَرْأَةُ إِلَى الْمَدِينَةِ",["تَرْجِعُ"],"لَنْ-dən sonra nasb: تَرْجِعَ.",["لَنْ","يَرْجِعُ"])
b.o("Mən Allaha səcdə etmək istəyirəm.","أُرِيدُ أَنْ أَسْجُدَ لِلَّهِ",["أَسْجُدُ"],"أَنْ-dən sonra nasb: أَسْجُدَ.",["أَنْ","يَسْجُدُ"])
b.o("Oğlan məscidə girdi və çıxmadı.","دَخَلَ الْوَلَدُ الْمَسْجِدَ وَلَمْ يَخْرُجْ",["يَخْرُجُ"],"وَلَمْ-dən sonra cəzm: يَخْرُجْ.",["لَمْ","يَخْرُجُ"])
b.m({"لَنْ":"heç vaxt, -mayacaq","لَمْ":"yox, -madı/-mədi","أَنْ":"ki, -maq/-mək","يَسْكُنُ":"yaşayır"})
b.p("Düzgün cümləni seç","Sən (qadın) evə qayıtmayacaqsan.","لَنْ تَرْجِعِي إِلَى الْبَيْتِ",["لَنْ تَرْجِعِينَ إِلَى الْبَيْتِ","لَمْ تَرْجِعِي إِلَى الْبَيْتِ"],"Gələcək inkar: لَنْ + nasb; 2-ci şəxs qadında ن düşür: تَرْجِعِي.",["لَنْ","يَرْجِعُ"])
L5_45=b.out
lessons["45"]={"level4":L4_45,"level5":L5_45}

# ================= 46 =================
b=B(46,46)
b.c("ذَهَبَ الرَّجُلُ مَعَ ___ إِلَى السُّوقِ.","الصَّابِرِينَ",["الصَّابِرُونَ"],"Kişi səbr edənlərlə bazara getdi.","مَعَ ön qoşmadır; ondan sonra isim məcrur olur — cəmdə ـِينَ: الصَّابِرِينَ.",["مَعَ","صَابِرٌ","ـِي"])
b.c("جَاءَ ___ إِلَى الْمَدِينَةِ.","الْمُسْلِمُونَ",["الْمُسْلِمِينَ"],"Müsəlmanlar şəhərə gəldilər.","Fail mərfu olur — düzgün kişi cəmində ـُونَ: الْمُسْلِمُونَ.",["مُسْلِمٌ","ـُونَ"])
b.c("إِنَّ اللَّهَ مَعَ ___.","الصَّابِرِينَ",["الصَّابِرُونَ"],"Həqiqətən, Allah səbr edənlərlədir.","مَعَ-dən sonra məcrur hal: ـِينَ — الصَّابِرِينَ.",["مَعَ","صَابِرٌ","ـِي"])
b.e("رَأَيْتُ ___ فِي الْمَسْجِدِ.","السَّاجِدِينَ",["السَّاجِدُونَ","السَّاجِدَانِ"],"Mən səcdə edənləri məsciddə gördüm.","رَأَيْتُ-nin məfulu mənsubdur — cəmdə ـِينَ: السَّاجِدِينَ.",["سَاجِدٌ","ـِي"])
b.e("لَيْسَ الشَّاكِرُونَ ___.","كَافِرِينَ",["كَافِرُونَ","كَافِرٌ"],"Şükür edənlər kafir deyillər.","لَيْسَ-in xəbəri mənsubdur: كَافِرِينَ (ـِينَ).",["لَيْسَ","كَافِرٌ","ـِي"])
b.e("ذَهَبْتُ إِلَى ___.","الْمُسْلِمِينَ",["الْمُسْلِمُونَ","الْمُسْلِمُو"],"Mən müsəlmanların yanına getdim.","إِلَى ön qoşmadır — ondan sonra məcrur: الْمُسْلِمِينَ.",["إِلَى","مُسْلِمٌ","ـِي"])
b.l("رَأَيْتُ الصَّابِرِينَ فِي الْمَدِينَةِ.","Mən səbr edənləri şəhərdə gördüm.",["Səbr edənlər şəhərdədirlər.","Mən səbr edən kişini şəhərdə gördüm."],"رَأَيْتُ — gördüm; الصَّابِرِينَ — səbr edənləri (mənsub, cəm).",["صَابِرٌ","ـِي"])
b.l("جَاءَ مُؤْمِنُو الْقَرْيَةِ إِلَى السُّوقِ.","Kəndin möminləri bazara gəldi.",["Kəndin möminlərini bazarda gördüm.","Möminlər kənddə deyil."],"مُؤْمِنُو — izafədə ن düşüb: \"kəndin möminləri\".",["مُؤْمِنٌ","ـُونَ"])
b.l("لَيْسَ الظَّالِمُونَ مُفْلِحِينَ.","Zalımlar nicat tapanlar deyillər.",["Zalımlar nicat tapanlardır.","Möminlər nicat tapanlar deyillər."],"لَيْسَ — deyil; الظَّالِمُونَ — zalımlar.",["لَيْسَ","ظَالِمٌ","ـُونَ"])
b.o("Həqiqətən, səbr edənlər şükür edənlərdir.","إِنَّ الصَّابِرِينَ شَاكِرُونَ",["الصَّابِرُونَ","شَاكِرِينَ"],"إِنَّ-nin ismi mənsub (ـِينَ), xəbəri mərfu (ـُونَ) olur.",["إِنَّ","صَابِرٌ","شَاكِرٌ"])
b.o("Mən şükür edənləri və səbr edənləri gördüm.","رَأَيْتُ الشَّاكِرِينَ وَالصَّابِرِينَ",["الشَّاكِرُونَ"],"Məful mənsubdur — cəmdə ـِينَ.",["شَاكِرٌ","صَابِرٌ","ـِي"])
b.o("Məktəbin müəllimləri məscidə getdilər.","ذَهَبَ مُعَلِّمُو الْمَدْرَسَةِ إِلَى الْمَسْجِدِ",["مُعَلِّمُونَ"],"İzafədə ن düşür: مُعَلِّمُو الْمَدْرَسَةِ.",["ـُونَ","إِلَى"])
b.m({"شَاكِرٌ":"şükür edən","صَادِقٌ":"doğru danışan","كَاذِبٌ":"yalançı","ظَالِمٌ":"zalım"})
b.p("Mənsub/məcrur cəmi seç","سَاجِدٌ","سَاجِدِينَ",["سَاجِدُونَ","سَاجِدَاتٌ"],"Mənsub və məcrur halda düzgün kişi cəmi ـِينَ ilə bitir.",["سَاجِدٌ","ـِي"],ar=True)
b.p("Düzgün cümləni seç","Möminlər məsciddə səcdə edirlər.","الْمُؤْمِنُونَ يَسْجُدُونَ فِي الْمَسْجِدِ",["الْمُؤْمِنِينَ يَسْجُدُونَ فِي الْمَسْجِدِ","الْمُؤْمِنُونَ يَسْجُدُوا فِي الْمَسْجِدِ"],"Mübtəda mərfudur (ـُونَ); ədat olmadığı üçün fel rafdadır, ن qalır: يَسْجُدُونَ.",["مُؤْمِنٌ","ـُونَ"])
L4_46=b.out
b=B(46,61)
b.c("لَيْسَ ___ مُفْلِحِينَ وَإِنَّ ___ صَادِقُونَ.","الْكَاذِبُونَ ... الْمُؤْمِنِينَ",["الْكَاذِبِينَ ... الْمُؤْمِنِينَ","الْكَاذِبُونَ ... الْمُؤْمِنُونَ","الْكَاذِبِينَ ... الْمُؤْمِنُونَ"],"Yalançılar nicat tapanlar deyillər və möminlər doğru danışandırlar.","لَيْسَ-dən sonra ism mərfu (ـُونَ), إِنَّ-dən sonra isə mənsub (ـِينَ) olur.",["لَيْسَ","إِنَّ","كَاذِبٌ"])
b.c("جَاءَ ___ الْمَدْرَسَةِ وَرَأَيْتُ ___ الْمَدْرَسَةِ.","مُعَلِّمُو ... مُعَلِّمِي",["مُعَلِّمُونَ ... مُعَلِّمِينَ","مُعَلِّمِي ... مُعَلِّمُو","مُعَلِّمُو ... مُعَلِّمُو"],"Məktəbin müəllimləri gəldi və mən məktəbin müəllimlərini gördüm.","İzafədə ن düşür: fail mərfu — مُعَلِّمُو، məful mənsub — مُعَلِّمِي.",["ـُونَ","ـِي"])
b.c("لَنْ يَذْهَبَ ___ الْمَدْرَسَةِ إِلَى السُّوقِ.","مُعَلِّمُو",["مُعَلِّمُونَ","مُعَلِّمِي","مُعَلِّمِينَ"],"Məktəbin müəllimləri bazara getməyəcək.","Fail mərfudur və ardınca izafə var — ن düşür: مُعَلِّمُو الْمَدْرَسَةِ. Fel təkdə qalır: يَذْهَبَ.",["لَنْ","ـُونَ"])
b.c("إِنَّ ___ لَنْ يَرْجِعُوا إِلَى الْبَيْتِ.","الْمُؤْمِنِينَ",["الْمُؤْمِنُونَ","الْمُؤْمِنُو","الْمُؤْمِنِي"],"Həqiqətən, möminlər evə qayıtmayacaqlar.","إِنَّ-nin ismi mənsubdur: الْمُؤْمِنِينَ; xəbər لَنْ يَرْجِعُوا (ن düşür).",["إِنَّ","لَنْ","ـِي"])
b.e("إِنَّ الظَّالِمِينَ لَنْ ___ فِي الدُّنْيَا.","يَخْلُدُوا",["يَخْلُدُونَ","يَخْلُدَ","يَخْلُدْ"],"Həqiqətən, zalımlar dünyada əbədi qalmayacaqlar.","لَنْ-dən sonra nasb; cəmdə ن düşür: يَخْلُدُوا.",["لَنْ","يَخْلُدُ","ظَالِمٌ"])
b.e("ذَهَبَ الْوَلَدُ إِلَى الْمَسْجِدِ مَعَ ___.","الْمُؤْمِنِينَ",["الْمُؤْمِنُونَ","الْمُؤْمِنُو","الْمُؤْمِنِي"],"Oğlan möminlərlə birlikdə məscidə getdi.","مَعَ-dən sonra məcrur: ـِينَ. Ardınca izafə olmadığı üçün ن qalır.",["مَعَ","مُؤْمِنٌ","ـِي"])
b.e("أُولَئِكَ مُسْلِمُو ___.","الْقَرْيَةِ",["الْقَرْيَةُ","الْقَرْيَةَ"],"Onlar kəndin müsəlmanlarıdır.","İzafədə ikinci söz məcrur olur: مُسْلِمُو الْقَرْيَةِ.",["مُسْلِمٌ","قَرْيَةٌ"])
b.l("لَمْ يَذْهَبِ الْمُؤْمِنُونَ إِلَى السُّوقِ.","Möminlər bazara getmədilər.",["Möminlər bazara getdilər.","Möminlər bazara getməyəcəklər."],"لَمْ يَذْهَبِ — keçmiş inkarı; الْمُؤْمِنُونَ fail.",["لَمْ","مُؤْمِنٌ"])
b.l("هَؤُلَاءِ الْمُسْلِمُونَ لَنْ يَرْجِعُوا إِلَى الْمَدِينَةِ.","Bu müsəlmanlar şəhərə qayıtmayacaqlar.",["Bu müsəlmanlar şəhərə qayıtmadılar.","Bu müsəlmanları şəhərdə gördüm."],"لَنْ يَرْجِعُوا — gələcək inkar.",["لَنْ","مُسْلِمٌ"])
b.l("رَأَيْتُ مُعَلِّمِي الْمَدْرَسَةِ وَالْمُسْلِمِينَ فِي السُّوقِ.","Məktəbin müəllimlərini və müsəlmanları bazarda gördüm.",["Məktəbin müəllimləri və müsəlmanlar bazardadırlar.","Məktəbin müəllimləri və müsəlmanlar bazara getdilər."],"رَأَيْتُ — gördüm; هər iki söz mənsubdur (مُعَلِّمِي، الْمُسْلِمِينَ).".replace("هər","hər"),["ـِي","مُسْلِمٌ"])
b.o("Həqiqətən, müsəlmanlar bazara getmədilər.","إِنَّ الْمُسْلِمِينَ لَمْ يَذْهَبُوا إِلَى السُّوقِ",["الْمُسْلِمُونَ","يَذْهَبُونَ"],"إِنَّ-dən sonra ـِينَ; لَمْ-dən sonra cəm felində ن düşür.",["إِنَّ","لَمْ","ـِي"])
b.o("Qardaşım müsəlmanlarla getmədi.","لَمْ يَذْهَبْ أَخِي مَعَ الْمُسْلِمِينَ",["الْمُسْلِمُونَ","يَذْهَبُ"],"مَعَ-dən sonra məcrur ـِينَ; لَمْ-dən sonra cəzm.",["لَمْ","مَعَ","ـِي"])
b.o("Bunlar məktəbin müəllimləridir.","هَؤُلَاءِ مُعَلِّمُو الْمَدْرَسَةِ",["مُعَلِّمُونَ"],"İzafədə ن düşür: مُعَلِّمُو الْمَدْرَسَةِ.",["هَؤُلَاءِ","ـُونَ"])
b.m({"سَاجِدٌ":"səcdə edən","مُشْرِكٌ":"Allaha ortaq qoşan","مُفْلِحٌ":"nicat tapan, uğur qazanan","خَاسِرٌ":"ziyana uğrayan"})
b.p("Düzgün cümləni seç","Həqiqətən, möminlər şükür edənlərdir.","إِنَّ الْمُؤْمِنِينَ شَاكِرُونَ",["إِنَّ الْمُؤْمِنُونَ شَاكِرُونَ","إِنَّ الْمُؤْمِنِينَ شَاكِرِينَ"],"إِنَّ-nin ismi mənsub (ـِينَ), xəbəri mərfu (ـُونَ) olur.",["إِنَّ","مُؤْمِنٌ","شَاكِرٌ"])
L5_46=b.out
lessons["46"]={"level4":L4_46,"level5":L5_46}

# ================= tr for old =================
TR={
"q44_01":"Qardaşım getmədi.","q44_02":"Oğlan girmədi.","q44_06":"Atam hələ çıxmayıb.","q44_07":"Kişi bilmədi.","q44_09":"Qız otağa girmədi.","q44_11":"Onlar getmədilər.","q44_14":"Onlar bazara getmədilər.","q44_16":"Oğlan qapını açmadı.","q44_17":"Oğlan çıxmadı.","q44_21":"Atan getdimi? Hələ yox.","q44_22":"Sən (qadın) getmədin.","q44_25":"Doğmadı.","q44_26":"Onlar evə girmədilər.","q44_30":"Kişi girmədi.","q44_31":"Müsəlmanlar bazara getmədilər.","q44_32":"Həqiqətən, oğlan çıxmadı.","q44_36":"Ev böyük deyil.","q44_38":"Siz girmədiniz.","q44_40":"Oğlan girdimi? Hələ yox.","q44_41":"Onlar evə hələ girməyiblər.","q44_45":"Getmədi (keçmişdə inkar).",
"q45_01":"Kişi evə qayıdır.","q45_02":"Kişi evə qayıtmayacaq.","q45_03":"Kişi qayıtmayacaq.","q45_07":"Mən evə qayıtmaq istəyirəm.","q45_08":"O, səcdə etmədi.","q45_11":"Onlar evə qayıtmayacaqlar.","q45_12":"Biz getməyəcəyik.","q45_14":"Kişilər məscidə gedirlər.","q45_16":"Atam bazara getməyəcək.","q45_17":"Qardaşım baxmadı.","q45_21":"Sən (qadın) şəhərə qayıtmayacaqsan.","q45_22":"Onlar səcdə etməyəcəklər.","q45_25":"Sən (qadın) məscidə gedirsən.","q45_26":"Biz şükür etmədik.","q45_28":"Oğlan evə qayıtmaq istəyir.","q45_31":"Kişilər bazara getməyəcəklər.","q45_32":"Xalq qayıtmaq istəyir.","q45_36":"Müsəlmanlar dağa baxmadılar.","q45_38":"Sən səbr etməyəcəksən.","q45_40":"Sən (qadın) şəhərə getmək istəyirsən.","q45_43":"Qız səcdə etmək istəyir.","q45_45":"Müsəlmanlar məscidə getdilər və qayıtmadılar.",
"q46_01":"Müsəlmanlar məsciddədir.","q46_02":"Bunlar müsəlmanlardır.","q46_06":"Mən müsəlmanlarla məscidə getdim.","q46_07":"Möminləri gördüm.","q46_10":"Həqiqətən, möminlər məsciddədir.","q46_11":"Onlar səbirlidirlər.","q46_14":"Kafirlər nicat tapanlar deyillər.","q46_16":"Möminlər gəldi.","q46_17":"Səbirli insanlar gördüm.","q46_21":"Müəllimlərin yanında kitab var.","q46_22":"Həqiqətən, yaxşılıq edənlər salehdirlər.","q46_25":"Məktəbin müəllimləri gəldi.","q46_26":"Müsəlmanlar getdi.","q46_30":"Möminlər kafir deyillər.","q46_31":"Həqiqətən, yaxşılıq edənlər cənnətdədirlər.","q46_32":"Allaha ortaq qoşanlar nicat tapanlar deyillər.","q46_36":"Məktəbin müəllimləri gəldi.","q46_38":"Onlar ziyana uğrayanların özləridir.","q46_40":"Bu, məktəbin müəllimlərinin kitabıdır.","q46_43":"Şəhərin müsəlmanları bazara getdi.","q46_44":"Şəhərin müsəlmanlarını gördüm.","q46_45":"Onlar yalançı deyillər.",
}
need={e['id'] for l in src for lv in '123' for e in l['levels'][lv] if e['kind'] in('choice','ending')}
print('missing',need-set(TR),'extra',set(TR)-need)
json.dump({"lessons":lessons,"tr":TR},open(D+'out_b2_unit7.json','w'),ensure_ascii=False,indent=1)
