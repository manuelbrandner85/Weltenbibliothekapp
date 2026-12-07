// Text without emoji look.
//
// * A single emoji becomes its photoreal render (wb_emoji_art_map.dart), or a
//   one-colour glyph where it is too small or has no render.
// * Emoji that only decorate the start or end of a line are dropped, the ones
//   inside a sentence are drawn as one-colour glyphs in the text colour.
// * Signs (zodiac, planets, runes, hexagrams, arrows, check marks) come from
//   the same small font, so no phone shows them as emoji or empty boxes.
//
// What people type themselves (chat, notes, reactions) stays as typed: use
// [PlainText] there. [Text.rich] and [SelectableText.rich] are left alone too.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart' as m;
import 'package:flutter/services.dart' show ByteData, FontLoader;

import 'wb_emoji_icon.dart';
import 'wb_symbol_font.dart';

/// Flutter's own text, for content written by people.
typedef PlainText = m.Text;

const String kWBSymbolFamily = 'WBSymbols';

Future<void>? _loading;

/// Registers the symbol font; safe to call any number of times.
Future<void> loadWBSymbols() => _loading ??= () async {
      final bytes = base64Decode(kWBSymbolFont);
      await (FontLoader(kWBSymbolFamily)
            ..addFont(Future.value(ByteData.sublistView(bytes))))
          .load();
    }();

const _base =
    r'[\u{13000}-\u{1342F}\u{1F000}-\u{1F1E5}\u{1F200}-\u{1F3FA}\u{1F400}-\u{1FAFF}'
    r'\u2190-\u21FF\u2300-\u23FF\u25A0-\u27BF\u2900-\u297F\u2B00-\u2BFF'
    r'\u16A0-\u16FF\u4DC0-\u4DFF\u210F]';
const _mods = r'[\uFE0E\uFE0F\u{1F3FB}-\u{1F3FF}]*';
final _cluster = RegExp('$_base$_mods(?:\\u200D$_base$_mods)*', unicode: true);
final _keycap = RegExp('\uFE0F?\u20E3');
final _letter = RegExp(r'\p{L}', unicode: true);
final _spaces = RegExp(' {2,}');

/// Emoji that have a plain sign of the same meaning.
const _asSign = {
  '✅': '✓', '✔': '✓', '☑': '✓', '❌': '✗', '✖': '✗', '❎': '✗', //
  '🔁': '↺', '🔄': '↺',
  '⭐': '★', '🌟': '★', '☀': '☉', '🌞': '☉', '🌙': '☽',
};

const _dots = {
  '🔴': 0xFFD06A62, '🟠': 0xFFD9935A, '🟡': 0xFFD9BE6A, //
  '🟢': 0xFF6FB58A, '🔵': 0xFF6C9BD9, '🟣': 0xFFA98AD6,
  '🟤': 0xFF9A7B64, '⚫': 0xFF5B5F6B, '⚪': 0xFFE4E6EB,
};

final Set<int> _known = kWBSymbolChars.runes.toSet();
final Set<int> _signs = kWBSymbolSigns.runes.toSet();

bool _needsWork(String s) {
  for (var i = 0; i < s.length; i++) {
    if (s.codeUnitAt(i) >= 0x20E3) return true;
    if (s.codeUnitAt(i) >= 0x16A0 && s.codeUnitAt(i) < 0x1700) return true;
  }
  return false;
}

/// The glyph for a single emoji as one-colour text, or null if it has none.
String? wbGlyph(String emoji) {
  final c = emoji.trim();
  if (c.isEmpty) return null;
  final first = String.fromCharCode(c.runes.first);
  return _known.contains(c.runes.first) ? first : null;
}

/// [text] as a span in which every symbol uses the one-colour symbol font.
m.TextSpan wbSpan(String text, {m.TextStyle? style}) {
  if (!_needsWork(text)) return m.TextSpan(text: text, style: style);
  final parts = <m.InlineSpan>[];
  final lines = text.replaceAll(_keycap, '').split('\n');
  for (var i = 0; i < lines.length; i++) {
    if (i > 0) parts.add(const m.TextSpan(text: '\n'));
    _line(lines[i], parts);
  }
  if (parts.every((p) => p.style == null)) {
    return m.TextSpan(
        text: parts.map((p) => (p as m.TextSpan).text).join(), style: style);
  }
  return m.TextSpan(style: style, children: parts);
}

void _line(String line, List<m.InlineSpan> out) {
  final found = _cluster.allMatches(line).toList();
  if (found.isEmpty) {
    if (line.isNotEmpty) out.add(m.TextSpan(text: line));
    return;
  }
  unawaited(loadWBSymbols());
  final words = _letter.hasMatch(line.replaceAll(_cluster, ''));
  // From here on only further emoji follow until the line ends.
  var tail = found.length;
  while (tail > 0) {
    final end = tail == found.length ? line.length : found[tail].start;
    if (line.substring(found[tail - 1].end, end).trim().isNotEmpty) break;
    tail--;
  }
  final plain = StringBuffer();
  var started = false;
  void flush() {
    if (plain.isEmpty) return;
    out.add(m.TextSpan(text: plain.toString()));
    plain.clear();
  }

  void add(String s) {
    final t = started ? s : s.trimLeft();
    if (t.isEmpty) return;
    started = true;
    plain.write(t);
  }

  var at = 0;
  for (var i = 0; i < found.length; i++) {
    final raw = found[i][0]!;
    var before = line.substring(at, found[i].start);
    at = found[i].end;
    var char = String.fromCharCode(raw.runes.first);
    final dot = _dots[char];
    char = dot != null ? '●' : _asSign[char] ?? char;
    final code = char.runes.first;
    final sign = _signs.contains(code);
    final known = _known.contains(code);
    if (!known && code < 0x2600) {
      add(before + raw); // ordinary text sign of the normal font
      continue;
    }
    if (!known ||
        (!sign && words && (!started && before.trim().isEmpty || i >= tail))) {
      add(i >= tail ? before.trimRight() : before.replaceAll(_spaces, ' '));
      continue;
    }
    if (!started) before = before.trimLeft();
    plain.write(before);
    flush();
    started = true;
    out.add(m.TextSpan(
        text: char,
        style: m.TextStyle(
            fontFamily: kWBSymbolFamily,
            fontWeight: m.FontWeight.w400,
            color: dot == null ? null : m.Color(dot))));
  }
  add(line.substring(at));
  flush();
}

class Text extends m.StatelessWidget {
  const Text(
    String this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.textScaler,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
  }) : textSpan = null;

  /// Shown exactly as given.
  const Text.rich(
    m.InlineSpan this.textSpan, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.textScaler,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
  }) : data = null;

  final String? data;
  final m.InlineSpan? textSpan;
  final m.TextStyle? style;
  final m.StrutStyle? strutStyle;
  final m.TextAlign? textAlign;
  final m.TextDirection? textDirection;
  final m.Locale? locale;
  final bool? softWrap;
  final m.TextOverflow? overflow;
  final m.TextScaler? textScaler;
  final int? maxLines;
  final String? semanticsLabel;
  final m.TextWidthBasis? textWidthBasis;
  final m.TextHeightBehavior? textHeightBehavior;
  final m.Color? selectionColor;

  @override
  m.Widget build(m.BuildContext context) {
    final data = this.data;
    if (data == null) return _rich(textSpan!);
    if (!_needsWork(data)) return _plain(data);

    final one = data.trim();
    final hit = _cluster.matchAsPrefix(one);
    if (hit != null &&
        hit.end == one.length &&
        !_signs.contains(one.runes.first) &&
        WBEmojiIcon.assetFor(one) != null) {
      final own = style;
      final base = m.DefaultTextStyle.of(context).style;
      final size =
          (own == null || !own.inherit ? own : base.merge(own))?.fontSize ??
              base.fontSize ??
              14;
      final px = (textScaler ?? m.MediaQuery.textScalerOf(context)).scale(size);
      if (px >= 16) {
        return WBEmojiIcon(one, size: px, semanticLabel: semanticsLabel);
      }
    }
    final span = wbSpan(data);
    return span.children == null ? _plain(span.text ?? '') : _rich(span);
  }

  m.Widget _plain(String s) => m.Text(
        s,
        style: style,
        strutStyle: strutStyle,
        textAlign: textAlign,
        textDirection: textDirection,
        locale: locale,
        softWrap: softWrap,
        overflow: overflow,
        textScaler: textScaler,
        maxLines: maxLines,
        semanticsLabel: semanticsLabel,
        textWidthBasis: textWidthBasis,
        textHeightBehavior: textHeightBehavior,
        selectionColor: selectionColor,
      );

  m.Widget _rich(m.InlineSpan s) => m.Text.rich(
        s,
        style: style,
        strutStyle: strutStyle,
        textAlign: textAlign,
        textDirection: textDirection,
        locale: locale,
        softWrap: softWrap,
        overflow: overflow,
        textScaler: textScaler,
        maxLines: maxLines,
        semanticsLabel: semanticsLabel,
        textWidthBasis: textWidthBasis,
        textHeightBehavior: textHeightBehavior,
        selectionColor: selectionColor,
      );
}

class SelectableText extends m.StatelessWidget {
  SelectableText(
    String data, {
    super.key,
    this.style,
    this.textAlign,
    this.textDirection,
    this.maxLines,
    this.onTap,
    this.contextMenuBuilder,
  }) : textSpan = wbSpan(data);

  /// Shown exactly as given.
  const SelectableText.rich(
    this.textSpan, {
    super.key,
    this.style,
    this.textAlign,
    this.textDirection,
    this.maxLines,
    this.onTap,
    this.contextMenuBuilder,
  });

  final m.TextSpan textSpan;
  final m.TextStyle? style;
  final m.TextAlign? textAlign;
  final m.TextDirection? textDirection;
  final int? maxLines;
  final GestureTapCallback? onTap;
  final m.EditableTextContextMenuBuilder? contextMenuBuilder;

  static m.Widget _menu(m.BuildContext _, m.EditableTextState s) =>
      m.AdaptiveTextSelectionToolbar.editableText(editableTextState: s);

  @override
  m.Widget build(m.BuildContext context) => m.SelectableText.rich(
        textSpan,
        style: style,
        textAlign: textAlign,
        textDirection: textDirection,
        maxLines: maxLines,
        onTap: onTap,
        contextMenuBuilder: contextMenuBuilder ?? _menu,
      );
}
