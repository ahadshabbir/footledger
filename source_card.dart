import 'package:flutter/material.dart';

import '../models/stock_batch.dart';
import '../utils/app_theme.dart';
import '../utils/currency.dart';
import 'status_chip.dart';

IconData sourceIcon(SourceType t) => switch (t) {
      SourceType.wholesale => Icons.storefront_outlined,
      SourceType.custom => Icons.handyman_outlined,
      SourceType.special => Icons.star_outline,
    };

/// Home-screen card showing the latest batch for one source type.
class SourceCard extends StatelessWidget {
  final SourceType type;
  final StockBatch? batch;
  const SourceCard({super.key, required this.type, this.batch});

  @override
  Widget build(BuildContext context) {
    final b = batch;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(sourceIcon(type), size: 20, color: AppColors.navy),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    type.label,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                ),
                if (b != null) StatusChip(status: b.status),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(height: 1, color: AppColors.border),
            ),
            if (b == null)
              const Text(
                'No batches logged yet.',
                style: TextStyle(color: AppColors.textMuted),
              )
            else ...[
              Text(
                b.shoeName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${type.partyLabel}: ${b.partyName}',
                style: const TextStyle(color: AppColors.textMuted),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _Stat(label: 'Quantity', value: '${b.availableQty} pairs'),
                  const SizedBox(width: 32),
                  _Stat(
                      label: 'Cost per pair',
                      value: formatPkr(b.costPerPair)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
        const SizedBox(height: 2),
        Text(value,
            style: const TextStyle(
                fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
      ],
    );
  }
}
