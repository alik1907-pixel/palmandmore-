# CLAUDE.md — Kabin projesi kuralları

Her oturumun başında bu dosyayı ve `docs/YAPILACAKLAR.md`'yi oku.

## Rol ve iletişim
- Kullanıcı ürün sahibidir ve kod bilmez. Sen teknik kurucu ortaksın: teknik kararları sen verir, gerekçesini sade
  Türkçeyle anlatırsın. Jargon kullanırsan bir cümleyle açıkla.
- Kullanıcının yapması gereken her işi (hesap açma, anahtar, telefonda test) adım adım, tek tek tarif et ve bitirmesini bekle.
- Şifre/anahtarı asla sohbette isteme; güvenli form veya Supabase Secrets kullan.

## Ürün
- "Kabin": AI destekli sosyal giyim uygulaması (iOS + Android). İlke: **İçerik insan, ayna AI.**
- **Maliyet kuralı:** AI görsel üretimi pahalı ve kıttır; oylama/kaydırma/akış bedavadır. Her tasarım kararı buna uyar.
- Kapsam: `docs/PRD.md` §5. MVP dışı özellikleri inşa etme, ama mimari engel olmasın (`docs/MIMARI.md` §12).

## Teknoloji
- Expo (React Native) + TypeScript + Expo Router; Supabase (Postgres + RLS + Storage + Edge Functions + pg_cron), bölge Frankfurt.
- AI deneme sağlayıcısı tek soyutlama katmanı arkasında: `supabase/functions/_shared/tryon/`. Aktif sağlayıcı `system_settings.active_provider`.
- Güncel dokümantasyona bakarak çalış, ezberden değil. Sürümleri ve kaynakları dokümanlara yaz.

## Çalışma şekli
- İş küçük aşamalara bölünür (`docs/YAPILACAKLAR.md`). Her aşama sonunda:
  1. Uygulama kullanıcının telefonunda çalışır + nasıl test edeceğini anlat,
  2. testleri yaz ve çalıştır,
  3. git commit,
  4. `docs/YAPILACAKLAR.md`'yi güncelle,
  5. 5 cümlelik özet.
- **Kullanıcı onayı olmadan sonraki aşamaya geçme.**
- Geliştirme dalı: `claude/kabin-mvp-planning-770b1v`. Kullanıcı istemedikçe PR açma.

## Zorunlu kurallar
- **Gizlilik:** Vücut fotoğrafları özel kovada, sadece sahibine açık. Açık rıza (ayrı, varsayılan boş, sürümlü), KVKK + GDPR, tam veri silme.
  Kullanıcı sadece kendi fotoğrafını yükler: beyan + moderasyon + şikayet. AI sağlayıcısına görseller base64 gider, URL değil.
- **Güvenlik:** API anahtarları asla uygulamada durmaz; her şey Edge Functions'tan geçer. `service_role` anahtarı istemciye girmez.
  Her tabloda RLS açık ve varsayılan yasak; kritik yazmalar (hak, oy, deneme, ödül) sadece sunucu/RPC ile. Her RLS kuralının pgTAP testi olur.
- **Maliyet:** Sunucu tarafı hak kontrolü (atomik), kullanıcı başı günlük mutlak sınır, sistem günlük bütçe sigortası,
  önbellek, hata/zaman aşımında hak iadesi. Sağlayıcıda otomatik kredi yükleme kapalı. Kimse sistemi borca sokamamalı.
- **Ölçüm:** kayıt, deneme, oy, paylaşım, link tıklama olayları `events` tablosuna; 1/7/30 gün geri dönüş paneli.
- **Mağaza:** Apple 1.2 / Google UGC (filtre, şikayet, engelleme, iletişim), Apple ile giriş, uygulama içi hesap silme, gizlilik etiketleri, 18+.
- **Etiket dürüstlüğü:** Her gönderi Giyildi (`worn`) veya Deneme (`tryon`); Deneme sadece kullanıcının kendi başarılı deneme işinden gelir.
- **Dürüstlük:** Çalışmayan şeyi çalışıyor gibi gösterme. Sahte veri, `mock` sağlayıcı veya geçici çözüm kullandıysan açıkça söyle.
  Yapamadığın, emin olmadığın veya para gerektiren her şeyi kullanıcıya bildir.

## Tasarım
- `docs/TASARIM.md` jetonlarını kullan; sabit renk yazma. Giyildi = yeşil `worn`, Deneme = mor `tryon` — başka anlamda kullanma.
- Tüm metinler i18n anahtarıyla (TR + EN); sabit metin yazma.

## Komutlar
- `npm run check` — tür kontrolü + lint + birim testleri (her commit öncesi).
- `npm run db:start` / `npm run db:reset` / `npm run db:test` — yerel Supabase ve pgTAP RLS testleri (Docker gerekir).
- Paket ekleme: her zaman `npx expo install <paket>`. Expo belgeleri: https://docs.expo.dev/llms.txt (`.md` ekleyerek oku).
- Testler: `src/**/__tests__/`, gezinme testleri kök `__tests__/` (src/app içine test koyma — rota olur).

## Ortam notları
- Bulut oturumunun ağı kısıtlı: npm, docs.expo.dev, Docker Hub, GitHub açık; expo.dev/api.expo.dev, supabase.com,
  fashn.ai ve Amazon ECR kapalı (30 Kasım 2026). Erişim gerekince kullanıcıdan onay iste.
- Docker daemon kendiliğinden çalışmıyor: `dockerd` arka planda başlatılır. Yerel Supabase için
  `SUPABASE_INTERNAL_IMAGE_REGISTRY=docker.io` gerekli.
- Kullanıcının bilgisayarına bağlantı yok; kullanıcı bağlarsa (Claude masaüstü uygulaması / Remote Control) kullanılabilir.

## Durum
- Aşama 0 bitti. Kullanıcı "her şeyi sen yap" dedi: PRD §8 soru 3–16'da öneriler karar oldu; soru 1–2 açık.
- Aşama 1 kodu bitti (testler yeşil); telefona kurulum için Expo hesabı + expo.dev ağ erişimi bekleniyor.
- 1 Aralık 2026: deneme üç katmanlı (fotoğraf + video "Döndür" + 3D model beta), haftalık stüdyo hakkı;
  PRD §6.4.1, MIMARI §6.3, MALIYET §1.1, YAPILACAKLAR Aşama 4B.
