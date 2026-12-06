import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/partnership_provider.dart';
import '../utils/app_theme.dart';
import '../utils/currency.dart';
import '../utils/percent.dart';
import '../widgets/action_sheets.dart';
import '../widgets/edit_partnership_sheet.dart';
import '../widgets/ledger_entry_card.dart';
import '../widgets/partner_detail_card.dart';

class PartnersScreen extends StatelessWidget {
  const PartnersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PartnershipProvider>();
    final profit = p.netProfit;
    final loss = profit < 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Partners'),
        actions: [
          IconButton(
            tooltip: 'Edit partners and split',
            icon: const Icon(Icons.tune),
            onPressed: () => showEditPartnershipSheet(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loss ? 'Business Net Loss' : 'Business Net Profit',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      formatPkr(profit),
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: loss ? AppColors.danger : AppColors.emerald,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Split ${formatPercent(p.partner1Split)} / ${formatPercent(p.partner2Split)} between ${p.partner1Name} and ${p.partner2Name}',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () =>
                showActionSheet(context, QuickAction.settlePartnership),
            icon: const Icon(Icons.handshake_outlined, size: 20),
            label: const Text('Settle partnership'),
          ),
          const SizedBox(height: 16),
          for (final s in p.summaries) ...[
            PartnerDetailCard(summary: s),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: Text(
              'Ledger',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.navy,
              ),
            ),
          ),
          if (p.entries.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Text(
                  'No entries yet. Tap Settle partnership to record one.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted),
                ),
              ),
            )
          else
            for (final e in p.entries) ...[
              LedgerEntryCard(entry: e, partnerName: p.nameOf(e.partnerKey)),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}
