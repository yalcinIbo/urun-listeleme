import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/api_constants.dart';
import '../core/utils/debouncer.dart';
import '../models/product_response_model.dart';
import '../providers/repository_providers.dart';

class ProductNotifier extends AsyncNotifier<ProductResponseModel> {
  final Debouncer _debouncer = Debouncer();

  CancelToken? _cancelToken;

  String _query = '';
  String? _selectedCategory;

  int _requestId = 0;
  bool _isLoadingMore = false;

  String? get selectedCategory => _selectedCategory;

  @override
  Future<ProductResponseModel> build() async {
    ref.onDispose(() {
      _requestId++;
      _debouncer.dispose();
      _cancelToken?.cancel();
    });

    final repository = ref.watch(productRepositoryProvider);

    return repository.getProducts();
  }

  // Ürün arama
  void searchProducts(String query) {
    _query = query.trim();
    _selectedCategory = null;

    _requestId++;
    _cancelToken?.cancel();

    state = const AsyncLoading();

    _debouncer.run(() {
      _fetchProducts();
    });
  }

  // Kategori seçimi
  Future<void> selectCategory(String? slug) async {
    _debouncer.dispose();

    _selectedCategory = slug;
    _query = '';

    await _fetchProducts();
  }

  // Ürünleri yenileme
  Future<void> refreshProducts() async {
    _debouncer.dispose();

    await _fetchProducts();
  }

  // API isteklerini merkezi olarak yönetme
  Future<ProductResponseModel> _requestProducts({
    required CancelToken cancelToken,
    int skip = 0,
  }) {
    final repository = ref.read(productRepositoryProvider);

    if (_query.isNotEmpty) {
      return repository.searchProducts(
        query: _query,
        limit: ApiConstants.pageSize,
        skip: skip,
        cancelToken: cancelToken,
      );
    }

    if (_selectedCategory != null) {
      return repository.getProductsByCategory(
        slug: _selectedCategory!,
        limit: ApiConstants.pageSize,
        skip: skip,
        cancelToken: cancelToken,
      );
    }

    return repository.getProducts(limit: ApiConstants.pageSize, skip: skip);
  }

  // İlk sayfayı yükleme
  Future<void> _fetchProducts() async {
    final requestId = ++_requestId;

    _cancelToken?.cancel();

    final cancelToken = CancelToken();
    _cancelToken = cancelToken;

    state = const AsyncLoading();

    try {
      final response = await _requestProducts(cancelToken: cancelToken);

      if (!ref.mounted || requestId != _requestId) return;

      state = AsyncData(response);
    } catch (error, stackTrace) {
      if (!ref.mounted || requestId != _requestId) return;

      if (error is DioException && CancelToken.isCancel(error)) {
        return;
      }

      state = AsyncError(error, stackTrace);
    }
  }

  // Sonraki sayfayı yükleme
  Future<void> loadMore() async {
    final currentResponse = state.asData?.value;

    if (_isLoadingMore || currentResponse == null || !currentResponse.hasMore) {
      return;
    }

    _isLoadingMore = true;

    final requestId = _requestId;

    final skip = currentResponse.skip + currentResponse.products.length;

    final cancelToken = CancelToken();
    _cancelToken = cancelToken;

    try {
      final response = await _requestProducts(
        cancelToken: cancelToken,
        skip: skip,
      );

      if (!ref.mounted || requestId != _requestId) return;

      state = AsyncData(
        ProductResponseModel(
          products: [...currentResponse.products, ...response.products],
          total: response.total,
          skip: currentResponse.skip,
          limit: response.limit,
        ),
      );
    } catch (error) {
      if (!ref.mounted || requestId != _requestId) return;

      if (error is DioException && CancelToken.isCancel(error)) {
        return;
      }

      rethrow;
    } finally {
      _isLoadingMore = false;
    }
  }
}
