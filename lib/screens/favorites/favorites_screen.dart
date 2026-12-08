import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../../notifiers/favorite_notifier.dart';
import '../../routes/route_names.dart';
import '../../widgets/empty_widget.dart';
import '../../widgets/error_widget.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/product_card.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final favoritesState = ref.watch(favoriteProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.favorites)),
      body: favoritesState.when(
        loading: () => const LoadingWidget(),
        error: (error, stackTrace) => AppErrorWidget(
          onRetry: () {
            ref.invalidate(favoriteProvider);
          },
        ),
        data: (favorites) {
          if (favorites.isEmpty) {
            return EmptyWidget(
              message: l10n.noFavorites,
              icon: Icons.favorite_border,
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final product = favorites[index];

              return ProductCard(
                key: ValueKey(product.id),
                product: product,
                onTap: () {
                  context.pushNamed(
                    RouteNames.productDetail,
                    pathParameters: {'id': product.id.toString()},
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
