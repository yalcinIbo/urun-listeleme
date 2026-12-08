import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/product_model.dart';
import '../providers/repository_providers.dart';

class FavoriteNotifier extends AsyncNotifier<List<ProductModel>> {
  bool _isSaving = false;

  @override
  Future<List<ProductModel>> build() {
    final repository = ref.watch(favoriteRepositoryProvider);

    return repository.getFavorites();
  }

  bool isFavorite(int productId) {
    final favorites = state.asData?.value ?? [];

    return favorites.any((product) => product.id == productId);
  }

  Future<void> addFavorite(ProductModel product) async {
    final favorites = state.asData?.value;

    if (favorites == null || isFavorite(product.id)) return;

    final updatedFavorites = [...favorites, product];

    await _saveFavorites(updatedFavorites);
  }

  Future<void> removeFavorite(int productId) async {
    final favorites = state.asData?.value;

    if (favorites == null) return;

    final updatedFavorites = favorites
        .where((product) => product.id != productId)
        .toList();

    await _saveFavorites(updatedFavorites);
  }

  Future<void> toggleFavorite(ProductModel product) async {
    if (isFavorite(product.id)) {
      await removeFavorite(product.id);
    } else {
      await addFavorite(product);
    }
  }

  Future<void> _saveFavorites(List<ProductModel> favorites) async {
    if (_isSaving) return;

    _isSaving = true;

    try {
      final repository = ref.read(favoriteRepositoryProvider);

      await repository.saveFavorites(favorites);

      if (!ref.mounted) return;

      state = AsyncData(favorites);
    } finally {
      _isSaving = false;
    }
  }
}

final favoriteProvider =
    AsyncNotifierProvider<FavoriteNotifier, List<ProductModel>>(
      FavoriteNotifier.new,
    );
