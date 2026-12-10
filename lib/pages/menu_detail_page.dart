import 'package:flutter/material.dart';
import '../database/menu_dao.dart';
import '../models/menu_item.dart';
import '../services/cart_service.dart';
import '../utils/app_theme.dart';
import '../utils/dialogs.dart';
import '../utils/format.dart';
import '../widgets/cart_button.dart';
import '../widgets/menu_thumb.dart';
import 'menu_form_page.dart';

class MenuDetailPage extends StatefulWidget {
  final MenuItem item;
  const MenuDetailPage({super.key, required this.item});

  @override
  State<MenuDetailPage> createState() => _MenuDetailPageState();
}

class _MenuDetailPageState extends State<MenuDetailPage> {
  final _dao = MenuDao();
  late MenuItem _item;
  int _qty = 1;

  @override
  void initState() {
    super.initState();
    _item = widget.item;
  }

  Future<void> _toggleFavorite() async {
    final next = !_item.isFavorite;
    await _dao.setFavorite(_item.id!, next);
    if (!mounted) return;
    setState(() => _item = _item.copyWith(isFavorite: next));
  }

  Future<void> _edit() async {
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final saved = await nav.push<bool>(
      MaterialPageRoute(builder: (_) => MenuFormPage(item: _item)),
    );
    if (saved == true) {
      nav.pop();
      messenger.showSnackBar(
          const SnackBar(content: Text('Menu berhasil diperbarui')));
    }
  }

  Future<void> _delete() async {
    final ok = await confirmDelete(
        context, 'Hapus menu?', 'Menu "${_item.name}" akan dihapus.');
    if (!ok) return;
    final used = await _dao.countTransactions(_item.id!);
    if (!mounted) return;
    if (used > 0) {
      await showInfo(
        context,
        'Menu tidak bisa dihapus',
        'Menu "${_item.name}" sudah dipakai di $used transaksi. '
            'Data yang sudah dipakai transaksi tidak boleh dihapus.',
      );
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    await _dao.delete(_item.id!);
    nav.pop();
    messenger.showSnackBar(const SnackBar(content: Text('Menu dihapus')));
  }

  void _addToCart() {
    CartService.instance.add(_item, quantity: _qty);
    showSnack(context, '$_qty x ${_item.name} ditambahkan ke keranjang');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
              tooltip: 'Ubah',
              onPressed: _edit,
              icon: const Icon(Icons.edit_outlined)),
          IconButton(
              tooltip: 'Hapus',
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline)),
          const CartButton(),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Stack(
            children: [
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.sand,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Icon(iconForCategory(_item.categoryName),
                    size: 96, color: AppColors.green),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: IconButton.filled(
                  tooltip: 'Favorit',
                  style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor:
                          _item.isFavorite ? Colors.red : AppColors.muted),
                  onPressed: _toggleFavorite,
                  icon: Icon(_item.isFavorite
                      ? Icons.favorite
                      : Icons.favorite_border),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(_item.name,
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.w800)),
              ),
              Text(rupiah(_item.price),
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.green)),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Chip(
              label: Text(_item.categoryName ?? '-'),
              backgroundColor: Colors.white,
              side: BorderSide.none,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _item.description.isEmpty
                ? 'Belum ada deskripsi.'
                : _item.description,
            style: const TextStyle(color: AppColors.muted, height: 1.4),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Text('Jumlah',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const Spacer(),
              IconButton(
                onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text('$_qty',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700)),
              IconButton(
                onPressed: () => setState(() => _qty++),
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _addToCart,
            child: Text('Tambah ke Keranjang • ${rupiah(_item.price * _qty)}'),
          ),
        ),
      ),
    );
  }
}
