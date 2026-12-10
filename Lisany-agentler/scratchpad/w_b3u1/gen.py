import json
D='/Users/macbook/Desktop/Lisany-agentler/scratchpad/l45/'

def C(label,p,opts,a,tr,hint,focus,kind='choice'):
    d={'kind':kind}
    if label: d['label']=label
    d.update(promptAr=p,options=opts,answer=a,hint=hint,focus=focus,tr=tr)
    return d
def E(p,opts,a,tr,hint,focus): return C(None,p,opts,a,tr,hint,focus,'ending')
def L(p,opts,a,hint,focus): return {'kind':'listen','promptAr':p,'options':opts,'answer':a,'hint':hint,'focus':focus}
def O(az,toks,ans,hint,focus): return {'kind':'order','promptAz':az,'options':toks,'orderAnswer':ans,'hint':hint,'focus':focus}
def M(pairs): return {'kind':'match','pairs':pairs}
def P(label,p,opts,a,hint,focus,ar=False):
    d={'kind':'pick'}
    if label: d['label']=label
    d['promptAr' if ar else 'promptAz']=p
    d.update(options=opts,answer=a,hint=hint,focus=focus); return d

L={}  # placeholder to avoid shadowing confusion
def Li(*a): 
    return {'kind':'listen','promptAr':a[0],'options':a[1],'answer':a[2],'hint':a[3],'focus':a[4]}

# ---------------- Lesson 55 ----------------
l55_4=[
C('Manqus ismin fail halı','ذَهَبَ ___ إِلَى السُّوقِ مَعَ الْفَتَى.',['الْقَاضِي','الْقَاضِيَ'],0,'Qazi gənclə birlikdə bazara getdi.','Fail mərfudur; الْقَاضِي-də dammə ي üzərində təqdirəndir və yazılmır. Fəthəli الْقَاضِيَ yalnız nəsb halında yazılır.',['ذَهَبَ','قَاضٍ','فَتًى','سُوقٌ']),
C('Maqsur isim','أَعْطَى الرَّجُلُ ___ كِتَابًا جَدِيدًا.',['الْفَتَى','الْفَتَا','الْفَتِي'],0,'Kişi gəncə yeni bir kitab verdi.','Maqsur isim hər halda əliflə (ـَى) bitir: الْفَتَى. Cərr halı da yalnız təqdirən olur, ona görə sonluq dəyişmir.',['أَعْطَى','فَتًى','كِتَابٌ','جَدِيدٌ']),
C('إِنَّ + manqus isim','إِنَّ ___ فِي الْمَسْجِدِ صَادِقٌ.',['الدَّاعِيَ','الدَّاعِي'],0,'Həqiqətən, məsciddəki dəvətçi doğru danışandır.','إِنَّ-in ismi mənsubdur. Manqus ismin nəsbində fəthə açıq görünür: الدَّاعِيَ.',['إِنَّ','دَاعٍ','مَسْجِدٌ','صَادِقٌ']),
E('وَجَدْتُ ___ عَلَى بَابِ الْبَيْتِ.',['قَاضِيًا','قَاضٍ','قَاضِيٌ'],0,'Evin qapısında bir qazi tapdım.','Məful mənsubdur. Qeyri-müəyyən manqus nəsbdə ي saxlayır və tənvinli fəthə alır: قَاضِيًا (قَاضٍ yalnız rəf/cərrdədir).',['وَجَدَ','قَاضٍ','بَابٌ','بَيْتٌ']),
E('نَظَرْتُ إِلَى ___ الْكَبِيرَةِ.',['الْعَصَا','الْعَصِي','الْعَصُو'],0,'Böyük əsaya baxdım.','الْعَصَا maqsur isimdir və hər halda əliflə yazılır; cərr əlaməti (إِلَى-dən sonra) görünməz, təqdirən olur.',['نَظَرَ','عَصًا','كَبِيرٌ']),
E('ذَكَرَ الْقُرْآنُ ___ وَمَرْيَمَ.',['عِيسَى','عِيسِي','عِيسًا'],0,'Quran İsanı və Məryəmi yad etmişdir.','عِيسَى maqsur xüsusi addır: sonu hər halda ـَى qalır (nəsbdə də), tənvin almır.',['ذَكَرَ','عِيسَى','مَرْيَمُ','قُرْآنٌ']),
Li('قَالَ الْقَاضِي كَلِمَةَ الْحَقِّ فِي الْمَسْجِدِ.',['Qazi məsciddə haqq sözünü dedi.','Qazi məsciddə haqq sözünü eşitdi.','Dəvətçi məsciddə haqq sözünü dedi.'],0,'قَالَ «dedi» deməkdir, الْقَاضِي fail (qazi) olduğundan cümlənin subyekti qazidir.',['قَالَ','قَاضٍ','كَلِمَةٌ','حَقٌّ']),
Li('سَأَلَ الْفَتَى الْقَاضِيَ عَنْ كِتَابِي الْقَدِيمِ.',['Gənc qazidən mənim köhnə kitabım barədə soruşdu.','Qazi gəncdən mənim köhnə kitabım barədə soruşdu.','Gənc qazidən sənin yeni kitabın barədə soruşdu.'],0,'الْقَاضِيَ fəthəlidir, yəni məfuldur (soruşulan); deməli fail gəncdir. كِتَابِي «mənim kitabım», الْقَدِيمِ «köhnə» deməkdir.',['سَأَلَ','فَتًى','قَاضٍ','كِتَابٌ','قَدِيمٌ']),
Li('هَذَا الرَّجُلُ دَاعٍ إِلَى الْخَيْرِ وَالْحِكْمَةِ.',['Bu kişi xeyirə və hikmətə çağıran bir dəvətçidir.','Bu kişi xeyir və hikmət sahibi bir qazidir.','Bu kişi xeyirdən və hikmətdən uzaqdır.'],0,'دَاعٍ «çağıran, dəvətçi» deməkdir; إِلَى الْخَيْرِ «xeyrə» çağırışın istiqamətidir.',['دَاعٍ','خَيْرٌ','حِكْمَةٌ']),
O('Mən məsciddə dəvətçini dinlədim.',['سَمِعْتُ','الدَّاعِيَ','فِي','الْمَسْجِدِ','الدَّاعِي'],'سَمِعْتُ الدَّاعِيَ فِي الْمَسْجِدِ','Məful mənsubdur: الدَّاعِيَ. Manqus ismin nəsbi fəthə ilə açıq yazılır, الدَّاعِي isə rəf/cərr formasıdır.',['سَمِعَ','دَاعٍ','مَسْجِدٌ']),
O('Mən məsciddə qazinin kitabını oxudum.',['قَرَأْتُ','كِتَابَ','الْقَاضِي','فِي','الْمَسْجِدِ','الْقَاضِيَ'],'قَرَأْتُ كِتَابَ الْقَاضِي فِي الْمَسْجِدِ','Müzafun ileyh (qazi) cərr halındadır, manqus ismdə bu təqdirən olur: الْقَاضِي. الْقَاضِيَ isə nəsb formasıdır.',['قَرَأَ','كِتَابٌ','قَاضٍ']),
M({'مُصْطَفًى':'seçilmiş','عِيسَى':'İsa (peyğəmbər)','فَتًى':'gənc, igid','قَاضٍ':'qazi, hakim'}),
P('Təqdiri i\'rab','ذَهَبْتُ إِلَى الْفَتَى.',['الْفَتَى: مَجْرُورٌ بِكَسْرَةٍ مُقَدَّرَةٍ','الْفَتَى: مَجْرُورٌ بِكَسْرَةٍ ظَاهِرَةٍ','الْفَتَى: مَنْصُوبٌ بِفَتْحَةٍ ظَاهِرَةٍ'],0,'إِلَى cərr hərfidir, amma əlifdən əvvəl hərəkə qəbul etmək olmur; cərr əlaməti təqdirən olur (مُقَدَّرَةٌ).',['فَتًى','إِلَى','ذَهَبَ'],True),
P('Açıq fəthə','Hansı söz nəsb halında açıq fəthə alır?',['الْقَاضِيَ','الْفَتَى','الْعَصَا'],0,'Maqsur isimlərdə (الْفَتَى، الْعَصَا) fəthə təqdirəndir; yalnız manqus isimdə nəsbdə fəthə görünür: الْقَاضِيَ.',['قَاضٍ','فَتًى','عَصًا']),
P('Qeyri-müəyyən manqus','«Bu yol göstərən bir kişidir.» cümləsində «yol göstərən» hansı formadadır?',['هَادٍ','هَادِيٌ','هَادِيًا'],0,'Qeyri-müəyyən manqus ismin rəf və cərrində ي düşür, tənvin kəsrə ilə yazılır: هَادٍ.',['هَادٍ','رَجُلٌ','هَذَا']),
]
l55_5=[
C('İki boşluq: məful + məcrur','سَمِعْتُ ___ وَسَأَلْتُ ___ عَنِ الْكِتَابِ.',['الْقَاضِيَ ... الْفَتَى','الْقَاضِي ... الْفَتَى','الْقَاضِيَ ... الْفَتِي'],0,'Qazini dinlədim və gəncdən kitab haqqında soruşdum.','سَمِعْتُ-un məfulu mənsubdur: الْقَاضِيَ (açıq fəthə). الْفَتَى isə hər halda əliflə yazılır, الْفَتِي yazılışı yoxdur.',['سَمِعَ','سَأَلَ','قَاضٍ','فَتًى','عَنْ']),
C('كَانَ + qeyri-müəyyən manqus','كَانَ ذَلِكَ الْفَتَى ___ لِلنَّاسِ.',['هَادِيًا','هَادٍ','هَادِيٌ'],0,'O gənc insanlar üçün yol göstərən idi.','كَانَ-in xəbəri mənsubdur. Qeyri-müəyyən manqus nəsbdə ي-ni saxlayır: هَادِيًا (هَادٍ rəf/cərr formasıdır).',['كَانَ','هَادٍ','فَتًى','نَاسٌ']),
C('Müzaf iləl-ya və xəbər','كِتَابِي ___ وَكِتَابُ الْقَاضِي قَدِيمٌ.',['جَدِيدٌ','جَدِيدًا','جَدِيدِ'],0,'Mənim kitabım yenidir, qazinin kitabı isə köhnədir.','كِتَابِي-də dammə təqdirəndir; kitab mübtədadır, ona görə xəbər də mərfudur: جَدِيدٌ.',['كِتَابٌ','جَدِيدٌ','قَدِيمٌ','قَاضٍ']),
E('لَنْ أَسْأَلَ ___ عَنْ هَذَا.',['الْقَاضِيَ','الْقَاضِي','الْقَاضِيُ'],0,'Bu barədə qazidən soruşmayacağam.','سَأَلَ felinin məfulu mənsubdur; manqus ismdə nəsb fəthəsi açıq görünür: الْقَاضِيَ.',['لَنْ','سَأَلَ','قَاضٍ','عَنْ']),
E('إِنَّ فِي الْمَدِينَةِ ___ صَادِقًا.',['قَاضِيًا','قَاضٍ','قَاضِيٌ'],0,'Həqiqətən, şəhərdə doğru danışan bir qazi var.','Xəbər (فِي الْمَدِينَةِ) öndə gəldikdə إِنَّ-in ismi arxada və mənsub olur: قَاضِيًا — manqus qeyri-müəyyən isim nəsbdə ي saxlayır.',['إِنَّ','مَدِينَةٌ','قَاضٍ','صَادِقٌ']),
E('ذَهَبْتُ مَعَ ___ إِلَى الْقَرْيَةِ.',['دَاعٍ','دَاعِيًا','دَاعِيٌ'],0,'Bir dəvətçi ilə kəndə getdim.','مَعَ-dən sonra isim məcrurdur; qeyri-müəyyən manqus cərrdə ي-ni itirir: دَاعٍ.',['ذَهَبَ','مَعَ','دَاعٍ','قَرْيَةٌ']),
Li('كَانَ الْقَاضِي صَادِقًا وَكَانَ الدَّاعِي كَاذِبًا.',['Qazi doğru danışan, dəvətçi isə yalançı idi.','Qazi yalançı, dəvətçi isə doğru danışan idi.','Qazi doğru danışandır, dəvətçi isə yalançıdır.'],0,'كَانَ keçmiş zamandır («idi»); صَادِقًا qazi, كَاذِبًا isə dəvətçi haqqındadır.',['كَانَ','قَاضٍ','دَاعٍ','صَادِقٌ','كَاذِبٌ']),
Li('سَوْفَ يَذْهَبُ الْفَتَى إِلَى الْقَاضِي بَعْدَ صَلَاةِ الْفَجْرِ.',['Gənc sübh namazından sonra qazinin yanına gedəcək.','Gənc sübh namazından əvvəl qazinin yanına getdi.','Qazi sübh namazından sonra gəncin yanına gedəcək.'],0,'سَوْفَ gələcək zaman bildirir, بَعْدَ «sonra» deməkdir; إِلَى الْقَاضِي qazinin gedilən yer olduğunu göstərir.',['سَوْفَ','ذَهَبَ','بَعْدَ','صَلَاةٌ','فَجْرٌ']),
Li('كِتَابِي عِنْدَ الْقَاضِي وَقَلَمِي عِنْدَ الْفَتَى.',['Kitabım qazinin yanındadır, qələmim isə gəncin yanındadır.','Kitabım gəncin yanındadır, qələmim isə qazinin yanındadır.','Kitabın qazinin yanındadır, qələmin isə gəncin yanındadır.'],0,'ـِي sonluğu «mənim» deməkdir: كِتَابِي «kitabım», قَلَمِي «qələmim»; كِتَاب qazinin, قَلَم gəncin yanındadır.',['كِتَابٌ','قَلَمٌ','عِنْدَ','قَاضٍ','فَتًى']),
O('Gənc qazinin kitabını oxuyurdu.',['كَانَ','الْفَتَى','يَقْرَأُ','كِتَابَ','الْقَاضِي','الْقَاضِيَ'],'كَانَ الْفَتَى يَقْرَأُ كِتَابَ الْقَاضِي','Müzaf ileyh həmişə məcrurdur: كِتَابَ الْقَاضِي (qazi-də kəsrə təqdirəndir). الْقَاضِيَ yazmaq səhvdir.',['كَانَ','قَرَأَ','فَتًى','قَاضٍ']),
O('Gənc qazinin yanına getmədi.',['لَمْ','يَذْهَبِ','الْفَتَى','إِلَى','الْقَاضِي','الْقَاضِيَ'],'لَمْ يَذْهَبِ الْفَتَى إِلَى الْقَاضِي','لَمْ-dən sonra fel məczum olur (يَذْهَبِ), إِلَى-dən sonra isə məcrur: الْقَاضِي (الْقَاضِيَ yanlışdır).',['لَمْ','ذَهَبَ','فَتًى','قَاضٍ']),
M({'فَتًى':'gənc, igid','قَاضٍ':'qazi, hakim','هُدًى':'hidayət, doğru yol','مُوسَى':'Musa (peyğəmbər)'}),
P('Məful i\'rabı','سَأَلْتُ الْقَاضِيَ.',['الْقَاضِيَ: مَنْصُوبٌ بِفَتْحَةٍ ظَاهِرَةٍ','الْقَاضِيَ: مَجْرُورٌ بِكَسْرَةٍ مُقَدَّرَةٍ','الْقَاضِيَ: مَرْفُوعٌ بِضَمَّةٍ مُقَدَّرَةٍ'],0,'سَأَلْتُ-un məfulu nəsbdədir; manqus ismdə fəthə təqdirən deyil, açıq görünür: الْقَاضِيَ.',['سَأَلَ','قَاضٍ'],True),
P('Maqsur isim düzgün yazılışı','Hansı cümlədə maqsur isim düzgün yazılıb?',['ذَهَبَ الْفَتِي إِلَى السُّوقِ.','ذَهَبَ الْفَتَى إِلَى السُّوقِ.','ذَهَبَ الْفَتَيُ إِلَى السُّوقِ.'],1,'Maqsur isim fail olduqda da əlif saxlayır: الْفَتَى; ـِي və ـَيُ yazılışları yanlışdır.',['فَتًى','ذَهَبَ','سُوقٌ']),
P('İ\'rab qaydalarını birləşdir','Hansı cümlədə «قَاضٍ» düzgün hallanıb?',['كَانَ هَذَا الرَّجُلُ قَاضٍ.','إِنَّ هَذَا الرَّجُلَ قَاضِيًا.','لَيْسَ هَذَا الرَّجُلُ قَاضِيًا.'],2,'لَيْسَ-in xəbəri mənsubdur: قَاضِيًا. كَانَ-də xəbər də mənsub olmalıdır (قَاضِيًا), إِنَّ-in xəbəri isə mərfudur (قَاضٍ).',['قَاضٍ','كَانَ','لَيْسَ','إِنَّ']),
]
# ---------------- Lesson 56 ----------------
l56_4=[
C('Hal vavı','قَامَ الْفَتَى ___ يَذْكُرُ اللَّهَ.',['وَهُوَ','وَهُمْ','وَهِيَ'],0,'Gənc Allahı zikr edərək ayağa qalxdı.','Hal cümləsindəki əvəzlik hal sahibinə uyğun olur: الْفَتَى tək kişidir, ona görə وَهُوَ.',['قَامَ','فَتًى','يَذْكُرُ','هُوَ']),
C('Zaid مِنْ','مَا أَخَذَ الْوَلَدُ ___ فَاكِهَةٍ.',['مِنْ','عَنْ','فِي'],0,'Oğlan heç bir meyvə götürmədi.','İnkardan sonra nəkirədən əvvəl təkid üçün zaid مِنْ gəlir: مَا أَخَذَ مِنْ فَاكِهَةٍ.',['مَا','أَخَذَ','وَلَدٌ','فَاكِهَةٌ','مِنْ']),
C('لَدَى + əvəzlik','الْبِنْتُ عِنْدَهَا قَلَمٌ وَ___ كِتَابٌ جَدِيدٌ.',['لَدَيْهَا','لَدَاهَا','لَدَيْهُ'],0,'Qızın yanında qələm var və onda yeni bir kitab da var.','لَدَى əvəzliyə qoşulanda əlif ي olur: لَدَيْهَا. «Qız» qadın olduğu üçün əvəzlik ـهَا-dır.',['لَدَى','بِنْتٌ','قَلَمٌ','كِتَابٌ','جَدِيدٌ']),
E('أَكَلْنَا مِنْ ___ كَثِيرَةٍ.',['فَوَاكِهَ','فَوَاكِهٍ','فَوَاكِهِ'],0,'Çoxlu meyvələrdən yedik.','فَوَاكِهُ qeyri-münsərifdir (مَفَاعِلُ vəzni): cərr halında kəsrə və tənvin almır, fəthə ilə yazılır: فَوَاكِهَ.',['أَكَلَ','فَاكِهَةٌ','مِنْ','كَثِيرٌ']),
E('قَالَ الْمُؤْمِنُ: ___',['آمِينَ','آمِينُ','آمِينًا'],0,'Mömin «Amin» dedi.','آمِينَ məbni feli isimdir, sonu dəyişmir və fəthə ilə qalır.',['قَالَ','مُؤْمِنٌ','آمِينَ']),
E('هَلْ جَاءَ مِنْ ___ إِلَى الْمَسْجِدِ؟',['أَحَدٍ','أَحَدًا','أَحَدٌ'],0,'Məscidə heç kəs gəldimi?','Sual cümləsində zaid مِنْ təkid üçün gəlir, ondan sonra isim məcrur olur: أَحَدٍ.',['جَاءَ','مِنْ','أَحَدٌ','مَسْجِدٌ']),
Li('عَلَيْكَ بِالْعِلْمِ وَالْحِكْمَةِ.',['Elmə və hikmətə yapış.','Elmdən və hikmətdən uzaq dur.','Mən elmə və hikmətə yapışdım.'],0,'عَلَيْكَ بِ... mənqul feli isimdir, əmr mənası verir: «...-ə yapış».',['عِلْمٌ','حِكْمَةٌ','عَلَى']),
Li('شَتَّانَ بَيْنَ الصَّادِقِ وَالْكَاذِبِ.',['Doğru danışanla yalançı arasında nə böyük fərq var!','Doğru danışan yalançıdan daha yaxşı bilir.','Doğru danışan və yalançı eyni adamdır.'],0,'شَتَّانَ fərqin böyüklüyünü bildirən feli isimdir; بَيْنَ iki tərəfi bağlayır.',['شَتَّانَ','صَادِقٌ','كَاذِبٌ']),
Li('خَرَجَ الْفَتَى مِنَ الْبَيْتِ وَقَدْ أَخَذَ الْقَلَمَ.',['Gənc qələmi götürmüş halda evdən çıxdı.','Gənc evdən çıxandan sonra qələmi götürəcək.','Gənc qələmi qoyub evə girdi.'],0,'وَقَدْ + mazi fel hal cümləsidir: çıxarkən qələm artıq götürülmüşdü.',['خَرَجَ','قَدْ','أَخَذَ','قَلَمٌ']),
O('Mömin Allahı zikr edərək məscidə girdi.',['دَخَلَ','الْمُؤْمِنُ','الْمَسْجِدَ','وَهُوَ','يَذْكُرُ','اللَّهَ','وَهِيَ'],'دَخَلَ الْمُؤْمِنُ الْمَسْجِدَ وَهُوَ يَذْكُرُ اللَّهَ','Hal vavı + əvəzlik hal sahibinə uyğundur: الْمُؤْمِنُ kişidir, ona görə وَهُوَ (وَهِيَ yanlışdır).',['دَخَلَ','مُؤْمِنٌ','يَذْكُرُ','هُوَ']),
O('Onun yanında çoxlu çıraqlar var.',['لَدَيْهِ','قَنَادِيلُ','كَثِيرَةٌ','لَدَاهُ'],'لَدَيْهِ قَنَادِيلُ كَثِيرَةٌ','لَدَى əvəzliyə qoşulanda لَدَيْهِ olur (لَدَاهُ yanlışdır). قَنَادِيلُ qeyri-münsərif cəmdir və qeyri-müəyyən mübtəda kimi mərfudur.',['لَدَى','قِنْدِيلٌ','كَثِيرٌ']),
M({'فَاكِهَةٌ':'meyvə','قِنْدِيلٌ':'çıraq, fənər','أَحَدٌ':'bir kəs, kimsə','لَدَى':'yanında, qatında'}),
P('Hal vavı seçimi','Hansı cümlədə hal vavı düzgündür?',['جَاءَ الْفَتَى وَهُوَ يَقْرَأُ.','جَاءَ الْفَتَى وَهِيَ يَقْرَأُ.','جَاءَ الْفَتَى وَهُمْ يَقْرَأُ.'],0,'Hal cümləsindəki əvəzlik hal sahibinə uyğun olmalıdır: الْفَتَى → وَهُوَ يَقْرَأُ.',['جَاءَ','فَتًى','يَقْرَأُ','هُوَ']),
P('Feli ismin mənası','«Nə uzaqdır!» mənasını verən feli isim hansıdır?',['هَيْهَاتَ','آمِينَ','أُفٍّ'],0,'هَيْهَاتَ uzaqlıq və mümkünsüzlük bildirir; آمِينَ «qəbul et», أُفٍّ isə bezginlik bildirir.',['هَيْهَاتَ','آمِينَ','أُفٍّ']),
P('لَدَى + əvəzlik','«Onların yanında» ərəbcə necə yazılır?',['لَدَيْهِمْ','لَدَاهُمْ','لَدَاهِمْ'],0,'لَدَى əvəzliyə qoşulanda əlif ي olur: لَدَيْهِمْ (هُمْ → ـهِمْ ي-dən sonra).',['لَدَى','هُمْ']),
]
l56_5=[
C('İki boşluq: hal vavı','___ الْمُؤْمِنُ الْمَسْجِدَ ___ يَذْكُرُ رَبَّهُ.',['دَخَلَ ... وَهُوَ','دَخَلْتُ ... وَهُوَ','دَخَلَ ... وَهِيَ'],0,'Mömin Rəbbini zikr edərək məscidə girdi.','Fel əvvəl «mömin»ə uyğun üçüncü şəxs kişidir: دَخَلَ; hal vavından sonra da həmin şəxsə uyğun وَهُوَ gəlir.',['دَخَلَ','مُؤْمِنٌ','رَبٌّ','هُوَ']),
C('شَتَّانَ + بَيْنَ','شَتَّانَ ___ الْعَبْدِ الشَّاكِرِ وَالْعَبْدِ الْكَافِرِ.',['بَيْنَ','عَلَى','عَنْ'],0,'Şükür edən bəndə ilə kafir bəndə arasında nə böyük fərq var!','شَتَّانَ iki tərəf arasında fərqi bildirir və بَيْنَ ilə işlənir; tərəflər بَيْنَ-dən sonra məcrur olur.',['شَتَّانَ','عَبْدٌ','شَاكِرٌ','كَافِرٌ']),
C('İki boşluq: qeyri-münsərif','عِنْدَ الرَّجُلِ ___ كَثِيرَةٌ وَلَدَيْهِ ___ جَمِيلَةٌ.',['فَوَاكِهُ ... قَنَادِيلُ','فَوَاكِهٌ ... قَنَادِيلُ','فَوَاكِهُ ... قَنَادِيلٌ'],0,'Kişinin yanında çoxlu meyvələr, onun qatında isə gözəl çıraqlar var.','Hər iki söz مَفَاعِلُ/مَفَاعِيلُ vəznli qeyri-münsərif cəmdir: rəfdə tənvinsiz dammə alır (فَوَاكِهُ، قَنَادِيلُ).',['عِنْدَ','لَدَى','فَاكِهَةٌ','قِنْدِيلٌ','جَمِيلٌ']),
E('عَلَيْكَ بِ___ وَالْعِلْمِ.',['الْحِكْمَةِ','الْحِكْمَةَ','الْحِكْمَةُ'],0,'Hikmətə və elmə yapış!','بِ cərr hərfidir, ondan sonra isim məcrur olur: بِالْحِكْمَةِ.',['حِكْمَةٌ','عِلْمٌ']),
E('أَخَذَ الْوَلَدُ ___ جَمِيلَةً مِنَ السُّوقِ.',['قَنَادِيلَ','قَنَادِيلًا','قَنَادِيلُ'],0,'Oğlan bazardan gözəl çıraqlar götürdü.','Qeyri-münsərif cəm nəsbdə də tənvin almır, yalnız fəthə: قَنَادِيلَ (قَنَادِيلًا yanlışdır).',['أَخَذَ','قِنْدِيلٌ','جَمِيلٌ','سُوقٌ']),
E('كُتُبٌ كَثِيرَةٌ لَدَى ___',['الْقَاضِي','الْقَاضِيَ','الْقَاضِيُ'],0,'Qazinin yanında çoxlu kitablar var.','لَدَى zərfdir, ondan sonra isim məcrurdur; manqus isimdə kəsrə təqdirəndir: الْقَاضِي.',['لَدَى','كِتَابٌ','قَاضٍ','كَثِيرٌ']),
Li('اِصْبِرْ وَعَلَيْكَ بِالْحَقِّ وَلَا تَحْزَنْ.',['Səbr et, haqqa yapış və kədərlənmə.','Səbr et, haqqdan uzaq dur və kədərlən.','Səbr etdim, haqqa yapışdım və kədərlənmədim.'],0,'اِصْبِرْ əmrdir, عَلَيْكَ بِ... «yapış», لَا تَحْزَنْ isə qadağadır («kədərlənmə»).',['اِصْبِرْ','حَقٌّ','تَحْزَنْ']),
Li('رَحِمَ اللَّهُ مَنْ عَمِلَ صَالِحًا وَذَكَرَ رَبَّهُ.',['Allah yaxşı əməl edən və Rəbbini zikr edənə rəhmət etsin.','Allah yaxşı əməl edənə rəhm etmədi.','Yaxşı əməl edən Rəbbini zikr etdi.'],0,'Mazi fel Allaha aid olduqda dua mənası verir: رَحِمَ اللَّهُ «Allah rəhmət etsin».',['رَحِمَ','مَنْ','عَمِلَ','صَالِحٌ','ذَكَرَ']),
Li('مَا فِي الْمَسْجِدِ مِنْ أَحَدٍ وَلَدَيْنَا قَنَادِيلُ جَدِيدَةٌ.',['Məsciddə heç kəs yoxdur və bizdə yeni çıraqlar var.','Məsciddə bir kəs var və bizdə köhnə çıraqlar var.','Məsciddə heç kəs yox idi və onlarda yeni çıraqlar var.'],0,'مَا ... مِنْ أَحَدٍ «heç kəs yoxdur» deməkdir; لَدَيْنَا «bizim yanımızda» (نَا — biz).',['مَا','مِنْ','أَحَدٌ','لَدَى','قِنْدِيلٌ','جَدِيدٌ']),
O('Qız meyvə daşıyaraq otaqdan çıxdı.',['خَرَجَتِ','الْبِنْتُ','مِنَ','الْغُرْفَةِ','وَهِيَ','تَحْمِلُ','فَاكِهَةً','وَهُوَ'],'خَرَجَتِ الْبِنْتُ مِنَ الْغُرْفَةِ وَهِيَ تَحْمِلُ فَاكِهَةً','Hal sahibi qız olduğundan hal vavından sonra وَهِيَ gəlir; وَهُوَ kişi cinsinə aiddir.',['خَرَجَ','بِنْتٌ','غُرْفَةٌ','يَحْمِلُ','فَاكِهَةٌ']),
O('Qazinin yanında yeni bir çıraq var idi.',['كَانَ','لَدَى','الْقَاضِي','قِنْدِيلٌ','جَدِيدٌ','قِنْدِيلًا'],'كَانَ لَدَى الْقَاضِي قِنْدِيلٌ جَدِيدٌ','كَانَ-in ismi qeyri-müəyyən qalır və xəbər (لَدَى الْقَاضِي) öndə gəlir; ism mərfudur: قِنْدِيلٌ (قِنْدِيلًا yanlışdır).',['كَانَ','لَدَى','قَاضٍ','قِنْدِيلٌ','جَدِيدٌ']),
M({'آمِينَ':'qəbul et! (amin)','هَيْهَاتَ':'nə uzaqdır!','شَتَّانَ':'nə böyük fərq var!','أُفٍّ':'uf! (bezginlik)'}),
P('Atıf vavı yoxsa hal vavı','Hansı cümlədə vav hal vavı deyil, sadə atıf vavıdır?',['خَرَجَ الْفَتَى وَهُوَ يَقْرَأُ.','قَرَأَ الْفَتَى الْكِتَابَ وَالْقُرْآنَ.','جَاءَ الْعَالِمُ وَهُوَ يَحْمِلُ الْكِتَابَ.'],1,'İkinci cümlədə وَ iki məfulu (الْكِتَابَ والْقُرْآنَ) bağlayır; digərlərində وَهُوَ + fel hal cümləsi düzəldir.',['قَرَأَ','كِتَابٌ','قُرْآنٌ','يَحْمِلُ']),
P('Qeyri-münsərif cəm hallanması','Qeyri-müəyyən halda hansı cütlük (rəf / cərr) düzgündür?',['هَذِهِ قَنَادِيلُ / فِي قَنَادِيلَ','هَذِهِ قَنَادِيلُ / فِي قَنَادِيلِ','هَذِهِ قَنَادِيلٌ / فِي قَنَادِيلٍ'],0,'Qeyri-münsərif cəm tənvin almır və cərrdə kəsrə yerinə fəthə alır: قَنَادِيلُ / قَنَادِيلَ.',['قِنْدِيلٌ','فِي','هَذِهِ']),
P('Dua','Hansı ifadə dua (arzu) mənasındadır?',['رَحِمَهُ اللَّهُ','رَحِمَ الْوَلَدُ أَخَاهُ','لَمْ يَرْحَمِ الرَّجُلُ'],0,'Mazi fel Allahın adı ilə dua bildirir: رَحِمَهُ اللَّهُ «Allah ona rəhmət etsin». Digərləri adi xəbər cümləsidir.',['رَحِمَ','وَلَدٌ','أَخٌ','لَمْ']),
]
# ---------------- Lesson 57 ----------------
l57_4=[
C('Məchul mazi','___ الْقَلَمُ مِنَ الْغُرْفَةِ.',['أُخِذَ','أَخَذَ','يَأْخُذُ'],0,'Qələm otaqdan götürüldü.','الْقَلَمُ mərfudur, yəni naib faildir; deməli fel məchul olmalıdır: أُخِذَ (ilk hərf dammə, sondan əvvəlki kəsrə).',['أَخَذَ','قَلَمٌ','غُرْفَةٌ']),
C('Məchul fel + qadın naib fail','___ الْبِنْتُ عَنِ الْكِتَابِ.',['سُئِلَتِ','سُئِلَ','سَأَلَتِ'],0,'Qızdan kitab haqqında soruşuldu.','Naib fail real qadın olanda məchul fel də qadın olur: سُئِلَتِ. سَأَلَتِ isə məlum felidir və qızı soruşan edir.',['سَأَلَ','بِنْتٌ','كِتَابٌ','عَنْ']),
C('Qadın nisbi sifət','هَذِهِ بِنْتٌ ___ وَهَذَا وَلَدٌ مِصْرِيٌّ.',['مَكِّيَّةٌ','مَكِّيٌّ','مَكِّيَّةً'],0,'Bu məkkəli qızdır, bu isə misirli oğlandır.','Nisbi sifət qadın isimlə uyğunlaşır: مَكِّيَّةٌ. Xəbər mərfudur, ona görə nəsb tənvini (ـًا) yanlışdır.',['مَكَّةُ','مِصْرُ','بِنْتٌ','وَلَدٌ']),
E('كُتِبَ ___ الْجَدِيدُ فِي الْكِتَابِ.',['الدَّرْسُ','الدَّرْسَ','الدَّرْسِ'],0,'Yeni dərs kitabda yazıldı.','Məchul fel fail tələb etmir; məful naib fail olub mərfu olur: الدَّرْسُ.',['كُتِبَ','دَرْسٌ','جَدِيدٌ','كِتَابٌ']),
E('اِقْرَأْ إِمَّا الْقُرْآنَ وَإِمَّا ___',['الْحَدِيثَ','الْحَدِيثُ','الْحَدِيثِ'],0,'Ya Quranı, ya da hədisi oxu.','إِمَّا ... وَإِمَّا ilə bağlanan sözlər eyni halda olur: الْقُرْآنَ mənsubdur, deməli الْحَدِيثَ də mənsubdur.',['اِقْرَأْ','إِمَّا','قُرْآنٌ','حَدِيثٌ']),
E('أَكَلَ الْفَتَى ___ مِنَ التَّمْرِ.',['تَمْرَةً','تَمْرَةٌ','تَمْرَةٍ'],0,'Gənc xurmadan bir xurma yedi.','تَمْرٌ cins cəm ismidir, təki ة ilə düzəlir: تَمْرَةٌ. Məful olduğundan mənsubdur: تَمْرَةً.',['أَكَلَ','فَتًى','تَمْرٌ']),
Li('قُرِئَ الْقُرْآنُ وَكُتِبَ الدَّرْسُ فِي الْمَسْجِدِ.',['Məsciddə Quran oxundu və dərs yazıldı.','Məsciddə Quran yazıldı və dərs oxundu.','Məsciddə Quran oxunur və dərs yazılır.'],0,'Məchul mazi (قُرِئَ، كُتِبَ) keçmişi bildirir; قُرِئَ Qurana, كُتِبَ dərsə aiddir.',['قَرَأَ','كُتِبَ','قُرْآنٌ','دَرْسٌ','مَسْجِدٌ']),
Li('سُئِلَ الْقَاضِي عَنِ الْحَقِّ وَقَالَ كَلِمَةَ الْحَقِّ.',['Qazidən haqq barədə soruşuldu və o, haqq sözünü dedi.','Qazi haqq barədə soruşdu və haqq sözünü dedi.','Qazidən haqq barədə soruşulacaq və o, haqq sözünü deyəcək.'],0,'سُئِلَ məchul mazidir («soruşuldu»), قَالَ isə məlum mazi («dedi»).',['سُئِلَ','قَالَ','قَاضٍ','حَقٌّ','كَلِمَةٌ']),
Li('هَذِهِ بِنْتٌ مِصْرِيَّةٌ وَتِلْكَ بِنْتٌ عَرَبِيَّةٌ.',['Bu misirli qızdır, o isə ərəb qızdır.','Bu ərəb qızdır, o isə misirli qızdır.','Bu misirli oğlandır, o isə ərəb oğlandır.'],0,'مِصْرِيَّةٌ «misirli», عَرَبِيَّةٌ «ərəb» deməkdir; هَذِهِ yaxındakı, تِلْكَ uzaqdakı qızı göstərir.',['بِنْتٌ','مِصْرُ','عَرَبِيٌّ','هَذِهِ','تِلْكَ']),
O('Şəhərin bazarı sübh namazından sonra açıldı.',['فُتِحَ','سُوقُ','الْمَدِينَةِ','بَعْدَ','صَلَاةِ','الْفَجْرِ','سُوقَ'],'فُتِحَ سُوقُ الْمَدِينَةِ بَعْدَ صَلَاةِ الْفَجْرِ','Məchul fel + naib fail mərfu: فُتِحَ سُوقُ. سُوقَ (mənsub) yanlışdır, çünki naib fail mərfudur.',['فَتَحَ','سُوقٌ','مَدِينَةٌ','بَعْدَ','صَلَاةٌ','فَجْرٌ']),
O('Ya xurma, ya da meyvə yedim.',['أَكَلْتُ','إِمَّا','التَّمْرَ','وَإِمَّا','الْفَاكِهَةَ','التَّمْرُ'],'أَكَلْتُ إِمَّا التَّمْرَ وَإِمَّا الْفَاكِهَةَ','إِمَّا ... وَإِمَّا ilə bağlanan sözlər eyni halda olur; hər ikisi أَكَلْتُ-un məfuludur, mənsubdur: التَّمْرَ، الْفَاكِهَةَ.',['أَكَلَ','إِمَّا','تَمْرٌ','فَاكِهَةٌ']),
M({'كُتِبَ':'yazıldı, fərz edildi','خُلِقَ':'yaradıldı','غُلِبَ':'məğlub edildi','سُئِلَ':'soruşuldu'}),
P('Məlum → məchul','«فَتَحَ الْمُؤْمِنُ الْبَابَ» cümləsinin məchul forması hansıdır?',['فُتِحَ الْبَابُ.','فُتِحَ الْبَابَ.','فَتَحَ الْبَابُ.'],0,'Fail silinir, məful naib fail olur və mərfu edilir: فُتِحَ الْبَابُ.',['فَتَحَ','مُؤْمِنٌ','بَابٌ']),
P('Məchul muzari','«يَكْتُبُ» felinin məchul muzarisi hansıdır?',['يُكْتَبُ','يُكْتِبُ','يَكْتَبُ'],0,'Məchul muzaridə muzarilik hərfi dammə, sondan əvvəlki hərf fəthə alır: يُكْتَبُ (يُفْعَلُ).',['يَكْتُبُ']),
P('Cins cəm ismi','«شَجَرَةٌ» təkinin cins cəm ismi hansıdır?',['شَجَرٌ','شَجَرَاتٌ','شَجَرَانِ'],0,'Cins cəm ismi təkinin ة-sini atmaqla düzəlir: شَجَرَةٌ → شَجَرٌ (xurma: تَمْرَةٌ → تَمْرٌ kimi).',['شَجَرَةٌ','تَمْرٌ']),
]
l57_5=[
C('İki boşluq: إِمَّا','اُكْتُبْ ___ الدَّرْسَ ___ الْكَلِمَةَ.',['إِمَّا ... وَإِمَّا','إِمَّا ... إِمَّا','وَإِمَّا ... وَإِمَّا'],0,'Ya dərsi, ya da sözü yaz.','Quruluş həmişə إِمَّا ... وَإِمَّا-dır: birincidə vavsız, ikincidə vavla.',['اُكْتُبْ','إِمَّا','دَرْسٌ','كَلِمَةٌ']),
C('İki boşluq: məchul + cins','___ الْبِنْتُ عَنِ الْكِتَابِ وَ___ الْوَلَدُ عَنِ الدَّرْسِ.',['سُئِلَتِ ... سُئِلَ','سُئِلَ ... سُئِلَ','سُئِلَتِ ... سُئِلَتِ'],0,'Qızdan kitab, oğlandan isə dərs haqqında soruşuldu.','Məchul fel naib failin cinsinə uyğunlaşır: real qadın üçün سُئِلَتِ, oğlan üçün سُئِلَ.',['سُئِلَ','بِنْتٌ','وَلَدٌ','كِتَابٌ','دَرْسٌ']),
C('لَمْ + məchul muzari','لَمْ ___ الْبَابُ فِي اللَّيْلِ.',['يُفْتَحْ','يُفْتَحُ','يُفْتَحَ'],0,'Qapı gecə açılmadı.','لَمْ-dən sonra muzari məczumdur (sükunla): يُفْتَحْ; məchul quruluş يُفْعَلُ saxlanılır.',['لَمْ','فَتَحَ','بَابٌ','لَيْلٌ']),
E('أُعْطِيَ ___ كِتَابًا جَدِيدًا.',['الْوَلَدُ','الْوَلَدَ','الْوَلَدِ'],0,'Oğlana yeni bir kitab verildi.','Məchul feldə birinci məful naib fail olub mərfu olur: الْوَلَدُ; ikinci məful (كِتَابًا) mənsub qalır.',['أَعْطَى','وَلَدٌ','كِتَابٌ','جَدِيدٌ']),
E('نَظَرْتُ إِلَى ___ الْكَبِيرَةِ أَمَامَ الْمَسْجِدِ.',['الشَّجَرَةِ','الشَّجَرَةَ','الشَّجَرَةُ'],0,'Məscidin qarşısındakı böyük ağaca baxdım.','إِلَى cərr hərfidir, ondan sonra isim məcrurdur: الشَّجَرَةِ (شَجَرٌ cins cəmin təkidir).',['نَظَرَ','شَجَرَةٌ','كَبِيرٌ','أَمَامَ','مَسْجِدٌ']),
E('قُرِئَتِ ___ فِي الصَّلَاةِ.',['الْآيَةُ','الْآيَةَ','الْآيَةِ'],0,'Ayə namazda oxundu.','Naib fail mərfudur: الْآيَةُ; qadın cinsli olduğu üçün fel də قُرِئَتِ şəklindədir.',['قَرَأَ','آيَةٌ','صَلَاةٌ']),
Li('قِيلَ إِنَّ هَذَا الْفَتَى صَادِقٌ وَإِنَّ ذَلِكَ الْفَتَى كَاذِبٌ.',['Deyildi ki, bu gənc doğru danışandır, o gənc isə yalançıdır.','Deyirlər ki, bu gənc yalançı, o gənc isə doğru danışandır.','Bu gənc dedi ki, o gənc doğru danışandır.'],0,'قِيلَ məchul mazidir («deyildi»); هَذَا yaxındakı gənc (doğru danışan), ذَلِكَ uzaqdakı gənc (yalançı).',['قَالَ','إِنَّ','هَذَا','ذَلِكَ','صَادِقٌ','كَاذِبٌ']),
Li('سُئِلَ الْمُؤْمِنُ عَنِ الْحَقِّ إِمَّا فِي الْمَسْجِدِ وَإِمَّا فِي السُّوقِ.',['Mömindən haqq barədə ya məsciddə, ya da bazarda soruşuldu.','Mömin haqq barədə ya məsciddə, ya da bazarda soruşdu.','Mömindən haqq barədə həm məsciddə, həm də bazarda soruşuldu.'],0,'إِمَّا ... وَإِمَّا «ya ... ya da» deməkdir; سُئِلَ məchul olduğu üçün möminə sual verilib.',['سُئِلَ','مُؤْمِنٌ','حَقٌّ','إِمَّا','سُوقٌ']),
Li('غُلِبَ الظَّالِمُ وَنُصِرَ الْمُؤْمِنُ.',['Zalım məğlub edildi, mömin isə yardım gördü.','Zalım mömini məğlub etdi.','Mömin məğlub edildi, zalım isə yardım gördü.'],0,'غُلِبَ «məğlub edildi» zalıma, نُصِرَ «yardım edildi» möminə aiddir.',['غُلِبَ','ظَالِمٌ','نَصَرَ','مُؤْمِنٌ']),
O('Zalım məğlub edildi, mömin isə yardım gördü.',['غُلِبَ','الظَّالِمُ','وَنُصِرَ','الْمُؤْمِنُ','الظَّالِمَ'],'غُلِبَ الظَّالِمُ وَنُصِرَ الْمُؤْمِنُ','Hər iki məchul feldə naib fail mərfudur: الظَّالِمُ، الْمُؤْمِنُ (الظَّالِمَ mənsub olduğundan yanlışdır).',['غُلِبَ','ظَالِمٌ','نَصَرَ','مُؤْمِنٌ']),
O('Bu məsciddə hər gün dərs oxunur.',['يُقْرَأُ','الدَّرْسُ','فِي','هَذَا','الْمَسْجِدِ','كُلَّ','يَوْمٍ','الدَّرْسَ'],'يُقْرَأُ الدَّرْسُ فِي هَذَا الْمَسْجِدِ كُلَّ يَوْمٍ','Məchul muzari يُقْرَأُ-nin naib failı mərfudur: الدَّرْسُ; كُلَّ zərf kimi mənsubdur, يَوْمٍ müzaf ileyh olaraq məcrur.',['قَرَأَ','دَرْسٌ','مَسْجِدٌ','كُلُّ','يَوْمٌ']),
M({'عَرَبِيٌّ':'ərəb, ərəbcə','مِصْرُ':'Misir','مَكَّةُ':'Məkkə','تَمْرٌ':'xurma (cins)'}),
P('Naib fail və məful','Hansı cümlə «Dərslər yazıldı» deməkdir?',['كُتِبَتِ الدُّرُوسُ.','كَتَبَتِ الدُّرُوسُ.','يَكْتُبُ الدُّرُوسَ.'],0,'Məchul mazi qadın cinsli cəm üçün كُتِبَتِ olur və naib fail mərfudur: الدُّرُوسُ.',['كُتِبَ','دَرْسٌ']),
P('Cins cəm ismi tanı','Hansı söz cins cəm ismidir (çoxluq bildirir, təki ة ilə düzəlir)?',['تَمْرٌ','تَمْرَةٌ','كِتَابٌ'],0,'تَمْرٌ çoxluğu ümumi bildirir, təki تَمْرَةٌ-dir. كِتَابٌ isə adi təkdir.',['تَمْرٌ','كِتَابٌ']),
P('Naib failın i\'rabı','كُتِبَ الدَّرْسُ فِي الْكِتَابِ.',['الدَّرْسُ: نَائِبُ فَاعِلٍ مَرْفُوعٌ','الدَّرْسُ: فَاعِلٌ مَرْفُوعٌ','الدَّرْسُ: مَفْعُولٌ بِهِ مَنْصُوبٌ'],0,'كُتِبَ məchul feldir, fail yoxdur; məful (الدَّرْسُ) onun yerinə keçir və naib fail adlanır.',['كُتِبَ','دَرْسٌ'],True),
]
for lst in (l55_4,l55_5,l56_4,l56_5,l57_4,l57_5): assert len(lst)==15,len(lst)

tr_raw="""
q55_01|Gənc məscidə gəldi.
q55_02|Məsciddə qazini dinlədim.
q55_06|Bu kişi doğru danışan dəvətçidir.
q55_07|Oğlan bir gənclə birlikdə getdi.
q55_11|Kitabımı otaqda oxudum.
q55_12|Kişi bir əsa götürdü.
q55_16|Kişi yolda bir yol göstərən tapdı.
q55_17|Oğlan dəvətçidən soruşdu.
q55_21|Kişi şəhərdə bir qazinin yanına getdi.
q55_22|Həqiqətən, dəvətçi doğru danışandır.
q55_26|Quran insanlar üçün hidayətdir.
q55_27|Musaya salam olsun.
q55_31|Həqiqətən, gənc elmi və hikməti sevir.
q55_32|Qazi zalım deyil.
q55_36|O kişi xeyirə çağıran biri idi.
q55_37|Şəhərin qazisinin yanına getdim.
q55_41|Doğru danışan dəvətçini sevirəm və onun sözünü dinləyirəm.
q55_42|Gənc əlindəki əsaya baxdı.
q56_01|Kişi kitab daşıyaraq gəldi.
q56_02|Ata-anana «uf» demə.
q56_06|Bu alimin yanında çoxlu elm var.
q56_07|Heç kəs gəlmədi.
q56_11|Saleh şeyx vəfat etdi, Allah ona rəhmət etsin.
q56_12|Bazarda çoxlu meyvələr var.
q56_16|Qız meyvəni daşıyaraq çıxdı.
q56_17|Qələmi götür, ey oğlan!
q56_21|Çətinlik zamanı səbirdən yapış.
q56_22|Çoxlu məscidlərdə namaz qıldıq.
q56_26|Möminlər Allahı zikr edərək məscidə getdilər.
q56_27|Kişi qapıları yeni açarlarla açdı.
q56_31|Gənc məsciddəki gözəl çıraqlara baxdı.
q56_32|Oğlan heç bir meyvə yemədi.
q56_36|Yanında yeni bir kitab varmı?
q56_37|Bu şəhərdə çoxlu məscidlərin yanından keçdim.
q56_41|Qonaq üçün sizin yanınızda yemək və meyvə varmı?
q56_42|Alim yanında çoxlu meyvə ilə getdi.
q57_01|Dərs kitabda yazıldı.
q57_02|Qapı açıldı.
q57_06|Bu məsciddə hər gün Quran oxunur.
q57_07|Bu ərəbcə kitabdır.
q57_11|Ya bu kitabı, ya da onu seç.
q57_12|Qazinin sözü kənddə eşidildi.
q57_16|Qazinin qarşısında haqq deyildi.
q57_17|Möminlərə zalımlara qarşı yardım edildi.
q57_21|Bu saleh kişi haqqında nə deyilir?
q57_22|Şəhərin bazarı səhər açılır.
q57_26|Məscidin qarşısında böyük bir ağac gördüm.
q57_27|Zalım döyüşdə məğlub edildi.
q57_31|Bu gün iki yeni dərs yazıldı.
q57_32|Allahın adı məscidlərdə zikr olunur.
q57_36|Bu, hicrətdən sonra enmiş mədinəli surədir.
q57_37|Oğlana ərəb dili öyrədildi.
q57_41|Ərəbcə dərslər dəftərdə yazıldı.
q57_42|Bu ayda xurma çox yeyilir.
"""
tr=dict(l.split('|',1) for l in tr_raw.strip().split('\n'))

def lesson(n,l4,l5):
    out={}
    for name,base,lst in (('level4',46,l4),('level5',61,l5)):
        res=[]
        for i,q in enumerate(lst):
            q=dict(q); q['id']=f'q{n}_{base+i:02d}'
            res.append({'id':q.pop('id'),**q})
        out[name]=res
    return out
res={'lessons':{'55':lesson(55,l55_4,l55_5),'56':lesson(56,l56_4,l56_5),'57':lesson(57,l57_4,l57_5)},'tr':tr}
json.dump(res,open(D+'out_b3_unit1.json','w',encoding='utf-8'),ensure_ascii=False,indent=1)
