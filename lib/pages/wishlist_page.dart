import 'package:flutter/material.dart';
import '../database/menu_dao.dart';
import '../models/menu_item.dart';
import '../utils/app_theme.dart';
import '../utils/format.dart';
import '../widgets/empty_state.dart';
import '../widgets/menu_thumb.dart';
import 'menu_detail_page.dart';

class WishlistPage extends StatefulWidget {
  const WishlistPage({super.key});

  @override
  State<WishlistPage> createState() => _WishlistPageState();
}

class _WishlistPageState extends State<WishlistPage> {
  final _dao = MenuDao();
  List<MenuItem> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await _dao.getFavorites();
    if (!mounted) return;
    setState(() {
      _items = data;
      _loading = false;
    });
  }

  Future<void> _unfavorite(MenuItem m) async {
    await _dao.setFavorite(m.id!, false);
    await _load();
  }

  Future<void> _openDetail(MenuItem m) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => MenuDetailPage(item: m)),
    );
    if (!mounted) return;
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Menu Favorit')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? const EmptyState(
                  icon: Icons.favorite_border,
                  message:
                      'Belum ada menu favorit.\nTekan ikon hati di halaman detail menu.')
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 24),
                  itemCount: _items.length,
                  itemBuilder: (_, i) {
                    final m = _items[i];
                    return Container(
                      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      decoration: cardDecoration(),
                      child: ListTile(
                        onTap: () => _openDetail(m),
                        leading: MenuThumb(categoryName: m.categoryName),
                        title: Text(m.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(rupiah(m.price)),
                        trailing: IconButton(
                          tooltip: 'Hapus dari favorit',
                          icon: const Icon(Icons.favorite, color: Colors.red),
                          onPressed: () => _unfavorite(m),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
