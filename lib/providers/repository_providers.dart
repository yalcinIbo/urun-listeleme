import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:urun_listeleme/repositories/favorite_repository.dart';

import '../repositories/product_repository.dart';
import 'service_providers.dart';

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  final productService = ref.watch(productServiceProvider);

  return ProductRepository(productService);
});

final favoriteRepositoryProvider = Provider<FavoriteRepository>((ref) {
  final storageService = ref.watch(storageServiceProvider);

  return FavoriteRepository(storageService);
});
