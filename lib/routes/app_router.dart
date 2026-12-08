import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../screens/products/products_screen.dart';
import '../screens/product_detail/product_detail_screen.dart';
import '../screens/favorites/favorites_screen.dart';
import 'route_names.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: RouteNames.productsPath,

    routes: [
      GoRoute(
        path: RouteNames.productsPath,
        name: RouteNames.products,
        builder: (context, state) => const ProductsScreen(),
      ),

      GoRoute(
        path: RouteNames.productDetailPath,
        name: RouteNames.productDetail,
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);

          return ProductDetailScreen(productId: id);
        },
      ),

      GoRoute(
        path: RouteNames.favoritesPath,
        name: RouteNames.favorites,
        builder: (context, state) => const FavoritesScreen(),
      ),
    ],
  );

  ref.onDispose(router.dispose);

  return router;
});
