// Share a Spirit result as a picture or a PDF. Only runs on the user's tap;
// the system's own share dialog asks for the recipient.

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/rendering.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../data/spirit_tables.dart';
import 'human_design_service.dart';
import 'natal_astrology_service.dart';

/// Texts that are visible inside [context], without buttons and fields.
String visibleSpiritText(BuildContext context) {
  final box = context.findRenderObject() as RenderBox;
  final area = box.localToGlobal(Offset.zero) & box.size;
  final lines = <String>[];
  void visit(Element e) {
    final w = e.widget;
    if (w is ButtonStyleButton ||
        w is IconButton ||
        w is EditableText ||
        w is AppBar ||
        w is TabBar ||
        w is NavigationBar ||
        w is FloatingActionButton ||
        w is Offstage && w.offstage) {
      return;
    }
    if (w is RichText) {
      final r = e.renderObject;
      // Icons are letters of a symbol font.
      final text = w.text.toPlainText().replaceAll('￼', '').trim();
      final icon = text.runes.every((c) => c >= 0xE000 && c <= 0xF8FF);
      if (r is RenderBox && r.hasSize && !icon && text.length > 1) {
        final at = r.localToGlobal(Offset.zero) & r.size;
        if (area.overlaps(at) && !lines.contains(text)) lines.add(text);
      }
      return;
    }
    e.visitChildElements(visit);
  }

  context.visitChildElements(visit);
  return lines.join('\n');
}

Future<void> shareSpiritImage(GlobalKey boundary, String name) async {
  final box =
      boundary.currentContext!.findRenderObject() as RenderRepaintBoundary;
  final image = await box.toImage(pixelRatio: 2);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  await Share.shareXFiles([
    XFile.fromData(
      png!.buffer.asUint8List(),
      mimeType: 'image/png',
      name: '${_fileName(name)}.png',
    ),
  ]);
}

String _fileName(String s) => s
    .replaceAll('ä', 'ae')
    .replaceAll('ö', 'oe')
    .replaceAll('ü', 'ue')
    .replaceAll('ß', 'ss')
    .replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_');

/// The built-in PDF font only knows Latin-1.
String _latin(String s) => s
    .replaceAll(RegExp('[–—]'), '-')
    .replaceAll(RegExp('[„“”]'), '"')
    .replaceAll(RegExp('[‚‘’]'), "'")
    .replaceAll('…', '...')
    .replaceAll(RegExp(r'[^\n\x20-\xFF]'), '')
    .trim();

/// One paragraph of a report.
class SpiritSection {
  const SpiritSection(this.title, this.text);
  final String title;
  final String text;
}

Future<List<int>> spiritPdf(
    String title, String subtitle, List<SpiritSection> sections) {
  final ink = PdfColor.fromInt(0xFF2B2430);
  final gold = PdfColor.fromInt(0xFF8A6A2F);
  final doc = pw.Document(title: _latin(title), author: 'Weltenbibliothek');
  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.all(48),
    footer: (c) => pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Text('Weltenbibliothek, Seite ${c.pageNumber}',
          style: pw.TextStyle(fontSize: 9, color: ink)),
    ),
    build: (_) => [
      pw.Text(_latin(title),
          style: pw.TextStyle(
              fontSize: 26, color: ink, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 4),
      pw.Text(_latin(subtitle), style: pw.TextStyle(fontSize: 12, color: gold)),
      pw.SizedBox(height: 16),
      for (final s in sections) ...[
        pw.Text(_latin(s.title),
            style: pw.TextStyle(
                fontSize: 14, color: gold, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 3),
        pw.Paragraph(
          text: _latin(s.text),
          textAlign: pw.TextAlign.left,
          margin: const pw.EdgeInsets.only(bottom: 12),
          style: pw.TextStyle(fontSize: 11, color: ink, lineSpacing: 3),
        ),
      ],
    ],
  ));
  return doc.save();
}

/// "Als PDF teilen" below a computed chart.
class SpiritPdfButton extends StatelessWidget {
  const SpiritPdfButton({
    super.key,
    required this.title,
    required this.subtitle,
    required this.sections,
  });

  final String title;
  final String subtitle;
  final List<SpiritSection> Function() sections;

  @override
  Widget build(BuildContext context) {
    return Align(
      child: TextButton.icon(
        style: TextButton.styleFrom(foregroundColor: const Color(0xFFF3ECE0)),
        icon: const Icon(Icons.picture_as_pdf_outlined, size: 20),
        label: const Text('Als PDF teilen'),
        onPressed: () async {
          final messenger = ScaffoldMessenger.of(context);
          try {
            final bytes = await spiritPdf(title, subtitle, sections());
            await Share.shareXFiles([
              XFile.fromData(
                Uint8List.fromList(bytes),
                mimeType: 'application/pdf',
                name: '${_fileName(title)}.pdf',
              ),
            ]);
          } catch (e) {
            debugPrint('Spirit-PDF: $e');
            messenger.showSnackBar(const SnackBar(
                content: Text(
                    'Das PDF konnte nicht erstellt werden. Versuch es noch einmal.')));
          }
        },
      ),
    );
  }
}

Map<String, dynamic> _meaning(String table, String category, Object? key) =>
    spiritTableFallback(table, category: category).firstWhere(
      (r) => r['key'] == '$key',
      orElse: () => const {},
    );

String _text(Map<String, dynamic> m, [String field = 'deep_text']) =>
    '${m[field] ?? m['short_text'] ?? ''}';

List<SpiritSection> natalSections(NatalChartResult r) {
  SpiritSection point(String name, PlanetPosition p) => SpiritSection(
        '$name in ${kZodiacSigns[p.sign]}, ${p.degree.toStringAsFixed(1)}°',
        _text(_meaning('astrology_meanings', 'sign', p.sign), 'short_text'),
      );
  return [
    if (r.ascendant != null) point('Aszendent', r.ascendant!),
    for (final name in kPlanetNames)
      if (r.planets[name] != null)
        () {
          final planet = _meaning('astrology_meanings', 'planet', name);
          final s = point('${planet['title'] ?? name}', r.planets[name]!);
          return SpiritSection(
              s.title, '${_text(planet, 'short_text')} ${s.text}');
        }(),
    if (r.mc != null) point('Himmelsmitte', r.mc!),
  ];
}

List<SpiritSection> humanDesignSections(HumanDesignResult r) => [
      SpiritSection('Typ: ${kHdTypeLabels[r.type] ?? r.type}',
          _text(_meaning('hd_meanings', 'type', r.type))),
      SpiritSection('Strategie: ${kHdStrategyLabels[r.strategy] ?? r.strategy}',
          _text(_meaning('hd_meanings', 'strategy', r.strategy))),
      SpiritSection(
          'Autorität: ${kHdAuthorityLabels[r.authority] ?? r.authority}',
          _text(_meaning('hd_meanings', 'authority', r.authority))),
      SpiritSection('Profil', r.profile),
      for (final c in r.definedCenters)
        SpiritSection('Definiertes Zentrum: ${kHdCenterLabels[c] ?? c}',
            _text(_meaning('hd_meanings', 'center', c))),
      SpiritSection(
        'Aktive Tore',
        (r.definedGates.toList()..sort())
            .map((g) =>
                '$g ${_meaning('hd_meanings', 'gate', g)['title'] ?? ''}'
                    .trim())
            .join(', '),
      ),
    ];
