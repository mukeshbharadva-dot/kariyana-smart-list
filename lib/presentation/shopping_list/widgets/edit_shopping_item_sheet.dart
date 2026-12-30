import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../domain/models/grocery_category.dart';
import '../../../domain/models/grocery_unit.dart';
import '../../../domain/models/shopping_item.dart';

class EditShoppingItemSheet extends StatefulWidget {
  const EditShoppingItemSheet({
    super.key,
    required this.item,
    required this.language,
    required this.onSave,
    required this.onDelete,
  });

  final ShoppingItem item;
  final AppLanguage language;
  final ValueChanged<ShoppingItem> onSave;
  final VoidCallback onDelete;

  @override
  State<EditShoppingItemSheet> createState() => _EditShoppingItemSheetState();
}

class _EditShoppingItemSheetState extends State<EditShoppingItemSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameGuController;
  late final TextEditingController _qtyController;
  late final TextEditingController _priceController;
  late GroceryUnit _unit;
  late GroceryCategory _category;

  @override
  void initState() {
    super.initState();
    _nameGuController = TextEditingController(
      text: widget.item.displayName(widget.language),
    );
    _qtyController = TextEditingController(
      text: CurrencyFormatter.formatQuantity(widget.item.quantity),
    );
    _priceController = TextEditingController(
      text: widget.item.estimatedPrice != null
          ? CurrencyFormatter.formatQuantity(widget.item.estimatedPrice!)
          : '',
    );
    _unit = widget.item.unit;
    _category = widget.item.category;
  }

  @override
  void dispose() {
    _nameGuController.dispose();
    _qtyController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final name = _nameGuController.text.trim();
    final qty = double.parse(_qtyController.text.trim());
    final priceRaw = _priceController.text.trim();
    final parsedPrice = priceRaw.isEmpty ? null : double.tryParse(priceRaw);

    final updated = widget.item.copyWith(
      nameGu: widget.language == AppLanguage.gu ? name : widget.item.nameGu,
      nameEn: widget.language == AppLanguage.en ? name : widget.item.nameEn,
      category: _category,
      quantity: qty,
      unit: _unit,
      estimatedPrice: parsedPrice,
      clearEstimatedPrice: parsedPrice == null,
    );
    widget.onSave(updated);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(widget.language);
    final colors = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, bottomInset + 20),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      strings.editItemTitle,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  IconButton(
                    tooltip: strings.delete,
                    onPressed: () {
                      Navigator.of(context).pop();
                      widget.onDelete();
                    },
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: colors.error,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _nameGuController,
                decoration: InputDecoration(labelText: strings.itemNameGuLabel),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? strings.nameRequiredError
                    : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _qtyController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: strings.quantityLabel,
                      ),
                      validator: (v) {
                        final parsed = double.tryParse((v ?? '').trim());
                        if (parsed == null || parsed <= 0) {
                          return strings.validQtyError;
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<GroceryUnit>(
                      value: _unit,
                      isExpanded: true,
                      decoration: InputDecoration(labelText: strings.unitLabel),
                      items: GroceryUnit.values
                          .map(
                            (u) => DropdownMenuItem(
                              value: u,
                              child: Text(u.dropdownLabel(widget.language)),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _unit = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _priceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: strings.estimatedPriceLabel,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<GroceryCategory>(
                value: _category,
                isExpanded: true,
                decoration: InputDecoration(labelText: strings.categoryLabel),
                items: GroceryCategory.values
                    .map(
                      (c) => DropdownMenuItem(
                        value: c,
                        child: Text('${c.emoji} ${c.label(widget.language)}'),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _category = v);
                },
              ),
              const SizedBox(height: 18),
              FilledButton(onPressed: _submit, child: Text(strings.save)),
            ],
          ),
        ),
      ),
    );
  }
}
