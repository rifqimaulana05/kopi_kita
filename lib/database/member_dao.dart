import 'package:sqflite/sqflite.dart';
import '../models/member.dart';
import 'database_helper.dart';

class MemberDao {
  Future<Database> get _db => DatabaseHelper.instance.database;

  Future<List<Member>> getAll({String query = ''}) async {
    final db = await _db;
    final rows = await db.query(
      'members',
      where: query.isEmpty ? null : 'name LIKE ? OR phone LIKE ?',
      whereArgs: query.isEmpty ? null : ['%$query%', '%$query%'],
      orderBy: 'name',
    );
    return rows.map(Member.fromMap).toList();
  }

  Future<int> insert(Member m) async {
    final db = await _db;
    return db.insert('members', m.toMap()..remove('id'));
  }

  Future<int> update(Member m) async {
    final db = await _db;
    return db.update('members', m.toMap(), where: 'id = ?', whereArgs: [m.id]);
  }

  Future<int> delete(int id) async {
    final db = await _db;
    return db.delete('members', where: 'id = ?', whereArgs: [id]);
  }

  /// Jumlah pesanan milik member ini (untuk melarang penghapusan).
  Future<int> countTransactions(int memberId) async {
    final db = await _db;
    final rows = await db.rawQuery(
        'SELECT COUNT(*) FROM transactions WHERE member_id = ?', [memberId]);
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  Future<bool> phoneExists(String phone, {int? excludeId}) async {
    final db = await _db;
    final rows = excludeId == null
        ? await db.rawQuery(
            'SELECT COUNT(*) FROM members WHERE phone = ?', [phone])
        : await db.rawQuery(
            'SELECT COUNT(*) FROM members WHERE phone = ? AND id != ?',
            [phone, excludeId]);
    return (Sqflite.firstIntValue(rows) ?? 0) > 0;
  }
}
