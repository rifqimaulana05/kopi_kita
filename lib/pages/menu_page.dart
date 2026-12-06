import 'package:flutter/material.dart';
import '../database/category_dao.dart';
import '../database/menu_dao.dart';
import '../models/category.dart';
import '../models/menu_item.dart';
import '../utils/dialogs.dart';
import '../utils/format.dart';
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

  Future<void> _openForm([MenuItem? item]) async {
    if (_categories.isEmpty) {
      await showInfo(context, 'Belum ada kategori',
          'Tambahkan kategori terlebih dahulu di tab Kategori sebelum membuat menu.');
      return;
    }
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => MenuFormPage(item: item)),
    );
    if (saved == true) {
      await _load();
      if (!mounted) return;
      showSnack(context, 'Menu berhasil disimpan');
    }
  }

  Future<void> _delete(MenuItem m) async {
    final ok = await confirmDelete(
        context, 'Hapus menu?', 'Menu "${m.name}" akan dihapus.');
    if (!ok) return;
    final used = await _dao.countTransactions(m.id!);
    if (!mounted) return;
    if (used > 0) {
      await showInfo(
        context,
        'Menu tidak bisa dihapus',
        'Menu "${m.name}" sudah dipakai di $used transaksi. '
            'Data yang sudah dipakai transaksi tidak boleh dihapus.',
      );
      return;
    }
    await _dao.delete(m.id!);
    await _load();
    if (!mounted) return;
    showSnack(context, 'Menu dihapus');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Menu')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        tooltip: 'Tambah menu',
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              controller: _search,
              onChanged: (_) => _load(),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Cari nama menu',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: ChoiceChip(
        label: Text(label),
        selected: _categoryId == id,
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
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            (_search.text.isEmpty && _categoryId == null)
                ? 'Belum ada menu.\nTekan tombol + untuk menambah.'
                : 'Tidak ada menu yang cocok dengan pencarian.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return ListView.separated(
      itemCount: _items.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final m = _items[i];
        return ListTile(
          leading: const CircleAvatar(child: Icon(Icons.local_cafe)),
          title: Text(m.name),
          subtitle: Text('${m.categoryName ?? '-'}  •  ${rupiah(m.price)}'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                  tooltip: 'Ubah',
                  icon: const Icon(Icons.edit),
                  onPressed: () => _openForm(m)),
              IconButton(
                  tooltip: 'Hapus',
                  icon: const Icon(Icons.delete),
                  onPressed: () => _delete(m)),
            ],
          ),
        );
      },
    );
  }
}
