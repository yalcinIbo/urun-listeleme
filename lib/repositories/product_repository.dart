import 'package:dio/dio.dart';

import '../core/constants/api_constants.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../models/product_response_model.dart';
import '../services/product_service.dart';

class ProductRepository {
  final ProductService _productService;

  ProductRepository(this._productService);

  Future<ProductResponseModel> getProducts({
    int limit = ApiConstants.pageSize,
    int skip = 0,
  }) {
    return _productService.getProducts(limit: limit, skip: skip);
  }

  Future<ProductResponseModel> searchProducts({
    required String query,
    int limit = ApiConstants.pageSize,
    int skip = 0,
    CancelToken? cancelToken,
  }) {
    return _productService.searchProducts(
      query: query,
      limit: limit,
      skip: skip,
      cancelToken: cancelToken,
    );
  }

  Future<ProductModel> getProductDetail(int id) {
    return _productService.getProductDetail(id);
  }

  Future<List<CategoryModel>> getCategories() {
    return _productService.getCategories();
  }

  Future<ProductResponseModel> getProductsByCategory({
    required String slug,
    int limit = ApiConstants.pageSize,
    int skip = 0,
    CancelToken? cancelToken,
  }) {
    return _productService.getProductsByCategory(
      slug: slug,
      limit: limit,
      skip: skip,
      cancelToken: cancelToken,
    );
  }
}
