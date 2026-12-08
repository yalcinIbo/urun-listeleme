import 'package:flutter_test/flutter_test.dart';
import 'package:urun_listeleme/models/category_model.dart';

void main() {
  group('CategoryModel Testleri', () {
    test('JSON verisi doğru şekilde modele dönüştürülmeli', () {
      final json = <String, dynamic>{
        'slug': 'smartphones',
        'name': 'Smartphones',
        'url': 'https://dummyjson.com/products/category/smartphones',
      };

      final category = CategoryModel.fromJson(json);

      expect(category.slug, 'smartphones');
      expect(category.name, 'Smartphones');
      expect(category.url, json['url']);
    });

    test('Birden fazla kategori doğru şekilde dönüştürülmeli', () {
      final json = [
        {
          'slug': 'beauty',
          'name': 'Beauty',
          'url': 'https://dummyjson.com/products/category/beauty',
        },
        {
          'slug': 'furniture',
          'name': 'Furniture',
          'url': 'https://dummyjson.com/products/category/furniture',
        },
      ];

      final categories = json
          .map((item) => CategoryModel.fromJson(item))
          .toList();

      expect(categories.length, 2);
      expect(categories.first.slug, 'beauty');
      expect(categories.last.slug, 'furniture');
    });

    test('Zorunlu alan eksik olduğunda hata fırlatılmalı', () {
      final json = <String, dynamic>{'slug': 'beauty', 'name': 'Beauty'};

      expect(() => CategoryModel.fromJson(json), throwsA(isA<TypeError>()));
    });
  });
}
