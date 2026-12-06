import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/sale.dart';
import '../providers/sales_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/collect_payment_sheet.dart';
import '../widgets/expense_card.dart';
import '../widgets/filter_pill_bar.dart';
import '../widgets/log_expense_sheet.dart';
import '../widgets/pending_udhar_card.dart';
import '../widgets/profit_summary_card.dart';
import '../widgets/record_sale_sheet.dart';
import '../widgets/sale_card.dart';

enum _Filter { all, paid, pending, expenses }

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  _Filter _filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    final sales = context.watch<SalesProvider>();

    final saleList = switch (_filter) {
      _Filter.paid => sales.paidSales,
      _Filter.pending => sales.pendingSales,
      _ => sales.sales,
    };

    final labels = <_Filter, String>{
      _Filter.all: 'All (${sales.sales.length})',
      _Filter.paid: 'Paid (${sales.paidSales.length})',
      _Filter.pending: 'Udhar / Pending (${sales.pendingCount})',
      _Filter.expenses: 'Expenses (${sales.expenses.length})',
    };

    final emptyText = switch (_filter) {
      _Filter.paid => 'No paid sales yet.',
      _Filter.pending => 'No pending Udhar. Everything is collected.',
      _ => 'No sales yet. Tap Record sale to add one.',
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Sales')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          PendingUdharCard(
            amount: sales.pendingReceivable,
            count: sales.pendingCount,
            onTap: sales.pendingCount == 0
                ? null
                : () => setState(() => _filter = _Filter.pending),
          ),
          const SizedBox(height: 12),
          ProfitSummaryCard(
            netProfit: sales.netProfit,
            revenue: sales.totalRevenue,
            cogs: sales.totalCogs,
            expenses: sales.totalExpenses,
            // The Pending Udhar card above already shows what is left to collect.
            toCollect: 0,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => showRecordSaleSheet(context),
                  icon: const Icon(Icons.point_of_sale, size: 20),
                  label: const Text('Record sale'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => showLogExpenseSheet(context),
                  icon: const Icon(Icons.receipt_outlined, size: 20),
                  label: const Text('Log expense'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.amber,
                    side: const BorderSide(color: AppColors.amber),
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilterPillBar<_Filter>(
            items: [for (final f in _Filter.values) (f, labels[f]!)],
            selected: _filter,
            onChanged: (f) => setState(() => _filter = f),
          ),
          const SizedBox(height: 14),
          if (_filter == _Filter.expenses) ...[
            if (sales.expenses.isEmpty)
              const _Empty(
                  'No business expenses yet. Tap Log expense to add one.')
            else
              for (final e in sales.expenses) ...[
                ExpenseCard(expense: e),
                const SizedBox(height: 10),
              ],
          ] else ...[
            if (saleList.isEmpty)
              _Empty(emptyText)
            else
              for (final Sale s in saleList) ...[
                SaleCard(
                  sale: s,
                  onMarkPaid: () => showCollectPaymentSheet(context, s),
                ),
                const SizedBox(height: 12),
              ],
          ],
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  final String text;
  const _Empty(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textMuted),
        ),
      ),
    );
  }
}
