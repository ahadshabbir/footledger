import 'package:flutter/material.dart';

import '../utils/app_theme.dart';
import '../utils/currency.dart';

/// Highlighted receivable summary. Amber while money is owed, green when clear.
class PendingUdharCard extends StatelessWidget {
  final int amount;
  final int count;
  final VoidCallback? onTap;

  const PendingUdharCard({
    super.key,
    required this.amount,
    required this.count,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final owed = count > 0;
    final accent = owed ? AppColors.amber : AppColors.emerald;
    final tint = owed ? AppColors.amberTint : AppColors.emeraldTint;

    return Card(
      color: tint,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: accent.withValues(alpha: 0.5), width: 1.5),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: Colors.white,
                child: Icon(
                  owed ? Icons.pending_actions : Icons.check_circle_outline,
                  color: accent,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pending Udhar Receivable',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        formatPkr(amount),
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: accent),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      owed
                          ? (count == 1
                              ? '1 pending sale'
                              : '$count pending sales')
                          : 'All payments collected',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              if (owed && onTap != null)
                Icon(Icons.chevron_right, color: accent),
            ],
          ),
        ),
      ),
    );
  }
}
