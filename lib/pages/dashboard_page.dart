import 'package:flutter/material.dart';
import '../database/dashboard_dao.dart';
import '../database/menu_dao.dart';
import '../database/transaction_dao.dart';
import '../models/menu_item.dart';
import '../models/transaction_record.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../widgets/cart_button.dart';
import '../widgets/menu_thumb.dart';
import '../widgets/status_badge.dart';
import 'menu_detail_page.dart';
import 'transaction_detail_page.dart';

class _DashboardData {
  final Map<String, int> summary;
  final List<MenuItem> popular;
  final List<TransactionRecord> recent;
  _DashboardData(this.summary, this.popular, this.recent);
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late Future<_DashboardData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_DashboardData> _load() async {
    final summary = await DashboardDao().getSummary();
    final popular = await MenuDao().getPopular(limit: 6);
    final all = await TransactionDao().getAll();
    return _DashboardData(summary, popular, all.take(5).toList());
  }

  Future<void> _refresh() async {
    final f = _load();
    setState(() => _future = f);
    await f;
  }

  Future<void> _open(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    if (!mounted) return;
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Selamat datang,',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppColors.muted)),
            Text('Kopi Kita'),
          ],
        ),
        actions: const [CartButton()],
      ),
      body: FutureBuilder<_DashboardData>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError || snap.data == null) {
            return const Center(child: Text('Gagal memuat data dashboard'));
          }
          final s = snap.data!.summary;
          final popular = snap.data!.popular;
          final recent = snap.data!.recent;
          final revenue = s['revenue'] ?? 0;
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                // Banner ringkasan penjualan
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.green,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Total Penjualan (pesanan selesai)',
                          style: TextStyle(color: Colors.white70)),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(rupiah(revenue),
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.w800)),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${s['completed']} pesanan selesai • ${s['member_points']} poin member',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.7,
                  children: [
                    _StatCard(
                        icon: Icons.local_cafe,
                        label: 'Total Menu',
                        value: '${s['menus']}'),
                    _StatCard(
                        icon: Icons.category,
                        label: 'Total Kategori',
                        value: '${s['categories']}'),
                    _StatCard(
                        icon: Icons.receipt_long,
                        label: 'Total Pesanan',
                        value: '${s['transactions']}'),
                    _StatCard(
                        icon: Icons.pending_actions,
                        label: 'Pesanan Aktif',
                        value: '${s['active']}'),
                    _StatCard(
                        icon: Icons.card_membership,
                        label: 'Member',
                        value: '${s['members']}'),
                    _StatCard(
                        icon: Icons.favorite,
                        label: 'Menu Favorit',
                        value: '${s['favorites']}'),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('Menu Populer',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                if (popular.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(child: Text('Belum ada menu.')),
                  )
                else
                  SizedBox(
                    height: 150,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: popular.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (_, i) {
                        final m = popular[i];
                        return InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => _open(MenuDetailPage(item: m)),
                          child: Container(
                            width: 130,
                            padding: const EdgeInsets.all(10),
                            decoration: cardDecoration(),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  height: 64,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: AppColors.sand,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(iconForCategory(m.categoryName),
                                      size: 32, color: AppColors.green),
                                ),
                                const SizedBox(height: 8),
                                Text(m.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700)),
                                Text(rupiah(m.price),
                                    style: const TextStyle(
                                        color: AppColors.green,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 24),
                const Text('Pesanan Terbaru',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                if (recent.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                          'Belum ada pesanan.\nTambahkan menu ke keranjang lalu pesan.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.muted)),
                    ),
                  )
                else
                  for (final t in recent)
                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: cardDecoration(),
                      child: ListTile(
                        onTap: () =>
                            _open(TransactionDetailPage(transaction: t)),
                        title: Text('Pesanan #${t.id} • ${t.customerName}',
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Align(
                              alignment: Alignment.centerLeft,
                              child: StatusBadge(t.status)),
                        ),
                        trailing: Text(rupiah(t.total),
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.green)),
                      ),
                    ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _StatCard(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: cardDecoration(),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
                color: AppColors.sand, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: AppColors.green),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w800)),
                Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
