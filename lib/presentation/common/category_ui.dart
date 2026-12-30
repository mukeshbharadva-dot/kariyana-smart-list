import 'package:flutter/material.dart';

import '../../domain/models/grocery_category.dart';

extension GroceryCategoryUi on GroceryCategory {
  Color get accentColor {
    switch (this) {
      case GroceryCategory.grainsPulses:
        return const Color(0xFFB4690E);
      case GroceryCategory.spices:
        return const Color(0xFFC62828);
      case GroceryCategory.oilGhee:
        return const Color(0xFFD9820B);
      case GroceryCategory.vegFruits:
        return const Color(0xFF1B8A4B);
      case GroceryCategory.dairy:
        return const Color(0xFF1E6FA8);
      case GroceryCategory.snacks:
        return const Color(0xFF8B4C9E);
      case GroceryCategory.soapCleaning:
        return const Color(0xFF007B83);
    }
  }

  IconData get icon {
    switch (this) {
      case GroceryCategory.grainsPulses:
        return Icons.grain_rounded;
      case GroceryCategory.spices:
        return Icons.local_fire_department_rounded;
      case GroceryCategory.oilGhee:
        return Icons.water_drop_rounded;
      case GroceryCategory.vegFruits:
        return Icons.eco_rounded;
      case GroceryCategory.dairy:
        return Icons.local_drink_rounded;
      case GroceryCategory.snacks:
        return Icons.cookie_rounded;
      case GroceryCategory.soapCleaning:
        return Icons.cleaning_services_rounded;
    }
  }
}
