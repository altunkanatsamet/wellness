/// 100g başına besin değerleri (OpenFoodFacts veya manuel giriş kaynaklı).
class FoodItem {
  final String id;
  final String name;
  final String? brand;
  final String? barcode;
  final double caloriesPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatPer100g;
  final double fiberPer100g;
  final double sugarPer100g;
  final Map<String, double> micronutrientsPer100g; // ör: {'vitaminC': 12.0, 'iron': 1.2}
  final String source; // 'openfoodfacts' | 'manual'
  final String? imageUrl;

  /// Bir porsiyonun gram karşılığı (OpenFoodFacts `serving_quantity`), varsa.
  final double? servingGrams;

  /// Porsiyon açıklaması (ör. "1/2 bardak kuru (40g)"), varsa.
  final String? servingSizeText;

  /// İnsan-okunur besin etiketleri (ör. "Vegan", "Yüksek Lif").
  final List<String> labels;

  FoodItem({
    required this.id,
    required this.name,
    this.brand,
    this.barcode,
    required this.caloriesPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatPer100g,
    this.fiberPer100g = 0,
    this.sugarPer100g = 0,
    this.micronutrientsPer100g = const {},
    this.source = 'manual',
    this.imageUrl,
    this.servingGrams,
    this.servingSizeText,
    this.labels = const [],
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'brand': brand,
        'barcode': barcode,
        'caloriesPer100g': caloriesPer100g,
        'proteinPer100g': proteinPer100g,
        'carbsPer100g': carbsPer100g,
        'fatPer100g': fatPer100g,
        'fiberPer100g': fiberPer100g,
        'sugarPer100g': sugarPer100g,
        'micronutrientsPer100g': micronutrientsPer100g,
        'source': source,
        'imageUrl': imageUrl,
        'servingGrams': servingGrams,
        'servingSizeText': servingSizeText,
        'labels': labels,
      };

  factory FoodItem.fromMap(Map map) => FoodItem(
        id: map['id'] as String,
        name: map['name'] as String,
        brand: map['brand'] as String?,
        barcode: map['barcode'] as String?,
        caloriesPer100g: (map['caloriesPer100g'] as num).toDouble(),
        proteinPer100g: (map['proteinPer100g'] as num).toDouble(),
        carbsPer100g: (map['carbsPer100g'] as num).toDouble(),
        fatPer100g: (map['fatPer100g'] as num).toDouble(),
        fiberPer100g: (map['fiberPer100g'] as num?)?.toDouble() ?? 0,
        sugarPer100g: (map['sugarPer100g'] as num?)?.toDouble() ?? 0,
        micronutrientsPer100g: (map['micronutrientsPer100g'] as Map? ?? {})
            .map((k, v) => MapEntry(k as String, (v as num).toDouble())),
        source: map['source'] as String? ?? 'manual',
        imageUrl: map['imageUrl'] as String?,
        servingGrams: (map['servingGrams'] as num?)?.toDouble(),
        servingSizeText: map['servingSizeText'] as String?,
        labels: (map['labels'] as List? ?? []).map((e) => e.toString()).toList(),
      );

  /// OpenFoodFacts etiket tag'lerini ("en:vegan" gibi) insan-okunur TR karşılığına
  /// çevirir. Tanınmayan tag'ler atlanır.
  static const Map<String, String> _labelTr = {
    'vegan': 'Vegan',
    'vegetarian': 'Vejetaryen',
    'gluten-free': 'Glutensiz',
    'organic': 'Organik',
    'high-fiber': 'Yüksek Lif',
    'high-fibres': 'Yüksek Lif',
    'high-proteins': 'Yüksek Protein',
    'low-fat': 'Az Yağlı',
    'no-sugar': 'Şekersiz',
    'no-sugars': 'Şekersiz',
    'low-sugar': 'Az Şekerli',
    'palm-oil-free': 'Palm Yağsız',
  };

  static List<String> _labelsFrom(List? tags) {
    if (tags == null) return const [];
    final out = <String>[];
    for (final t in tags) {
      final slug = t.toString().split(':').last;
      final tr = _labelTr[slug];
      if (tr != null && !out.contains(tr)) out.add(tr);
      if (out.length >= 2) break;
    }
    return out;
  }

  /// OpenFoodFacts bazı ürünlerde sayısal alanları ("serving_quantity",
  /// nutriment değerleri) string olarak döndürür (ör. "40" yerine 40).
  /// Bu yüzden doğrudan `as num?` cast'i güvenli değildir; hem num hem
  /// string girdileri toparlayan bu yardımcı üzerinden okunur.
  static num? _numOrParse(dynamic v) {
    if (v == null) return null;
    if (v is num) return v;
    if (v is String) return num.tryParse(v.replaceAll(',', '.').trim());
    return null;
  }

  /// OpenFoodFacts /api/v2/product/{barcode}.json yanıtından FoodItem oluşturur.
  factory FoodItem.fromOpenFoodFacts(Map json, {required String fallbackId}) {
    final product = json['product'] as Map? ?? {};
    final nutriments = product['nutriments'] as Map? ?? {};
    double read(String key) => _numOrParse(nutriments[key])?.toDouble() ?? 0;

    final servingQ = _numOrParse(product['serving_quantity'])?.toDouble();
    final servingText = (product['serving_size'] as String?)?.trim();

    return FoodItem(
      id: (product['code'] as String?) ?? fallbackId,
      name: (product['product_name'] as String?)?.trim().isNotEmpty == true
          ? product['product_name'] as String
          : 'Bilinmeyen ürün',
      brand: product['brands'] as String?,
      barcode: product['code'] as String?,
      caloriesPer100g: read('energy-kcal_100g'),
      proteinPer100g: read('proteins_100g'),
      carbsPer100g: read('carbohydrates_100g'),
      fatPer100g: read('fat_100g'),
      fiberPer100g: read('fiber_100g'),
      sugarPer100g: read('sugars_100g'),
      micronutrientsPer100g: {
        if (nutriments['vitamin-c_100g'] != null) 'vitaminC': read('vitamin-c_100g'),
        if (nutriments['iron_100g'] != null) 'iron': read('iron_100g'),
        if (nutriments['calcium_100g'] != null) 'calcium': read('calcium_100g'),
        if (nutriments['sodium_100g'] != null) 'sodium': read('sodium_100g'),
      },
      source: 'openfoodfacts',
      imageUrl: product['image_front_small_url'] as String?,
      servingGrams: servingQ != null && servingQ > 0 ? servingQ : null,
      servingSizeText: servingText != null && servingText.isNotEmpty ? servingText : null,
      labels: _labelsFrom((product['labels_tags'] as List?) ?? (product['categories_tags'] as List?)),
    );
  }
}

enum MealType { breakfast, lunch, dinner, snack }

class MealEntry {
  final String id;
  final DateTime dateTime;
  final MealType type;
  final FoodItem food;
  final double grams;

  MealEntry({required this.id, required this.dateTime, required this.type, required this.food, required this.grams});

  double get calories => food.caloriesPer100g * grams / 100;
  double get protein => food.proteinPer100g * grams / 100;
  double get carbs => food.carbsPer100g * grams / 100;
  double get fat => food.fatPer100g * grams / 100;
  double get fiber => food.fiberPer100g * grams / 100;

  Map<String, dynamic> toMap() => {
        'id': id,
        'dateTime': dateTime.toIso8601String(),
        'type': type.name,
        'food': food.toMap(),
        'grams': grams,
      };

  factory MealEntry.fromMap(Map map) => MealEntry(
        id: map['id'] as String,
        dateTime: DateTime.parse(map['dateTime'] as String),
        type: MealType.values.byName(map['type'] as String),
        food: FoodItem.fromMap(map['food'] as Map),
        grams: (map['grams'] as num).toDouble(),
      );
}
