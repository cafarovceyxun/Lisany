import json, random

def rot(correct, wrongs, i):
    o = [correct] + list(wrongs)
    k = i % len(o)
    if k: o = o[-k:] + o[:-k]
    return o, o.index(correct)

class L:
    def __init__(s, n, base):
        s.n, s.base, s.items = n, base, []
    def _id(s):
        return f"q{s.n}_{s.base+len(s.items):02d}"
    def _opt(s, c, w):
        return rot(c, w, len(s.items))
    def ch(s, p, c, w, tr, hint, focus, label=None):
        o, a = s._opt(c, w)
        d = {"id": s._id(), "kind": "choice"}
        if label: d["label"] = label
        d.update(promptAr=p, options=o, answer=a, hint=hint, focus=focus, tr=tr)
        s.items.append(d)
    def en(s, p, c, w, tr, hint, focus):
        o, a = s._opt(c, w)
        s.items.append({"id": s._id(), "kind": "ending", "promptAr": p, "options": o, "answer": a, "hint": hint, "focus": focus, "tr": tr})
    def ls(s, p, c, w, hint, focus):
        o, a = s._opt(c, w)
        s.items.append({"id": s._id(), "kind": "listen", "promptAr": p, "options": o, "answer": a, "hint": hint, "focus": focus})
    def od(s, az, ans, extra, hint, focus):
        toks = ans.split(" ") + extra.split()
        r = random.Random(s.n * 100 + len(s.items))
        while True:
            r.shuffle(toks)
            if " ".join(toks[:len(ans.split(" "))]) != ans and toks != ans.split(" "): break
        s.items.append({"id": s._id(), "kind": "order", "promptAz": az, "options": toks, "orderAnswer": ans, "hint": hint, "focus": focus})
    def pk(s, label, c, w, hint, focus, az=None, ar=None):
        o, a = s._opt(c, w)
        d = {"id": s._id(), "kind": "pick", "label": label}
        if az: d["promptAz"] = az
        if ar: d["promptAr"] = ar
        d.update(options=o, answer=a, hint=hint, focus=focus)
        s.items.append(d)
    def mt(s, pairs):
        s.items.append({"id": s._id(), "kind": "match", "pairs": pairs})

lessons = {}

# ================= 33 =================
a = L(33, 46)
a.ch("أُمِّي ___ الطَّعَامَ فِي الْغُرْفَةِ.", "تَأْكُلُ", ["يَأْكُلُ", "نَأْكُلُ"], "Anam otaqda yemək yeyir.", "أُمِّي qadındır, 3-cü şəxs qadın üçün prefiks ت-dir: تَأْكُلُ.", ["أُمٌّ", "يَأْكُلُ", "طَعَامٌ", "غُرْفَةٌ"])
a.ch("أَنْتِ ___ إِلَى الْمَدِينَةِ بَعْدَ الصَّلَاةِ.", "تَذْهَبِينَ", ["تَذْهَبُ", "أَذْهَبُ"], "Sən (qadın) namazdan sonra şəhərə gedirsən.", "أَنْتِ (qadın) üçün muzari felin sonuna ـِينَ artırılır: تَذْهَبِينَ.", ["أَنْتِ", "ذَهَبَ", "مَدِينَةٌ", "بَعْدَ", "صَلَاةٌ"])
a.ch("نَحْنُ لَا ___ الْبَابَ فِي اللَّيْلِ.", "نَفْتَحُ", ["أَفْتَحُ", "تَفْتَحُ"], "Biz gecə qapını açmırıq.", "نَحْنُ üçün prefiks ن-dir; لَا-dan sonra fel dəyişmir: نَفْتَحُ.", ["نَحْنُ", "يَفْتَحُ", "بَابٌ", "لَيْلٌ"])
a.ch("الْوَلَدُ ___ الْكِتَابَ وَالْبِنْتُ ___ الرِّسَالَةَ.", "يَقْرَأُ ... تَكْتُبُ", ["تَقْرَأُ ... يَكْتُبُ", "يَقْرَأُ ... يَكْتُبُ"], "Oğlan kitabı oxuyur, qız isə məktubu yazır.", "الْوَلَدُ kişidir: يَقْرَأُ; الْبِنْتُ qadındır: تَكْتُبُ.", ["وَلَدٌ", "بِنْتٌ", "يَقْرَأُ", "يَكْتُبُ"])
a.en("أَنْتِ ___ الْمَاءَ إِلَى الْبَيْتِ.", "تَحْمِلِينَ", ["تَحْمِلُ", "تَحْمِلَ"], "Sən (qadın) suyu evə daşıyırsan.", "أَنْتِ ilə fel ـِينَ sonluğu alır: تَحْمِلِينَ.", ["أَنْتِ", "يَحْمِلُ", "مَاءٌ", "بَيْتٌ"])
a.en("هُوَ يَنْظُرُ إِلَى ___", "الْجَبَلِ", ["الْجَبَلَ", "الْجَبَلُ"], "O, dağa baxır.", "إِلَى-dan sonra isim məcrur olur: الْجَبَلِ.", ["يَنْظُرُ", "إِلَى", "جَبَلٌ"])
a.en("أَنَا أَقْرَأُ ___ فِي الْمَسْجِدِ.", "الْقُرْآنَ", ["الْقُرْآنُ", "الْقُرْآنِ"], "Mən məsciddə Quran oxuyuram.", "Felin məfulu mənsub olur: الْقُرْآنَ.", ["يَقْرَأُ", "قُرْآنٌ", "مَسْجِدٌ"])
a.ls("هِيَ تَشْرَبُ الْمَاءَ وَلَا تَأْكُلُ الطَّعَامَ.", "O (qadın) su içir, yemək isə yemir.", ["O (qadın) su içmir, yemək yeyir.", "O (kişi) su içir, yemək yemir."], "تَشْرَبُ — o (qadın) içir; لَا تَأْكُلُ — yemir.", ["هِيَ", "يَشْرَبُ", "يَأْكُلُ"])
a.ls("أَنْتَ تَسْمَعُ الْقُرْآنَ بَعْدَ الصَّلَاةِ.", "Sən namazdan sonra Quran dinləyirsən.", ["Sən namazdan əvvəl Quran dinləyirsən.", "Mən namazdan sonra Quran dinləyirəm."], "أَنْتَ تَسْمَعُ — sən dinləyirsən; بَعْدَ — sonra.", ["أَنْتَ", "يَسْمَعُ", "بَعْدَ"])
a.ls("نَحْنُ نَكْتُبُ الدَّرْسَ فِي الْبَيْتِ.", "Biz dərsi evdə yazırıq.", ["Mən dərsi evdə yazıram.", "Biz dərsi evdə yazdıq."], "نَحْنُ نَكْتُبُ — biz yazırıq (indiki zaman).", ["نَحْنُ", "يَكْتُبُ", "بَيْتٌ"])
a.od("Anam suyu evə daşıyır.", "أُمِّي تَحْمِلُ الْمَاءَ إِلَى الْبَيْتِ", "يَحْمِلُ", "أُمِّي qadındır, ona görə fel ت- ilə başlayır: تَحْمِلُ.", ["أُمٌّ", "يَحْمِلُ", "مَاءٌ", "بَيْتٌ"])
a.od("Sən (kişi) məktubu məsciddə yazmırsan.", "أَنْتَ لَا تَكْتُبُ الرِّسَالَةَ فِي الْمَسْجِدِ", "تَكْتُبِينَ", "Kişi üçün تَكْتُبُ, inkar üçün لَا felin qarşısına qoyulur.", ["أَنْتَ", "يَكْتُبُ", "مَسْجِدٌ"])
a.od("Biz aya baxırıq.", "نَحْنُ نَنْظُرُ إِلَى الْقَمَرِ", "أَنْظُرُ", "نَحْنُ üçün felin prefiksi ن-dir: نَنْظُرُ.", ["نَحْنُ", "يَنْظُرُ", "قَمَرٌ"])
a.mt({"يَحْمِلُ": "daşıyır", "يَنْظُرُ": "baxır", "هِيَ": "o (qadın)", "أَنْتِ": "sən (qadın)"})
a.pk("Düzgün formanı seç", "تَقْرَئِينَ", ["تَقْرَأُ", "أَقْرَأُ"], "Qadına müraciətdə (أَنْتِ) feli ـِينَ ilə bitir: تَقْرَئِينَ.", ["أَنْتِ", "يَقْرَأُ"], az="sən (qadın) oxuyursan")
lessons["33"] = {"level4": a.items}

b = L(33, 61)
b.ch("إِنَّ الْمَرْأَةَ ___ الرِّسَالَةَ وَإِنَّ الرَّجُلَ ___ الْكِتَابَ.", "تَكْتُبُ ... يَقْرَأُ", ["يَكْتُبُ ... تَقْرَأُ", "تَكْتُبُ ... تَقْرَأُ"], "Həqiqətən, qadın məktubu yazır, kişi isə kitabı oxuyur.", "الْمَرْأَةُ qadındır: تَكْتُبُ; الرَّجُلُ kişidir: يَقْرَأُ.", ["إِنَّ", "امْرَأَةٌ", "رَجُلٌ", "يَكْتُبُ", "يَقْرَأُ"])
b.ch("أَنْتَ ___ الطَّعَامَ وَأَنْتِ ___ الْمَاءَ.", "تَأْكُلُ ... تَشْرَبِينَ", ["تَأْكُلِينَ ... تَشْرَبُ", "تَأْكُلُ ... تَشْرَبُ"], "Sən (kişi) yemək yeyirsən, sən (qadın) isə su içirsən.", "أَنْتَ üçün تَأْكُلُ, أَنْتِ üçün ـِينَ sonluğu: تَشْرَبِينَ.", ["أَنْتَ", "أَنْتِ", "يَأْكُلُ", "يَشْرَبُ"])
b.ch("الْيَوْمَ أَنَا ___ إِلَى السُّوقِ وَأَنْتَ ___ إِلَى الْمَسْجِدِ.", "أَذْهَبُ ... تَذْهَبُ", ["تَذْهَبُ ... أَذْهَبُ", "أَذْهَبُ ... أَذْهَبُ"], "Bu gün mən bazara gedirəm, sən isə məscidə gedirsən.", "أَنَا üçün prefiks أ-, أَنْتَ üçün ت-dir.", ["أَنَا", "أَنْتَ", "ذَهَبَ", "سُوقٌ", "مَسْجِدٌ"])
b.ch("إِنَّكَ ___ الْكِتَابَ فِي الْمَسْجِدِ.", "تَقْرَأُ", ["أَقْرَأُ", "تَقْرَئِينَ"], "Həqiqətən, sən məsciddə kitab oxuyursan.", "إِنَّكَ — «sən (kişi)» deməkdir, buna uyğun prefiks ت-dir: تَقْرَأُ.", ["إِنَّ", "يَقْرَأُ", "كِتَابٌ", "مَسْجِدٌ"])
b.en("أَنْتِ لَا ___ الْكِتَابَ.", "تَقْرَئِينَ", ["تَقْرَأُ", "تَقْرَأَ"], "Sən (qadın) kitabı oxumursan.", "لَا feli dəyişmir; أَنْتِ üçün sonluq yenə ـِينَ qalır.", ["أَنْتِ", "يَقْرَأُ", "كِتَابٌ"])
b.en("إِنَّ ___ كَبِيرٌ.", "الْمَسْجِدَ", ["الْمَسْجِدُ", "الْمَسْجِدِ"], "Həqiqətən, məscid böyükdür.", "إِنَّ-dən sonra isim mənsub olur: الْمَسْجِدَ.", ["إِنَّ", "مَسْجِدٌ", "كَبِيرٌ"])
b.en("نَحْنُ نَنْظُرُ إِلَى ___ الْكَبِيرِ.", "الْجَبَلِ", ["الْجَبَلَ", "الْجَبَلُ"], "Biz böyük dağa baxırıq.", "إِلَى-dan sonra isim və sifət məcrur olur: الْجَبَلِ الْكَبِيرِ.", ["نَحْنُ", "يَنْظُرُ", "إِلَى", "جَبَلٌ", "كَبِيرٌ"])
b.ls("إِنَّ أَخِي لَا يَأْكُلُ فِي الْمَسْجِدِ وَلَكِنَّهُ يَشْرَبُ الْمَاءَ.", "Həqiqətən, qardaşım məsciddə yemir, lakin su içir.", ["Həqiqətən, qardaşım məsciddə yeyir, lakin su içmir.", "Həqiqətən, bacım məsciddə yemir, lakin su içir."], "لَا يَأْكُلُ — yemir; يَشْرَبُ — içir; أَخِي — qardaşım.", ["إِنَّ", "أَخٌ", "يَأْكُلُ", "يَشْرَبُ", "لَكِنَّ"])
b.ls("أَنْتِ تَقْرَئِينَ الْكِتَابَ وَأَنَا أَسْمَعُ.", "Sən (qadın) kitab oxuyursan, mən isə dinləyirəm.", ["Sən (kişi) kitab oxuyursan, mən isə dinləyirəm.", "Sən (qadın) kitab oxuyursan, o isə dinləyir."], "تَقْرَئِينَ — qadına aid forma; أَنَا أَسْمَعُ — mən dinləyirəm.", ["أَنْتِ", "أَنَا", "يَقْرَأُ", "يَسْمَعُ"])
b.od("Həqiqətən, qız gecə suyu içmir.", "إِنَّ الْبِنْتَ لَا تَشْرَبُ الْمَاءَ فِي اللَّيْلِ", "يَشْرَبُ", "إِنَّ-dən sonra isim mənsubdur: الْبِنْتَ; qadın üçün تَشْرَبُ.", ["إِنَّ", "بِنْتٌ", "يَشْرَبُ", "لَيْلٌ"])
b.od("Sən (qadın) bazara getmirsən.", "أَنْتِ لَا تَذْهَبِينَ إِلَى السُّوقِ", "تَذْهَبُ", "أَنْتِ ilə felin sonu ـِينَ olur: تَذْهَبِينَ.", ["أَنْتِ", "ذَهَبَ", "سُوقٌ"])
b.od("Mən qələmi daşıyıram, sən (kişi) isə kitabı daşıyırsan.", "أَنَا أَحْمِلُ الْقَلَمَ وَأَنْتَ تَحْمِلُ الْكِتَابَ", "وَأَنْتِ", "أَنَا → أَحْمِلُ; أَنْتَ → تَحْمِلُ.", ["أَنَا", "أَنْتَ", "يَحْمِلُ", "قَلَمٌ", "كِتَابٌ"])
b.mt({"أَنْتَ": "sən (kişi)", "أَنْتِ": "sən (qadın)", "هُوَ": "o (kişi)", "هِيَ": "o (qadın)"})
b.pk("Düzgün formanı seç", "تَشْرَبِينَ", ["تَشْرَبُ", "أَشْرَبُ"], "Qadına müraciətdə (أَنْتِ) feli ـِينَ ilə bitir: تَشْرَبِينَ.", ["أَنْتِ", "يَشْرَبُ"], az="sən (qadın) içirsən")
b.pk("Ərəbcəsini seç", "نَقْرَأُ", ["أَقْرَأُ", "يَقْرَأُ"], "«Biz» (نَحْنُ) üçün prefiks ن-dir: نَقْرَأُ.", ["نَحْنُ", "يَقْرَأُ"], az="biz oxuyuruq")
lessons["33"]["level5"] = b.items

# ================= 34 =================
a = L(34, 46)
a.ch("غَدًا ___ الْمَرْأَةُ مِنَ الْمَدِينَةِ.", "سَتَرْجِعُ", ["سَيَرْجِعُ", "سَأَرْجِعُ"], "Sabah qadın şəhərdən qayıdacaq.", "الْمَرْأَةُ qadındır: ت- prefiksi + سَـ: سَتَرْجِعُ.", ["يَرْجِعُ", "امْرَأَةٌ", "مَدِينَةٌ", "سَوْفَ"])
a.ch("أَنَا ___ مِنَ الْغُرْفَةِ بَعْدَ سَاعَةٍ.", "سَأَخْرُجُ", ["سَنَخْرُجُ", "سَتَخْرُجُ"], "Mən bir saatdan sonra otaqdan çıxacağam.", "أَنَا üçün prefiks أ-dir: سَأَخْرُجُ.", ["أَنَا", "يَخْرُجُ", "غُرْفَةٌ", "سَاعَةٌ"])
a.ch("إِنَّ الْوَلَدَ ___ الْقُرْآنَ بَعْدَ الْفَجْرِ.", "سَيَقْرَأُ", ["سَتَقْرَأُ", "سَأَقْرَأُ"], "Həqiqətən, oğlan sübhdən sonra Quran oxuyacaq.", "الْوَلَدَ kişidir: ي- prefiksi + سَـ: سَيَقْرَأُ.", ["إِنَّ", "يَقْرَأُ", "قُرْآنٌ", "فَجْرٌ"])
a.ch("أَنْتَ ___ الْكِتَابَ غَدًا وَأَنْتِ ___ الرِّسَالَةَ غَدًا.", "سَتَقْرَأُ ... سَتَكْتُبِينَ", ["سَتَقْرَئِينَ ... سَتَكْتُبُ", "سَتَقْرَأُ ... سَتَكْتُبُ"], "Sabah sən (kişi) kitabı oxuyacaqsan, sən (qadın) isə məktubu yazacaqsan.", "سَـ-dan sonra fel dəyişmir: أَنْتِ üçün ـِينَ qalır (سَتَكْتُبِينَ).", ["أَنْتَ", "أَنْتِ", "يَقْرَأُ", "يَكْتُبُ"])
a.en("سَتَفْتَحُ الْمَرْأَةُ ___ غَدًا.", "الْبَابَ", ["الْبَابُ", "الْبَابِ"], "Qadın sabah qapını açacaq.", "Felin məfulu mənsub olur: الْبَابَ.", ["يَفْتَحُ", "بَابٌ", "امْرَأَةٌ"])
a.en("أَنْتِ سَوْفَ ___ إِلَى بَيْتِ أُمِّكِ.", "تَرْجِعِينَ", ["تَرْجِعُ", "تَرْجِعَ"], "Sən (qadın) anan evinə qayıdacaqsan.", "سَوْفَ-dan sonra fel dəyişmir; أَنْتِ üçün ـِينَ qalır.", ["أَنْتِ", "سَوْفَ", "يَرْجِعُ", "أُمٌّ", "بَيْتٌ"])
a.en("سَوْفَ يَعْبُدُ الْمُسْلِمُ ___", "اللَّهَ", ["اللَّهُ", "اللَّهِ"], "Müsəlman Allaha ibadət edəcək.", "Felin məfulu mənsub olur: اللَّهَ.", ["سَوْفَ", "يَعْبُدُ", "مُسْلِمٌ"])
a.ls("غَدًا سَنَخْرُجُ مِنَ الْمَدِينَةِ وَسَنَرْجِعُ بَعْدَ سَاعَةٍ.", "Sabah şəhərdən çıxacağıq və bir saatdan sonra qayıdacağıq.", ["Dünən şəhərdən çıxdıq və bir saatdan sonra qayıtdıq.", "Sabah şəhərə girəcəyik və bir saatdan sonra qayıdacağıq."], "سَنَخْرُجُ — çıxacağıq; سَنَرْجِعُ — qayıdacağıq (gələcək).", ["يَخْرُجُ", "يَرْجِعُ", "سَاعَةٌ", "مَدِينَةٌ"])
a.ls("سَوْفَ تَعْلَمُ الْمَرْأَةُ الْحَقَّ بَعْدَ الصَّلَاةِ.", "Qadın həqiqəti namazdan sonra biləcək.", ["Kişi həqiqəti namazdan sonra biləcək.", "Qadın həqiqəti namazdan əvvəl biləcək."], "سَوْفَ تَعْلَمُ — biləcək (qadın); بَعْدَ — sonra.", ["سَوْفَ", "يَعْلَمُ", "حَقٌّ", "بَعْدَ"])
a.ls("سَيَحْكُمُ الْمَلِكُ فِي الْبَلَدِ.", "Hökmdar ölkədə hökm verəcək.", ["Hökmdar ölkədə hökm verdi.", "Hökmdar ölkədən çıxacaq."], "سَيَحْكُمُ — hökm verəcək (gələcək zaman).", ["يَحْكُمُ", "مَلِكٌ", "بَلَدٌ"])
a.od("Həqiqətən, qız otaqdan çıxacaq.", "إِنَّ الْبِنْتَ سَتَخْرُجُ مِنَ الْغُرْفَةِ", "سَيَخْرُجُ", "الْبِنْتُ qadındır: سَتَخْرُجُ (ت- + سَـ).", ["إِنَّ", "بِنْتٌ", "يَخْرُجُ", "غُرْفَةٌ"])
a.od("Biz şəhərə girəcəyik.", "نَحْنُ سَنَدْخُلُ الْمَدِينَةَ", "سَأَدْخُلُ", "نَحْنُ üçün prefiks ن-dir: سَنَدْخُلُ.", ["نَحْنُ", "يَدْخُلُ", "مَدِينَةٌ"])
a.od("Sən (qadın) kitabı oxuyacaqsan.", "أَنْتِ سَتَقْرَئِينَ الْكِتَابَ", "سَتَقْرَأُ", "أَنْتِ üçün سَـ-dan sonra da ـِينَ qalır: سَتَقْرَئِينَ.", ["أَنْتِ", "يَقْرَأُ", "كِتَابٌ"])
a.mt({"سَوْفَ": "tezliklə, -acaq/-əcək", "يَدْخُلُ": "daxil olur, girir", "يَنْصُرُ": "yardım edir", "يَحْكُمُ": "hökm verir, hökm edir"})
a.pk("Gələcək formanı seç", "سَتَنْصُرُ", ["سَيَنْصُرُ", "سَأَنْصُرُ"], "«O (qadın)» üçün prefiks ت-dir; gələcək üçün onun önünə سَـ əlavə olunur.", ["يَنْصُرُ", "هِيَ"], az="o (qadın) yardım edəcək")
lessons["34"] = {"level4": a.items}

b = L(34, 61)
b.ch("هُوَ سَوْفَ ___ الْبَيْتَ وَهِيَ سَوْفَ ___ مِنَ الْبَيْتِ.", "يَدْخُلُ ... تَخْرُجُ", ["تَدْخُلُ ... يَخْرُجُ", "يَدْخُلُ ... يَخْرُجُ"], "O (kişi) evə girəcək, o (qadın) isə evdən çıxacaq.", "هُوَ → ي-, هِيَ → ت- prefiksi.", ["هُوَ", "هِيَ", "يَدْخُلُ", "يَخْرُجُ", "سَوْفَ"])
b.ch("أَنَا ___ وَأَنْتَ ___ إِلَى الْمَسْجِدِ بَعْدَ سَاعَةٍ.", "سَأَذْهَبُ ... سَتَذْهَبُ", ["سَنَذْهَبُ ... سَتَذْهَبُ", "سَأَذْهَبُ ... سَأَذْهَبُ", "سَتَذْهَبُ ... سَأَذْهَبُ"], "Mən gedəcəyəm, sən də bir saatdan sonra məscidə gedəcəksən.", "أَنَا → أ-, أَنْتَ → ت- prefiksi; hər ikisində سَـ gələcəyi bildirir.", ["أَنَا", "أَنْتَ", "ذَهَبَ", "مَسْجِدٌ", "سَاعَةٌ"])
b.ch("إِنَّ أُخْتِي ___ إِلَى الْمَدِينَةِ وَلَا ___ إِلَى الْقَرْيَةِ.", "سَتَذْهَبُ ... تَرْجِعُ", ["سَيَذْهَبُ ... تَرْجِعُ", "سَتَذْهَبُ ... يَرْجِعُ"], "Həqiqətən, bacım şəhərə gedəcək, kəndə isə qayıtmır.", "أُخْتِي qadındır, hər iki fel ت- ilə başlayır.", ["إِنَّ", "أُخْتٌ", "يَرْجِعُ", "مَدِينَةٌ", "قَرْيَةٌ"])
b.ch("إِنَّكَ ___ مِنَ الْبَيْتِ غَدًا.", "سَتَخْرُجُ", ["سَأَخْرُجُ", "سَيَخْرُجُ"], "Həqiqətən, sən sabah evdən çıxacaqsan.", "إِنَّكَ — «sən (kişi)» deməkdir: ت- + سَـ → سَتَخْرُجُ.", ["إِنَّ", "يَخْرُجُ", "بَيْتٌ"])
b.en("إِنَّ الْمَلِكَ سَيَحْكُمُ فِي ___", "الْبَلَدِ", ["الْبَلَدَ", "الْبَلَدُ"], "Həqiqətən, hökmdar ölkədə hökm verəcək.", "فِي-dən sonra isim məcrur olur: الْبَلَدِ.", ["إِنَّ", "مَلِكٌ", "يَحْكُمُ", "فِي", "بَلَدٌ"])
b.en("أَنْتِ سَوْفَ ___ الْمَدِينَةَ.", "تَدْخُلِينَ", ["تَدْخُلُ", "تَدْخُلَ"], "Sən (qadın) şəhərə girəcəksən.", "أَنْتِ üçün sonluq ـِينَ saxlanılır: تَدْخُلِينَ.", ["أَنْتِ", "سَوْفَ", "يَدْخُلُ", "مَدِينَةٌ"])
b.en("سَوْفَ تَرْجِعُ الْمَرْأَةُ مِنَ ___", "الْمَدِينَةِ", ["الْمَدِينَةَ", "الْمَدِينَةُ"], "Qadın şəhərdən qayıdacaq.", "مِنْ-dən sonra isim məcrur olur: الْمَدِينَةِ.", ["سَوْفَ", "يَرْجِعُ", "امْرَأَةٌ", "مِنْ", "مَدِينَةٌ"])
b.ls("أَنْتَ سَتَقْرَأُ الْقُرْآنَ وَأَنَا سَأَسْمَعُ.", "Sən Quran oxuyacaqsan, mən isə dinləyəcəyəm.", ["Sən Quran oxuyursan, mən isə dinləyirəm.", "Sən Quran dinləyəcəksən, mən isə oxuyacağam."], "سَتَقْرَأُ — oxuyacaqsan; سَأَسْمَعُ — dinləyəcəyəm.", ["أَنْتَ", "أَنَا", "يَقْرَأُ", "يَسْمَعُ"])
b.ls("إِنَّ أَبِي سَيَرْجِعُ مِنْ مَكَّةَ بَعْدَ الْفَجْرِ.", "Həqiqətən, atam sübhdən sonra Məkkədən qayıdacaq.", ["Həqiqətən, atam sübhdən əvvəl Məkkədən qayıdacaq.", "Həqiqətən, atam sübhdən sonra Məkkəyə gedəcək."], "مِنْ مَكَّةَ — Məkkədən; بَعْدَ الْفَجْرِ — sübhdən sonra.", ["إِنَّ", "أَبٌ", "يَرْجِعُ", "مَكَّةُ", "فَجْرٌ"])
b.od("Həqiqətən, mən məsciddə Allaha ibadət edəcəyəm.", "إِنِّي سَأَعْبُدُ اللَّهَ فِي الْمَسْجِدِ", "سَنَعْبُدُ", "إِنِّي «mən» deməkdir: أ- + سَـ → سَأَعْبُدُ.", ["إِنَّ", "يَعْبُدُ", "مَسْجِدٌ"])
b.od("Sən (kişi) evə qayıdacaqsan və qapını açacaqsan.", "أَنْتَ سَتَرْجِعُ إِلَى الْبَيْتِ وَسَتَفْتَحُ الْبَابَ", "وَسَيَفْتَحُ", "أَنْتَ üçün hər iki fel ت- prefiksi alır.", ["أَنْتَ", "يَرْجِعُ", "بَيْتٌ", "يَفْتَحُ", "بَابٌ"])
b.od("Həqiqətən, qadın tezliklə bazara gedəcək.", "إِنَّ الْمَرْأَةَ سَوْفَ تَذْهَبُ إِلَى السُّوقِ", "يَذْهَبُ", "سَوْفَ ayrıca yazılır, fel dəyişmir: qadın üçün تَذْهَبُ.", ["إِنَّ", "سَوْفَ", "ذَهَبَ", "سُوقٌ"])
b.mt({"يَعْلَمُ": "bilir", "يَرْجِعُ": "qayıdır", "يَعْبُدُ": "ibadət edir", "يَخْرُجُ": "çıxır"})
b.pk("Gələcək formanı seç", "سَتَخْرُجِينَ", ["سَتَخْرُجُ", "سَأَخْرُجُ", "سَيَخْرُجُ"], "أَنْتِ (qadın) üçün ـِينَ sonluğu və ت- prefiksi lazımdır; سَـ gələcəyi bildirir.", ["أَنْتِ", "يَخْرُجُ"], az="sən (qadın) çıxacaqsan")
b.pk("Ərəbcəsini seç", "سَنَنْصُرُ", ["سَأَنْصُرُ", "سَيَنْصُرُ"], "«Biz» üçün prefiks ن-dir: سَنَنْصُرُ.", ["نَحْنُ", "يَنْصُرُ"], az="biz yardım edəcəyik")
lessons["34"]["level5"] = b.items

# ================= 35 =================
a = L(35, 46)
a.ch("يَشْهَدُ الْمُسْلِمُ ___ اللَّهَ غَفُورٌ.", "أَنَّ", ["إِنَّ"], "Müsəlman şəhadət edir ki, Allah bağışlayandır.", "يَشْهَدُ kimi fellərdən sonra «ki» mənasında أَنَّ işlənir.", ["أَنَّ", "يَشْهَدُ", "مُسْلِمٌ", "غَفُورٌ"])
a.ch("قَالَتِ الْمَرْأَةُ لِأُمِّهَا: ___ الْبَابَ جَدِيدٌ.", "إِنَّ", ["أَنَّ"], "Qadın anasına dedi: \"Həqiqətən, qapı yenidir.\"", "قَالَ felindən sonra (sitatın əvvəlində) إِنَّ yazılır.", ["إِنَّ", "قَالَ", "بَابٌ", "جَدِيدٌ"])
a.ch("يَعْلَمُ الرَّجُلُ ___ ابْنَهُ صَادِقٌ.", "أَنَّ", ["إِنَّ"], "Kişi bilir ki, oğlu doğru danışandır.", "يَعْلَمُ-dan sonra «ki» bağlayıcısı أَنَّ işlənir.", ["أَنَّ", "يَعْلَمُ", "ابْنٌ", "صَادِقٌ"])
a.ch("قَالَ الرَّجُلُ: ___ اللَّهَ غَفُورٌ، وَأَعْلَمُ ___ اللَّهَ حَكِيمٌ.", "إِنَّ ... أَنَّ", ["أَنَّ ... إِنَّ", "إِنَّ ... إِنَّ", "أَنَّ ... أَنَّ"], "Kişi dedi: \"Həqiqətən, Allah bağışlayandır və bilirəm ki, Allah hikmət sahibidir.\"", "قَالَ-dən sonra إِنَّ, أَعْلَمُ-dan sonra isə أَنَّ yazılır.", ["إِنَّ", "أَنَّ", "قَالَ", "يَعْلَمُ", "غَفُورٌ", "حَكِيمٌ"])
a.en("أَظُنُّ أَنَّ الْمَاءَ ___", "كَثِيرٌ", ["كَثِيرًا", "كَثِيرٍ"], "Güman edirəm ki, su çoxdur.", "أَنَّ-ın xəbəri mərfu qalır: كَثِيرٌ.", ["يَظُنُّ", "أَنَّ", "مَاءٌ", "كَثِيرٌ"])
a.en("قَالَتِ الْبِنْتُ: إِنَّ ___ صَالِحٌ.", "الرَّجُلَ", ["الرَّجُلُ", "الرَّجُلِ"], "Qız dedi: \"Həqiqətən, kişi salehdir.\"", "إِنَّ-dən sonra isim mənsub olur: الرَّجُلَ.", ["قَالَ", "إِنَّ", "رَجُلٌ", "صَالِحٌ"])
a.en("يَذْكُرُ الْوَلَدُ أَنَّ ___ فِي الْمَدِينَةِ.", "الْمَرْأَةَ", ["الْمَرْأَةُ", "الْمَرْأَةِ"], "Oğlan xatırlayır ki, qadın şəhərdədir.", "أَنَّ-dan sonra isim mənsub olur: الْمَرْأَةَ.", ["يَذْكُرُ", "أَنَّ", "امْرَأَةٌ", "مَدِينَةٌ"])
a.ls("أَعْلَمُ أَنَّكَ تَخَافُ مِنَ اللَّيْلِ.", "Bilirəm ki, sən gecədən qorxursan.", ["Həqiqətən, sən gecədən qorxursan.", "Bildim ki, sən gecədən qorxursan."], "أَعْلَمُ أَنَّ — «bilirəm ki»; تَخَافُ — qorxursan.", ["أَنَّ", "يَخَافُ", "لَيْلٌ"])
a.ls("قَالَتِ الْمَرْأَةُ: إِنَّ أُمِّي فِي الْقَرْيَةِ.", "Qadın dedi: \"Həqiqətən, anam kənddədir.\"", ["Qadın bildi ki, anası kənddədir.", "Qadın dedi: \"Anam şəhərdədir.\""], "قَالَتِ ... إِنَّ — «dedi: həqiqətən»; الْقَرْيَةِ — kənd.", ["قَالَ", "إِنَّ", "قَرْيَةٌ"])
a.ls("يَظُنُّ الرَّجُلُ أَنَّ الْمَاءَ قَرِيبٌ.", "Kişi güman edir ki, su yaxındır.", ["Kişi güman edir ki, su uzaqdır.", "Kişi bilir ki, su yaxındır."], "يَظُنُّ — güman edir; قَرِيبٌ — yaxın.", ["يَظُنُّ", "أَنَّ", "قَرِيبٌ"])
a.od("Kişi dedi: \"Həqiqətən, Allah səxavətlidir.\"", "قَالَ الرَّجُلُ إِنَّ اللَّهَ كَرِيمٌ", "أَنَّ", "قَالَ-dən sonra sitat إِنَّ ilə başlayır.", ["قَالَ", "إِنَّ", "كَرِيمٌ"])
a.od("Bildim ki, ev böyükdür.", "عَلِمْتُ أَنَّ الْبَيْتَ كَبِيرٌ", "إِنَّ", "عَلِمْتُ-dən sonra «ki» bağlayıcısı أَنَّ olur; isim mənsub: الْبَيْتَ.", ["أَنَّ", "بَيْتٌ", "كَبِيرٌ"])
a.od("Güman edirəm ki, məscid uzaqdır.", "أَظُنُّ أَنَّ الْمَسْجِدَ بَعِيدٌ", "إِنَّ", "أَظُنُّ-dan sonra أَنَّ gəlir; ismi mənsub, xəbəri mərfu.", ["يَظُنُّ", "أَنَّ", "مَسْجِدٌ", "بَعِيدٌ"])
a.mt({"قَالَ": "dedi", "يَخَافُ": "qorxur", "يَعْرِفُ": "tanıyır", "يَذْكُرُ": "xatırlayır, zikr edir"})
a.pk("Boşluğa uyğun olanı seç", "إِنِّي", ["أَنِّي"], "قَالَ-dən sonra gələn sitat إِنَّ / إِنِّي ilə başlayır.", ["قَالَ", "إِنَّ"], ar="قَالَ الْوَلَدُ: ___ مُسْلِمٌ.")
lessons["35"] = {"level4": a.items}

b = L(35, 61)
b.ch("قَالَ الْمُعَلِّمُ: ___ الْعِلْمَ نُورٌ، وَأَشْهَدُ ___ اللَّهَ وَاحِدٌ.", "إِنَّ ... أَنَّ", ["أَنَّ ... إِنَّ", "إِنَّ ... إِنَّ", "أَنَّ ... أَنَّ"], "Müəllim dedi: \"Həqiqətən, elm nurdur və şəhadət edirəm ki, Allah birdir.\"", "قَالَ-dən sonra إِنَّ, أَشْهَدُ-dan sonra أَنَّ gəlir.", ["إِنَّ", "أَنَّ", "قَالَ", "يَشْهَدُ", "عِلْمٌ", "نُورٌ"])
b.ch("أَظُنُّ ___ أَخِي كَرِيمٌ وَأَعْلَمُ ___ أُخْتِي صَالِحَةٌ.", "أَنَّ ... أَنَّ", ["إِنَّ ... أَنَّ", "أَنَّ ... إِنَّ", "إِنَّ ... إِنَّ"], "Güman edirəm ki, qardaşım səxavətlidir və bilirəm ki, bacım salehdir.", "أَظُنُّ və أَعْلَمُ kimi fellərdən sonra hər iki yerdə أَنَّ yazılır.", ["أَنَّ", "إِنَّ", "يَظُنُّ", "يَعْلَمُ", "كَرِيمٌ", "صَالِحٌ"])
b.ch("قَالَتِ الْمَرْأَةُ: ___ أَخَافُ مِنَ اللَّيْلِ وَأَعْلَمُ ___ اللَّهَ مَعِي.", "إِنِّي ... أَنَّ", ["أَنِّي ... أَنَّ", "إِنِّي ... إِنَّ", "أَنِّي ... إِنَّ"], "Qadın dedi: \"Həqiqətən, mən gecədən qorxuram və bilirəm ki, Allah mənimlədir.\"", "قَالَتِ-dən sonra إِنِّي, أَعْلَمُ-dan sonra أَنَّ gəlir.", ["إِنَّ", "أَنَّ", "قَالَ", "يَخَافُ", "لَيْلٌ", "مَعَ"])
b.ch("قَالَ الْوَلَدُ: ___ صَادِقٌ.", "إِنَّكَ", ["أَنَّكَ"], "Oğlan dedi: \"Həqiqətən, sən doğru danışansan.\"", "Sitatın əvvəlində (قَالَ-dən sonra) إِنَّ yazılır: إِنَّكَ.", ["إِنَّ", "قَالَ", "صَادِقٌ"])
b.en("عَلِمْتُ أَنَّ الْمُسْلِمَ ___", "صَادِقٌ", ["صَادِقًا", "صَادِقٍ"], "Bildim ki, müsəlman doğru danışandır.", "أَنَّ-ın xəbəri mərfu olur: صَادِقٌ.", ["أَنَّ", "مُسْلِمٌ", "صَادِقٌ"])
b.en("يَظُنُّ الْمُعَلِّمُ أَنَّ ___ جَدِيدٌ.", "الدَّرْسَ", ["الدَّرْسُ", "الدَّرْسِ"], "Müəllim güman edir ki, dərs yenidir.", "أَنَّ-dan sonra isim mənsub olur: الدَّرْسَ.", ["يَظُنُّ", "أَنَّ", "جَدِيدٌ"])
b.en("عَلِمْتُ أَنَّ الْوَلَدَ لَا ___", "يَخَافُ", ["يَخَافَ", "يَخَافِ"], "Bildim ki, oğlan qorxmur.", "أَنَّ-ın xəbəri olan fel mərfudur: يَخَافُ.", ["أَنَّ", "يَخَافُ", "وَلَدٌ"])
b.ls("قَالَ الرَّجُلُ لِابْنِهِ: إِنَّكَ تَعْلَمُ أَنَّ اللَّهَ مَعَكَ.", "Kişi oğluna dedi: \"Həqiqətən, sən bilirsən ki, Allah səninlədir.\"", ["Kişi oğluna dedi: \"Sən bilmirsən ki, Allah səninlədir.\"", "Kişi qızına dedi: \"Həqiqətən, sən bilirsən ki, Allah səninlədir.\""], "إِنَّكَ — həqiqətən sən; أَنَّ اللَّهَ مَعَكَ — ki, Allah səninlədir.", ["قَالَ", "إِنَّ", "أَنَّ", "يَعْلَمُ", "ابْنٌ"])
b.ls("سَمِعْتُ أَنَّ الْمَرْأَةَ سَتَرْجِعُ غَدًا.", "Eşitdim ki, qadın sabah qayıdacaq.", ["Eşitdim ki, qadın dünən qayıtdı.", "Eşitdim ki, kişi sabah qayıdacaq."], "سَتَرْجِعُ — qayıdacaq (gələcək); الْمَرْأَةَ — qadın.", ["أَنَّ", "يَرْجِعُ", "سَمِعَ"])
b.od("Qadın dedi: \"Həqiqətən, mən qorxmuram.\"", "قَالَتِ الْمَرْأَةُ إِنِّي لَا أَخَافُ", "أَنِّي", "قَالَتِ-dən sonra sitat إِنِّي ilə başlayır.", ["قَالَ", "إِنَّ", "يَخَافُ"])
b.od("Bildim ki, atam şəhərdən qayıdacaq.", "عَلِمْتُ أَنَّ أَبِي سَيَرْجِعُ مِنَ الْمَدِينَةِ", "إِنَّ", "عَلِمْتُ-dən sonra أَنَّ gəlir; gələcək üçün سَيَرْجِعُ.", ["أَنَّ", "أَبٌ", "يَرْجِعُ", "مَدِينَةٌ"])
b.od("Sən (kişi) bilirsən ki, Allah bağışlayandır.", "أَنْتَ تَعْلَمُ أَنَّ اللَّهَ غَفُورٌ", "إِنَّ", "تَعْلَمُ-dan sonra «ki» bağlayıcısı أَنَّ olur; اللَّهَ mənsubdur.", ["أَنْتَ", "يَعْلَمُ", "أَنَّ", "غَفُورٌ"])
b.mt({"يَشْهَدُ": "şahidlik edir", "يَظُنُّ": "güman edir", "يَفْعَلُ": "edir, yerinə yetirir", "يَعْلَمُ": "bilir"})
b.pk("Boşluğa uyğun olanı seç", "إِنَّ", ["أَنَّ", "إِنِّي"], "قَالَتِ-dən sonra sitat إِنَّ ilə başlayır; isim (أَبِي) ondan sonra mənsub olur.", ["قَالَ", "إِنَّ"], ar="قَالَتِ الْبِنْتُ: ___ أَبِي كَرِيمٌ.")
b.pk("Ərəbcəsini seç", "أَعْلَمُ أَنَّكَ", ["أَعْلَمُ إِنَّكَ", "أَعْلَمُ أَنِّي"], "«Bilirəm ki» ifadəsində أَنَّ işlənir; «sən (kişi)» üçün ـكَ artırılır: أَنَّكَ.", ["يَعْلَمُ", "أَنَّ"], az="bilirəm ki, sən (kişi)")
lessons["35"]["level5"] = b.items

# ================= 36 =================
a = L(36, 46)
a.ch("الْمُسْلِمُونَ ___ فِي الْمَسْجِدِ.", "يَسْجُدُونَ", ["يَسْجُدُ", "يَسْجُدْنَ", "يَسْجُدَانِ"], "Müsəlmanlar məsciddə səcdə edirlər.", "Kişi cəmi üçün muzari fel ـُونَ sonluğu alır: يَسْجُدُونَ.", ["يَسْجُدُ", "مُسْلِمٌ", "مَسْجِدٌ"])
a.ch("الْبَنَاتُ ___ الْمَاءَ فِي الْغُرْفَةِ.", "يَشْرَبْنَ", ["يَشْرَبُونَ", "تَشْرَبَانِ"], "Qızlar otaqda su içirlər.", "Qadın cəmi üçün muzari fel ـْنَ sonluğu alır: يَشْرَبْنَ.", ["يَشْرَبُ", "مَاءٌ", "غُرْفَةٌ"])
a.ch("الْوَلَدَانِ ___ الْقُرْآنَ فِي الْمَسْجِدِ.", "يَسْمَعَانِ", ["يَسْمَعُونَ", "تَسْمَعَانِ"], "İki oğlan məsciddə Quran dinləyir.", "İki kişi (müsənna) üçün ـَانِ sonluğu: يَسْمَعَانِ.", ["يَسْمَعُ", "قُرْآنٌ", "مَسْجِدٌ"])
a.ch("هُمْ ___ الْقُرْآنَ وَهُنَّ ___ الدَّرْسَ.", "يَسْمَعُونَ ... يَكْتُبْنَ", ["يَسْمَعْنَ ... يَكْتُبُونَ", "يَسْمَعُونَ ... يَكْتُبُونَ"], "Onlar (kişilər) Quran dinləyirlər, onlar (qadınlar) isə dərsi yazırlar.", "هُمْ → ـُونَ, هُنَّ → ـْنَ.", ["هُمْ", "هُنَّ", "يَسْمَعُ", "يَكْتُبُ"])
a.en("أَنْتُمْ ___ إِلَى الْمَدِينَةِ.", "تَذْهَبُونَ", ["تَذْهَبْنَ", "تَذْهَبَانِ"], "Siz (kişilər) şəhərə gedirsiniz.", "أَنْتُمْ üçün sonluq ـُونَ: تَذْهَبُونَ.", ["أَنْتُمْ", "ذَهَبَ", "مَدِينَةٌ"])
a.en("أَنْتُنَّ ___ اللَّهَ.", "تَشْكُرْنَ", ["تَشْكُرُونَ", "تَشْكُرَانِ"], "Siz (qadınlar) Allaha şükür edirsiniz.", "أَنْتُنَّ üçün sonluq ـْنَ: تَشْكُرْنَ.", ["أَنْتُنَّ", "يَشْكُرُ"])
a.en("الْبِنْتَانِ ___ فِي الْقَرْيَةِ.", "تَسْكُنَانِ", ["تَسْكُنُونَ", "تَسْكُنْ"], "İki qız kənddə yaşayır.", "İki qız (müsənna qadın) üçün ت- prefiksi və ـَانِ sonluğu: تَسْكُنَانِ.", ["يَسْكُنُ", "قَرْيَةٌ"])
a.ls("الْمُسْلِمُونَ يَسْجُدُونَ لِلَّهِ فِي الْمَسْجِدِ.", "Müsəlmanlar məsciddə Allaha səcdə edirlər.", ["Müsəlman məsciddə Allaha səcdə edir.", "Müsəlmanlar evdə Allaha səcdə edirlər."], "الْمُسْلِمُونَ — müsəlmanlar (cəm); يَسْجُدُونَ — səcdə edirlər.", ["يَسْجُدُ", "مُسْلِمٌ", "مَسْجِدٌ"])
a.ls("أَنْتُمْ لَا تَعْمَلُونَ فِي اللَّيْلِ.", "Siz gecə işləmirsiniz.", ["Siz gecə işləyirsiniz.", "Onlar gecə işləmirlər."], "لَا تَعْمَلُونَ — işləmirsiniz; أَنْتُمْ — siz.", ["يَعْمَلُ", "أَنْتُمْ", "لَيْلٌ"])
a.ls("الْوَلَدَانِ لَا يَسْكُنَانِ فِي الْقَرْيَةِ.", "İki oğlan kənddə yaşamır.", ["İki oğlan kənddə yaşayır.", "İki qız kənddə yaşamır."], "لَا يَسْكُنَانِ — yaşamırlar (iki kişi); الْوَلَدَانِ — iki oğlan.", ["يَسْكُنُ", "وَلَدٌ", "قَرْيَةٌ"])
a.od("Onlar (kişilər) namazdan sonra Allaha şükür edirlər.", "هُمْ يَشْكُرُونَ اللَّهَ بَعْدَ الصَّلَاةِ", "يَشْكُرْنَ", "هُمْ (kişi cəmi) ilə fel ـُونَ sonluğu alır: يَشْكُرُونَ.", ["هُمْ", "يَشْكُرُ", "بَعْدَ", "صَلَاةٌ"])
a.od("Siz (qadınlar) bazarda iş görürsünüz.", "أَنْتُنَّ تَعْمَلْنَ فِي السُّوقِ", "تَعْمَلُونَ", "أَنْتُنَّ (qadın cəmi) ilə fel ـْنَ sonluğu alır: تَعْمَلْنَ.", ["أَنْتُنَّ", "يَعْمَلُ", "سُوقٌ"])
a.od("Onlar (qadınlar) dənizə getmirlər.", "هُنَّ لَا يَذْهَبْنَ إِلَى الْبَحْرِ", "يَذْهَبُونَ", "هُنَّ ilə fel ـْنَ sonluğu alır: يَذْهَبْنَ.", ["هُنَّ", "ذَهَبَ", "بَحْرٌ"])
a.mt({"يَخْلُقُ": "yaradır", "يَرْزُقُ": "ruzi verir", "يَشْكُرُ": "şükür edir", "يَسْكُنُ": "yaşayır, sakitləşir"})
a.pk("Düzgün formanı seç", "يَعْمَلْنَ", ["يَعْمَلُونَ", "يَعْمَلَانِ"], "Qadın cəmi (هُنَّ) üçün fel ـْنَ sonluğu alır.", ["هُنَّ", "يَعْمَلُ"], az="onlar (qadınlar) iş görürlər")
lessons["36"] = {"level4": a.items}

b = L(36, 61)
b.ch("قَالَ الرَّجُلُ: إِنَّ الْمُسْلِمِينَ ___ فِي الْمَدِينَةِ.", "يَسْكُنُونَ", ["يَسْكُنُ", "يَسْكُنَانِ"], "Kişi dedi: \"Həqiqətən, müsəlmanlar şəhərdə yaşayırlar.\"", "الْمُسْلِمِينَ kişi cəmidir, xəbər olan fel ـُونَ sonluğu alır: يَسْكُنُونَ.", ["إِنَّ", "قَالَ", "يَسْكُنُ", "مُسْلِمٌ", "مَدِينَةٌ"])
b.ch("هُنَّ سَوْفَ ___ الْمَاءَ وَأَنْتُمْ سَوْفَ ___ الطَّعَامَ.", "يَشْرَبْنَ ... تَأْكُلُونَ", ["يَشْرَبُونَ ... تَأْكُلْنَ", "يَشْرَبْنَ ... تَأْكُلْنَ", "يَشْرَبُونَ ... تَأْكُلُونَ"], "Onlar (qadınlar) su içəcək, siz (kişilər) isə yemək yeyəcəksiniz.", "هُنَّ → ـْنَ, أَنْتُمْ → ـُونَ; سَوْفَ-dan sonra sonluqlar dəyişmir.", ["هُنَّ", "أَنْتُمْ", "سَوْفَ", "يَشْرَبُ", "يَأْكُلُ"])
b.ch("الْوَلَدَانِ ___ الْبَابَ وَالْبِنْتَانِ ___ الدَّرْسَ.", "يَفْتَحَانِ ... تَكْتُبَانِ", ["تَفْتَحَانِ ... يَكْتُبَانِ", "يَفْتَحَانِ ... يَكْتُبَانِ"], "İki oğlan qapını açır, iki qız isə dərsi yazır.", "الْوَلَدَانِ → ي- və ـَانِ; الْبِنْتَانِ → ت- və ـَانِ.", ["يَفْتَحُ", "يَكْتُبُ", "بَابٌ", "بِنْتٌ", "وَلَدٌ"])
b.ch("إِنَّكُمْ ___ الْحَقَّ.", "تَعْرِفُونَ", ["تَعْرِفُ", "تَعْرِفْنَ"], "Həqiqətən, siz haqqı tanıyırsınız.", "إِنَّكُمْ — «siz (kişilər)» deməkdir: تَعْرِفُونَ.", ["إِنَّ", "يَعْرِفُ", "حَقٌّ", "ـكُمْ"])
b.en("إِنَّ الْمُؤْمِنِينَ ___", "يَشْكُرُونَ", ["يَشْكُرْنَ", "يَشْكُرُ", "يَشْكُرَانِ"], "Həqiqətən, möminlər şükür edirlər.", "الْمُؤْمِنِينَ kişi cəmidir: fel ـُونَ sonluğu alır.", ["إِنَّ", "مُؤْمِنٌ", "يَشْكُرُ"])
b.en("عَلِمْتُ أَنَّ الْبَنَاتِ لَا ___", "يَذْهَبْنَ", ["يَذْهَبُونَ", "يَذْهَبَانِ"], "Bildim ki, qızlar getmirlər.", "الْبَنَاتِ qadın cəmidir: fel ـْنَ sonluğu alır.", ["أَنَّ", "بِنْتٌ", "ذَهَبَ"])
b.en("هُمْ يَعْمَلُونَ فِي السُّوقِ وَهُنَّ ___ فِي الْبَيْتِ.", "يَعْمَلْنَ", ["يَعْمَلُونَ", "يَعْمَلُ"], "Onlar (kişilər) bazarda işləyirlər, onlar (qadınlar) isə evdə işləyirlər.", "هُنَّ ilə fel ـْنَ sonluğu alır: يَعْمَلْنَ.", ["هُمْ", "هُنَّ", "يَعْمَلُ", "سُوقٌ", "بَيْتٌ"])
b.ls("الْمُسْلِمُونَ لَا يَسْكُنُونَ فِي الْمَدِينَةِ وَلَكِنَّهُمْ يَعْمَلُونَ فِيهَا.", "Müsəlmanlar şəhərdə yaşamırlar, lakin orada işləyirlər.", ["Müsəlmanlar şəhərdə yaşayırlar, lakin orada işləmirlər.", "Müsəlmanlar şəhərdə yaşamırlar və orada işləmirlər."], "لَا يَسْكُنُونَ — yaşamırlar; يَعْمَلُونَ فِيهَا — orada işləyirlər.", ["يَسْكُنُ", "يَعْمَلُ", "فِيهَا", "لَكِنَّ"])
b.ls("هُنَّ سَوْفَ يَعْمَلْنَ فِي الْقَرْيَةِ وَهُمْ سَوْفَ يَسْكُنُونَ فِي الْمَدِينَةِ.", "Onlar (qadınlar) kənddə işləyəcəklər, onlar (kişilər) isə şəhərdə yaşayacaqlar.", ["Onlar (kişilər) kənddə işləyəcəklər, onlar (qadınlar) isə şəhərdə yaşayacaqlar.", "Onlar (qadınlar) kənddə yaşayacaqlar, onlar (kişilər) isə şəhərdə işləyəcəklər."], "يَعْمَلْنَ — qadınlar işləyirlər; يَسْكُنُونَ — kişilər yaşayırlar.", ["هُنَّ", "هُمْ", "يَعْمَلُ", "يَسْكُنُ"])
b.od("Həqiqətən, Allah insanlara ruzi verir.", "إِنَّ اللَّهَ يَرْزُقُ النَّاسَ", "يَرْزُقُونَ", "اللَّهَ təkdir, ona görə fel təkdə qalır: يَرْزُقُ.", ["إِنَّ", "يَرْزُقُ", "نَاسٌ"])
b.od("Bilirəm ki, siz (kişilər) Allaha şükür edirsiniz.", "أَعْلَمُ أَنَّكُمْ تَشْكُرُونَ اللَّهَ", "تَشْكُرْنَ", "أَنَّكُمْ — «siz (kişilər)»; fel ـُونَ sonluğu alır: تَشْكُرُونَ.", ["أَنَّ", "يَشْكُرُ", "ـكُمْ"])
b.od("Siz (qadınlar) tezliklə məscidə girəcəksiniz.", "أَنْتُنَّ سَوْفَ تَدْخُلْنَ الْمَسْجِدَ", "تَدْخُلُونَ", "أَنْتُنَّ ilə fel ـْنَ sonluğu alır; سَوْفَ onu dəyişmir.", ["أَنْتُنَّ", "سَوْفَ", "يَدْخُلُ", "مَسْجِدٌ"])
b.mt({"يَسْجُدُ": "səcdə edir", "يَغْفِرُ": "bağışlayır", "يَمْلِكُ": "sahibdir, malikdir", "يَعْمَلُ": "iş görür, əməl edir"})
b.pk("Düzgün formanı seç", "تَسْكُنَانِ", ["يَسْكُنَانِ", "تَسْكُنُونَ"], "İki qız üçün ت- prefiksi və ـَانِ sonluğu lazımdır.", ["يَسْكُنُ", "بِنْتٌ"], az="iki qız yaşayır")
b.pk("Ərəbcəsini seç", "يَخْلُقُونَ", ["يَخْلُقْنَ", "يَخْلُقَانِ"], "Kişi cəmi (هُمْ) üçün fel ـُونَ sonluğu alır.", ["هُمْ", "يَخْلُقُ"], az="onlar (kişilər) yaradırlar")
lessons["36"]["level5"] = b.items

tr = {}
def T(n, d):
    for k, v in d.items(): tr[f"q{n}_{k:02d}"] = v
T(33, {1:"Mən kitabı oxuyuram.",2:"Sən (qadın) yazırsan.",6:"O (qadın) su içir.",7:"O (kişi) baxır.",10:"Sən (kişi) qapını açırsan.",11:"Mən eşidirəm.",14:"Biz Quran dinləyirik.",16:"Oğlan dərsi yazır.",17:"Sən (kişi) oxuyursan.",21:"Sən (qadın) Quran dinləyirsən.",22:"O (qadın) açır.",26:"Qız kitabı oxuyur.",27:"Biz baxırıq.",31:"Sən (qadın) otaqda Quran dinləyirsən.",32:"Həqiqətən, kişi yemək yeyir.",35:"O (qadın) qapını açmır.",36:"Sən (kişi) içirsən.",41:"Həqiqətən, bacım kitabı oxuyur.",42:"Mən getmirəm."})
T(34, {1:"Sabah məscidə gedəcəyəm.",2:"Sən (kişi) tezliklə biləcəksən.",6:"O (qadın) sabah evə qayıdacaq.",7:"O (kişi) tezliklə daxil olacaq.",10:"Bu gün oxuyuram, sabah yazacağam.",11:"Mən tezliklə çıxacağam.",14:"Biz sabah şəhərə gedəcəyik.",16:"Sabah oğlan Quran dinləyəcək.",17:"Sən (kişi) tezliklə biləcəksən.",21:"O (qadın) otaqdan çıxacaq.",22:"O (kişi) tezliklə ibadət edəcək.",26:"Sən (qadın) sabah Quran dinləyəcəksən.",27:"O (qadın) tezliklə qayıdacaq.",31:"Sabah qardaşım Məkkəyə gedəcək.",32:"Kişi məscidə girəcək.",35:"Sən (kişi) sabah qapını açacaqsan.",36:"Biz tezliklə çıxacağıq.",41:"Həqiqətən, müsəlman Allaha ibadət edəcək.",42:"O (kişi) qayıtmır."})
T(35, {1:"Həqiqətən, Allah mənim Rəbbimdir.",2:"Kişi dedi: \"Həqiqətən, ev böyükdür.\"",3:"Bildim ki, məscid yaxındır.",7:"Şəhadət edirəm ki, Allah birdir.",9:"Müəllim dedi: \"Həqiqətən, dərs asandır.\"",11:"Qadın dedi: \"Həqiqətən, qardaşım evdədir.\"",14:"Şəhadət edirəm ki, Allah birdir.",16:"Oğlan dedi: \"Həqiqətən, anam şəhərdədir.\"",17:"Kişi bilir ki, qapı yenidir.",18:"Həqiqətən, kişi doğru danışandır.",22:"Bilirəm ki, qardaşım doğru danışandır.",23:"Güman edirəm ki, ev böyükdür.",27:"Şəhadət edirəm ki, Quran haqdır.",28:"Kişi dedi: \"Həqiqətən, şəhər yaxındır.\"",31:"Kişi bildi ki, din asanlıqdır.",32:"Kişi dedi: \"Həqiqətən, Allah bağışlayandır.\"",35:"Oğlan güman edir ki, su çoxdur.",36:"Bilirəm ki, Allah hikmət sahibidir.",41:"Qız dedi: \"Həqiqətən, bacım salehdir.\"",42:"Bildim ki, qadın salehdir."})
T(36, {1:"Onlar (kişilər) dərsi yazırlar.",2:"Siz (kişilər) Quran dinləyirsiniz.",3:"Onlar (qadınlar) yazırlar.",7:"İki oğlan məscidə gedir.",8:"Siz (kişilər) içirsiniz.",11:"İki qız su içir.",12:"İki oğlan yazır.",16:"Onlar (kişilər) bazara getmirlər.",17:"Onlar (qadınlar) açırlar.",21:"İki qız otağa daxil olur.",22:"Siz (kişilər) eşitmirsiniz.",26:"Onlar (kişilər) su içirlər.",27:"Sən (qadın) eşidirsən.",31:"Müsəlmanlar Allaha ibadət edirlər.",32:"Onlar (kişilər) daxil olmurlar.",35:"Siz (qadınlar) tezliklə gedəcəksiniz.",36:"Onlar (kişilər) tezliklə çıxacaqlar.",41:"İki qız tezliklə kitabı açacaq.",42:"Sən (qadın) tezliklə şükür edəcəksən."})

json.dump({"lessons": lessons, "tr": tr}, open("/Users/macbook/Desktop/Lisany-agentler/scratchpad/l45/out_b2_unit4.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)
