import 'partner_ledger_entry.dart';

/// Calculated view of one partner, built by PartnershipProvider.
class PartnerSummary {
  final PartnerKey key;
  final String name;
  final double splitPercent;
  final int share; // can be negative when the business is at a loss
  final int capitalAdded;
  final int withdrawals;
  final int settlements;

  const PartnerSummary({
    required this.key,
    required this.name,
    required this.splitPercent,
    required this.share,
    required this.capitalAdded,
    required this.withdrawals,
    required this.settlements,
  });

  /// Net Balance = Share + Capital Added - Withdrawals - Settlements
  int get netBalance => share + capitalAdded - withdrawals - settlements;

  bool get isLoss => share < 0;

  /// Negative balance means the partner owes money back to the business.
  bool get isOverdrawn => netBalance < 0;

  String get shareLabel => isLoss ? 'Net Loss Share' : 'Share';
}
