import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../models/product_model.dart';
import '../notifiers/favorite_notifier.dart';

class FavoriteButton extends ConsumerWidget {
  final ProductModel product;

  const FavoriteButton({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final favoritesState = ref.watch(favoriteProvider);

    final favorites = favoritesState.asData?.value ?? [];

    final isFavorite = favorites.any((item) => item.id == product.id);

    return IconButton(
      tooltip: isFavorite ? l10n.removeFromFavorites : l10n.addToFavorites,
      onPressed: favoritesState.asData == null
          ? null
          : () async {
              try {
                await ref
                    .read(favoriteProvider.notifier)
                    .toggleFavorite(product);
              } catch (error) {
                if (!context.mounted) return;

                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(l10n.errorMessage)));
              }
            },
      icon: Icon(
        isFavorite ? Icons.favorite : Icons.favorite_border,
        color: isFavorite ? Colors.red : null,
      ),
    );
  }
}
