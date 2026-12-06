import 'package:flutter/material.dart';

import '../models/business_expense.dart';
import '../utils/app_theme.dart';
import '../utils/currency.dart';
import '../utils/date_format.dart';

class ExpenseCard extends StatelessWidget {
  final BusinessExpense expense;
  const ExpenseCard({super.key, required this.expense});

  @override
  Widget build(BuildContext context) {
    final e = expense;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.amberTint,
              child: Icon(Icons.receipt_outlined,
                  size: 18, color: AppColors.amber),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.category.label,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary)),
                  if (e.note.isNotEmpty)
                    Text(e.note,
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.textMuted)),
                  Text(formatDate(e.date),
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textMuted)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '- ${formatPkr(e.amount)}',
              style: const TextStyle(
                  fontWeight: FontWeight.w800, color: AppColors.amber),
            ),
          ],
        ),
      ),
    );
  }
}
