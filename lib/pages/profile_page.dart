import 'package:flutter/material.dart';
import '../database/dashboard_dao.dart';
import '../utils/app_theme.dart';
import '../utils/dialogs.dart';
import '../utils/format.dart';
import 'category_page.dart';
import 'wishlist_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<Map<String, int>> _future;

  @override
  void initState() {
    super.initState();
    _future = DashboardDao().getSummary();
  }

  Future<void> _open(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    if (!mounted) return;
    setState(() => _future = DashboardDao().getSummary());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Map<String, int>>(
        future: _future,
        builder: (context, snap) {
          final s = snap.data ?? const <String, int>{};
          final revenue = s['revenue'] ?? 0;
          final points = revenue ~/ 1000;
          const target = 500;
          final progress = (points % target) / target;
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              Container(
                padding: EdgeInsets.fromLTRB(
                    20, MediaQuery.of(context).padding.top + 24, 20, 24),
                decoration: const BoxDecoration(
                  color: AppColors.greenDark,
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(28)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: AppColors.sand,
                          child: Icon(Icons.storefront,
                              size: 30, color: AppColors.green),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Kopi Kita',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w700)),
                              SizedBox(height: 2),
                              Text('Rifqi • Dhiemaz • Dhyo',
                                  style: TextStyle(color: Colors.white70)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.sand,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.card_giftcard,
                                  color: AppColors.green),
                              const SizedBox(width: 8),
                              const Text('Poin Kopi Kita',
                                  style:
                                      TextStyle(fontWeight: FontWeight.w600)),
                              const Spacer(),
                              Text('$points',
                                  style: const TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.green)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 8,
                              backgroundColor: Colors.white,
                              color: AppColors.green,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Setiap ${rupiah(1000)} belanja = 1 poin. '
                            'Kumpulkan $target poin untuk 1 minuman gratis.',
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: cardDecoration(),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.favorite_border),
                      title: const Text('Menu Favorit'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _open(const WishlistPage()),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.category_outlined),
                      title: const Text('Kelola Kategori'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _open(const CategoryPage()),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: const Text('Tentang Aplikasi'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => showInfo(
                        context,
                        'Kopi Kita',
                        'Aplikasi manajemen coffee shop dengan Flutter dan sqlite.\n\n'
                            'Dibuat oleh Rifqi, Dhiemaz, dan Dhyo.',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}
