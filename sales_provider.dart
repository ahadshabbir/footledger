import 'package:flutter/foundation.dart';

import '../models/business_expense.dart';
import '../models/sale.dart';
import '../models/stock_batch.dart';
import '../utils/validators.dart';
import 'inventory_provider.dart';

class SalesProvider extends ChangeNotifier {
  final List<Sale> _sales = [];
  final List<BusinessExpense> _expenses = [];
  int _idCounter = 0;

  /// Newest first.
  List<Sale> get sales => List.unmodifiable(_sales);
  List<BusinessExpense> get expenses => List.unmodifiable(_expenses);

  // ---- Accounting ----

  /// Revenue = sum(qtySold * sellingPricePerPair)
  int get totalRevenue => _sales.fold(0, (sum, s) => sum + s.revenue);

  /// COGS = sum(qtySold * costPerPairSnapshot)
  int get totalCogs => _sales.fold(0, (sum, s) => sum + s.cogs);

  /// Extra expenses attached to individual sales.
  int get totalSaleExtraExpenses =>
      _sales.fold(0, (sum, s) => sum + s.extraExpense);

  /// General expenses (polish, shop rent, market travel...).
  int get totalBusinessExpenses =>
      _expenses.fold(0, (sum, e) => sum + e.amount);

  int get totalExpenses => totalSaleExtraExpenses + totalBusinessExpenses;

  /// Net Profit = Revenue - COGS - Extra Expenses (sale extras + business).
  int get netProfit => totalRevenue - totalCogs - totalExpenses;

  /// Revenue of sales made in the current calendar month.
  int get monthSales {
    final now = DateTime.now();
    return _sales
        .where((s) => s.date.year == now.year && s.date.month == now.month)
        .fold(0, (sum, s) => sum + s.revenue);
  }

  /// Money still to collect from pending sales.
  int get pendingReceivable => _sales
      .where((s) => s.paymentStatus == PaymentStatus.pending)
      .fold(0, (sum, s) => sum + s.revenue);

  List<Sale> get pendingSales =>
      _sales.where((s) => s.paymentStatus == PaymentStatus.pending).toList();

  List<Sale> get paidSales =>
      _sales.where((s) => s.paymentStatus == PaymentStatus.paid).toList();

  /// Number of sales still waiting for payment.
  int get pendingCount => pendingSales.length;

  // ---- Actions ----

  /// Records a sale and deducts the pairs from the batch. Returns an error
  /// message, or null on success. Everything is validated before any state
  /// changes, so a failed sale never touches stock or totals.
  String? recordSale({
    required InventoryProvider inventory,
    required String batchId,
    required int qtySold,
    required int sellingPricePerPair,
    int extraExpense = 0,
    String expenseNote = '',
    required PaymentMode paymentMode,
    required PaymentStatus paymentStatus,
    String customerName = '',
  }) {
    final batch = inventory.batchById(batchId);
    if (batch == null) return 'Choose a batch to sell from';
    if (batch.status != BatchStatus.inStock || batch.availableQty <= 0) {
      return 'This batch has no pairs in stock';
    }
    if (qtySold <= 0) return 'Quantity must be more than 0';
    if (qtySold > batch.availableQty) {
      return 'Only ${batch.availableQty} pairs available in this batch';
    }
    if (sellingPricePerPair <= 0 || sellingPricePerPair > Validators.maxPrice) {
      return 'Selling price must be more than 0';
    }
    if (extraExpense < 0 || extraExpense > Validators.maxPrice) {
      return 'Extra expense is not valid';
    }

    // Credit sales are always pending until marked paid.
    final status =
        paymentMode == PaymentMode.udhar ? PaymentStatus.pending : paymentStatus;
    final customer = customerName.trim();
    if (status == PaymentStatus.pending && customer.isEmpty) {
      return 'Customer name is required for pending payments';
    }

    final stockError = inventory.deductStock(batchId, qtySold);
    if (stockError != null) return stockError;

    _sales.insert(
      0,
      Sale(
        id: _newId('S'),
        date: DateTime.now(),
        batchId: batch.id,
        shoeName: batch.shoeName,
        qtySold: qtySold,
        sellingPricePerPair: sellingPricePerPair,
        costPerPairSnapshot: batch.costPerPair,
        extraExpense: extraExpense,
        expenseNote: expenseNote.trim(),
        paymentMode: paymentMode,
        paymentStatus: status,
        customerName: customer,
      ),
    );
    notifyListeners();
    return null;
  }

  /// Returns false if the sale is missing or already paid.
  bool markPaid(String saleId) {
    final i = _sales.indexWhere((s) => s.id == saleId);
    if (i < 0 || _sales[i].paymentStatus == PaymentStatus.paid) return false;
    _sales[i] = _sales[i].copyWith(paymentStatus: PaymentStatus.paid);
    notifyListeners();
    return true;
  }

  /// Collects a pending sale: sets it to Paid and records how it was paid.
  /// Returns an error message, or null on success. Revenue and profit were
  /// already counted at sale time, so only the receivable totals change.
  String? collectPayment(String saleId, PaymentMode mode) {
    final i = _sales.indexWhere((s) => s.id == saleId);
    if (i < 0) return 'Sale not found';
    if (_sales[i].paymentStatus == PaymentStatus.paid) {
      return 'This sale is already paid';
    }
    if (mode == PaymentMode.udhar) {
      return 'Choose how the payment was received';
    }
    _sales[i] = _sales[i]
        .copyWith(paymentStatus: PaymentStatus.paid, paymentMode: mode);
    notifyListeners();
    return null;
  }

  /// Logs a general business expense. Returns an error message, or null.
  String? addExpense({
    required ExpenseCategory category,
    required int amount,
    String note = '',
  }) {
    if (amount <= 0 || amount > Validators.maxPrice) {
      return 'Amount must be more than 0';
    }
    final n = note.trim();
    if (category == ExpenseCategory.other && n.isEmpty) {
      return 'Add a note for this expense';
    }
    _expenses.insert(
      0,
      BusinessExpense(
        id: _newId('E'),
        date: DateTime.now(),
        category: category,
        amount: amount,
        note: n,
      ),
    );
    notifyListeners();
    return null;
  }

  /// Replaces all sales and expenses (loading saved data, sample data, reset).
  void replaceAll({
    required List<Sale> sales,
    required List<BusinessExpense> expenses,
  }) {
    _sales
      ..clear()
      ..addAll(sales)
      ..sort((a, b) => b.date.compareTo(a.date));
    _expenses
      ..clear()
      ..addAll(expenses)
      ..sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
  }

  void clear() => replaceAll(sales: const [], expenses: const []);

  List<Map<String, dynamic>> salesToJson() =>
      _sales.map((s) => s.toJson()).toList();

  List<Map<String, dynamic>> expensesToJson() =>
      _expenses.map((e) => e.toJson()).toList();

  String _newId(String prefix) {
    String id;
    do {
      id = '$prefix${DateTime.now().microsecondsSinceEpoch}-${_idCounter++}';
    } while (_sales.any((s) => s.id == id) ||
        _expenses.any((e) => e.id == id));
    return id;
  }
}
