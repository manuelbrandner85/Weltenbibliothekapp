// Weltenbibliothek 7.0, item 36 "Medien-Wahrheitslabor": one claim, checked
// step by step on one page, factual and with sources.
//
//   1 Wer sagt es?           publisher behind the source (Wikidata) and an
//                            archive copy of the page (Wayback Machine)
//   2 Was sagen Prüfer?      published fact checks, for and against
//   3 Wo steht mehr?         research papers (OpenAlex) and the library
//   4 Wie ist es gemacht?    manipulation patterns in the wording
//   5 Einordnung             short assessment by the app's own AI path,
//                            marked as such
//
// Every step reuses a service of the app; nothing is invented. Steps that
// fail say so and the others go on.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/claim_check.dart';
import '../../services/frei/frei_quellen.dart';
import '../../services/manipulation_detector.dart';
import '../../services/wissen_service.dart';
import '../../services/wissensraum/wahrheitslabor.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/welten/wissen_bausteine.dart' show oeffneQuelle;
import '../../widgets/wissen/lese_begleiter.dart' show WissenTrefferZeile;
import '../materie/kaninchenbau/models/thread.dart' show FactCheck;
import '../materie/tools/frei/frei_ui.dart' show FreiTrefferKarte;
import 'wr_stil.dart';

/// The services of the lab; replaced in tests.
class LaborDienste {
  const LaborDienste({
    required this.werSagtEs,
    required this.archivKopie,
    required this.pruefungen,
    required this.forschung,
    required this.bibliothek,
    required this.einordnung,
  });

  factory LaborDienste.echt() => LaborDienste(
        werSagtEs: WahrheitslaborService.instance.werSagtEs,
        archivKopie: FreiQuellenService.instance.wayback,
        pruefungen: checkClaim,
        forschung: (q) => FreiQuellenService.instance.openAlex(q),
        bibliothek: (q) async =>
            (await WissenService.instance.suche(q, anzahl: 4)).treffer,
        einordnung: (a, q) => WissenService.instance.einordnung(a, quelle: q),
      );

  final Future<List<Herausgeber>> Function(String quelle) werSagtEs;
  final Future<ArchivKopie?> Function(String url) archivKopie;
  final Future<ClaimCheck> Function(String aussage) pruefungen;
  final Future<List<FreiTreffer>> Function(String q) forschung;
  final Future<List<WissenTreffer>> Function(String q) bibliothek;
  final Future<String> Function(String aussage, String quelle) einordnung;
}

/// State of one step.
class _Schritt<T> {
  T? daten;
  String? fehler;
  bool fertig = false;
}

class WahrheitslaborScreen extends StatefulWidget {
  const WahrheitslaborScreen(
      {super.key, this.aussage, this.quelle, this.dienste});

  final String? aussage;
  final String? quelle;
  final LaborDienste? dienste;

  @override
  State<WahrheitslaborScreen> createState() => _WahrheitslaborScreenState();
}

class _WahrheitslaborScreenState extends State<WahrheitslaborScreen> {
  late final LaborDienste _d = widget.dienste ?? LaborDienste.echt();
  final _aussage = TextEditingController();
  final _quelle = TextEditingController();
  var _wer = _Schritt<List<Herausgeber>>();
  var _kopie = _Schritt<ArchivKopie?>();
  var _pruef = _Schritt<ClaimCheck>();
  var _forschung = _Schritt<List<FreiTreffer>>();
  var _bib = _Schritt<List<WissenTreffer>>();
  var _ein = _Schritt<String>();
  DetectorResult? _techniken;
  String _geprueft = '';
  String _gepruefteQuelle = '';
  int _lauf = 0;

  @override
  void initState() {
    super.initState();
    _aussage.text = widget.aussage ?? '';
    _quelle.text = widget.quelle ?? '';
    if (_aussage.text.trim().length >= 8) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _pruefen());
    }
  }

  @override
  void dispose() {
    _aussage.dispose();
    _quelle.dispose();
    super.dispose();
  }

  void _schritt<T>(_Schritt<T> s, Future<T> Function() arbeit, int lauf,
      {String fehler = 'Diese Quelle antwortet gerade nicht.'}) {
    unawaited(() async {
      try {
        final d = await arbeit();
        if (!mounted || lauf != _lauf) return;
        setState(() {
          s.daten = d;
          s.fertig = true;
        });
      } catch (_) {
        if (!mounted || lauf != _lauf) return;
        setState(() {
          s.fehler = fehler;
          s.fertig = true;
        });
      }
    }());
  }

  void _pruefen() {
    final a = _aussage.text.trim();
    if (a.length < 8) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(
          content: Text('Bitte schreibe die Behauptung als ganzen Satz.')));
      return;
    }
    FocusScope.of(context).unfocus();
    final q = _quelle.text.trim();
    final lauf = ++_lauf;
    setState(() {
      _geprueft = a;
      _gepruefteQuelle = q;
      _wer = _Schritt();
      _kopie = _Schritt();
      _pruef = _Schritt();
      _forschung = _Schritt();
      _bib = _Schritt();
      _ein = _Schritt();
      _techniken = detectManipulation(a);
    });
    final worte = claimWords(a);
    if (q.isNotEmpty) {
      _schritt(_wer, () => _d.werSagtEs(q), lauf,
          fehler: 'Wikidata antwortet gerade nicht.');
      if (hostAus(q) != null) {
        final url = q.contains('://') ? q : 'https://$q';
        _schritt(_kopie, () => _d.archivKopie(url), lauf,
            fehler: 'Die Wayback Machine antwortet gerade nicht.');
      }
    }
    _schritt(_pruef, () => _d.pruefungen(a), lauf,
        fehler: 'Die Prüfungen sind gerade nicht erreichbar.');
    _schritt(_forschung, () => _d.forschung(worte.isEmpty ? a : worte), lauf,
        fehler: 'OpenAlex antwortet gerade nicht.');
    _schritt(_bib, () => _d.bibliothek(a), lauf,
        fehler: 'Die Bibliothek ist gerade nicht erreichbar.');
    _schritt(_ein, () => _d.einordnung(a, q), lauf,
        fehler: 'Die Einordnung ist gerade nicht möglich.');
  }

  InputDecoration _feld(String hint, IconData icon) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white60),
        prefixIcon: Icon(icon, color: Colors.white54),
        filled: true,
        fillColor: const Color(0xFF15161A),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Wahrheitslabor',
      children: [
        const WrKopf(
          foto: 'assets/images/tools/materie_medien.webp',
          text: 'Prüfe eine Behauptung in fünf Schritten: wer sie verbreitet, '
              'was Faktenprüfer sagen, was die Forschung weiß, mit welchen '
              'Mitteln sie arbeitet und wie sie einzuordnen ist.',
        ),
        TextField(
          controller: _aussage,
          minLines: 2,
          maxLines: 5,
          style: const TextStyle(color: Colors.white, fontSize: 16),
          decoration: _feld('Die Behauptung, so wie du sie gelesen hast',
              Icons.format_quote_rounded),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _quelle,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _pruefen(),
          style: const TextStyle(color: Colors.white, fontSize: 16),
          decoration: _feld('Wer sagt es? Link oder Name (freiwillig)',
              Icons.person_search_rounded),
        ),
        const SizedBox(height: 10),
        FilledButton.icon(
          onPressed: _pruefen,
          icon: const Icon(Icons.fact_check_rounded),
          label: const Text('Prüfen'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
        ),
        if (_geprueft.isNotEmpty) ...[
          const SizedBox(height: 18),
          _karte(1, 'Wer sagt es?', _werInhalt()),
          _karte(2, 'Was sagen Faktenprüfer?', _pruefInhalt()),
          _karte(3, 'Wo steht mehr darüber?', _forschungInhalt()),
          _karte(4, 'Mit welchen Mitteln arbeitet der Text?', _technikInhalt()),
          _karte(5, 'Einordnung', _einInhalt()),
          const WrHinweis('Das Labor sammelt Belege, es fällt kein Urteil. '
              'Eine Behauptung ist nicht wahr, weil viele sie teilen, und '
              'nicht falsch, weil sie unbequem ist. Entscheidend sind '
              'überprüfbare Quellen.'),
        ],
      ],
    );
  }

  Widget _karte(int n, String titel, List<Widget> inhalt) => WrKarte(
        welt: 'materie',
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: wrWeltFarben['materie']!.withValues(alpha: 0.25),
              ),
              child: Text('$n',
                  style: TextStyle(
                      color: wrHell('materie'),
                      fontSize: 13,
                      fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(titel, style: wrTitel)),
          ]),
          const SizedBox(height: 8),
          ...inhalt,
        ]),
      );

  List<Widget> _laeuft(_Schritt<Object?> s) => [
        if (!s.fertig) const Text('Wird geprüft ...', style: wrLeise),
        if (s.fehler != null) WrHinweis(s.fehler!),
      ];

  Widget _link(String text, String url) => InkWell(
        onTap: () => oeffneQuelle(context, url),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            const Icon(Icons.link_rounded, size: 16, color: Colors.white38),
            const SizedBox(width: 8),
            Expanded(
                child: Text(text,
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 14))),
          ]),
        ),
      );

  List<Widget> _werInhalt() {
    if (_gepruefteQuelle.isEmpty) {
      return const [
        Text(
            'Keine Quelle angegeben. Trage oben einen Link oder einen Namen '
            'ein, um zu sehen, wer dahintersteht.',
            style: wrLeise),
      ];
    }
    final liste = _wer.daten;
    final kopie = _kopie.daten;
    return [
      ..._laeuft(_wer),
      if (liste != null && liste.isEmpty)
        const Text(
            'Zu dieser Quelle gibt es keinen Eintrag bei Wikidata. Das '
            'heißt nicht, dass sie unseriös ist, nur dass sie dort nicht '
            'beschrieben ist.',
            style: wrText),
      for (final h in liste ?? const <Herausgeber>[])
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(h.name,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
            if (h.beschreibung.isNotEmpty) Text(h.beschreibung, style: wrText),
            Text(
              [
                if (h.land.isNotEmpty) 'Land: ${h.land}',
                if (h.gegruendet.isNotEmpty) 'gegründet ${h.gegruendet}',
                if (h.eigentuemer.isNotEmpty)
                  'gehört: ${h.eigentuemer.join(', ')}',
              ].join(' · '),
              style: wrLeise,
            ),
            _link('Eintrag bei Wikidata', h.seite),
          ]),
        ),
      if (_kopie.fertig && kopie != null)
        _link(
            'Archivkopie der Seite${kopie.zeit == null ? '' : ' vom ${kopie.zeit!.day}.${kopie.zeit!.month}.${kopie.zeit!.year}'} (Wayback Machine)',
            kopie.url),
      if (_kopie.fertig &&
          kopie == null &&
          _kopie.fehler == null &&
          hostAus(_gepruefteQuelle) != null)
        const Text('Von dieser Seite gibt es noch keine Archivkopie.',
            style: wrLeise),
      if (_kopie.fehler != null) WrHinweis(_kopie.fehler!),
    ];
  }

  Widget _check(FactCheck c) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(c.claim,
              style: wrText, maxLines: 3, overflow: TextOverflow.ellipsis),
          Text(
              '${quellenlageZeile(c.publisher, c.verdict, claim: c.claim)}'
              '${c.date == null ? '' : ' · ${c.date}'}',
              style: wrLeise),
          if (c.url != null) _link('Prüfung lesen', c.url!),
        ]),
      );

  List<Widget> _pruefInhalt() {
    final p = _pruef.daten;
    return [
      ..._laeuft(_pruef),
      if (p != null && p.pro.isEmpty && p.contra.isEmpty && p.open.isEmpty)
        const Text(
            'Dazu gibt es noch keine veröffentlichte Prüfung. Das ist '
            'kein Beleg, weder dafür noch dagegen.',
            style: wrText),
      if (p != null && p.contra.isNotEmpty) ...[
        Text('Die offizielle Version (${p.contra.length})',
            style: TextStyle(
                color: wrHell('vorhang'), fontWeight: FontWeight.w600)),
        for (final c in p.contra) _check(c),
      ],
      if (p != null && p.pro.isNotEmpty) ...[
        Text('Die andere Version (${p.pro.length})',
            style: TextStyle(
                color: wrHell('ursprung'), fontWeight: FontWeight.w600)),
        for (final c in p.pro) _check(c),
      ],
      if (p != null && p.open.isNotEmpty) ...[
        const Text('Teils, unklar oder ohne Kontext',
            style:
                TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
        for (final c in p.open) _check(c),
      ],
    ];
  }

  List<Widget> _forschungInhalt() {
    final f = _forschung.daten;
    final b = _bib.daten;
    return [
      const Text('Forschung (OpenAlex, frei zugänglich)', style: wrLeise),
      ..._laeuft(_forschung),
      if (f != null && f.isEmpty)
        const Text('Keine frei zugänglichen Studien gefunden.', style: wrText),
      for (final t in (f ?? const <FreiTreffer>[]).take(4)) FreiTrefferKarte(t),
      const SizedBox(height: 8),
      const Text('In der Weltenbibliothek', style: wrLeise),
      ..._laeuft(_bib),
      if (b != null && b.isEmpty)
        const Text('In der Bibliothek steht dazu noch nichts.', style: wrText),
      for (var i = 0; i < (b ?? const []).length; i++)
        WissenTrefferZeile(treffer: b![i], nummer: i + 1),
    ];
  }

  List<Widget> _technikInhalt() {
    final f = _techniken?.findings ?? const <Finding>[];
    if (f.isEmpty) {
      return const [
        Text(
            'Im Wortlaut fallen keine typischen Mittel der Beeinflussung '
            'auf. Das sagt nichts darüber, ob der Inhalt stimmt.',
            style: wrText),
      ];
    }
    return [
      for (final x in f)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${x.technique.name} (${x.hits.length}× im Text)',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600)),
            Text(x.technique.explain, style: wrText),
            Text('So schützt du dich: ${x.technique.protect}', style: wrLeise),
          ]),
        ),
    ];
  }

  List<Widget> _einInhalt() {
    final e = _ein.daten;
    return [
      ..._laeuft(_ein),
      if (e != null && e.isEmpty)
        const Text('Dazu hat die Einordnung keine Aussage.', style: wrText),
      if (e != null && e.isNotEmpty) ...[
        SelectableText(e, style: wrText),
        const SizedBox(height: 4),
        const Text(
            'Einschätzung der KI der Weltenbibliothek anhand der '
            'Bibliothek. Prüfe sie an den Quellen oben.',
            style: wrLeise),
      ],
    ];
  }
}
