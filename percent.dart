/// 60.0 -> "60", 33.333 -> "33.33", 12.5 -> "12.5"
String formatPercent(double v) {
  final r = (v * 100).round() / 100;
  return r == r.roundToDouble() ? r.toInt().toString() : r.toString();
}
