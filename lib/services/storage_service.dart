import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/product_model.dart';

class StorageService {
  final SharedPreferencesAsync _preferences;

  static const String _favoritesKey = 'favorite_products';

  StorageService(this._preferences);

  Future<void> saveFavorites(List<ProductModel> products) async {
    final jsonList = products.map((product) {
      return jsonEncode(product.toJson());
    }).toList();

    await _preferences.setStringList(_favoritesKey, jsonList);
  }

  Future<List<ProductModel>> getFavorites() async {
    final jsonList = await _preferences.getStringList(_favoritesKey);

    if (jsonList == null) {
      return [];
    }

    return jsonList.map((item) {
      return ProductModel.fromJson(jsonDecode(item) as Map<String, dynamic>);
    }).toList();
  }

  Future<void> clearFavorites() async {
    await _preferences.remove(_favoritesKey);
  }
}
