import 'package:flutter/material.dart';
import '../database/transaction_dao.dart';
import '../models/order_status.dart';
import '../models/transaction_line.dart';
import '../models/transaction_record.dart';
import '../utils/app_theme.dart';
import '../utils/dialogs.dart';
import '../utils/format.dart';
import '../widgets/status_badge.dart';

class TransactionDetailPage extends StatefulWidget {
  final TransactionRecord transaction;
  const TransactionDetailPage({super.key, required this.transaction});

  @override
  State<TransactionDetailPage> createState() => _TransactionDetailPageState();
}

class _TransactionDetailPageState extends State<TransactionDetailPage> {
  final _dao = TransactionDao();
  late Future<List<TransactionLine>> _future;
  late TransactionRecord _t = widget.transaction;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _future = _dao.getLines(_t.id!);
  }

  Future<void> _reload() async {
    final fresh = await _dao.getById(_t.id!);
    if (!mounted || fresh == null) return;
    setState(() => _t = fresh);
  }

  Future<void> _advance() async {
    final next = OrderStatus.next(_t.status);
    if (next == null || _busy) return;
    setState(() => _busy = true);
    final ok = await _dao.updateStatus(_t.id!, next);
    await _reload();
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) {
      showSnack(context, 'Status tidak bisa diubah');
    } else if (next == OrderStatus.selesai && _t.pointsEarned > 0) {
      showSnack(context, 'Pesanan selesai. ${_t.pointsEarned} poin ditambahkan ke member');
    } else {
      showSnack(context, 'Status diubah menjadi $next');
    }
  }

  Future<void> _cancel() async {
    final ok = await confirmAction(context,
        title: 'Batalkan pesanan?',
        message: 'Pesanan #${_t.id} akan dibatalkan dan tidak bisa dilanjutkan lagi.',
        confirmLabel: 'Batalkan');
    if (!ok || !mounted || _busy) return;
    setState(() => _busy = true);
    await _dao.updateStatus(_t.id!, OrderStatus.dibatalkan);
    await _reload();
    if (!mounted) return;
    setState(() => _busy = false);
    showSnack(context, 'Pesanan dibatalkan');
  }

  Future<void> _delete() async {
    final ok = await confirmDelete(context, 'Hapus pesanan?',
        'Pesanan #${_t.id} atas nama ${_t.customerName} akan dihapus.'
        '${_t.pointsEarned > 0 ? '\nPoin ${_t.pointsEarned} milik member akan ditarik kembali.' : ''}');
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
                Row(children: [
                  const Text('Status',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  const Spacer(),
                  StatusBadge(_t.status),
                ]),
                const SizedBox(height: 12),
                _stepper(),
                const Divider(height: 28),
                _info('Pelanggan', _t.customerName),
                const SizedBox(height: 8),
                _info('Member', _t.memberName ?? 'Tamu (bukan member)'),
                const SizedBox(height: 8),
                _info('Jam ambil', _t.pickupTime),
                const SizedBox(height: 8),
                _info('Dipesan', tanggal(_t.createdAt)),
                if (_t.notes.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _info('Catatan', _t.notes),
                ],
                if (_t.pointsEarned > 0) ...[
                  const SizedBox(height: 8),
                  _info('Poin', '+${_t.pointsEarned} poin'),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          _actions(),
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

  Widget _stepper() {
    if (_t.status == OrderStatus.dibatalkan) {
      return const Text('Pesanan ini dibatalkan.',
          style: TextStyle(color: AppColors.muted));
    }
    final current = OrderStatus.flow.indexOf(_t.status);
    return Row(
      children: [
        for (var i = 0; i < OrderStatus.flow.length; i++) ...[
          Expanded(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 13,
                  backgroundColor:
                      i <= current ? AppColors.green : const Color(0xFFE6E1D8),
                  child: i <= current
                      ? const Icon(Icons.check, size: 15, color: Colors.white)
                      : Text('${i + 1}',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.muted)),
                ),
                const SizedBox(height: 4),
                Text(OrderStatus.flow[i],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight:
                            i == current ? FontWeight.w700 : FontWeight.w400,
                        color:
                            i <= current ? AppColors.green : AppColors.muted)),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _actions() {
    final next = OrderStatus.next(_t.status);
    if (next == null && !OrderStatus.canCancel(_t.status)) {
      return const SizedBox.shrink();
    }
    return Column(
      children: [
        if (next != null)
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _busy ? null : _advance,
              icon: const Icon(Icons.arrow_forward),
              label: Text('Ubah ke "$next"'),
            ),
          ),
        if (OrderStatus.canCancel(_t.status))
          TextButton.icon(
            onPressed: _busy ? null : _cancel,
            icon: const Icon(Icons.cancel_outlined),
            label: const Text('Batalkan pesanan'),
            style: TextButton.styleFrom(foregroundColor: Colors.red.shade700),
          ),
      ],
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
