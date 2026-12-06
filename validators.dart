class Validators {
  static const int maxQty = 100000;
  static const int maxPrice = 10000000;
  static const int maxLedgerAmount = 1000000000;

  static String? requiredText(String? v, String label, {int max = 60}) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return '$label is required';
    if (t.length > max) return '$label is too long (max $max characters)';
    return null;
  }

  /// Whole number >= 1 and <= [max].
  static String? positiveInt(String? v, String label, {required int max}) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return '$label is required';
    final n = int.tryParse(t);
    if (n == null) return 'Enter a valid whole number';
    if (n <= 0) return '$label must be more than 0';
    if (n > max) return '$label is too large (max $max)';
    return null;
  }

  /// Empty is allowed (treated as 0). Otherwise a whole number 0..[max].
  static String? optionalAmount(String? v, String label, {required int max}) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return null;
    final n = int.tryParse(t);
    if (n == null) return 'Enter a valid whole number';
    if (n < 0) return '$label cannot be negative';
    if (n > max) return '$label is too large';
    return null;
  }
}
