import '../utils/json_utils.dart';

enum ExpenseCategory { polish, shopRent, marketTravel, other }

extension ExpenseCategoryX on ExpenseCategory {
  String get label => switch (this) {
        ExpenseCategory.polish => 'Polish',
        ExpenseCategory.shopRent => 'Shop rent',
        ExpenseCategory.marketTravel => 'Market travel',
        ExpenseCategory.other => 'Other',
      };
}

/// A general business expense not tied to one sale. Reduces Net Profit.
class BusinessExpense {
  final String id;
  final DateTime date;
  final ExpenseCategory category;
  final int amount; // whole PKR
  final String note;

  BusinessExpense({
    required this.id,
    required this.date,
    required this.category,
    required this.amount,
    this.note = '',
  }) : assert(amount > 0, 'amount must be positive');

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'category': category.name,
        'amount': amount,
        'note': note,
      };

  factory BusinessExpense.fromJson(Map<String, dynamic> j) {
    final amount = jsonInt(j, 'amount');
    if (amount <= 0) throw const FormatException('amount must be > 0');
    return BusinessExpense(
      id: jsonString(j, 'id'),
      date: jsonDate(j, 'date'),
      category: jsonEnum(ExpenseCategory.values, j, 'category'),
      amount: amount,
      note: jsonString(j, 'note', allowEmpty: true),
    );
  }
}
