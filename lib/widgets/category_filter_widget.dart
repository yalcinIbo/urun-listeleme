import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../providers/category_providers.dart';

class CategoryFilterWidget extends ConsumerWidget {
  final String? selectedCategory;
  final ValueChanged<String?> onSelected;

  const CategoryFilterWidget({
    super.key,
    required this.selectedCategory,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final categoriesState = ref.watch(categoryProvider);

    return categoriesState.when(
      loading: () => const LinearProgressIndicator(),
      error: (error, stackTrace) => TextButton.icon(
        onPressed: () {
          ref.invalidate(categoryProvider);
        },
        icon: const Icon(Icons.refresh),
        label: Text(l10n.retry),
      ),
      data: (categories) {
        return SizedBox(
          height: 56,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: categories.length + 1,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              if (index == 0) {
                return ChoiceChip(
                  label: Text(l10n.allCategories),
                  selected: selectedCategory == null,
                  onSelected: (_) => onSelected(null),
                );
              }

              final category = categories[index - 1];

              return ChoiceChip(
                label: Text(category.name),
                selected: selectedCategory == category.slug,
                onSelected: (selected) {
                  onSelected(selected ? category.slug : null);
                },
              );
            },
          ),
        );
      },
    );
  }
}
