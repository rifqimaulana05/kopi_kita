import 'package:sqflite/sqflite.dart';
import '../models/transaction_line.dart';
import '../models/transaction_record.dart';
import '../services/cart_service.dart';
import 'database_helper.dart';

class TransactionDao {
  Future<Database> get _db => DatabaseHelper.instance.database;

  Future<List<TransactionRecord>> getAll({String query = ''}) async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT t.*,
        (SELECT COALESCE(SUM(ti.quantity), 0)
           FROM transaction_items ti WHERE ti.transaction_id = t.id) AS item_count,
        (SELECT GROUP_CONCAT(m.name, ', ')
           FROM transaction_items ti JOIN menus m ON m.id = ti.menu_id
           WHERE ti.transaction_id = t.id) AS menu_names
      FROM transactions t
      ${query.isEmpty ? '' : '''
      WHERE t.customer_name LIKE ?
         OR EXISTS (SELECT 1 FROM transaction_items ti
                    JOIN menus m ON m.id = ti.menu_id
                    WHERE ti.transaction_id = t.id AND m.name LIKE ?)'''}
      ORDER BY t.created_at DESC
    ''', query.isEmpty ? [] : ['%$query%', '%$query%']);
    return rows.map(TransactionRecord.fromMap).toList();
  }

  Future<List<TransactionLine>> getLines(int transactionId) async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT ti.*, m.name AS menu_name
      FROM transaction_items ti
      JOIN menus m ON m.id = ti.menu_id
      WHERE ti.transaction_id = ?
      ORDER BY ti.id
    ''', [transactionId]);
    return rows.map(TransactionLine.fromMap).toList();
  }

  /// Simpan keranjang sebagai satu transaksi (atomik).
  Future<int> create(String customerName, List<CartLine> lines) async {
    final db = await _db;
    return db.transaction((txn) async {
      final total = lines.fold<int>(0, (sum, l) => sum + l.subtotal);
      final id = await txn.insert('transactions', {
        'customer_name': customerName,
        'total': total,
        'created_at': DateTime.now().toIso8601String(),
      });
      for (final l in lines) {
        await txn.insert('transaction_items', {
          'transaction_id': id,
          'menu_id': l.menu.id,
          'quantity': l.quantity,
          'price': l.menu.price,
        });
      }
      return id;
    });
  }

  /// Item transaksi ikut terhapus (ON DELETE CASCADE).
  Future<int> delete(int id) async {
    final db = await _db;
    return db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }
}
