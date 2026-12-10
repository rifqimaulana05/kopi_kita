import 'package:flutter/material.dart';
import '../database/transaction_dao.dart';
import '../services/cart_service.dart';
import '../utils/app_theme.dart';
import '../utils/dialogs.dart';
import '../utils/format.dart';
import '../widgets/empty_state.dart';
import '../widgets/menu_thumb.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final _formKey = GlobalKey<FormState>();
  final _customer = TextEditingController();
  final _cart = CartService.instance;
  bool _saving = false;

  @override
  void dispose() {
    _customer.dispose();
    super.dispose();
  }

  Future<void> _clear() async {
    final ok = await confirmDelete(
        context, 'Kosongkan keranjang?', 'Semua item di keranjang akan dihapus.');
    if (ok) _cart.clear();
  }

  Future<void> _checkout() async {
    if (_saving || _cart.isEmpty) return;
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    setState(() => _saving = true);
    final id = await TransactionDao().create(_customer.text.trim(), _cart.lines);
    _cart.clear();
    nav.pop();
    messenger.showSnackBar(
        SnackBar(content: Text('Pesanan #$id berhasil dibuat')));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _cart,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Keranjang'),
            actions: [
              if (!_cart.isEmpty)
                IconButton(
                    tooltip: 'Kosongkan',
                    onPressed: _clear,
                    icon: const Icon(Icons.delete_outline)),
            ],
          ),
          body: _cart.isEmpty
              ? const EmptyState(
                  icon: Icons.shopping_bag_outlined,
                  message:
                      'Keranjang masih kosong.\nPilih menu lalu tekan tombol + untuk menambah.')
              : Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                        itemCount: _cart.lines.length,
                        itemBuilder: (_, i) => _lineTile(_cart.lines[i]),
                      ),
                    ),
                    _summary(),
                  ],
                ),
        );
      },
    );
  }

  Widget _lineTile(CartLine l) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: cardDecoration(),
      child: Row(
        children: [
          MenuThumb(categoryName: l.menu.categoryName),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.menu.name,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(rupiah(l.menu.price),
                    style: const TextStyle(color: AppColors.muted)),
                Text(rupiah(l.subtotal),
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, color: AppColors.green)),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Kurangi',
            onPressed: () => _cart.setQuantity(l, l.quantity - 1),
            icon: const Icon(Icons.remove_circle_outline),
          ),
          Text('${l.quantity}',
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          IconButton(
            tooltip: 'Tambah',
            onPressed: () => _cart.setQuantity(l, l.quantity + 1),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
    );
  }

  Widget _summary() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [BoxShadow(color: Color(0x14000000), blurRadius: 12)],
      ),
      child: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _customer,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nama pelanggan',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Nama pelanggan wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Total',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  Text(rupiah(_cart.total),
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.green)),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _checkout,
                  icon: const Icon(Icons.check),
                  label: const Text('Checkout'),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
