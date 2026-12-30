import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../domain/models/grocery_unit.dart';
import '../../../domain/models/price_comparison.dart';

class PackInputCard extends StatefulWidget {
  const PackInputCard({
    super.key,
    required this.pack,
    required this.resetVersion,
    required this.language,
    required this.result,
    required this.isWinnerHighlight,
    required this.onLabelChanged,
    required this.onQuantityChanged,
    required this.onPriceChanged,
    required this.onUnitChanged,
    this.onRemove,
  });

  final PackInput pack;
  final int resetVersion;
  final AppLanguage language;
  final PackResult? result;
  final bool isWinnerHighlight;
  final ValueChanged<String> onLabelChanged;
  final ValueChanged<String> onQuantityChanged;
  final ValueChanged<String> onPriceChanged;
  final ValueChanged<GroceryUnit> onUnitChanged;
  final VoidCallback? onRemove;

  @override
  State<PackInputCard> createState() => _PackInputCardState();
}

class _PackInputCardState extends State<PackInputCard> {
  late final TextEditingController _labelController;
  late final TextEditingController _qtyController;
  late final TextEditingController _priceController;

  @override
  void initState() {
    super.initState();
    _labelController = TextEditingController(text: widget.pack.label);
    _qtyController = TextEditingController(text: widget.pack.quantityText);
    _priceController = TextEditingController(text: widget.pack.priceText);
  }

  @override
  void didUpdateWidget(covariant PackInputCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resetVersion != widget.resetVersion) {
      _labelController.clear();
      _qtyController.clear();
      _priceController.clear();
    }
  }

  @override
  void dispose() {
    _labelController.dispose();
    _qtyController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final strings = AppStrings(widget.language);
    final isWinner = widget.isWinnerHighlight;

    final borderColor = isWinner
        ? const Color(0xFF15803D)
        : colors.outlineVariant;
    final cardColor = isWinner
        ? colors.primaryContainer.withValues(alpha: 0.45)
        : (theme.cardTheme.color ?? colors.surface);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: isWinner ? 2.2 : 1.15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: isWinner
                      ? const Color(0xFF15803D)
                      : colors.secondaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  strings.defaultPackTitle(widget.pack.index),
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: isWinner
                        ? Colors.white
                        : colors.onSecondaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (isWinner)
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF15803D),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        strings.bestValueBadge,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                )
              else
                const Spacer(),
              if (widget.onRemove != null)
                IconButton(
                  tooltip: strings.removePackC,
                  visualDensity: VisualDensity.compact,
                  onPressed: widget.onRemove,
                  icon: Icon(Icons.close_rounded, color: colors.outline),
                ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _labelController,
            onChanged: widget.onLabelChanged,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              hintText: strings.packNamePlaceholder(widget.pack.index),
              isDense: true,
              prefixIcon: const Icon(Icons.label_outline_rounded, size: 20),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: _qtyController,
                  onChanged: widget.onQuantityChanged,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: strings.weightQtyLabel,
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 4,
                child: DropdownButtonFormField<GroceryUnit>(
                  value: widget.pack.unit,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: strings.unitLabel,
                    isDense: true,
                  ),
                  items: GroceryUnit.values
                      .map(
                        (u) => DropdownMenuItem(
                          value: u,
                          child: Text(
                            u.dropdownLabel(widget.language),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) widget.onUnitChanged(val);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _priceController,
                  onChanged: widget.onPriceChanged,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: strings.priceRupeeLabel,
                    prefixText: '₹ ',
                    isDense: true,
                  ),
                ),
              ),
              if (widget.result != null) ...[
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isWinner
                        ? const Color(0xFF15803D).withValues(alpha: 0.16)
                        : colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        strings.perNormalizedUnitText(
                          CurrencyFormatter.formatRupees(
                            widget.result!.normalizedUnitPrice,
                            forceDecimals: true,
                          ),
                          widget.result!.unit.family.normalizedUnitLabel(
                            widget.language,
                          ),
                        ),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: isWinner
                              ? const Color(0xFF15803D)
                              : colors.onSurface,
                        ),
                      ),
                      if (!isWinner &&
                          widget.result!.extraCostPerUnitVsBest > 0)
                        Text(
                          '+${CurrencyFormatter.formatRupees(widget.result!.extraCostPerUnitVsBest, forceDecimals: true)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.error,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
