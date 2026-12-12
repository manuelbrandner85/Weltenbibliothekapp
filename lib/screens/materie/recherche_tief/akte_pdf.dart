// Recherche-Akte: everything found in "Tiefer graben" as a PDF to share.
// Short summary, timeline, network, open questions and all sources, each
// line with its evidence strength. Built on the phone, nothing is uploaded.

import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/recherche_tief_service.dart';

class RtAkte {
  const RtAkte({
    required this.topic,
    required this.created,
    this.evidence,
    this.conflicts = const [],
    this.counter,
    this.leads = const [],
    this.chain,
  });

  final String topic;
  final DateTime created;
  final RtEvidence? evidence;
  final List<RtConflict> conflicts;
  final RtCounter? counter;
  final List<RtLead> leads;
  final RtChain? chain;
}

/// One section of the file: a title and its lines.
class RtAkteSection {
  const RtAkteSection(this.title, this.lines);
  final String title;
  final List<String> lines;
}

String _date(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

String _short(String s, int n) =>
    s.length > n ? '${s.substring(0, n - 1)}…' : s;

/// First two sentences of a text.
String _lead(String text) {
  final parts = text.split(RegExp(r'(?<=[.!?])\s+'));
  return parts.take(2).join(' ');
}

/// The file as plain sections; the PDF and the tests use the same content.
List<RtAkteSection> rtAkteSections(RtAkte a) {
  final ev = a.evidence;
  final items = ev?.items ?? const <RtItem>[];
  final primary = items.where((i) => i.strength == RtStrength.belegt).length;
  final lexikon = items.where((i) => i.kind == 'lexikon').toList();

  final summary = <String>[
    'Thema: ${a.topic}',
    'Stand: ${_date(a.created)}',
    '${items.length} Quellen gefunden, davon $primary Originalquellen '
        '(Gesetz, Urteil, Studie, Archivdokument).',
    if (a.conflicts.isNotEmpty)
      '${a.conflicts.length} Widersprüche zwischen Quellen.',
    if (lexikon.isNotEmpty) '${_lead(lexikon.first.excerpt)} (Wikipedia)',
    if (a.counter != null && a.counter!.argument.isNotEmpty)
      'Stärkstes Gegenargument: ${a.counter!.argument}',
  ];

  final dated = items.where((i) => i.date.length >= 4).toList()
    ..sort((x, y) => x.date.compareTo(y.date));
  final timeline = [
    for (final i in dated)
      '${i.date.substring(0, i.date.length >= 10 ? 10 : 4)}: ${_short(i.title, 140)} '
          '[${rtStrengthLabel[i.strength]}, ${i.source}]',
  ];

  final chain = a.chain;
  final net = <String>[
    if (chain != null)
      for (final e in chain.edges)
        'Ebene ${e.level}: ${e.from} ${e.relation} ${e.to}'
            '${e.share != null ? ' (${e.share!.toStringAsFixed(1).replaceAll('.', ',')} %)' : ''}'
            '${e.ended != null ? ' (bis ${e.ended})' : ''}'
            ' – Beleg: ${e.proofName} ${e.proofUrl}',
  ];

  final open = <String>[
    for (final c in a.conflicts)
      'Was stimmt bei „${c.about}“? ${c.a.source}: „${_short(c.a.quote, 160)}“ '
          '– ${c.b.source}: „${_short(c.b.quote, 160)}“',
    for (final l in a.leads) '${l.label}: ${l.why}',
  ];

  final sources = <String>[
    for (final i in items)
      '[${rtStrengthLabel[i.strength]}] ${i.kindLabel}: ${_short(i.title, 160)} – ${i.source} – ${i.url}',
    if (a.counter != null)
      for (final p in a.counter!.points)
        '[${rtStrengthLabel[p.strength]}] Gegenseite: ${p.source} – ${p.url}',
  ];

  return [
    RtAkteSection('Kurzfassung', summary),
    RtAkteSection('Zeitleiste',
        timeline.isEmpty ? ['Keine Quelle mit Datum.'] : timeline),
    RtAkteSection(
        'Netz',
        net.isEmpty
            ? [
                'Eigentümer und Geldgeber wurden nicht abgefragt oder nicht gefunden.'
              ]
            : net),
    RtAkteSection('Offene Fragen',
        open.isEmpty ? ['Keine offenen Fragen gefunden.'] : open),
    RtAkteSection('Quellen', sources.isEmpty ? ['Keine Quellen.'] : sources),
  ];
}

const _map = {
  '„': '"', '“': '"', '”': '"', '‚': "'", '‘': "'", '’': "'", //
  '–': '-', '—': '-', '…': '...', '•': '-', '→': '->', '↗': '',
  '€': 'EUR',
  ' ': ' ', ' ': ' ', ' ': ' ',
};

/// The built-in PDF font knows Latin-1 only; other signs are replaced.
String rtPdfSafe(String s) {
  final b = StringBuffer();
  for (final r in s.runes) {
    final c = String.fromCharCode(r);
    if (_map.containsKey(c)) {
      b.write(_map[c]);
    } else if (r == 0x0A ||
        (r >= 0x20 && r <= 0x7E) ||
        (r >= 0xA0 && r <= 0xFF)) {
      b.write(c);
    } else {
      b.write('?');
    }
  }
  return b.toString();
}

Future<Uint8List> rtAktePdf(RtAkte a) {
  final doc = pw.Document(title: rtPdfSafe('Recherche-Akte: ${a.topic}'));
  final sections = rtAkteSections(a);
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      footer: (ctx) => pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text(
            rtPdfSafe(
                'Weltenbibliothek – öffentliche Quellen, bitte selbst prüfen – Seite ${ctx.pageNumber}'),
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
      ),
      build: (ctx) => [
        pw.Header(level: 0, text: rtPdfSafe('Recherche-Akte: ${a.topic}')),
        pw.Paragraph(
          text: rtPdfSafe(
              'Beleglage: belegt = Originalquelle, berichtet = Medien oder Lexikon, '
              'umstritten = Quellen widersprechen sich, offen = noch nicht belegt.'),
          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey800),
        ),
        for (final s in sections) ...[
          pw.Header(level: 1, text: rtPdfSafe(s.title)),
          for (final l in s.lines)
            pw.Bullet(
                text: rtPdfSafe(l), style: const pw.TextStyle(fontSize: 10)),
        ],
      ],
    ),
  );
  return doc.save();
}

Future<void> rtShareAkte(BuildContext context, RtAkte a) async {
  final bytes = await rtAktePdf(a);
  final name =
      'Recherche-Akte_${a.topic.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_')}.pdf';
  if (!context.mounted) return;
  final box = context.findRenderObject() as RenderBox?;
  await Share.shareXFiles(
    [XFile.fromData(bytes, mimeType: 'application/pdf', name: name)],
    subject: 'Recherche-Akte: ${a.topic}',
    sharePositionOrigin:
        box == null ? null : box.localToGlobal(Offset.zero) & box.size,
  );
}
