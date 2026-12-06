import '../utils/json_utils.dart';

enum PartnerKey { partner1, partner2 }

enum LedgerEntryType { withdrawal, capitalAdded, settlement }

extension LedgerEntryTypeX on LedgerEntryType {
  String get label => switch (this) {
        LedgerEntryType.withdrawal => 'Withdrawal',
        LedgerEntryType.capitalAdded => 'Capital Added',
        LedgerEntryType.settlement => 'Settlement',
      };

  String get hint => switch (this) {
        LedgerEntryType.withdrawal => 'Partner took money out of the business.',
        LedgerEntryType.capitalAdded => 'Partner put money into the business.',
        LedgerEntryType.settlement => 'Profit paid out to the partner.',
      };

  /// Capital Added raises a partner's balance; the other two lower it.
  bool get increasesBalance => this == LedgerEntryType.capitalAdded;
}

class PartnerLedgerEntry {
  final String id;
  final DateTime date;
  final PartnerKey partnerKey;
  final LedgerEntryType type;
  final int amount; // whole PKR, always positive
  final String note;

  PartnerLedgerEntry({
    required this.id,
    required this.date,
    required this.partnerKey,
    required this.type,
    required this.amount,
    this.note = '',
  }) : assert(amount > 0, 'amount must be positive');

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'partnerKey': partnerKey.name,
        'type': type.name,
        'amount': amount,
        'note': note,
      };

  factory PartnerLedgerEntry.fromJson(Map<String, dynamic> j) {
    final amount = jsonInt(j, 'amount');
    if (amount <= 0) throw const FormatException('amount must be > 0');
    return PartnerLedgerEntry(
      id: jsonString(j, 'id'),
      date: jsonDate(j, 'date'),
      partnerKey: jsonEnum(PartnerKey.values, j, 'partnerKey'),
      type: jsonEnum(LedgerEntryType.values, j, 'type'),
      amount: amount,
      note: jsonString(j, 'note', allowEmpty: true),
    );
  }
}
