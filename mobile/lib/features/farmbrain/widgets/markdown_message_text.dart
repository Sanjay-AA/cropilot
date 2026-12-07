import 'package:flutter/material.dart';

/// Lightweight markdown renderer for FarmBrain AI chat bubbles.
/// Converts headings, bullet lists, **bold**, *italic*, and `code`
/// into styled RichText spans so no raw asterisks appear.
class MarkdownMessageText extends StatelessWidget {
  const MarkdownMessageText({
    super.key,
    required this.text,
    required this.baseStyle,
  });

  final String text;
  final TextStyle baseStyle;

  @override
  Widget build(BuildContext context) {
    final lines = text.split('\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < lines.length; i++) ...[
          _buildLine(lines[i]),
          if (i < lines.length - 1) const SizedBox(height: 4),
        ],
      ],
    );
  }

  Widget _buildLine(String rawLine) {
    final trimmed = rawLine.trim();
    if (trimmed.isEmpty) return const SizedBox(height: 2);

    // Headings (### Title)
    final headingMatch = RegExp(r'^#{1,3}\s+(.*)$').firstMatch(trimmed);
    if (headingMatch != null) {
      return Text.rich(
        TextSpan(
          children: _parseInline(
            headingMatch.group(1) ?? '',
            baseStyle.copyWith(fontWeight: FontWeight.w700, fontSize: (baseStyle.fontSize ?? 13) + 1),
          ),
        ),
      );
    }

    // Bullet lists (- item or * item)
    final bulletMatch = RegExp(r'^[-*•]\s+(.*)$').firstMatch(trimmed);
    if (bulletMatch != null) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('•  ', style: baseStyle.copyWith(fontWeight: FontWeight.w700)),
          Expanded(
            child: Text.rich(
              TextSpan(children: _parseInline(bulletMatch.group(1) ?? '', baseStyle)),
            ),
          ),
        ],
      );
    }

    // Numbered lists (1. item)
    final numMatch = RegExp(r'^(\d+\.)\s+(.*)$').firstMatch(trimmed);
    if (numMatch != null) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${numMatch.group(1)} ', style: baseStyle.copyWith(fontWeight: FontWeight.w700)),
          Expanded(
            child: Text.rich(
              TextSpan(children: _parseInline(numMatch.group(2) ?? '', baseStyle)),
            ),
          ),
        ],
      );
    }

    return Text.rich(
      TextSpan(children: _parseInline(rawLine, baseStyle)),
    );
  }

  List<InlineSpan> _parseInline(String input, TextStyle style) {
    final spans = <InlineSpan>[];
    final pattern = RegExp(r'\*\*(.+?)\*\*|\*(.+?)\*|`(.+?)`');
    int lastEnd = 0;

    for (final match in pattern.allMatches(input)) {
      if (match.start > lastEnd) {
        spans.add(TextSpan(text: input.substring(lastEnd, match.start), style: style));
      }
      if (match.group(1) != null) {
        spans.add(
          TextSpan(
            text: match.group(1),
            style: style.copyWith(fontWeight: FontWeight.w700),
          ),
        );
      } else if (match.group(2) != null) {
        spans.add(
          TextSpan(
            text: match.group(2),
            style: style.copyWith(fontStyle: FontStyle.italic),
          ),
        );
      } else if (match.group(3) != null) {
        spans.add(
          TextSpan(
            text: match.group(3),
            style: style.copyWith(fontFamily: 'monospace'),
          ),
        );
      }
      lastEnd = match.end;
    }

    if (lastEnd < input.length) {
      spans.add(TextSpan(text: input.substring(lastEnd), style: style));
    }
    return spans;
  }
}
