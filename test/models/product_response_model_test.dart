import 'package:flutter_test/flutter_test.dart';
import 'package:urun_listeleme/models/product_response_model.dart';

void main() {
  group('ProductResponseModel Testleri', () {
    final productJson = <String, dynamic>{
      'id': 1,
      'title': 'Test Ürünü',
      'description': 'Test açıklaması',
      'category': 'beauty',
      'price': 100,
      'discountPercentage': 10,
      'rating': 4.5,
      'stock': 20,
      'thumbnail': 'https://example.com/thumbnail.png',
      'images': <String>[],
    };

    test('API yanıtı doğru şekilde modele dönüştürülmeli', () {
      final response = ProductResponseModel.fromJson({
        'products': [productJson],
        'total': 100,
        'skip': 0,
        'limit': 20,
      });

      expect(response.products.length, 1);
      expect(response.products.first.id, 1);
      expect(response.total, 100);
      expect(response.skip, 0);
      expect(response.limit, 20);
    });

    test('Daha fazla ürün varsa hasMore true dönmeli', () {
      final response = ProductResponseModel.fromJson({
        'products': List.generate(20, (_) => productJson),
        'total': 100,
        'skip': 0,
        'limit': 20,
      });

      expect(response.hasMore, isTrue);
    });

    test('Tüm ürünler yüklenmişse hasMore false dönmeli', () {
      final response = ProductResponseModel.fromJson({
        'products': List.generate(20, (_) => productJson),
        'total': 100,
        'skip': 80,
        'limit': 20,
      });

      expect(response.hasMore, isFalse);
    });

    test('Boş ürün listesi doğru şekilde işlenmeli', () {
      final response = ProductResponseModel.fromJson({
        'products': [],
        'total': 0,
        'skip': 0,
        'limit': 20,
      });

      expect(response.products, isEmpty);
      expect(response.hasMore, isFalse);
    });

    test('Son sayfada 20 üründen az ürün varsa hasMore false dönmeli', () {
      final response = ProductResponseModel.fromJson({
        'products': List.generate(5, (_) => productJson),
        'total': 45,
        'skip': 40,
        'limit': 20,
      });

      expect(response.hasMore, isFalse);
    });
  });
}
