import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

IconData iconForCategory(String? name) {
  final n = (name ?? '').toLowerCase();
  if (n.contains('non')) return Icons.emoji_food_beverage;
  if (n.contains('kopi')) return Icons.local_cafe;
  if (n.contains('makan') || n.contains('snack') || n.contains('roti')) {
    return Icons.bakery_dining;
  }
  return Icons.coffee;
}

/// Pengganti foto produk: ikon di atas latar krem.
class MenuThumb extends StatelessWidget {
  final String? categoryName;
  final double size;
  const MenuThumb({super.key, this.categoryName, this.size = 56});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.sand,
        borderRadius: BorderRadius.circular(size * 0.25),
      ),
      child: Icon(iconForCategory(categoryName),
          color: AppColors.green, size: size * 0.5),
    );
  }
}
