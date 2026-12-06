import 'package:flutter/foundation.dart';

import '../models/partner_config.dart';
import '../models/partner_ledger_entry.dart';
import '../models/partner_summary.dart';
import '../utils/validators.dart';
import 'sales_provider.dart';

class PartnershipProvider extends ChangeNotifier {
  PartnershipProvider({required SalesProvider sales}) : _sales = sales {
    // Live link: any sale or expense change refreshes shares and balances.
    _sales.addListener(notifyListeners);
  }

  final SalesProvider _sales;

  String _partner1Name = 'You';
  String _partner2Name = 'Partner';
  double _partner1Split = 60.0;
  double _partner2Split = 40.0;

  final List<PartnerLedgerEntry> _entries = [];
  int _idCounter = 0;

  String get partner1Name => _partner1Name;
  String get partner2Name => _partner2Name;
  double get partner1Split => _partner1Split;
  double get partner2Split => _partner2Split;

  /// Newest first.
  List<PartnerLedgerEntry> get entries => List.unmodifiable(_entries);

  /// Live from SalesProvider.
  int get netProfit => _sales.netProfit;

  String nameOf(PartnerKey k) =>
      k == PartnerKey.partner1 ? _partner1Name : _partner2Name;

  double splitOf(PartnerKey k) =>
      k == PartnerKey.partner1 ? _partner1Split : _partner2Split;

  /// Share = netProfit * split / 100, negative when the business is at a loss.
  /// Partner 1 is rounded to whole PKR and partner 2 takes the remainder, so
  /// the two shares always add up exactly to netProfit.
  int shareOf(PartnerKey k) {
    final p1 = (netProfit * _partner1Split / 100).round();
    return k == PartnerKey.partner1 ? p1 : netProfit - p1;
  }

  int _sumOf(PartnerKey k, LedgerEntryType t) => _entries
      .where((e) => e.partnerKey == k && e.type == t)
      .fold(0, (sum, e) => sum + e.amount);

  PartnerSummary summaryOf(PartnerKey k) => PartnerSummary(
        key: k,
        name: nameOf(k),
        splitPercent: splitOf(k),
        share: shareOf(k),
        capitalAdded: _sumOf(k, LedgerEntryType.capitalAdded),
        withdrawals: _sumOf(k, LedgerEntryType.withdrawal),
        settlements: _sumOf(k, LedgerEntryType.settlement),
      );

  List<PartnerSummary> get summaries =>
      [summaryOf(PartnerKey.partner1), summaryOf(PartnerKey.partner2)];

  /// What a partner's net balance would be after a new entry (for previews).
  int balanceAfter(PartnerKey k, LedgerEntryType type, int amount) {
    final current = summaryOf(k).netBalance;
    return type.increasesBalance ? current + amount : current - amount;
  }

  /// Records a ledger entry. Returns an error message, or null on success.
  /// Overdrawing is allowed: it shows up as a red negative balance.
  String? addEntry({
    required PartnerKey partnerKey,
    required LedgerEntryType type,
    required int amount,
    String note = '',
  }) {
    if (amount <= 0) return 'Amount must be more than 0';
    if (amount > Validators.maxLedgerAmount) return 'Amount is too large';
    if (note.trim().length > 100) return 'Note is too long';

    _entries.insert(
      0,
      PartnerLedgerEntry(
        id: _newId(),
        date: DateTime.now(),
        partnerKey: partnerKey,
        type: type,
        amount: amount,
        note: note.trim(),
      ),
    );
    notifyListeners();
    return null;
  }

  /// Updates names and split. Returns an error message, or null on success.
  String? updateConfig({
    required String partner1Name,
    required String partner2Name,
    required double partner1Split,
    required double partner2Split,
  }) {
    final n1 = partner1Name.trim();
    final n2 = partner2Name.trim();
    if (n1.isEmpty || n2.isEmpty) return 'Both partner names are required';
    if (n1.length > 30 || n2.length > 30) return 'Names are too long';
    if (!partner1Split.isFinite || !partner2Split.isFinite) {
      return 'Enter valid split percentages';
    }
    if (partner1Split < 0 || partner2Split < 0) {
      return 'Split cannot be negative';
    }
    final total = partner1Split + partner2Split;
    if ((total - 100).abs() > 0.001) {
      return 'Splits must add up to 100% (now ${total.toStringAsFixed(2)}%)';
    }

    _partner1Name = n1;
    _partner2Name = n2;
    _partner1Split = partner1Split;
    _partner2Split = partner2Split;
    notifyListeners();
    return null;
  }

  PartnerConfig get config => PartnerConfig(
        partner1Name: _partner1Name,
        partner2Name: _partner2Name,
        partner1Split: _partner1Split,
        partner2Split: _partner2Split,
      );

  List<Map<String, dynamic>> ledgerToJson() =>
      _entries.map((e) => e.toJson()).toList();

  /// Replaces config and ledger (loading saved data, sample data, reset).
  void replaceAll({
    required PartnerConfig config,
    required List<PartnerLedgerEntry> entries,
  }) {
    _partner1Name = config.partner1Name;
    _partner2Name = config.partner2Name;
    _partner1Split = config.partner1Split;
    _partner2Split = config.partner2Split;
    _entries
      ..clear()
      ..addAll(entries)
      ..sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
  }

  /// Back to defaults: You 60% / Partner 40% and an empty ledger.
  void clear() => replaceAll(config: const PartnerConfig(), entries: const []);

  String _newId() {
    String id;
    do {
      id = 'L${DateTime.now().microsecondsSinceEpoch}-${_idCounter++}';
    } while (_entries.any((e) => e.id == id));
    return id;
  }

  @override
  void dispose() {
    _sales.removeListener(notifyListeners);
    super.dispose();
  }
}
