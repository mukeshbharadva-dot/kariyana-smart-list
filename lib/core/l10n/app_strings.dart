enum AppLanguage {
  gu,
  en;

  String get code => name;

  static AppLanguage fromCode(String? code) {
    return code == 'en' ? AppLanguage.en : AppLanguage.gu;
  }
}

class AppStrings {
  const AppStrings(this.lang);

  final AppLanguage lang;

  bool get isGu => lang == AppLanguage.gu;

  // App Identity
  String get appTitle => isGu ? 'કરિયાણા સ્માર્ટ લિસ્ટ' : 'Kariyana Smart List';
  String get appShortTitle => isGu ? 'કરિયાણા લિસ્ટ' : 'Kariyana List';

  // Bottom Navigation Tabs
  String get tabShoppingList => isGu ? 'શોપિંગ લિસ્ટ' : 'Shopping List';
  String get tabComparator => isGu ? 'ભાવ સરખામણી' : 'Price Compare';
  String get tabPantry => isGu ? 'ઘરનો સ્ટોક' : 'Home Pantry';

  // Categories
  String get categoryAll => isGu ? 'બધું' : 'All';

  // Settings
  String get settingsTitle => isGu ? 'સેટિંગ્સ' : 'Settings';
  String get languageLabel => isGu ? 'ભાષા (Language)' : 'Language (ભાષા)';
  String get gujaratiOption => 'ગુજરાતી (Gujarati)';
  String get englishOption => 'English (અંગ્રેજી)';
  String get themeLabel => isGu ? 'થીમ (Appearance)' : 'Theme (થીમ)';
  String get themeSystem => isGu ? 'સિસ્ટમ મુજબ' : 'System';
  String get themeLight => isGu ? 'લાઇટ મોડ' : 'Light';
  String get themeDark => isGu ? 'ડાર્ક મોડ' : 'Dark';
  String get offlineBadgeText => isGu
      ? '૧૦૦% ઓફલાઇન • તમારો ડેટા ફક્ત તમારા ફોનમાં સુરક્ષિત છે'
      : '100% Offline • Your data stays safely on your device';

  // Tab 1: Shopping List
  String remainingBudgetText(int remainingCount, String formattedBudget) {
    if (isGu) {
      return 'બાકી: $remainingCount વસ્તુઓ | અંદાજિત બજેટ: $formattedBudget';
    }
    final itemWord = remainingCount == 1 ? 'item' : 'items';
    return 'Left: $remainingCount $itemWord | Est. Budget: $formattedBudget';
  }

  String get whatsappShareLabel => isGu ? 'WhatsApp શેર' : 'Share WhatsApp';
  String get shareEmptyWarning => isGu
      ? 'શેર કરવા માટે લિસ્ટમાં કોઈ બાકી વસ્તુ નથી'
      : 'No pending items in your list to share';
  String get clearPurchasedLabel =>
      isGu ? 'ખરીદેલી સાફ કરો' : 'Clear Purchased';
  String get resetListLabel => isGu ? 'આખું લિસ્ટ રીસેટ કરો' : 'Reset List';
  String get confirmResetTitle =>
      isGu ? 'લિસ્ટ રીસેટ કરવું છે?' : 'Reset entire list?';
  String get confirmResetBody => isGu
      ? 'શોપિંગ લિસ્ટમાંથી બધી વસ્તુઓ (બાકી અને ખરીદેલી) હટાવી દેવામાં આવશે.'
      : 'This removes all pending and purchased items from the shopping list.';
  String get confirmClearPurchasedTitle =>
      isGu ? 'ખરીદેલી વસ્તુઓ સાફ કરવી છે?' : 'Clear purchased items?';
  String get confirmClearPurchasedBody => isGu
      ? 'ફક્ત ખરીદેલી વસ્તુઓ હટાવવામાં આવશે. બાકી વસ્તુઓ યથાવત રહેશે.'
      : 'Only purchased items will be removed. Pending items stay in your list.';
  String get cancel => isGu ? 'રદ કરો' : 'Cancel';
  String get confirm => isGu ? 'હા, કરો' : 'Confirm';
  String get save => isGu ? 'સેવ કરો' : 'Save';
  String get delete => isGu ? 'કાઢી નાખો' : 'Delete';
  String get undo => isGu ? 'પાછું લાવો' : 'Undo';
  String get edit => isGu ? 'ફેરફાર' : 'Edit';

  String purchasedSectionTitle(int count) =>
      isGu ? 'ખરીદેલી વસ્તુઓ ($count)' : 'Purchased ($count)';

  String get emptyShoppingTitle =>
      isGu ? 'તમારું શોપિંગ લિસ્ટ ખાલી છે' : 'Your shopping list is empty';
  String get emptyShoppingSubtitle => isGu
      ? 'નીચેના "+ વસ્તુ ઉમેરો" બારમાંથી વસ્તુ ઉમેરો અથવા "ઘરનો સ્ટોક" ટેબમાંથી ખતમ થયેલી વસ્તુઓ પસંદ કરો.'
      : 'Tap "+ Add Item" below or mark items Out of Stock from the Home Pantry tab.';

  String get quickAddHint =>
      isGu ? '+ વસ્તુ ઉમેરો (દા.ત. તુવેર દાળ)' : '+ Add item (e.g. Toor Dal)';
  String get quickAddButton => isGu ? 'ઉમેરો' : 'Add';
  String get voiceListening =>
      isGu ? 'બોલો... સાંભળી રહ્યા છીએ' : 'Listening... speak item name';
  String get voiceUnavailable => isGu
      ? 'આ ફોનમાં ઓફલાઇન વોઇસ ઇનપુટ ઉપલબ્ધ નથી. કીબોર્ડના માઇક અથવા ટાઇપ કરીને ઉમેરો.'
      : 'Voice recognition is unavailable. Please type or use keyboard voice input.';

  String get itemNameGuLabel =>
      isGu ? 'વસ્તુનું નામ (ગુજરાતી)' : 'Item Name (Gujarati)';
  String get itemNameEnLabel =>
      isGu ? 'અંગ્રેજી નામ (વૈકલ્પિક)' : 'English Name (Optional)';
  String get quantityLabel => isGu ? 'જથ્થો (Quantity)' : 'Quantity';
  String get unitLabel => isGu ? 'એકમ (Unit)' : 'Unit';
  String get estimatedPriceLabel =>
      isGu ? 'અંદાજિત ભાવ ₹ (વૈકલ્પિક)' : 'Est. Price ₹ (Optional)';
  String get categoryLabel => isGu ? 'કેટેગરી' : 'Category';
  String get editItemTitle => isGu ? 'વસ્તુમાં ફેરફાર કરો' : 'Edit Item';
  String itemRemovedSnackbar(String name) =>
      isGu ? '"$name" લિસ્ટમાંથી હટાવ્યું' : 'Removed "$name" from list';

  // WhatsApp Share Template
  String get shareHeader =>
      isGu ? '🛒 *કરિયાણાનું લિસ્ટ*' : '🛒 *Kariyana Shopping List*';
  String shareFooterBudget(String formattedBudget) => isGu
      ? '💰 *અંદાજિત બજેટ:* $formattedBudget'
      : '💰 *Estimated Budget:* $formattedBudget';

  // Tab 2: Unit-Price Comparator
  String get comparatorSubtitle => isGu
      ? '2 કે 3 પેકેટનો વજન અને ભાવ નાખીને તરત જાણો કયું પેકેટ સૌથી સસ્તું છે'
      : 'Compare 2 or 3 pack sizes side-by-side to find the best value per kg/L/pc';
  String get resetComparator => isGu ? 'રીસેટ' : 'Reset';
  String get addPackC => isGu ? '+ પેક C ઉમેરો' : '+ Add Pack C';
  String get removePackC => isGu ? 'પેક C હટાવો' : 'Remove Pack C';

  String defaultPackTitle(int index) {
    final letter = String.fromCharCode(65 + index);
    return isGu ? 'પેક $letter' : 'Pack $letter';
  }

  String packNamePlaceholder(int index) {
    if (isGu) {
      return switch (index) {
        0 => 'નામ / બ્રાન્ડ (દા.ત. નાનું પેકેટ)',
        1 => 'નામ / બ્રાન્ડ (દા.ત. ફેમિલી પેક)',
        _ => 'નામ / બ્રાન્ડ (દા.ત. જમ્બો પેક)',
      };
    }
    return switch (index) {
      0 => 'Name / Brand (e.g. Small Pack)',
      1 => 'Name / Brand (e.g. Family Pack)',
      _ => 'Name / Brand (e.g. Jumbo Pack)',
    };
  }

  String get priceRupeeLabel => isGu ? 'ભાવ (₹)' : 'Price (₹)';
  String get weightQtyLabel => isGu ? 'વજન / જથ્થો' : 'Weight / Qty';
  String get bestValueBadge =>
      isGu ? 'સૌથી સસ્તું / Best Value ✅' : 'Best Value ✅';

  String perNormalizedUnitText(String formattedPrice, String unitLabel) =>
      isGu ? '$formattedPrice / $unitLabel' : '$formattedPrice / $unitLabel';

  String get comparatorWaitingPrompt => isGu
      ? 'સરખામણી જોવા માટે ઓછામાં ઓછા 2 પેકનો જથ્થો અને ભાવ દાખલ કરો.'
      : 'Enter quantity and price for at least 2 packs to compare instantly.';

  String get comparatorIncompatibleError => isGu
      ? 'અલગ-અલગ એકમ (દા.ત. કિલો અને લિટર) ની સરખામણી ન થઈ શકે. સમાન પ્રકારનો એકમ પસંદ કરો.'
      : 'Cannot compare different unit types (e.g. kg vs L or pcs). Choose matching units.';

  String get comparatorInvalidInputError => isGu
      ? 'કૃપા કરીને 0 થી મોટો સાચો જથ્થો અને ભાવ દાખલ કરો.'
      : 'Please enter valid positive quantity and price values.';

  String get comparatorTieMessage => isGu
      ? 'બધા પેકનો પ્રતિ એકમ ભાવ એકસરખો છે!'
      : 'All compared packs have the exact same unit price!';

  String comparatorSavingsHeadline({
    required String winnerName,
    required String normalizedUnit,
    required String formattedSavings,
    required String percentSaved,
  }) {
    if (isGu) {
      return '$winnerName માં પ્રતિ $normalizedUnit $formattedSavings ની બચત થાય છે ($percentSaved% સસ્તું)';
    }
    return '$winnerName saves $formattedSavings per $normalizedUnit ($percentSaved% cheaper)';
  }

  String comparatorVsHighestNote({
    required String highestName,
    required String normalizedUnit,
    required String formattedSavings,
  }) {
    if (isGu) {
      return '$highestName કરતાં પ્રતિ $normalizedUnit $formattedSavings સસ્તું';
    }
    return 'Saves $formattedSavings per $normalizedUnit vs $highestName';
  }

  // Tab 3: Pantry & Master Catalog
  String get pantrySearchHint => isGu
      ? 'વસ્તુ શોધો (દા.ત. દાળ, તેલ, Dal)...'
      : 'Search pantry items (e.g. Dal, Oil, તેલ)...';
  String get filterAllItems => isGu ? 'બધી વસ્તુઓ' : 'All Items';
  String get filterOutOfStock => isGu ? 'ખતમ થયેલી' : 'Out of Stock';
  String get outOfStockButton => isGu ? 'ઘરમાં ખતમ' : 'Out of Stock';
  String get inStockButton => isGu ? 'સ્ટોકમાં છે' : 'In Stock';
  String get addNewPantryItem => isGu ? 'નવી વસ્તુ' : 'New Item';
  String get addPantryItemTitle =>
      isGu ? 'નવી કરિયાણાની વસ્તુ ઉમેરો' : 'Add Custom Pantry Item';
  String get editPantryItemTitle =>
      isGu ? 'વસ્તુની વિગત સુધારો' : 'Edit Pantry Item';
  String get deletePantryConfirmTitle =>
      isGu ? 'વસ્તુ કાઢી નાખવી છે?' : 'Delete pantry item?';
  String deletePantryConfirmBody(String name) => isGu
      ? '"$name" તમારા ઘરના સ્ટોકમાંથી કાયમ માટે હટાવી દેવામાં આવશે.'
      : 'This will permanently remove "$name" from your Home Pantry catalog.';
  String addedToShoppingFromPantry(String name) => isGu
      ? '"$name" શોપિંગ લિસ્ટમાં ઉમેરાઈ ગઈ ✓'
      : 'Added "$name" to Shopping List ✓';
  String markedInStockSnackbar(String name) => isGu
      ? '"$name" સ્ટોકમાં છે તરીકે નોંધાયું'
      : 'Marked "$name" as In Stock';
  String pantryCountSummary(int total, int outOfStock) => isGu
      ? 'કુલ $total વસ્તુઓ • $outOfStock ઘરમાં ખતમ'
      : '$total items total • $outOfStock out of stock';
  String get emptyPantrySearch =>
      isGu ? 'કોઈ વસ્તુ મળી નથી' : 'No matching items found';
  String get nameRequiredError =>
      isGu ? 'કૃપા કરીને વસ્તુનું નામ લખો' : 'Please enter an item name';
  String get validQtyError =>
      isGu ? 'સાચો જથ્થો દાખલ કરો' : 'Enter a valid quantity';
}
