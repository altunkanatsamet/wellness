import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../domain/food_model.dart';

/// Bağlantı kurulamadığında (zaman aşımı veya soket hatası) fırlatılır.
/// UI bunu "sonuç yok" durumundan ayırt edip farklı bir mesaj gösterebilir.
class OpenFoodFactsConnectionException implements Exception {
  const OpenFoodFactsConnectionException();
}

/// Gerçek OpenFoodFacts entegrasyonu. Barkod sorgusu ve isimle arama destekler.
/// API dokümantasyonu: https://world.openfoodfacts.org/data
class OpenFoodFactsService {
  static const String _base = 'https://world.openfoodfacts.org';
  static const Duration _timeout = Duration(seconds: 14);
  static const Duration _retryDelay = Duration(milliseconds: 500);

  /// Barkod ile ürün sorgular.
  Future<FoodItem?> getByBarcode(String barcode) async {
    final uri = Uri.parse('$_base/api/v2/product/$barcode.json');
    final json = await _getJson(uri);
    if (json['status'] != 1) return null;
    return FoodItem.fromOpenFoodFacts(json, fallbackId: barcode);
  }

  /// İsimle besin arama (arama endpoint'i).
  Future<List<FoodItem>> search(String query, {int pageSize = 20}) async {
    if (query.trim().isEmpty) return [];
    final uri = Uri.parse(
      '$_base/cgi/search.pl?search_terms=${Uri.encodeQueryComponent(query)}'
      '&search_simple=1&action=process&json=1&page_size=$pageSize'
      '&fields=code,product_name,brands,nutriments,image_front_small_url,serving_quantity,serving_size,labels_tags,categories_tags',
    );
    final json = await _getJson(uri);
    final products = (json['products'] as List? ?? []);
    final results = <FoodItem>[];
    for (final p in products) {
      try {
        final food = FoodItem.fromOpenFoodFacts({'product': p, 'status': 1}, fallbackId: p['code']?.toString() ?? '');
        if (food.name != 'Bilinmeyen ürün' && food.caloriesPer100g > 0) results.add(food);
      } catch (_) {
        // Tek bir üründeki bozuk/beklenmeyen veri tipi (ör. sayısal alanın
        // string gelmesi) tüm arama sonucunu düşürmesin; sadece o ürün atlanır.
      }
    }
    return results;
  }

  /// [uri]'ye istek atar; bağlantı/zaman aşımı hatalarında bir kez, kısa bir
  /// bekleme sonrası otomatik olarak tekrar dener.
  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    for (var attempt = 0; ; attempt++) {
      try {
        final res = await http.get(uri).timeout(_timeout);
        if (res.statusCode != 200) return {};
        return jsonDecode(res.body) as Map<String, dynamic>;
      } on SocketException {
        if (attempt >= 1) throw const OpenFoodFactsConnectionException();
        await Future.delayed(_retryDelay);
      } on TimeoutException {
        if (attempt >= 1) throw const OpenFoodFactsConnectionException();
        await Future.delayed(_retryDelay);
      }
    }
  }
}
