/// Formats a whole-rupee amount using South Asian digit grouping.
/// 845000 -> "PKR 8,45,000", 12300 -> "PKR 12,300".
String formatPkr(num value) {
  final negative = value < 0;
  var digits = value.abs().round().toString();

  if (digits.length > 3) {
    final lastThree = digits.substring(digits.length - 3);
    var rest = digits.substring(0, digits.length - 3);
    final groups = <String>[];
    while (rest.length > 2) {
      groups.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) groups.insert(0, rest);
    digits = '${groups.join(',')},$lastThree';
  }

  return '${negative ? '-' : ''}PKR $digits';
}
