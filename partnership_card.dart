import 'package:flutter/material.dart';

import '../models/partner_summary.dart';
import '../utils/app_theme.dart';
import '../utils/currency.dart';
import '../utils/percent.dart';

/// Home-screen partnership card. Shows live shares and balances.
class PartnershipCard extends StatelessWidget {
  final List<PartnerSummary> partners; // exactly two: partner 1, partner 2

  const PartnershipCard({super.key, required this.partners});

  @override
  Widget build(BuildContext context) {
    final a = partners[0];
    final b = partners[1];
    final flexA = (a.splitPercent * 100).round();
    final flexB = (b.splitPercent * 100).round();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.handshake_outlined,
                    size: 20, color: AppColors.navy),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Partnership',
                    style: TextStyle(
                        fontWeight: FontWeight.w700, color: AppColors.navy),
                  ),
                ),
                Text(
                  '${formatPercent(a.splitPercent)} / ${formatPercent(b.splitPercent)} split',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Row(
                children: [
                  if (flexA > 0)
                    Expanded(
                      flex: flexA,
                      child: Container(height: 12, color: AppColors.navy),
                    ),
                  if (flexB > 0)
                    Expanded(
                      flex: flexB,
                      child: Container(height: 12, color: AppColors.emerald),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                      child: _PartnerColumn(summary: a, dot: AppColors.navy)),
                  const VerticalDivider(
                      width: 24, thickness: 1, color: AppColors.border),
                  Expanded(
                      child:
                          _PartnerColumn(summary: b, dot: AppColors.emerald)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PartnerColumn extends StatelessWidget {
  final PartnerSummary summary;
  final Color dot;
  const _PartnerColumn({required this.summary, required this.dot});

  @override
  Widget build(BuildContext context) {
    final s = summary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                s.name,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _Row(
          label: '${s.shareLabel} (${formatPercent(s.splitPercent)}%)',
          value: formatPkr(s.share),
          valueColor: s.isLoss ? AppColors.danger : null,
        ),
        _Row(label: 'Withdrawn', value: formatPkr(s.withdrawals)),
        _Row(
          label: 'Net Balance',
          value: formatPkr(s.netBalance),
          valueColor: AppColors.balance(s.netBalance),
          caption: s.isOverdrawn ? '(Receivable / Overdrawn)' : null,
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final String? caption;
  const _Row({
    required this.label,
    required this.value,
    this.valueColor,
    this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style:
                  const TextStyle(fontSize: 11, color: AppColors.textMuted)),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: valueColor ?? AppColors.textPrimary,
              ),
            ),
          ),
          if (caption != null)
            Text(
              caption!,
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.danger),
            ),
        ],
      ),
    );
  }
}
