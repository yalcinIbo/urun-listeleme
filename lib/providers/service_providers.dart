import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:urun_listeleme/services/storage_service.dart';

import '../core/network/dio_client.dart';
import '../services/product_service.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = DioClient.create();

  ref.onDispose(() => dio.close());

  return dio;
});

final sharedPreferencesProvider = Provider<SharedPreferencesAsync>((ref) {
  return SharedPreferencesAsync();
});

final storageServiceProvider = Provider<StorageService>((ref) {
  final preferences = ref.watch(sharedPreferencesProvider);

  return StorageService(preferences);
});

final productServiceProvider = Provider<ProductService>((ref) {
  final dio = ref.watch(dioProvider);

  return ProductService(dio);
});
