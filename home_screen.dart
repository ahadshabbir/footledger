import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/stock_batch.dart';
import '../providers/inventory_provider.dart';
import '../providers/partnership_provider.dart';
import '../providers/sales_provider.dart';
import '../utils/app_theme.dart';
import '../utils/currency.dart';
import '../widgets/kpi_card.dart';
import '../widgets/partnership_card.dart';
import '../widgets/pending_stock_strip.dart';
import '../widgets/quick_actions_row.dart';
import '../widgets/source_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final inventory = context.watch<InventoryProvider>();
    final sales = context.watch<SalesProvider>();
    final partnership = context.watch<PartnershipProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('FootLedger')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. KPI strip
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: KpiCard(
                        label: 'Current Stock Value',
                        value: formatPkr(inventory.stockValue),
                        icon: Icons.inventory_2_outlined,
                        accent: AppColors.emerald,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: KpiCard(
                        label: "This Month's Sales",
                        value: formatPkr(sales.monthSales),
                        icon: Icons.trending_up,
                        accent: AppColors.navy,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: KpiCard(
                        label: 'Net Profit',
                        value: formatPkr(sales.netProfit),
                        icon: Icons.account_balance_wallet_outlined,
                        accent: AppColors.emerald,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              PendingStockStrip(
                value: inventory.pendingStockValue,
                batchCount: inventory.pendingCount,
              ),
              const SizedBox(height: 20),

              // 2. Quick actions
              const _SectionTitle('Quick actions'),
              const QuickActionsRow(),
              const SizedBox(height: 24),

              // 3. Inventory sources (latest batch per source)
              const _SectionTitle('Inventory sources'),
              for (final type in SourceType.values) ...[
                SourceCard(type: type, batch: inventory.latestOf(type)),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 12),

              // 4. Partnership
              const _SectionTitle('Partnership'),
              PartnershipCard(partners: partnership.summaries),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: AppColors.navy,
        ),
      ),
    );
  }
}
