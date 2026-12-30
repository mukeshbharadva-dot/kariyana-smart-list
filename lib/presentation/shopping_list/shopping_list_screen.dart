import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/l10n/app_strings.dart';
import '../../domain/models/grocery_category.dart';
import '../../domain/models/shopping_item.dart';
import '../../domain/services/whatsapp_share_formatter.dart';
import '../../providers/app_providers.dart';
import '../../providers/shopping_list_provider.dart';
import 'widgets/budget_summary_bar.dart';
import 'widgets/category_filter_bar.dart';
import 'widgets/edit_shopping_item_sheet.dart';
import 'widgets/quick_add_bar.dart';
import 'widgets/shopping_item_card.dart';

class ShoppingListScreen extends ConsumerStatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  ConsumerState<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends ConsumerState<ShoppingListScreen> {
  bool _purchasedExpanded = true;

  Future<void> _shareToWhatsApp(List<ShoppingItem> allItems) async {
    final language = ref.read(settingsProvider).language;
    final strings = ref.read(appStringsProvider);

    final formatted = WhatsAppShareFormatter.format(
      items: allItems,
      language: language,
    );

    if (formatted.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(strings.shareEmptyWarning)));
      return;
    }

    await Share.share(formatted, subject: strings.appTitle);
  }

  Future<void> _confirmClearPurchased() async {
    final strings = ref.read(appStringsProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.confirmClearPurchasedTitle),
        content: Text(strings.confirmClearPurchasedBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(strings.confirm),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(shoppingListProvider.notifier).clearPurchased();
    }
  }

  Future<void> _confirmResetList() async {
    final strings = ref.read(appStringsProvider);
    final colors = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.confirmResetTitle),
        content: Text(strings.confirmResetBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: colors.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(strings.confirm),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(shoppingListProvider.notifier).resetList();
    }
  }

  void _openEditSheet(ShoppingItem item) {
    final language = ref.read(settingsProvider).language;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => EditShoppingItemSheet(
        item: item,
        language: language,
        onSave: (updated) {
          ref.read(shoppingListProvider.notifier).updateItem(updated);
        },
        onDelete: () => _deleteWithUndo(item),
      ),
    );
  }

  Future<void> _deleteWithUndo(ShoppingItem item) async {
    final language = ref.read(settingsProvider).language;
    final strings = ref.read(appStringsProvider);
    await ref.read(shoppingListProvider.notifier).deleteItem(item);
    if (!mounted) return;

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(strings.itemRemovedSnackbar(item.displayName(language))),
        action: SnackBarAction(
          label: strings.undo,
          onPressed: () {
            ref.read(shoppingListProvider.notifier).restoreItem(item);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final language = ref.watch(settingsProvider).language;
    final selectedCategory = ref.watch(shoppingCategoryFilterProvider);
    final summary = ref.watch(shoppingSummaryProvider);
    final shoppingAsync = ref.watch(shoppingListProvider);

    return Column(
      children: [
        Expanded(
          child: shoppingAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(err.toString()),
              ),
            ),
            data: (allItems) {
              // Compute pending counts per category for filter chips
              final pendingCounts = <GroceryCategory, int>{};
              for (final item in allItems) {
                if (!item.isPurchased) {
                  pendingCounts[item.category] =
                      (pendingCounts[item.category] ?? 0) + 1;
                }
              }

              final filtered = selectedCategory == null
                  ? allItems
                  : allItems
                        .where((item) => item.category == selectedCategory)
                        .toList();

              final pendingItems = filtered
                  .where((i) => !i.isPurchased)
                  .toList();
              final purchasedItems = filtered
                  .where((i) => i.isPurchased)
                  .toList();

              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: BudgetSummaryBar(
                      summary: summary,
                      strings: strings,
                      onShareWhatsApp: () => _shareToWhatsApp(allItems),
                      onClearPurchased: _confirmClearPurchased,
                      onResetList: _confirmResetList,
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: CategoryFilterBar(
                      selectedCategory: selectedCategory,
                      language: language,
                      itemCounts: pendingCounts,
                      onSelected: (cat) {
                        ref
                                .read(shoppingCategoryFilterProvider.notifier)
                                .state =
                            cat;
                      },
                    ),
                  ),
                  if (pendingItems.isEmpty && purchasedItems.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _EmptyShoppingPlaceholder(strings: strings),
                    )
                  else ...[
                    if (pendingItems.isNotEmpty)
                      SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final item = pendingItems[index];
                          return ShoppingItemCard(
                            item: item,
                            language: language,
                            onTogglePurchased: () => ref
                                .read(shoppingListProvider.notifier)
                                .togglePurchased(item),
                            onEdit: () => _openEditSheet(item),
                            onDelete: () => _deleteWithUndo(item),
                          );
                        }, childCount: pendingItems.length),
                      ),
                    if (purchasedItems.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              setState(
                                () => _purchasedExpanded = !_purchasedExpanded,
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHighest
                                    .withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.check_circle_outline_rounded,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      strings.purchasedSectionTitle(
                                        purchasedItems.length,
                                      ),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                  ),
                                  Icon(
                                    _purchasedExpanded
                                        ? Icons.keyboard_arrow_up_rounded
                                        : Icons.keyboard_arrow_down_rounded,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (purchasedItems.isNotEmpty && _purchasedExpanded)
                      SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final item = purchasedItems[index];
                          return ShoppingItemCard(
                            item: item,
                            language: language,
                            onTogglePurchased: () => ref
                                .read(shoppingListProvider.notifier)
                                .togglePurchased(item),
                            onEdit: () => _openEditSheet(item),
                            onDelete: () => _deleteWithUndo(item),
                          );
                        }, childCount: purchasedItems.length),
                      ),
                    const SliverToBoxAdapter(child: SizedBox(height: 18)),
                  ],
                ],
              );
            },
          ),
        ),
        const QuickAddBar(),
      ],
    );
  }
}

class _EmptyShoppingPlaceholder extends StatelessWidget {
  const _EmptyShoppingPlaceholder({required this.strings});

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: colors.primaryContainer.withValues(alpha: 0.7),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.checklist_rounded,
              size: 40,
              color: colors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            strings.emptyShoppingTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            strings.emptyShoppingSubtitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurface.withValues(alpha: 0.7),
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
