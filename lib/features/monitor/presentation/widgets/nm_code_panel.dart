import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:network_monitor/core/theme/dimension.dart';
import 'package:network_monitor/core/theme/theme.dart';
import 'package:network_monitor/core/theme/token.dart';

import 'nm_call_detail.dart';

class NmCodePanel extends StatefulWidget {
  const NmCodePanel({
    super.key,
    required this.rawContent,
    this.emptyText = 'No body content',
  });

  final String? rawContent;
  final String emptyText;

  @override
  State<NmCodePanel> createState() => _NmCodePanelState();
}

class _NmCodePanelState extends State<NmCodePanel> {
  NmBodyFormat _format = NmBodyFormat.pretty;

  String _formatText() {
    final source = widget.rawContent;
    if (source == null || source.isEmpty) return widget.emptyText;
    if (_format == NmBodyFormat.raw) return source;

    try {
      final decoded = jsonDecode(source);
      return const JsonEncoder.withIndent('  ').convert(decoded);
    } catch (_) {
      return source;
    }
  }

  Future<void> _copyBody(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Copied body')));
  }

  List<InlineSpan> _highlightLine(String line, NmTokens nm) {
    final spans = <InlineSpan>[];
    final keyColonRegex = RegExp(r'^\s*"([^"\\]|\\.)*"\s*:');
    final tokenRegex = RegExp(
      r'("(?:[^"\\]|\\.)*")|\b(true|false|null)\b|(-?\d+(?:\.\d+)?(?:[eE][+-]?\d+)?)|([{}[\],:])',
    );

    int offset = 0;
    final keyMatch = keyColonRegex.firstMatch(line);
    if (keyMatch != null) {
      final prefix = line.substring(0, keyMatch.end);
      final quoteStart = prefix.indexOf('"');
      final quoteEnd = prefix.lastIndexOf('"');
      final colonIdx = prefix.lastIndexOf(':');

      if (quoteStart > 0) {
        spans.add(
          TextSpan(text: prefix.substring(0, quoteStart), style: nm.mono.code),
        );
      }
      spans.add(
        TextSpan(
          text: prefix.substring(quoteStart, quoteEnd + 1),
          style: nm.mono.code.copyWith(color: nm.jsonKey),
        ),
      );
      if (quoteEnd + 1 < colonIdx) {
        spans.add(
          TextSpan(
            text: prefix.substring(quoteEnd + 1, colonIdx),
            style: nm.mono.code,
          ),
        );
      }
      spans.add(
        TextSpan(
          text: ':',
          style: nm.mono.code.copyWith(color: nm.jsonPunctuation),
        ),
      );
      offset = keyMatch.end;
    }

    final rest = line.substring(offset);
    int cursor = 0;
    for (final match in tokenRegex.allMatches(rest)) {
      if (match.start > cursor) {
        spans.add(
          TextSpan(
            text: rest.substring(cursor, match.start),
            style: nm.mono.code,
          ),
        );
      }
      final token = match.group(0)!;
      TextStyle style = nm.mono.code;
      if (match.group(1) != null) {
        style = nm.mono.code.copyWith(color: nm.jsonString);
      } else if (match.group(2) != null) {
        style = nm.mono.code.copyWith(color: nm.jsonLiteral);
      } else if (match.group(3) != null) {
        style = nm.mono.code.copyWith(color: nm.jsonNumber);
      } else if (match.group(4) != null) {
        style = nm.mono.code.copyWith(color: nm.jsonPunctuation);
      }
      spans.add(TextSpan(text: token, style: style));
      cursor = match.end;
    }

    if (cursor < rest.length) {
      spans.add(TextSpan(text: rest.substring(cursor), style: nm.mono.code));
    }

    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final nm = context.nm;
    final formatted = _formatText();
    final lines = formatted.split('\n');
    final lineNumberWidth = '${lines.length}'.length * 9.0 + NmSpacing.s16;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Pretty | Raw toggle + Copy body button
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SegmentedButton<NmBodyFormat>(
              style: NmTheme.compactToggleStyle,
              showSelectedIcon: false,
              segments: const [
                ButtonSegment<NmBodyFormat>(
                  value: NmBodyFormat.pretty,
                  label: Text('Pretty'),
                ),
                ButtonSegment<NmBodyFormat>(
                  value: NmBodyFormat.raw,
                  label: Text('Raw'),
                ),
              ],
              selected: {_format},
              onSelectionChanged: (selection) {
                if (selection.isNotEmpty) {
                  setState(() => _format = selection.first);
                }
              },
            ),
            OutlinedButton.icon(
              onPressed: () => _copyBody(formatted),
              icon: const Icon(Icons.copy_outlined, size: NmSizes.iconSm),
              label: const Text('Copy body'),
            ),
          ],
        ),
        const SizedBox(height: NmSpacing.s12),
        // Near-black code panel. Takes the remaining height (shrinks for short
        // bodies) and scrolls vertically and horizontally inside it.
        Flexible(
          child: Container(
            width: double.infinity,
            decoration: NmTheme.codePanelDecoration,
            padding: const EdgeInsets.symmetric(
              horizontal: NmSpacing.s12,
              vertical: NmSpacing.s16,
            ),
            child: SingleChildScrollView(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int i = 0; i < lines.length; i++)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: lineNumberWidth,
                            child: Text(
                              '${i + 1}',
                              style: nm.mono.lineNumber,
                              textAlign: TextAlign.right,
                            ),
                          ),
                          const SizedBox(width: NmSpacing.s12),
                          Text.rich(
                            TextSpan(
                              children: _format == NmBodyFormat.pretty
                                  ? _highlightLine(lines[i], nm)
                                  : [
                                      TextSpan(
                                        text: lines[i],
                                        style: nm.mono.code,
                                      ),
                                    ],
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
