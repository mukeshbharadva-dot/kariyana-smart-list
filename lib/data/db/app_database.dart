import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../seed/gujarati_pantry_seed.dart';

class AppDatabase {
  AppDatabase({this.customDbPath});

  static const String _dbFileName = 'kariyana_smart_list.db';
  static const int _dbVersion = 1;

  static const String tablePantry = 'pantry_items';
  static const String tableShopping = 'shopping_items';

  final String? customDbPath;
  Database? _database;

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    _database = await _open();
    return _database!;
  }

  Future<Database> _open() async {
    final path = customDbPath ?? p.join(await getDatabasesPath(), _dbFileName);
    return openDatabase(
      path,
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _createSchema(db);
        await _seedInitialPantry(db);
      },
    );
  }

  Future<void> _createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE $tablePantry (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name_gu TEXT NOT NULL,
        name_en TEXT NOT NULL,
        category_id TEXT NOT NULL,
        default_qty REAL NOT NULL DEFAULT 1,
        default_unit TEXT NOT NULL,
        default_price REAL,
        is_out_of_stock INTEGER NOT NULL DEFAULT 0,
        is_custom INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableShopping (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        pantry_item_id INTEGER,
        name_gu TEXT NOT NULL,
        name_en TEXT NOT NULL,
        category_id TEXT NOT NULL,
        quantity REAL NOT NULL DEFAULT 1,
        unit TEXT NOT NULL,
        estimated_price REAL,
        is_purchased INTEGER NOT NULL DEFAULT 0,
        purchased_at INTEGER,
        created_at INTEGER NOT NULL,
        FOREIGN KEY (pantry_item_id) REFERENCES $tablePantry(id) ON DELETE SET NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_pantry_category ON $tablePantry(category_id)',
    );
    await db.execute(
      'CREATE INDEX idx_shopping_purchased ON $tableShopping(is_purchased)',
    );
    await db.execute(
      'CREATE INDEX idx_shopping_pantry_id ON $tableShopping(pantry_item_id)',
    );
  }

  Future<void> _seedInitialPantry(Database db) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final batch = db.batch();
    for (var i = 0; i < gujaratiMasterPantrySeed.length; i++) {
      final entry = gujaratiMasterPantrySeed[i];
      batch.insert(
        tablePantry,
        entry.toPantryItem(now + i).toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> close() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
    }
    _database = null;
  }
}
