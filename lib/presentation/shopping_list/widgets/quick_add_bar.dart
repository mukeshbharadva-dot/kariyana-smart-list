import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../domain/models/grocery_category.dart';
import '../../../domain/models/grocery_unit.dart';
import '../../../domain/models/pantry_item.dart';
import '../../../providers/app_providers.dart';
import '../../../providers/pantry_provider.dart';
import '../../../providers/shopping_list_provider.dart';

class QuickAddBar extends ConsumerStatefulWidget {
  const QuickAddBar({super.key});

  @override
  ConsumerState<QuickAddBar> createState() => _QuickAddBarState();
}

class _QuickAddBarState extends ConsumerState<QuickAddBar> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _qtyController = TextEditingController(text: '1');
  final TextEditingController _priceController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final SpeechToText _speech = SpeechToText();

  GroceryUnit _unit = GroceryUnit.kg;
  GroceryCategory _category = GroceryCategory.grainsPulses;
  bool _isExpandedOptions = false;
  bool _isListening = false;
  String _query = '';

  @override
  void dispose() {
    _speech.stop();
    _nameController.dispose();
    _qtyController.dispose();
    _priceController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _toggleVoiceInput() async {
    final strings = ref.read(appStringsProvider);
    final language = ref.read(settingsProvider).language;

    if (_isListening) {
      await _speech.stop();
      if (mounted) setState(() => _isListening = false);
      return;
    }

    try {
      final available = await _speech.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            if (mounted) setState(() => _isListening = false);
          }
        },
        onError: (_) {
          if (mounted) setState(() => _isListening = false);
        },
      );

      if (!available) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(strings.voiceUnavailable)));
        }
        return;
      }

      setState(() => _isListening = true);
      final localeId = language == AppLanguage.gu ? 'gu_IN' : 'en_IN';

      await _speech.listen(
        localeId: localeId,
        onResult: (result) {
          if (!mounted) return;
          setState(() {
            _nameController.text = result.recognizedWords;
            _nameController.selection = TextSelection.fromPosition(
              TextPosition(offset: _nameController.text.length),
            );
            _query = result.recognizedWords;
          });
        },
      );
    } catch (_) {
      if (mounted) {
        setState(() => _isListening = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(strings.voiceUnavailable)));
      }
    }
  }

  Future<void> _addFromSuggestion(PantryItem suggestion) async {
    await ref.read(shoppingListProvider.notifier).addFromPantryItem(suggestion);
    _clearInputs();
  }

  Future<void> _addCustomEntry() async {
    final text = _nameController.text.trim();
    if (text.isEmpty) return;

    final qty = double.tryParse(_qtyController.text.trim());
    final price = double.tryParse(_priceController.text.trim());
    final selectedFilter = ref.read(shoppingCategoryFilterProvider);

    await ref
        .read(shoppingListProvider.notifier)
        .addItem(
          nameGu: text,
          nameEn: text,
          category: selectedFilter ?? _category,
          quantity: (qty != null && qty > 0) ? qty : 1,
          unit: _unit,
          estimatedPrice: (price != null && price > 0) ? price : null,
        );

    _clearInputs();
  }

  void _clearInputs() {
    _nameController.clear();
    _qtyController.text = '1';
    _priceController.clear();
    setState(() {
      _query = '';
      _isExpandedOptions = false;
    });
    _focusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final strings = ref.watch(appStringsProvider);
    final language = ref.watch(settingsProvider).language;
    final pantryItems = ref.watch(pantryListProvider).valueOrNull ?? const [];

    final suggestions = _query.trim().isEmpty
        ? const <PantryItem>[]
        : pantryItems
              .where((item) => item.matchesQuery(_query))
              .take(5)
              .toList();

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (suggestions.isNotEmpty)
            Container(
              margin: const EdgeInsets.fromLTRB(14, 0, 14, 6),
              decoration: BoxDecoration(
                color: theme.cardTheme.color ?? colors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: colors.primary.withValues(alpha: 0.35),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 12,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: suggestions.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final item = suggestions[index];
                  return ListTile(
                    dense: true,
                    leading: Text(
                      item.category.emoji,
                      style: const TextStyle(fontSize: 20),
                    ),
                    title: Text(
                      item.displayName(language),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${item.formattedDefaultQuantity(language)} • ${item.category.label(language)}',
                    ),
                    trailing: Icon(
                      Icons.add_circle_rounded,
                      color: colors.primary,
                    ),
                    onTap: () => _addFromSuggestion(item),
                  );
                },
              ),
            ),
          Container(
            margin: const EdgeInsets.fromLTRB(12, 4, 12, 10),
            padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
            decoration: BoxDecoration(
              color: theme.cardTheme.color ?? colors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: _isListening
                    ? colors.secondary
                    : colors.primary.withValues(alpha: 0.35),
                width: _isListening ? 2 : 1.3,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.10),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: _toggleVoiceInput,
                      tooltip: strings.voiceListening,
                      icon: Icon(
                        _isListening
                            ? Icons.mic_rounded
                            : Icons.mic_none_rounded,
                        color: _isListening ? colors.secondary : colors.primary,
                      ),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _nameController,
                        focusNode: _focusNode,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _addCustomEntry(),
                        onChanged: (value) {
                          setState(() => _query = value);
                        },
                        decoration: InputDecoration(
                          hintText: _isListening
                              ? strings.voiceListening
                              : strings.quickAddHint,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: strings.quantityLabel,
                      onPressed: () {
                        setState(
                          () => _isExpandedOptions = !_isExpandedOptions,
                        );
                      },
                      icon: Icon(
                        _isExpandedOptions
                            ? Icons.tune_rounded
                            : Icons.tune_outlined,
                        color: _isExpandedOptions
                            ? colors.secondary
                            : colors.outline,
                      ),
                    ),
                    FilledButton(
                      onPressed: _query.trim().isEmpty ? null : _addCustomEntry,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(64, 42),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(strings.quickAddButton),
                    ),
                  ],
                ),
                if (_isExpandedOptions) ...[
                  const Divider(height: 12),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _qtyController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: strings.quantityLabel,
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 3,
                        child: DropdownButtonFormField<GroceryUnit>(
                          value: _unit,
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
                                    u.dropdownLabel(language),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _unit = val);
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _priceController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: '₹',
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<GroceryCategory>(
                    value: _category,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: strings.categoryLabel,
                      isDense: true,
                    ),
                    items: GroceryCategory.values
                        .map(
                          (cat) => DropdownMenuItem(
                            value: cat,
                            child: Text('${cat.emoji} ${cat.label(language)}'),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _category = val);
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
