import 'package:sqflite/sqflite.dart';
import 'database_helper.dart';

class DashboardDao {
  Future<Map<String, int>> getSummary() async {
    final db = await DatabaseHelper.instance.database;
    Future<int> scalar(String sql) async =>
        Sqflite.firstIntValue(await db.rawQuery(sql)) ?? 0;
    return {
      'categories': await scalar('SELECT COUNT(*) FROM categories'),
      'menus': await scalar('SELECT COUNT(*) FROM menus'),
      'favorites':
          await scalar('SELECT COUNT(*) FROM menus WHERE is_favorite = 1'),
      'transactions': await scalar('SELECT COUNT(*) FROM transactions'),
      'active': await scalar(
          "SELECT COUNT(*) FROM transactions WHERE status IN ('Menunggu','Diproses','Siap Diambil')"),
      'completed': await scalar(
          "SELECT COUNT(*) FROM transactions WHERE status = 'Selesai'"),
      // Penjualan hanya dari pesanan Selesai.
      'revenue': await scalar(
          "SELECT COALESCE(SUM(total), 0) FROM transactions WHERE status = 'Selesai'"),
      'members': await scalar('SELECT COUNT(*) FROM members'),
      'member_points':
          await scalar('SELECT COALESCE(SUM(points), 0) FROM members'),
    };
  }
}
