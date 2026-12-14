import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/member_dao.dart';
import '../models/member.dart';
import '../utils/dialogs.dart';

class MemberFormPage extends StatefulWidget {
  final Member? member;
  const MemberFormPage({super.key, this.member});

  @override
  State<MemberFormPage> createState() => _MemberFormPageState();
}

class _MemberFormPageState extends State<MemberFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;

  bool get _isEdit => widget.member != null;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.member?.name ?? '');
    _phone = TextEditingController(text: widget.member?.phone ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final dao = MemberDao();
    final phone = _phone.text.trim();
    final exists = await dao.phoneExists(phone, excludeId: widget.member?.id);
    if (!mounted) return;
    if (exists) {
      showSnack(context, 'Nomor HP sudah terdaftar sebagai member lain');
      return;
    }
    final m = Member(
      id: widget.member?.id,
      name: _name.text.trim(),
      phone: phone,
      points: widget.member?.points ?? 0,
    );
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
      appBar: AppBar(title: Text(_isEdit ? 'Ubah Member' : 'Tambah Member')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nama member'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Nama member wajib diisi'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(labelText: 'Nomor HP'),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Nomor HP wajib diisi';
                }
                final digits = v.trim();
                if (int.tryParse(digits) == null) {
                  return 'Masukkan angka yang valid';
                }
                if (digits.length < 10 || digits.length > 13) {
                  return 'Nomor HP harus 10–13 digit';
                }
                return null;
              },
            ),
            if (_isEdit) ...[
              const SizedBox(height: 16),
              Text('Poin saat ini: ${widget.member!.points} '
                  '(bertambah otomatis saat pesanan selesai)'),
            ],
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
