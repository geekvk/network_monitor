import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:network_monitor/core/theme/dimension.dart';
import 'package:network_monitor/core/theme/token.dart';

import '../../../../core/theme/status.dart';

class NmDetailSummaryCard extends StatelessWidget {
  const NmDetailSummaryCard({
    super.key,
    required this.method,
    required this.fullUrl,
    this.statusCode,
    this.isPending = false,
    this.errorType,
    this.durationLabel,
    this.sizeLabel,
  });

  final String method;
  final String fullUrl;
  final int? statusCode;
  final bool isPending;
  final String? errorType;
  final String? durationLabel;
  final String? sizeLabel;

  Future<void> _copyUrl(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: fullUrl));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copied URL')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nm = context.nm;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final status = NmStatusStyle.resolve(
      nm,
      statusCode: statusCode,
      isPending: isPending,
      errorType: errorType,
    );

    final upperMethod = method.toUpperCase();
    final methodColor = nm.methodColor(upperMethod);
    final methodTint = NmTint(methodColor);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(NmSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Status block ("200", "ERR", or pending spinner)
                Container(
                  width: NmSizes.statusBlock,
                  height: NmSizes.statusBlock,
                  decoration: BoxDecoration(
                    color: status.tint.fill,
                    borderRadius: NmRadius.cardAll,
                    border: Border.all(
                      color: status.tint.border,
                      width: NmSizes.borderWidth,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: isPending
                      ? const SizedBox(
                    width: NmSizes.icon,
                    height: NmSizes.icon,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : Text(
                    status.code,
                    style: nm.mono.statusBlock.copyWith(color: status.color),
                  ),
                ),
                const SizedBox(width: NmSpacing.s12),
                // Title ("OK") + Subtitle ("Success")
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        status.title,
                        style: textTheme.titleMedium?.copyWith(color: colorScheme.onSurface),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: NmSpacing.s4),
                      Text(
                        status.subtitle,
                        style: textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: NmSpacing.s8),
                // Duration & payload size metrics
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (durationLabel != null)
                      _MetricRow(icon: Icons.schedule, text: durationLabel!),
                    if (durationLabel != null && sizeLabel != null)
                      const SizedBox(height: NmSpacing.s4),
                    if (sizeLabel != null)
                      _MetricRow(icon: Icons.description_outlined, text: sizeLabel!),
                  ],
                ),
              ],
            ),
            const SizedBox(height: NmSpacing.s16),
            const Divider(),
            const SizedBox(height: NmSpacing.s12),
            // Method pill + full URL + copy button
            Row(
              children: [
                Container(
                  height: NmSizes.badgeHeight,
                  padding: const EdgeInsets.symmetric(horizontal: NmSpacing.s8),
                  decoration: BoxDecoration(
                    color: methodTint.fill,
                    borderRadius: NmRadius.badgeAll,
                    border: Border.all(
                      color: methodTint.border,
                      width: NmSizes.borderWidth,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    upperMethod,
                    style: nm.mono.badge.copyWith(color: methodColor),
                  ),
                ),
                const SizedBox(width: NmSpacing.s8),
                Expanded(
                  child: Text(
                    fullUrl,
                    style: nm.mono.url.copyWith(color: nm.textMuted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  tooltip: 'Copy URL',
                  icon: Icon(Icons.copy_outlined, size: NmSizes.icon, color: nm.textMuted),
                  onPressed: () => _copyUrl(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final nm = context.nm;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: NmSizes.iconSm, color: nm.textMuted),
        const SizedBox(width: NmSpacing.s4),
        Text(text, style: nm.mono.meta),
      ],
    );
  }
}