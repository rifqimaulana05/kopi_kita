import 'package:sqflite/sqflite.dart';
import '../models/transaction_item.dart';
import 'database_helper.dart';

class TransactionDao {
  Future<Database> get _db => DatabaseHelper.instance.database;

  Future<List<TransactionItem>> getAll({String query = ''}) async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT t.*, m.name AS menu_name
      FROM transactions t
      JOIN menus m ON m.id = t.menu_id
      ${query.isEmpty ? '' : 'WHERE t.customer_name LIKE ? OR m.name LIKE ?'}
      ORDER BY t.created_at DESC
    ''', query.isEmpty ? [] : ['%$query%', '%$query%']);
    return rows.map(TransactionItem.fromMap).toList();
  }

  Future<int> insert(TransactionItem t) async {
    final db = await _db;
    return db.insert('transactions', t.toMap()..remove('id'));
  }

  Future<int> update(TransactionItem t) async {
    final db = await _db;
    return db
        .update('transactions', t.toMap(), where: 'id = ?', whereArgs: [t.id]);
  }

  Future<int> delete(int id) async {
    final db = await _db;
    return db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }
}
