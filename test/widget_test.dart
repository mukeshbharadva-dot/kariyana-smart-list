import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kariyana_smart_list/app.dart';
import 'package:kariyana_smart_list/data/db/app_database.dart';
import 'package:kariyana_smart_list/providers/app_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('launches in Gujarati with 3 bottom tabs and live comparator', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final testDb = AppDatabase(customDbPath: inMemoryDatabasePath);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(testDb),
        ],
        child: const KariyanaApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Gujarati default tabs
    expect(find.text('શોપિંગ લિસ્ટ'), findsWidgets);
    expect(find.text('ભાવ સરખામણી'), findsOneWidget);
    expect(find.text('ઘરનો સ્ટોક'), findsOneWidget);

    // Switch to Tab 2 (Unit Price Comparator)
    await tester.tap(find.text('ભાવ સરખામણી'));
    await tester.pumpAndSettle();

    expect(find.text('પેક A'), findsOneWidget);
    expect(find.text('પેક B'), findsOneWidget);

    // Quick toggle language to English
    await tester.tap(find.text('ગુ / EN'));
    await tester.pumpAndSettle();

    expect(find.text('Shopping List'), findsOneWidget);
    expect(find.text('Price Compare'), findsWidgets);
    expect(find.text('Home Pantry'), findsOneWidget);

    await testDb.close();
  });
}
