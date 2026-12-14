import 'package:flutter/material.dart';
import '../models/order_status.dart';

Color statusColor(String status) {
  switch (status) {
    case OrderStatus.menunggu:
      return const Color(0xFFB7791F);
    case OrderStatus.diproses:
      return const Color(0xFF2B6CB0);
    case OrderStatus.siap:
      return const Color(0xFF6B46C1);
    case OrderStatus.selesai:
      return const Color(0xFF2F855A);
    case OrderStatus.dibatalkan:
      return const Color(0xFFC53030);
    default:
      return Colors.grey;
  }
}

class StatusBadge extends StatelessWidget {
  final String status;
  const StatusBadge(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(status,
          style: TextStyle(
              color: c, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}
