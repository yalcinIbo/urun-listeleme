import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urun_listeleme/models/product_model.dart';
import 'package:urun_listeleme/notifiers/favorite_notifier.dart';
import 'package:urun_listeleme/providers/repository_providers.dart';
import 'package:urun_listeleme/repositories/favorite_repository.dart';

// Sahte favori repository sınıfı.
class FakeFavoriteRepository implements FavoriteRepository {
  List<ProductModel> favorites = [];

  bool shouldThrowError = false;

  @override
  Future<List<ProductModel>> getFavorites() async {
    return List.of(favorites);
  }

  @override
  Future<void> saveFavorites(List<ProductModel> products) async {
    if (shouldThrowError) {
      throw Exception('Kayıt hatası');
    }

    favorites = List.of(products);
  }

  @override
  Future<void> clearFavorites() async {
    favorites.clear();
  }
}

void main() {
  group('FavoriteNotifier Testleri', () {
    late ProviderContainer container;
    late FakeFavoriteRepository repository;

    const product = ProductModel(
      id: 1,
      title: 'Test Ürünü',
      description: 'Test açıklaması',
      category: 'beauty',
      price: 100.0,
      discountPercentage: 10.0,
      rating: 4.5,
      stock: 20,
      thumbnail: '',
      images: [],
    );

    setUp(() {
      repository = FakeFavoriteRepository();

      container = ProviderContainer(
        overrides: [favoriteRepositoryProvider.overrideWithValue(repository)],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('Başlangıçta favori listesi boş olmalı', () async {
      final favorites = await container.read(favoriteProvider.future);

      expect(favorites, isEmpty);
    });

    test('Ürün favorilere eklenebilmeli', () async {
      await container.read(favoriteProvider.future);

      final notifier = container.read(favoriteProvider.notifier);

      await notifier.addFavorite(product);

      final favorites = container.read(favoriteProvider).requireValue;

      expect(favorites.length, 1);
      expect(favorites.first.id, product.id);
      expect(notifier.isFavorite(product.id), isTrue);
    });

    test('Ürün favorilerden çıkarılabilmeli', () async {
      await container.read(favoriteProvider.future);

      final notifier = container.read(favoriteProvider.notifier);

      await notifier.addFavorite(product);
      await notifier.removeFavorite(product.id);

      expect(container.read(favoriteProvider).requireValue, isEmpty);

      expect(notifier.isFavorite(product.id), isFalse);
    });

    test('Aynı ürün birden fazla kez eklenmemeli', () async {
      await container.read(favoriteProvider.future);

      final notifier = container.read(favoriteProvider.notifier);

      await notifier.addFavorite(product);
      await notifier.addFavorite(product);

      final favorites = container.read(favoriteProvider).requireValue;

      expect(favorites.length, 1);
    });

    test('Toggle işlemi ürünü ekleyip çıkarabilmeli', () async {
      await container.read(favoriteProvider.future);

      final notifier = container.read(favoriteProvider.notifier);

      await notifier.toggleFavorite(product);

      expect(notifier.isFavorite(product.id), isTrue);

      await notifier.toggleFavorite(product);

      expect(notifier.isFavorite(product.id), isFalse);
    });

    test('Favoriye eklenen ürün repository üzerinden kaydedilmeli', () async {
      await container.read(favoriteProvider.future);

      await container.read(favoriteProvider.notifier).addFavorite(product);

      expect(repository.favorites.length, 1);
      expect(repository.favorites.first.id, product.id);
    });

    test('Önceden kaydedilen favoriler yüklenmeli', () async {
      repository.favorites = [product];

      final favorites = await container.read(favoriteProvider.future);

      expect(favorites.length, 1);
      expect(favorites.first.id, product.id);
    });

    test('Kayıt hatasında favori listesi değişmemeli', () async {
      await container.read(favoriteProvider.future);

      repository.shouldThrowError = true;

      final notifier = container.read(favoriteProvider.notifier);

      await expectLater(
        notifier.addFavorite(product),
        throwsA(isA<Exception>()),
      );

      expect(container.read(favoriteProvider).requireValue, isEmpty);
    });
  });
}
