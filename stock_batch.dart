import '../utils/json_utils.dart';

enum SourceType { wholesale, custom, special }

extension SourceTypeX on SourceType {
  String get label => switch (this) {
        SourceType.wholesale => 'Wholesale / Market',
        SourceType.custom => 'Custom / Artisan',
        SourceType.special => 'Special Order',
      };

  /// What to call the other party for this source.
  String get partyLabel => switch (this) {
        SourceType.wholesale => 'Supplier',
        SourceType.custom => 'Karigar',
        SourceType.special => 'Customer',
      };
}

enum BatchStatus { inProduction, orderConfirmed, inStock }

extension BatchStatusX on BatchStatus {
  String get label => switch (this) {
        BatchStatus.inProduction => 'In Production',
        BatchStatus.orderConfirmed => 'Order Confirmed',
        BatchStatus.inStock => 'In Stock',
      };

  bool get isPending => this != BatchStatus.inStock;
}

/// One batch of shoes, identified by a unique [id].
/// All money values are whole PKR; quantities are whole pairs.
class StockBatch {
  final String id;
  final DateTime createdAt;
  final String shoeName;
  final String sku;
  final SourceType sourceType;
  final String partyName; // supplier / karigar / customer
  final int initialQty;
  final int availableQty;
  final int costPerPair;
  final BatchStatus status;
  final int advancePaid;
  final String notes;

  StockBatch({
    required this.id,
    required this.createdAt,
    required this.shoeName,
    required this.sku,
    required this.sourceType,
    required this.partyName,
    required this.initialQty,
    required this.availableQty,
    required this.costPerPair,
    required this.status,
    this.advancePaid = 0,
    this.notes = '',
  })  : assert(initialQty > 0, 'initialQty must be positive'),
        assert(availableQty >= 0 && availableQty <= initialQty,
            'availableQty must be between 0 and initialQty'),
        assert(costPerPair > 0, 'costPerPair must be positive'),
        assert(advancePaid >= 0 && advancePaid <= initialQty * costPerPair,
            'advancePaid must be between 0 and the batch total');

  /// Total cost of the whole batch as ordered.
  int get totalCost => initialQty * costPerPair;

  /// Value of the pairs still available in this batch.
  int get availableValue => availableQty * costPerPair;

  /// What is still owed on the batch after the advance.
  int get balanceDue => totalCost - advancePaid;

  bool get isPending => status.isPending;

  StockBatch copyWith({BatchStatus? status, int? availableQty}) => StockBatch(
        id: id,
        createdAt: createdAt,
        shoeName: shoeName,
        sku: sku,
        sourceType: sourceType,
        partyName: partyName,
        initialQty: initialQty,
        availableQty: availableQty ?? this.availableQty,
        costPerPair: costPerPair,
        status: status ?? this.status,
        advancePaid: advancePaid,
        notes: notes,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'shoeName': shoeName,
        'sku': sku,
        'sourceType': sourceType.name,
        'partyName': partyName,
        'initialQty': initialQty,
        'availableQty': availableQty,
        'costPerPair': costPerPair,
        'status': status.name,
        'advancePaid': advancePaid,
        'notes': notes,
      };

  /// Validates explicitly (asserts are off in release builds).
  factory StockBatch.fromJson(Map<String, dynamic> j) {
    final initialQty = jsonInt(j, 'initialQty');
    final availableQty = jsonInt(j, 'availableQty');
    final costPerPair = jsonInt(j, 'costPerPair');
    final advancePaid = jsonInt(j, 'advancePaid', fallback: 0);
    if (initialQty <= 0) throw const FormatException('initialQty must be > 0');
    if (availableQty < 0 || availableQty > initialQty) {
      throw const FormatException('availableQty out of range');
    }
    if (costPerPair <= 0) throw const FormatException('costPerPair must be > 0');
    if (advancePaid < 0 || advancePaid > initialQty * costPerPair) {
      throw const FormatException('advancePaid out of range');
    }
    return StockBatch(
      id: jsonString(j, 'id'),
      createdAt: jsonDate(j, 'createdAt'),
      shoeName: jsonString(j, 'shoeName'),
      sku: jsonString(j, 'sku'),
      sourceType: jsonEnum(SourceType.values, j, 'sourceType'),
      partyName: jsonString(j, 'partyName'),
      initialQty: initialQty,
      availableQty: availableQty,
      costPerPair: costPerPair,
      status: jsonEnum(BatchStatus.values, j, 'status'),
      advancePaid: advancePaid,
      notes: jsonString(j, 'notes', allowEmpty: true),
    );
  }
}
