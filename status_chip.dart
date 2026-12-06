import 'package:flutter/material.dart';

import '../models/stock_batch.dart';
import '../utils/app_theme.dart';

class StatusChip extends StatelessWidget {
  final BatchStatus status;
  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final ready = status == BatchStatus.inStock;
    final fg = ready ? AppColors.emerald : AppColors.amber;
    final bg = ready ? AppColors.emeraldTint : AppColors.amberTint;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );
  }
}
