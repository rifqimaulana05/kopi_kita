import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/category_dao.dart';
import '../database/menu_dao.dart';
import '../models/category.dart';
import '../models/menu_item.dart';

class MenuFormPage extends StatefulWidget {
  final MenuItem? item;
  const MenuFormPage({super.key, this.item});

  @override
  State<MenuFormPage> createState() => _MenuFormPageState();
}

class _MenuFormPageState extends State<MenuFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _desc;
  late final TextEditingController _price;
  List<Category> _categories = [];
  int? _categoryId;
  bool _loading = true;

  bool get _isEdit => widget.item != null;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.item?.name ?? '');
    _desc = TextEditingController(text: widget.item?.description ?? '');
    _price = TextEditingController(
        text: widget.item == null ? '' : widget.item!.price.toString());
    _categoryId = widget.item?.categoryId;
    _loadCategories();
  }

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    final cats = await CategoryDao().getAll();
    if (!mounted) return;
    setState(() {
      _categories = cats;
      _loading = false;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final m = MenuItem(
      id: widget.item?.id,
      name: _name.text.trim(),
      description: _desc.text.trim(),
      price: int.parse(_price.text.trim()),
      categoryId: _categoryId!,
      isFavorite: widget.item?.isFavorite ?? false,
    );
    final dao = MenuDao();
    if (_isEdit) {
      await dao.update(m);
    } else {
      await dao.insert(m);
    }
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Ubah Menu' : 'Tambah Menu')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    controller: _name,
                    decoration: const InputDecoration(labelText: 'Nama menu'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Nama menu wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _desc,
                    maxLines: 2,
                    decoration: const InputDecoration(
                        labelText: 'Deskripsi (opsional)'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _price,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(labelText: 'Harga (Rp)'),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Harga wajib diisi';
                      }
                      final n = int.tryParse(v.trim());
                      if (n == null) return 'Masukkan angka yang valid';
                      if (n <= 0) return 'Harga harus lebih dari 0';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    initialValue: _categoryId,
                    decoration: const InputDecoration(labelText: 'Kategori'),
                    items: [
                      for (final c in _categories)
                        DropdownMenuItem(value: c.id, child: Text(c.name)),
                    ],
                    onChanged: (v) => _categoryId = v,
                    validator: (v) => v == null ? 'Pilih kategori' : null,
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.save),
                      label: const Text('Simpan')),
                ],
              ),
            ),
    );
  }
}
