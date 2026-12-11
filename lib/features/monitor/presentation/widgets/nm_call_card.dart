import 'package:flutter/material.dart';
import 'package:network_monitor/core/theme/dimension.dart';
import 'package:network_monitor/core/theme/token.dart';

import '../../../../core/theme/status.dart';
import 'nm_captured_call.dart';

class NmCallCard extends StatelessWidget {
  const NmCallCard({
    super.key,
    required this.call,
    this.onTap,
  });

  final NmCapturedCall call;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final nm = context.nm;
    final colorScheme = Theme.of(context).colorScheme;

    final status = NmStatusStyle.resolve(
      nm,
      statusCode: call.statusCode,
      isPending: call.isPending,
      errorType: call.errorType,
    );

    final methodColor = nm.methodColor(call.method);
    final methodTint = NmTint(methodColor);

    return Card(
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left status stripe
              Container(width: NmSizes.statusEdge, color: status.color),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(NmSpacing.s12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top row: method pill + path/query + status pill or pending spinner
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _MethodBadge(
                            method: call.method.toUpperCase(),
                            color: methodColor,
                            tint: methodTint,
                          ),
                          const SizedBox(width: NmSpacing.s8),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: call.path,
                                    style: nm.mono.path.copyWith(color: colorScheme.onSurface),
                                  ),
                                  if (call.query != null && call.query!.isNotEmpty)
                                    TextSpan(
                                      text: call.query,
                                      style: nm.mono.query,
                                    ),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: NmSpacing.s8),
                          _StatusTrailing(call: call, status: status),
                        ],
                      ),
                      const SizedBox(height: NmSpacing.s4),
                      // Host
                      Text(
                        call.host,
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: NmSpacing.s8),
                      // Metadata row: timestamp · duration · payload size
                      Wrap(
                        spacing: NmSpacing.s12,
                        runSpacing: NmSpacing.s4,
                        children: [
                          _MetaItem(icon: Icons.schedule, label: call.timestampLabel),
                          if (call.durationLabel != null)
                            _MetaItem(icon: Icons.timer_outlined, label: call.durationLabel!),
                          if (call.sizeLabel != null)
                            _MetaItem(icon: Icons.description_outlined, label: call.sizeLabel!),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MethodBadge extends StatelessWidget {
  const _MethodBadge({
    required this.method,
    required this.color,
    required this.tint,
  });

  final String method;
  final Color color;
  final NmTint tint;

  @override
  Widget build(BuildContext context) {
    final nm = context.nm;
    return Container(
      height: NmSizes.badgeHeight,
      padding: const EdgeInsets.symmetric(horizontal: NmSpacing.s8),
      decoration: BoxDecoration(
        color: tint.fill,
        borderRadius: NmRadius.badgeAll,
        border: Border.all(color: tint.border, width: NmSizes.borderWidth),
      ),
      alignment: Alignment.center,
      child: Text(
        method,
        style: nm.mono.badge.copyWith(color: color),
      ),
    );
  }
}

class _StatusTrailing extends StatelessWidget {
  const _StatusTrailing({
    required this.call,
    required this.status,
  });

  final NmCapturedCall call;
  final NmStatusStyle status;

  @override
  Widget build(BuildContext context) {
    final nm = context.nm;

    if (call.isPending) {
      return Container(
        width: NmSizes.iconLg,
        height: NmSizes.iconLg,
        padding: const EdgeInsets.all(NmSpacing.s4),
        decoration: BoxDecoration(
          color: status.tint.fill,
          borderRadius: NmRadius.badgeAll,
          border: Border.all(color: status.tint.border, width: NmSizes.borderWidth),
        ),
        child: const CircularProgressIndicator(strokeWidth: 2),
      );
    }

    return Container(
      height: NmSizes.badgeHeight,
      padding: const EdgeInsets.symmetric(horizontal: NmSpacing.s8),
      decoration: BoxDecoration(
        color: status.tint.fill,
        borderRadius: NmRadius.badgeAll,
        border: Border.all(color: status.tint.border, width: NmSizes.borderWidth),
      ),
      alignment: Alignment.center,
      child: Text(
        status.code,
        style: nm.mono.badge.copyWith(color: status.color),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final nm = context.nm;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: NmSizes.iconSm, color: nm.textMuted),
        const SizedBox(width: NmSpacing.s4),
        Text(label, style: nm.mono.meta),
      ],
    );
  }
}