import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/product_providers.dart';
import '../../routes/route_names.dart';
import '../../widgets/category_filter_widget.dart';
import '../../widgets/empty_widget.dart';
import '../../widgets/error_widget.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/product_card.dart';

class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key});

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    if (_scrollController.position.extentAfter <= 200) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore) return;

    final response = ref.read(productProvider).asData?.value;

    if (response == null || !response.hasMore) return;

    setState(() {
      _isLoadingMore = true;
    });

    try {
      await ref.read(productProvider.notifier).loadMore();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.errorMessage)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingMore = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final productsState = ref.watch(productProvider);
    final notifier = ref.read(productProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.products),
        actions: [
          IconButton(
            onPressed: () {
              context.pushNamed(RouteNames.favorites);
            },
            icon: const Icon(Icons.favorite_border),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onChanged: notifier.searchProducts,
              decoration: InputDecoration(
                hintText: l10n.searchProducts,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: ValueListenableBuilder(
                  valueListenable: _searchController,
                  builder: (context, value, child) {
                    if (value.text.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    return IconButton(
                      onPressed: () {
                        _searchController.clear();
                        notifier.searchProducts('');
                      },
                      icon: const Icon(Icons.close),
                    );
                  },
                ),
              ),
            ),
          ),
          CategoryFilterWidget(
            selectedCategory: notifier.selectedCategory,
            onSelected: (slug) {
              _searchController.clear();
              notifier.selectCategory(slug);
            },
          ),
          const SizedBox(height: 8),
          Expanded(
            child: productsState.when(
              loading: () => const LoadingWidget(),
              error: (error, stackTrace) =>
                  AppErrorWidget(onRetry: notifier.refreshProducts),
              data: (response) {
                final products = response.products;

                if (products.isEmpty) {
                  return EmptyWidget(
                    message: l10n.noProducts,
                    icon: Icons.search_off_rounded,
                  );
                }

                return RefreshIndicator(
                  onRefresh: notifier.refreshProducts,
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(12),
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: products.isEmpty
                        ? 1
                        : products.length + (_isLoadingMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (products.isEmpty) {
                        return EmptyWidget(
                          message: l10n.noProducts,
                          icon: Icons.search_off_rounded,
                        );
                      }

                      if (index == products.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: LoadingWidget(),
                        );
                      }

                      final product = products[index];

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
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
