import 'package:sqflite/sqflite.dart';
import '../models/order_status.dart';
import '../models/transaction_line.dart';
import '../models/transaction_record.dart';
import '../services/cart_service.dart';
import 'database_helper.dart';

class TransactionDao {
  Future<Database> get _db => DatabaseHelper.instance.database;

  static const _select = '''
      SELECT t.*,
        (SELECT name FROM members WHERE id = t.member_id) AS member_name,
        (SELECT COALESCE(SUM(ti.quantity), 0)
           FROM transaction_items ti WHERE ti.transaction_id = t.id) AS item_count,
        (SELECT GROUP_CONCAT(m.name, ', ')
           FROM transaction_items ti JOIN menus m ON m.id = ti.menu_id
           WHERE ti.transaction_id = t.id) AS menu_names
      FROM transactions t''';

  /// [status] null = semua status.
  Future<List<TransactionRecord>> getAll(
      {String query = '', String? status}) async {
    final db = await _db;
    final where = <String>[];
    final args = <Object?>[];
    if (query.isNotEmpty) {
      where.add('''(t.customer_name LIKE ?
         OR EXISTS (SELECT 1 FROM transaction_items ti
                    JOIN menus m ON m.id = ti.menu_id
                    WHERE ti.transaction_id = t.id AND m.name LIKE ?))''');
      args.addAll(['%$query%', '%$query%']);
    }
    if (status != null) {
      where.add('t.status = ?');
      args.add(status);
    }
    final rows = await db.rawQuery('''
      $_select
      ${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}'}
      ORDER BY t.created_at DESC
    ''', args);
    return rows.map(TransactionRecord.fromMap).toList();
  }

  Future<TransactionRecord?> getById(int id) async {
    final db = await _db;
    final rows = await db.rawQuery('$_select WHERE t.id = ?', [id]);
    return rows.isEmpty ? null : TransactionRecord.fromMap(rows.first);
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

  /// Simpan keranjang sebagai satu pesanan pick up (atomik), status awal Menunggu.
  Future<int> create({
    required String customerName,
    int? memberId,
    required String pickupTime,
    String notes = '',
    required List<CartLine> lines,
  }) async {
    final db = await _db;
    return db.transaction((txn) async {
      final total = lines.fold<int>(0, (sum, l) => sum + l.subtotal);
      final id = await txn.insert('transactions', {
        'customer_name': customerName,
        'member_id': memberId,
        'pickup_time': pickupTime,
        'notes': notes,
        'status': OrderStatus.menunggu,
        'total': total,
        'points_earned': 0,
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

  /// Ubah status. Saat berubah ke Selesai dan pemesan member, poin ditambahkan
  /// sekali saja (points_earned > 0 menandakan poin sudah diberikan).
  /// Mengembalikan false jika perpindahan status tidak valid.
  Future<bool> updateStatus(int id, String newStatus) async {
    final db = await _db;
    return db.transaction((txn) async {
      final rows = await txn.query('transactions',
          where: 'id = ?', whereArgs: [id], limit: 1);
      if (rows.isEmpty) return false;
      final row = rows.first;
      final current = row['status'] as String;

      final valid = newStatus == OrderStatus.next(current) ||
          (newStatus == OrderStatus.dibatalkan && OrderStatus.canCancel(current));
      if (!valid) return false;

      final values = <String, Object?>{'status': newStatus};
      final memberId = row['member_id'] as int?;
      final already = (row['points_earned'] as int?) ?? 0;
      if (newStatus == OrderStatus.selesai && memberId != null && already == 0) {
        final pts = OrderStatus.pointsFor(row['total'] as int);
        if (pts > 0) {
          values['points_earned'] = pts;
          await txn.rawUpdate(
              'UPDATE members SET points = points + ? WHERE id = ?',
              [pts, memberId]);
        }
      }
      await txn.update('transactions', values,
          where: 'id = ?', whereArgs: [id]);
      return true;
    });
  }

  /// Item ikut terhapus (ON DELETE CASCADE). Poin yang sudah diberikan ditarik kembali.
  Future<int> delete(int id) async {
    final db = await _db;
    return db.transaction((txn) async {
      final rows = await txn.query('transactions',
          columns: ['member_id', 'points_earned'],
          where: 'id = ?',
          whereArgs: [id],
          limit: 1);
      if (rows.isNotEmpty) {
        final memberId = rows.first['member_id'] as int?;
        final pts = (rows.first['points_earned'] as int?) ?? 0;
        if (memberId != null && pts > 0) {
          await txn.rawUpdate(
              'UPDATE members SET points = MAX(points - ?, 0) WHERE id = ?',
              [pts, memberId]);
        }
      }
      return txn.delete('transactions', where: 'id = ?', whereArgs: [id]);
    });
  }
}
