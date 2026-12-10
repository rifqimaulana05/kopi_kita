import 'package:flutter/material.dart';
import '../database/category_dao.dart';
import '../database/menu_dao.dart';
import '../models/category.dart';
import '../models/menu_item.dart';
import '../services/cart_service.dart';
import '../utils/app_theme.dart';
import '../utils/dialogs.dart';
import '../utils/format.dart';
import '../widgets/cart_button.dart';
import '../widgets/empty_state.dart';
import '../widgets/menu_thumb.dart';
import '../widgets/search_field.dart';
import 'menu_detail_page.dart';
import 'menu_form_page.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  final _dao = MenuDao();
  final _search = TextEditingController();
  List<MenuItem> _items = [];
  List<Category> _categories = [];
  int? _categoryId; // null = semua kategori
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
    final cats = await CategoryDao().getAll();
    final data =
        await _dao.getAll(query: _search.text.trim(), categoryId: _categoryId);
    if (!mounted) return;
    setState(() {
      _categories = cats;
      _items = data;
      _loading = false;
    });
  }

  Future<void> _openForm() async {
    if (_categories.isEmpty) {
      await showInfo(context, 'Belum ada kategori',
          'Tambahkan kategori terlebih dahulu di Profil > Kelola Kategori sebelum membuat menu.');
      return;
    }
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const MenuFormPage()),
    );
    if (saved == true) {
      await _load();
      if (!mounted) return;
      showSnack(context, 'Menu berhasil disimpan');
    }
  }

  Future<void> _openDetail(MenuItem m) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => MenuDetailPage(item: m)),
    );
    if (!mounted) return;
    _load();
  }

  void _addToCart(MenuItem m) {
    CartService.instance.add(m);
    showSnack(context, '${m.name} ditambahkan ke keranjang');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu Kami'),
        actions: const [CartButton()],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openForm,
        tooltip: 'Tambah menu',
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          SearchField(
              controller: _search, hint: 'Cari menu', onChanged: _load),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _chip('Semua', null),
                for (final c in _categories) _chip(c.name, c.id),
              ],
            ),
          ),
          Expanded(child: _buildList()),
        ],
      ),
    );
  }

  Widget _chip(String label, int? id) {
    final selected = _categoryId == id;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        selectedColor: AppColors.green,
        backgroundColor: Colors.white,
        side: BorderSide.none,
        labelStyle: TextStyle(color: selected ? Colors.white : Colors.black87),
        onSelected: (_) {
          setState(() => _categoryId = id);
          _load();
        },
      ),
    );
  }

  Widget _buildList() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_items.isEmpty) {
      return EmptyState(
        icon: Icons.local_cafe_outlined,
        message: (_search.text.isEmpty && _categoryId == null)
            ? 'Belum ada menu.\nTekan tombol + untuk menambah.'
            : 'Tidak ada menu yang cocok dengan pencarian.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(top: 4, bottom: 88),
      itemCount: _items.length,
      itemBuilder: (_, i) {
        final m = _items[i];
        return Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          decoration: cardDecoration(),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _openDetail(m),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  MenuThumb(categoryName: m.categoryName),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(m.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16)),
                            ),
                            if (m.isFavorite) ...[
                              const SizedBox(width: 6),
                              const Icon(Icons.favorite,
                                  size: 14, color: Colors.red),
                            ],
                          ],
                        ),
                        Text(
                          m.description.isEmpty
                              ? (m.categoryName ?? '')
                              : m.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: AppColors.muted, fontSize: 12),
                        ),
                        const SizedBox(height: 4),
                        Text(rupiah(m.price),
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.green)),
                      ],
                    ),
                  ),
                  IconButton.filled(
                    tooltip: 'Tambah ke keranjang',
                    style: IconButton.styleFrom(
                        backgroundColor: AppColors.green,
                        foregroundColor: Colors.white),
                    onPressed: () => _addToCart(m),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
