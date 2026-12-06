import 'package:flutter/foundation.dart';

import '../models/stock_batch.dart';
import '../utils/validators.dart';

class InventoryProvider extends ChangeNotifier {
  InventoryProvider({List<StockBatch>? seed}) : _batches = [...?seed] {
    _sortNewestFirst();
  }

  final List<StockBatch> _batches;
  int _idCounter = 0;

  /// All batches, newest first.
  List<StockBatch> get batches => List.unmodifiable(_batches);

  List<StockBatch> get inStockBatches =>
      _batches.where((b) => b.status == BatchStatus.inStock).toList();

  List<StockBatch> get pendingBatches =>
      _batches.where((b) => b.isPending).toList();

  /// Ready stock only: sum(availableQty * costPerPair) where status == In Stock.
  int get stockValue =>
      inStockBatches.fold(0, (sum, b) => sum + b.availableValue);

  /// Unfinished orders, kept out of [stockValue].
  int get pendingStockValue =>
      pendingBatches.fold(0, (sum, b) => sum + b.availableValue);

  int get pendingCount => pendingBatches.length;

  StockBatch? latestOf(SourceType type) {
    for (final b in _batches) {
      if (b.sourceType == type) return b;
    }
    return null;
  }

  /// Adds a batch. Returns an error message, or null on success.
  /// Re-validates everything so bad numbers can never reach the totals,
  /// even if a caller skips the form validation.
  String? addBatch({
    required String shoeName,
    String? sku,
    required SourceType sourceType,
    required String partyName,
    required int quantity,
    required int costPerPair,
    int advancePaid = 0,
    required BatchStatus status,
    String notes = '',
  }) {
    final name = shoeName.trim();
    final party = partyName.trim();
    if (name.isEmpty) return 'Shoe name is required';
    if (party.isEmpty) return '${sourceType.partyLabel} name is required';
    if (quantity <= 0 || quantity > Validators.maxQty) {
      return 'Quantity must be between 1 and ${Validators.maxQty}';
    }
    if (costPerPair <= 0 || costPerPair > Validators.maxPrice) {
      return 'Cost per pair must be more than 0';
    }
    if (advancePaid < 0) return 'Advance cannot be negative';
    if (advancePaid > quantity * costPerPair) {
      return 'Advance cannot be more than the batch total';
    }

    final cleanSku = (sku ?? '').trim().toUpperCase();
    _batches.add(StockBatch(
      id: _newId(),
      createdAt: DateTime.now(),
      shoeName: name,
      sku: cleanSku.isEmpty ? _generateSku(name) : cleanSku,
      sourceType: sourceType,
      partyName: party,
      initialQty: quantity,
      availableQty: quantity,
      costPerPair: costPerPair,
      status: status,
      advancePaid: advancePaid,
      notes: notes.trim(),
    ));
    _sortNewestFirst();
    notifyListeners();
    return null;
  }

  /// In Production / Order Confirmed -> In Stock. Returns false if the batch
  /// is missing or already In Stock.
  bool markInStock(String id) {
    final i = _batches.indexWhere((b) => b.id == id);
    if (i < 0 || !_batches[i].isPending) return false;
    _batches[i] = _batches[i].copyWith(status: BatchStatus.inStock);
    notifyListeners();
    return true;
  }

  StockBatch? batchById(String? id) {
    if (id == null) return null;
    for (final b in _batches) {
      if (b.id == id) return b;
    }
    return null;
  }

  /// Batches that can be sold: In Stock with at least one pair left.
  List<StockBatch> get sellableBatches => _batches
      .where((b) => b.status == BatchStatus.inStock && b.availableQty > 0)
      .toList();

  /// Removes [qty] pairs from a batch. Returns an error message, or null on
  /// success. Never lets availableQty go below 0.
  String? deductStock(String id, int qty) {
    final i = _batches.indexWhere((b) => b.id == id);
    if (i < 0) return 'Batch not found';
    final b = _batches[i];
    if (b.status != BatchStatus.inStock) return 'This batch is not In Stock';
    if (qty <= 0) return 'Quantity must be more than 0';
    if (qty > b.availableQty) {
      return 'Only ${b.availableQty} pairs available in this batch';
    }
    _batches[i] = b.copyWith(availableQty: b.availableQty - qty);
    notifyListeners();
    return null;
  }

  /// Replaces every batch (loading saved data, sample data or a reset).
  void replaceAll(List<StockBatch> batches) {
    _batches
      ..clear()
      ..addAll(batches);
    _sortNewestFirst();
    notifyListeners();
  }

  void clear() => replaceAll(const []);

  List<Map<String, dynamic>> toJsonList() =>
      _batches.map((b) => b.toJson()).toList();

  String _newId() {
    String id;
    do {
      id = 'B${DateTime.now().microsecondsSinceEpoch}-${_idCounter++}';
    } while (_batches.any((b) => b.id == id));
    return id;
  }

  String _generateSku(String name) {
    final letters = name.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    final prefix = letters.padRight(3, 'X').substring(0, 3);
    var n = _batches.length + 1;
    String sku;
    do {
      sku = '$prefix-${n.toString().padLeft(4, '0')}';
      n++;
    } while (_batches.any((b) => b.sku == sku));
    return sku;
  }

  void _sortNewestFirst() =>
      _batches.sort((a, b) => b.createdAt.compareTo(a.createdAt));
}
