import 'package:dio/dio.dart';

import '../core/constants/api_constants.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';
import '../models/product_response_model.dart';

class ProductService {
  final Dio _dio;

  ProductService(this._dio);

  Future<ProductResponseModel> getProducts({
    int limit = ApiConstants.pageSize,
    int skip = 0,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiConstants.products,
        queryParameters: {'limit': limit, 'skip': skip},
      );

      return ProductResponseModel.fromJson(response.data!);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ProductResponseModel> searchProducts({
    required String query,
    int limit = ApiConstants.pageSize,
    int skip = 0,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiConstants.searchProducts,
        queryParameters: {'q': query, 'limit': limit, 'skip': skip},
        cancelToken: cancelToken,
      );

      return ProductResponseModel.fromJson(response.data!);
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        rethrow;
      }

      throw _handleError(e);
    }
  }

  Future<ProductModel> getProductDetail(int id) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiConstants.productDetail(id),
      );

      return ProductModel.fromJson(response.data!);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await _dio.get<List<dynamic>>(ApiConstants.categories);

      return response.data!.map((item) {
        return CategoryModel.fromJson(item as Map<String, dynamic>);
      }).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ProductResponseModel> getProductsByCategory({
    required String slug,
    int limit = ApiConstants.pageSize,
    int skip = 0,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiConstants.productsByCategory(slug),
        queryParameters: {'limit': limit, 'skip': skip},
        cancelToken: cancelToken,
      );

      return ProductResponseModel.fromJson(response.data!);
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        rethrow;
      }

      throw _handleError(e);
    }
  }

  Exception _handleError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return Exception('connectionTimeout');

      case DioExceptionType.connectionError:
        return Exception('connectionError');

      case DioExceptionType.badResponse:
        return Exception('serverError');

      default:
        return Exception('unknownError');
    }
  }
}
