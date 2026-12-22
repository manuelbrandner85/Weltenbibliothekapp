// "Kraftort in deiner Nähe": today's suggestion, the nearest places, and what
// the person found there.

import 'dart:async';

import '../../../data/energie/kraftort_heute_uebungen.dart';
import '../../../data/karten_modell.dart';
import '../../../services/energie/kraftort_heute_wahl.dart';
import '../../../services/energie/ortslinien_rechnung.dart' show entfernungKm;
import '../../../utils/wb_toast.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/karten/karten_foto.dart';
import '../../../widgets/karten/karten_welten.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_material.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'kraftort_heute_ort_screen.dart';
import 'kraftort_heute_teile_screen.dart';

class KraftortHeuteScreen extends StatefulWidget {
  const KraftortHeuteScreen({super.key, this.ort, this.tag, this.besuche});

  /// Fixed place, day and log instead of the stored ones.
  final MeinOrt? ort;
  final DateTime? tag;
  final List<KraftortBesuch>? besuche;

  @override
  State<KraftortHeuteScreen> createState() => _KraftortHeuteScreenState();
}

class _KraftortHeuteScreenState extends State<KraftortHeuteScreen> {
  bool _laedt = true;
  MeinOrt? _ort;
  List<NaherKraftort> _nahe = const [];
  List<KraftortBesuch> _besuche = const [];
  List<EigenerKraftort> _eigene = const [];

  /// A second place to compare with, e.g. the place of work or a holiday.
  /// It is not stored.
  MeinOrt? _zweiter;

  @override
  void initState() {
    super.initState();
    unawaited(_laden());
  }

  Future<void> _laden() async {
    var ort = widget.ort;
    var besuche = widget.besuche ?? const <KraftortBesuch>[];
    var eigene = const <EigenerKraftort>[];
    try {
      ort ??= await MeinOrt.laden();
      if (widget.besuche == null) besuche = await KraftortSpeicher.besuche();
      eigene = await KraftortSpeicher.eigene();
    } catch (e) {
      debugPrint('Kraftort: $e');
    }
    if (!mounted) return;
    setState(() {
      _laedt = false;
      _besuche = besuche;
      _eigene = eigene;
      if (ort != null) _setzen(ort);
    });
  }

  void _setzen(MeinOrt ort) {
    _ort = ort;
    _nahe = naheKraftorte(energieOrte, ort.lat, ort.lng);
  }

  Future<void> _waehlen() async {
    final neu = await ortWaehlen(context);
    if (neu != null && mounted) setState(() => _setzen(neu));
  }

  Future<void> _vergleichen() async {
    final ort = await ortWaehlen(context,
        merken: false,
        wozu: 'Welchen zweiten Ort möchtest du vergleichen? Er wird nicht '
            'gespeichert.');
    if (ort != null && mounted) setState(() => _zweiter = ort);
  }

  List<Widget> _vergleich(MeinOrt ort) {
    final zweiter = _zweiter;
    if (zweiter == null) {
      return [
        const SizedBox(height: 12),
        TextButton.icon(
          style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
          onPressed: _vergleichen,
          icon: const Icon(Icons.compare_arrows, size: 20),
          label: const Text('Mit einem zweiten Ort vergleichen'),
        ),
      ];
    }
    final hier = _nahe.isEmpty ? null : _nahe.first;
    final dortListe = naheKraftorte(energieOrte, zweiter.lat, zweiter.lng);
    final dort = dortListe.isEmpty ? null : dortListe.first;
    final abstand = entfernungKm(ort.lat, ort.lng, zweiter.lat, zweiter.lng);
    String zeile(MeinOrt o, NaherKraftort? n) => n == null
        ? '${o.name}: kein Ort auf der Karte'
        : '${o.name}: ${n.ort.name}, ${kraftortWeg(n.km)} entfernt';
    return [
      const SizedBox(height: 20),
      const Text('Zwei Orte im Vergleich', style: ausbauStark),
      const Text('Entfernung in Luftlinie', style: geburtKlein),
      const SizedBox(height: 8),
      Text(zeile(ort, hier), style: geburtText),
      const SizedBox(height: 4),
      Text(zeile(zweiter, dort), style: geburtText),
      const SizedBox(height: 4),
      Text('Zwischen beiden Orten liegen ${kraftortWeg(abstand)}.',
          style: geburtKlein),
      if (dort != null)
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
          onPressed: () => unawaited(
              _oeffnen(KraftortOrtScreen(ort: dort.ort, km: dort.km))),
          child: Text('${dort.ort.name} ansehen'),
        ),
      Row(children: [
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
          onPressed: _vergleichen,
          child: const Text('Anderen Ort wählen'),
        ),
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
          onPressed: () => setState(() => _zweiter = null),
          child: const Text('Vergleich schließen'),
        ),
      ]),
    ];
  }

  Future<void> _oeffnen(Widget seite) async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => seite));
    if (mounted) unawaited(_laden());
  }

  Future<void> _eigenerNeu() async {
    final name = await showDialog<String>(
        context: context, builder: (_) => const _NameDialog());
    if (name == null || !mounted) return;
    final ort = await ortWaehlen(context,
        merken: false,
        wozu: 'Wo liegt „$name“? Steh am besten gerade dort und nimm den '
            'Standort vom Handy. Er bleibt auf deinem Handy.');
    if (ort == null || !mounted) return;
    try {
      final alle = await KraftortSpeicher.eigenerDazu(
          EigenerKraftort(name, ort.lat, ort.lng));
      if (mounted) setState(() => _eigene = alle);
    } catch (e) {
      debugPrint('Kraftort: $e');
      if (mounted) {
        WBToast.error(context, 'Das Speichern hat nicht geklappt.');
      }
    }
  }

  Future<void> _besuchLoeschen(KraftortBesuch b) async {
    try {
      final alle = await KraftortSpeicher.besuchWeg(b);
      if (mounted) setState(() => _besuche = alle);
    } catch (e) {
      debugPrint('Kraftort: $e');
      if (mounted) {
        WBToast.error(context, 'Das Löschen hat nicht geklappt.');
      }
    }
  }

  @override
  Widget build(BuildContext context) => AusbauSeite(
        titel: 'Kraftort in deiner Nähe',
        children: [
          const AusbauFoto('kraftort_heute',
              label: 'Alte Steine auf einer Lichtung im Morgenlicht'),
          const SizedBox(height: 16),
          const Text(
              'Als Kraftort gelten Plätze, an denen Menschen seit langer Zeit '
              'still werden: Steinkreise, Quellen, Höhlen, Kirchen. Messen '
              'lässt sich diese Kraft nicht. Spüren kannst du nur selbst, ob '
              'dir ein Ort guttut.',
              style: geburtText),
          const SizedBox(height: 16),
          if (_laedt)
            const WissenLaden('Ich lade deine Orte …')
          else ...[
            if (_ort == null) ...[
              FilledButton.icon(
                style: ausbauKnopf,
                onPressed: _waehlen,
                icon: const Icon(Icons.place, size: 20),
                label: const Text('Ort wählen'),
              ),
              const AusbauHinweis(
                  'Dann zeigt die App, welche der bekannten Kraftorte auf '
                  'ihrer Karte dir am nächsten liegen.'),
            ] else
              ..._mitOrt(_ort!),
            ..._eigeneListe(),
            ..._logbuch(),
          ],
        ],
      );

  List<Widget> _mitOrt(MeinOrt ort) {
    final vorschlag = kraftortVorschlag(_nahe,
        {for (final b in _besuche) b.name}, widget.tag ?? DateTime.now());
    return [
      Row(
        children: [
          const Icon(Icons.place, size: 18, color: Colors.white60),
          const SizedBox(width: 8),
          Expanded(child: Text(ort.name, style: geburtText)),
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: _waehlen,
            child: const Text('Ändern',
                style: TextStyle(color: geburtAkzent, fontSize: 16)),
          ),
        ],
      ),
      if (vorschlag != null) ...[
        const SizedBox(height: 8),
        const Text('Heute für dich', style: ausbauStark),
        const SizedBox(height: 8),
        _vorschlag(vorschlag),
        if (vorschlag.km > kraftortTagesausflug)
          const AusbauHinweis(
              'In deiner Gegend steht noch kein Ort auf der Karte. Merk dir '
              'unten einen eigenen, etwa einen alten Baum oder eine Bank am '
              'Wasser.'),
      ],
      const SizedBox(height: 20),
      const Text('Am nächsten bei dir', style: ausbauStark),
      const Text('Entfernung in Luftlinie', style: geburtKlein),
      const SizedBox(height: 8),
      for (final n in _nahe) _zeile(n),
      ..._vergleich(ort),
      if (vorschlag != null) ...[
        const SizedBox(height: 16),
        SpiritForYou(
          meaning: '${vorschlag.ort.name} ist heute dein Vorschlag. Ob ein '
              'Ort dir guttut, spürst nur du selbst.',
          today: 'Übung dort: ${kraftortUebung(vorschlag.ort.category).titel}. '
              'Wenn der Weg zu weit ist, tut es auch ein stiller Platz in '
              'deiner Nähe.',
          question: 'Wo in deiner Nähe wirst du ruhig?',
          source: 'Kraftort in deiner Nähe',
        ),
      ],
    ];
  }

  Widget _vorschlag(NaherKraftort n) {
    final bild = n.ort.imageUrl;
    return WBPanel(
      world: WBWorld.energie,
      padding: EdgeInsets.zero,
      onTap: () => unawaited(_oeffnen(KraftortOrtScreen(ort: n.ort, km: n.km))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (bild != null)
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: KartenFoto(bild, width: double.infinity)),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(n.ort.name, style: ausbauStark.copyWith(fontSize: 20)),
                const SizedBox(height: 4),
                Text(_unterzeile(n.ort, n.km), style: geburtKlein),
                const SizedBox(height: 8),
                Text('Übung dort: ${kraftortUebung(n.ort.category).titel}',
                    style: geburtText),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _unterzeile(KartenOrt o, double km) => [
        '${kraftortWeg(km)} entfernt',
        if (o.land.isNotEmpty) o.land,
      ].join(', ');

  Widget _zeile(NaherKraftort n) => _reihe(
        titel: n.ort.name,
        text: [
          _unterzeile(n.ort, n.km),
          if (_besuche.any((b) => b.name == n.ort.name)) 'schon besucht',
        ].join(', '),
        onTap: () => _oeffnen(KraftortOrtScreen(ort: n.ort, km: n.km)),
      );

  Widget _reihe({
    required String titel,
    required String text,
    required Future<void> Function() onTap,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: WBPanel(
          world: WBWorld.energie,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          onTap: () => unawaited(onTap()),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titel, style: geburtText),
                    Text(text, style: geburtKlein),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios,
                  size: 16, color: Colors.white54),
            ],
          ),
        ),
      );

  List<Widget> _eigeneListe() {
    final ort = _ort;
    return [
      const SizedBox(height: 22),
      const Text('Deine eigenen Kraftorte', style: ausbauStark),
      const SizedBox(height: 6),
      if (_eigene.isEmpty)
        const Text(
            'Ein Kraftort muss nicht berühmt sein. Merk dir einen Platz, an '
            'dem du gern bist, und geh immer wieder hin.',
            style: geburtText),
      for (final e in _eigene)
        _reihe(
          titel: e.name,
          text: ort == null
              ? 'Dein eigener Platz'
              : '${kraftortWeg(entfernungKm(ort.lat, ort.lng, e.lat, e.lng))} '
                  'entfernt',
          onTap: () => _oeffnen(
              KraftortOrtScreen(ort: kraftortAusEigenem(e), eigener: e)),
        ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        style: ausbauLeise,
        onPressed: _eigenerNeu,
        icon: const Icon(Icons.add, size: 20),
        label: const Text('Eigenen Platz merken'),
      ),
    ];
  }

  List<Widget> _logbuch() => [
        const SizedBox(height: 22),
        const Text('Wo du schon warst', style: ausbauStark),
        const SizedBox(height: 6),
        if (_besuche.isEmpty)
          const Text('Noch leer. Öffne einen Ort und tipp auf „Ich war hier“.',
              style: geburtText),
        for (final b in _besuche)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(b.name, style: geburtText),
                        Text(datumLang(b.zeit), style: geburtKlein),
                        if (b.notiz.isNotEmpty)
                          Text(b.notiz, style: geburtKlein),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Besuch bei ${b.name} löschen',
                  onPressed: () => unawaited(_besuchLoeschen(b)),
                  icon: const Icon(Icons.close, color: Colors.white60),
                ),
              ],
            ),
          ),
      ];
}

/// A place of one's own in the form of a place on the map.
KartenOrt kraftortAusEigenem(EigenerKraftort e) => KartenOrt(
      name: e.name,
      badge: '',
      founded: '',
      description: '',
      category: 'eigen',
      land: '',
      lat: e.lat,
      lng: e.lng,
    );

class _NameDialog extends StatefulWidget {
  const _NameDialog();

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _fertig() {
    final n = _name.text.trim();
    if (n.isNotEmpty) Navigator.pop(context, n);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        backgroundColor: ausbauFlaeche,
        title: const Text('Wie heißt dein Platz?',
            style: TextStyle(color: Colors.white, fontSize: 18)),
        content: TextField(
          controller: _name,
          autofocus: true,
          maxLength: 60,
          textCapitalization: TextCapitalization.sentences,
          style: const TextStyle(color: Colors.white, fontSize: 16),
          decoration: const InputDecoration(
              hintText: 'Zum Beispiel: Eiche am Bach',
              hintStyle: TextStyle(color: Colors.white54)),
          onSubmitted: (_) => _fertig(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Abbrechen',
                style: TextStyle(color: Colors.white70, fontSize: 16)),
          ),
          TextButton(
            onPressed: _fertig,
            child: const Text('Weiter',
                style: TextStyle(color: geburtAkzent, fontSize: 16)),
          ),
        ],
      );
}
