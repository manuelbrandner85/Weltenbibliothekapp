// Article text: "## " lines become headings, "- " lines become bullets, the
// rest keeps the light markdown of the chat renderer.

import 'package:flutter/widgets.dart';

import '../chat/chat_markdown_text.dart';

List<InlineSpan> artikelSpans(String text, TextStyle base) {
  final spans = <InlineSpan>[];
  final plain = StringBuffer();
  void flush() {
    if (plain.isEmpty) return;
    spans.addAll(ChatMarkdownText.buildSpans(plain.toString(), base));
    plain.clear();
  }

  final heading = RegExp(r'^#{1,4}\s+(.*)$');
  final lines = text.trim().split('\n');
  for (var i = 0; i < lines.length; i++) {
    final end = i == lines.length - 1 ? '' : '\n';
    final h = heading.firstMatch(lines[i]);
    if (h != null) {
      flush();
      spans.add(TextSpan(
        text: '${h.group(1)!.replaceAll('**', '')}$end',
        style: base.copyWith(
          fontSize: (base.fontSize ?? 16) + 2,
          fontWeight: FontWeight.w700,
          height: 1.4,
        ),
      ));
    } else {
      plain.write(lines[i].replaceFirst(RegExp(r'^\s*- '), '•  '));
      plain.write(end);
    }
  }
  flush();
  return spans;
}
