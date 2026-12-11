import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:network_monitor/core/theme/dimension.dart';
import 'package:network_monitor/core/theme/token.dart';

import 'nm_call_detail.dart';

class NmKeyValueList extends StatelessWidget {
  const NmKeyValueList({
    super.key,
    required this.entries,
    this.emptyText = 'No entries',
  });

  final List<NmKeyValueEntry> entries;
  final String emptyText;

  Future<void> _copyEntry(BuildContext context, NmKeyValueEntry entry) async {
    await Clipboard.setData(ClipboardData(text: '${entry.key}: ${entry.value}'));
    if (!context.mounted) return;
    final nm = context.nm;
    final textTheme = Theme.of(context).textTheme;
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
              child: Text.rich(
                TextSpan(
                  style: textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onInverseSurface,
                    fontWeight: FontWeight.w500,
                  ),
                  children: [
                    const TextSpan(text: 'Copied '),
                    TextSpan(
                      text: entry.key,
                      style: nm.mono.rowKey.copyWith(
                        color: Theme.of(context).colorScheme.onInverseSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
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

    if (entries.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(NmSpacing.s16),
          child: Text(
            emptyText,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: nm.textMuted),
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
          final item = entries[index];
          return InkWell(
            onTap: () => _copyEntry(context, item),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: NmSpacing.s16,
                vertical: NmSpacing.s12,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.key, style: nm.mono.rowKey),
                  const SizedBox(height: NmSpacing.s4),
                  Text(
                    item.value,
                    style: nm.mono.rowValue.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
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