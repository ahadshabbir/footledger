import 'business_expense.dart';
import 'partner_config.dart';
import 'partner_ledger_entry.dart';
import 'sale.dart';
import 'stock_batch.dart';

/// Everything FootLedger stores on the device.
class AppData {
  final List<StockBatch> batches;
  final List<Sale> sales;
  final List<BusinessExpense> standaloneExpenses;
  final PartnerConfig partnerConfig;
  final List<PartnerLedgerEntry> partnerLedger;

  const AppData({
    this.batches = const [],
    this.sales = const [],
    this.standaloneExpenses = const [],
    this.partnerConfig = const PartnerConfig(),
    this.partnerLedger = const [],
  });

  static const empty = AppData();
}
