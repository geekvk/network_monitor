import 'package:flutter/material.dart';
import 'package:network_monitor/core/theme/dimension.dart';
import 'package:network_monitor/core/theme/token.dart';

class NmStatsCard extends StatelessWidget {
  const NmStatsCard({
    super.key,
    required this.total,
    required this.success,
    required this.failed,
    required this.pending,
  });

  final int total;
  final int success;
  final int failed;
  final int pending;

  @override
  Widget build(BuildContext context) {
    final nm = context.nm;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: NmSpacing.s16),
        child: IntrinsicHeight(
          child: Row(
            children: [
              _StatCell(
                label: 'Total',
                value: '$total',
                valueStyle: nm.mono.stat.copyWith(color: Theme.of(context).colorScheme.onSurface),
                labelStyle: textTheme.labelSmall,
              ),
              VerticalDivider(width: NmSizes.borderWidth, color: nm.border),
              _StatCell(
                label: 'Success',
                value: '$success',
                valueStyle: nm.mono.stat.copyWith(color: nm.status2xx),
                labelStyle: textTheme.labelSmall,
              ),
              VerticalDivider(width: NmSizes.borderWidth, color: nm.border),
              _StatCell(
                label: 'Failed',
                value: '$failed',
                valueStyle: nm.mono.stat.copyWith(color: nm.statusError),
                labelStyle: textTheme.labelSmall,
              ),
              VerticalDivider(width: NmSizes.borderWidth, color: nm.border),
              _StatCell(
                label: 'Pending',
                value: '$pending',
                valueStyle: nm.mono.stat.copyWith(color: nm.statusPending),
                labelStyle: textTheme.labelSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.label,
    required this.value,
    required this.valueStyle,
    required this.labelStyle,
  });

  final String label;
  final String value;
  final TextStyle valueStyle;
  final TextStyle? labelStyle;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: valueStyle),
          const SizedBox(height: NmSpacing.s4),
          Text(label, style: labelStyle, maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}