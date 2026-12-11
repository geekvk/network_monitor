import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:network_monitor/core/theme/dimension.dart';
import 'package:network_monitor/core/theme/theme.dart';
import 'package:network_monitor/core/theme/token.dart';

class NmEmptyState extends StatelessWidget {
  const NmEmptyState({
    super.key,
    required this.title,
    required this.description,
    this.snippet,
    this.icon = Icons.radar,
  });

  final String title;
  final String description;
  final String? snippet;
  final IconData icon;

  Future<void> _copySnippet(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copied interceptor snippet')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nm = context.nm;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: NmSpacing.s32,
          vertical: NmSpacing.s24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                shape: BoxShape.circle,
                border: Border.all(
                  color: nm.borderHover,
                  width: NmSizes.borderWidth,
                ),
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                size: NmSizes.iconLg + NmSpacing.s4,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: NmSpacing.s20),
            Text(
              title,
              style: textTheme.titleMedium?.copyWith(
                color: colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: NmSpacing.s8),
            Text(
              description,
              style: textTheme.bodyMedium?.copyWith(
                color: nm.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
            if (snippet != null) ...[
              const SizedBox(height: NmSpacing.s20),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _copySnippet(context, snippet!),
                  borderRadius: NmRadius.codePanelAll,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: NmSpacing.s16,
                      vertical: NmSpacing.s12,
                    ),
                    decoration: NmTheme.codePanelDecoration,
                    child: Text(
                      snippet!,
                      style: nm.mono.code.copyWith(
                        color: nm.textMuted,
                        height: 1.45,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}