import 'package:flutter/material.dart';
import '../database/transaction_dao.dart';
import '../models/transaction_line.dart';
import '../models/transaction_record.dart';
import '../utils/app_theme.dart';
import '../utils/dialogs.dart';
import '../utils/format.dart';

class TransactionDetailPage extends StatefulWidget {
  final TransactionRecord transaction;
  const TransactionDetailPage({super.key, required this.transaction});

  @override
  State<TransactionDetailPage> createState() => _TransactionDetailPageState();
}

class _TransactionDetailPageState extends State<TransactionDetailPage> {
  final _dao = TransactionDao();
  late Future<List<TransactionLine>> _future;

  TransactionRecord get _t => widget.transaction;

  @override
  void initState() {
    super.initState();
    _future = _dao.getLines(_t.id!);
  }

  Future<void> _delete() async {
    final ok = await confirmDelete(context, 'Hapus pesanan?',
        'Pesanan #${_t.id} atas nama ${_t.customerName} akan dihapus.');
    if (!ok || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    await _dao.delete(_t.id!);
    nav.pop();
    messenger.showSnackBar(const SnackBar(content: Text('Pesanan dihapus')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Pesanan #${_t.id}'),
        actions: [
          IconButton(
              tooltip: 'Hapus',
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: cardDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _info('Pelanggan', _t.customerName),
                const SizedBox(height: 8),
                _info('Waktu', tanggal(_t.createdAt)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('Item pesanan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          FutureBuilder<List<TransactionLine>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final lines = snap.data ?? const <TransactionLine>[];
              if (lines.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('Tidak ada item.')),
                );
              }
              return Container(
                decoration: cardDecoration(),
                child: Column(
                  children: [
                    for (final l in lines)
                      ListTile(
                        title: Text(l.menuName ?? 'Menu #${l.menuId}',
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('${l.quantity} x ${rupiah(l.price)}'),
                        trailing: Text(rupiah(l.subtotal),
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                      ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: cardDecoration(color: AppColors.sand),
            child: Row(
              children: [
                const Text('Total',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const Spacer(),
                Text(rupiah(_t.total),
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.green)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _info(String label, String value) {
    return Row(
      children: [
        SizedBox(
            width: 90,
            child: Text(label, style: const TextStyle(color: AppColors.muted))),
        Expanded(
            child: Text(value,
                style: const TextStyle(fontWeight: FontWeight.w600))),
      ],
    );
  }
}
