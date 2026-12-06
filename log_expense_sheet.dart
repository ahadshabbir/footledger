import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/business_expense.dart';
import '../providers/sales_provider.dart';
import '../utils/app_theme.dart';
import '../utils/validators.dart';

Future<void> showLogExpenseSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const LogExpenseSheet(),
  );
}

class LogExpenseSheet extends StatefulWidget {
  const LogExpenseSheet({super.key});

  @override
  State<LogExpenseSheet> createState() => _LogExpenseSheetState();
}

class _LogExpenseSheetState extends State<LogExpenseSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  ExpenseCategory _category = ExpenseCategory.polish;
  String? _submitError;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final error = context.read<SalesProvider>().addExpense(
          category: _category,
          amount: int.parse(_amount.text.trim()),
          note: _note.text,
        );

    if (error != null) {
      setState(() => _submitError = error);
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(const SnackBar(content: Text('Expense logged')));
  }

  @override
  Widget build(BuildContext context) {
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
                'Log business expense',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'General costs that reduce your Net Profit.',
                style: TextStyle(color: AppColors.textMuted),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: [
                  for (final c in ExpenseCategory.values)
                    ChoiceChip(
                      label: Text(c.label),
                      selected: _category == c,
                      onSelected: (_) => setState(() => _category = c),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amount,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(labelText: 'Amount (PKR)'),
                validator: (v) =>
                    Validators.positiveInt(v, 'Amount', max: Validators.maxPrice),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _note,
                maxLength: 100,
                decoration: InputDecoration(
                  labelText: _category == ExpenseCategory.other
                      ? 'Note'
                      : 'Note (optional)',
                ),
                validator: (v) {
                  if (_category == ExpenseCategory.other &&
                      (v ?? '').trim().isEmpty) {
                    return 'Add a note for this expense';
                  }
                  return null;
                },
              ),
              if (_submitError != null) ...[
                const SizedBox(height: 4),
                Text(_submitError!,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.error)),
              ],
              const SizedBox(height: 12),
              FilledButton(onPressed: _save, child: const Text('Save expense')),
            ],
          ),
        ),
      ),
    );
  }
}
