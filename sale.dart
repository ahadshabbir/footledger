import '../utils/json_utils.dart';

enum PaymentMode { cash, mobileWallet, bankTransfer, udhar }

extension PaymentModeX on PaymentMode {
  String get label => switch (this) {
        PaymentMode.cash => 'Cash',
        PaymentMode.mobileWallet => 'JazzCash / EasyPaisa',
        PaymentMode.bankTransfer => 'Bank Transfer',
        PaymentMode.udhar => 'Udhar / Credit',
      };
}

enum PaymentStatus { paid, pending }

extension PaymentStatusX on PaymentStatus {
  String get label => this == PaymentStatus.paid ? 'Paid' : 'Pending';
}

/// One sale. [costPerPairSnapshot] freezes the batch cost at the time of sale,
/// so later changes to a batch never rewrite past profit.
class Sale {
  final String id;
  final DateTime date;
  final String batchId;
  final String shoeName;
  final int qtySold;
  final int sellingPricePerPair;
  final int costPerPairSnapshot;
  final int extraExpense;
  final String expenseNote;
  final PaymentMode paymentMode;
  final PaymentStatus paymentStatus;
  final String customerName;

  Sale({
    required this.id,
    required this.date,
    required this.batchId,
    required this.shoeName,
    required this.qtySold,
    required this.sellingPricePerPair,
    required this.costPerPairSnapshot,
    this.extraExpense = 0,
    this.expenseNote = '',
    required this.paymentMode,
    required this.paymentStatus,
    this.customerName = '',
  })  : assert(qtySold > 0, 'qtySold must be positive'),
        assert(sellingPricePerPair > 0, 'price must be positive'),
        assert(costPerPairSnapshot > 0, 'cost must be positive'),
        assert(extraExpense >= 0, 'extraExpense cannot be negative');

  int get revenue => qtySold * sellingPricePerPair;
  int get cogs => qtySold * costPerPairSnapshot;
  int get profit => revenue - cogs - extraExpense;

  Sale copyWith({PaymentStatus? paymentStatus, PaymentMode? paymentMode}) =>
      Sale(
        id: id,
        date: date,
        batchId: batchId,
        shoeName: shoeName,
        qtySold: qtySold,
        sellingPricePerPair: sellingPricePerPair,
        costPerPairSnapshot: costPerPairSnapshot,
        extraExpense: extraExpense,
        expenseNote: expenseNote,
        paymentMode: paymentMode ?? this.paymentMode,
        paymentStatus: paymentStatus ?? this.paymentStatus,
        customerName: customerName,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'batchId': batchId,
        'shoeName': shoeName,
        'qtySold': qtySold,
        'sellingPricePerPair': sellingPricePerPair,
        'costPerPairSnapshot': costPerPairSnapshot,
        'extraExpense': extraExpense,
        'expenseNote': expenseNote,
        'paymentMode': paymentMode.name,
        'paymentStatus': paymentStatus.name,
        'customerName': customerName,
      };

  factory Sale.fromJson(Map<String, dynamic> j) {
    final qty = jsonInt(j, 'qtySold');
    final price = jsonInt(j, 'sellingPricePerPair');
    final cost = jsonInt(j, 'costPerPairSnapshot');
    final extra = jsonInt(j, 'extraExpense', fallback: 0);
    if (qty <= 0) throw const FormatException('qtySold must be > 0');
    if (price <= 0) throw const FormatException('price must be > 0');
    if (cost <= 0) throw const FormatException('cost must be > 0');
    if (extra < 0) throw const FormatException('extraExpense must be >= 0');
    return Sale(
      id: jsonString(j, 'id'),
      date: jsonDate(j, 'date'),
      batchId: jsonString(j, 'batchId'),
      shoeName: jsonString(j, 'shoeName'),
      qtySold: qty,
      sellingPricePerPair: price,
      costPerPairSnapshot: cost,
      extraExpense: extra,
      expenseNote: jsonString(j, 'expenseNote', allowEmpty: true),
      paymentMode: jsonEnum(PaymentMode.values, j, 'paymentMode'),
      paymentStatus: jsonEnum(PaymentStatus.values, j, 'paymentStatus'),
      customerName: jsonString(j, 'customerName', allowEmpty: true),
    );
  }
}
