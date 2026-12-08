import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/product_providers.dart';
import '../../widgets/error_widget.dart';
import '../../widgets/favorite_button.dart';
import '../../widgets/loading_widget.dart';

class ProductDetailScreen extends ConsumerWidget {
  final int productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final productState = ref.watch(productDetailProvider(productId));

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.productDetail),
        actions: [
          if (productState.asData != null)
            FavoriteButton(product: productState.asData!.value),
        ],
      ),
      body: productState.when(
        loading: () => const LoadingWidget(),
        error: (error, stackTrace) => AppErrorWidget(
          onRetry: () {
            ref.invalidate(productDetailProvider(productId));
          },
        ),
        data: (product) {
          final formattedPrice = NumberFormat.simpleCurrency(
            locale: Localizations.localeOf(context).toString(),
            name: 'USD',
          ).format(product.price);

          final images = product.images.isEmpty
              ? [product.thumbnail]
              : product.images;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 300,
                  child: PageView.builder(
                    itemCount: images.length,
                    itemBuilder: (context, index) {
                      return CachedNetworkImage(
                        imageUrl: images[index],
                        fit: BoxFit.contain,
                        placeholder: (context, url) =>
                            const Center(child: CircularProgressIndicator()),
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.broken_image_outlined, size: 48),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),

                Text(
                  product.title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    const Icon(Icons.star_rounded, color: Colors.amber),
                    const SizedBox(width: 4),
                    Text(product.rating.toStringAsFixed(1)),
                  ],
                ),
                const SizedBox(height: 16),

                Text(
                  formattedPrice,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),

                Text(
                  '${l10n.discount}: '
                  '${product.discountPercentage.toStringAsFixed(1)}%',
                  style: theme.textTheme.bodyLarge,
                ),

                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),

                Text(l10n.description, style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),

                Text(product.description, style: theme.textTheme.bodyLarge),

                const SizedBox(height: 24),
                const Divider(),

                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.category_outlined),
                  title: Text(l10n.category),
                  trailing: Text(product.category),
                ),

                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.inventory_2_outlined),
                  title: Text(l10n.stock),
                  trailing: Text(product.stock.toString()),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
