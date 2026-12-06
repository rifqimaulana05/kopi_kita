import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Membuka database sqlite dan membuat 3 tabel:
/// categories  <-  menus (category_id)  <-  transactions (menu_id)
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _db;

  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'kopi_kita.db');
    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT
      )''');
    await db.execute('''
      CREATE TABLE menus (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        price INTEGER NOT NULL,
        category_id INTEGER NOT NULL,
        FOREIGN KEY (category_id) REFERENCES categories (id)
      )''');
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        menu_id INTEGER NOT NULL,
        customer_name TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        total INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (menu_id) REFERENCES menus (id)
      )''');

    // Data awal supaya aplikasi tidak kosong saat pertama dibuka.
    final kopi = await db.insert('categories',
        {'name': 'Kopi', 'description': 'Minuman berbahan dasar kopi'});
    final nonKopi = await db.insert('categories',
        {'name': 'Non-Kopi', 'description': 'Teh, coklat, dan minuman lain'});
    final snack = await db.insert(
        'categories', {'name': 'Makanan', 'description': 'Camilan dan roti'});
    await db.insert('menus',
        {'name': 'Espresso', 'price': 18000, 'category_id': kopi});
    await db.insert('menus',
        {'name': 'Cafe Latte', 'price': 28000, 'category_id': kopi});
    await db.insert('menus',
        {'name': 'Es Teh Lemon', 'price': 15000, 'category_id': nonKopi});
    await db.insert('menus',
        {'name': 'Croissant', 'price': 22000, 'category_id': snack});
  }
}
