// "Deine Orte auf der Welt": the birth chart laid over the map of the earth.

import 'dart:async';

import '../../../data/energie/ortslinien_texte.dart';
import '../../../services/energie/ortslinien_rechnung.dart';
import '../../../services/spirit_pair.dart';
import '../../../services/storage_service.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/personal_transits_panel.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_material.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_satellite_map.dart';
import '../../../widgets/wb/wb_tabs.dart';
import '../../../utils/wb_toast.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/profile_editor_screen.dart';
import 'kraftort_heute_teile_screen.dart';
import 'ortslinien_karte_screen.dart';

class OrtslinienScreen extends StatefulWidget {
  const OrtslinienScreen({super.key, this.daten, this.orte});

  /// Fixed birth data and places instead of the stored ones.
  final GeburtDaten? daten;
  final List<LinienOrt>? orte;

  @override
  State<OrtslinienScreen> createState() => _OrtslinienScreenState();
}

class _OrtslinienScreenState extends State<OrtslinienScreen> {
  bool _laedt = true;
  GeburtDaten? _daten;
  List<Ortslinie> _linien = const [];
  List<LinienOrt> _orte = const [];
  int _wunsch = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_laden());
  }

  Future<void> _laden() async {
    var daten = widget.daten;
    var orte = widget.orte ?? const <LinienOrt>[];
    try {
      if (daten == null) {
        final p = await StorageService().loadEnergieProfile();
        final ich = spiritMe(p);
        if (ich != null) {
          daten = GeburtDaten(
              person: ich,
              istIch: true,
              offsetStunden: p?.timezoneOffsetHours,
              geschlecht: p?.gender);
        }
      }
      if (widget.orte == null) orte = await OrtslinienSpeicher.laden();
    } catch (e) {
      // Without a readable profile the page asks for the birth data.
      debugPrint('Ortslinien: $e');
    }
    if (!mounted) return;
    setState(() {
      _laedt = false;
      _daten = daten;
      _orte = orte;
      _linien =
          daten != null && daten.zeitBekannt ? ortslinien(daten.utc) : const [];
    });
  }

  Future<void> _neuerOrt() async {
    final o = await ortWaehlen(context,
        wozu: 'Welchen Ort möchtest du ansehen? Er bleibt auf deinem Handy. '
            'Beim Eintippen fragt die App nur den freien Kartendienst '
            'OpenStreetMap nach dem Namen.');
    if (o == null || !mounted) return;
    try {
      final alle =
          await OrtslinienSpeicher.dazu(LinienOrt(o.name, o.lat, o.lng));
      if (mounted) setState(() => _orte = alle);
    } catch (e) {
      debugPrint('Ortslinien: $e');
      if (mounted) {
        WBToast.error(context, 'Das Speichern hat nicht geklappt.');
      }
    }
  }

  Future<void> _entfernen(LinienOrt o) async {
    try {
      final alle = await OrtslinienSpeicher.weg(o);
      if (mounted) setState(() => _orte = alle);
    } catch (e) {
      debugPrint('Ortslinien: $e');
      if (mounted) {
        WBToast.error(context, 'Das Löschen hat nicht geklappt.');
      }
    }
  }

  Future<void> _karte({LinienOrt? ort, int wunsch = 0}) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => OrtslinienKarteScreen(
            linien: _linien, orte: _orte, start: ort, wunsch: wunsch)));
    if (widget.orte != null) return;
    try {
      final alle = await OrtslinienSpeicher.laden();
      if (mounted) setState(() => _orte = alle);
    } catch (e) {
      debugPrint('Ortslinien: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final daten = _daten;
    return AusbauSeite(
      titel: 'Deine Orte auf der Welt',
      children: [
        const AusbauFoto('ortslinien',
            label: 'Weltkarte und Kompass auf einem Holztisch'),
        const SizedBox(height: 16),
        const Text(
            'Im Moment deiner Geburt ging irgendwo auf der Erde gerade die '
            'Venus auf, anderswo stand die Sonne am höchsten. Verbindet man '
            'diese Orte, entstehen Linien quer über die Welt. Der '
            'amerikanische Astrologe Jim Lewis hat daraus in den 1970er '
            'Jahren seine Methode gemacht: Wohnst oder reist du nahe an '
            'einer Linie, soll das Thema dieses Planeten stärker werden.',
            style: geburtText),
        const SizedBox(height: 18),
        if (_laedt)
          const WissenLaden('Ich lade deine Geburtsdaten …')
        else if (daten == null)
          BirthDateHint(
              text: 'Für deine Linien braucht die App Datum, genaue Uhrzeit '
                  'und Ort deiner Geburt.',
              onReturn: () => unawaited(_laden()))
        else if (!daten.zeitBekannt)
          _ohneZeit()
        else
          ..._ergebnis(daten),
        const SizedBox(height: 24),
        const Text('Woher das kommt', style: ausbauStark),
        const SizedBox(height: 6),
        const Text(
            'Die Lage der Linien ist reine Astronomie und wird auf deinem '
            'Handy berechnet. Was sie bedeuten, ist astrologische Deutung '
            'nach Jim Lewis und nicht wissenschaftlich belegt. Die Texte sind '
            'unsere eigenen Kurzfassungen. Als nah zählt hier alles bis 800 '
            'Kilometer; eine feste Regel gibt es dafür nicht.',
            style: geburtKlein),
        for (final q in ortslinienQuellen.entries) QuelleLink(q.key, q.value),
        const SizedBox(height: 4),
        const Text('Karte: $wbSatelliteCreditText', style: geburtKlein),
      ],
    );
  }

  Widget _ohneZeit() => WBPanel(
        world: WBWorld.energie,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Deine Geburtszeit fehlt noch', style: ausbauStark),
            const SizedBox(height: 6),
            const Text(
                'Die Erde dreht sich in vier Minuten um ein Grad weiter, am '
                'Äquator sind das 111 Kilometer. Ohne Uhrzeit lassen sich '
                'keine Linien zeichnen. Du findest sie oft in der '
                'Geburtsurkunde, beim Standesamt oder im Mutterpass.',
                style: geburtText),
            const SizedBox(height: 12),
            FilledButton.icon(
              style: ausbauKnopf,
              onPressed: () async {
                await Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) =>
                        const ProfileEditorScreen(world: 'energie')));
                if (mounted) unawaited(_laden());
              },
              icon: const Icon(Icons.edit, size: 20),
              label: const Text('Uhrzeit eintragen'),
            ),
          ],
        ),
      );

  List<Widget> _ergebnis(GeburtDaten daten) {
    final wunsch = ortslinienWuensche[_wunsch];
    final linien = [
      for (final id in wunsch.linien)
        for (final l in _linien)
          if (l.id == id) l,
    ];
    final treffer = _staedte(linien);
    return [
      Text(
          'Berechnet für den ${datumLang(daten.person.birthDate)}, '
          '${uhrzeit(daten.local)} Uhr'
          '${daten.ortBekannt ? ', ${daten.person.place.trim()}' : ''}.',
          style: geburtKlein),
      if (!daten.ortBekannt)
        const AusbauHinweis(
            'Im Profil fehlt der Geburtsort. Die App rechnet mit der dort '
            'gespeicherten Zeitzone. Trag den Ort ein, damit die Linien '
            'sicher stimmen.'),
      const SizedBox(height: 14),
      const Text('Wonach suchst du?', style: ausbauStark),
      WBTabs(
        world: WBWorld.energie,
        labels: [for (final w in ortslinienWuensche) w.name],
        selected: _wunsch,
        onSelected: (i) => setState(() => _wunsch = i),
      ),
      const SizedBox(height: 12),
      Semantics(
        button: true,
        label: 'Karte mit deinen Linien groß öffnen',
        excludeSemantics: true,
        onTap: () => unawaited(_karte(wunsch: _wunsch + 1)),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => unawaited(_karte(wunsch: _wunsch + 1)),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 280,
              child: AbsorbPointer(
                child: OrtslinienKarte(
                    key: ValueKey(_wunsch), linien: linien, orte: _orte),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 10),
      FilledButton.icon(
        style: ausbauKnopf,
        onPressed: () => unawaited(_karte()),
        icon: const Icon(Icons.map, size: 20),
        label: const Text('Große Karte öffnen'),
      ),
      const SizedBox(height: 20),
      Text('${wunsch.name}: Städte an deinen Linien', style: ausbauStark),
      const SizedBox(height: 8),
      if (treffer.isEmpty)
        const Text(
            'Keine größere Stadt liegt nahe an diesen Linien. Schau auf der '
            'großen Karte, welche Gegend sie streifen.',
            style: geburtText),
      for (final (ort, n) in treffer)
        _ortZeile(ort, '${n.linie.name}, ${entfernungText(n.km)}'),
      if (treffer.isNotEmpty) ...[
        const SizedBox(height: 14),
        SpiritForYou(
          meaning: '${treffer.first.$1.name} liegt an deiner Linie '
              '${treffer.first.$2.linie.name}. '
              '${ortslinienTexte[treffer.first.$2.linie.id]}',
          today: 'Du musst nicht hinfliegen. Koch ein Gericht aus dieser '
              'Gegend, hör Musik von dort oder schreib einem Menschen, der '
              'dort lebt.',
          question: 'An welchem Ort warst du bisher am meisten du selbst?',
          source: 'Deine Orte auf der Welt',
        ),
      ],
      const SizedBox(height: 22),
      const Text('Deine Orte', style: ausbauStark),
      const SizedBox(height: 8),
      if (_orte.isEmpty)
        const Text(
            'Noch leer. Füge deinen Wohnort hinzu, einen Urlaubsort oder eine '
            'Stadt, von der du träumst.',
            style: geburtText),
      for (final o in _orte)
        _ortZeile(o, _kurz(o), onWeg: () => unawaited(_entfernen(o))),
      ..._vergleich(),
      const SizedBox(height: 6),
      OutlinedButton.icon(
        style: ausbauLeise,
        onPressed: _neuerOrt,
        icon: const Icon(Icons.add, size: 20),
        label: const Text('Ort hinzufügen'),
      ),
    ];
  }

  /// Your places side by side: which one lies closest to one of your lines.
  List<Widget> _vergleich() {
    if (_orte.length < 2) return const [];
    final reihe = [
      for (final o in _orte)
        if (naheLinien(_linien, o.lat, o.lng) case final nah
            when nah.isNotEmpty)
          (o, nah.first),
    ]..sort((a, b) => a.$2.km.compareTo(b.$2.km));
    final ohne = _orte.length - reihe.length;
    return [
      const SizedBox(height: 10),
      const Text('Deine Orte im Vergleich', style: ausbauStark),
      const Text('Entfernung in Luftlinie', style: geburtKlein),
      const SizedBox(height: 6),
      if (reihe.isEmpty)
        const Text('Keiner deiner Orte liegt nahe an einer deiner Linien.',
            style: geburtText)
      else ...[
        Text(
            'Am nächsten an einer Linie liegt ${reihe.first.$1.name}: '
            '${reihe.first.$2.linie.name}, '
            '${entfernungText(reihe.first.$2.km)}.',
            style: geburtText),
        for (final (o, n) in reihe.skip(1))
          Text('${o.name}: ${n.linie.name}, ${entfernungText(n.km)}',
              style: geburtKlein),
      ],
      if (ohne > 0 && reihe.isNotEmpty)
        Text(
            ohne == 1
                ? 'Ein Ort liegt an keiner Linie.'
                : '$ohne Orte liegen an keiner Linie.',
            style: geburtKlein),
      const SizedBox(height: 8),
    ];
  }

  String _kurz(LinienOrt o) {
    final nah = naheLinien(_linien, o.lat, o.lng);
    return nah.isEmpty
        ? 'Keine Linie in der Nähe'
        : '${nah.first.linie.name}, ${entfernungText(nah.first.km)}';
  }

  /// The closest cities, each with its nearest line of the wish.
  List<(LinienOrt, NaheLinie)> _staedte(List<Ortslinie> linien) {
    final alle = <(LinienOrt, NaheLinie)>[];
    for (final s in ortslinienStaedte) {
      final nah = naheLinien(linien, s.lat, s.lng, bis: 500);
      if (nah.isNotEmpty) alle.add((s, nah.first));
    }
    alle.sort((a, b) => a.$2.km.compareTo(b.$2.km));
    return alle.take(4).toList();
  }

  Widget _ortZeile(LinienOrt o, String text, {VoidCallback? onWeg}) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: WBPanel(
          world: WBWorld.energie,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          onTap: () => unawaited(_karte(ort: o)),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(o.name, style: geburtText),
                    Text(text, style: geburtKlein),
                  ],
                ),
              ),
              if (onWeg == null)
                const SizedBox(
                  height: 48,
                  child: Icon(Icons.arrow_forward_ios,
                      size: 16, color: Colors.white54),
                )
              else
                IconButton(
                  tooltip: '${o.name} entfernen',
                  onPressed: onWeg,
                  icon: const Icon(Icons.close, color: Colors.white60),
                ),
            ],
          ),
        ),
      );
}
