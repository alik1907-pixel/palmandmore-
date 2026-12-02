# PROGRESS.md — Milestone durumu

_Son güncelleme: 2026-12-01_

## Özet
Kod, içerik, mağaza materyali ve yayın paketi hazır. Kalan işlerin hepsi yapımcının kimliği, hesabı ya da cihazını gerektiriyor: Play Console, AdMob, gizlilik politikasını yayınlama, telefon testi, 12 kişilik kapalı test. Adım adım rehber: **docs/LAUNCH.md**.

## M0 — Ortam: TAMAM
- Godot 4.7.2, Android SDK (platform 36, build-tools 36), Gradle şablonu, debug ve yükleme anahtarları.
- Çıktılar: `build/android/sis-debug.apk` (hızlı, eklentisiz), `sis-gradle-debug.apk` (eklentili, telefon testi), `sis-release.aab` (imzalı, Play'e yüklenecek).
- Emülatör yok (bulut makinede KVM yok) → cihaz testi yapımcıda.

## M1 — Fikir: TAMAM (GATE 1 → ŞİŞ)

## M2 — Dikey dilim: TAMAM (cihaz ölçümleri hariç)
- Deterministik yumuşak gövde simülasyonu, 15 el yapımı bölüm, juice, sentez sesler, yazısız öğretici.
- Planlayıcı botla doğrulama: uzman 15/15; karma popülasyon B1–9 %92–100 → B15 %22,5.
- [ ] Telefonda 60 FPS ve girdi gecikmesi: DOĞRULANMADI.

## M3 — Sanat ve ses: TAMAM (GATE 2 → Kâğıt Kesik, D13)
- 3 tema (Kâğıt Kesik varsayılan; Neon Gece, Pastel Gün açılabilir), prosedürel arka plan shader'ı, ikon seti (512, 192, adaptif ön/arka plan).
- 10 prosedürel balon kostümü, 4 katmanlı uyarlanabilir sentez müzik.
- Erişilebilirlik: ses/müzik/titreşim ayrı ayrı kapatılabilir, tek elle oynanır, diken = renk + şekil (sadece renge dayanmaz). Yazı boyutu ayarı var (D21).

## M4 — Tutma ve meta: TAMAM (uzak analitik ve lig hariç)
- **15 dil** (D20): arayüz, bölüm ve tema adları, paylaşım metinleri, mağaza metinleri; Ayarlar → Dil paneli. Ana dil kontrolü DOĞRULANMADI.
- Ana menü (canlı maskot), bölüm ızgarası, ★ sistemi (par = uzman süresi), günlük kuyu (60 doğrulanmış bölüm), seri, kostüm/tema kilitleri, paylaşım metni (8 dil), değerlendirme isteği.
- Olay şeması uygulandı (KPI.md), olaylar cihazda tutuluyor.
- [ ] Haftalık lig / küresel patlama ısı haritası: backend gerekir (D17). Olaylar konumla kaydediliyor. Supabase'te ayrı ücretsiz proje ("sis-game") açma denemesi güvenlik denetimince engellendi; yapımcı onayıyla yapılacak.
- [x] **~1950 bölümlük kampanya**: 15 el yapımı + 35 seçilmiş + 952 bankadan (her biri uzman botla çözüldü) + aynalı ikinci tur; ortalama par 25,6 sn. 60 günlük kuyu ayrıca (D23, D24).
- [x] **Jeton ekonomisi + günlük görevler + jeton mağazası** (12 yeni balon, temalar jetonla), "2× jeton" ödüllü reklamı; enerji/can yok (D25).
- [x] **Yazı boyutu ayarı** (Normal/Büyük/Çok büyük, taşan metin otomatik küçülür) (D21).
- [x] **Firebase Analytics** köprüsü hazır; yapımcının Firebase kimlikleriyle açılır (D22, LAUNCH §2b).
- [x] **Strateji derinliği (D27):** bölüm içi jetonlar (yol + riskli), kayan diken çubukları, yukarı rüzgâr bacaları; 51 ve 57'de tanıtım bölümleri; banka bu öğelerle yeniden üretildi ve her bölüm yine uzman botla çözüldü.
- [x] **Tutma (D28):** 7 günlük hediye takvimi (sıfırlanmaz), seri koruyucu (en fazla 2, 400 jeton veya 7. gün).
- [x] **İlk deneyim ve cila (D29):** ilk açılış doğrudan 1. bölüm, geçiş karartması, bölüm adı şeridi, "YENİ" tanıtımları, yüzen "Sıkış!/Kıl payı!", HUD'a uçan jeton, sırayla gelen yıldızlar.

## M5 — Gelir: TAMAM (test kimlikleriyle)
- SisPlatform Android eklentisi: UMP onayı, AdMob ödüllü + geçiş reklamı, Play Billing (3 ürün, onaylama, geri yükleme), paylaşım, uygulama içi değerlendirme.
- Reklam politikası kodda (D15). Ekonomi: ECONOMICS.md.
- [ ] Gerçek AdMob kimlikleri ve Play ürünleri: yapımcı hesabı gerekiyor (LAUNCH §1–3).
- [ ] Ek mediation ağları: AdMob paneli + adaptör bağımlılığı (sonra).

## M6 — Kalite: TAMAM (cihaz ölçümleri hariç)
- 31 otomatik test yeşil (kayan diken, yukarı rüzgâr, jeton tekrar determinizmi, hediye/seri koruyucu dahil) (50 bölüm + banka örneklemi + aynalıları uzman tarafından çözülüyor, ayna yansıması, görev/mağaza ekonomisi, çeviri, Firebase kapısı, yazı sığdırma): replay determinizmi, kurallar, 15 bölüm + günlük havuz örneklemi çözülebilir, profil/seri kuralları, i18n tamlığı, yapılandırma.
- Uçtan uca arayüz öz-testi (`-- selftest`) yeşil, çıkışta sızıntı yok (hediye paneli dahil).
- **Fuzz (D30):** 700+ rastgele eylem (dokunuş, uzun basma, buton, geri) → 0 motor hatası (ilk koşuda bulunan çizim hatası düzeltildi).
- **Soak (D30):** bot 1–18 ve yeni bankadan 51–69 bölümlerini art arda oynarken bellek 52–53 MB sabit, yetim düğüm 0.
- Yeni banka doğrulaması (51–75, 8 karma bot): hepsi çözülebilir, kazanma %12–100 (dalga), tanıtım bölümleri 51 %75, 57 %88.
- Android davranışları: geri tuşu, arka plana atılınca basılı tutmanın bırakılması, çoklu parmak, atomik kayıt.
- AAB 83 MB (arm64 + armv7 + x86_64; Play cihaza göre böler, telefon başına indirme ~25–30 MB, tahmin).
- [ ] adb ölçümleri (soğuk açılış, monkey, bellek), Android Vitals: telefon + Play ön lansman raporu gerekiyor.

## M7 — Mağaza ve politika: HAZIR (yükleme yapımcıda)
- 15 dilde mağaza metni (sınırlar kodla doğrulandı), ekran görüntüleri TR/EN (8'er), öne çıkan görsel TR/EN, 30 sn tanıtım videosu TR/EN, ikon 512.
- Gizlilik politikası (TR/EN), beyan cevapları, Veri Güvenliği, kapalı test planı ve geri bildirim formu: LAUNCH.md.
- [x] 2026-12-01: ekran görüntüleri (8×TR/EN) ve 30 sn tanıtım videoları yeni sürümle yenilendi (jeton, kayan diken, yukarı rüzgâr, hediye, 22 balon); `scripts/store_shots.py` ve `scripts/promo.py` ile yeniden üretilebilir.
- [x] Gizlilik politikasında iletişim: Play sayfasındaki geliştirici e-postası + repo "issues" sayfası (kişisel e-posta açığa çıkarılmadı).
- [ ] Gizlilik politikasının herkese açık URL'si: repo herkese açık → GitHub Pages ile ücretsiz yayınlanabilir (Settings → Pages → Branch: claude/modest-archimedes-vmiyyo, /docs → `.../palmandmore-/privacy.html`). Bu oturumda otomatik açma güvenlik denetimince engellendi; yapımcının tek tıkla açması gerekiyor.
- [ ] (önerilen) alan adı + app-ads.txt.

## M8 — Büyüme: ARAÇLAR HAZIR
- Yönetmen modu (`scripts/director.py`): tarif başına otomatik tur bulma → kayıt → olay anına göre kesme → kanca başlığı → klip + paylaşım metni (`media/clips/clips.csv`).
- Yayıncı sunumu taslağı: PUBLISHER_PITCH.md (yumuşak lansman verisiyle doldurulacak).
- [ ] Kapalı test (12 kişi × 14 gün) → yumuşak lansman → KPI kapıları: yapımcı hesabı ve zaman gerekiyor.

## Yayın öncesi denetim (2026-12-01)
- **Bulunan ve düzeltilen:** 20:9 telefonlarda alt boş şerit + sıkışık menü (D31); çentik altında kalan üst düğmeler (D31); İngilizce öne çıkan görselde kesik slogan (D34); aynalı turda tekrar "YENİ" şeridi; günlük kuyuda asist turun rekor sayılması.
- **Doğrulanan:** Android 16 geri hareketi (Godot OnBackPressedDispatcher kullanıyor), 64-bit kütüphaneler 16 KB hizalı, hedef API 36, AAB imzalı, 83 MB (< 150 MB).
- **Eklenen:** günlük hatırlatma bildirimi (D32), en iyi turun hayaletiyle yarış (D33), 15 dilde ekran görüntüsü + öne çıkan görsel (D34), `scripts/preflight.py`.
- Testler 36/36, selftest ve fuzz (16:9 ve 20:9 + çentik) 0 hata.
- 2026-12-02: kilometre taşı sandığı + "sıradaki balon" hedefi (D35); yüzen yazı balonun yüzünü kapatmıyor.

## Bilinen eksikler ve riskler
- Bot ≠ insan: ilk 9 bölüm botlara göre kolay; gerçek veriyle ayarlanacak.
- Hindi/japonca/çince/tayca glifler Android sistem fontuna dayanıyor (cihazda DOĞRULANMADI).
- Repo kökündeki boş Expo dosyaları duruyor (yapımcı karar vermedi).
