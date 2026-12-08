import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/product_model.dart';
import '../models/product_response_model.dart';
import '../notifiers/product_notifier.dart';
import 'repository_providers.dart';

final productProvider =
    AsyncNotifierProvider<ProductNotifier, ProductResponseModel>(
      ProductNotifier.new,
    );

final productDetailProvider = FutureProvider.autoDispose
    .family<ProductModel, int>((ref, id) {
      final repository = ref.watch(productRepositoryProvider);

      return repository.getProductDetail(id);
    });
