// Werkstatt: Detailansicht eines Auftrags.
//
// Zeigt Fortschritt in Prozent, die Schritte zum Abhaken, das Tagebuch live,
// Fragen zum Antippen, den Bericht (vorher, jetzt, Wuensche) und die Aktionen
// "Live bringen", "Nachbessern", "Abbrechen" und "Rueckgaengig". Nichts geht
// ohne Knopfdruck live. Die Daten kommen ueber [WerkstattApi], damit die
// Ansicht ohne Netz getestet und abgebildet werden kann.
import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../services/godmode_service.dart';
import '../wb/wb_box_decoration.dart';
import 'werkstatt_bericht.dart';
import 'werkstatt_live.dart';

/// Schnittstelle zum Worker (austauschbar fuer Tests).
abstract class WerkstattApi {
  Future<WerkstattVerlauf?> verlauf(String id, {int nach});
  Future<WerkstattErgebnis> nachricht(String id, String text);
  Future<WerkstattErgebnis> frage(String id, String text);
  Future<WerkstattErgebnis> teilen(String id, List<WerkstattFrage> answers,
      {String note});
  Future<WerkstattErgebnis> regel(String id, bool ja);
  Future<WerkstattErgebnis> answer(String id, List<WerkstattFrage> answers,
      {String note});
  Future<WerkstattErgebnis> followup(String id, String text,
      {List<String> images});
  Future<WerkstattErgebnis> goLive(String id);
  Future<WerkstattErgebnis> cancel(String id);
  Future<WerkstattErgebnis> revert(String id);
  Future<WerkstattErgebnis> retry(String id);
  Future<Uint8List?> loadImage(String path);
  Future<String?> uploadImage(Uint8List bytes, String mime);
}

/// Echte Anbindung ueber [GodModeService].
class GodModeWerkstattApi implements WerkstattApi {
  const GodModeWerkstattApi();

  @override
  Future<WerkstattVerlauf?> verlauf(String id, {int nach = 0}) =>
      GodModeService.verlauf(id, nach: nach);

  @override
  Future<WerkstattErgebnis> nachricht(String id, String text) =>
      GodModeService.nachricht(id, text);

  @override
  Future<WerkstattErgebnis> frage(String id, String text) =>
      GodModeService.frage(id, text);

  @override
  Future<WerkstattErgebnis> teilen(String id, List<WerkstattFrage> answers,
          {String note = ''}) =>
      GodModeService.teilen(id, answers, note: note);

  @override
  Future<WerkstattErgebnis> regel(String id, bool ja) =>
      GodModeService.regel(id, ja);

  @override
  Future<WerkstattErgebnis> answer(String id, List<WerkstattFrage> answers,
          {String note = ''}) =>
      GodModeService.answer(id, answers, note: note);

  @override
  Future<WerkstattErgebnis> followup(String id, String text,
          {List<String> images = const []}) =>
      GodModeService.followup(id, text, images: images);

  @override
  Future<WerkstattErgebnis> goLive(String id) => GodModeService.goLive(id);

  @override
  Future<WerkstattErgebnis> cancel(String id) => GodModeService.cancel(id);

  @override
  Future<WerkstattErgebnis> revert(String id) => GodModeService.revert(id);

  @override
  Future<WerkstattErgebnis> retry(String id) async {
    final r = await GodModeService.retryRequest(id);
    return WerkstattErgebnis(r.success, r.message);
  }

  @override
  Future<Uint8List?> loadImage(String path) => GodModeService.loadImage(path);

  @override
  Future<String?> uploadImage(Uint8List bytes, String mime) =>
      GodModeService.uploadImage(bytes, mime);
}

/// Status in Alltagssprache.
String werkstattStatusLabel(String s) {
  switch (s) {
    case 'queued':
    case 'issue_created':
      return 'Beauftragt';
    case 'planning':
      return 'Plant';
    case 'awaiting_answers':
      return 'Wartet auf dich';
    case 'building':
      return 'Baut';
    case 'checking':
      return 'Prüft';
    case 'paused':
      return 'Pause';
    case 'ready':
    case 'pr_open':
      return 'Vorschau bereit';
    case 'merged':
      return 'Live';
    case 'failed':
      return 'Fehlgeschlagen';
    case 'rejected':
      return 'Abgelehnt';
    case 'cancelled':
      return 'Abgebrochen';
    case 'reverted':
      return 'Rückgängig';
    default:
      return 'Wartend';
  }
}

/// Ruhige Statusfarbe (Gold fuer Arbeit, Gruen fuer fertig, Rot fuer Fehler).
Color werkstattStatusColor(String s, Color accent) {
  switch (s) {
    case 'ready':
    case 'pr_open':
    case 'merged':
      return const Color(0xFF8DC48A);
    case 'failed':
    case 'rejected':
      return const Color(0xFFE38B7C);
    case 'awaiting_answers':
      return const Color(0xFFF2C66D);
    case 'cancelled':
    case 'reverted':
      return Colors.white54;
    default:
      return accent;
  }
}

class WerkstattAuftragAnsicht extends StatefulWidget {
  final GodModeRequest request;
  final WerkstattApi api;
  final Color accent;
  final ScrollController? scrollController;
  final void Function(String url)? onOpenUrl;
  final VoidCallback? onEdit;
  final VoidCallback? onChanged;

  /// Abstand fuer das Nachladen, solange Claude arbeitet.
  final Duration pollEvery;

  const WerkstattAuftragAnsicht({
    super.key,
    required this.request,
    this.api = const GodModeWerkstattApi(),
    this.accent = const Color(0xFFE9B91C),
    this.scrollController,
    this.onOpenUrl,
    this.onEdit,
    this.onChanged,
    this.pollEvery = const Duration(seconds: 3),
  });

  @override
  State<WerkstattAuftragAnsicht> createState() =>
      _WerkstattAuftragAnsichtState();
}

class _WerkstattAuftragAnsichtState extends State<WerkstattAuftragAnsicht> {
  late GodModeRequest _r;
  Timer? _poll;
  bool _busy = false;
  String? _meldung;
  bool _meldungOk = true;
  final List<TextEditingController> _antworten = [];
  final TextEditingController _hinweis = TextEditingController();
  final TextEditingController _nachbessern = TextEditingController();
  bool _nachbessernOffen = false;
  final List<String> _neueBilder = [];
  final Map<String, Future<Uint8List?>> _bildCache = {};
  final TextEditingController _schreiben = TextEditingController();
  final List<WerkstattEreignis> _events = [];

  /// Fragen, auf die eine eigene Antwort geschrieben wird.
  final Set<int> _eigene = {};
  int _takt = 0;
  bool _laedt = false;

  @override
  void initState() {
    super.initState();
    _r = widget.request;
    _fragenUebernehmen();
    _pollSteuern();
    _neuLaden();
  }

  @override
  void dispose() {
    _schreiben.dispose();
    _poll?.cancel();
    for (final c in _antworten) {
      c.dispose();
    }
    _hinweis.dispose();
    _nachbessern.dispose();
    super.dispose();
  }

  void _fragenUebernehmen() {
    for (final c in _antworten) {
      c.dispose();
    }
    _eigene.clear();
    _antworten
      ..clear()
      ..addAll(
          _r.questions.map((q) => TextEditingController(text: q.vorschlag)));
  }

  /// Eine Frage ist gestellt, die Antwort steht noch aus.
  bool get _antwortOffen {
    for (final e in _events.reversed) {
      if (e.kind == 'antwort') return false;
      if (e.kind == 'frage') {
        final w = e.wann;
        return w == null ||
            DateTime.now().difference(w) < const Duration(minutes: 20);
      }
    }
    return false;
  }

  /// Solange Claude arbeitet, kommt alle paar Sekunden Neues. Sonst nur ab und
  /// zu, zum Beispiel waehrend einer Pause oder bis das Update verteilt ist.
  void _pollSteuern() {
    if (_r.isRunning ||
        _r.isPaused ||
        _r.waitsForAnswers ||
        _r.wirdVerteilt ||
        _antwortOffen) {
      _poll ??= Timer.periodic(widget.pollEvery, (_) {
        _takt++;
        if (_r.isRunning || _antwortOffen || _takt % 10 == 0) _neuLaden();
      });
    } else {
      _poll?.cancel();
      _poll = null;
    }
  }

  Future<void> _neuLaden() async {
    if (_laedt) return;
    _laedt = true;
    // Eine eigene Nachricht wird erst spaeter als gelesen markiert, darum
    // holt der Abruf ab der ersten ungelesenen Zeile alles noch einmal.
    var ab = _events.isEmpty ? 0 : _events.last.id;
    // Nur die letzten 100 Zeilen, ein Abruf liefert hoechstens 200.
    for (final e
        in _events.skip(_events.length > 100 ? _events.length - 100 : 0)) {
      if (e.vonMir && !e.gelesen) {
        ab = e.id > 1 ? e.id - 1 : 0;
        break;
      }
    }
    final WerkstattVerlauf? v;
    try {
      v = await widget.api.verlauf(_r.id, nach: ab);
    } finally {
      _laedt = false;
    }
    if (!mounted || v == null) return;
    final fresh = v.request;
    final neu = v.events;
    final statusNeu = fresh.status != _r.status;
    final fragenNeu = statusNeu ||
        fresh.questions.map((q) => q.frage).join('|') !=
            _r.questions.map((q) => q.frage).join('|');
    setState(() {
      _r = fresh;
      if (fragenNeu) _fragenUebernehmen();
      final ids = neu.map((e) => e.id).toSet();
      _events
        ..removeWhere((e) => ids.contains(e.id))
        ..addAll(neu)
        ..sort((a, b) => a.id.compareTo(b.id));
    });
    if (statusNeu) widget.onChanged?.call();
    _pollSteuern();
  }

  Future<void> _absenden() async {
    final text = _schreiben.text.trim();
    if (text.length < 2) return;
    await _ausfuehren(() => _r.isRunning
        ? widget.api.nachricht(_r.id, text)
        : widget.api.frage(_r.id, text));
    if (mounted && _meldungOk) _schreiben.clear();
  }

  Future<void> _ausfuehren(Future<WerkstattErgebnis> Function() fn) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _meldung = null;
    });
    final res = await fn();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _meldung = res.message;
      _meldungOk = res.ok;
    });
    if (res.ok) {
      widget.onChanged?.call();
      await _neuLaden();
    }
  }

  Future<bool> _bestaetigen(String titel, String text, String ja) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1B1714),
        title: Text(titel, style: const TextStyle(color: Colors.white)),
        content: Text(text,
            style: const TextStyle(color: Colors.white70, height: 1.4)),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Zurück')),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
                backgroundColor: widget.accent,
                foregroundColor: const Color(0xFF1A1408)),
            child: Text(ja),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _bildAnhaengen() async {
    try {
      final file = await ImagePicker().pickImage(
          source: ImageSource.gallery, maxWidth: 1800, imageQuality: 85);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      final name = file.name.toLowerCase();
      final mime = name.endsWith('.png')
          ? 'image/png'
          : (name.endsWith('.webp') ? 'image/webp' : 'image/jpeg');
      setState(() => _busy = true);
      final path = await widget.api.uploadImage(bytes, mime);
      if (!mounted) return;
      setState(() {
        _busy = false;
        if (path != null) {
          _neueBilder.add(path);
          _meldung = null;
        } else {
          _meldung = 'Bild konnte nicht hochgeladen werden (höchstens 3,5 MB).';
          _meldungOk = false;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _meldung = 'Bild konnte nicht geöffnet werden.';
        _meldungOk = false;
      });
    }
  }

  // ─────────────── Aufbau ───────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final r = _r;
    return ListView(
      controller: widget.scrollController,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
      children: [
        Center(
          child: Container(
            width: 38,
            height: 4,
            margin: const EdgeInsets.only(bottom: 14),
            decoration: WBBoxDecoration(
                color: Colors.white24, borderRadius: BorderRadius.circular(2)),
          ),
        ),
        _kopf(r),
        const SizedBox(height: 16),
        _fortschritt(r),
        if (_meldung != null) ...[
          const SizedBox(height: 12),
          _hinweisBox(_meldung!, ok: _meldungOk),
        ],
        if (r.waitsForAnswers) ...[
          const SizedBox(height: 20),
          ..._planUndFragen(r),
        ],
        if (r.steps.isNotEmpty && !r.waitsForAnswers && !r.isLive) ...[
          const SizedBox(height: 20),
          _abschnitt('SCHRITTE, '
              '${r.steps.where((s) => s.fertig).length} VON ${r.steps.length} FERTIG'),
          const SizedBox(height: 6),
          WerkstattSchritte(steps: r.steps, accent: widget.accent),
        ],
        if (r.changes.isNotEmpty && !r.isRunning) ...[
          const SizedBox(height: 20),
          _abschnitt('DAS HAT SICH GEÄNDERT'),
          const SizedBox(height: 8),
          WerkstattAenderungen(
              changes: r.changes,
              shots: r.shots,
              accent: widget.accent,
              bild: _bild,
              gross: _bildGross),
        ],
        if (r.wishes.isNotEmpty && !r.isRunning && !r.waitsForAnswers) ...[
          const SizedBox(height: 12),
          _abschnitt('DEINE WÜNSCHE'),
          const SizedBox(height: 4),
          WerkstattWuensche(
              wishes: r.wishes,
              shots: r.shots,
              accent: widget.accent,
              gross: _bildGross),
        ],
        if (r.shots.any((s) => !s.vorher)) ...[
          const SizedBox(height: 20),
          _abschnitt('ALLE BILDER'),
          const SizedBox(height: 8),
          _vorschau(r.shots.where((s) => !s.vorher).toList()),
        ],
        if (r.isFailed && (r.error ?? '').isNotEmpty) ...[
          const SizedBox(height: 16),
          _hinweisBox(_fehlerText(r.error!), ok: false),
        ],
        if (r.ruleSuggestion != null) ...[
          const SizedBox(height: 20),
          _regelKarte(r.ruleSuggestion!),
        ],
        const SizedBox(height: 20),
        ..._aktionen(r),
        if (_nachbessernOffen) ...[
          const SizedBox(height: 14),
          _nachbessernFeld(),
        ],
        if (_events.isNotEmpty) ...[
          const SizedBox(height: 22),
          _abschnitt(r.isRunning ? 'LIVE' : 'WAS BISHER GESCHAH'),
          const SizedBox(height: 4),
          WerkstattTagebuch(
              events: _events,
              laeuft: r.isRunning,
              accent: widget.accent,
              bild: _bild,
              gross: _bildGross),
        ],
        if (_kannSchreiben(r)) ...[
          const SizedBox(height: 12),
          _schreibfeld(r),
        ],
        const SizedBox(height: 22),
        _abschnitt('AUFTRAG'),
        const SizedBox(height: 6),
        SelectableText(
          r.description.isEmpty ? r.title : r.description,
          style:
              const TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
        ),
        if (r.answers.isNotEmpty) ...[
          const SizedBox(height: 18),
          _abschnitt('DEINE ANTWORTEN'),
          const SizedBox(height: 6),
          ...r.answers.map((a) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text('${a.frage}\nAntwort: ${a.antwort}',
                    style: const TextStyle(
                        color: Colors.white60, fontSize: 12.5, height: 1.45)),
              )),
        ],
        if (!r.waitsForAnswers && (r.plan ?? '').isNotEmpty) ...[
          const SizedBox(height: 10),
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: Material(
              type: MaterialType.transparency,
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                iconColor: widget.accent,
                collapsedIconColor: Colors.white38,
                title: _abschnitt('PLAN'),
                children: [_planText(r.plan!)],
              ),
            ),
          ),
        ],
        if (r.checks.isNotEmpty)
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: Material(
              type: MaterialType.transparency,
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                iconColor: widget.accent,
                collapsedIconColor: Colors.white38,
                title: _abschnitt('PRÜFUNGEN'),
                subtitle: Text(
                    r.checks.every((c) => c.ok || c.skipped)
                        ? 'Alles in Ordnung'
                        : 'Nicht alles in Ordnung',
                    style:
                        const TextStyle(color: Colors.white54, fontSize: 12)),
                children: r.checks.map(_pruefung).toList(),
              ),
            ),
          ),
        const SizedBox(height: 14),
        _links(r),
      ],
    );
  }

  Widget _kopf(GodModeRequest r) {
    final col = werkstattStatusColor(r.status, widget.accent);
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(r.title,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  height: 1.3)),
          const SizedBox(height: 4),
          Text(r.isTool ? 'Inhalt oder Werkzeug' : 'App-Änderung',
              style: const TextStyle(color: Colors.white60, fontSize: 12)),
        ]),
      ),
      const SizedBox(width: 10),
      Semantics(
        label: 'Status ${werkstattStatusLabel(r.status)}',
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: WBBoxDecoration(
            color: col.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: col.withValues(alpha: 0.35)),
          ),
          child: Text(werkstattStatusLabel(r.status),
              style: TextStyle(
                  color: col, fontSize: 12, fontWeight: FontWeight.w700)),
        ),
      ),
    ]);
  }

  Widget _fortschritt(GodModeRequest r) {
    final p = r.isLive || r.isReady ? 100 : r.progress;
    final col = werkstattStatusColor(r.status, widget.accent);
    final schritt = (r.step ?? '').isNotEmpty
        ? r.step!
        : switch (r.status) {
            'paused' => 'Geht später von selbst weiter',
            'merged' => 'In der App angekommen, sobald du sie neu öffnest',
            'ready' => 'Fertig gebaut, sieh dir die Vorschau an',
            'awaiting_answers' => 'Claude braucht deine Antwort',
            'failed' => 'Hat nicht geklappt',
            'cancelled' || 'rejected' => 'Von dir beendet',
            'reverted' => 'Der alte Stand ist wieder da',
            _ => r.isRunning ? 'Claude arbeitet …' : 'Wartet auf den Start',
          };
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: WBBoxDecoration(
        color: Colors.white.withValues(alpha: 0.035),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('$p %',
              style: TextStyle(
                  color: col,
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  height: 1)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(schritt,
                style: const TextStyle(
                    color: Colors.white70, fontSize: 12.5, height: 1.35)),
          ),
        ]),
        const SizedBox(height: 10),
        Semantics(
          label: 'Fortschritt $p Prozent',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: p / 100,
              minHeight: 5,
              backgroundColor: Colors.white.withValues(alpha: 0.07),
              valueColor: AlwaysStoppedAnimation<Color>(col),
            ),
          ),
        ),
        if (r.isRunning) ...[
          const SizedBox(height: 8),
          const Text(
              'Du kannst die App schließen. Claude arbeitet weiter und '
              'schreibt dir aufs Handy, wenn er dich braucht.',
              style:
                  TextStyle(color: Colors.white54, fontSize: 12, height: 1.4)),
        ],
      ]),
    );
  }

  List<Widget> _planUndFragen(GodModeRequest r) {
    final fragen = r.questions;
    return [
      if ((r.plan ?? '').isNotEmpty) ...[
        _abschnitt('DAS HAT CLAUDE VOR'),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: WBBoxDecoration(
            color: Colors.white.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          ),
          child: _planText(r.plan!),
        ),
        const SizedBox(height: 18),
      ],
      if (fragen.isNotEmpty) ...[
        _abschnitt('FRAGEN AN DICH'),
        const SizedBox(height: 4),
        Text(
            r.wartetLive
                ? 'Claude wartet noch bis ${werkstattUhr(r.warteBis)} Uhr und '
                    'macht dann sofort weiter. Später antworten geht auch.'
                : 'Sein Vorschlag ist schon ausgewählt. Du kannst ihn ändern.',
            style: const TextStyle(
                color: Colors.white54, fontSize: 12, height: 1.4)),
        const SizedBox(height: 10),
        for (var i = 0; i < fragen.length && i < _antworten.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${i + 1}. ${fragen[i].frage}',
                  style: const TextStyle(
                      color: Colors.white, fontSize: 13.5, height: 1.4)),
              const SizedBox(height: 6),
              _antwortWahl(i, fragen[i]),
            ]),
          ),
      ],
      TextField(
        controller: _hinweis,
        minLines: 1,
        maxLines: 4,
        maxLength: 2000,
        style: const TextStyle(color: Colors.white, fontSize: 13),
        decoration: _feld('Noch etwas dazu? (freiwillig)'),
      ),
      const SizedBox(height: 6),
      if (r.parts.length >= 2) ...[
        _teileListe(r.parts),
        const SizedBox(height: 12),
        _breiterKnopf(
            'In ${r.parts.length} Teilen bauen',
            () => widget.api
                .teilen(_r.id, _gegeben(fragen), note: _hinweis.text)),
        const SizedBox(height: 8),
        _breiterKnopf('Alles auf einmal bauen', _freigeben, haupt: false),
      ] else
        _breiterKnopf(r.wartetLive ? 'Antwort senden' : 'Freigeben und bauen',
            _freigeben),
    ];
  }

  Future<WerkstattErgebnis> _freigeben() =>
      widget.api.answer(_r.id, _gegeben(_r.questions), note: _hinweis.text);

  List<WerkstattFrage> _gegeben(List<WerkstattFrage> fragen) => [
        for (var i = 0; i < fragen.length && i < _antworten.length; i++)
          if (_antworten[i].text.trim().isNotEmpty)
            WerkstattFrage(
                frage: fragen[i].frage, antwort: _antworten[i].text.trim()),
      ];

  Widget _breiterKnopf(String text, Future<WerkstattErgebnis> Function() fn,
      {bool haupt = true}) {
    final onTap = _busy ? null : () => _ausfuehren(fn);
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: haupt
          ? FilledButton.icon(
              onPressed: onTap,
              icon:
                  _busy ? _lader() : const Icon(Icons.check_rounded, size: 18),
              label: Text(text),
              style: FilledButton.styleFrom(
                  backgroundColor: widget.accent,
                  foregroundColor: const Color(0xFF1A1408)))
          : OutlinedButton(
              onPressed: onTap,
              style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side:
                      BorderSide(color: widget.accent.withValues(alpha: 0.45))),
              child: Text(text)),
    );
  }

  /// Fertige Antworten zum Antippen, dazu immer "Etwas anderes".
  Widget _antwortWahl(int i, WerkstattFrage f) {
    final feld = TextField(
      controller: _antworten[i],
      minLines: 1,
      maxLines: 4,
      maxLength: 1000,
      style: const TextStyle(color: Colors.white, fontSize: 13),
      decoration: _feld('Deine Antwort'),
    );
    if (f.optionen.isEmpty) return feld;
    final eigene = _eigene.contains(i);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final o in f.optionen)
        _wahlZeile(o, !eigene && _antworten[i].text == o, () {
          setState(() {
            _eigene.remove(i);
            _antworten[i].text = o;
          });
        }, vorschlag: o == f.vorschlag),
      _wahlZeile('Etwas anderes', eigene, () {
        if (eigene) return;
        setState(() {
          _eigene.add(i);
          _antworten[i].clear();
        });
      }),
      if (eigene) ...[const SizedBox(height: 6), feld],
    ]);
  }

  Widget _wahlZeile(String text, bool an, VoidCallback onTap,
          {bool vorschlag = false}) =>
      Semantics(
        button: true,
        selected: an,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: WBBoxDecoration(
              color: an
                  ? widget.accent.withValues(alpha: 0.12)
                  : Colors.white.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: an
                      ? widget.accent.withValues(alpha: 0.7)
                      : Colors.white12),
            ),
            child: Row(children: [
              Icon(
                  an
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked_rounded,
                  size: 18,
                  color: an ? widget.accent : Colors.white38),
              const SizedBox(width: 10),
              Expanded(
                  child: Text(text,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 13.5, height: 1.35))),
              if (vorschlag) ...[
                const SizedBox(width: 8),
                Text('Vorschlag',
                    style: TextStyle(color: widget.accent, fontSize: 12)),
              ],
            ]),
          ),
        ),
      );

  Widget _teileListe(List<WerkstattTeil> teile) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _abschnitt('IN TEILEN BAUEN'),
        const SizedBox(height: 4),
        const Text(
            'Der Auftrag ist groß, darum schlägt Claude Teile vor. Du siehst '
            'jeden Teil einzeln an und bringst ihn einzeln live.',
            style:
                TextStyle(color: Colors.white54, fontSize: 12, height: 1.45)),
        const SizedBox(height: 8),
        for (var i = 0; i < teile.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Text('Teil ${i + 1}: ${teile[i].titel}',
                style: const TextStyle(
                    color: Colors.white, fontSize: 13, height: 1.4)),
          ),
      ]);

  Widget _regelKarte(String regel) => Container(
        padding: const EdgeInsets.all(14),
        decoration: WBBoxDecoration(
          color: widget.accent.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: widget.accent.withValues(alpha: 0.25)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _abschnitt('SOLL CLAUDE SICH DAS MERKEN?'),
          const SizedBox(height: 6),
          Text(regel,
              style: const TextStyle(
                  color: Colors.white, fontSize: 13.5, height: 1.45)),
          const SizedBox(height: 10),
          Wrap(spacing: 10, runSpacing: 8, children: [
            _hauptKnopf('Ja, immer so', Icons.check_rounded,
                () => _ausfuehren(() => widget.api.regel(_r.id, true))),
            _nebenKnopf('Nein, nur hier', Icons.close_rounded,
                () => _ausfuehren(() => widget.api.regel(_r.id, false))),
          ]),
        ]),
      );

  /// Waehrend des Baus liest Claude mit, danach beantwortet er Fragen. Solange
  /// er auf eine Antwort wartet, ist das Antwortfeld oben der richtige Ort.
  bool _kannSchreiben(GodModeRequest r) =>
      r.issueNumber != null &&
      !r.wartetLive &&
      !const {'queued', 'issue_created', 'rejected'}.contains(r.status);

  Widget _schreibfeld(GodModeRequest r) {
    final String hinweis;
    if (r.isRunning) {
      hinweis = 'Er liest es zwischen zwei Arbeitsschritten.';
    } else if (_antwortOffen) {
      hinweis = 'Claude sieht nach. Das dauert ein bis drei Minuten.';
    } else {
      hinweis = 'Eine Frage ändert nichts an der App.';
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: TextField(
            controller: _schreiben,
            minLines: 1,
            maxLines: 5,
            style: const TextStyle(color: Colors.white, fontSize: 13.5),
            decoration: _feld(r.isRunning
                ? 'Schreib Claude etwas dazu'
                : 'Frag Claude etwas dazu'),
          ),
        ),
        const SizedBox(width: 6),
        IconButton(
          tooltip: 'Senden',
          onPressed: _busy ? null : _absenden,
          icon: const Icon(Icons.send_rounded, size: 20),
          color: widget.accent,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        ),
      ]),
      const SizedBox(height: 4),
      Text(hinweis,
          style: const TextStyle(color: Colors.white54, fontSize: 12)),
    ]);
  }

  Widget _planText(String md) {
    final zeilen = md.split('\n');
    final kinder = <Widget>[];
    for (final roh in zeilen) {
      final z = roh.trimRight();
      if (z.trim().isEmpty) {
        kinder.add(const SizedBox(height: 6));
      } else if (z.startsWith('#')) {
        kinder.add(Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 2),
          child: Text(z.replaceFirst(RegExp(r'^#+\s*'), ''),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700)),
        ));
      } else if (RegExp(r'^\s*([-*]|\d+\.)\s+').hasMatch(z)) {
        final text = z.replaceFirst(RegExp(r'^\s*([-*]|\d+\.)\s+'), '');
        kinder.add(Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 3),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('•  ', style: TextStyle(color: widget.accent, fontSize: 13)),
            Expanded(
                child: Text(text.replaceAll('**', '').replaceAll('`', ''),
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 12.5, height: 1.45))),
          ]),
        ));
      } else {
        kinder.add(Text(z.replaceAll('**', '').replaceAll('`', ''),
            style: const TextStyle(
                color: Colors.white70, fontSize: 12.5, height: 1.45)));
      }
    }
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: kinder);
  }

  Widget _vorschau(List<WerkstattBild> shots) {
    return SizedBox(
      height: 230,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: shots.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (ctx, i) {
          final s = shots[i];
          return Semantics(
            button: true,
            label: 'Vorschaubild ${s.name}, groß ansehen',
            child: GestureDetector(
              onTap: () => _bildGross(s),
              child: SizedBox(
                width: 120,
                child: Column(children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: _bild(s.path, BoxFit.cover),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(s.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(color: Colors.white54, fontSize: 12)),
                ]),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _bild(String path, BoxFit fit) {
    final f = _bildCache.putIfAbsent(path, () => widget.api.loadImage(path));
    return FutureBuilder<Uint8List?>(
      future: f,
      builder: (ctx, snap) {
        final data = snap.data;
        if (data != null) {
          return Image.memory(data, fit: fit, gaplessPlayback: true);
        }
        return Container(
          color: Colors.white.withValues(alpha: 0.04),
          alignment: Alignment.center,
          child: snap.connectionState == ConnectionState.done
              ? const Icon(Icons.image_not_supported_outlined,
                  color: Colors.white24)
              : _lader(),
        );
      },
    );
  }

  void _bildGross(WerkstattBild s) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(12),
        child: Stack(children: [
          InteractiveViewer(maxScale: 4, child: _bild(s.path, BoxFit.contain)),
          Positioned(
            right: 4,
            top: 4,
            child: IconButton(
              tooltip: 'Schließen',
              icon: const Icon(Icons.close_rounded, color: Colors.white70),
              onPressed: () => Navigator.of(ctx).pop(),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _pruefung(WerkstattCheck c) {
    final IconData icon;
    final Color col;
    if (c.ok) {
      icon = Icons.check_circle_rounded;
      col = const Color(0xFF8DC48A);
    } else if (c.skipped) {
      icon = Icons.remove_circle_outline;
      col = Colors.white38;
    } else {
      icon = Icons.cancel_rounded;
      col = const Color(0xFFE38B7C);
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Icon(icon, size: 17, color: col),
        const SizedBox(width: 10),
        Expanded(
            child: Text(c.label,
                style: const TextStyle(color: Colors.white70, fontSize: 13))),
        Text(c.ok ? 'in Ordnung' : (c.skipped ? 'nicht nötig' : 'Fehler'),
            style: TextStyle(color: col, fontSize: 12)),
      ]),
    );
  }

  List<Widget> _aktionen(GodModeRequest r) {
    final knoepfe = <Widget>[];
    if (r.isReady) {
      knoepfe.add(_hauptKnopf(
        'Live bringen',
        Icons.rocket_launch_rounded,
        () async {
          if (await _bestaetigen(
              'Live bringen?',
              'Die Änderung geht an alle Nutzer. Du kannst sie danach mit '
                  '„Rückgängig“ zurücknehmen.',
              'Live bringen')) {
            await _ausfuehren(() => widget.api.goLive(_r.id));
          }
        },
      ));
      knoepfe.add(_nebenKnopf('Nachbessern', Icons.edit_note_rounded,
          () => setState(() => _nachbessernOffen = !_nachbessernOffen)));
    } else if (r.isRunning || r.waitsForAnswers || r.isPaused) {
      if (r.isPaused) {
        // Ohne Uhrzeit wartet der Auftrag auf den vorigen Teil.
        knoepfe.add(_hauptKnopf(
            r.resumeAt != null ? 'Jetzt weitermachen' : 'Jetzt schon bauen',
            Icons.refresh_rounded,
            () => _ausfuehren(() => widget.api.retry(_r.id))));
      }
      knoepfe
          .add(_nebenKnopf('Abbrechen', Icons.stop_circle_outlined, () async {
        if (await _bestaetigen(
            'Auftrag abbrechen?',
            'Claude hört auf. Mit „Nachbessern“ geht es später weiter.',
            'Abbrechen')) {
          await _ausfuehren(() => widget.api.cancel(_r.id));
        }
      }));
    } else if (r.isLive) {
      knoepfe
          .add(_nebenKnopf('Rückgängig machen', Icons.undo_rounded, () async {
        if (await _bestaetigen(
            'Rückgängig machen?',
            'Die Änderung wird bei allen Nutzern zurückgenommen.',
            'Rückgängig')) {
          await _ausfuehren(() => widget.api.revert(_r.id));
        }
      }));
    } else if (r.isFailed || r.status == 'cancelled') {
      knoepfe.add(_hauptKnopf('Nochmal', Icons.refresh_rounded,
          () => _ausfuehren(() => widget.api.retry(_r.id))));
      knoepfe.add(_nebenKnopf('Nachbessern', Icons.edit_note_rounded,
          () => setState(() => _nachbessernOffen = !_nachbessernOffen)));
      if (widget.onEdit != null) {
        knoepfe.add(_nebenKnopf('Neu formulieren', Icons.edit_rounded,
            () => widget.onEdit!.call()));
      }
    }
    if (knoepfe.isEmpty) return const [];
    return [
      Wrap(spacing: 10, runSpacing: 10, children: knoepfe),
      if (r.isLive) ...[
        const SizedBox(height: 10),
        const Text(
            'Bildschirm-Änderungen kommen beim nächsten App-Start an. '
            'Änderungen an Android selbst brauchen eine neue App-Version.',
            style: TextStyle(color: Colors.white60, fontSize: 12, height: 1.4)),
      ],
    ];
  }

  Widget _nachbessernFeld() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: WBBoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: widget.accent.withValues(alpha: 0.25)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        TextField(
          controller: _nachbessern,
          minLines: 2,
          maxLines: 6,
          maxLength: 3000,
          autofocus: true,
          style: const TextStyle(color: Colors.white, fontSize: 13),
          decoration: _feld('Was soll anders werden?'),
        ),
        if (_neueBilder.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text('${_neueBilder.length} Bild(er) angehängt',
                style: TextStyle(color: widget.accent, fontSize: 12)),
          ),
        Row(children: [
          TextButton.icon(
            onPressed: _busy || _neueBilder.length >= 6 ? null : _bildAnhaengen,
            icon: const Icon(Icons.add_photo_alternate, size: 18),
            label: const Text('Bild anhängen'),
            style: TextButton.styleFrom(foregroundColor: Colors.white70),
          ),
          const Spacer(),
          FilledButton(
            onPressed: _busy
                ? null
                : () async {
                    final t = _nachbessern.text.trim();
                    if (t.length < 3) {
                      setState(() {
                        _meldung =
                            'Bitte kurz beschreiben, was anders werden soll.';
                        _meldungOk = false;
                      });
                      return;
                    }
                    await _ausfuehren(() => widget.api
                        .followup(_r.id, t, images: List.of(_neueBilder)));
                    if (mounted && _meldungOk) {
                      setState(() {
                        _nachbessern.clear();
                        _neueBilder.clear();
                        _nachbessernOffen = false;
                      });
                    }
                  },
            style: FilledButton.styleFrom(
                backgroundColor: widget.accent,
                foregroundColor: const Color(0xFF1A1408)),
            child: const Text('Senden'),
          ),
        ]),
      ]),
    );
  }

  Widget _links(GodModeRequest r) {
    final open = widget.onOpenUrl;
    if (open == null || (r.issueUrl == null && r.prUrl == null)) {
      return const SizedBox.shrink();
    }
    return Wrap(spacing: 8, runSpacing: 8, children: [
      if (r.issueUrl != null)
        _chip('Auftrag #${r.issueNumber ?? '?'}', () => open(r.issueUrl!)),
      if (r.prUrl != null)
        _chip('Änderung #${r.prNumber ?? '?'}', () => open(r.prUrl!)),
    ]);
  }

  // ─────────────── Bausteine ────────────────────────────────────────

  Widget _hauptKnopf(String text, IconData icon, VoidCallback onTap) =>
      SizedBox(
        height: 46,
        child: FilledButton.icon(
          onPressed: _busy ? null : onTap,
          icon: _busy ? _lader() : Icon(icon, size: 18),
          label: Text(text),
          style: FilledButton.styleFrom(
              backgroundColor: widget.accent,
              foregroundColor: const Color(0xFF1A1408)),
        ),
      );

  Widget _nebenKnopf(String text, IconData icon, VoidCallback onTap) =>
      SizedBox(
        height: 46,
        child: OutlinedButton.icon(
          onPressed: _busy ? null : onTap,
          icon: Icon(icon, size: 18),
          label: Text(text),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            side: BorderSide(color: widget.accent.withValues(alpha: 0.45)),
          ),
        ),
      );

  Widget _chip(String text, VoidCallback onTap) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Container(
              constraints: const BoxConstraints(minHeight: 36),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: WBBoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white12),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.open_in_new_rounded,
                    size: 13, color: Colors.white54),
                const SizedBox(width: 6),
                Text(text,
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 12)),
              ]),
            )),
      );

  Widget _abschnitt(String text) => Text(text,
      style: TextStyle(
          color: widget.accent,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.3));

  Widget _hinweisBox(String text, {required bool ok}) {
    final col = ok ? const Color(0xFF8DC48A) : const Color(0xFFE38B7C);
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: WBBoxDecoration(
        color: col.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: col.withValues(alpha: 0.3)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(
            ok
                ? Icons.check_circle_outline_rounded
                : Icons.error_outline_rounded,
            size: 16,
            color: col),
        const SizedBox(width: 8),
        Expanded(
            child: Text(text,
                style: TextStyle(color: col, fontSize: 12.5, height: 1.4))),
      ]),
    );
  }

  String _fehlerText(String raw) {
    switch (raw) {
      case 'verify_gate_red':
        return 'Eine Prüfung war rot. Tippe „Nochmal“ oder „Nachbessern“.';
      case 'no_pr_created':
        return 'Claude hat keine Änderung erzeugt. Bitte den Auftrag genauer beschreiben.';
      default:
        return raw;
    }
  }

  InputDecoration _feld(String label) => InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54, fontSize: 12.5),
        counterStyle: const TextStyle(color: Colors.white60, fontSize: 12),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.white12)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.white12)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: widget.accent)),
      );

  Widget _lader() => const SizedBox(
      width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2));
}

/// Ein Auftrag als eigene Seite, zum Beispiel aus einer Nachricht am Handy.
/// Der Server gibt ihn nur dem Root-Admin heraus.
class WerkstattAuftragScreen extends StatefulWidget {
  final String id;
  final WerkstattApi api;
  const WerkstattAuftragScreen(
      {super.key, required this.id, this.api = const GodModeWerkstattApi()});

  @override
  State<WerkstattAuftragScreen> createState() => _WerkstattAuftragScreenState();
}

class _WerkstattAuftragScreenState extends State<WerkstattAuftragScreen> {
  late Future<WerkstattVerlauf?> _laden;

  @override
  void initState() {
    super.initState();
    _laden = widget.api.verlauf(widget.id, nach: 0);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFF161311),
        appBar: AppBar(
            backgroundColor: const Color(0xFF161311),
            title: const Text('Werkstatt')),
        body: SafeArea(
          child: FutureBuilder<WerkstattVerlauf?>(
            future: _laden,
            builder: (ctx, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              final v = snap.data;
              if (v != null) {
                return WerkstattAuftragAnsicht(
                  request: v.request,
                  api: widget.api,
                  onOpenUrl: (u) => launchUrl(Uri.parse(u),
                      mode: LaunchMode.externalApplication),
                );
              }
              return Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Text('Der Auftrag konnte nicht geladen werden.',
                      style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 12),
                  FilledButton(
                      onPressed: () => setState(() {
                            _laden = widget.api.verlauf(widget.id, nach: 0);
                          }),
                      child: const Text('Nochmal versuchen')),
                ]),
              );
            },
          ),
        ),
      );
}
