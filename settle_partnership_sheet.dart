import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/partner_ledger_entry.dart';
import '../providers/partnership_provider.dart';
import '../utils/app_theme.dart';
import '../utils/currency.dart';
import '../utils/validators.dart';

Future<void> showSettlePartnershipSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const SettlePartnershipSheet(),
  );
}

class SettlePartnershipSheet extends StatefulWidget {
  const SettlePartnershipSheet({super.key});

  @override
  State<SettlePartnershipSheet> createState() => _SettlePartnershipSheetState();
}

class _SettlePartnershipSheetState extends State<SettlePartnershipSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _note = TextEditingController();

  PartnerKey _partner = PartnerKey.partner1;
  LedgerEntryType _type = LedgerEntryType.withdrawal;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _amount.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final error = context.read<PartnershipProvider>().addEntry(
          partnerKey: _partner,
          type: _type,
          amount: int.parse(_amount.text.trim()),
          note: _note.text,
        );

    if (error != null) {
      setState(() => _submitError = error);
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text('${_type.label} recorded')));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PartnershipProvider>();
    final amount = int.tryParse(_amount.text.trim());
    final after = (amount != null && amount > 0)
        ? p.balanceAfter(_partner, _type, amount)
        : null;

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
                'Settle partnership',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Record a withdrawal, capital added or a settlement.',
                style: TextStyle(color: AppColors.textMuted),
              ),
              const SizedBox(height: 16),
              const _FieldLabel('Partner'),
              Wrap(
                spacing: 8,
                children: [
                  for (final k in PartnerKey.values)
                    ChoiceChip(
                      label: Text(p.nameOf(k)),
                      selected: _partner == k,
                      onSelected: (_) => setState(() => _partner = k),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              const _FieldLabel('Type'),
              Wrap(
                spacing: 8,
                children: [
                  for (final t in LedgerEntryType.values)
                    ChoiceChip(
                      label: Text(t.label),
                      selected: _type == t,
                      onSelected: (_) => setState(() => _type = t),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(_type.hint,
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textMuted)),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amount,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(labelText: 'Amount (PKR)'),
                validator: (v) => Validators.positiveInt(v, 'Amount',
                    max: Validators.maxLedgerAmount),
              ),
              if (after != null) ...[
                const SizedBox(height: 8),
                Text(
                  after < 0
                      ? '${p.nameOf(_partner)} net balance after: ${formatPkr(after)} (Receivable / Overdrawn)'
                      : '${p.nameOf(_partner)} net balance after: ${formatPkr(after)}',
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.balance(after)),
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _note,
                maxLength: 100,
                decoration:
                    const InputDecoration(labelText: 'Note (optional)'),
              ),
              if (_submitError != null) ...[
                const SizedBox(height: 4),
                Text(_submitError!,
                    style: const TextStyle(color: AppColors.danger)),
              ],
              const SizedBox(height: 12),
              FilledButton(onPressed: _save, child: const Text('Save entry')),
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
