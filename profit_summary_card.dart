import 'package:flutter/material.dart';

import '../utils/app_theme.dart';
import '../utils/currency.dart';

class ProfitSummaryCard extends StatelessWidget {
  final int netProfit;
  final int revenue;
  final int cogs;
  final int expenses;
  final int toCollect;

  const ProfitSummaryCard({
    super.key,
    required this.netProfit,
    required this.revenue,
    required this.cogs,
    required this.expenses,
    required this.toCollect,
  });

  @override
  Widget build(BuildContext context) {
    final profitColor =
        netProfit >= 0 ? AppColors.emerald : Theme.of(context).colorScheme.error;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Net Profit',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                formatPkr(netProfit),
                style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: profitColor),
              ),
            ),
            const SizedBox(height: 4),
            const Text('Revenue - COGS - Expenses',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(height: 1, color: AppColors.border),
            ),
            Row(
              children: [
                Expanded(child: _Mini(label: 'Revenue', value: formatPkr(revenue))),
                Expanded(child: _Mini(label: 'COGS', value: formatPkr(cogs))),
                Expanded(child: _Mini(label: 'Expenses', value: formatPkr(expenses))),
              ],
            ),
            if (toCollect > 0) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.amberTint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'To collect: ${formatPkr(toCollect)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, color: AppColors.amber),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Mini extends StatelessWidget {
  final String label;
  final String value;
  const _Mini({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(value,
              style: const TextStyle(
                  fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        ),
      ],
    );
  }
}
