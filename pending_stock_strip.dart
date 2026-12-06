import 'package:flutter/material.dart';

import '../utils/app_theme.dart';
import '../utils/currency.dart';

/// Shows unfinished orders separately from ready stock value.
class PendingStockStrip extends StatelessWidget {
  final int value;
  final int batchCount;
  const PendingStockStrip(
      {super.key, required this.value, required this.batchCount});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.amberTint,
              child: Icon(Icons.hourglass_bottom,
                  size: 18, color: AppColors.amber),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Pending Stock',
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary)),
                  Text(
                    batchCount == 1
                        ? '1 batch not in stock yet'
                        : '$batchCount batches not in stock yet',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            Text(
              formatPkr(value),
              style: const TextStyle(
                  fontWeight: FontWeight.w800, color: AppColors.amber),
            ),
          ],
        ),
      ),
    );
  }
}
