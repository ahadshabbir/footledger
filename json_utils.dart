/// Strict readers used when loading saved data. Anything unexpected throws a
/// FormatException so the caller can skip the bad record instead of crashing.

String jsonString(Map<String, dynamic> j, String key,
    {bool allowEmpty = false}) {
  final v = j[key];
  if (v == null) {
    if (allowEmpty) return '';
    throw FormatException('Missing "$key"');
  }
  if (v is! String) throw FormatException('"$key" must be text');
  if (!allowEmpty && v.trim().isEmpty) throw FormatException('"$key" is empty');
  return v;
}

int jsonInt(Map<String, dynamic> j, String key, {int? fallback}) {
  final v = j[key];
  if (v == null && fallback != null) return fallback;
  if (v is int) return v;
  if (v is double && v.isFinite && v == v.roundToDouble()) return v.toInt();
  throw FormatException('"$key" must be a whole number');
}

double jsonDouble(Map<String, dynamic> j, String key) {
  final v = j[key];
  if (v is num && v.toDouble().isFinite) return v.toDouble();
  throw FormatException('"$key" must be a number');
}

DateTime jsonDate(Map<String, dynamic> j, String key) =>
    DateTime.parse(jsonString(j, key));

T jsonEnum<T extends Enum>(List<T> values, Map<String, dynamic> j, String key) {
  final s = jsonString(j, key);
  for (final v in values) {
    if (v.name == s) return v;
  }
  throw FormatException('Unknown value for "$key"');
}
