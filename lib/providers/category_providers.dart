import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/category_model.dart';
import 'repository_providers.dart';

final categoryProvider = FutureProvider<List<CategoryModel>>((ref) {
  final repository = ref.watch(productRepositoryProvider);

  return repository.getCategories();
});
