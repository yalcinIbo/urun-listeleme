import '../models/product_model.dart';
import '../services/storage_service.dart';

class FavoriteRepository {
  final StorageService _storageService;

  FavoriteRepository(this._storageService);

  Future<List<ProductModel>> getFavorites() {
    return _storageService.getFavorites();
  }

  Future<void> saveFavorites(List<ProductModel> products) {
    return _storageService.saveFavorites(products);
  }

  Future<void> clearFavorites() {
    return _storageService.clearFavorites();
  }
}
