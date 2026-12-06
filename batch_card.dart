import 'package:flutter/material.dart';

import '../models/stock_batch.dart';
import '../utils/app_theme.dart';
import '../utils/currency.dart';
import '../utils/date_format.dart';
import 'source_card.dart' show sourceIcon;
import 'status_chip.dart';

class BatchCard extends StatelessWidget {
  final StockBatch batch;
  final VoidCallback? onMarkInStock;

  const BatchCard({super.key, required this.batch, this.onMarkInStock});

  @override
  Widget build(BuildContext context) {
    final b = batch;
    final valueColor = b.isPending ? AppColors.amber : AppColors.emerald;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(sourceIcon(b.sourceType), size: 20, color: AppColors.navy),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    b.sourceType.label,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, color: AppColors.navy),
                  ),
                ),
                StatusChip(status: b.status),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(height: 1, color: AppColors.border),
            ),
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
              '${b.sourceType.partyLabel}: ${b.partyName}',
              style: const TextStyle(color: AppColors.textMuted),
            ),
            const SizedBox(height: 2),
            Text(
              'SKU ${b.sku}   Logged ${formatDate(b.createdAt)}',
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 28,
              runSpacing: 10,
              children: [
                _Stat(
                    label: 'Available',
                    value: '${b.availableQty} of ${b.initialQty} pairs'),
                _Stat(label: 'Cost per pair', value: formatPkr(b.costPerPair)),
                _Stat(
                  label: b.isPending ? 'Pending value' : 'Stock value',
                  value: formatPkr(b.availableValue),
                  valueColor: valueColor,
                ),
              ],
            ),
            if (b.advancePaid > 0) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 28,
                runSpacing: 10,
                children: [
                  _Stat(label: 'Advance paid', value: formatPkr(b.advancePaid)),
                  _Stat(label: 'Balance due', value: formatPkr(b.balanceDue)),
                ],
              ),
            ],
            if (b.notes.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                b.notes,
                style: const TextStyle(
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                    color: AppColors.textMuted),
              ),
            ],
            if (b.isPending && onMarkInStock != null) ...[
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: onMarkInStock,
                icon: const Icon(Icons.check_circle_outline, size: 20),
                label: const Text('Mark as In Stock'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.amber,
                  minimumSize: const Size.fromHeight(46),
                ),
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
  final Color? valueColor;
  const _Stat({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
