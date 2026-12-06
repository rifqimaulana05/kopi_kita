import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/menu_dao.dart';
import '../database/transaction_dao.dart';
import '../models/menu_item.dart';
import '../models/transaction_item.dart';
import '../utils/format.dart';

class TransactionFormPage extends StatefulWidget {
  const TransactionFormPage({super.key});

  @override
  State<TransactionFormPage> createState() => _TransactionFormPageState();
}

class _TransactionFormPageState extends State<TransactionFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _customer = TextEditingController();
  final _qty = TextEditingController(text: '1');
  List<MenuItem> _menus = [];
  int? _menuId;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadMenus();
  }

  @override
  void dispose() {
    _customer.dispose();
    _qty.dispose();
    super.dispose();
  }

  Future<void> _loadMenus() async {
    final data = await MenuDao().getAll();
    if (!mounted) return;
    setState(() {
      _menus = data;
      _loading = false;
    });
  }

  int get _total {
    final qty = int.tryParse(_qty.text.trim()) ?? 0;
    final selected = _menus.where((m) => m.id == _menuId);
    if (selected.isEmpty) return 0;
    return selected.first.price * qty;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final t = TransactionItem(
      menuId: _menuId!,
      customerName: _customer.text.trim(),
      quantity: int.parse(_qty.text.trim()),
      total: _total,
      createdAt: DateTime.now().toIso8601String(),
    );
    await TransactionDao().insert(t);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pesanan Baru')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _menus.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                        'Belum ada menu.\nTambahkan menu terlebih dahulu di tab Menu.',
                        textAlign: TextAlign.center),
                  ),
                )
              : Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      TextFormField(
                        controller: _customer,
                        decoration: const InputDecoration(
                            labelText: 'Nama pelanggan',
                            border: OutlineInputBorder()),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Nama pelanggan wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<int>(
                        initialValue: _menuId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                            labelText: 'Menu', border: OutlineInputBorder()),
                        items: [
                          for (final m in _menus)
                            DropdownMenuItem(
                                value: m.id,
                                child: Text('${m.name} - ${rupiah(m.price)}')),
                        ],
                        onChanged: (v) => setState(() => _menuId = v),
                        validator: (v) => v == null ? 'Pilih menu' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _qty,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                            labelText: 'Jumlah', border: OutlineInputBorder()),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Jumlah wajib diisi';
                          }
                          final n = int.tryParse(v.trim());
                          if (n == null) return 'Masukkan angka yang valid';
                          if (n <= 0) return 'Jumlah harus lebih dari 0';
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      Card(
                        child: ListTile(
                          title: const Text('Total bayar'),
                          trailing: Text(rupiah(_total),
                              style: Theme.of(context).textTheme.titleLarge),
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                          onPressed: _save,
                          icon: const Icon(Icons.check),
                          label: const Text('Simpan transaksi')),
                    ],
                  ),
                ),
    );
  }
}
