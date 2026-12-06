import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/sale.dart';
import '../providers/inventory_provider.dart';
import '../providers/sales_provider.dart';
import '../utils/app_theme.dart';
import '../utils/currency.dart';
import '../utils/validators.dart';

Future<void> showRecordSaleSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const RecordSaleSheet(),
  );
}

class RecordSaleSheet extends StatefulWidget {
  const RecordSaleSheet({super.key});

  @override
  State<RecordSaleSheet> createState() => _RecordSaleSheetState();
}

class _RecordSaleSheetState extends State<RecordSaleSheet> {
  final _formKey = GlobalKey<FormState>();
  final _qtyKey = GlobalKey<FormFieldState<String>>();
  final _qty = TextEditingController();
  final _price = TextEditingController();
  final _customer = TextEditingController();
  final _extra = TextEditingController();
  final _extraNote = TextEditingController();

  String? _batchId;
  PaymentMode _mode = PaymentMode.cash;
  PaymentStatus _status = PaymentStatus.paid;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    for (final c in [_qty, _price, _extra]) {
      c.addListener(_refresh);
    }
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    for (final c in [_qty, _price, _customer, _extra, _extraNote]) {
      c.dispose();
    }
    super.dispose();
  }

  int? _int(TextEditingController c) => int.tryParse(c.text.trim());

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final error = context.read<SalesProvider>().recordSale(
          inventory: context.read<InventoryProvider>(),
          batchId: _batchId!,
          qtySold: int.parse(_qty.text.trim()),
          sellingPricePerPair: int.parse(_price.text.trim()),
          extraExpense: _int(_extra) ?? 0,
          expenseNote: _extraNote.text,
          paymentMode: _mode,
          paymentStatus: _status,
          customerName: _customer.text,
        );

    if (error != null) {
      setState(() => _submitError = error);
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(const SnackBar(content: Text('Sale recorded')));
  }

  @override
  Widget build(BuildContext context) {
    final inventory = context.watch<InventoryProvider>();
    final batches = inventory.sellableBatches;
    final selected = inventory.batchById(_batchId);
    // Drop a selection that is no longer sellable.
    final batchValue = batches.any((b) => b.id == _batchId) ? _batchId : null;

    final qty = _int(_qty);
    final price = _int(_price);
    final extra = _int(_extra) ?? 0;
    final canPreview = selected != null &&
        qty != null &&
        qty > 0 &&
        qty <= selected.availableQty &&
        price != null &&
        price > 0;
    final digits = [FilteringTextInputFormatter.digitsOnly];

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Record sale',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Pairs are taken from a batch that is In Stock.',
                style: TextStyle(color: AppColors.textMuted),
              ),
              const SizedBox(height: 16),
              if (batches.isEmpty) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    'No batches with pairs in stock. Log stock or mark a batch as In Stock first.',
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Close'),
                ),
              ] else ...[
                DropdownButtonFormField<String>(
                  value: batchValue,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Batch'),
                  items: [
                    for (final b in batches)
                      DropdownMenuItem(
                        value: b.id,
                        child: Text(
                          '${b.shoeName} (${b.sku}) - ${b.availableQty} left',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (id) {
                    setState(() {
                      _batchId = id;
                      _submitError = null;
                    });
                    if (_qty.text.isNotEmpty) _qtyKey.currentState?.validate();
                  },
                  validator: (v) => v == null ? 'Choose a batch' : null,
                ),
                if (selected != null && batchValue != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Available: ${selected.availableQty} pairs. Cost: ${formatPkr(selected.costPerPair)} per pair.',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textMuted),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        key: _qtyKey,
                        controller: _qty,
                        keyboardType: TextInputType.number,
                        inputFormatters: digits,
                        decoration: const InputDecoration(
                            labelText: 'Quantity (pairs)'),
                        validator: (v) {
                          final base = Validators.positiveInt(v, 'Quantity',
                              max: Validators.maxQty);
                          if (base != null) return base;
                          final batch = context
                              .read<InventoryProvider>()
                              .batchById(_batchId);
                          if (batch == null) return null;
                          final q = int.parse(v!.trim());
                          if (q > batch.availableQty) {
                            return 'Only ${batch.availableQty} pairs available in this batch';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _price,
                        keyboardType: TextInputType.number,
                        inputFormatters: digits,
                        decoration: const InputDecoration(
                            labelText: 'Price per pair (PKR)'),
                        validator: (v) => Validators.positiveInt(
                            v, 'Selling price',
                            max: Validators.maxPrice),
                      ),
                    ),
                  ],
                ),
                if (canPreview) ...[
                  const SizedBox(height: 8),
                  _Preview(
                    revenue: qty * price,
                    cogs: qty * selected.costPerPair,
                    extra: extra,
                  ),
                  if (price < selected.costPerPair)
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Text(
                        'Selling below cost.',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.amber),
                      ),
                    ),
                ],
                const SizedBox(height: 12),
                TextFormField(
                  controller: _customer,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: _status == PaymentStatus.pending
                        ? 'Customer name'
                        : 'Customer name (optional)',
                  ),
                  validator: (v) {
                    final t = (v ?? '').trim();
                    if (_status == PaymentStatus.pending && t.isEmpty) {
                      return 'Customer name is required for pending payments';
                    }
                    if (t.length > 60) return 'Name is too long';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                const _FieldLabel('Payment mode'),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final m in PaymentMode.values)
                      ChoiceChip(
                        label: Text(m.label),
                        selected: _mode == m,
                        onSelected: (_) => setState(() {
                          if (m == PaymentMode.udhar) {
                            _status = PaymentStatus.pending;
                          } else if (_mode == PaymentMode.udhar) {
                            _status = PaymentStatus.paid;
                          }
                          _mode = m;
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                const _FieldLabel('Payment status'),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final s in PaymentStatus.values)
                      ChoiceChip(
                        label: Text(s.label),
                        selected: _status == s,
                        // Credit sales stay pending until marked paid.
                        onSelected: _mode == PaymentMode.udhar
                            ? null
                            : (_) => setState(() => _status = s),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _extra,
                  keyboardType: TextInputType.number,
                  inputFormatters: digits,
                  decoration: const InputDecoration(
                    labelText: 'Extra expense on this sale (PKR, optional)',
                    helperText: 'Delivery, packing, commission',
                  ),
                  validator: (v) => Validators.optionalAmount(
                      v, 'Extra expense',
                      max: Validators.maxPrice),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _extraNote,
                  maxLength: 100,
                  decoration: const InputDecoration(
                      labelText: 'Expense note (optional)'),
                ),
                if (_submitError != null) ...[
                  const SizedBox(height: 4),
                  Text(_submitError!,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error)),
                ],
                const SizedBox(height: 12),
                FilledButton(
                    onPressed: _save, child: const Text('Save sale')),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  final int revenue;
  final int cogs;
  final int extra;
  const _Preview(
      {required this.revenue, required this.cogs, required this.extra});

  @override
  Widget build(BuildContext context) {
    final profit = revenue - cogs - extra;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.scaffold,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Wrap(
        spacing: 24,
        runSpacing: 8,
        children: [
          _Item('Revenue', formatPkr(revenue), AppColors.textPrimary),
          _Item('Cost', formatPkr(cogs), AppColors.textPrimary),
          _Item(
            'Profit',
            formatPkr(profit),
            profit >= 0 ? AppColors.emerald : Theme.of(context).colorScheme.error,
          ),
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _Item(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
        Text(value,
            style: TextStyle(fontWeight: FontWeight.w800, color: color)),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text,
          style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted)),
    );
  }
}
