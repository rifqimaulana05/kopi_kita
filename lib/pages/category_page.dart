import 'package:flutter/material.dart';
import '../database/category_dao.dart';
import '../models/category.dart';
import '../utils/dialogs.dart';
import 'category_form_page.dart';

class CategoryPage extends StatefulWidget {
  const CategoryPage({super.key});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  final _dao = CategoryDao();
  final _search = TextEditingController();
  List<Category> _items = [];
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

  Future<void> _openForm([Category? category]) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => CategoryFormPage(category: category)),
    );
    if (saved == true) {
      await _load();
      if (!mounted) return;
      showSnack(context, 'Kategori berhasil disimpan');
    }
  }

  Future<void> _delete(Category c) async {
    final ok = await confirmDelete(
        context, 'Hapus kategori?', 'Kategori "${c.name}" akan dihapus.');
    if (!ok) return;
    final used = await _dao.countMenus(c.id!);
    if (!mounted) return;
    if (used > 0) {
      await showInfo(
        context,
        'Kategori tidak bisa dihapus',
        'Kategori "${c.name}" masih dipakai oleh $used menu. '
            'Pindahkan atau hapus menu tersebut terlebih dahulu.',
      );
      return;
    }
    await _dao.delete(c.id!);
    await _load();
    if (!mounted) return;
    showSnack(context, 'Kategori dihapus');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kategori')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        tooltip: 'Tambah kategori',
        child: const Icon(Icons.add),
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
                hintText: 'Cari kategori',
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
                ? 'Belum ada kategori.\nTekan tombol + untuk menambah.'
                : 'Tidak ada kategori yang cocok dengan pencarian.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return ListView.separated(
      itemCount: _items.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final c = _items[i];
        return ListTile(
          leading: const CircleAvatar(child: Icon(Icons.category)),
          title: Text(c.name),
          subtitle: c.description.isEmpty ? null : Text(c.description),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                  tooltip: 'Ubah',
                  icon: const Icon(Icons.edit),
                  onPressed: () => _openForm(c)),
              IconButton(
                  tooltip: 'Hapus',
                  icon: const Icon(Icons.delete),
                  onPressed: () => _delete(c)),
            ],
          ),
        );
      },
    );
  }
}
