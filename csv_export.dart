import '../models/partner_ledger_entry.dart';
import '../providers/inventory_provider.dart';
import '../providers/partnership_provider.dart';
import '../providers/sales_provider.dart';

class CsvFile {
  final String name;
  final String content;
  const CsvFile(this.name, this.content);
}

String _pad(int n) => n.toString().padLeft(2, '0');
String _date(DateTime d) => '${d.year}-${_pad(d.month)}-${_pad(d.day)}';

String _cell(String v) {
  final needsQuotes =
      v.contains(',') || v.contains('"') || v.contains('\n') || v.contains('\r');
  final escaped = v.replaceAll('"', '""');
  return needsQuotes ? '"$escaped"' : escaped;
}

/// Text cell: escaped, and neutralised if a spreadsheet could read it as a formula.
String _t(String v) {
  final s = v.trim();
  final risky = s.isNotEmpty && '=+-@'.contains(s[0]);
  return _cell(risky ? "'$s" : s);
}

String _n(int v) => v.toString();

String _toCsv(List<String> header, List<List<String>> rows) {
  final b = StringBuffer()..write('${header.join(',')}\r\n');
  for (final r in rows) {
    b.write('${r.join(',')}\r\n');
  }
  return b.toString();
}

/// Builds one CSV per non-empty dataset. Returns an empty list when there is
/// nothing to export.
List<CsvFile> buildCsvFiles({
  required InventoryProvider inventory,
  required SalesProvider sales,
  required PartnershipProvider partnership,
  required DateTime now,
}) {
  final stamp = _date(now);
  final files = <CsvFile>[];

  if (inventory.batches.isNotEmpty) {
    final rows = [
      for (final b in inventory.batches)
        [
          _t(b.id),
          _date(b.createdAt),
          _t(b.shoeName),
          _t(b.sku),
          _t(b.sourceType.label),
          _t(b.partyName),
          _n(b.initialQty),
          _n(b.availableQty),
          _n(b.costPerPair),
          _t(b.status.label),
          _n(b.advancePaid),
          _n(b.availableValue),
          _t(b.notes),
        ],
    ];
    files.add(CsvFile(
      'footledger_inventory_$stamp.csv',
      _toCsv([
        'id', 'created_date', 'shoe_name', 'sku', 'source', 'party',
        'initial_qty', 'available_qty', 'cost_per_pair', 'status',
        'advance_paid', 'available_value', 'notes',
      ], rows),
    ));
  }

  if (sales.sales.isNotEmpty || sales.expenses.isNotEmpty) {
    // Sales and expenses in one timeline. profit_impact adds up to Net Profit.
    final entries = <(DateTime, List<String>)>[
      for (final s in sales.sales)
        (
          s.date,
          [
            'Sale',
            _t(s.id),
            _date(s.date),
            _t(s.shoeName),
            _t(s.customerName),
            _n(s.qtySold),
            _n(s.sellingPricePerPair),
            _n(s.costPerPairSnapshot),
            _n(s.revenue),
            _n(s.cogs),
            _n(s.extraExpense),
            _t(s.expenseNote),
            _t(s.paymentMode.label),
            _t(s.paymentStatus.label),
            _n(s.profit),
          ]
        ),
      for (final e in sales.expenses)
        (
          e.date,
          [
            'Expense',
            _t(e.id),
            _date(e.date),
            _t(e.category.label),
            '',
            '',
            '',
            '',
            '',
            '',
            _n(e.amount),
            _t(e.note),
            '',
            '',
            _n(-e.amount),
          ]
        ),
    ]..sort((a, b) => b.$1.compareTo(a.$1));

    files.add(CsvFile(
      'footledger_sales_expenses_$stamp.csv',
      _toCsv([
        'type', 'id', 'date', 'item_or_category', 'customer', 'qty',
        'selling_price_per_pair', 'cost_per_pair', 'revenue', 'cogs',
        'extra_expense', 'note', 'payment_mode', 'payment_status',
        'profit_impact',
      ], [for (final e in entries) e.$2]),
    ));
  }

  if (partnership.entries.isNotEmpty) {
    final rows = [
      for (final e in partnership.entries)
        [
          _t(e.id),
          _date(e.date),
          _t(partnership.nameOf(e.partnerKey)),
          _t(e.type.label),
          _n(e.amount),
          _n(e.type.increasesBalance ? e.amount : -e.amount),
          _t(e.note),
        ],
    ];
    files.add(CsvFile(
      'footledger_partner_ledger_$stamp.csv',
      _toCsv([
        'id', 'date', 'partner', 'type', 'amount', 'balance_effect', 'note',
      ], rows),
    ));
  }

  return files;
}
