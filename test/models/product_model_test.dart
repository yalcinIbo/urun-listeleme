import 'package:flutter_test/flutter_test.dart';
import 'package:urun_listeleme/models/product_model.dart';

void main() {
  group('ProductModel Testleri', () {
    final json = <String, dynamic>{
      'id': 1,
      'title': 'Test Ürünü',
      'description': 'Test ürün açıklaması',
      'category': 'beauty',
      'price': 99.99,
      'discountPercentage': 10.5,
      'rating': 4.5,
      'stock': 20,
      'thumbnail': 'https://example.com/thumbnail.png',
      'images': ['https://example.com/image.png'],
    };

    test('JSON verisi doğru şekilde modele dönüştürülmeli', () {
      final product = ProductModel.fromJson(json);

      expect(product.id, 1);
      expect(product.title, 'Test Ürünü');
      expect(product.description, 'Test ürün açıklaması');
      expect(product.category, 'beauty');
      expect(product.price, 99.99);
      expect(product.discountPercentage, 10.5);
      expect(product.rating, 4.5);
      expect(product.stock, 20);
      expect(product.thumbnail, json['thumbnail']);
      expect(product.images, json['images']);
    });

    test('Ürün modeli doğru şekilde JSON verisine dönüştürülmeli', () {
      final product = ProductModel.fromJson(json);

      final result = product.toJson();

      expect(result, equals(json));
    });

    test('Tam sayı değerleri double tipine dönüştürülmeli', () {
      final product = ProductModel.fromJson({
        ...json,
        'price': 100,
        'rating': 4,
        'discountPercentage': 10,
      });

      expect(product.price, 100.0);
      expect(product.rating, 4.0);
      expect(product.discountPercentage, 10.0);

      expect(product.price, isA<double>());
      expect(product.rating, isA<double>());
      expect(product.discountPercentage, isA<double>());
    });

    test('Boş resim listesi doğru şekilde işlenmeli', () {
      final product = ProductModel.fromJson({...json, 'images': []});

      expect(product.images, isEmpty);
    });
  });
}
