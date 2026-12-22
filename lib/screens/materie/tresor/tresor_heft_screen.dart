// „Mein Ermittlungsheft“: every marked passage and note, grouped by file.
// A tap leads back to the place; marks can be changed, deleted and saved as
// a PDF on the phone.

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:open_filex/open_filex.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/tresor/tresor_heft.dart';
import '../../../data/tresor/tresor_modell.dart';
import '../../../data/tresor/tresor_stuecke.dart';
import '../../../services/tresor_heft_service.dart';
import '../../../services/tresor_service.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../recherche_tief/akte_pdf.dart' show rtPdfSafe;
import 'tresor_bausteine.dart';
import 'tresor_markier_text.dart';
import 'tresor_raum.dart';
import 'tresor_screen.dart';
import 'tresor_stuecke_screen.dart';

String _datum(DateTime d) => '${d.day.toString().padLeft(2, '0')}.'
    '${d.month.toString().padLeft(2, '0')}.${d.year}';

/// File name of the export on day [d].
String tresorHeftDateiname(DateTime d) => 'Ermittlungsheft_${d.year}-'
    '${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}.pdf';

/// The notebook as a PDF: per file the place, the marked words, the colour
/// and the note.
Future<Uint8List> tresorHeftPdf(List<TresorMarke> marken, DateTime stand,
    {Map<String, String> titel = const {}}) {
  final doc = pw.Document(title: 'Mein Ermittlungsheft');
  final teile = tresorHeftExport(marken, titel: titel);
  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.all(40),
    footer: (ctx) => pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Text(
          rtPdfSafe('Weltenbibliothek - Tresor - Seite ${ctx.pageNumber}'),
          style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
    ),
    build: (ctx) => [
      pw.Header(level: 0, text: rtPdfSafe('Mein Ermittlungsheft')),
      pw.Paragraph(
        text: rtPdfSafe('Stand ${_datum(stand)}. ${marken.length} '
            '${marken.length == 1 ? 'Markierung' : 'Markierungen'} in '
            '${teile.length} ${teile.length == 1 ? 'Akte' : 'Akten'}. '
            'Die Stellen stammen aus den Akten des Tresors; die Notizen sind '
            'deine eigenen.'),
        style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey800),
      ),
      for (final t in teile) ...[
        pw.Header(level: 1, text: rtPdfSafe(t.key)),
        for (final z in t.value)
          pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 10),
            padding: const pw.EdgeInsets.only(left: 8),
            decoration: const pw.BoxDecoration(
                border: pw.Border(
                    left: pw.BorderSide(color: PdfColors.amber, width: 3))),
            child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(rtPdfSafe('${z.ort} - ${z.farbe}'),
                      style: const pw.TextStyle(
                          fontSize: 8, color: PdfColors.grey700)),
                  pw.SizedBox(height: 2),
                  pw.Text(rtPdfSafe('"${z.zitat}"'),
                      style: pw.TextStyle(
                          fontSize: 10, fontStyle: pw.FontStyle.italic)),
                  if (z.notiz.isNotEmpty) ...[
                    pw.SizedBox(height: 3),
                    pw.Text(rtPdfSafe('Notiz: ${z.notiz}'),
                        style: const pw.TextStyle(fontSize: 10)),
                  ],
                ]),
          ),
      ],
    ],
  ));
  return doc.save();
}

class TresorHeftScreen extends StatefulWidget {
  const TresorHeftScreen({super.key, this.akten = const [], this.service});

  /// Files known already, for their titles and to jump back.
  final List<TresorAkte> akten;
  final TresorService? service;

  @override
  State<TresorHeftScreen> createState() => _TresorHeftScreenState();
}

class _TresorHeftScreenState extends State<TresorHeftScreen> {
  TresorHeftService get _heft => TresorHeftService.instance;
  TresorService get _tresor => widget.service ?? TresorService.instance;
  bool _laedt = true;
  bool _druckt = false;

  @override
  void initState() {
    super.initState();
    unawaited(_heft.bereit().whenComplete(() {
      if (mounted) setState(() => _laedt = false);
    }));
  }

  Map<String, String> get _titel => {
        for (final a in widget.akten) a.id: a.titel,
      };

  Future<void> _neuLaden() async {
    await _heft.synchron();
  }

  Future<TresorAkte?> _akte(String id) async {
    for (final a in widget.akten) {
      if (a.id == id) return a;
    }
    try {
      for (final a in await _tresor.eintraege()) {
        if (a.id == id) return a;
      }
    } on TresorFehler {
      return null;
    }
    return null;
  }

  Future<void> _zurStelle(TresorMarke m) async {
    final messenger = ScaffoldMessenger.of(context);
    void fehlt(String text) =>
        messenger.showSnackBar(SnackBar(content: Text(text)));
    final akte = await _akte(m.akteId);
    if (!mounted) return;
    if (akte == null) {
      fehlt('Diese Akte ist gerade nicht erreichbar. Bitte prüfe dein '
          'Internet.');
      return;
    }
    switch (m.ortArt) {
      case 'stueck':
        List<TresorStueck> stuecke;
        try {
          stuecke = await _tresor.stuecke(akte.id);
        } on TresorFehler catch (e) {
          fehlt(e.text);
          return;
        }
        if (!mounted) return;
        for (final f in tresorFaecher) {
          final liste = tresorImFach(stuecke, f);
          final i = liste.indexWhere((s) => s.id == m.ortName);
          if (i >= 0) {
            verborgenGeh(context, TresorFachScreen(akte, f, stuecke, start: i));
            return;
          }
        }
        fehlt('Dieses Beweisstück gibt es in der Akte nicht mehr. Deine '
            'Markierung bleibt hier im Heft.');
      case 'kapitel':
        tresorSprung = TresorSprungZiel(akte.id, m.ort, m.start);
        verborgenGeh(
            context,
            TresorAkteScreen(akte,
                service: widget.service, stufe: TresorStufe.ganz));
      default:
        final original =
            m.ortName == 'Im Original' || m.ortName == 'Auf Deutsch';
        verborgenGeh(
            context,
            TresorAkteScreen(akte,
                service: widget.service,
                stufe: original ? TresorStufe.original : TresorStufe.kurz));
    }
  }

  Future<void> _pdf() async {
    final marken = _heft.marken;
    if (marken.isEmpty) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _druckt = true);
    try {
      final jetzt = DateTime.now();
      final bytes = await tresorHeftPdf(marken, jetzt, titel: _titel);
      final name = tresorHeftDateiname(jetzt);
      if (kIsWeb) {
        await Share.shareXFiles(
            [XFile.fromData(bytes, mimeType: 'application/pdf', name: name)]);
        return;
      }
      // Made inside the app; only the user moves it out, through the
      // system dialogs. Older exports are replaced.
      final ordner = await TresorHeftService.exportOrdner();
      if (await ordner.exists()) await ordner.delete(recursive: true);
      await ordner.create(recursive: true);
      final datei = await File('${ordner.path}/$name').writeAsBytes(bytes);
      final auf = await OpenFilex.open(datei.path, type: 'application/pdf');
      if (auf.type != ResultType.done) {
        // No PDF viewer on the phone: the share dialog can save it instead.
        await Share.shareXFiles(
            [XFile(datei.path, mimeType: 'application/pdf', name: name)],
            subject: 'Mein Ermittlungsheft');
      }
    } catch (_) {
      messenger.showSnackBar(const SnackBar(
          content: Text('Das PDF ließ sich gerade nicht erstellen. Bitte '
              'versuch es noch einmal.')));
    } finally {
      if (mounted) setState(() => _druckt = false);
    }
  }

  Future<void> _teilen() async {
    final marken = _heft.marken;
    if (marken.isEmpty) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final jetzt = DateTime.now();
      final bytes = await tresorHeftPdf(marken, jetzt, titel: _titel);
      await Share.shareXFiles([
        XFile.fromData(bytes,
            mimeType: 'application/pdf', name: tresorHeftDateiname(jetzt))
      ], subject: 'Mein Ermittlungsheft');
    } catch (_) {
      messenger.showSnackBar(const SnackBar(
          content: Text('Teilen klappt gerade nicht. Bitte versuch es noch '
              'einmal.')));
    }
  }

  void _loeschen(TresorMarke m) {
    unawaited(_heft.loeschen(m.id));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: const Text('Markierung gelöscht.'),
      action: SnackBarAction(
          label: 'Rückgängig', onPressed: () => unawaited(_heft.setzen(m))),
    ));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _heft,
        builder: (context, _) {
          final marken = _heft.marken;
          final gruppen = tresorHeftGruppen(marken, titel: _titel);
          final notizen = marken.where((m) => m.hatNotiz).length;
          return WBSubPage(
            world: WBWorld.materie,
            title: 'Mein Ermittlungsheft',
            grund: tresorGrund,
            onRefresh: _neuLaden,
            children: [
              Text(
                  marken.isEmpty
                      ? 'Noch leer'
                      : '${marken.length} '
                          '${marken.length == 1 ? 'Markierung' : 'Markierungen'}, '
                          '$notizen ${notizen == 1 ? 'Notiz' : 'Notizen'} in '
                          '${gruppen.length} ${gruppen.length == 1 ? 'Akte' : 'Akten'}',
                  style: verborgenName.copyWith(fontSize: 20)),
              const SizedBox(height: 6),
              const Text(
                  'Nur du siehst dein Heft. Es liegt auf dem Handy und '
                  'gesichert in deinem Konto.',
                  style: verborgenSub),
              if (_heft.fehler != null) ...[
                const SizedBox(height: 8),
                Row(children: [
                  const Icon(Icons.cloud_off_rounded,
                      color: tresorGelb, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text(_heft.fehler!,
                          style: verborgenSub.copyWith(color: tresorGelb))),
                ]),
              ],
              const SizedBox(height: 14),
              if (marken.isNotEmpty)
                Wrap(spacing: 10, runSpacing: 8, children: [
                  FilledButton.icon(
                    onPressed: _druckt ? null : () => unawaited(_pdf()),
                    style:
                        FilledButton.styleFrom(minimumSize: const Size(48, 48)),
                    icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
                    label: Text(
                        _druckt ? 'PDF wird erstellt …' : 'Als PDF öffnen'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => unawaited(_teilen()),
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48)),
                    icon: const Icon(Icons.share_rounded, size: 18),
                    label: const Text('Teilen oder speichern'),
                  ),
                ]),
              if (_laedt && marken.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (marken.isEmpty)
                _leer(),
              for (final g in gruppen) ...[
                TresorTitel(g.titel),
                const SizedBox(height: 6),
                for (final m in g.marken) _eintrag(m),
              ],
            ],
          );
        },
      );

  Widget _leer() => Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xB3120D08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0x55EBBE3A)),
        ),
        child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('So füllst du dein Heft', style: verborgenName),
              SizedBox(height: 8),
              Text(
                  '1. Öffne eine Akte oder ein Beweisstück.\n'
                  '2. Halte den Finger auf ein Wort und zieh die Markierung '
                  'so weit, wie du willst.\n'
                  '3. Tippe auf „Markieren“ oder auf „Notiz“.\n'
                  'Alles Markierte landet hier, nach Akten geordnet.',
                  style: verborgenText),
            ]),
      );

  Widget _eintrag(TresorMarke m) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: const Color(0xCC120D08),
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => unawaited(_zurStelle(m)),
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 12, 6, 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border(
                    left: BorderSide(
                        color: tresorMarkFarbe(m.farbe).withValues(alpha: 1),
                        width: 5)),
              ),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (m.ortTitel.isNotEmpty)
                      Text(m.ortTitel,
                          style: verborgenSub.copyWith(fontSize: 13)),
                    const SizedBox(height: 4),
                    Text('„${m.zitat}“',
                        maxLines: 6,
                        overflow: TextOverflow.ellipsis,
                        style: verborgenText.copyWith(
                            fontStyle: FontStyle.italic)),
                    if (m.hatNotiz) ...[
                      const SizedBox(height: 8),
                      Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.sticky_note_2_outlined,
                                size: 18, color: verborgenGold),
                            const SizedBox(width: 6),
                            Expanded(
                                child: Text(m.notiz,
                                    style: verborgenText.copyWith(
                                        color: const Color(0xFFF3E6C4)))),
                          ]),
                    ],
                    Row(children: [
                      Expanded(
                        child: Text(
                            m.geaendert == null ? '' : _datum(m.geaendert!),
                            style: verborgenSub.copyWith(fontSize: 12)),
                      ),
                      IconButton(
                        tooltip: 'Zur Stelle',
                        onPressed: () => unawaited(_zurStelle(m)),
                        icon: const Icon(Icons.open_in_new_rounded,
                            color: Colors.white70, size: 20),
                      ),
                      IconButton(
                        tooltip: 'Farbe und Notiz ändern',
                        onPressed: () =>
                            unawaited(zeigeTresorMarke(context, m)),
                        icon: const Icon(Icons.edit_note_rounded,
                            color: Colors.white70),
                      ),
                      IconButton(
                        tooltip: 'Löschen',
                        onPressed: () => _loeschen(m),
                        icon: const Icon(Icons.delete_outline_rounded,
                            color: Colors.white70, size: 20),
                      ),
                    ]),
                  ]),
            ),
          ),
        ),
      );
}
