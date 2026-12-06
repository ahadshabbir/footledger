import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

/// Horizontally scrolling single-select row of FilterChip pills.
class FilterPillBar<T> extends StatelessWidget {
  final List<(T, String)> items;
  final T selected;
  final ValueChanged<T> onChanged;

  const FilterPillBar({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (value, label) in items)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(label),
                selected: value == selected,
                showCheckmark: false,
                onSelected: (_) => onChanged(value),
                backgroundColor: Colors.white,
                selectedColor: AppColors.navy,
                shape: const StadiumBorder(),
                side: BorderSide(
                  color: value == selected ? AppColors.navy : AppColors.border,
                ),
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: value == selected
                      ? Colors.white
                      : AppColors.textPrimary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
