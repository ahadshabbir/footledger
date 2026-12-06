import '../providers/inventory_provider.dart';
import '../providers/partnership_provider.dart';
import '../providers/sales_provider.dart';
import 'currency.dart';
import 'date_format.dart';
import 'percent.dart';

String _plural(int n, String one, String many) => n == 1 ? one : many;

/// Plain-text report that reads well when pasted into WhatsApp.
/// *bold* is WhatsApp formatting.
String buildWhatsAppSummary({
  required InventoryProvider inventory,
  required SalesProvider sales,
  required PartnershipProvider partnership,
  DateTime? now,
}) {
  final b = StringBuffer();
  final profit = sales.netProfit;

  b.writeln('*FootLedger Summary*');
  b.writeln(formatDate(now ?? DateTime.now()));
  b.writeln();

  b.writeln('*Stock*');
  b.writeln('Current Stock Value: ${formatPkr(inventory.stockValue)}');
  b.writeln(
      'Pending Stock: ${formatPkr(inventory.pendingStockValue)} (${inventory.pendingCount} ${_plural(inventory.pendingCount, 'batch', 'batches')})');
  b.writeln();

  b.writeln('*Sales*');
  b.writeln("This Month's Sales: ${formatPkr(sales.monthSales)}");
  b.writeln(
      'Pending Udhar: ${formatPkr(sales.pendingReceivable)} (${sales.pendingCount} ${_plural(sales.pendingCount, 'sale', 'sales')})');
  b.writeln(profit < 0
      ? 'Net Loss: ${formatPkr(-profit)}'
      : 'Net Profit: ${formatPkr(profit)}');
  b.writeln();

  b.writeln(
      '*Partners* (${formatPercent(partnership.partner1Split)}% / ${formatPercent(partnership.partner2Split)}% split)');
  for (final s in partnership.summaries) {
    b.writeln(s.name);
    b.writeln(
        '  ${s.shareLabel}: ${formatPkr(s.isLoss ? -s.share : s.share)}');
    b.writeln('  Withdrawn: ${formatPkr(s.withdrawals)}');
    b.writeln(
        '  Net Balance: ${formatPkr(s.netBalance)}${s.isOverdrawn ? ' (Receivable / Overdrawn)' : ''}');
    b.writeln();
  }

  return b.toString().trimRight();
}
