import '../domain/food_model.dart';

const Map<String, String> _trFold = {
  'ı': 'i', 'İ': 'i', 'I': 'i',
  'ş': 's', 'Ş': 's',
  'ğ': 'g', 'Ğ': 'g',
  'ü': 'u', 'Ü': 'u',
  'ö': 'o', 'Ö': 'o',
  'ç': 'c', 'Ç': 'c',
};

/// Türkçe karakterleri ASCII karşılıklarına indirger ve küçük harfe çevirir;
/// böylece "çorba" araması "corba" veya "ÇORBA" ile de eşleşir.
String normalizeTr(String input) {
  var out = input;
  _trFold.forEach((k, v) => out = out.replaceAll(k, v));
  return out.toLowerCase();
}

/// Türk mutfağına özgü, sık aranan besin ve yemekler için standart
/// (USDA/bilinen mutfak referanslarına dayalı) 100g başına besin değerleri.
/// Arama akışında OpenFoodFacts'ten önce "Önerilen" bölümünde gösterilir.
class TurkishCoreFoods {
  TurkishCoreFoods._();

  static final List<FoodItem> all = _build();

  /// Türkçe karakter-duyarsız kısmi eşleşmeyle yerel veritabanında arar.
  static List<FoodItem> search(String query, {int limit = 8}) {
    final needle = normalizeTr(query.trim());
    if (needle.isEmpty) return const [];
    return all.where((f) => normalizeTr(f.name).contains(needle)).take(limit).toList();
  }

  static FoodItem _f(
    String id,
    String name, {
    required double kcal,
    required double protein,
    required double carb,
    required double fat,
    double fiber = 0,
    double sugar = 0,
    String? serving,
    double? servingGrams,
  }) =>
      FoodItem(
        id: 'tr_$id',
        name: name,
        caloriesPer100g: kcal,
        proteinPer100g: protein,
        carbsPer100g: carb,
        fatPer100g: fat,
        fiberPer100g: fiber,
        sugarPer100g: sugar,
        source: 'turkish_core',
        servingSizeText: serving,
        servingGrams: servingGrams,
      );

  static List<FoodItem> _build() => [
        // ---- Pilavlar ----
        _f('pilav_pirinc', 'Pirinç Pilavı', kcal: 130, protein: 2.4, carb: 28, fat: 1.0, fiber: 0.4, serving: '1 porsiyon (150g)', servingGrams: 150),
        _f('pilav_bulgur', 'Bulgur Pilavı', kcal: 125, protein: 3.7, carb: 25, fat: 1.5, fiber: 3.8, serving: '1 porsiyon (150g)', servingGrams: 150),
        _f('pilav_sehriyeli', 'Şehriyeli Pirinç Pilavı', kcal: 135, protein: 2.8, carb: 27, fat: 2.0, fiber: 0.5, serving: '1 porsiyon (150g)', servingGrams: 150),
        _f('pilav_nohutlu', 'Nohutlu Pilav', kcal: 150, protein: 5.0, carb: 27, fat: 2.5, fiber: 2.5, serving: '1 porsiyon (200g)', servingGrams: 200),
        _f('pilav_etli', 'Etli Pilav (Kuşbaşılı)', kcal: 180, protein: 7.5, carb: 24, fat: 5.5, fiber: 0.5, serving: '1 porsiyon (200g)', servingGrams: 200),
        _f('pilav_tavuklu', 'Tavuklu Pilav', kcal: 165, protein: 8.0, carb: 24, fat: 3.5, fiber: 0.5, serving: '1 porsiyon (200g)', servingGrams: 200),
        _f('pilav_ic', 'İç Pilav', kcal: 190, protein: 4.0, carb: 28, fat: 6.5, fiber: 1.0, serving: '1 porsiyon (150g)', servingGrams: 150),
        _f('pilav_kasarli_bulgur', 'Kaşarlı Bulgur Pilavı', kcal: 160, protein: 5.5, carb: 24, fat: 4.5, fiber: 3.5, serving: '1 porsiyon (150g)', servingGrams: 150),
        _f('pilav_mercimekli_bulgur', 'Mercimekli Bulgur Pilavı', kcal: 140, protein: 5.5, carb: 26, fat: 2.0, fiber: 4.5, serving: '1 porsiyon (150g)', servingGrams: 150),
        _f('pilav_domatesli_bulgur', 'Domatesli Bulgur Pilavı', kcal: 128, protein: 3.8, carb: 25, fat: 1.8, fiber: 4.0, serving: '1 porsiyon (150g)', servingGrams: 150),
        _f('pilav_perde', 'Perde Pilavı', kcal: 210, protein: 6.5, carb: 27, fat: 8.0, fiber: 0.8, serving: '1 porsiyon (200g)', servingGrams: 200),
        _f('pilav_kremali', 'Kremalı Pilav', kcal: 175, protein: 3.5, carb: 26, fat: 6.5, fiber: 0.5, serving: '1 porsiyon (150g)', servingGrams: 150),
        _f('pilav_havuclu', 'Havuçlu Pilav', kcal: 132, protein: 2.5, carb: 27, fat: 1.5, fiber: 1.2, serving: '1 porsiyon (150g)', servingGrams: 150),
        _f('pilav_patlicanli', 'Patlıcanlı Pilav', kcal: 140, protein: 2.8, carb: 26, fat: 3.0, fiber: 1.5, serving: '1 porsiyon (150g)', servingGrams: 150),
        _f('pilav_fistikli', 'Fıstıklı Pilav', kcal: 200, protein: 4.0, carb: 27, fat: 8.5, fiber: 1.0, serving: '1 porsiyon (150g)', servingGrams: 150),
        _f('pilav_kuru_soganli', 'Kuru Soğanlı Pilav', kcal: 130, protein: 2.5, carb: 27, fat: 1.5, fiber: 0.8, serving: '1 porsiyon (150g)', servingGrams: 150),
        _f('pilav_arpa_sehriye', 'Arpa Şehriyeli Pilav', kcal: 138, protein: 2.9, carb: 27, fat: 2.2, fiber: 0.6, serving: '1 porsiyon (150g)', servingGrams: 150),

        // ---- Çorbalar ----
        _f('corba_mercimek', 'Mercimek Çorbası', kcal: 55, protein: 3.0, carb: 8.5, fat: 1.2, fiber: 2.0, serving: '1 kase (250g)', servingGrams: 250),
        _f('corba_ezogelin', 'Ezogelin Çorbası', kcal: 60, protein: 3.2, carb: 9.0, fat: 1.5, fiber: 2.2, serving: '1 kase (250g)', servingGrams: 250),
        _f('corba_yayla', 'Yayla Çorbası', kcal: 50, protein: 2.5, carb: 5.5, fat: 2.0, fiber: 0.3, serving: '1 kase (250g)', servingGrams: 250),
        _f('corba_tarhana', 'Tarhana Çorbası', kcal: 58, protein: 2.8, carb: 8.0, fat: 1.8, fiber: 1.0, serving: '1 kase (250g)', servingGrams: 250),
        _f('corba_domates', 'Domates Çorbası', kcal: 40, protein: 1.2, carb: 6.5, fat: 1.2, fiber: 1.0, serving: '1 kase (250g)', servingGrams: 250),
        _f('corba_sehriyeli_yogurt', 'Şehriyeli Yoğurt Çorbası', kcal: 52, protein: 2.6, carb: 6.5, fat: 1.8, fiber: 0.2, serving: '1 kase (250g)', servingGrams: 250),
        _f('corba_dugun', 'Düğün Çorbası', kcal: 75, protein: 4.5, carb: 6.0, fat: 3.5, fiber: 0.2, serving: '1 kase (250g)', servingGrams: 250),
        _f('corba_iskembe', 'İşkembe Çorbası', kcal: 85, protein: 6.5, carb: 4.0, fat: 4.8, fiber: 0.1, serving: '1 kase (250g)', servingGrams: 250),
        _f('corba_tavuk_suyu', 'Tavuk Suyu Çorba (Şehriyeli)', kcal: 45, protein: 3.5, carb: 5.0, fat: 1.2, fiber: 0.2, serving: '1 kase (250g)', servingGrams: 250),
        _f('corba_et_suyu', 'Et Suyu Çorba', kcal: 35, protein: 3.0, carb: 2.5, fat: 1.4, fiber: 0.1, serving: '1 kase (250g)', servingGrams: 250),
        _f('corba_sebze', 'Sebze Çorbası', kcal: 38, protein: 1.5, carb: 6.0, fat: 1.0, fiber: 1.5, serving: '1 kase (250g)', servingGrams: 250),
        _f('corba_mantar', 'Kremalı Mantar Çorbası', kcal: 70, protein: 2.0, carb: 6.0, fat: 4.5, fiber: 0.8, serving: '1 kase (250g)', servingGrams: 250),
        _f('corba_havuc', 'Havuç Çorbası', kcal: 42, protein: 1.2, carb: 7.0, fat: 1.2, fiber: 1.8, serving: '1 kase (250g)', servingGrams: 250),
        _f('corba_yesil_mercimek', 'Yeşil Mercimek Çorbası', kcal: 56, protein: 3.4, carb: 8.8, fat: 1.0, fiber: 2.5, serving: '1 kase (250g)', servingGrams: 250),
        _f('corba_un', 'Un Çorbası', kcal: 60, protein: 1.8, carb: 8.0, fat: 2.5, fiber: 0.3, serving: '1 kase (250g)', servingGrams: 250),
        _f('corba_eriste', 'Erişte (Kesme) Çorbası', kcal: 48, protein: 2.2, carb: 7.5, fat: 1.2, fiber: 0.3, serving: '1 kase (250g)', servingGrams: 250),
        _f('corba_paca', 'Paça Çorbası', kcal: 95, protein: 8.0, carb: 1.0, fat: 6.5, serving: '1 kase (250g)', servingGrams: 250),
        _f('corba_terbiyeli', 'Terbiyeli Çorba', kcal: 55, protein: 3.0, carb: 5.5, fat: 2.2, fiber: 0.2, serving: '1 kase (250g)', servingGrams: 250),
        _f('corba_brokoli', 'Brokoli Çorbası', kcal: 40, protein: 2.2, carb: 5.0, fat: 1.5, fiber: 1.8, serving: '1 kase (250g)', servingGrams: 250),
        _f('corba_pancar', 'Pancar Çorbası', kcal: 42, protein: 1.5, carb: 8.0, fat: 0.8, fiber: 1.5, serving: '1 kase (250g)', servingGrams: 250),

        // ---- Ana yemekler ----
        _f('ana_kuru_fasulye', 'Kuru Fasulye', kcal: 120, protein: 7.0, carb: 16, fat: 3.2, fiber: 6.0, serving: '1 porsiyon (200g)', servingGrams: 200),
        _f('ana_nohut', 'Nohut Yemeği', kcal: 130, protein: 6.5, carb: 18, fat: 3.5, fiber: 5.5, serving: '1 porsiyon (200g)', servingGrams: 200),
        _f('ana_karniyarik', 'Karnıyarık', kcal: 140, protein: 5.0, carb: 9.0, fat: 9.5, fiber: 3.0, serving: '1 porsiyon (250g)', servingGrams: 250),
        _f('ana_imam_bayildi', 'İmam Bayıldı', kcal: 110, protein: 2.0, carb: 10, fat: 7.5, fiber: 3.5, serving: '1 porsiyon (250g)', servingGrams: 250),
        _f('ana_turlu', 'Türlü', kcal: 90, protein: 2.5, carb: 10, fat: 4.5, fiber: 3.0, serving: '1 porsiyon (250g)', servingGrams: 250),
        _f('ana_kapuska', 'Etli Kapuska', kcal: 105, protein: 5.5, carb: 8.0, fat: 5.5, fiber: 2.5, serving: '1 porsiyon (200g)', servingGrams: 200),
        _f('ana_kiymali_ispanak', 'Kıymalı Ispanak', kcal: 115, protein: 7.0, carb: 4.0, fat: 8.0, fiber: 2.5, serving: '1 porsiyon (200g)', servingGrams: 200),
        _f('ana_kiymali_patates', 'Kıymalı Patates', kcal: 130, protein: 6.0, carb: 13, fat: 6.0, fiber: 1.5, serving: '1 porsiyon (200g)', servingGrams: 200),
        _f('ana_fasulye_pilaki', 'Fasulye Pilaki', kcal: 115, protein: 5.5, carb: 14, fat: 4.0, fiber: 5.0, serving: '1 porsiyon (200g)', servingGrams: 200),
        _f('ana_zeytinyagli_taze_fasulye', 'Zeytinyağlı Taze Fasulye', kcal: 85, protein: 2.2, carb: 8.0, fat: 5.0, fiber: 3.5, serving: '1 porsiyon (200g)', servingGrams: 200),
        _f('ana_etli_taze_fasulye', 'Etli Taze Fasulye', kcal: 110, protein: 6.5, carb: 7.0, fat: 6.0, fiber: 3.0, serving: '1 porsiyon (200g)', servingGrams: 200),
        _f('ana_patlican_musakka', 'Patlıcan Musakka', kcal: 135, protein: 5.5, carb: 8.0, fat: 9.0, fiber: 2.5, serving: '1 porsiyon (200g)', servingGrams: 200),
        _f('ana_kabak_musakka', 'Kabak Musakka', kcal: 100, protein: 4.0, carb: 7.0, fat: 6.5, fiber: 1.8, serving: '1 porsiyon (200g)', servingGrams: 200),
        _f('ana_izmir_kofte', 'İzmir Köfte', kcal: 165, protein: 10, carb: 6.0, fat: 11, fiber: 0.8, serving: '1 porsiyon (200g)', servingGrams: 200),
        _f('ana_sulu_kofte', 'Sulu Köfte', kcal: 150, protein: 9.0, carb: 8.0, fat: 9.0, fiber: 1.0, serving: '1 porsiyon (200g)', servingGrams: 200),
        _f('ana_kadinbudu_kofte', 'Kadınbudu Köfte', kcal: 210, protein: 11, carb: 12, fat: 13, fiber: 0.7, serving: '4 adet (160g)', servingGrams: 160),
        _f('ana_icli_kofte', 'İçli Köfte', kcal: 230, protein: 8.5, carb: 30, fat: 8.5, fiber: 2.0, serving: '2 adet (140g)', servingGrams: 140),
        _f('ana_tavuk_sote', 'Tavuk Sote', kcal: 140, protein: 18, carb: 4.0, fat: 6.0, fiber: 0.8, serving: '1 porsiyon (200g)', servingGrams: 200),
        _f('ana_tavuk_sis', 'Tavuk Şiş', kcal: 165, protein: 24, carb: 1.0, fat: 7.0, fiber: 0.2, serving: '1 porsiyon (180g)', servingGrams: 180),
        _f('ana_kuzu_tandir', 'Kuzu Tandır', kcal: 250, protein: 22, carb: 0.5, fat: 18, serving: '1 porsiyon (180g)', servingGrams: 180),
        _f('ana_adana_kebap', 'Adana Kebap', kcal: 260, protein: 18, carb: 2.0, fat: 20, fiber: 0.3, serving: '1 porsiyon (150g)', servingGrams: 150),
        _f('ana_urfa_kebap', 'Urfa Kebap', kcal: 230, protein: 18, carb: 2.0, fat: 16, fiber: 0.2, serving: '1 porsiyon (150g)', servingGrams: 150),
        _f('ana_tavuk_doner', 'Tavuk Döner', kcal: 210, protein: 20, carb: 3.0, fat: 13, fiber: 0.2, serving: '1 porsiyon (150g)', servingGrams: 150),
        _f('ana_et_doner', 'Et Döner', kcal: 250, protein: 19, carb: 3.0, fat: 18, fiber: 0.2, serving: '1 porsiyon (150g)', servingGrams: 150),
        _f('ana_etli_biber_dolma', 'Etli Biber Dolma', kcal: 130, protein: 5.5, carb: 11, fat: 7.0, fiber: 2.0, serving: '3 adet (210g)', servingGrams: 210),
        _f('ana_etli_yaprak_sarma', 'Etli Yaprak Sarma', kcal: 155, protein: 6.0, carb: 14, fat: 8.5, fiber: 2.5, serving: '8 adet (200g)', servingGrams: 200),
        _f('ana_zeytinyagli_yaprak_sarma', 'Zeytinyağlı Yaprak Sarma', kcal: 160, protein: 3.0, carb: 20, fat: 8.0, fiber: 3.0, serving: '8 adet (200g)', servingGrams: 200),
        _f('ana_kisir', 'Kısır', kcal: 165, protein: 4.5, carb: 24, fat: 6.0, fiber: 4.5, serving: '1 porsiyon (150g)', servingGrams: 150),
        _f('ana_manti', 'Mantı', kcal: 195, protein: 8.0, carb: 25, fat: 7.0, fiber: 1.2, serving: '1 porsiyon (250g)', servingGrams: 250),
        _f('ana_lahmacun', 'Lahmacun', kcal: 235, protein: 10, carb: 30, fat: 8.5, fiber: 2.0, serving: '1 adet (130g)', servingGrams: 130),
        _f('ana_kasarli_kiymali_pide', 'Kaşarlı Kıymalı Pide', kcal: 260, protein: 12, carb: 32, fat: 9.5, fiber: 1.8, serving: '1 porsiyon (200g)', servingGrams: 200),
        _f('ana_izgara_kofte', 'Izgara Köfte', kcal: 220, protein: 19, carb: 3.0, fat: 15, fiber: 0.3, serving: '4 adet (160g)', servingGrams: 160),
        _f('ana_tas_kebabi', 'Tas Kebabı', kcal: 160, protein: 14, carb: 6.0, fat: 9.0, fiber: 1.0, serving: '1 porsiyon (200g)', servingGrams: 200),
        _f('ana_hunkar_begendi', 'Hünkar Beğendi', kcal: 175, protein: 8.0, carb: 8.0, fat: 12, fiber: 1.0, serving: '1 porsiyon (250g)', servingGrams: 250),
        _f('ana_bamya', 'Bamya Yemeği', kcal: 95, protein: 3.0, carb: 9.0, fat: 5.5, fiber: 3.2, serving: '1 porsiyon (200g)', servingGrams: 200),
        _f('ana_etli_bezelye', 'Etli Bezelye', kcal: 120, protein: 7.0, carb: 11, fat: 5.0, fiber: 4.5, serving: '1 porsiyon (200g)', servingGrams: 200),
        _f('ana_coban_kavurma', 'Çoban Kavurma', kcal: 210, protein: 16, carb: 4.0, fat: 15, fiber: 0.6, serving: '1 porsiyon (180g)', servingGrams: 180),

        // ---- Kahvaltılıklar ----
        _f('kahvalti_menemen', 'Menemen', kcal: 120, protein: 6.5, carb: 4.5, fat: 8.5, fiber: 1.0, serving: '1 porsiyon (200g)', servingGrams: 200),
        _f('kahvalti_sucuklu_yumurta', 'Sucuklu Yumurta', kcal: 220, protein: 14, carb: 1.5, fat: 18, fiber: 0.1, serving: '1 porsiyon (150g)', servingGrams: 150),
        _f('kahvalti_haslanmis_yumurta', 'Haşlanmış Yumurta', kcal: 155, protein: 13, carb: 1.1, fat: 11, serving: '1 adet (50g)', servingGrams: 50),
        _f('kahvalti_omlet', 'Omlet', kcal: 165, protein: 12, carb: 1.5, fat: 12.5, fiber: 0.1, serving: '2 yumurta (110g)', servingGrams: 110),
        _f('kahvalti_simit', 'Simit', kcal: 275, protein: 8.5, carb: 48, fat: 5.5, fiber: 2.0, serving: '1 adet (110g)', servingGrams: 110),
        _f('kahvalti_pogaca', 'Peynirli Poğaça', kcal: 320, protein: 8.0, carb: 38, fat: 15, fiber: 1.5, serving: '1 adet (80g)', servingGrams: 80),
        _f('kahvalti_acma', 'Açma', kcal: 340, protein: 7.5, carb: 42, fat: 16, fiber: 1.5, serving: '1 adet (90g)', servingGrams: 90),
        _f('kahvalti_su_boregi', 'Su Böreği', kcal: 260, protein: 9.0, carb: 22, fat: 15, fiber: 1.0, serving: '1 dilim (120g)', servingGrams: 120),
        _f('kahvalti_sigara_boregi', 'Sigara Böreği', kcal: 300, protein: 8.0, carb: 28, fat: 18, fiber: 1.2, serving: '3 adet (90g)', servingGrams: 90),
        _f('kahvalti_kol_boregi', 'Kol Böreği', kcal: 290, protein: 8.5, carb: 26, fat: 17, fiber: 1.0, serving: '1 dilim (100g)', servingGrams: 100),
        _f('kahvalti_peynirli_gozleme', 'Peynirli Gözleme', kcal: 240, protein: 8.0, carb: 28, fat: 10, fiber: 1.5, serving: '1 adet (150g)', servingGrams: 150),
        _f('kahvalti_patatesli_gozleme', 'Patatesli Gözleme', kcal: 210, protein: 5.0, carb: 30, fat: 8.0, fiber: 1.8, serving: '1 adet (150g)', servingGrams: 150),
        _f('kahvalti_kasarli_tost', 'Kaşarlı Tost', kcal: 290, protein: 12, carb: 30, fat: 14, fiber: 1.5, serving: '1 adet (120g)', servingGrams: 120),
        _f('kahvalti_bal', 'Bal', kcal: 304, protein: 0.3, carb: 82, fat: 0, sugar: 82, serving: '1 tatlı kaşığı (15g)', servingGrams: 15),
        _f('kahvalti_kaymak', 'Kaymak', kcal: 290, protein: 3.0, carb: 3.0, fat: 30, serving: '1 yemek kaşığı (25g)', servingGrams: 25),
        _f('kahvalti_siyah_zeytin', 'Siyah Zeytin', kcal: 235, protein: 1.0, carb: 6.0, fat: 22, fiber: 3.0, serving: '10 adet (30g)', servingGrams: 30),
        _f('kahvalti_yesil_zeytin', 'Yeşil Zeytin', kcal: 145, protein: 1.0, carb: 4.0, fat: 15, fiber: 2.5, serving: '10 adet (30g)', servingGrams: 30),
        _f('kahvalti_beyaz_peynir', 'Beyaz Peynir', kcal: 264, protein: 17, carb: 1.5, fat: 21, serving: '1 dilim (30g)', servingGrams: 30),
        _f('kahvalti_kasar_peyniri', 'Kaşar Peyniri', kcal: 375, protein: 25, carb: 1.5, fat: 30, serving: '1 dilim (30g)', servingGrams: 30),
        _f('kahvalti_tulum_peyniri', 'Tulum Peyniri', kcal: 320, protein: 20, carb: 1.0, fat: 26, serving: '1 dilim (30g)', servingGrams: 30),
        _f('kahvalti_kayisi_receli', 'Kayısı Reçeli', kcal: 250, protein: 0.4, carb: 62, fat: 0.1, fiber: 0.8, sugar: 58, serving: '1 tatlı kaşığı (15g)', servingGrams: 15),
        _f('kahvalti_visne_receli', 'Vişne Reçeli', kcal: 245, protein: 0.3, carb: 61, fat: 0.1, fiber: 0.6, sugar: 57, serving: '1 tatlı kaşığı (15g)', servingGrams: 15),
        _f('kahvalti_tahin', 'Tahin', kcal: 595, protein: 17, carb: 21, fat: 54, fiber: 9.0, serving: '1 yemek kaşığı (20g)', servingGrams: 20),
        _f('kahvalti_pekmez', 'Pekmez', kcal: 290, protein: 0.5, carb: 71, fat: 0.1, fiber: 0.5, sugar: 65, serving: '1 yemek kaşığı (20g)', servingGrams: 20),

        // ---- Süt ürünleri ----
        _f('sut_yogurt_tam_yagli', 'Yoğurt (Tam Yağlı)', kcal: 61, protein: 3.5, carb: 4.7, fat: 3.3, sugar: 4.7, serving: '1 kase (200g)', servingGrams: 200),
        _f('sut_yogurt_yagsiz', 'Yoğurt (Yağsız)', kcal: 37, protein: 4.0, carb: 4.5, fat: 0.2, sugar: 4.5, serving: '1 kase (200g)', servingGrams: 200),
        _f('sut_suzme_yogurt', 'Süzme Yoğurt', kcal: 97, protein: 9.0, carb: 3.6, fat: 5.0, sugar: 3.6, serving: '1 kase (200g)', servingGrams: 200),
        _f('sut_ayran', 'Ayran', kcal: 32, protein: 1.6, carb: 2.2, fat: 1.6, sugar: 2.2, serving: '1 bardak (250ml)', servingGrams: 250),
        _f('sut_tam_yagli_sut', 'Tam Yağlı Süt', kcal: 61, protein: 3.2, carb: 4.8, fat: 3.3, sugar: 4.8, serving: '1 bardak (200ml)', servingGrams: 200),
        _f('sut_yarim_yagli_sut', 'Yarım Yağlı Süt', kcal: 46, protein: 3.3, carb: 4.9, fat: 1.6, sugar: 4.9, serving: '1 bardak (200ml)', servingGrams: 200),
        _f('sut_kefir', 'Kefir', kcal: 55, protein: 3.3, carb: 4.5, fat: 2.5, sugar: 4.5, serving: '1 bardak (200ml)', servingGrams: 200),
        _f('sut_lor', 'Lor Peyniri', kcal: 174, protein: 13, carb: 3.0, fat: 12, serving: '2 yemek kaşığı (40g)', servingGrams: 40),
        _f('sut_cokelek', 'Çökelek', kcal: 98, protein: 15, carb: 3.5, fat: 2.5, serving: '2 yemek kaşığı (40g)', servingGrams: 40),
        _f('sut_labne', 'Labne', kcal: 210, protein: 6.0, carb: 4.0, fat: 19, serving: '2 yemek kaşığı (40g)', servingGrams: 40),
        _f('sut_krema', 'Krema', kcal: 340, protein: 2.5, carb: 3.0, fat: 36, serving: '1 yemek kaşığı (20g)', servingGrams: 20),
        _f('sut_dondurma', 'Dondurma (Kaymaklı)', kcal: 210, protein: 3.5, carb: 24, fat: 11, sugar: 21, serving: '1 top (60g)', servingGrams: 60),

        // ---- Meyve / Sebze ----
        _f('meyve_elma', 'Elma', kcal: 52, protein: 0.3, carb: 14, fat: 0.2, fiber: 2.4, sugar: 10, serving: '1 orta boy (180g)', servingGrams: 180),
        _f('meyve_muz', 'Muz', kcal: 89, protein: 1.1, carb: 23, fat: 0.3, fiber: 2.6, sugar: 12, serving: '1 orta boy (118g)', servingGrams: 118),
        _f('meyve_portakal', 'Portakal', kcal: 47, protein: 0.9, carb: 12, fat: 0.1, fiber: 2.4, sugar: 9, serving: '1 orta boy (180g)', servingGrams: 180),
        _f('meyve_mandalina', 'Mandalina', kcal: 53, protein: 0.8, carb: 13, fat: 0.3, fiber: 1.8, sugar: 10, serving: '1 adet (100g)', servingGrams: 100),
        _f('meyve_uzum', 'Üzüm', kcal: 69, protein: 0.7, carb: 18, fat: 0.2, fiber: 0.9, sugar: 16, serving: '1 salkım (100g)', servingGrams: 100),
        _f('meyve_cilek', 'Çilek', kcal: 32, protein: 0.7, carb: 7.7, fat: 0.3, fiber: 2.0, sugar: 4.9, serving: '1 su bardağı (150g)', servingGrams: 150),
        _f('meyve_karpuz', 'Karpuz', kcal: 30, protein: 0.6, carb: 7.6, fat: 0.2, fiber: 0.4, sugar: 6.2, serving: '1 dilim (280g)', servingGrams: 280),
        _f('meyve_kavun', 'Kavun', kcal: 34, protein: 0.8, carb: 8.2, fat: 0.2, fiber: 0.9, sugar: 7.9, serving: '1 dilim (200g)', servingGrams: 200),
        _f('meyve_seftali', 'Şeftali', kcal: 39, protein: 0.9, carb: 9.5, fat: 0.3, fiber: 1.5, sugar: 8.4, serving: '1 adet (150g)', servingGrams: 150),
        _f('meyve_kayisi', 'Kayısı', kcal: 48, protein: 1.4, carb: 11, fat: 0.4, fiber: 2.0, sugar: 9.2, serving: '3 adet (110g)', servingGrams: 110),
        _f('meyve_taze_incir', 'Taze İncir', kcal: 74, protein: 0.8, carb: 19, fat: 0.3, fiber: 2.9, sugar: 16, serving: '2 adet (100g)', servingGrams: 100),
        _f('meyve_nar', 'Nar', kcal: 83, protein: 1.7, carb: 19, fat: 1.2, fiber: 4.0, sugar: 14, serving: '1 su bardağı tane (170g)', servingGrams: 170),
        _f('meyve_armut', 'Armut', kcal: 57, protein: 0.4, carb: 15, fat: 0.1, fiber: 3.1, sugar: 10, serving: '1 orta boy (180g)', servingGrams: 180),
        _f('meyve_kiraz', 'Kiraz', kcal: 63, protein: 1.1, carb: 16, fat: 0.2, fiber: 2.1, sugar: 13, serving: '1 su bardağı (140g)', servingGrams: 140),
        _f('meyve_visne', 'Vişne', kcal: 50, protein: 1.0, carb: 12, fat: 0.3, fiber: 1.6, sugar: 9, serving: '1 su bardağı (140g)', servingGrams: 140),
        _f('meyve_erik', 'Erik', kcal: 46, protein: 0.7, carb: 11, fat: 0.3, fiber: 1.4, sugar: 9.9, serving: '2 adet (110g)', servingGrams: 110),
        _f('meyve_ayva', 'Ayva', kcal: 57, protein: 0.4, carb: 15, fat: 0.1, fiber: 1.9, sugar: 12, serving: '1 adet (150g)', servingGrams: 150),
        _f('meyve_kivi', 'Kivi', kcal: 61, protein: 1.1, carb: 15, fat: 0.5, fiber: 3.0, sugar: 9, serving: '1 adet (75g)', servingGrams: 75),
        _f('meyve_greyfurt', 'Greyfurt', kcal: 42, protein: 0.8, carb: 11, fat: 0.1, fiber: 1.6, sugar: 7, serving: '1/2 adet (120g)', servingGrams: 120),
        _f('meyve_limon', 'Limon', kcal: 29, protein: 1.1, carb: 9.3, fat: 0.3, fiber: 2.8, sugar: 2.5, serving: '1 adet (60g)', servingGrams: 60),
        _f('sebze_domates', 'Domates', kcal: 18, protein: 0.9, carb: 3.9, fat: 0.2, fiber: 1.2, sugar: 2.6, serving: '1 orta boy (120g)', servingGrams: 120),
        _f('sebze_salatalik', 'Salatalık', kcal: 15, protein: 0.7, carb: 3.6, fat: 0.1, fiber: 0.5, sugar: 1.7, serving: '1 orta boy (120g)', servingGrams: 120),
        _f('sebze_yesil_biber', 'Yeşil Biber', kcal: 20, protein: 0.9, carb: 4.6, fat: 0.2, fiber: 1.7, sugar: 2.4, serving: '1 adet (100g)', servingGrams: 100),
        _f('sebze_patlican', 'Patlıcan', kcal: 25, protein: 1.0, carb: 6.0, fat: 0.2, fiber: 3.0, sugar: 3.5, serving: '1 orta boy (200g)', servingGrams: 200),
        _f('sebze_kabak', 'Kabak', kcal: 17, protein: 1.2, carb: 3.1, fat: 0.3, fiber: 1.0, sugar: 2.5, serving: '1 orta boy (200g)', servingGrams: 200),
        _f('sebze_ispanak', 'Ispanak', kcal: 23, protein: 2.9, carb: 3.6, fat: 0.4, fiber: 2.2, sugar: 0.4, serving: '1 su bardağı çiğ (30g)', servingGrams: 30),
        _f('sebze_marul', 'Marul', kcal: 15, protein: 1.4, carb: 2.9, fat: 0.2, fiber: 1.3, sugar: 0.8, serving: '1 su bardağı (55g)', servingGrams: 55),
        _f('sebze_havuc', 'Havuç', kcal: 41, protein: 0.9, carb: 10, fat: 0.2, fiber: 2.8, sugar: 4.7, serving: '1 orta boy (60g)', servingGrams: 60),
        _f('sebze_patates', 'Patates', kcal: 77, protein: 2.0, carb: 17, fat: 0.1, fiber: 2.2, sugar: 0.8, serving: '1 orta boy (170g)', servingGrams: 170),
        _f('sebze_sogan', 'Soğan', kcal: 40, protein: 1.1, carb: 9.3, fat: 0.1, fiber: 1.7, sugar: 4.2, serving: '1 orta boy (110g)', servingGrams: 110),
        _f('sebze_sarimsak', 'Sarımsak', kcal: 149, protein: 6.4, carb: 33, fat: 0.5, fiber: 2.1, sugar: 1.0, serving: '1 diş (3g)', servingGrams: 3),
        _f('sebze_brokoli', 'Brokoli', kcal: 34, protein: 2.8, carb: 6.6, fat: 0.4, fiber: 2.6, sugar: 1.7, serving: '1 su bardağı (90g)', servingGrams: 90),

        // ---- Atıştırmalıklar ----
        _f('atistir_findik', 'Fındık', kcal: 628, protein: 15, carb: 17, fat: 61, fiber: 9.7, serving: '1 avuç (30g)', servingGrams: 30),
        _f('atistir_ceviz', 'Ceviz', kcal: 654, protein: 15, carb: 14, fat: 65, fiber: 6.7, serving: '1 avuç (30g)', servingGrams: 30),
        _f('atistir_badem', 'Badem', kcal: 579, protein: 21, carb: 22, fat: 50, fiber: 12.5, serving: '1 avuç (30g)', servingGrams: 30),
        _f('atistir_antep_fistigi', 'Antep Fıstığı', kcal: 560, protein: 20, carb: 28, fat: 45, fiber: 10, serving: '1 avuç (30g)', servingGrams: 30),
        _f('atistir_yer_fistigi', 'Yer Fıstığı', kcal: 567, protein: 26, carb: 16, fat: 49, fiber: 8.5, serving: '1 avuç (30g)', servingGrams: 30),
        _f('atistir_kaju', 'Kaju', kcal: 553, protein: 18, carb: 30, fat: 44, fiber: 3.3, serving: '1 avuç (30g)', servingGrams: 30),
        _f('atistir_kuru_kayisi', 'Kuru Kayısı', kcal: 241, protein: 3.4, carb: 63, fat: 0.5, fiber: 7.3, sugar: 53, serving: '5 adet (40g)', servingGrams: 40),
        _f('atistir_kuru_incir', 'Kuru İncir', kcal: 249, protein: 3.3, carb: 64, fat: 0.9, fiber: 9.8, sugar: 48, serving: '3 adet (45g)', servingGrams: 45),
        _f('atistir_kuru_uzum', 'Kuru Üzüm', kcal: 299, protein: 3.1, carb: 79, fat: 0.5, fiber: 3.7, sugar: 59, serving: '1 avuç (30g)', servingGrams: 30),
        _f('atistir_hurma', 'Hurma', kcal: 277, protein: 1.8, carb: 75, fat: 0.2, fiber: 6.7, sugar: 63, serving: '3 adet (25g)', servingGrams: 25),
        _f('atistir_baklava', 'Baklava', kcal: 430, protein: 6.5, carb: 45, fat: 26, fiber: 1.5, sugar: 30, serving: '1 dilim (50g)', servingGrams: 50),
        _f('atistir_kunefe', 'Künefe', kcal: 320, protein: 7.0, carb: 38, fat: 15, sugar: 25, serving: '1 porsiyon (150g)', servingGrams: 150),
        _f('atistir_sutlac', 'Sütlaç', kcal: 130, protein: 3.5, carb: 20, fat: 4.0, sugar: 15, serving: '1 kase (150g)', servingGrams: 150),
        _f('atistir_kazandibi', 'Kazandibi', kcal: 180, protein: 4.5, carb: 25, fat: 7.0, sugar: 20, serving: '1 porsiyon (120g)', servingGrams: 120),
        _f('atistir_revani', 'Revani', kcal: 350, protein: 4.0, carb: 55, fat: 13, sugar: 38, serving: '1 dilim (80g)', servingGrams: 80),
        _f('atistir_lokma', 'Lokma', kcal: 340, protein: 4.5, carb: 48, fat: 15, sugar: 30, serving: '5 adet (100g)', servingGrams: 100),
        _f('atistir_tahin_helvasi', 'Tahin Helvası', kcal: 520, protein: 12, carb: 48, fat: 32, fiber: 4.0, sugar: 40, serving: '1 dilim (40g)', servingGrams: 40),
        _f('atistir_lokum', 'Lokum', kcal: 330, protein: 0.5, carb: 80, fat: 0.2, sugar: 65, serving: '3 adet (30g)', servingGrams: 30),
        _f('atistir_kraker', 'Kraker', kcal: 460, protein: 9.0, carb: 65, fat: 18, fiber: 3.0, serving: '1 paket (35g)', servingGrams: 35),
        _f('atistir_kuru_pasta', 'Kuru Pasta (Çay Kurabiyesi)', kcal: 480, protein: 6.0, carb: 60, fat: 24, sugar: 25, serving: '3 adet (30g)', servingGrams: 30),
      ];
}
