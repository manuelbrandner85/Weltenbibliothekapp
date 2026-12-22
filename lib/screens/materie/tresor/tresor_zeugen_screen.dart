// Questioning a witness and the dossier of a person. A witness answers only
// with his own recorded words from the exhibits, each with its source. If
// nothing fits, the page says so; nothing is ever made up.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/tresor/tresor_ermitteln.dart';
import '../../../data/tresor/tresor_interaktiv.dart';
import '../../../data/tresor/tresor_modell.dart';
import '../../../services/tresor_ermittler_service.dart';
import '../../../services/tresor_service.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_world_home.dart';
import 'tresor_bausteine.dart';
import 'tresor_ermittler_bausteine.dart';
import 'tresor_mappe.dart';
import 'tresor_netz_screen.dart';
import 'tresor_raum.dart';
import 'tresor_screen.dart';

/// Recorded words of a person on paper: the German text, the original and
/// the source.
class TresorZitatKarte extends StatelessWidget {
  const TresorZitatKarte(this.beweis, {super.key, this.akte});
  final TresorBeweis beweis;

  /// Title of the file it is from.
  final String? akte;

  @override
  Widget build(BuildContext context) {
    final s = beweis.stueck;
    final form = tresorNachrichtArt(s.form);
    final kopf = [
      if (form.isNotEmpty) form,
      if (s.zeit.isNotEmpty) s.zeit,
      if (s.an.isNotEmpty) 'an ${s.an}',
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TresorPapier(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (kopf.isNotEmpty) Text(kopf, style: tresorTinteKlein),
          if (akte != null && akte!.isNotEmpty)
            Text('Akte: $akte', style: tresorTinteKlein),
          const SizedBox(height: 6),
          Text(s.titel, style: tresorTinteTitel),
          const SizedBox(height: 6),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Padding(
              padding: EdgeInsets.only(top: 2, right: 8),
              child: Icon(Icons.format_quote, color: Color(0xFF8A5A2B)),
            ),
            Expanded(child: Text(s.text, style: tresorTinteText)),
          ]),
          if (s.original.isNotEmpty && s.original != s.text) ...[
            const SizedBox(height: 8),
            Text(
                s.sprache.isEmpty
                    ? 'Im Original:'
                    : 'Im Original (${s.sprache}):',
                style: tresorTinteKlein),
            Text(s.original,
                style: tresorTinteText.copyWith(fontStyle: FontStyle.italic)),
          ],
          if (s.einordnung.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(s.einordnung, style: tresorTinteKlein),
          ],
          TresorQuellenZeile(s.quelleTitel, s.quelleUrl),
        ]),
      ),
    );
  }
}

/// Kind of a message in plain words.
String tresorNachrichtArt(String form) => switch (form) {
      'aussage' => 'Aussage',
      'vermerk' => 'Vermerk',
      'brief' => 'Brief',
      'rede' => 'Rede',
      'protokoll' => 'Protokoll',
      'email' => 'E-Mail',
      'telegramm' => 'Telegramm',
      'funk' => 'Funkspruch',
      'anruf' => 'Anruf',
      'sms' => 'Kurznachricht',
      _ => '',
    };

/// The people of a file or of the whole Tresor to question.
class TresorZeugenWahlScreen extends StatelessWidget {
  const TresorZeugenWahlScreen(this.personen,
      {super.key, required this.titel, this.service, this.ermittler});
  final List<TresorPerson> personen;
  final String titel;
  final TresorService? service;
  final TresorErmittlerService? ermittler;

  @override
  Widget build(BuildContext context) {
    final leute = [...personen]..sort((a, b) {
        final x = a.art == 'person' ? 0 : 1;
        final y = b.art == 'person' ? 0 : 1;
        return x != y ? x.compareTo(y) : a.name.compareTo(b.name);
      });
    return WBSubPage(
      world: WBWorld.materie,
      title: titel,
      grund: tresorGrund,
      children: [
        const Text(
            'Wähle, wen du befragen willst. Die Antworten bestehen nur aus '
            'Worten, die von dieser Person belegt sind, jedes mit Quelle.',
            style: verborgenSub),
        const SizedBox(height: 8),
        for (final p in leute)
          VerborgenZeile(
            titel: p.name,
            satz: [
              if (p.rolleHier.isNotEmpty && !p.rolle.contains(p.rolleHier))
                p.rolleHier,
              if (p.rolle.isNotEmpty) p.rolle,
            ].join(' · ').ifEmpty('Befragen'),
            onTap: () => verborgenGeh(
                context,
                TresorZeugeScreen(p,
                    service: service, ermittler: ermittler, andere: personen)),
          ),
      ],
    );
  }
}

extension on String {
  String ifEmpty(String sonst) => isEmpty ? sonst : this;
}

/// One question and the recorded words that answer it.
class _Antwort {
  const _Antwort(this.frage, this.zitate, {this.mitKi = false});
  final String frage;
  final List<TresorBeweis> zitate;
  final bool mitKi;
}

class TresorZeugeScreen extends StatefulWidget {
  const TresorZeugeScreen(this.person,
      {super.key,
      this.service,
      this.ermittler,
      this.andere = const [],
      this.zitate,
      this.fragen = const [],
      this.kiErlaubt = true});
  final TresorPerson person;
  final TresorService? service;
  final TresorErmittlerService? ermittler;

  /// Other people, to tell two with the same surname apart.
  final List<TresorPerson> andere;

  /// Recorded words given from outside, for preview pictures and tests.
  final List<TresorBeweis>? zitate;

  /// Questions asked at the start, for preview pictures.
  final List<String> fragen;

  /// Whether the free AI may help to choose among the quotes.
  final bool kiErlaubt;

  @override
  State<TresorZeugeScreen> createState() => _TresorZeugeScreenState();
}

class _TresorZeugeScreenState extends State<TresorZeugeScreen> {
  TresorErmittlerService get _e =>
      widget.ermittler ?? TresorErmittlerService.instance;
  final _feld = TextEditingController();
  List<TresorBeweis>? _zitate;
  String? _fehler;
  final _antworten = <_Antwort>[];
  bool _denkt = false;
  bool _alleZeigen = false;

  @override
  void initState() {
    super.initState();
    unawaited(_laden());
  }

  @override
  void dispose() {
    _feld.dispose();
    super.dispose();
  }

  Future<void> _laden() async {
    try {
      final z = widget.zitate ??
          await _e.zitate(widget.person, andere: widget.andere);
      if (!mounted) return;
      setState(() {
        _zitate = z;
        for (final f in widget.fragen) {
          _antworten.add(_Antwort(f, tresorZitateZurFrage(f, z)));
        }
      });
    } on TresorFehler catch (e) {
      if (mounted) setState(() => _fehler = e.text);
    }
  }

  Future<void> _fragen(String frage) async {
    final f = frage.trim();
    final zitate = _zitate;
    if (f.isEmpty || zitate == null || _denkt) return;
    _feld.clear();
    var treffer = tresorZitateZurFrage(f, zitate);
    var mitKi = false;
    if (treffer.isEmpty && zitate.isNotEmpty && widget.kiErlaubt) {
      setState(() => _denkt = true);
      final nummern = await _e.zeugeWaehlt(widget.person, f, zitate);
      if (!mounted) return;
      if (nummern != null && nummern.isNotEmpty) {
        treffer = [for (final n in nummern) zitate[n]];
        mitKi = true;
      }
    }
    setState(() {
      _denkt = false;
      _antworten.add(_Antwort(f, treffer, mitKi: mitKi));
    });
  }

  List<String> _vorschlaege(List<TresorBeweis> zitate) {
    final out = <String>[];
    for (final z in zitate) {
      final an = z.stueck.an.trim();
      final t = z.stueck.titel.trim();
      // Who was spoken to reads more natural than the title of the piece.
      final frage = an.isNotEmpty
          ? 'Was sagten Sie zu $an?'
          : (t.isEmpty ? '' : 'Worum ging es bei „$t“?');
      if (frage.isEmpty || out.contains(frage)) continue;
      out.add(frage);
      if (out.length == 3) break;
    }
    out.add('Was wussten Sie davon?');
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.person;
    final zitate = _zitate;
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Befragung: ${p.name}',
      grund: tresorGrund,
      children: [
        WBPanel(
          world: WBWorld.materie,
          child: SizedBox(
            width: double.infinity,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.record_voice_over, color: verborgenGold),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(p.name,
                      style: verborgenName.copyWith(
                          color: verborgenGold, fontSize: 18)),
                ),
              ]),
              if (p.rolle.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(p.rolle, style: verborgenSub),
              ],
              const SizedBox(height: 8),
              const Text(
                  'Hier spricht nur, was belegt ist: Briefe, Vermerke, '
                  'Aussagen und Reden im Wortlaut. Die App erfindet keine '
                  'Antwort.',
                  style: verborgenText),
              const SizedBox(height: 6),
              TextButton.icon(
                onPressed: () => verborgenGeh(
                    context,
                    TresorDossierScreen(p,
                        service: widget.service,
                        ermittler: widget.ermittler,
                        zitate: widget.zitate)),
                icon: const Icon(Icons.badge_outlined, size: 18),
                label: const Text('Dossier ansehen'),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        if (_fehler != null)
          TresorHinweis(_fehler!)
        else if (zitate == null)
          tresorLaden
        else if (zitate.isEmpty)
          const TresorHinweis(
              'Von dieser Person ist im Tresor noch kein Wortlaut belegt. '
              'Darum kann sie hier nichts sagen.',
              icon: Icons.search_off)
        else ...[
          Text(
              zitate.length == 1
                  ? '1 belegte Aussage im Tresor.'
                  : '${zitate.length} belegte Aussagen im Tresor.',
              style: verborgenSub),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 6, children: [
            for (final v in _vorschlaege(zitate))
              ActionChip(
                label: Text(v),
                onPressed: () => unawaited(_fragen(v)),
              ),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _feld,
                textInputAction: TextInputAction.send,
                onSubmitted: (v) => unawaited(_fragen(v)),
                style: verborgenText,
                decoration: const InputDecoration(
                  labelText: 'Deine Frage',
                  hintText: 'Zum Beispiel: Was wussten Sie über die Pläne?',
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: 'Frage stellen',
              onPressed: _denkt ? null : () => unawaited(_fragen(_feld.text)),
              icon: const Icon(Icons.send, color: verborgenGold),
            ),
          ]),
          if (_denkt)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text('Suche im Wortlaut …', style: verborgenSub),
            ),
          for (final a in _antworten.reversed) _antwort(a),
          const TresorTitel('Alles, was belegt ist'),
          if (!_alleZeigen && zitate.length > 2) ...[
            for (final z in zitate.take(2)) TresorZitatKarte(z),
            TextButton(
              onPressed: () => setState(() => _alleZeigen = true),
              child: Text('Alle ${zitate.length} Aussagen zeigen'),
            ),
          ] else
            for (final z in zitate) TresorZitatKarte(z),
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _antwort(_Antwort a) => Padding(
        padding: const EdgeInsets.only(top: 16),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 420),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0x33EBBE3A),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0x66EBBE3A)),
              ),
              child: Text(a.frage, style: verborgenText),
            ),
          ),
          const SizedBox(height: 10),
          if (a.zitate.isEmpty)
            const TresorHinweis(
                'Dazu ist kein Wortlaut belegt. Versuch es mit anderen Worten '
                'oder sieh dir unten alle belegten Aussagen an.',
                icon: Icons.search_off)
          else ...[
            Text(
                a.mitKi
                    ? 'Die KI hat diese belegten Worte ausgewählt. Der Text ist '
                        'unverändert:'
                    : 'Belegte Worte, die dazu passen:',
                style: verborgenSub),
            const SizedBox(height: 6),
            for (final z in a.zitate) TresorZitatKarte(z),
          ],
        ]),
      );
}

/// Everything the Tresor holds about one person.
class TresorDossierScreen extends StatefulWidget {
  const TresorDossierScreen(this.person,
      {super.key,
      this.service,
      this.ermittler,
      this.dossier,
      this.akten,
      this.zitate});
  final TresorPerson person;
  final TresorService? service;
  final TresorErmittlerService? ermittler;

  /// Data given from outside, for preview pictures.
  final TresorDossier? dossier;
  final List<TresorAkte>? akten;
  final List<TresorBeweis>? zitate;

  @override
  State<TresorDossierScreen> createState() => _TresorDossierScreenState();
}

class _TresorDossierScreenState extends State<TresorDossierScreen> {
  TresorErmittlerService get _e =>
      widget.ermittler ?? TresorErmittlerService.instance;
  TresorService get _s => widget.service ?? TresorService.instance;
  TresorDossier? _dossier;
  List<TresorAkte> _akten = const [];
  List<TresorBeweis> _zitate = const [];
  bool _laedt = true;

  @override
  void initState() {
    super.initState();
    unawaited(_laden());
  }

  Future<void> _laden() async {
    final p = widget.person;
    final dossier = widget.dossier ?? await _e.dossier(p);
    var akten = widget.akten;
    if (akten == null) {
      try {
        akten = await _s.eintraege();
      } on TresorFehler {
        akten = const [];
      }
    }
    var zitate = widget.zitate;
    if (zitate == null) {
      try {
        zitate = await _e.zitate(p);
      } on TresorFehler {
        zitate = const [];
      }
    }
    if (!mounted) return;
    setState(() {
      _dossier = dossier;
      _akten = tresorAktenVon(p.id, akten!);
      _zitate = zitate!;
      _laedt = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.person;
    final d = _dossier ?? TresorDossier(p);
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Dossier',
      grund: tresorGrund,
      children: [
        TresorPapier(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('PERSONENAKTE',
                          style: TextStyle(
                              color: Color(0xFF8A3B1E),
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 2)),
                      const SizedBox(height: 4),
                      Text(p.name,
                          style: tresorTinteTitel.copyWith(fontSize: 22)),
                      if (d.leben.isNotEmpty)
                        Text(d.leben, style: tresorTinteKlein),
                      if (p.rolle.isNotEmpty)
                        Text(p.rolle, style: tresorTinteKlein),
                    ]),
              ),
              if (d.hatBild) _foto(d),
            ]),
            const SizedBox(height: 12),
            const Text('Lebenslauf', style: tresorTinteTitel),
            const SizedBox(height: 4),
            Text(
                d.bio.isNotEmpty
                    ? d.bio
                    : (p.kurz.isNotEmpty
                        ? p.kurz
                        : 'Zu dieser Person liegt im Tresor noch kein '
                            'Lebenslauf vor.'),
                style: tresorTinteText),
            if (d.bio.isNotEmpty && d.quellen.isEmpty &&
                d.bioQuelle.startsWith('https://'))
              TresorQuellenZeile('Lebenslauf', d.bioQuelle),
            for (final q in d.quellen)
              TresorQuellenZeile(
                  q.lizenz.isEmpty ? q.titel : '${q.titel} (${q.lizenz})',
                  q.url),
            if (d.rollen.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text('Ämter und Rollen', style: tresorTinteTitel),
              const SizedBox(height: 4),
              for (final r in d.rollen)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 92,
                          child: Text(r.zeitraum,
                              style: tresorTinteKlein.copyWith(
                                  fontWeight: FontWeight.w700)),
                        ),
                        Expanded(
                            child: Text(r.rolle, style: tresorTinteText)),
                      ]),
                ),
            ],
            if (!d.offen) ...[
              const SizedBox(height: 8),
              const Text(
                  'Zum Schutz dieser Person zeigt der Tresor nur Name und '
                  'Rolle.',
                  style: tresorTinteKlein),
            ],
          ]),
        ),
        const SizedBox(height: 12),
        Wrap(spacing: 10, runSpacing: 8, children: [
          OutlinedButton.icon(
            onPressed: () => verborgenGeh(
                context,
                TresorZeugeScreen(p,
                    service: widget.service,
                    ermittler: widget.ermittler,
                    zitate: widget.zitate)),
            style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
            icon: const Icon(Icons.record_voice_over, size: 18),
            label: const Text('Befragen'),
          ),
          OutlinedButton.icon(
            onPressed: () => verborgenGeh(
                context,
                TresorNetzScreen(
                    start: p.id, service: widget.service, akten: widget.akten)),
            style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
            icon: const Icon(Icons.account_tree_outlined, size: 18),
            label: const Text('Im Personennetz'),
          ),
        ]),
        if (_laedt)
          tresorLaden
        else ...[
          TresorTitel(_akten.length == 1
              ? 'Rolle in 1 Akte'
              : 'Rollen in ${_akten.length} Akten'),
          if (_akten.isEmpty)
            const Text('Noch keine Akte nennt diese Person.',
                style: verborgenSub),
          for (final a in _akten)
            VerborgenZeile(
              titel: a.titel,
              satz: [
                if (a.zeit.isNotEmpty) a.zeit,
                tresorRolleIn(p.id, a).ifEmpty('genannt'),
              ].join(' · '),
              onTap: () => verborgenGeh(
                  context, TresorAkteScreen(a, service: widget.service)),
            ),
          TresorTitel(_zitate.isEmpty
              ? 'Keine belegten Zitate'
              : 'Belegte Zitate (${_zitate.length})'),
          for (final z in _zitate.take(8))
            TresorZitatKarte(z, akte: _titelVon(z.akteId)),
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  String? _titelVon(String id) {
    for (final a in _akten) {
      if (a.id == id) return a.titel;
    }
    return null;
  }

  Widget _foto(TresorDossier d) => Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Column(children: [
          Transform.rotate(
            angle: 0.03,
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: const BoxDecoration(
                color: Color(0xFFF7F3E8),
                boxShadow: [
                  BoxShadow(
                      color: Color(0x66000000),
                      blurRadius: 5,
                      offset: Offset(1, 3)),
                ],
              ),
              child: SizedBox(
                width: 104,
                height: 132,
                child: Semantics(
                  image: true,
                  label: 'Foto von ${d.person.name}',
                  child: tresorNetzBild(d.bildUrl),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: 114,
            child: Text(
                d.bildQuelle.startsWith('Foto')
                    ? d.bildQuelle
                    : 'Foto: ${d.bildQuelle}',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: tresorTinteKlein.copyWith(fontSize: 11)),
          ),
        ]),
      );
}

/// Index of everybody in the Tresor, with a search.
class TresorPersonenScreen extends StatefulWidget {
  const TresorPersonenScreen(
      {super.key,
      required this.akten,
      this.personen,
      this.service,
      this.ermittler});
  final List<TresorAkte> akten;
  final List<TresorPerson>? personen;
  final TresorService? service;
  final TresorErmittlerService? ermittler;

  @override
  State<TresorPersonenScreen> createState() => _TresorPersonenScreenState();
}

class _TresorPersonenScreenState extends State<TresorPersonenScreen> {
  List<TresorPerson>? _alle;
  String _suche = '';

  @override
  void initState() {
    super.initState();
    unawaited(_laden());
  }

  Future<void> _laden() async {
    var personen = widget.personen;
    if (personen == null) {
      try {
        personen = await (widget.service ?? TresorService.instance).personen();
      } on TresorFehler {
        personen = const [];
      }
    }
    final alle =
        tresorPersonenVerzeichnis(personen, widget.akten).values.toList();
    if (mounted) setState(() => _alle = alle);
  }

  @override
  Widget build(BuildContext context) {
    final alle = _alle;
    final zahl = <String, int>{};
    for (final a in widget.akten) {
      for (final p in a.personen) {
        zahl[p.id] = (zahl[p.id] ?? 0) + 1;
      }
    }
    final s = _suche.toLowerCase();
    final gezeigt = [
      for (final p in alle ?? const <TresorPerson>[])
        if (s.isEmpty ||
            p.name.toLowerCase().contains(s) ||
            p.rolle.toLowerCase().contains(s))
          p,
    ]..sort((a, b) {
        final z = (zahl[b.id] ?? 0).compareTo(zahl[a.id] ?? 0);
        return z != 0 ? z : a.name.compareTo(b.name);
      });
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Personen-Dossiers',
      grund: tresorGrund,
      children: [
        const Text(
            'Jede Person mit ihren Rollen in den Akten und dem, was sie '
            'belegt gesagt oder geschrieben hat.',
            style: verborgenSub),
        const SizedBox(height: 8),
        TextField(
          style: verborgenText,
          onChanged: (v) => setState(() => _suche = v),
          decoration: const InputDecoration(
            labelText: 'Person suchen',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 8),
        if (alle == null)
          tresorLaden
        else ...[
          Text('${gezeigt.length} Einträge', style: verborgenSub),
          for (final p in gezeigt.take(150))
            VerborgenZeile(
              titel: p.name,
              satz: [
                if (p.rolle.isNotEmpty) p.rolle,
                switch (zahl[p.id] ?? 0) {
                  0 => 'noch in keiner Akte',
                  1 => '1 Akte',
                  final n => '$n Akten',
                },
              ].join(' · '),
              onTap: () => verborgenGeh(
                  context,
                  TresorDossierScreen(p,
                      service: widget.service,
                      ermittler: widget.ermittler,
                      akten: widget.akten)),
            ),
          if (gezeigt.length > 150)
            const Text('Für mehr Treffer genauer suchen.', style: verborgenSub),
        ],
        const SizedBox(height: 24),
      ],
    );
  }
}
