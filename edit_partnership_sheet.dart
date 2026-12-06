import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/partnership_provider.dart';
import '../utils/app_theme.dart';
import '../utils/percent.dart';
import '../utils/validators.dart';

Future<void> showEditPartnershipSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const EditPartnershipSheet(),
  );
}

class EditPartnershipSheet extends StatefulWidget {
  const EditPartnershipSheet({super.key});

  @override
  State<EditPartnershipSheet> createState() => _EditPartnershipSheetState();
}

class _EditPartnershipSheetState extends State<EditPartnershipSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name1;
  late final TextEditingController _name2;
  late final TextEditingController _split1;
  late final TextEditingController _split2;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    final p = context.read<PartnershipProvider>();
    _name1 = TextEditingController(text: p.partner1Name);
    _name2 = TextEditingController(text: p.partner2Name);
    _split1 = TextEditingController(text: formatPercent(p.partner1Split));
    _split2 = TextEditingController(text: formatPercent(p.partner2Split));
    _split1.addListener(() => setState(() {}));
    _split2.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    for (final c in [_name1, _name2, _split1, _split2]) {
      c.dispose();
    }
    super.dispose();
  }

  double? _d(TextEditingController c) => double.tryParse(c.text.trim());

  String? _splitValidator(String? v, String label) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return '$label split is required';
    final n = double.tryParse(t);
    if (n == null) return 'Enter a valid percentage';
    if (n < 0 || n > 100) return 'Split must be between 0 and 100';
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final error = context.read<PartnershipProvider>().updateConfig(
          partner1Name: _name1.text,
          partner2Name: _name2.text,
          partner1Split: _d(_split1)!,
          partner2Split: _d(_split2)!,
        );

    if (error != null) {
      setState(() => _submitError = error);
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(const SnackBar(content: Text('Partnership updated')));
  }

  @override
  Widget build(BuildContext context) {
    final s1 = _d(_split1);
    final s2 = _d(_split2);
    final total = (s1 ?? 0) + (s2 ?? 0);
    final ok = s1 != null && s2 != null && (total - 100).abs() <= 0.001;
    final decimals = [
      FilteringTextInputFormatter.allow(RegExp(r'^\d{0,3}(\.\d{0,2})?$')),
    ];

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
                'Partners and split',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Profit is shared by this split. It must add up to 100%.',
                style: TextStyle(color: AppColors.textMuted),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _name1,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Partner 1 name'),
                validator: (v) =>
                    Validators.requiredText(v, 'Name', max: 30),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _split1,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: decimals,
                decoration:
                    const InputDecoration(labelText: 'Partner 1 split (%)'),
                onChanged: (v) {
                  final n = double.tryParse(v.trim());
                  if (n != null && n >= 0 && n <= 100) {
                    _split2.text = formatPercent(100 - n);
                  }
                },
                validator: (v) => _splitValidator(v, 'Partner 1'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _name2,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Partner 2 name'),
                validator: (v) =>
                    Validators.requiredText(v, 'Name', max: 30),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _split2,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: decimals,
                decoration:
                    const InputDecoration(labelText: 'Partner 2 split (%)'),
                validator: (v) {
                  final base = _splitValidator(v, 'Partner 2');
                  if (base != null) return base;
                  if (!ok) {
                    return 'Splits must add up to 100% (now ${formatPercent(total)}%)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              Text(
                'Total: ${formatPercent(total)}%',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: ok ? AppColors.emerald : AppColors.danger,
                ),
              ),
              if (_submitError != null) ...[
                const SizedBox(height: 4),
                Text(_submitError!,
                    style: const TextStyle(color: AppColors.danger)),
              ],
              const SizedBox(height: 12),
              FilledButton(onPressed: _save, child: const Text('Save changes')),
            ],
          ),
        ),
      ),
    );
  }
}
