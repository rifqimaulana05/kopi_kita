import 'package:sqflite/sqflite.dart';
import '../models/menu_item.dart';
import 'database_helper.dart';

/// Pilihan urutan daftar menu. Nilai SQL-nya tetap di sini (whitelist)
/// supaya tidak ada string mentah dari UI yang masuk ke ORDER BY.
enum MenuSort {
  nameAsc('A–Z', 'm.name'),
  priceAsc('Termurah', 'm.price ASC, m.name'),
  priceDesc('Termahal', 'm.price DESC, m.name');

  final String label;
  final String sql;
  const MenuSort(this.label, this.sql);
}

class MenuDao {
  Future<Database> get _db => DatabaseHelper.instance.database;

  static const _selectJoin = '''
    SELECT m.*, c.name AS category_name
    FROM menus m
    JOIN categories c ON c.id = m.category_id
  ''';

  Future<List<MenuItem>> getAll({
    String query = '',
    int? categoryId,
    MenuSort orderBy = MenuSort.nameAsc,
  }) async {
    final db = await _db;
    final where = <String>[];
    final args = <Object?>[];
    if (query.isNotEmpty) {
      where.add('m.name LIKE ?');
      args.add('%$query%');
    }
    if (categoryId != null) {
      where.add('m.category_id = ?');
      args.add(categoryId);
    }
    final rows = await db.rawQuery('''
      $_selectJoin
      ${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}'}
      ORDER BY ${orderBy.sql}
    ''', args);
    return rows.map(MenuItem.fromMap).toList();
  }

  Future<List<MenuItem>> getFavorites() async {
    final db = await _db;
    final rows = await db
        .rawQuery('$_selectJoin WHERE m.is_favorite = 1 ORDER BY m.name');
    return rows.map(MenuItem.fromMap).toList();
  }

  /// Menu paling banyak terjual; kalau belum ada transaksi, urut nama.
  Future<List<MenuItem>> getPopular({int limit = 6}) async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT m.*, c.name AS category_name
      FROM menus m
      JOIN categories c ON c.id = m.category_id
      LEFT JOIN (
        SELECT menu_id, SUM(quantity) AS sold
        FROM transaction_items GROUP BY menu_id
      ) s ON s.menu_id = m.id
      ORDER BY COALESCE(s.sold, 0) DESC, m.name
      LIMIT ?
    ''', [limit]);
    return rows.map(MenuItem.fromMap).toList();
  }

  Future<int> insert(MenuItem m) async {
    final db = await _db;
    return db.insert('menus', m.toMap()..remove('id'));
  }

  Future<int> update(MenuItem m) async {
    final db = await _db;
    return db.update('menus', m.toMap(), where: 'id = ?', whereArgs: [m.id]);
  }

  Future<int> setFavorite(int id, bool value) async {
    final db = await _db;
    return db.update('menus', {'is_favorite': value ? 1 : 0},
        where: 'id = ?', whereArgs: [id]);
  }

  Future<int> delete(int id) async {
    final db = await _db;
    return db.delete('menus', where: 'id = ?', whereArgs: [id]);
  }

  /// Jumlah transaksi yang memakai menu ini (untuk melarang penghapusan).
  Future<int> countTransactions(int menuId) async {
    final db = await _db;
    final rows = await db.rawQuery(
        'SELECT COUNT(*) FROM transaction_items WHERE menu_id = ?', [menuId]);
    return Sqflite.firstIntValue(rows) ?? 0;
  }
}
