import 'package:sqflite/sqflite.dart';
import '../models/category.dart';
import 'database_helper.dart';

class CategoryDao {
  Future<Database> get _db => DatabaseHelper.instance.database;

  Future<List<Category>> getAll({String query = ''}) async {
    final db = await _db;
    final rows = await db.query(
      'categories',
      where: query.isEmpty ? null : 'name LIKE ?',
      whereArgs: query.isEmpty ? null : ['%$query%'],
      orderBy: 'name',
    );
    return rows.map(Category.fromMap).toList();
  }

  Future<int> insert(Category c) async {
    final db = await _db;
    return db.insert('categories', c.toMap()..remove('id'));
  }

  Future<int> update(Category c) async {
    final db = await _db;
    return db
        .update('categories', c.toMap(), where: 'id = ?', whereArgs: [c.id]);
  }

  Future<int> delete(int id) async {
    final db = await _db;
    return db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  /// Jumlah menu yang memakai kategori ini (untuk melarang penghapusan).
  Future<int> countMenus(int categoryId) async {
    final db = await _db;
    final rows = await db.rawQuery(
        'SELECT COUNT(*) FROM menus WHERE category_id = ?', [categoryId]);
    return Sqflite.firstIntValue(rows) ?? 0;
  }
}
