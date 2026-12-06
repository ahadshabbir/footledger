import 'package:flutter/material.dart';

import '../models/sale.dart';
import '../utils/app_theme.dart';
import '../utils/currency.dart';
import '../utils/date_format.dart';
import 'payment_status_chip.dart';

class SaleCard extends StatelessWidget {
  final Sale sale;
  final VoidCallback? onMarkPaid;

  const SaleCard({super.key, required this.sale, this.onMarkPaid});

  @override
  Widget build(BuildContext context) {
    final s = sale;
    final profitColor =
        s.profit >= 0 ? AppColors.emerald : Theme.of(context).colorScheme.error;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.shoeName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                PaymentStatusChip(status: s.paymentStatus),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              '${formatDate(s.date)}   ${s.paymentMode.label}',
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
            if (s.customerName.isNotEmpty)
              Text(
                'Customer: ${s.customerName}',
                style: const TextStyle(color: AppColors.textMuted),
              ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 28,
              runSpacing: 10,
              children: [
                _Stat(label: 'Quantity', value: '${s.qtySold} pairs'),
                _Stat(
                    label: 'Price per pair',
                    value: formatPkr(s.sellingPricePerPair)),
                _Stat(label: 'Revenue', value: formatPkr(s.revenue)),
                _Stat(
                    label: 'Profit',
                    value: formatPkr(s.profit),
                    valueColor: profitColor),
              ],
            ),
            if (s.extraExpense > 0) ...[
              const SizedBox(height: 10),
              Text(
                s.expenseNote.isEmpty
                    ? 'Extra expense: ${formatPkr(s.extraExpense)}'
                    : 'Extra expense: ${formatPkr(s.extraExpense)} (${s.expenseNote})',
                style:
                    const TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
            ],
            if (s.paymentStatus == PaymentStatus.pending &&
                onMarkPaid != null) ...[
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: onMarkPaid,
                icon: const Icon(Icons.payments_outlined, size: 20),
                label: const Text('Mark as Paid'),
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
        Text(value,
            style: TextStyle(
                fontWeight: FontWeight.w700,
                color: valueColor ?? AppColors.textPrimary)),
      ],
    );
  }
}
