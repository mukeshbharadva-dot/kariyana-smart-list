# Kariyana Smart List (કરિયાણા સ્માર્ટ લિસ્ટ)

A complete, **100% offline** cross-platform mobile grocery application for **Android** and **iOS**, built with **Flutter (Material 3)**, **Riverpod**, and **SQLite (`sqflite`)**.

## Features
- **Gujarati-First Bilingual UI:** Defaults to clear, natural Gujarati (`ગુજરાતી`) with instant one-tap switching to English (`EN`) and Light / Dark / System Material 3 themes (warm emerald green & saffron palette).
- **100% Offline, Zero Login:** All data lives locally in SQLite + `shared_preferences`. No internet permission is requested in the production Android manifest.
- **Tab 1 — શોપિંગ લિસ્ટ (Shopping List):**
  - Category filter chips (`બધું`, `અનાજ અને કઠોળ`, `મસાલા`, `તેલ અને ઘી`, `શાકભાજી અને ફળ`, `દૂધ અને ડેરી`, `નાસ્તો અને બિસ્કિટ`, `સાબુ અને સફાઈ`)
  - Large thumb-friendly checklist cards with smooth animated check-off into a collapsible **ખરીદેલી વસ્તુઓ (Purchased)** section
  - Floating `+ વસ્તુ ઉમેરો` quick-add bar with autocomplete from the 95-item Gujarati catalog + optional on-device voice entry (`gu_IN` / `en_IN`)
  - Live counter (`બાકી: X વસ્તુઓ | અંદાજિત બજેટ: ₹Y`), one-tap **WhatsApp Share** grouped by category with emojis, and **Clear Purchased / Reset List**
- **Tab 2 — ભાવ સરખામણી (Smart Unit-Price Comparator):**
  - Real-time comparison of 2 or 3 pack sizes across `g`, `kg`, `ml`, `L`, and `pcs`
  - Automatic unit normalization (`per 1 kg`, `per 1 L`, `per 1 pc`), unit-mismatch detection, green **સૌથી સસ્તું / Best Value ✅** highlight, exact rupee & percentage savings, and quick Reset
- **Tab 3 — ઘરનો સ્ટોક (Pantry & Master Catalog):**
  - 95 pre-loaded authentic Gujarati household items
  - One-tap **ઘરમાં ખતમ (Out of Stock)** toggle that automatically adds items to Tab 1 (and syncs back to In Stock when purchased)
  - Full add, edit, search, and delete support

## Build & Run Commands

```bash
# 1. Install Flutter dependencies
flutter pub get

# 2. Run static analysis & automated unit/widget tests
flutter analyze
flutter test

# 3. Build installable Android release APK
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk

# 4. Build iOS Xcode archive / IPA (requires macOS + Xcode)
cd ios && pod install && cd ..
flutter build ipa --release
```
