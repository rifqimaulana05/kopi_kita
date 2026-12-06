import 'package:flutter/material.dart';
import '../database/dashboard_dao.dart';
import '../database/transaction_dao.dart';
import '../models/transaction_item.dart';
import '../utils/format.dart';

class _DashboardData {
  final Map<String, int> summary;
  final List<TransactionItem> recent;
  _DashboardData(this.summary, this.recent);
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
    final all = await TransactionDao().getAll();
    return _DashboardData(summary, all.take(5).toList());
  }

  Future<void> _refresh() async {
    final f = _load();
    setState(() => _future = f);
    await f;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kopi Kita')),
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
          final recent = snap.data!.recent;
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Ringkasan', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.5,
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
                        label: 'Total Transaksi',
                        value: '${s['transactions']}'),
                    _StatCard(
                        icon: Icons.payments,
                        label: 'Total Penjualan',
                        value: rupiah(s['revenue'] ?? 0)),
                  ],
                ),
                const SizedBox(height: 24),
                Text('Transaksi terbaru',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                if (recent.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                        child: Text(
                            'Belum ada transaksi.\nBuat transaksi pertama di tab Transaksi.',
                            textAlign: TextAlign.center)),
                  )
                else
                  for (final t in recent)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('${t.menuName} x${t.quantity}'),
                      subtitle: Text('${t.customerName} • ${tanggal(t.createdAt)}'),
                      trailing: Text(rupiah(t.total),
                          style: const TextStyle(fontWeight: FontWeight.bold)),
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
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: scheme.onPrimaryContainer),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(color: scheme.onPrimaryContainer)),
          ),
          Text(label, style: TextStyle(color: scheme.onPrimaryContainer)),
        ],
      ),
    );
  }
}
