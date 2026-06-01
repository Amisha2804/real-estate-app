import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Coloured status pill for property/lead/visit statuses.
class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});
  final String status;

  static Color colorFor(String status) {
    switch (status.toUpperCase()) {
      case 'APPROVED':
      case 'ACTIVE':
      case 'CONVERTED':
      case 'CONFIRMED':
      case 'COMPLETED':
        return AppColors.success;
      case 'PENDING':
      case 'NEW':
      case 'REQUESTED':
      case 'IN_PROGRESS':
      case 'CONTACTED':
        return AppColors.warning;
      case 'REJECTED':
      case 'LOST':
      case 'CANCELLED':
      case 'EXPIRED':
        return AppColors.error;
      case 'SOLD':
      case 'RENTED':
        return AppColors.info;
      default:
        return AppColors.textTertiary;
    }
  }

  String get _label =>
      status.replaceAll('_', ' ').toLowerCase().replaceFirstMapped(RegExp(r'^\w'), (m) => m[0]!.toUpperCase());

  @override
  Widget build(BuildContext context) {
    final color = colorFor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _label,
        style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 11),
      ),
    );
  }
}
