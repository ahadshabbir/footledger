import 'package:flutter/material.dart';

import '../models/partner_summary.dart';
import '../utils/app_theme.dart';
import '../utils/currency.dart';
import '../utils/percent.dart';

class PartnerDetailCard extends StatelessWidget {
  final PartnerSummary summary;
  const PartnerDetailCard({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final bal = s.netBalance;
    final boxColor = bal < 0
        ? AppColors.dangerTint
        : (bal > 0 ? AppColors.emeraldTint : AppColors.scaffold);
    final caption = bal < 0
        ? '(Receivable / Overdrawn)'
        : (bal > 0 ? 'Business owes partner' : 'All settled');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.navyTint,
                  child: Text(
                    s.name.isEmpty ? '?' : s.name[0].toUpperCase(),
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, color: AppColors.navy),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    s.name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.navyTint,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${formatPercent(s.splitPercent)}% split',
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy),
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(height: 1, color: AppColors.border),
            ),
            _Line(
              label: s.shareLabel,
              value: formatPkr(s.share),
              color: s.isLoss ? AppColors.danger : AppColors.emerald,
            ),
            _Line(label: 'Capital added', value: formatPkr(s.capitalAdded)),
            _Line(label: 'Withdrawals', value: formatPkr(s.withdrawals)),
            _Line(label: 'Settlements', value: formatPkr(s.settlements)),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: boxColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Net Balance',
                            style: TextStyle(
                                fontSize: 12, color: AppColors.textMuted)),
                        Text(
                          caption,
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.balance(bal)),
                        ),
                        if (bal < 0)
                          const Text(
                            'Owes the business',
                            style: TextStyle(
                                fontSize: 12, color: AppColors.textMuted),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        formatPkr(bal),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.balance(bal),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  const _Line({required this.label, required this.value, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style: const TextStyle(color: AppColors.textMuted)),
          ),
          Text(
            value,
            style: TextStyle(
                fontWeight: FontWeight.w700,
                color: color ?? AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}
