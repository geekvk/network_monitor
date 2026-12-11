import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:network_monitor/core/theme/dimension.dart';
import 'package:network_monitor/core/theme/token.dart';

import 'nm_call_detail.dart';

class NmInfoTable extends StatelessWidget {
  const NmInfoTable({
    super.key,
    required this.entries,
    this.emptyText = 'No info',
  });

  final List<NmKeyValueEntry> entries;
  final String emptyText;

  Future<void> _copyValue(BuildContext context, NmKeyValueEntry entry) async {
    await Clipboard.setData(ClipboardData(text: entry.value));
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.check,
              size: NmSizes.icon,
              color: Theme.of(context).colorScheme.onInverseSurface,
            ),
            const SizedBox(width: NmSpacing.s8),
            Expanded(
              child: Text(
                'Copied ${entry.key}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nm = context.nm;
    final textTheme = Theme.of(context).textTheme;
    final onSurface = Theme.of(context).colorScheme.onSurface;

    if (entries.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(NmSpacing.s16),
          child: Text(
            emptyText,
            style: textTheme.bodyMedium?.copyWith(color: nm.textMuted),
          ),
        ),
      );
    }

    return Card(
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: entries.length,
        separatorBuilder: (_, _) => const Divider(),
        itemBuilder: (context, index) {
          final entry = entries[index];
          return InkWell(
            onTap: () => _copyValue(context, entry),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: NmSpacing.s16,
                vertical: NmSpacing.s12,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 112,
                    child: Text(
                      entry.key,
                      style: textTheme.bodyMedium?.copyWith(color: nm.textMuted),
                    ),
                  ),
                  const SizedBox(width: NmSpacing.s12),
                  Expanded(
                    child: Text(
                      entry.value,
                      style: nm.mono.rowValue.copyWith(color: onSurface),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}