import '../utils/json_utils.dart';

/// Partner names and profit split. Defaults: You 60% / Partner 40%.
class PartnerConfig {
  final String partner1Name;
  final String partner2Name;
  final double partner1Split;
  final double partner2Split;

  const PartnerConfig({
    this.partner1Name = 'You',
    this.partner2Name = 'Partner',
    this.partner1Split = 60.0,
    this.partner2Split = 40.0,
  });

  Map<String, dynamic> toJson() => {
        'partner1Name': partner1Name,
        'partner2Name': partner2Name,
        'partner1Split': partner1Split,
        'partner2Split': partner2Split,
      };

  /// Throws FormatException unless names are present and the split adds to 100.
  factory PartnerConfig.fromJson(Map<String, dynamic> j) {
    final n1 = jsonString(j, 'partner1Name').trim();
    final n2 = jsonString(j, 'partner2Name').trim();
    final s1 = jsonDouble(j, 'partner1Split');
    final s2 = jsonDouble(j, 'partner2Split');
    if (n1.length > 30 || n2.length > 30) {
      throw const FormatException('Partner name too long');
    }
    if (s1 < 0 || s2 < 0 || ((s1 + s2) - 100).abs() > 0.001) {
      throw const FormatException('Split must add up to 100');
    }
    return PartnerConfig(
      partner1Name: n1,
      partner2Name: n2,
      partner1Split: s1,
      partner2Split: s2,
    );
  }
}
