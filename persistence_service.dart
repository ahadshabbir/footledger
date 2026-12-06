import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_data.dart';
import '../models/business_expense.dart';
import '../models/partner_config.dart';
import '../models/partner_ledger_entry.dart';
import '../models/sale.dart';
import '../models/stock_batch.dart';
import '../providers/inventory_provider.dart';
import '../providers/partnership_provider.dart';
import '../providers/sales_provider.dart';

/// Saves and loads everything as one JSON document under "footledger_v1".
/// Never throws: empty, corrupted or unreadable storage just means an empty app.
class PersistenceService {
  PersistenceService._(this._prefs);

  static const storageKey = 'footledger_v1';
  static const corruptBackupKey = 'footledger_v1_corrupt';

  final SharedPreferences? _prefs;

  InventoryProvider? _inventory;
  SalesProvider? _sales;
  PartnershipProvider? _partnership;
  Timer? _debounce;

  static Future<PersistenceService> create() async {
    try {
      return PersistenceService._(await SharedPreferences.getInstance());
    } catch (_) {
      return PersistenceService._(null); // run without saving rather than crash
    }
  }

  // ---------- load ----------

  AppData load() {
    final prefs = _prefs;
    if (prefs == null) return AppData.empty;

    String? raw;
    try {
      raw = prefs.getString(storageKey);
    } catch (_) {
      return AppData.empty;
    }
    if (raw == null || raw.trim().isEmpty) return AppData.empty;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) throw const FormatException('Root must be an object');
      final root = Map<String, dynamic>.from(decoded);

      PartnerConfig config = const PartnerConfig();
      final cfg = root['partnerConfig'];
      if (cfg is Map) {
        try {
          config = PartnerConfig.fromJson(Map<String, dynamic>.from(cfg));
        } catch (_) {
          config = const PartnerConfig(); // bad config falls back to defaults
        }
      }

      return AppData(
        batches: _readList(root['batches'], StockBatch.fromJson),
        sales: _readList(root['sales'], Sale.fromJson),
        standaloneExpenses:
            _readList(root['standaloneExpenses'], BusinessExpense.fromJson),
        partnerConfig: config,
        partnerLedger:
            _readList(root['partnerLedger'], PartnerLedgerEntry.fromJson),
      );
    } catch (_) {
      // Keep the unreadable text aside so it is not lost, then start empty.
      try {
        prefs.setString(corruptBackupKey, raw);
      } catch (_) {}
      return AppData.empty;
    }
  }

  /// A missing list is empty; a list of the wrong type is a corrupted file;
  /// a single bad record is skipped.
  List<T> _readList<T>(dynamic value, T Function(Map<String, dynamic>) parse) {
    if (value == null) return <T>[];
    if (value is! List) throw const FormatException('Expected a list');
    final out = <T>[];
    for (final item in value) {
      if (item is! Map) continue;
      try {
        out.add(parse(Map<String, dynamic>.from(item)));
      } catch (_) {
        continue;
      }
    }
    return out;
  }

  // ---------- save ----------

  void attach({
    required InventoryProvider inventory,
    required SalesProvider sales,
    required PartnershipProvider partnership,
  }) {
    detach();
    _inventory = inventory;
    _sales = sales;
    _partnership = partnership;
    inventory.addListener(_scheduleSave);
    sales.addListener(_scheduleSave);
    partnership.addListener(_scheduleSave);
  }

  void detach() {
    _debounce?.cancel();
    _inventory?.removeListener(_scheduleSave);
    _sales?.removeListener(_scheduleSave);
    _partnership?.removeListener(_scheduleSave);
    _inventory = null;
    _sales = null;
    _partnership = null;
  }

  void _scheduleSave() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), saveNow);
  }

  /// Writes the current state immediately. Safe to call at any time.
  Future<void> saveNow() async {
    _debounce?.cancel();
    final prefs = _prefs;
    final inv = _inventory;
    final sales = _sales;
    final partnership = _partnership;
    if (prefs == null || inv == null || sales == null || partnership == null) {
      return;
    }
    try {
      final doc = <String, dynamic>{
        'version': 1,
        'savedAt': DateTime.now().toIso8601String(),
        'batches': inv.toJsonList(),
        'sales': sales.salesToJson(),
        'standaloneExpenses': sales.expensesToJson(),
        'partnerConfig': partnership.config.toJson(),
        'partnerLedger': partnership.ledgerToJson(),
      };
      await prefs.setString(storageKey, jsonEncode(doc));
    } catch (_) {
      // Storage full or unavailable: keep running, try again on next change.
    }
  }

  /// Removes everything saved on the device (used by Reset).
  Future<void> clear() async {
    _debounce?.cancel();
    final prefs = _prefs;
    if (prefs == null) return;
    try {
      await prefs.remove(storageKey);
      await prefs.remove(corruptBackupKey);
    } catch (_) {}
  }
}
