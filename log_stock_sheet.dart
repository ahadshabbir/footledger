import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/stock_batch.dart';
import '../providers/inventory_provider.dart';
import '../utils/app_theme.dart';
import '../utils/currency.dart';
import '../utils/validators.dart';

Future<void> showLogStockSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const LogStockSheet(),
  );
}

class LogStockSheet extends StatefulWidget {
  const LogStockSheet({super.key});

  @override
  State<LogStockSheet> createState() => _LogStockSheetState();
}

class _LogStockSheetState extends State<LogStockSheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _sku = TextEditingController();
  final _party = TextEditingController();
  final _qty = TextEditingController();
  final _cost = TextEditingController();
  final _advance = TextEditingController();
  final _notes = TextEditingController();

  SourceType _type = SourceType.wholesale;
  BatchStatus _status = BatchStatus.inStock;
  String? _submitError;

  static BatchStatus _defaultStatus(SourceType t) => switch (t) {
        SourceType.wholesale => BatchStatus.inStock,
        SourceType.custom => BatchStatus.inProduction,
        SourceType.special => BatchStatus.orderConfirmed,
      };

  @override
  void initState() {
    super.initState();
    _qty.addListener(_refresh);
    _cost.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    for (final c in [_name, _sku, _party, _qty, _cost, _advance, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  int? get _batchTotal {
    final q = int.tryParse(_qty.text.trim());
    final c = int.tryParse(_cost.text.trim());
    if (q == null || c == null || q <= 0 || c <= 0) return null;
    return q * c;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final error = context.read<InventoryProvider>().addBatch(
          shoeName: _name.text,
          sku: _sku.text,
          sourceType: _type,
          partyName: _party.text,
          quantity: int.parse(_qty.text.trim()),
          costPerPair: int.parse(_cost.text.trim()),
          advancePaid: int.tryParse(_advance.text.trim()) ?? 0,
          status: _status,
          notes: _notes.text,
        );

    if (error != null) {
      setState(() => _submitError = error);
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      SnackBar(content: Text('Logged ${_name.text.trim()}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = _batchTotal;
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Log new stock',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Add pairs received from a supplier, karigar or special order.',
                style: TextStyle(color: AppColors.textMuted),
              ),
              const SizedBox(height: 16),
              const _FieldLabel('Source'),
              Wrap(
                spacing: 8,
                children: [
                  for (final t in SourceType.values)
                    ChoiceChip(
                      label: Text(t.label),
                      selected: _type == t,
                      onSelected: (_) => setState(() {
                        _type = t;
                        _status = _defaultStatus(t);
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Shoe name'),
                validator: (v) => Validators.requiredText(v, 'Shoe name'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _sku,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'SKU (optional)',
                  helperText: 'Leave blank to generate one',
                ),
                validator: (v) {
                  if ((v ?? '').trim().length > 30) return 'SKU is too long';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _party,
                textCapitalization: TextCapitalization.words,
                decoration:
                    InputDecoration(labelText: '${_type.partyLabel} name'),
                validator: (v) =>
                    Validators.requiredText(v, '${_type.partyLabel} name'),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _qty,
                      keyboardType: TextInputType.number,
                      inputFormatters: digits,
                      decoration:
                          const InputDecoration(labelText: 'Quantity (pairs)'),
                      validator: (v) => Validators.positiveInt(
                          v, 'Quantity',
                          max: Validators.maxQty),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _cost,
                      keyboardType: TextInputType.number,
                      inputFormatters: digits,
                      decoration: const InputDecoration(
                          labelText: 'Cost per pair (PKR)'),
                      validator: (v) => Validators.positiveInt(
                          v, 'Cost per pair',
                          max: Validators.maxPrice),
                    ),
                  ),
                ],
              ),
              if (total != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Batch total: ${formatPkr(total)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, color: AppColors.navy),
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _advance,
                keyboardType: TextInputType.number,
                inputFormatters: digits,
                decoration: const InputDecoration(
                    labelText: 'Advance paid (PKR, optional)'),
                validator: (v) {
                  final base = Validators.optionalAmount(v, 'Advance',
                      max: Validators.maxQty * Validators.maxPrice);
                  if (base != null) return base;
                  final adv = int.tryParse((v ?? '').trim()) ?? 0;
                  final t = _batchTotal;
                  if (t != null && adv > t) {
                    return 'Advance cannot be more than ${formatPkr(t)}';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              const _FieldLabel('Status'),
              Wrap(
                spacing: 8,
                children: [
                  for (final s in BatchStatus.values)
                    ChoiceChip(
                      label: Text(s.label),
                      selected: _status == s,
                      onSelected: (_) => setState(() => _status = s),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notes,
                maxLines: 2,
                maxLength: 200,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Notes (optional)'),
              ),
              if (_submitError != null) ...[
                const SizedBox(height: 4),
                Text(_submitError!,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.error)),
              ],
              const SizedBox(height: 12),
              FilledButton(onPressed: _save, child: const Text('Save stock')),
            ],
          ),
        ),
      ),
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
