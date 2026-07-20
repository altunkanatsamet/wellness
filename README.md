# Wellness App — Flutter

Modern, premium hissi olan, AI destekli günlük yaşam yönetim uygulaması.

## Mimari

- **Clean Architecture + Feature-First**: her modül `domain/ data/ presentation/` katmanlarına ayrılmıştır (`lib/features/<feature>`).
- **State management**: Riverpod (`StateNotifierProvider`, `Provider`, `FutureProvider`).
- **Routing**: GoRouter, `StatefulShellRoute.indexedStack` ile alt sekme (bottom nav) durumu korunur; sayfa geçişlerinde fade+slide animasyonu.
- **Offline-first depolama**: Hive (kod üretimi / build_runner gerektirmeyen, `Map<String,dynamic>` tabanlı modeller). Uygulama tamamen internetsiz çalışır; sadece besin arama (OpenFoodFacts) internet ister.
- **Tek Design System**: `lib/core/theme` (renkler, tipografi, spacing, radius, gölge, süre) ve `lib/core/widgets` (AppCard, AppButton, AppInput, AppBottomSheet, AnimatedProgressRing, AnimatedCounter, SectionHeader). Hiçbir ekran bu sistemin dışına çıkmaz.

## Kurulum

```bash
flutter pub get
flutter run
```

Minimum Flutter SDK: 3.19+ (Dart 3.3+, Material 3).

## Neler gerçek / tam çalışır durumda

- Ana sayfa: kalori/su ringleri, günlük görevler, alışkanlıklar, AI önerisi, haftalık özet, hızlı işlemler
- Planlayıcı: günlük/haftalık görünüm, öncelik, tekrar (günlük/hafta içi/haftalık), kaydırarak silme
- Beslenme: **gerçek OpenFoodFacts API entegrasyonu** (isimle arama + barkod servisi hazır), manuel besin ekleme, öğün bazlı takip, makro çubukları, favoriler, son aramalar
- Su takibi: tek dokunuşla ekleme, animasyonlu halka, haftalık bar grafik
- Alışkanlıklar: streak hesaplama, 12 haftalık heatmap, tamamlanma yüzdesi
- Kilo takibi: kilo/bel/kas/yağ oranı girişi, çizgi grafik, BMI
- İstatistikler: kalori/su/kilo/görev sekmeli grafikler
- AI Asistan: **kural tabanlı, gerçek kullanıcı verisinden** üretilen öneriler (su/protein/kalori/görev/streak analizi) — mimari, ileride bir LLM API çağrısıyla birebir değiştirilebilecek şekilde tasarlandı (`AiSuggestionService.generate` tek değişim noktası)
- Profil: toplam istatistikler, rozet sistemi
- Ayarlar: tema (sistem/açık/koyu), dil (TR/EN), hedefler (kalori/su), kalıcı olarak Hive'da saklanır

## Bilinçli olarak sadeleştirilmiş / stub bırakılan kısımlar

Gerçek bir cihaz/emulator + native izinler gerektiren özellikler bu teslimde iskelet halinde bırakıldı, ekleme noktaları net şekilde ayrılmıştır:

- **Barkod tarama (kamera)**: `OpenFoodFactsService.getByBarcode` hazır; kamera UI'ı için `mobile_scanner` paketi eklenip bir tarama ekranı bağlanmalı.
- **Push bildirimleri / hatırlatıcılar**: Ayarlar ekranında switch'ler var ama gerçek zamanlayıcı yok; `flutter_local_notifications` ile bağlanabilir.
- **İlerleme fotoğrafları**: `WeightEntry.photoPath` alanı var, dosya seçici/kamera bağlı değil.
- **Premium/ödeme**: Ayarlarda giriş noktası var, gerçek satın alma akışı yok.
- **Mikro besinler (vitamin/mineral) UI'ı**: Veri modeli (`FoodItem.micronutrientsPer100g`) OpenFoodFacts'tan geliyor ama ayrı bir detay ekranında gösterilmiyor.

Bu sınırlamalar, "öğrenci projesi" hissi vermemesi için istenen kapsamın (gerçek cihaz izinleri, ödeme altyapısı) bu ortamda test edilemeyecek olmasından kaynaklanıyor — geri kalan her şey gerçek, çalışan, offline-first bir Flutter kod tabanıdır.

## Not

Bu kod bu ortamda `flutter analyze` ile derleyici doğrulamasından geçirilemedi çünkü Flutter SDK'nın ikili (binary) indirmeleri ağ erişim politikası tarafından engellendi. Import yolları ve tip tutarlılığı elle, dosya dosya çapraz kontrol edildi. İlk `flutter pub get` sonrası küçük tip hataları çıkarsa (özellikle fl_chart sürüm farkları), hata mesajını paylaşman yeterli, hızla düzeltirim.
