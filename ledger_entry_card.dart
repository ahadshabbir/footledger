import 'package:flutter/material.dart';

import '../models/partner_ledger_entry.dart';
import '../utils/app_theme.dart';
import '../utils/currency.dart';
import '../utils/date_format.dart';

class LedgerEntryCard extends StatelessWidget {
  final PartnerLedgerEntry entry;
  final String partnerName;

  const LedgerEntryCard(
      {super.key, required this.entry, required this.partnerName});

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final inflow = e.type.increasesBalance;
    final color = inflow ? AppColors.emerald : AppColors.amber;
    final tint = inflow ? AppColors.emeraldTint : AppColors.amberTint;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: tint,
              child: Icon(
                inflow ? Icons.south_west : Icons.north_east,
                size: 18,
                color: color,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$partnerName: ${e.type.label}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary),
                  ),
                  if (e.note.isNotEmpty)
                    Text(e.note,
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.textMuted)),
                  Text(formatDate(e.date),
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textMuted)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${inflow ? '+' : '-'} ${formatPkr(e.amount)}',
              style: TextStyle(fontWeight: FontWeight.w800, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
