import '../models/app_data.dart';
import '../models/business_expense.dart';
import '../models/partner_config.dart';
import '../models/partner_ledger_entry.dart';
import '../models/sale.dart';
import '../models/stock_batch.dart';

/// Example data with consistent stock: each batch's availableQty already
/// reflects the sample sales made from it.
AppData buildSampleData({required DateTime now, required PartnerConfig config}) {
  DateTime ago(int days) => now.subtract(Duration(days: days));

  final batches = [
    StockBatch(
      id: 'sample-batch-3',
      createdAt: ago(3),
      shoeName: 'Bridal Khussa, Size 7',
      sku: 'BRI-0003',
      sourceType: SourceType.special,
      partyName: 'Hina Raza',
      initialQty: 2,
      availableQty: 2,
      costPerPair: 3200,
      status: BatchStatus.orderConfirmed,
      advancePaid: 3000,
    ),
    StockBatch(
      id: 'sample-batch-2',
      createdAt: ago(5),
      shoeName: 'Handmade Peshawari Chappal',
      sku: 'HAN-0002',
      sourceType: SourceType.custom,
      partyName: 'Ustad Bashir',
      initialQty: 40,
      availableQty: 40,
      costPerPair: 1800,
      status: BatchStatus.inProduction,
      advancePaid: 20000,
      notes: 'Expected from karigar next week.',
    ),
    StockBatch(
      id: 'sample-batch-4',
      createdAt: ago(12),
      shoeName: 'Ladies Sandals',
      sku: 'LAD-0004',
      sourceType: SourceType.wholesale,
      partyName: 'Sultan Footwear',
      initialQty: 60,
      availableQty: 48, // 12 sold
      costPerPair: 950,
      status: BatchStatus.inStock,
    ),
    StockBatch(
      id: 'sample-batch-1',
      createdAt: ago(20),
      shoeName: "Men's Leather Loafers",
      sku: 'MEN-0001',
      sourceType: SourceType.wholesale,
      partyName: 'Rehman Traders, Anarkali',
      initialQty: 120,
      availableQty: 104, // 16 sold
      costPerPair: 2450,
      status: BatchStatus.inStock,
    ),
  ];

  final sales = [
    Sale(
      id: 'sample-sale-3',
      date: ago(1),
      batchId: 'sample-batch-1',
      shoeName: "Men's Leather Loafers",
      qtySold: 6,
      sellingPricePerPair: 3600,
      costPerPairSnapshot: 2450,
      paymentMode: PaymentMode.udhar,
      paymentStatus: PaymentStatus.pending,
      customerName: 'Bilal Shoe Store',
    ),
    Sale(
      id: 'sample-sale-2',
      date: ago(3),
      batchId: 'sample-batch-4',
      shoeName: 'Ladies Sandals',
      qtySold: 12,
      sellingPricePerPair: 1500,
      costPerPairSnapshot: 950,
      extraExpense: 300,
      expenseNote: 'Packing',
      paymentMode: PaymentMode.mobileWallet,
      paymentStatus: PaymentStatus.paid,
      customerName: 'Ayesha',
    ),
    Sale(
      id: 'sample-sale-1',
      date: ago(6),
      batchId: 'sample-batch-1',
      shoeName: "Men's Leather Loafers",
      qtySold: 10,
      sellingPricePerPair: 3500,
      costPerPairSnapshot: 2450,
      paymentMode: PaymentMode.cash,
      paymentStatus: PaymentStatus.paid,
    ),
  ];

  final expenses = [
    BusinessExpense(
      id: 'sample-exp-3',
      date: ago(2),
      category: ExpenseCategory.marketTravel,
      amount: 800,
      note: 'Lahore market trip',
    ),
    BusinessExpense(
      id: 'sample-exp-2',
      date: ago(4),
      category: ExpenseCategory.polish,
      amount: 1200,
    ),
    BusinessExpense(
      id: 'sample-exp-1',
      date: ago(10),
      category: ExpenseCategory.shopRent,
      amount: 10000,
      note: 'Monthly rent',
    ),
  ];

  final ledger = [
    PartnerLedgerEntry(
      id: 'sample-led-3',
      date: ago(2),
      partnerKey: PartnerKey.partner2,
      type: LedgerEntryType.settlement,
      amount: 1000,
    ),
    PartnerLedgerEntry(
      id: 'sample-led-2',
      date: ago(5),
      partnerKey: PartnerKey.partner1,
      type: LedgerEntryType.withdrawal,
      amount: 3000,
      note: 'Personal expense',
    ),
    PartnerLedgerEntry(
      id: 'sample-led-1',
      date: ago(15),
      partnerKey: PartnerKey.partner2,
      type: LedgerEntryType.capitalAdded,
      amount: 20000,
      note: 'Initial capital',
    ),
  ];

  return AppData(
    batches: batches,
    sales: sales,
    standaloneExpenses: expenses,
    partnerConfig: config,
    partnerLedger: ledger,
  );
}
