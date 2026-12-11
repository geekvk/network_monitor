import 'package:flutter/material.dart';
import 'package:dio_traffic/core/theme/dimension.dart';
import 'package:dio_traffic/core/theme/token.dart';
import 'package:dio_traffic/core/theme/typography.dart';

import 'nm_captured_call.dart';

class NmFilterChips extends StatelessWidget {
  const NmFilterChips({
    super.key,
    required this.selected,
    required this.counts,
    required this.onSelected,
  });

  final NmFilterCategory selected;
  final Map<NmFilterCategory, int> counts;
  final ValueChanged<NmFilterCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    final nm = context.nm;

    return SizedBox(
      height: NmSizes.chipHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: NmSpacing.screenH,
        itemCount: NmFilterCategory.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: NmSpacing.s8),
        itemBuilder: (context, index) {
          final category = NmFilterCategory.values[index];
          final isSelected = category == selected;
          final count = counts[category] ?? 0;
          final countColor = isSelected ? Theme.of(context).colorScheme.primary : nm.textMuted;

          return ChoiceChip(
            selected: isSelected,
            onSelected: (_) => onSelected(category),
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // The chip theme's state-based labelStyle drops the font family,
                // so set the package font here (colour still comes from the theme).
                Text(
                  category.label,
                  style: const TextStyle(fontFamily: NmFonts.sans, package: NmFonts.package),
                ),
                const SizedBox(width: NmSpacing.s4),
                Text(
                  '$count',
                  style: nm.mono.meta.copyWith(color: countColor),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}