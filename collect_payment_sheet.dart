import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/sale.dart';
import '../providers/sales_provider.dart';
import '../utils/app_theme.dart';
import '../utils/currency.dart';

/// Payment modes that can settle a pending sale (Udhar is not one of them).
const _collectModes = [
  PaymentMode.cash,
  PaymentMode.mobileWallet,
  PaymentMode.bankTransfer,
];

Future<void> showCollectPaymentSheet(BuildContext context, Sale sale) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => CollectPaymentSheet(sale: sale),
  );
}

class CollectPaymentSheet extends StatefulWidget {
  final Sale sale;
  const CollectPaymentSheet({super.key, required this.sale});

  @override
  State<CollectPaymentSheet> createState() => _CollectPaymentSheetState();
}

class _CollectPaymentSheetState extends State<CollectPaymentSheet> {
  late PaymentMode _mode;
  String? _error;

  @override
  void initState() {
    super.initState();
    _mode = _collectModes.contains(widget.sale.paymentMode)
        ? widget.sale.paymentMode
        : PaymentMode.cash;
  }

  IconData _icon(PaymentMode m) => switch (m) {
        PaymentMode.cash => Icons.payments_outlined,
        PaymentMode.mobileWallet => Icons.phone_android,
        PaymentMode.bankTransfer => Icons.account_balance_outlined,
        PaymentMode.udhar => Icons.schedule,
      };

  void _confirm() {
    final error =
        context.read<SalesProvider>().collectPayment(widget.sale.id, _mode);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      SnackBar(content: Text('Payment collected via ${_mode.label}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.sale;
    final who = s.customerName.isEmpty ? s.shoeName : s.customerName;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Collect payment',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$who: ${formatPkr(s.revenue)}',
            style: const TextStyle(
                fontWeight: FontWeight.w700, color: AppColors.amber),
          ),
          const SizedBox(height: 14),
          for (final m in _collectModes)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _ModeTile(
                icon: _icon(m),
                label: m.label,
                selected: _mode == m,
                onTap: () => setState(() => _mode = m),
              ),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(_error!,
                  style: const TextStyle(color: AppColors.danger)),
            ),
          const SizedBox(height: 4),
          FilledButton(
            onPressed: _confirm,
            child: const Text('Mark as Paid'),
          ),
        ],
      ),
    );
  }
}

class _ModeTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModeTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.navyTint : AppColors.scaffold,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.navy : AppColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.navy),
              const SizedBox(width: 12),
              Expanded(
                child: Text(label,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary)),
              ),
              if (selected)
                const Icon(Icons.check_circle, color: AppColors.emerald),
            ],
          ),
        ),
      ),
    );
  }
}
