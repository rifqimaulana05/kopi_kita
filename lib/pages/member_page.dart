import 'package:flutter/material.dart';
import '../database/member_dao.dart';
import '../models/member.dart';
import '../utils/app_theme.dart';
import '../utils/dialogs.dart';
import '../widgets/empty_state.dart';
import '../widgets/search_field.dart';
import 'member_form_page.dart';

class MemberPage extends StatefulWidget {
  const MemberPage({super.key});

  @override
  State<MemberPage> createState() => _MemberPageState();
}

class _MemberPageState extends State<MemberPage> {
  final _dao = MemberDao();
  final _search = TextEditingController();
  List<Member> _items = [];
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

  Future<void> _openForm([Member? member]) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => MemberFormPage(member: member)),
    );
    if (saved == true) {
      await _load();
      if (!mounted) return;
      showSnack(context, 'Member berhasil disimpan');
    }
  }

  Future<void> _delete(Member m) async {
    final ok = await confirmDelete(
        context, 'Hapus member?', 'Member "${m.name}" akan dihapus.');
    if (!ok) return;
    final used = await _dao.countTransactions(m.id!);
    if (!mounted) return;
    if (used > 0) {
      await showInfo(
        context,
        'Member tidak bisa dihapus',
        'Member "${m.name}" memiliki $used pesanan. '
            'Data yang sudah dipakai transaksi tidak boleh dihapus.',
      );
      return;
    }
    await _dao.delete(m.id!);
    await _load();
    if (!mounted) return;
    showSnack(context, 'Member dihapus');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Member')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        tooltip: 'Tambah member',
        child: const Icon(Icons.person_add_alt_1),
      ),
      body: Column(
        children: [
          SearchField(
              controller: _search,
              hint: 'Cari nama atau nomor HP',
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
        icon: Icons.people_outline,
        message: _search.text.isEmpty
            ? 'Belum ada member.\nTekan tombol di kanan bawah untuk menambah.'
            : 'Tidak ada member yang cocok dengan pencarian.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: _items.length,
      itemBuilder: (_, i) {
        final m = _items[i];
        final initial = m.name.isEmpty ? '?' : m.name[0].toUpperCase();
        return Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          decoration: cardDecoration(),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.sand,
              child: Text(initial,
                  style: const TextStyle(
                      color: AppColors.green, fontWeight: FontWeight.w800)),
            ),
            title: Text(m.name,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('${m.phone} • ${m.points} poin'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                    tooltip: 'Ubah',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => _openForm(m)),
                IconButton(
                    tooltip: 'Hapus',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _delete(m)),
              ],
            ),
          ),
        );
      },
    );
  }
}
