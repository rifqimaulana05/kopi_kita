import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// 5 tabel sqlite:
/// categories <- menus (category_id) <- transaction_items (menu_id)
/// members <- transactions (member_id) <- transaction_items (transaction_id)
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
      version: 3,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) => _createAll(db),
      // Versi 1 (skema lama) dibuang dan dibuat ulang.
      onUpgrade: (db, oldVersion, newVersion) async {
        await db.execute('DROP TABLE IF EXISTS transaction_items');
        await db.execute('DROP TABLE IF EXISTS transactions');
        await db.execute('DROP TABLE IF EXISTS members');
        await db.execute('DROP TABLE IF EXISTS menus');
        await db.execute('DROP TABLE IF EXISTS categories');
        await _createAll(db);
      },
    );
  }

  Future<void> _createAll(Database db) async {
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
        description TEXT,
        price INTEGER NOT NULL,
        category_id INTEGER NOT NULL,
        is_favorite INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (category_id) REFERENCES categories (id)
      )''');
    await db.execute('''
      CREATE TABLE members (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT NOT NULL,
        points INTEGER NOT NULL DEFAULT 0
      )''');
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_name TEXT NOT NULL,
        member_id INTEGER,
        pickup_time TEXT NOT NULL,
        notes TEXT,
        status TEXT NOT NULL DEFAULT 'Menunggu',
        total INTEGER NOT NULL,
        points_earned INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        FOREIGN KEY (member_id) REFERENCES members (id)
      )''');
    await db.execute('''
      CREATE TABLE transaction_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        transaction_id INTEGER NOT NULL,
        menu_id INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        price INTEGER NOT NULL,
        FOREIGN KEY (transaction_id) REFERENCES transactions (id) ON DELETE CASCADE,
        FOREIGN KEY (menu_id) REFERENCES menus (id)
      )''');

    // Data awal supaya aplikasi tidak kosong saat pertama dibuka.
    await db.insert(
        'members', {'name': 'Budi Santoso', 'phone': '081234567890', 'points': 120});
    await db.insert(
        'members', {'name': 'Siti Aminah', 'phone': '081298765432', 'points': 40});
    final kopi = await db.insert('categories',
        {'name': 'Kopi', 'description': 'Minuman berbahan dasar kopi'});
    final nonKopi = await db.insert('categories',
        {'name': 'Non-Kopi', 'description': 'Teh, matcha, dan minuman lain'});
    final makanan = await db.insert(
        'categories', {'name': 'Makanan', 'description': 'Camilan dan roti'});

    Future<void> addMenu(String name, String desc, int price, int cat,
        {bool fav = false}) async {
      await db.insert('menus', {
        'name': name,
        'description': desc,
        'price': price,
        'category_id': cat,
        'is_favorite': fav ? 1 : 0,
      });
    }

    await addMenu('Espresso', 'Kuat, pekat, dan berkarakter', 18000, kopi);
    await addMenu('Americano', 'Halus dan klasik', 20000, kopi);
    await addMenu('Cappuccino', 'Espresso dengan susu steam dan foam lembut',
        26000, kopi,
        fav: true);
    await addMenu('Cafe Latte', 'Creamy dan smooth', 28000, kopi);
    await addMenu('Mocha', 'Perpaduan coklat dan kopi', 30000, kopi);
    await addMenu('Es Teh Lemon', 'Segar dengan perasan lemon', 15000, nonKopi);
    await addMenu('Matcha Latte', 'Matcha premium dengan susu', 29000, nonKopi);
    await addMenu('Croissant', 'Berlapis, renyah, dan harum mentega', 22000,
        makanan,
        fav: true);
    await addMenu('Blueberry Muffin', 'Lembut dengan isian blueberry', 20000,
        makanan);
    await addMenu('Avocado Toast', 'Roti panggang dengan alpukat segar',
        32000, makanan);
    await addMenu('Flat White', 'Espresso ganda dengan susu microfoam',
        27000, kopi);
    await addMenu('Kopi Susu Gula Aren', 'Kopi susu dengan manis gula aren',
        24000, kopi,
        fav: true);
    await addMenu('Affogato', 'Espresso panas di atas es krim vanila', 32000,
        kopi);
    await addMenu('Chocolate', 'Coklat pekat dengan susu', 26000, nonKopi);
    await addMenu('Thai Tea', 'Teh Thailand manis dan creamy', 20000, nonKopi);
    await addMenu('Pisang Goreng Keju', 'Renyah di luar, lumer di dalam',
        18000, makanan);
    await addMenu('Roti Bakar Coklat', 'Roti bakar dengan selai coklat', 17000,
        makanan);
  }
}
