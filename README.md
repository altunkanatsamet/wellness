# Vitalis

Beslenme, su, alışkanlık, kilo ve görev takibini tek yerde toplayan, internetsiz çalışabilen (offline-first) bir Flutter yaşam yönetimi uygulaması.

## Ne yapıyor

- **Ana sayfa:** kalori ve su halkaları, günlük görevler, alışkanlıklar, yapay zeka önerisi, haftalık özet.
- **Beslenme:** OpenFoodFacts API ile besin arama, manuel besin ekleme, öğün bazlı takip, makro çubukları, favoriler ve son aramalar. Barkod servisi (`getByBarcode`) hazır, kamera ile tarama arayüzü henüz yok.
- **Su takibi:** tek dokunuşla ekleme, animasyonlu halka, haftalık grafik.
- **Alışkanlıklar:** seri (streak) hesabı, 12 haftalık ısı haritası, tamamlanma yüzdesi.
- **Planlayıcı:** günlük/haftalık görünüm, öncelik ve tekrar seçenekleri, kaydırarak silme.
- **Kilo takibi:** kilo, bel, kas ve yağ oranı girişi, çizgi grafik, BMI.
- **İstatistikler:** kalori, su, kilo ve görev grafikleri.
- **AI asistan:** kullanıcının kendi verisinden kural tabanlı öneriler üretir. Sohbet için Gemini kullanılabilir; çağrı uygulamadan değil, `cloudflare_proxy` altındaki Cloudflare Worker üzerinden yapılır, böylece API anahtarı uygulamada tutulmaz. Proxy yapılandırılmamışsa sohbet kural tabanlı motora döner.
- **Profil ve ayarlar:** rozetler, tema (sistem/açık/koyu), dil (TR/EN), kalori ve su hedefleri.

Bilinçli olarak eksik bırakılanlar: barkod kamera ekranı, bildirimler/hatırlatıcılar, ilerleme fotoğrafı ekleme, ödeme akışı ve mikro besin detay ekranı.

## Teknolojiler

- Flutter (Dart 3.3+, Material 3)
- Riverpod (durum yönetimi), GoRouter (yönlendirme)
- Hive (yerel, offline-first depolama), shared_preferences
- OpenFoodFacts API (`http`)
- fl_chart (grafikler), google_fonts, flutter_staggered_animations
- Cloudflare Worker (TypeScript) + Gemini 2.5 Flash (isteğe bağlı sohbet proxy'si)

## Ekran görüntüleri

Depoda henüz ekran görüntüsü bulunmuyor.

## Kurulum / Çalıştırma

```bash
flutter pub get
flutter run
```

İsteğe bağlı sohbet proxy'si için `cloudflare_proxy/README.md` dosyasındaki adımları izleyin (`npm install`, `npx wrangler deploy`). Worker adresi `--dart-define=CHAT_PROXY_URL=...` ile verilebilir. Gemini anahtarı yalnızca Cloudflare secret olarak girilir, depoya yazılmaz.

## Proje yapısı

```
lib/
  app/               uygulama kabuğu ve yönlendirme
  core/              tema, ortak widget'lar, yardımcılar, yapılandırma
  features/
    ai_assistant/    öneriler ve sohbet
    habits/  home/  nutrition/  planner/  profile/
    settings/  stats/  water/  weight/  premium/  auth/
  shared/            ortak provider'lar, Hive kutuları, metinler
cloudflare_proxy/    Gemini için Cloudflare Worker
assets/icon/         uygulama ikonları
```

Her özellik `domain / data / presentation` katmanlarına ayrılmıştır.

---

Geliştirici: [Samet Altunkanat](https://sametaltunkanat.me)
