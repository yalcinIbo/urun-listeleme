import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urun_listeleme/models/product_model.dart';
import 'package:urun_listeleme/models/product_response_model.dart';
import 'package:urun_listeleme/providers/product_providers.dart';
import 'package:urun_listeleme/providers/repository_providers.dart';
import 'package:urun_listeleme/repositories/product_repository.dart';

// Sahte ürün repository sınıfı.
class FakeProductRepository implements ProductRepository {
  bool shouldThrowError = false;

  final products = List.generate(
    45,
    (index) => ProductModel(
      id: index + 1,
      title: 'Ürün ${index + 1}',
      description: 'Test açıklaması',
      category: 'beauty',
      price: 100.0,
      discountPercentage: 10.0,
      rating: 4.5,
      stock: 20,
      thumbnail: '',
      images: [],
    ),
  );

  @override
  Future<ProductResponseModel> getProducts({
    int limit = 20,
    int skip = 0,
  }) async {
    if (shouldThrowError) {
      throw Exception('Test hatası');
    }

    return ProductResponseModel(
      products: products.skip(skip).take(limit).toList(),
      total: products.length,
      skip: skip,
      limit: limit,
    );
  }

  @override
  Future<ProductResponseModel> searchProducts({
    required String query,
    int limit = 20,
    int skip = 0,
    CancelToken? cancelToken,
  }) async {
    final filteredProducts = products.where((product) {
      return product.title.toLowerCase().contains(query.toLowerCase());
    }).toList();

    return ProductResponseModel(
      products: filteredProducts.skip(skip).take(limit).toList(),
      total: filteredProducts.length,
      skip: skip,
      limit: limit,
    );
  }

  @override
  Future<ProductResponseModel> getProductsByCategory({
    required String slug,
    int limit = 20,
    int skip = 0,
    CancelToken? cancelToken,
  }) async {
    final filteredProducts = products.where((product) {
      return product.category == slug;
    }).toList();

    return ProductResponseModel(
      products: filteredProducts.skip(skip).take(limit).toList(),
      total: filteredProducts.length,
      skip: skip,
      limit: limit,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }
}

void main() {
  group('ProductNotifier Testleri', () {
    late ProviderContainer container;
    late FakeProductRepository repository;

    // Her testten önce yeni bir ortam oluşturulur.
    setUp(() {
      repository = FakeProductRepository();

      container = ProviderContainer(
        overrides: [productRepositoryProvider.overrideWithValue(repository)],
      );
    });

    // Her testten sonra kaynaklar temizlenir.
    tearDown(() {
      container.dispose();
    });

    test('İlk açılışta 20 ürün yüklenmeli', () async {
      final response = await container.read(productProvider.future);

      expect(response.products.length, 20);
      expect(response.total, 45);
      expect(response.hasMore, isTrue);
    });

    test('Sonraki sayfa yüklendiğinde ürün sayısı artmalı', () async {
      await container.read(productProvider.future);

      await container.read(productProvider.notifier).loadMore();

      final response = container.read(productProvider).requireValue;

      expect(response.products.length, 40);
      expect(response.hasMore, isTrue);
    });

    test('Tüm ürünler yüklendiğinde pagination durmalı', () async {
      await container.read(productProvider.future);

      final notifier = container.read(productProvider.notifier);

      await notifier.loadMore();
      await notifier.loadMore();
      await notifier.loadMore();

      final response = container.read(productProvider).requireValue;

      expect(response.products.length, 45);
      expect(response.hasMore, isFalse);
    });

    test('Ürünler yenilendiğinde ilk sayfa yüklenmeli', () async {
      await container.read(productProvider.future);

      final notifier = container.read(productProvider.notifier);

      await notifier.loadMore();
      await notifier.refreshProducts();

      final response = container.read(productProvider).requireValue;

      expect(response.products.length, 20);
      expect(response.skip, 0);
    });

    test('Kategoriye göre ürünler filtrelenmeli', () async {
      await container.read(productProvider.future);

      final notifier = container.read(productProvider.notifier);

      await notifier.selectCategory('beauty');

      final response = container.read(productProvider).requireValue;

      expect(notifier.selectedCategory, 'beauty');
      expect(response.products, isNotEmpty);

      expect(
        response.products.every((product) => product.category == 'beauty'),
        isTrue,
      );
    });

    test('Ürün bulunmayan kategoride boş liste dönmeli', () async {
      await container.read(productProvider.future);

      await container
          .read(productProvider.notifier)
          .selectCategory('smartphones');

      final response = container.read(productProvider).requireValue;

      expect(response.products, isEmpty);
      expect(response.hasMore, isFalse);
    });

    test('Arama sonucunda ilgili ürün bulunmalı', () async {
      await container.read(productProvider.future);

      container.read(productProvider.notifier).searchProducts('Ürün 45');

      await Future<void>.delayed(const Duration(milliseconds: 500));

      final response = container.read(productProvider).requireValue;

      expect(response.products.length, 1);
      expect(response.products.first.id, 45);
    });

    test('API hatasında AsyncError oluşmalı', () async {
      await container.read(productProvider.future);

      repository.shouldThrowError = true;

      await container.read(productProvider.notifier).refreshProducts();

      expect(container.read(productProvider).hasError, isTrue);
    });
  });
}
