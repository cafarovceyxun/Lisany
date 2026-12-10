import json
D = "/Users/macbook/Desktop/Lisany-agentler/scratchpad/l45/"


def C(pa, opts, ans, hint, focus, tr, label=None):
    e = {"kind": "choice"}
    if label:
        e["label"] = label
    e.update(promptAr=pa, options=opts, answer=ans, hint=hint, focus=focus, tr=tr)
    return e


def E(pa, opts, ans, hint, focus, tr):
    return {"kind": "ending", "promptAr": pa, "options": opts, "answer": ans, "hint": hint, "focus": focus, "tr": tr}


def L(pa, opts, ans, hint, focus):
    return {"kind": "listen", "promptAr": pa, "options": opts, "answer": ans, "hint": hint, "focus": focus}


def O(az, opts, ans, hint, focus):
    return {"kind": "order", "promptAz": az, "options": opts, "orderAnswer": ans, "hint": hint, "focus": focus}


def M(pairs):
    return {"kind": "match", "pairs": pairs}


def P(label, az, opts, ans, hint, focus, pa=None):
    e = {"kind": "pick", "label": label}
    if az:
        e["promptAz"] = az
    if pa:
        e["promptAr"] = pa
    e.update(options=opts, answer=ans, hint=hint, focus=focus)
    return e


lessons = {}

# ---------------------------------------------------------------- DƏRS 6
l6_4 = [
    C("___ أُخْتٌ كَبِيرَةٌ.", ["هَذِهِ", "هَذَا"], 0, "أُخْتٌ qadın cinsindədir, ona görə هَذِهِ işlənir.", ["هَذِهِ", "أُخْتٌ", "ة"], "Bu böyük bacıdır.", "Qadın cinsli isim"),
    C("هَذَا ___ كَبِيرٌ.", ["جَبَلٌ", "جَنَّةٌ"], 0, "هَذَا və كَبِيرٌ kişi cinsindədir; جَبَلٌ kişi cinslidir, جَنَّةٌ isə qadın (ة).", ["هَذَا", "جَبَلٌ", "جَنَّةٌ", "كَبِيرٌ"], "Bu böyük dağdır.", "Cinsə uyğun ismi seç"),
    C("أَيْنَ الْأُمُّ؟ ___ فِي السُّوقِ.", ["هِيَ", "هُوَ"], 0, "الْأُمُّ qadın cinslidir, cavabda هِيَ deyilir.", ["أَيْنَ", "أُمٌّ", "هِيَ", "سُوقٌ", "فِي"], "Ana haradadır? O, bazardadır."),
    C("___ يَدٌ وَ___ جَمَلٌ.", ["هَذِهِ ... هَذَا", "هَذَا ... هَذِهِ", "هَذِهِ ... هَذِهِ"], 0, "يَدٌ qadın cinslidir — هَذِهِ; جَمَلٌ kişi cinslidir — هَذَا.", ["هَذِهِ", "هَذَا", "يَدٌ", "جَمَلٌ"], "Bu əldir, bu isə dəvədir."),
    E("هَذَا كِتَابُ ___", ["الْأُخْتِ", "الْأُخْتُ", "الْأُخْتَ"], 0, "İzafətdə ikinci söz (müzafün ileyh) məcrur olur: كِتَابُ الْأُخْتِ.", ["كِتَابٌ", "أُخْتٌ", "الـ", "ـِ"], "Bu bacının kitabıdır."),
    E("الْبِنْتُ تَحْتَ ___", ["الشَّمْسِ", "الشَّمْسُ", "الشَّمْسَ"], 0, "تَحْتَ zərfindən sonra isim məcrur (ـِ) olur.", ["بِنْتٌ", "تَحْتَ", "شَمْسٌ", "ـِ"], "Qız günəşin altındadır."),
    E("هَذَا قَلَمٌ عَلَى ___", ["الْأَرْضِ", "الْأَرْضُ", "الْأَرْضَ"], 0, "عَلَى ön qoşmasından sonra isim kəsrə (ـِ) alır.", ["قَلَمٌ", "عَلَى", "أَرْضٌ", "ـِ"], "Bu, yerin üstündəki qələmdir."),
    L("هَذِهِ بِنْتٌ صَغِيرَةٌ وَهَذَا وَلَدٌ كَبِيرٌ.", ["Bu kiçik qızdır, bu isə böyük oğlandır.", "Bu böyük qızdır, bu isə kiçik oğlandır.", "Bu kiçik qızdır, bu isə kiçik oğlandır."], 0, "بِنْتٌ صَغِيرَةٌ — kiçik qız; وَلَدٌ كَبِيرٌ — böyük oğlan.", ["هَذِهِ", "بِنْتٌ", "وَلَدٌ", "صَغِيرٌ", "كَبِيرٌ"]),
    L("هَذَا لِلْأُخْتِ وَهَذِهِ لِلْأُمِّ.", ["Bu bacınındır, bu isə ananındır.", "Bu ananındır, bu isə bacınındır.", "Bu bacınındır, bu isə qızındır."], 0, "لِلْأُخْتِ — bacınındır, لِلْأُمِّ — ananındır.", ["لِـ", "أُخْتٌ", "أُمٌّ", "هَذِهِ"]),
    L("النَّارُ تَحْتَ الْحَجَرِ وَالْمَاءُ فِي الْبَحْرِ.", ["Od daşın altındadır, su isə dənizdədir.", "Od daşın altındadır, su isə çaydadır.", "Su daşın altındadır, od isə dənizdədir."], 0, "تَحْتَ — altında, فِي — içində; النَّارُ od, الْمَاءُ su.", ["نَارٌ", "تَحْتَ", "حَجَرٌ", "مَاءٌ", "بَحْرٌ", "فِي"]),
    O("Bu bacının qələmidir.", ["الْأُخْتِ", "هَذَا", "قَلَمُ", "هَذِهِ"], "هَذَا قَلَمُ الْأُخْتِ", "قَلَمٌ kişi cinslidir — هَذَا; müzafün ileyh الْأُخْتِ məcrurdur.", ["هَذَا", "قَلَمٌ", "أُخْتٌ"]),
    O("Bu ananın bağçasıdır.", ["جَنَّةُ", "هَذِهِ", "الْأُمِّ", "هَذَا"], "هَذِهِ جَنَّةُ الْأُمِّ", "جَنَّةٌ qadın cinslidir — هَذِهِ; الْأُمِّ məcrurdur.", ["هَذِهِ", "جَنَّةٌ", "أُمٌّ"]),
    O("Qələm haradadır? O, evdədir.", ["أَيْنَ", "هِيَ", "فِي", "الْبَيْتِ", "الْقَلَمُ؟", "هُوَ"], "أَيْنَ الْقَلَمُ؟ هُوَ فِي الْبَيْتِ", "قَلَمٌ kişi cinslidir — cavabda هُوَ; فِي-dən sonra الْبَيْتِ məcrurdur.", ["أَيْنَ", "قَلَمٌ", "هُوَ", "فِي", "بَيْتٌ"]),
    M({"جَبَلٌ": "dağ", "جَنَّةٌ": "bağça, cənnət", "أُخْتٌ": "bacı", "تَحْتَ": "altında"}),
    P("Qadın cinsli sözü seç", "Hansı söz qadın cinslidir?", ["شَمْسٌ", "قَمَرٌ", "نَهَرٌ", "جَبَلٌ"], 0, "شَمْسٌ qadın cinslidir, ona görə هَذِهِ شَمْسٌ deyilir; qalanları kişi cinslidir.", ["شَمْسٌ", "قَمَرٌ", "نَهَرٌ", "جَبَلٌ", "هَذِهِ"]),
]
l6_5 = [
    C("___ بِنْتٌ صَغِيرَةٌ وَ___ وَلَدٌ كَبِيرٌ.", ["هَذِهِ ... هَذَا", "هَذَا ... هَذِهِ", "هَذِهِ ... هَذِهِ"], 0, "بِنْتٌ qadın — هَذِهِ; وَلَدٌ kişi — هَذَا.", ["هَذِهِ", "هَذَا", "بِنْتٌ", "وَلَدٌ"], "Bu kiçik qızdır, bu isə böyük oğlandır."),
    C("أَيْنَ يَدُ الْبِنْتِ؟ ___ تَحْتَ الْكِتَابِ.", ["هِيَ", "هُوَ"], 0, "يَدٌ qadın cinslidir, cavabda هِيَ işlənir.", ["أَيْنَ", "يَدٌ", "بِنْتٌ", "هِيَ", "تَحْتَ", "كِتَابٌ"], "Qızın əli haradadır? O, kitabın altındadır."),
    C("هِيَ بِنْتٌ ___ وَهُوَ وَلَدٌ ___.", ["صَغِيرَةٌ ... صَغِيرٌ", "صَغِيرٌ ... صَغِيرَةٌ", "صَغِيرَةٌ ... صَغِيرَةٌ"], 0, "Sifət ismə cinsdə uyğun gəlir: بِنْتٌ صَغِيرَةٌ, وَلَدٌ صَغِيرٌ.", ["بِنْتٌ", "وَلَدٌ", "صَغِيرٌ", "هِيَ", "هُوَ", "ة"], "O kiçik qızdır, o isə kiçik oğlandır."),
    C("لِمَنْ ___؟ هِيَ لِأُخْتِ الْوَلَدِ.", ["هَذِهِ", "هَذَا"], 0, "Cavabda هِيَ (qadın) olduğu üçün sualda هَذِهِ işlənir.", ["لِمَنْ", "هَذِهِ", "هِيَ", "أُخْتٌ", "وَلَدٌ"], "Bu kimindir? O, oğlanın bacısınındır."),
    E("هَذِهِ جَنَّةُ أُمِّ ___", ["الْوَلَدِ", "الْوَلَدُ", "الْوَلَدَ", "وَلَدٌ"], 0, "Hər müzafün ileyh məcrur olur: جَنَّةُ أُمِّ الْوَلَدِ.", ["جَنَّةٌ", "أُمٌّ", "وَلَدٌ", "الـ", "ـِ"], "Bu, oğlanın anasının bağçasıdır."),
    E("هَذَا مِفْتَاحُ بَابِ ___", ["الْبَيْتِ", "الْبَيْتُ", "الْبَيْتَ"], 0, "İzafət zəncirində sonuncu söz məcrur olur: مِفْتَاحُ بَابِ الْبَيْتِ.", ["مِفْتَاحٌ", "بَابٌ", "بَيْتٌ", "ـِ"], "Bu, evin qapısının açarıdır."),
    E("هَذِهِ أُخْتٌ ___", ["صَغِيرَةٌ", "صَغِيرَةً", "صَغِيرَةٍ", "صَغِيرٌ"], 0, "Sifət ismə uyğundur: qadın (ة) və mərfu (ـٌ) — صَغِيرَةٌ.", ["هَذِهِ", "أُخْتٌ", "صَغِيرٌ", "ة", "ـٌ"], "Bu kiçik bacıdır."),
    L("لِمَنْ هَذِهِ؟ هِيَ لِأُخْتِ الرَّجُلِ.", ["Bu kimindir? O, kişinin bacısınındır.", "Bu kimindir? O, kişinin anasınındır.", "Bu kimdir? O, kişinin bacısıdır."], 0, "لِمَنْ — kimindir? (mülkiyyət); لِأُخْتِ — bacısınındır.", ["لِمَنْ", "هَذِهِ", "هِيَ", "أُخْتٌ", "رَجُلٌ"]),
    L("هَذَا مِفْتَاحُ الْبَابِ وَهَذِهِ يَدُ الْوَلَدِ.", ["Bu qapının açarıdır, bu isə oğlanın əlidir.", "Bu qapının açarıdır, bu isə oğlanın gözüdür.", "Bu evin açarıdır, bu isə oğlanın əlidir."], 0, "مِفْتَاحُ الْبَابِ — qapının açarı; يَدُ الْوَلَدِ — oğlanın əli.", ["مِفْتَاحٌ", "بَابٌ", "يَدٌ", "وَلَدٌ", "هَذِهِ"]),
    L("أَهَذِهِ شَمْسٌ؟ لَا، هَذِهِ نَارٌ.", ["Bu günəşdir? Xeyr, bu oddur.", "Bu günəşdir? Bəli, bu oddur.", "Bu günəş deyil? Xeyr, bu aydır."], 0, "أَ — sual hərfi, لَا — xeyr; شَمْسٌ günəş, نَارٌ od.", ["أَ", "لَا", "هَذِهِ", "شَمْسٌ", "نَارٌ"]),
    O("Bu, ananın bağçasının qapısıdır.", ["هَذَا", "بَابُ", "جَنَّةِ", "الْأُمِّ", "هَذِهِ"], "هَذَا بَابُ جَنَّةِ الْأُمِّ", "بَابٌ kişi cinslidir — هَذَا; جَنَّةِ və الْأُمِّ müzafün ileyh kimi məcrurdur.", ["هَذَا", "بَابٌ", "جَنَّةٌ", "أُمٌّ"]),
    O("Bu böyük bağçadır, bu isə kiçik bulaqdır.", ["هَذِهِ", "جَنَّةٌ", "كَبِيرَةٌ", "وَهَذِهِ", "عَيْنٌ", "صَغِيرَةٌ", "هَذَا"], "هَذِهِ جَنَّةٌ كَبِيرَةٌ وَهَذِهِ عَيْنٌ صَغِيرَةٌ", "جَنَّةٌ və عَيْنٌ qadın cinslidir: هَذِهِ və sifətlər ة ilə (كَبِيرَةٌ، صَغِيرَةٌ).", ["هَذِهِ", "جَنَّةٌ", "عَيْنٌ", "كَبِيرٌ", "صَغِيرٌ", "ة"]),
    O("Bacı haradadır? O, günəşin altındadır.", ["أَيْنَ", "الْأُخْتُ؟", "هِيَ", "تَحْتَ", "الشَّمْسِ", "هُوَ"], "أَيْنَ الْأُخْتُ؟ هِيَ تَحْتَ الشَّمْسِ", "أُخْتٌ qadın cinslidir — هِيَ; تَحْتَ-dən sonra الشَّمْسِ məcrurdur.", ["أَيْنَ", "أُخْتٌ", "هِيَ", "تَحْتَ", "شَمْسٌ"]),
    M({"يَدٌ": "əl", "عَيْنٌ": "göz, bulaq", "أُمٌّ": "ana", "شَمْسٌ": "günəş"}),
    P("Sual sözünü seç", "kimindir?", ["لِمَنْ", "مَنْ", "أَيْنَ", "مَا"], 0, "لِـ + مَنْ = لِمَنْ — «kimindir?» mülkiyyət sualıdır.", ["لِمَنْ", "مَنْ", "أَيْنَ", "مَا"]),
]
lessons["6"] = (l6_4, l6_5)

# ---------------------------------------------------------------- DƏRS 7
l7_4 = [
    C("___ نَاقَةٌ كَبِيرَةٌ.", ["تِلْكَ", "ذَلِكَ"], 0, "نَاقَةٌ qadın cinslidir; uzaqdakı qadın ismi üçün تِلْكَ işlənir.", ["تِلْكَ", "نَاقَةٌ", "ة"], "O böyük dişi dəvədir.", "Uzaqdakı qadın ismini göstər"),
    C("هَذَا جَبَلٌ وَ___ نَهَرٌ.", ["ذَلِكَ", "تِلْكَ"], 0, "نَهَرٌ kişi cinslidir, uzaq üçün ذَلِكَ işlənir.", ["هَذَا", "جَبَلٌ", "ذَلِكَ", "نَهَرٌ"], "Bu dağdır, o isə çaydır."),
    C("أَيْنَ الْقَرْيَةُ؟ ___ قَرِيبَةٌ مِنَ الْمَدِينَةِ.", ["هِيَ", "هُوَ"], 0, "قَرْيَةٌ qadın cinslidir — cavabda هِيَ.", ["أَيْنَ", "قَرْيَةٌ", "هِيَ", "مَدِينَةٌ", "قَرِيبٌ", "مِنْ"], "Kənd haradadır? O, şəhərə yaxındır."),
    C("___ آيَةٌ وَ___ نَجْمٌ.", ["هَذِهِ ... ذَلِكَ", "هَذَا ... تِلْكَ", "هَذِهِ ... تِلْكَ"], 0, "آيَةٌ qadın — هَذِهِ; نَجْمٌ kişi — ذَلِكَ.", ["هَذِهِ", "ذَلِكَ", "آيَةٌ", "نَجْمٌ"], "Bu ayədir, o isə ulduzdur."),
    E("تِلْكَ شَجَرَةُ ___", ["الْمَسْجِدِ", "الْمَسْجِدُ", "الْمَسْجِدَ"], 0, "Müzafün ileyh məcrur olur: شَجَرَةُ الْمَسْجِدِ.", ["تِلْكَ", "شَجَرَةٌ", "مَسْجِدٌ", "ـِ"], "O, məscidin ağacıdır."),
    E("السَّفِينَةُ قَرِيبَةٌ مِنَ ___", ["الْبَحْرِ", "الْبَحْرُ", "الْبَحْرَ"], 0, "مِنْ ön qoşmasından sonra isim məcrur (ـِ) olur.", ["سَفِينَةٌ", "قَرِيبٌ", "مِنْ", "بَحْرٌ", "ـِ"], "Gəmi dənizə yaxındır."),
    E("ذَلِكَ جَمَلٌ ___", ["كَبِيرٌ", "كَبِيرًا", "كَبِيرٍ", "كَبِيرَةٌ"], 0, "جَمَلٌ kişi cinslidir: sifət mərfu və ة-siz — كَبِيرٌ.", ["ذَلِكَ", "جَمَلٌ", "كَبِيرٌ", "ـٌ"], "O böyük dəvədir."),
    L("تِلْكَ مَدِينَةٌ قَدِيمَةٌ وَذَلِكَ بَيْتٌ جَدِيدٌ.", ["O köhnə şəhərdir, o isə yeni evdir.", "O yeni şəhərdir, o isə köhnə evdir.", "Bu köhnə şəhərdir, o isə yeni evdir."], 0, "مَدِينَةٌ قَدِيمَةٌ — köhnə şəhər; بَيْتٌ جَدِيدٌ — yeni ev.", ["تِلْكَ", "ذَلِكَ", "مَدِينَةٌ", "قَدِيمٌ", "بَيْتٌ", "جَدِيدٌ"]),
    L("أَتِلْكَ سَفِينَةٌ؟ لَا، تِلْكَ نَاقَةٌ.", ["O gəmidir? Xeyr, o dişi dəvədir.", "O gəmidir? Bəli, o dişi dəvədir.", "O gəmidir, bu isə dişi dəvədir."], 0, "أَ sual bildirir, لَا — xeyr; cavab: تِلْكَ نَاقَةٌ.", ["أَ", "لَا", "تِلْكَ", "سَفِينَةٌ", "نَاقَةٌ"]),
    L("الْآيَةُ فِي الْكِتَابِ وَالْكِتَابُ فِي الْبَيْتِ.", ["Ayə kitabdadır, kitab isə evdədir.", "Ayə evdədir, kitab isə bazardadır.", "Ayə kitabdadır, kitab isə bazardadır."], 0, "فِي الْكِتَابِ — kitabda; فِي الْبَيْتِ — evdə.", ["آيَةٌ", "كِتَابٌ", "بَيْتٌ", "فِي"]),
    O("O ağacdır, bu isə kəndir.", ["تِلْكَ", "شَجَرَةٌ", "وَهَذِهِ", "قَرْيَةٌ", "وَتِلْكَ"], "تِلْكَ شَجَرَةٌ وَهَذِهِ قَرْيَةٌ", "Uzaq — تِلْكَ, yaxın — هَذِهِ; hər ikisi qadın cinslidir.", ["تِلْكَ", "هَذِهِ", "شَجَرَةٌ", "قَرْيَةٌ"]),
    O("O, yeni saatdır.", ["تِلْكَ", "سَاعَةٌ", "جَدِيدَةٌ", "جَدِيدٌ"], "تِلْكَ سَاعَةٌ جَدِيدَةٌ", "سَاعَةٌ qadın cinslidir: تِلْكَ və sifət جَدِيدَةٌ.", ["تِلْكَ", "سَاعَةٌ", "جَدِيدٌ", "ة"]),
    O("Dişi dəvə haradadır? O, ağacın altındadır.", ["أَيْنَ", "النَّاقَةُ؟", "هِيَ", "تَحْتَ", "الشَّجَرَةِ", "هُوَ"], "أَيْنَ النَّاقَةُ؟ هِيَ تَحْتَ الشَّجَرَةِ", "نَاقَةٌ qadın cinslidir — هِيَ; تَحْتَ-dən sonra məcrur: الشَّجَرَةِ.", ["أَيْنَ", "نَاقَةٌ", "هِيَ", "تَحْتَ", "شَجَرَةٌ"]),
    M({"ذَلِكَ": "o (uzaq)", "تِلْكَ": "o (qadın, uzaq)", "عَلَى": "üstündə, üzərində", "تَحْتَ": "altında"}),
    P("Uzaq işarəni seç", "o (qadın cinsi, uzaq)", ["تِلْكَ", "ذَلِكَ", "هَذِهِ", "هَذَا"], 0, "تِلْكَ — uzaqdakı qadın cinsli şeyi göstərir.", ["تِلْكَ", "ذَلِكَ", "هَذِهِ", "هَذَا"]),
]
l7_5 = [
    C("___ مَدِينَةٌ كَبِيرَةٌ وَ___ قَرْيَةٌ صَغِيرَةٌ.", ["تِلْكَ ... هَذِهِ", "ذَلِكَ ... هَذِهِ", "تِلْكَ ... ذَلِكَ"], 0, "مَدِينَةٌ və قَرْيَةٌ qadın cinslidir: uzaq — تِلْكَ, yaxın — هَذِهِ.", ["تِلْكَ", "هَذِهِ", "مَدِينَةٌ", "قَرْيَةٌ"], "O böyük şəhərdir, bu isə kiçik kəndir."),
    C("___ جَمَلٌ وَ___ سَفِينَةٌ.", ["ذَلِكَ ... تِلْكَ", "تِلْكَ ... ذَلِكَ", "هَذِهِ ... ذَلِكَ"], 0, "جَمَلٌ kişi — ذَلِكَ; سَفِينَةٌ qadın — تِلْكَ.", ["ذَلِكَ", "تِلْكَ", "جَمَلٌ", "سَفِينَةٌ"], "O dəvədir, o isə gəmidir."),
    C("مَنْ ___؟ ___ أُمُّ الْبِنْتِ.", ["تِلْكَ ... هِيَ", "ذَلِكَ ... هِيَ", "تِلْكَ ... هُوَ"], 0, "أُمٌّ qadın cinslidir: sualda تِلْكَ, cavabda هِيَ.", ["مَنْ", "تِلْكَ", "هِيَ", "أُمٌّ", "بِنْتٌ"], "O kimdir? O, qızın anasıdır."),
    C("السَّاعَةُ ___ وَالسَّفِينَةُ ___.", ["قَرِيبَةٌ ... كَبِيرَةٌ", "قَرِيبٌ ... كَبِيرٌ", "قَرِيبَةٌ ... كَبِيرٌ"], 0, "سَاعَةٌ və سَفِينَةٌ qadın cinslidir, sifətlər ة alır.", ["سَاعَةٌ", "سَفِينَةٌ", "قَرِيبٌ", "كَبِيرٌ", "ة"], "Saat yaxındır, gəmi isə böyükdür."),
    E("تِلْكَ نَاقَةُ بِنْتِ ___", ["الرَّجُلِ", "الرَّجُلُ", "الرَّجُلَ", "رَجُلٌ"], 0, "İzafət zəncirində sonuncu söz məcrur olur.", ["نَاقَةٌ", "بِنْتٌ", "رَجُلٌ", "الـ", "ـِ"], "O, kişinin qızının dişi dəvəsidir."),
    E("تِلْكَ آيَةٌ فِي ___", ["الْكِتَابِ", "الْكِتَابُ", "الْكِتَابَ"], 0, "فِي ön qoşmasından sonra isim məcrur (ـِ) olur.", ["آيَةٌ", "فِي", "كِتَابٌ", "ـِ"], "O, kitabdakı ayədir."),
    E("تِلْكَ مَدِينَةٌ ___", ["قَدِيمَةٌ", "قَدِيمَةً", "قَدِيمَةٍ", "قَدِيمٌ"], 0, "مَدِينَةٌ qadın cinslidir: sifət də qadın və mərfu — قَدِيمَةٌ.", ["تِلْكَ", "مَدِينَةٌ", "قَدِيمٌ", "ة", "ـٌ"], "O köhnə şəhərdir."),
    L("أَذَلِكَ جَبَلٌ؟ لَا، ذَلِكَ حَجَرٌ كَبِيرٌ.", ["O dağdır? Xeyr, o böyük daşdır.", "O dağdır? Bəli, o böyük daşdır.", "O dağdır? Xeyr, o kiçik daşdır."], 0, "لَا — xeyr; حَجَرٌ كَبِيرٌ — böyük daş.", ["أَ", "لَا", "ذَلِكَ", "جَبَلٌ", "حَجَرٌ", "كَبِيرٌ"]),
    L("تِلْكَ سَفِينَةُ ابْنِ الرَّجُلِ وَهَذِهِ نَاقَةُ الْبِنْتِ.", ["O, kişinin oğlunun gəmisidir, bu isə qızın dişi dəvəsidir.", "Bu, kişinin oğlunun gəmisidir, o isə qızın dişi dəvəsidir.", "O, kişinin qızının gəmisidir, bu isə oğlanın dişi dəvəsidir."], 0, "تِلْكَ — o (uzaq), هَذِهِ — bu (yaxın); ابْنُ الرَّجُلِ — kişinin oğlu.", ["تِلْكَ", "هَذِهِ", "سَفِينَةٌ", "ابْنٌ", "رَجُلٌ", "نَاقَةٌ", "بِنْتٌ"]),
    L("تِلْكَ قَرْيَةٌ تَحْتَ الْجَبَلِ وَهَذِهِ شَجَرَةٌ عَلَى الْجَبَلِ.", ["O dağın altındakı kənddir, bu isə dağın üstündəki ağacdır.", "O dağın üstündəki kənddir, bu isə dağın altındakı ağacdır.", "Bu dağın altındakı kənddir, o isə dağın üstündəki ağacdır."], 0, "تَحْتَ — altında, عَلَى — üstündə; تِلْكَ — o, هَذِهِ — bu.", ["تِلْكَ", "هَذِهِ", "قَرْيَةٌ", "تَحْتَ", "جَبَلٌ", "شَجَرَةٌ", "عَلَى"]),
    O("Bu böyük gəmidir, o isə kiçik ağacdır.", ["هَذِهِ", "سَفِينَةٌ", "كَبِيرَةٌ", "وَتِلْكَ", "شَجَرَةٌ", "صَغِيرَةٌ", "وَذَلِكَ"], "هَذِهِ سَفِينَةٌ كَبِيرَةٌ وَتِلْكَ شَجَرَةٌ صَغِيرَةٌ", "سَفِينَةٌ və شَجَرَةٌ qadın cinslidir: هَذِهِ / تِلْكَ və sifətlər ة ilə.", ["هَذِهِ", "تِلْكَ", "سَفِينَةٌ", "شَجَرَةٌ", "كَبِيرٌ", "صَغِيرٌ"]),
    O("O, şəhər qapısının saatıdır.", ["تِلْكَ", "سَاعَةُ", "بَابِ", "الْمَدِينَةِ", "ذَلِكَ"], "تِلْكَ سَاعَةُ بَابِ الْمَدِينَةِ", "سَاعَةٌ qadın cinslidir — تِلْكَ; izafətdə sonrakı sözlər məcrurdur.", ["تِلْكَ", "سَاعَةٌ", "بَابٌ", "مَدِينَةٌ"]),
    O("Ağac haradadır? O, dağın üstündədir.", ["أَيْنَ", "الشَّجَرَةُ؟", "هِيَ", "عَلَى", "الْجَبَلِ", "هُوَ"], "أَيْنَ الشَّجَرَةُ؟ هِيَ عَلَى الْجَبَلِ", "شَجَرَةٌ qadın cinslidir — هِيَ; عَلَى-dən sonra الْجَبَلِ məcrurdur.", ["أَيْنَ", "شَجَرَةٌ", "هِيَ", "عَلَى", "جَبَلٌ"]),
    M({"تِلْكَ": "o (qadın, uzaq)", "سَاعَةٌ": "saat, vaxt", "مَدِينَةٌ": "şəhər", "شَجَرَةٌ": "ağac"}),
    P("Uyğun sözü seç", "Hansı söz تِلْكَ ilə işlənir?", ["شَجَرَةٌ", "نَهَرٌ", "حَجَرٌ"], 0, "تِلْكَ qadın cinsli isimlə işlənir; شَجَرَةٌ ة ilə bitir, qalanları kişi cinslidir.", ["تِلْكَ", "شَجَرَةٌ", "نَهَرٌ", "حَجَرٌ", "ة"]),
]
lessons["7"] = (l7_4, l7_5)

# ---------------------------------------------------------------- DƏRS 8
l8_4 = [
    C("هَذَا ___ جَدِيدٌ.", ["الْبَابُ", "بَابٌ"], 0, "الـ-li isim işarə əvəzliyindən sonra birləşmə yaradır və xəbər tələb edir: هَذَا الْبَابُ جَدِيدٌ.", ["هَذَا", "الـ", "بَابٌ", "جَدِيدٌ"], "Bu qapı yenidir.", "Bu qapı yenidir"),
    C("ذَلِكَ ___ قَدِيمٌ.", ["الْمَسْجِدُ", "مَسْجِدٌ"], 0, "«O məscid köhnədir» demək üçün isim الـ almalıdır.", ["ذَلِكَ", "الـ", "مَسْجِدٌ", "قَدِيمٌ"], "O məscid köhnədir.", "O məscid köhnədir"),
    C("الْحِمَارُ ___ الْبَابِ.", ["خَلْفَ", "أَمَامَ", "تَحْتَ"], 0, "خَلْفَ — arxasında; sonrakı isim məcrurdur: خَلْفَ الْبَابِ.", ["حِمَارٌ", "خَلْفَ", "بَابٌ", "أَمَامَ"], "Eşşək qapının arxasındadır.", "Eşşək qapının arxasındadır"),
    C("___ الْمَسْجِدُ كَبِيرٌ وَ___ السُّوقُ قَرِيبٌ.", ["هَذَا ... ذَلِكَ", "هَذِهِ ... ذَلِكَ", "هَذَا ... تِلْكَ"], 0, "مَسْجِدٌ və سُوقٌ kişi cinslidir: هَذَا / ذَلِكَ.", ["هَذَا", "ذَلِكَ", "مَسْجِدٌ", "سُوقٌ", "الـ"], "Bu məscid böyükdür, o bazar isə yaxındır."),
    E("الْمَالُ خَلْفَ ___", ["الْبَابِ", "الْبَابُ", "الْبَابَ"], 0, "خَلْفَ zərfindən sonra isim məcrur (ـِ) olur.", ["مَالٌ", "خَلْفَ", "بَابٌ", "ـِ"], "Mal qapının arxasındadır."),
    E("تِلْكَ الشَّجَرَةُ فِي ___", ["الْقَرْيَةِ", "الْقَرْيَةُ", "الْقَرْيَةَ"], 0, "فِي ön qoşmasından sonra isim kəsrə (ـِ) alır.", ["تِلْكَ", "شَجَرَةٌ", "فِي", "قَرْيَةٌ", "ـِ"], "O ağac kənddədir."),
    E("هَذَا الْكِتَابُ ___", ["جَدِيدٌ", "جَدِيدًا", "جَدِيدٍ", "جَدِيدَةٌ"], 0, "Xəbər mərfu (ـٌ) olur; كِتَابٌ kişi cinsli olduğu üçün ة yoxdur.", ["هَذَا", "كِتَابٌ", "جَدِيدٌ", "ـٌ"], "Bu kitab yenidir."),
    L("ذَلِكَ الْبَلَدُ كَبِيرٌ وَتِلْكَ الْقَرْيَةُ صَغِيرَةٌ.", ["O ölkə böyükdür, o kənd isə kiçikdir.", "O ölkə kiçikdir, o kənd isə böyükdür.", "Bu ölkə böyükdür, o kənd isə kiçikdir."], 0, "بَلَدٌ kişi — ذَلِكَ, كَبِيرٌ; قَرْيَةٌ qadın — تِلْكَ, صَغِيرَةٌ.", ["ذَلِكَ", "تِلْكَ", "بَلَدٌ", "قَرْيَةٌ", "كَبِيرٌ", "صَغِيرٌ"]),
    L("هَذَا الْمَالُ أَمَامَ الْبَابِ.", ["Bu mal qapının önündədir.", "Bu mal qapının arxasındadır.", "Bu qapı malın önündədir."], 0, "أَمَامَ — önündə; الْمَالُ — mal, الْبَابِ — qapının.", ["هَذَا", "مَالٌ", "أَمَامَ", "بَابٌ"]),
    L("هَذِهِ مَدِينَةٌ، وَهَذِهِ الْمَدِينَةُ قَدِيمَةٌ.", ["Bu şəhərdir, bu şəhər isə köhnədir.", "Bu şəhər köhnədir, bu isə şəhərdir.", "Bu şəhərdir, o şəhər isə yenidir."], 0, "الـ-siz isim tam cümlədir (bu şəhərdir); الـ-li isimdən sonra xəbər gəlir.", ["هَذِهِ", "مَدِينَةٌ", "الـ", "قَدِيمٌ"]),
    O("Bu qapı böyükdür.", ["الْبَابُ", "كَبِيرٌ", "هَذَا", "هَذِهِ"], "هَذَا الْبَابُ كَبِيرٌ", "بَابٌ kişi cinslidir — هَذَا; الْبَابُ + xəbər كَبِيرٌ.", ["هَذَا", "الـ", "بَابٌ", "كَبِيرٌ"]),
    O("Gəmi o şəhərin önündədir.", ["السَّفِينَةُ", "أَمَامَ", "تِلْكَ", "الْمَدِينَةِ", "خَلْفَ", "ذَلِكَ"], "السَّفِينَةُ أَمَامَ تِلْكَ الْمَدِينَةِ", "مَدِينَةٌ qadın cinslidir — تِلْكَ; أَمَامَ-dan sonra məcrur: الْمَدِينَةِ.", ["سَفِينَةٌ", "أَمَامَ", "تِلْكَ", "مَدِينَةٌ", "الـ"]),
    O("Mal o ölkədədir.", ["الْمَالُ", "فِي", "ذَلِكَ", "الْبَلَدِ", "تِلْكَ"], "الْمَالُ فِي ذَلِكَ الْبَلَدِ", "بَلَدٌ kişi cinslidir — ذَلِكَ; فِي-dən sonra الْبَلَدِ məcrurdur.", ["مَالٌ", "فِي", "ذَلِكَ", "بَلَدٌ"]),
    M({"هُدًى": "hidayət, doğru yol", "دُنْيَا": "dünya", "خَلْفَ": "arxasında", "أَمَامَ": "önündə, qarşısında"}),
    P("Mənanı ərəbcə seç", "ölkə, yurd", ["بَلَدٌ", "بَابٌ", "بَحْرٌ"], 0, "بَلَدٌ — ölkə, yurd.", ["بَلَدٌ", "بَابٌ", "بَحْرٌ"]),
]
l8_5 = [
    C("___ الْكِتَابُ قَدِيمٌ، وَ___ الْمَدِينَةُ جَدِيدَةٌ.", ["هَذَا ... تِلْكَ", "هَذِهِ ... تِلْكَ", "هَذَا ... ذَلِكَ"], 0, "كِتَابٌ kişi — هَذَا; مَدِينَةٌ qadın — تِلْكَ.", ["هَذَا", "تِلْكَ", "كِتَابٌ", "مَدِينَةٌ", "الـ"], "Bu kitab köhnədir, o şəhər isə yenidir."),
    C("هَذَا ___ كَبِيرٌ وَذَلِكَ ___ صَغِيرٌ.", ["السُّوقُ ... الْمَسْجِدُ", "سُوقٌ ... مَسْجِدٌ", "السُّوقُ ... مَسْجِدٌ"], 0, "«Bu bazar böyükdür» — الـ-li isim + xəbər; hər iki isim الـ almalıdır.", ["هَذَا", "ذَلِكَ", "سُوقٌ", "مَسْجِدٌ", "الـ"], "Bu bazar böyükdür, o məscid isə kiçikdir.", "Bu bazar böyükdür, o məscid isə kiçikdir"),
    C("أَيْنَ الْمَلِكُ؟ هُوَ ___ ذَلِكَ الْبَيْتِ.", ["أَمَامَ", "خَلْفَ", "تَحْتَ"], 0, "Cavab «önündə» olmalıdır: أَمَامَ. Sonrakı isim məcrurdur.", ["أَيْنَ", "مَلِكٌ", "هُوَ", "أَمَامَ", "بَيْتٌ"], "Hökmdar haradadır? O, o evin önündədir.", "Hökmdar evin önündədir"),
    C("تِلْكَ الْقَرْيَةُ ___ وَهَذَا الْبَلَدُ ___.", ["قَدِيمَةٌ ... جَدِيدٌ", "قَدِيمٌ ... جَدِيدَةٌ", "قَدِيمَةٌ ... جَدِيدَةٌ"], 0, "قَرْيَةٌ qadın — قَدِيمَةٌ; بَلَدٌ kişi — جَدِيدٌ.", ["تِلْكَ", "هَذَا", "قَرْيَةٌ", "بَلَدٌ", "قَدِيمٌ", "جَدِيدٌ", "ة"], "O kənd köhnədir, bu ölkə isə yenidir."),
    E("هَذَا مِفْتَاحُ بَابِ ___", ["الْمَسْجِدِ", "الْمَسْجِدُ", "الْمَسْجِدَ"], 0, "İzafət zəncirində sonuncu isim məcrur olur.", ["مِفْتَاحٌ", "بَابٌ", "مَسْجِدٌ", "ـِ"], "Bu, məscidin qapısının açarıdır."),
    E("تِلْكَ النَّاقَةُ أَمَامَ بَابِ ___", ["الْقَرْيَةِ", "الْقَرْيَةُ", "الْقَرْيَةَ"], 0, "أَمَامَ zərfindən sonra gələn isimlər məcrur olur.", ["نَاقَةٌ", "أَمَامَ", "بَابٌ", "قَرْيَةٌ", "ـِ"], "O dişi dəvə kəndin qapısının önündədir."),
    E("ذَلِكَ الْمَلِكُ فِي بَيْتِ ___", ["الرَّجُلِ", "الرَّجُلُ", "الرَّجُلَ"], 0, "فِي-dən sonra بَيْتِ, onun müzafün ileyhi الرَّجُلِ də məcrurdur.", ["مَلِكٌ", "فِي", "بَيْتٌ", "رَجُلٌ", "ـِ"], "O hökmdar kişinin evindədir."),
    L("أَيْنَ ذَلِكَ الْبَلَدُ؟ هُوَ خَلْفَ الْجَبَلِ.", ["Bu ölkə haradadır? O, dağın arxasındadır.", "Bu ölkə haradadır? O, dağın önündədir.", "O ölkə haradadır? O, dağın arxasındadır."], 2, "ذَلِكَ — o (uzaq), خَلْفَ — arxasında.", ["أَيْنَ", "ذَلِكَ", "بَلَدٌ", "خَلْفَ", "جَبَلٌ"]),
    L("هَذَا الْمِفْتَاحُ لِلْمَلِكِ وَذَلِكَ الْبَابُ لِلرَّجُلِ.", ["Bu açar hökmdarındır, o qapı isə kişinindir.", "Bu açar kişinindir, o qapı isə hökmdarındır.", "Bu açar hökmdarındır, o qapı isə qızındır."], 0, "لِلْمَلِكِ — hökmdarındır, لِلرَّجُلِ — kişinindir.", ["هَذَا", "ذَلِكَ", "مِفْتَاحٌ", "مَلِكٌ", "بَابٌ", "رَجُلٌ", "لِـ"]),
    L("تِلْكَ الشَّجَرَةُ أَمَامَ الْبَيْتِ وَالْحِمَارُ خَلْفَ الْبَيْتِ.", ["O ağac evin önündədir, eşşək isə evin arxasındadır.", "O ağac evin arxasındadır, eşşək isə evin önündədir.", "O ağac evin önündədir, eşşək isə evin içindədir."], 0, "أَمَامَ — önündə, خَلْفَ — arxasında.", ["تِلْكَ", "شَجَرَةٌ", "أَمَامَ", "بَيْتٌ", "حِمَارٌ", "خَلْفَ"]),
    O("Bu ölkə böyükdür, o şəhər isə yaxındır.", ["هَذَا", "الْبَلَدُ", "كَبِيرٌ", "وَتِلْكَ", "الْمَدِينَةُ", "قَرِيبَةٌ", "وَذَلِكَ"], "هَذَا الْبَلَدُ كَبِيرٌ وَتِلْكَ الْمَدِينَةُ قَرِيبَةٌ", "بَلَدٌ kişi — هَذَا, كَبِيرٌ; مَدِينَةٌ qadın — تِلْكَ, قَرِيبَةٌ.", ["هَذَا", "تِلْكَ", "بَلَدٌ", "مَدِينَةٌ", "كَبِيرٌ", "قَرِيبٌ"]),
    O("Bu ağac o evin qapısının arxasındadır.", ["هَذِهِ", "الشَّجَرَةُ", "خَلْفَ", "بَابِ", "ذَلِكَ", "الْبَيْتِ", "أَمَامَ"], "هَذِهِ الشَّجَرَةُ خَلْفَ بَابِ ذَلِكَ الْبَيْتِ", "شَجَرَةٌ qadın — هَذِهِ; بَيْتٌ kişi — ذَلِكَ; خَلْفَ-dən sonra məcrur.", ["هَذِهِ", "ذَلِكَ", "شَجَرَةٌ", "خَلْفَ", "بَابٌ", "بَيْتٌ"]),
    O("Mal hökmdarın evinin önündədir.", ["الْمَالُ", "أَمَامَ", "بَيْتِ", "الْمَلِكِ", "خَلْفَ", "الْمَلِكُ"], "الْمَالُ أَمَامَ بَيْتِ الْمَلِكِ", "أَمَامَ-dan sonra بَيْتِ və onun müzafün ileyhi الْمَلِكِ məcrurdur.", ["مَالٌ", "أَمَامَ", "بَيْتٌ", "مَلِكٌ"]),
    M({"دُنْيَا": "dünya", "هُدًى": "hidayət, doğru yol", "حَدِيثٌ": "söz, xəbər, hədis", "مَالٌ": "mal, sərvət"}),
    P("Düzgün cümləni seç", "Bu ev böyükdür.", ["هَذَا الْبَيْتُ كَبِيرٌ", "هَذَا بَيْتٌ", "هَذَا بَيْتٌ كَبِيرٌ"], 0, "الـ-li isim + xəbər: هَذَا الْبَيْتُ كَبِيرٌ = «bu ev böyükdür».", ["هَذَا", "بَيْتٌ", "كَبِيرٌ", "الـ"]),
]
lessons["8"] = (l8_4, l8_5)

out = {"lessons": {}, "tr": {}}
for n, (a, b) in lessons.items():
    for lst, base, key in ((a, 46, "level4"), (b, 61, "level5")):
        res = []
        for i, e in enumerate(lst):
            d = {"id": f"q{n}_{base + i:02d}"}
            d.update(e)
            res.append(d)
        out.setdefault("lessons", {}).setdefault(n, {})[key] = res

out["tr"] = {
    "q6_01": "Bu qızdır.", "q6_02": "Bu əldir.", "q6_04": "Bu kitab kimindir? O, oğlanındır.",
    "q6_07": "Bu qələm oğlanındır.", "q6_08": "Bu gözdür, bu isə oddur.", "q6_10": "Bu böyük bağçadır.",
    "q6_13": "Bu bağçadır.", "q6_16": "Bu günəşdir.", "q6_17": "Bu bacıdır.", "q6_18": "Bu yeni qapıdır.",
    "q6_19": "Bu kimindir? O, ananındır.", "q6_20": "Bu bacının əlidir.", "q6_21": "Bu evdəki oddur.",
    "q6_22": "Bu qızdır.", "q6_31": "Bacı haradadır? O, evdədir.",
    "q6_32": "Bu kişinin evidir, bu isə kişinin əlidir.", "q6_33": "Bu nədir? Bu gözdür.",
    "q6_34": "Bu kitab kimindir? O, oğlanın anasınındır.", "q6_35": "Bu, daşın altındakı oddur.",
    "q6_36": "Bu, kişinin oğlunun qələmidir.", "q6_37": "Bu anadır.",
    "q7_01": "O ağacdır.", "q7_02": "Bu kənddir, o isə şəhərdir.", "q7_05": "O, kişinin qızıdır, o isə kişinin oğludur.",
    "q7_08": "O dişi dəvədir.", "q7_09": "O yeni saatdır.", "q7_12": "O kimdir? O, oğlanın bacısıdır.",
    "q7_13": "Gəmi dənizdədir.", "q7_16": "O böyük gəmidir.", "q7_17": "Bu çaydır, o isə ağacdır.",
    "q7_18": "O kiçik daşdır.", "q7_19": "O kimdir? O, oğlanın bacısıdır.", "q7_20": "O, ağacın altındakı dişi dəvədir.",
    "q7_21": "O, Allahın ayəsidir.", "q7_22": "Bu kənddir, o isə şəhərdir.",
    "q7_31": "O evdir, o isə şəhərdir.", "q7_32": "O nədir? O ağacdır.", "q7_33": "Gəmi haradadır? O, dənizdədir.",
    "q7_34": "O daşdır, o isə ağacdır.", "q7_35": "O, kişinin dişi dəvəsidir.", "q7_36": "O böyük gəmidir.",
    "q7_37": "Ağac yerin üstündədir.",
    "q8_01": "Bu ev böyükdür.", "q8_02": "O ölkə yaxındır.", "q8_04": "Ağac evin önündədir.",
    "q8_07": "Bazar məscidin arxasındadır.", "q8_08": "Kitab dünyada hidayətdir.", "q8_11": "O şəhər böyükdür.",
    "q8_13": "Bu mal hökmdarındır.", "q8_16": "Bu daş kiçikdir.", "q8_17": "Bu qələmdir.", "q8_18": "O ağac böyükdür.",
    "q8_19": "Bu qız kiçikdir.", "q8_20": "Kitab qapının önündədir.", "q8_21": "Eşşək evin arxasındadır.",
    "q8_22": "O hökmdar şəhərdədir.", "q8_31": "O şəhər böyükdür, o ölkə isə yaxındır.",
    "q8_32": "Bu ev kimindir? O, hökmdarındır.", "q8_33": "O ölkə köhnədir.", "q8_34": "Bu kənd yenidir.",
    "q8_35": "Hökmdar evin önündədir.", "q8_36": "Qapı kişinin evinin arxasındadır.", "q8_37": "O xəbər köhnədir.",
}
# choice/ending tr-lər sualların öz tr sahəsindən də gəlir (yeni suallarda saxlanılır)
json.dump(out, open(D + "out_unit3.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)
