import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../domain/models/grocery_category.dart';
import '../../../domain/models/grocery_unit.dart';
import '../../../domain/models/pantry_item.dart';

class PantryItemFormResult {
  const PantryItemFormResult({
    required this.nameGu,
    required this.nameEn,
    required this.category,
    required this.defaultQuantity,
    required this.defaultUnit,
    this.defaultPrice,
  });

  final String nameGu;
  final String nameEn;
  final GroceryCategory category;
  final double defaultQuantity;
  final GroceryUnit defaultUnit;
  final double? defaultPrice;
}

class PantryItemEditorSheet extends StatefulWidget {
  const PantryItemEditorSheet({
    super.key,
    required this.language,
    this.existingItem,
    required this.onSave,
    this.onDelete,
  });

  final AppLanguage language;
  final PantryItem? existingItem;
  final ValueChanged<PantryItemFormResult> onSave;
  final VoidCallback? onDelete;

  @override
  State<PantryItemEditorSheet> createState() => _PantryItemEditorSheetState();
}

class _PantryItemEditorSheetState extends State<PantryItemEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameGuController;
  late final TextEditingController _nameEnController;
  late final TextEditingController _qtyController;
  late final TextEditingController _priceController;
  late GroceryCategory _category;
  late GroceryUnit _unit;

  bool get _isEditing => widget.existingItem != null;

  @override
  void initState() {
    super.initState();
    final item = widget.existingItem;
    _nameGuController = TextEditingController(text: item?.nameGu ?? '');
    _nameEnController = TextEditingController(text: item?.nameEn ?? '');
    _qtyController = TextEditingController(
      text: item != null
          ? CurrencyFormatter.formatQuantity(item.defaultQuantity)
          : '1',
    );
    _priceController = TextEditingController(
      text: item?.defaultPrice != null
          ? CurrencyFormatter.formatQuantity(item!.defaultPrice!)
          : '',
    );
    _category = item?.category ?? GroceryCategory.grainsPulses;
    _unit = item?.defaultUnit ?? GroceryUnit.kg;
  }

  @override
  void dispose() {
    _nameGuController.dispose();
    _nameEnController.dispose();
    _qtyController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final nameGu = _nameGuController.text.trim();
    final nameEn = _nameEnController.text.trim();
    final qty = double.parse(_qtyController.text.trim());
    final priceRaw = _priceController.text.trim();
    final price = priceRaw.isEmpty ? null : double.tryParse(priceRaw);

    widget.onSave(
      PantryItemFormResult(
        nameGu: nameGu,
        nameEn: nameEn.isEmpty ? nameGu : nameEn,
        category: _category,
        defaultQuantity: qty,
        defaultUnit: _unit,
        defaultPrice: (price != null && price > 0) ? price : null,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(widget.language);
    final colors = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 20),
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
                      _isEditing
                          ? strings.editPantryItemTitle
                          : strings.addPantryItemTitle,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  if (_isEditing && widget.onDelete != null)
                    IconButton(
                      tooltip: strings.delete,
                      onPressed: () {
                        Navigator.of(context).pop();
                        widget.onDelete!();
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
              TextFormField(
                controller: _nameEnController,
                decoration: InputDecoration(labelText: strings.itemNameEnLabel),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<GroceryCategory>(
                value: _category,
                isExpanded: true,
                decoration: InputDecoration(labelText: strings.categoryLabel),
                items: GroceryCategory.values
                    .map(
                      (cat) => DropdownMenuItem(
                        value: cat,
                        child: Text(
                          '${cat.emoji} ${cat.label(widget.language)}',
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _category = v);
                },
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
              const SizedBox(height: 18),
              FilledButton(onPressed: _submit, child: Text(strings.save)),
            ],
          ),
        ),
      ),
    );
  }
}
