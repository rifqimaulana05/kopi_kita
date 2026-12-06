import 'package:flutter/material.dart';
import '../database/transaction_dao.dart';
import '../models/transaction_item.dart';
import '../utils/dialogs.dart';
import '../utils/format.dart';
import 'transaction_form_page.dart';

class TransactionPage extends StatefulWidget {
  const TransactionPage({super.key});

  @override
  State<TransactionPage> createState() => _TransactionPageState();
}

class _TransactionPageState extends State<TransactionPage> {
  final _dao = TransactionDao();
  final _search = TextEditingController();
  List<TransactionItem> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final data = await _dao.getAll(query: _search.text.trim());
    if (!mounted) return;
    setState(() {
      _items = data;
      _loading = false;
    });
  }

  Future<void> _openForm() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const TransactionFormPage()),
    );
    if (saved == true) {
      await _load();
      if (!mounted) return;
      showSnack(context, 'Transaksi berhasil disimpan');
    }
  }

  Future<void> _delete(TransactionItem t) async {
    final ok = await confirmDelete(context, 'Hapus transaksi?',
        'Transaksi ${t.customerName} (${t.menuName} x${t.quantity}) akan dihapus.');
    if (!ok) return;
    await _dao.delete(t.id!);
    await _load();
    if (!mounted) return;
    showSnack(context, 'Transaksi dihapus');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transaksi')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text('Pesanan baru'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _search,
              onChanged: (_) => _load(),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Cari nama pelanggan atau menu',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          Expanded(child: _buildList()),
        ],
      ),
    );
  }

  Widget _buildList() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _search.text.isEmpty
                ? 'Belum ada transaksi.\nTekan "Pesanan baru" untuk memulai.'
                : 'Tidak ada transaksi yang cocok dengan pencarian.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: _items.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final t = _items[i];
        return ListTile(
          leading: const CircleAvatar(child: Icon(Icons.receipt_long)),
          title: Text('${t.menuName} x${t.quantity}'),
          subtitle: Text('${t.customerName} • ${tanggal(t.createdAt)}'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(rupiah(t.total),
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              IconButton(
                  tooltip: 'Hapus',
                  icon: const Icon(Icons.delete),
                  onPressed: () => _delete(t)),
            ],
          ),
        );
      },
    );
  }
}
