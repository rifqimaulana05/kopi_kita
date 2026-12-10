import 'package:flutter/material.dart';
import '../database/transaction_dao.dart';
import '../models/transaction_record.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../widgets/cart_button.dart';
import '../widgets/empty_state.dart';
import '../widgets/search_field.dart';
import 'transaction_detail_page.dart';

class TransactionPage extends StatefulWidget {
  const TransactionPage({super.key});

  @override
  State<TransactionPage> createState() => _TransactionPageState();
}

class _TransactionPageState extends State<TransactionPage> {
  final _dao = TransactionDao();
  final _search = TextEditingController();
  List<TransactionRecord> _items = [];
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

  Future<void> _openDetail(TransactionRecord t) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TransactionDetailPage(transaction: t)),
    );
    if (!mounted) return;
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesanan'),
        actions: const [CartButton()],
      ),
      body: Column(
        children: [
          SearchField(
              controller: _search,
              hint: 'Cari pelanggan atau menu',
              onChanged: _load),
          Expanded(child: _buildList()),
        ],
      ),
    );
  }

  Widget _buildList() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_items.isEmpty) {
      return EmptyState(
        icon: Icons.receipt_long_outlined,
        message: _search.text.isEmpty
            ? 'Belum ada pesanan.\nTambahkan menu ke keranjang lalu checkout.'
            : 'Tidak ada pesanan yang cocok dengan pencarian.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(top: 4, bottom: 24),
      itemCount: _items.length,
      itemBuilder: (_, i) {
        final t = _items[i];
        return Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          decoration: cardDecoration(),
          child: ListTile(
            onTap: () => _openDetail(t),
            leading: const CircleAvatar(
              backgroundColor: AppColors.sand,
              child: Icon(Icons.receipt_long, color: AppColors.green),
            ),
            title: Text('Pesanan #${t.id} • ${t.customerName}',
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(
              '${t.menuNames}\n${tanggal(t.createdAt)}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            isThreeLine: true,
            trailing: Text(rupiah(t.total),
                style: const TextStyle(
                    fontWeight: FontWeight.w800, color: AppColors.green)),
          ),
        );
      },
    );
  }
}
