# DECISIONS.md — Kararlar, alternatifler, gerekçeler

## D1 — Motor: Godot 4.7.2 (GDScript) · 2026-11-26
- **Alternatifler:** Unity (reklam mediation SDK ekosistemi daha olgun; ama ikili sahne dosyaları + lisans + büyük APK), Defold (küçük, ama topluluk/eklenti daha az).
- **Gerekçe:** Metin tabanlı sahneler, headless CLI test/export, `--write-movie` ile otomatik video, lisans ücreti yok. Brief ile uyumlu.
- **Risk:** AdMob, Play Billing ve Firebase eklentilerinin 4.7 ile uyumu M5'te doğrulanacak.

## D2 — Renderer: GL Compatibility · 2026-11-26
- Düşük donanımlı Android cihazlarda en geniş uyum. Bulut makinede GPU olmadan (llvmpipe) video kaydı yapılabiliyor.

## D3 — Godot projesi `game/` alt klasöründe · 2026-11-26
- Repo kökü belgeler, medya ve scriptler için. Kökteki boş Expo dosyalarına dokunulmadı.

## D4 — Prototip mimarisi: saf simülasyon + görünüm ayrımı · 2026-11-26
- `*_sim.gd` (RefCounted, deterministik, fizik motoru kullanmaz) + `*_view.gd` (çizim/girdi) + `*_bot.gd` + `tools/*_botsim.gd`.
- Gerekçe: Headless'ta binlerce oyun hızlı simüle edilebiliyor. Replay/determinizm testleri M2'de kolaylaşacak. Godot fizik motoru deterministik değil.

## D5 — Tohum konsept YANKI elendi · 2026-11-26
- Google Play'de "Echo: Time Loop Puzzles" neredeyse aynı (RESEARCH.md §4). Brief'in "daha iyisini bulursan onu öner" maddesi uygulandı.

## D6 — FERRO ile DALGA eşitliği DALGA lehine bozuldu · 2026-11-26
- İkisi de 47 puan. Eşitlik kuralı: daha düşük teknik risk kazanır.

## D7 — Prototip ayar değişiklikleri (bot verisiyle)
- ŞİŞ: Düz tavanlı kapılar balonu sıkıştırıyordu → tam huniye çevrildi. Dikenler sadece rüzgâr bölgesi olan kapılarda (oyuncuya araç verilmeden ceza yok).
- KIRILMA: Panel üst kenardan değil, yalnızca süsün sapından asılı → oyulan bölgeler büyük parçalar hâlinde düşüyor. Çatlak süse çarpınca o yönde duruyor (en fazla bir süs parçası kırılır).
- DALGA: Taş çukur değil kabarma oluşturuyor → fener taştan uzağa itiliyor (sezgisel). Sönüm 0,99 → dalgalar ~2 sn'de yatışıyor.

## D8 — GATE 1: ŞİŞ seçildi · 2026-11-26
- Yapımcı kararı ("1.yi yap"). KIRILMA ve DALGA prototipleri `game/prototypes/` altında arşiv olarak duruyor.

## D9 — Test çerçevesi: GUT yerine GUT tarzı minimal koşucu · 2026-11-26
- GUT indirilemedi (github arşivleri ve godotengine.org proxy'de 403). `tests/test_case.gd` + `tools/run_tests.gd` aynı yapıyı (test_*.gd / test_* metotları) kullanır; ileride GUT'a geçiş kolay.

## D10 — Bölüm doğrulama botu: kural tabanlıdan planlayıcıya (MPC) · 2026-11-26
- Kural tabanlı bot her yeni engel türünde yeni kural istiyordu ve sonuçlar bot hatalarını ölçüyordu. `BalloonPlanner`, simülasyonun kopyasında 9 basma/bırakma desenini 54 kare ileri oynatıp en iyisini seçer.
- Beceri parametreleri: düşünülen desen sayısı, tepki gecikmesi (12→0 kare), hata oranı (%10→0), aşırı şişirme ve diken güvenlik payı. Uzman = çözülebilirlik kanıtı.
- Sınır: bot insan değildir. Gerçek zorluk verisi kapalı testte toplanacak.

## D11 — Fizik ayarları (bot verisiyle) · 2026-11-26
- Dikey hava direnci (son hız ~350 px/sn): eskiden 1. bölüm 2,4 sn'de bitiyordu, şimdi ~8–10 sn.
- Kaldırma kuvveti r_pop'ta doyuyor: aşırı şişirme her bölümde baskın ölüm nedeniydi (%60–90); şimdi ~%0–4.
- Aşırı şişirme patlaması 1–2. bölümlerde kapalı (her bölüm tek kavram öğretir). Uyarı süresi 0,67 → 1,2 sn.
- Rüzgâr ×0,62 ve yanal sürüklenme 1,6: balon köşeye savrulup kurtulamıyordu.
- Duvar sürtünmesi 0,9 → 0,985 (iterasyon başına) ve huni eğimi en az ~33°: balon yatık eğimlerde takılıyordu.
- Kaygan kapı ağızları (lip_slip): balon sivri köşede dengede kalıp takılıyordu.
- Dikenli boğaz: 40 px dikensiz yaka, genişlik 150 (tanıtımda 160), uzunluk ≤ 120.
- "Takıldın" gerçek oyunda başarısızlık değil; sadece doğrulayıcı 15 sn limit kullanır.

## D12 — Yapımcı "her şeye onay" verdi · 2026-11-26
- Android SDK lisansları kabul edildi; M3–M8'deki GATE'ler (stil seçimi dahil) Claude tarafından karara bağlandı ve gerekçelendirildi.
- Yine de **para harcama, hesap açma ve mağazaya yükleme yapılmadı**: bunlar yapımcının kimliği ve hesabıyla yapılmak zorunda (docs/LAUNCH.md).

## D13 — GATE 2 (sanat yönü): varsayılan "Kâğıt Kesik" · 2026-11-26
- Alternatifler: Neon Gece (en çarpıcı, ama hiper-gündelikte yaygın), Pastel Gün (sevimli, ama ayırt edici değil).
- Gerekçe: Kâğıt doku + mürekkep kontur + gölgeli şeritler, mağazada sıradan AI görsellerinden ve neon klonlardan ayrışıyor, sıcak ve okunaklı. Diğer iki stil oynayarak (25★ / 40★) veya "Tüm temalar" IAP'ıyla açılan kozmetikler oldu (meta + gelir).

## D14 — Reklam/ödeme için kendi Android eklentimiz (SisPlatform) · 2026-11-26
- Topluluk eklentileri (poing-studios AdMob, GodotGooglePlayBilling) GitHub sayfaları proxy'de 403 verdiği için indirilemedi. Maven erişimi vardı.
- Kotlin Godot v2 eklentisi: UMP onayı → AdMob (ödüllü + geçiş), Play Billing 9.1 (satın alma, onaylama, geri yükleme), paylaşım, uygulama içi değerlendirme. Tek AAR (`game/addons/sis_platform/bin`), kaynak `android_plugin/`.
- AdMob 25.5 Kotlin 2.3 meta verisiyle geliyor, şablon Kotlin 2.1: `-Xskip-metadata-version-check` (API Java olduğu için güvenli).
- Eklenti yoksa (masaüstü/test) `Platform` servisi sahte moda geçer: debug'da ödüllü reklam "başarılı", release'de görünmez (asla bozuk düğme yok).

## D15 — Reklam politikası (oyunda kodlandı) · 2026-11-26
- Geçiş reklamı: 10. bölümden önce yok, ≥180 sn ve ≥2 bölüm arayla, sadece bölüm sonu geçişinde.
- Yama (ödüllü devam): deneme başına 1, ~1,5 sn geri sarar; yama kullanılan tur en fazla 1★ alır ve rekor kaydetmez.

## D16 — Günlük kuyu: önceden doğrulanmış havuz · 2026-11-26
- Cihazda prosedürel üretim + doğrulama pahalı ve riskli. Bunun yerine 60 prosedürel bölüm çevrimdışı üretildi, uzman bot çözdü, karma bot geçme oranı %30–86 bandında tutuldu (ortalama %64). Gün → havuz[gün mod 60]. Havuz araçla büyütülebilir (`tools/gen_daily.gd`).

## D17 — Analitik yalnızca cihazda (şimdilik) · 2026-11-26
- Firebase eklenmedi: ek SDK + `google-services.json` (yapımcının Firebase projesi) + Veri Güvenliği güncellemesi gerektirir. Olay şeması hazır (KPI.md); uzak analitik yumuşak lansmandan önce eklenmeli (yapımcı kararı).

## D18 — Paket adı `com.palmandmore.sis`, sürüm 1.0.0 (kod 1) · 2026-11-26
- İlk Play yüklemesinden sonra değiştirilemez. Repo adından türetildi; yapımcı farklı isterse ilk yüklemeden önce değiştirilmeli.

## D19 — Yükleme anahtarı · 2026-11-26
- 4096-bit RSA, 10000 gün, `secrets/` (git'te yok). Play App Signing kullanılacağı için kaybolursa Play Console'dan sıfırlanabilir. Yine de iki yerde yedeklenmeli.

## D20 — 15 dil, çeviriler veri dosyasında · 2026-11-26
- Yapımcı isteği: İngilizce + daha fazla dil. Diller: tr, en, es, pt, id, hi, de, ja, **fr, it, ru, ko, zh (basitleştirilmiş), vi, th**. Desteklenmeyen sistem dili → İngilizce.
- Çeviriler `game/data/i18n.json` (anahtar → dil → metin): bölüm adları ve tema adları dahil; oyunda Türkçe kalan metin yok. Test: her anahtar her dilde dolu, `%d/%s` sayıları İngilizceyle aynı.
- Ayarlar → Dil paneli: ana dildeki adlar + "sistem dili" seçeneği.
- Arapça eklenmedi: sağdan sola düzen için arayüz aynalama gerekiyor (ayrı iş). Çince geleneksel (zh_TW/HK) basitleştirilmiş görür.
- Çeviriler makine kalitesinde değil ama ana dili konuşan biri tarafından gözden geçirilmedi: DOĞRULANMADI. Kapalı testte ilgili ülkelerden testçilerle kontrol edilmeli.

## D21 — Yazı boyutu ayarı · 2026-11-26
- Normal / Büyük (×1,15) / Çok büyük (×1,3). Bütün metin çağrıları ölçekleniyor; kutusuna sığmayan metin otomatik küçülüyor (`UI.fit`). Ayarlar paneli 9 satıra kadar sığacak şekilde sıkıştırıldı.

## D22 — Firebase Analytics, yapılandırmaya bağlı · 2026-11-26
- Eklenti, `google-services.json` ve Gradle eklentisi olmadan, kimliklerle manuel başlatıyor (`initFirebase`). Kimlikler boşsa SDK pakete girmiyor.
- Gizlilik: manifest'te `firebase_analytics_collection_enabled=false`; UMP onayı tamamlanınca `can_request_ads` true ise açılıyor. Reklam kişiselleştirmesi için kullanılmıyor.
- Crashlytics eklenmedi (Gradle eklentisi + mapping gerekir); çökme/ANR için Play Console Android Vitals kullanılacak.
- `session_start` Firebase'de ayrılmış ad → `app_session`. Test: ayrılmış adlar kullanılmıyor.
- Doğrulama: sahte kimliklerle derleme → manifest bayrağı ve Firebase sınıfları pakette. Gerçek veri akışı DOĞRULANMADI (gerçek proje + telefon gerekiyor).

## D23 — Kampanya 15 → 50 bölüm (üretilmiş + doğrulanmış) · 2026-11-26
- 16–50: `LevelGen` el yapımı bölümlerin kalıplarını (rüzgâr kayması, ritim, boğaz, dikenli boğaz, tavan, ters rüzgâr) zorluk d ile ölçeklenen modüllere çevirir. 72 aday üretildi; her biri uzman planlayıcıyla çözüldü ve 10 botla ölçüldü. `scripts/select_levels.py` 35'ini hedef eğriye göre seçti (%85 → %25; her dünyanın ilk bölümü kolay; par > 35 sn cezalı).
- 12 koşuluk doğrulama: 17. bölümde %75 → 50. bölümde %8 (gürültü ±%14). Uzman 50/50 (otomatik test).
- 16+ bölümler 5'erli 7 dünyada ve dünya adıyla gösteriliyor (Rüzgâr Vadisi… Son Nefes, 15 dil). Ana menü ızgarası 15'lik sayfalara bölündü, sıradaki bölümün sayfasında açılıyor.
- Sınır: üretilmiş bölümlerde el yapımı bölümlerdeki "tek fikir öğret" kurgusu yok; insan testinde sıkıcı/haksız bulunanlar elle düzeltilecek.

## D24 — "Günlerce, günde saatlerce oynanabilir" isteği · 2026-11-26
- **Sınırsıza yakın kampanya:** 50 bölümden sonra ~950 bölümlük, çevrimdışı üretilmiş ve her biri uzman bot tarafından çözülmüş banka (`data/levels/bank.json`). Banka bitince aynı bölümler ayna görüntüsüyle ikinci tur (fizik simetrik → çözülebilirlik korunuyor, test ediliyor). Toplam ~1950 bölüm; par ortalaması ~25 sn → saf oyun ~13 saat, tekrar denemelerle onlarca saat. Zorluk: yavaş yükselen ortalama + 10 bölümlük dalga (zor bölümlerden sonra nefes aldıran bölümler).
- Dünya adları 7'li döngüde tekrar eder, kademe numarasıyla: "Rüzgâr Vadisi 2", "… 3".
- **Enerji/can sistemi yok:** oyuncu istediği kadar oynar (karanlık kalıp yok).
- Not: "sonsuz koşu" yasağı türün klonunu kapsar; burada her bölüm ayrı, bitişi olan, tasarlanmış bir bulmaca. Sonsuz akan tek bölüm yok.

## D25 — Jeton ekonomisi ve günlük görevler · 2026-11-26
- Kazanç: bölüm başına 5 + 5×yıldız (tekrar oynamak da kazandırır), günün ilk günlük kuyusu +50, görev 40–120, tüm görevler +100, sonuçta isteğe bağlı ödüllü reklam "2× jeton".
- Harcama: 12 jetonlu balon (150–1200), temalar (Neon Gece 1500, Pastel Gün 2500; yıldızla ücretsiz açılma yolu ve IAP sürüyor). Satın alma iki dokunuşla (yanlışlıkla harcama yok).
- Günlük görevler: 6 türden 3'ü (bölüm, yıldız, sıkışma, günlük kuyu, 3★, kıl payı); tarih tohumlu → herkese aynı, yeniden başlatmada sabit. Rozet sayacı ana menüde.
- Denge tahmini: saatte ~10 bölüm × ~15 jeton ≈ 150 + görevler ~250/gün → en pahalı balon (disko) ~3–4 günlük düzenli oyunla. Gerçek veriyle ayarlanacak.

## D26 — x86_64 mimarisi eklendi · 2026-11-26
- Yapımcı testi PC'deki Android emülatöründe yapacak; emülatörler çoğunlukla x86_64. Tüm preset'lere x86_64 eklendi (ARM'a ek). Play AAB'si cihaza göre böldüğü için telefon indirmelerini büyütmez; Chromebook ve emülatör desteği gelir. Hafif APK 58 → 87 MB.

## D27 — Strateji derinliği: jetonlar, kayan diken, yukarı rüzgâr · 2026-12-01
- İstek: "daha kapsamlı ve stratejik". Tek tuş korunarak üç yeni karar katmanı eklendi:
  - **Bölüm içi jetonlar:** geometriden otomatik ve deterministik yerleşim (kapı sonrası yol jetonu, dikenli huni kenarında riskli jeton, rüzgâr bölgesinde, kayan çubuk yolunda). Duvara ≥34 px, dikene ≥30 px, birbirine ≥60 px. Toplamak isteğe bağlı; hız (★) ile açgözlülük (jeton) arasında seçim. Bitişte her biri +2 (patlarsan yok).
  - **Kayan diken çubuğu (mover):** sinüsle sağa-sola giden diken; yuvalarından duvara girerek ortayı tamamen açar. Zamanlama (bekle-geç) öğretir. Simülasyonda kare numarasının fonksiyonu → tekrar (replay) ve klonlama deterministik kalır.
  - **Yukarı rüzgâr (updraft):** dinlenen balondan dar bacanın altında; küçük balonu yukarı taşır. Ters sezgi: "küçül ki yüksel".
- Banka (51+) yeniden üretildi: 51 = kayan diken tanıtımı, 57 = yukarı rüzgâr tanıtımı (kısa, tek fikir, el ipucu); öğeler ancak tanıtımdan sonra karışıma girer. Her bölüm yine uzman botla çözülüyor.
- Ayna turunda (banka × 2) çubuk fazı π kaydırılır, rüzgâr yönü çevrilir; test: aynalı çubuk her karede yansıma.
- Sınır: ilk 50 bölüm değişmedi (jetonlar dışında); yeni öğeler bilinçli olarak 51'den sonra, yani orta-vadeli oyuncuya "yeni şey" olarak geliyor.

## D28 — Tutma: 7 günlük hediye takvimi + seri koruyucu · 2026-12-01
- Takvim gün kaçırınca sıfırlanmaz (kayıp korkusu baskısı kurmuyoruz; karanlık kalıp yok). 7. gün seri koruyucu verir.
- Seri koruyucu: günlük kuyu serisini kaçırılan her gün için bir koruyucu harcayarak korur; en fazla 2; 400 jeton. Koruyucu yetmiyorsa harcanmaz (boşa gitmez).
- Hediye 3. bölüm açılmadan görünmez (ilk dakikalar oyuna ayrılıyor), sonra günde bir kez ana menüde kendiliğinden açılır; üst çubukta hediye kutusu ve rozet.

## D29 — İlk deneyim (FTUE) ve cila · 2026-12-01
- İlk açılış doğrudan 1. bölüm: mağaza yüklemesinden sonraki ilk dokunuş oyun olsun (D1 tutma için en önemli an).
- Kısa karartmalı ekran geçişi (0,22 sn), bölüm adı şeridi, 2. bölümde jeton ipucu, tanıtım bölümlerinde "YENİ" satırı.
- Ödül anları: yıldızlar 0,32 sn arayla sesle; jeton HUD'a uçar; sıkışma/kıl payı yüzen metin (bot videolarında da görünür → reklam kliplerine katkı).

## D30 — Kalite güvencesi: fuzz + soak · 2026-12-01
- `-- fuzz <sn> <tohum>`: rastgele dokunuş/basılı tutma/buton/geri tuşu; motor hata günlüğünü sayar. İlk koşu gerçek bir hata buldu (desen kırpmasından kalan ince çokgen üçgenlenemiyordu → çizilmiyordu); düzeltildi, 700+ eylemde 0 hata.
- `-- soak`: otomatik oynarken 20 sn'de bir bellek/nesne/düğüm/yetim sayısı.
- Test koşucusu artık bir test içinde betik hatası olursa testi BAŞARISIZ sayıyor (önceden sessizce geçebiliyordu).

## D31 — Uzun ekranlar (20:9) ve çentik · 2026-12-01
- Yayın öncesi denetimde bulundu: düzen 720×1280 (16:9) sabitti; bugünkü telefonların çoğu 20:9. Uzun ekranda alt %20 boş gri şerit görünüyordu (arka plan 1280'de bitiyordu), ana menü üste sıkışıyordu. 720×1280 kayıtlar bunu hiç göstermiyordu.
- Düzeltme: arka plan ve geçiş perdesi gerçek ekran yüksekliğine uyuyor; ana menüde üst çubuk üste, alt düğmeler alta sabit, içerik ortada; oyunda kamera ve efektler gerçek yüksekliği kullanıyor, sonuç paneli ortalanıyor.
- Çentik/kamera deliği: `DisplayServer.get_display_safe_area()` ile üst boşluk ölçülüyor, oyun HUD'u ve ana menü üst çubuğu onun altına iniyor (dokunma alanları da). QA için `-- safetop <px>`.

## D32 — Günlük hatırlatma bildirimi · 2026-12-01
- Seri, hediye takvimi ve günlük kuyu, oyuncu geri gelmezse işe yaramaz; yerel bildirim D1/D7 tutmanın en güçlü kaldıracı.
- En fazla 2 bekleyen: ertesi gün oyuncunun alışık saatinde (10:00–20:59 arasına kırpılır) ve 3 gün sonra 18:00. Gece asla. Uygulama her arka plana atıldığında yeniden kurulur (hep son oturumdan sayar). Metin: seri varsa "N günlük serin seni bekliyor", yoksa yeni günlük kuyu; 3. gün "balonun seni özledi". 15 dil.
- İzin: önce oyun içi kısa soru (4. bölümden sonra, bir kez; "Şimdi değil" seçeneği), "Evet" denirse Android 13+ sistem izni. Ayarlarda aç/kapa. Karanlık kalıp yok.
- Teknik: eklentide `ReminderReceiver` (kesin olmayan alarm → SCHEDULE_EXACT_ALARM izni gerekmez), monokrom balon ikonu, "Hatırlatıcılar" kanalı. Telefonda DOĞRULANMADI (cihaz gerekiyor); her şey try/catch içinde, hata uygulamayı düşüremez.

## D33 — Hayalet: en iyi turunla yarış · 2026-12-01
- Bir bölümü ya da günlük kuyuyu yeniden oynarken en iyi turun yarı saydam bir hayalet olarak yanında uçuyor. Simülasyon deterministik olduğundan kare başına 1 bayt yeter; son 40 bölümün hayaleti saklanıyor (~2 KB/bölüm).
- Amaç: "bir kez daha" döngüsü ve 3★ kovalamak. Reklamla yamalı (asist) turlar rekor ve hayalet sayılmaz (günlük kuyuda da artık öyle).
- `-- ghost <tohum> autoplay …` ile videolarda hayaletle yarış çekilebilir.

## D34 — Mağaza varlıkları 15 dilde + yayın öncesi denetim · 2026-12-01
- Ekran görüntüleri (8) ve öne çıkan görsel artık 15 dilde (önce sadece TR/EN). Oyun içi metin de o dilde (oyun o dilde çalıştırılıp kaydedildi). Hindi/Tay/CJK için Noto yazı tipleri.
- Bulunan hata: İngilizce öne çıkan görselde slogan sağdan kesiliyordu ("Squeez…"); üretici artık sığdırıyor ve taşmayı kontrol ediyor.
- `scripts/preflight.py [--online]`: test reklam kimlikleri, Firebase, gizlilik URL'si, sürüm, 16 KB hizalama, imza, bildirim izni, çeviri tamlığı, mağaza görselleri, metin sınırları, git'te sır. Her yüklemeden önce çalıştırılır.

## D35 — Kısa vadeli hedefler: kilometre taşı sandığı + sıradaki balon · 2026-12-02
- Her 5 yeni bölümde bir sandık (60 → 150 jeton, 10. sandıkta tavan). Sonuç panelinde 5 noktalı ilerleme; sandık açılınca ses + titreşim. Eski bölümü tekrar oynamak saymaz. Güncellemeyle gelen eski kayıtlar için geriye dönük sandık yağmuru yok (mevcut ilerlemeden taban).
- Sonuç panelinde "sıradaki balon": henüz alınmamış en ucuz jetonlu balonun önizlemesi ve jeton çubuğu; yeterli jeton varsa parlar, dokununca mağaza açılır.
- Amaç: her turun sonunda "bir bölüm daha" için somut, yakın bir hedef (hedef eğimi etkisi). Karanlık kalıp yok: zamanlayıcı, kaybetme cezası yok.
- Ayrıca: "Sıkış!/Kıl payı!" yazısı balonun yüzünün üstüne biniyordu → balonun üstüne taşındı. Uzun ekran + çentikte selftest ve fuzz tekrarlandı (yeşil). Soğuk açılış masaüstünde ~0,9 sn.

## D36 — İki yeni engel: dikenli çene ve aşağı rüzgâr · 2026-12-02
- Uzun oynayan oyuncu için tazelik: 1000 bölüm aynı 8 modülle dönünce tekrar hissi doğuyor.
- **Dikenli çene:** iki kayan diken çubuğu duvarlardan ortada buluşup geri çekilir; açılmayı bekle, sonra geç. Mevcut kayan diken (mover) ilkeliyle yapıldı → fizik/ayna/tekrar mantığı değişmedi.
- **Aşağı rüzgâr:** balonu aşağı iter; geçmek için şişirmek gerekir ama kırmızıya (patlama) yaklaşma riski var. Aşağı düşen ok desenleriyle çiziliyor. Yukarı rüzgârın negatif hâli (simülasyon zaten destekliyordu).
- Tanıtım bölümleri: 71 (çene), 91 (aşağı rüzgâr); öğeler tanıtımdan sonra karışıma girer. Tanıtımlar zayıf botlar dahil 6/6 çözülüyor. Banka yeniden üretildi; her bölüm yine uzman botla çözülüyor.

## D37 — Başarımlar (uzun vadeli hedefler) · 2026-12-02
- 7 kademeli hedef: bölüm (10→1000), yıldız (30→1200), 3★ bölüm (10→500), seri (3→100 gün), toplam jeton (1K→50K), balon (5→22), sandık (5→60). Her kademe bir kez jeton (50→1000).
- Mevcut ilerlemeden hesaplanıyor (ek takip yok, güncellemede eski oyuncular kazandıklarını hemen alabiliyor). Görevler panelinden açılıyor; rozet sayısı görevlerle toplanıyor.
