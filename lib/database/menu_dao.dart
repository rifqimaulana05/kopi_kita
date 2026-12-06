import 'package:sqflite/sqflite.dart';
import '../models/menu_item.dart';
import 'database_helper.dart';

class MenuDao {
  Future<Database> get _db => DatabaseHelper.instance.database;

  Future<List<MenuItem>> getAll({String query = '', int? categoryId}) async {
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
      SELECT m.*, c.name AS category_name
      FROM menus m
      JOIN categories c ON c.id = m.category_id
      ${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}'}
      ORDER BY m.name
    ''', args);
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

  Future<int> delete(int id) async {
    final db = await _db;
    return db.delete('menus', where: 'id = ?', whereArgs: [id]);
  }

  /// Jumlah transaksi yang memakai menu ini (untuk melarang penghapusan).
  Future<int> countTransactions(int menuId) async {
    final db = await _db;
    final rows = await db.rawQuery(
        'SELECT COUNT(*) FROM transactions WHERE menu_id = ?', [menuId]);
    return Sqflite.firstIntValue(rows) ?? 0;
  }
}
