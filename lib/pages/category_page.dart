import 'package:flutter/material.dart';
import '../database/category_dao.dart';
import '../models/category.dart';
import '../utils/app_theme.dart';
import '../utils/dialogs.dart';
import '../widgets/empty_state.dart';
import '../widgets/search_field.dart';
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
          SearchField(
              controller: _search, hint: 'Cari kategori', onChanged: _load),
          Expanded(child: _buildList()),
        ],
      ),
    );
  }

  Widget _buildList() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_items.isEmpty) {
      return EmptyState(
        icon: Icons.category_outlined,
        message: _search.text.isEmpty
            ? 'Belum ada kategori.\nTekan tombol + untuk menambah.'
            : 'Tidak ada kategori yang cocok dengan pencarian.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: _items.length,
      itemBuilder: (_, i) {
        final c = _items[i];
        return Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          decoration: cardDecoration(),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: AppColors.sand,
              child: Icon(Icons.category, color: AppColors.green),
            ),
            title: Text(c.name,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: c.description.isEmpty ? null : Text(c.description),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                    tooltip: 'Ubah',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => _openForm(c)),
                IconButton(
                    tooltip: 'Hapus',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _delete(c)),
              ],
            ),
          ),
        );
      },
    );
  }
}
