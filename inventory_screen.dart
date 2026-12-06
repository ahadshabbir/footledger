import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/stock_batch.dart';
import '../providers/inventory_provider.dart';
import '../utils/app_theme.dart';
import '../utils/currency.dart';
import '../widgets/batch_card.dart';
import '../widgets/filter_pill_bar.dart';
import '../widgets/log_stock_sheet.dart';

enum _Filter { all, wholesale, custom, special, inProduction, inStock }

extension _FilterX on _Filter {
  String get label => switch (this) {
        _Filter.all => 'All',
        _Filter.wholesale => SourceType.wholesale.label,
        _Filter.custom => SourceType.custom.label,
        _Filter.special => SourceType.special.label,
        _Filter.inProduction => 'In Production',
        _Filter.inStock => 'In Stock',
      };

  bool matches(StockBatch b) => switch (this) {
        _Filter.all => true,
        _Filter.wholesale => b.sourceType == SourceType.wholesale,
        _Filter.custom => b.sourceType == SourceType.custom,
        _Filter.special => b.sourceType == SourceType.special,
        // In Production or Order Confirmed
        _Filter.inProduction => b.isPending,
        _Filter.inStock => b.status == BatchStatus.inStock,
      };
}

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final _searchController = TextEditingController();
  _Filter _filter = _Filter.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matchesQuery(StockBatch b) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return b.shoeName.toLowerCase().contains(q) ||
        b.sku.toLowerCase().contains(q) ||
        b.partyName.toLowerCase().contains(q);
  }

  void _markInStock(BuildContext context, StockBatch b) {
    final ok = context.read<InventoryProvider>().markInStock(b.id);
    if (ok) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
            SnackBar(content: Text('${b.shoeName} is now In Stock')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final inv = context.watch<InventoryProvider>();
    final shown =
        inv.batches.where((b) => _filter.matches(b) && _matchesQuery(b)).toList();

    final pairs = shown.fold<int>(0, (sum, b) => sum + b.availableQty);
    final cost = shown.fold<int>(0, (sum, b) => sum + b.availableValue);
    final batchWord = shown.length == 1 ? 'batch' : 'batches';
    final pairWord = pairs == 1 ? 'pair' : 'pairs';

    return Scaffold(
      appBar: AppBar(title: const Text('Inventory')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showLogStockSheet(context),
        backgroundColor: AppColors.amber,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Log stock'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          Row(
            children: [
              Expanded(
                child: _SummaryCard(
                  label: 'Stock Value (In Stock)',
                  value: formatPkr(inv.stockValue),
                  color: AppColors.emerald,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SummaryCard(
                  label: 'Pending Stock (${inv.pendingCount})',
                  value: formatPkr(inv.pendingStockValue),
                  color: AppColors.amber,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _query = v),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search shoe, SKU or supplier',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    ),
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
          const SizedBox(height: 12),
          FilterPillBar<_Filter>(
            items: [for (final f in _Filter.values) (f, f.label)],
            selected: _filter,
            onChanged: (f) => setState(() => _filter = f),
          ),
          const SizedBox(height: 12),
          Text(
            '${shown.length} $batchWord, $pairs $pairWord, ${formatPkr(cost)} total cost',
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted),
          ),
          const SizedBox(height: 12),
          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  inv.batches.isEmpty
                      ? 'No batches yet. Tap Log stock to add one.'
                      : 'No batches match your search or filter.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textMuted),
                ),
              ),
            )
          else
            for (final b in shown) ...[
              BatchCard(
                batch: b,
                onMarkInStock: () => _markInStock(context, b),
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _SummaryCard(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textMuted)),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w800, color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
