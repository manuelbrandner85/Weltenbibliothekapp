// "Übernatürliches": own area inside Vorhang with its own search and map.

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:weltenbibliothek/utils/map_clustering_helper.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/akten/akten_katalog.dart';
import '../../../data/akten/akten_modell.dart';
import '../../../data/unseen.dart';
import '../../../data/unseen_world.dart';
import '../../../data/vorhang/raetsel.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/karten/karten_ort_seite.dart';
import '../../../widgets/live/live_picture.dart';
import '../../../widgets/wb/wb_photo_tile.dart';
import '../../../widgets/wb/wb_satellite_map.dart';
import '../../../widgets/wb/wb_wiki_picture.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/ki_bild.dart';
import '../../../widgets/welten/pages_bild.dart';
import '../../../widgets/welten/themen_videos.dart';
import '../../../widgets/welten/wissen_bausteine.dart' show QuelleLink;
import '../../materie/ufo_sightings_screen.dart';
import '../../shared/akten/akten_screen.dart';
import 'unseen_archive_screen.dart';
import 'unseen_checker_screen.dart';
import 'unseen_people_screen.dart';
import 'unseen_world_screen.dart';
import '../../../utils/suche.dart';

const _text = TextStyle(color: Colors.white, fontSize: 16, height: 1.45);
const _quiet = TextStyle(color: Colors.white70, fontSize: 14, height: 1.4);

void _go(BuildContext context, Widget screen) => Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );

/// Entries whose title, place or text contains [words].
List<UnseenEntry> findUnseen(String words, [Iterable<UnseenEntry>? entries]) {
  final w = words.trim().toLowerCase();
  final all = entries ??
      <UnseenEntry>{
        // A set: places that are also a legend stand in both lists.
        ...unseenPlaces,
        ...unseenCases,
        ...unseenBeings,
        ...unseenLegends,
        ...unseenNearDeath,
        ...unseenMore,
        ...unseenCalm,
      };
  return [
    for (final e in all)
      if (sucheTrifft(w, [e.title, e.sub, e.told, e.known])) e,
  ];
}

/// Other entries that tell nearly the same as [e].
List<UnseenEntry> relatedUnseen(UnseenEntry e) {
  final titles = {
    for (final g in unseenVerwandt)
      if (g.contains(e.title)) ...g,
  }..remove(e.title);
  if (titles.isEmpty) return const [];
  return [
    for (final o in findUnseen(''))
      if (titles.contains(o.title)) o,
  ];
}

/// Dossier with this id, or null.
AktenThema? aktenThema(String id) {
  for (final b in alleAktenBereiche) {
    for (final t in b.themen) {
      if (t.id == id) return t;
    }
  }
  return null;
}

/// One riddle or famous case for the week of [day], the same for everybody.
Object caseOfTheWeek(DateTime day) {
  final all = <Object>[
    ...unseenCases,
    for (final b in raetselBereiche)
      if (b.hinweis.isEmpty) ...b.themen,
  ];
  // Monday 5 January 1970 starts week 1.
  final days = DateTime.utc(day.year, day.month, day.day)
      .difference(DateTime.utc(1970, 1, 5))
      .inDays;
  // Steps of 11 mix cases and riddles.
  return all[(days ~/ 7 * 11) % all.length];
}

/// Start page of the area.
class UnseenScreen extends StatefulWidget {
  const UnseenScreen({super.key});

  @override
  State<UnseenScreen> createState() => _UnseenScreenState();
}

class _UnseenScreenState extends State<UnseenScreen> {
  String _words = '';

  @override
  Widget build(BuildContext context) {
    Widget way(
      String photo,
      IconData icon,
      String label,
      String sub,
      Widget screen,
    ) =>
        WBPhotoRow(
          photo: 'assets/ghosts/$photo.webp',
          icon: icon,
          label: label,
          sub: sub,
          onTap: () => _go(context, screen),
        );
    Widget list(
      String photo,
      IconData icon,
      String label,
      String sub,
      List<UnseenEntry> entries, {
      Map<String, List<String>> arten = const {},
    }) =>
        way(photo, icon, label, sub,
            UnseenListScreen(title: label, entries: entries, arten: arten));
    Widget head(String title) => Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 4),
          child: Text(
            title,
            style: const TextStyle(color: Color(0xFFE8D6A0), fontSize: 16),
          ),
        );
    return WBSubPage(
      world: WBWorld.vorhang,
      title: 'Übernatürliches',
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: const SizedBox(
            height: 180,
            child: LivePicture('assets/ghosts/oben.webp', shade: 0),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Bei jedem Thema steht, was erzählt wird und was man weiß. '
          'Was du davon hältst, entscheidest du selbst.',
          style: _text,
        ),
        const SizedBox(height: 12),
        _SearchField(
          hint: 'Ort, Wesen oder Erlebnis suchen',
          onChanged: (w) => setState(() => _words = w),
        ),
        const SizedBox(height: 12),
        if (_words.trim().length > 1)
          ...unseenRows(context, findUnseen(_words))
        else ...[
          head('Fall der Woche'),
          switch (caseOfTheWeek(DateTime.now())) {
            final AktenThema t => _AktenZeile(t),
            final UnseenEntry e => Column(children: unseenRows(context, [e])),
            _ => const SizedBox.shrink(),
          },
          head('Rätsel der Welt'),
          for (final b in raetselBereiche)
            WBPhotoRow(
              photo: b.foto,
              icon: Icons.article_outlined,
              label: b.titel,
              sub: b.kurz,
              onTap: () => _go(context,
                  AktenBereichScreen(world: WBWorld.vorhang, bereich: b)),
            ),
          for (final (name, label, sub) in _materieFaelle)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.location_on, color: Color(0xFFE8D6A0)),
              title: Text(label, style: _text),
              subtitle: Text(sub, style: _quiet),
              trailing: const Icon(Icons.chevron_right, color: Colors.white38),
              onTap: () => kartenOrtOeffnen(context, 'materie', name),
            ),
          head('Nachschlagen'),
          list('yurei', Icons.public, 'Lexikon der Wesen',
              '${unseenBeings.length} Wesen aus aller Welt', unseenBeings,
              arten: unseenArten),
          WBPhotoRow(
            photo: aktenUebernatuerlich.first.foto,
            icon: Icons.article_outlined,
            label: 'Fabelwesen',
            sub: 'Meerjungfrau, Drache, Einhorn und ihre Funde',
            onTap: () => _go(
                context,
                AktenBereichScreen(
                    world: WBWorld.vorhang,
                    bereich: aktenUebernatuerlich.first)),
          ),
          way('banshee', Icons.hub, 'Wesen im Vergleich',
              'Ferne Völker, dieselbe Gestalt', const SameBeingsScreen()),
          list('poltergeist', Icons.history_edu, 'Berühmte Fälle',
              'Was geschah, was dafür und dagegen spricht', unseenCases,
              arten: unseenFallArten),
          list('irrlicht', Icons.nights_stay, 'Nahtod',
              'Berichte und große Studien', unseenNearDeath),
          list('lemuren', Icons.explore, 'Sind wir mehr?',
              'Energie des Menschen und starke Hinweise', unseenMore),
          way('greyfriar', Icons.forum, 'Frag das Archiv',
              'Antworten nur aus dieser Sammlung', const AskArchiveScreen()),
          head('Mehr dazu in den Akten'),
          for (final id in const [
            'bewusstsein_tonband',
            'bewusstsein_radiaesthesie',
            'bewusstsein_mandela',
          ])
            if (aktenThema(id) case final AktenThema t) _AktenZeile(t),
          head('Originale'),
          way('gespensterschiff', Icons.photo_library, 'Bilder, Filme, Akten',
              'Echte Aufnahmen mit Herkunft', const UnseenArchiveScreen()),
          head('Orte'),
          list('weissefrau', Icons.place, 'Spukorte',
              '${unseenPlaces.length} Orte mit Geschichte', unseenPlaces),
          way('wildejagd', Icons.map, 'Sagen aus deiner Gegend',
              'Mit Karte und Entfernung', const LegendsScreen()),
          way(
              'llorona',
              Icons.public,
              'Weltkarte',
              'Spukorte, Sagen und Rätsel auf einer Karte',
              const HauntedWorldScreen()),
          head('Selbst prüfen'),
          way(
              'kopfloser',
              Icons.help_outline,
              'Spuk-Prüfer',
              'Etwas erlebt? Mögliche Ursachen finden',
              const UnseenCheckerScreen()),
          WBPhotoRow(
            photo: 'assets/images/tools/materie_fluege.webp',
            icon: Icons.radar,
            label: 'Etwas am Himmel gesehen?',
            sub: 'Melden und mit Flugzeugen und Feuerbällen vergleichen',
            onTap: () => _go(context, const UfoSightingsScreen()),
          ),
          way('blackdog', Icons.sensors, 'Magnetfeld messen',
              'Mit dem Sensor im Handy', const MagnetScreen()),
          way('rusalka', Icons.brightness_3, 'Energie der Erde heute',
              'Magnetfeld, Mond und Tagebuch', const EarthTodayScreen()),
          list('domovoi', Icons.shield, 'Schutz und Ruhe',
              'Bräuche und Hilfe bei Angst in der Nacht', unseenCalm),
          head('Gemeinsam'),
          way('zashiki', Icons.forum, 'Eigene Erlebnisse',
              'Erzählen, auch ohne Namen', const UnseenStoriesScreen()),
          way('klabautermann', Icons.nights_stay, 'Geisterstunde',
              'Jeden Freitag um 22 Uhr live', const GhostHourScreen()),
        ],
      ],
    );
  }
}

/// Cases that have their page on the map of Materie: name, title, line.
const _materieFaelle = [
  (
    'Roswell UFO Crash - New Mexico',
    'Roswell',
    'Der bekannteste Fall steht in der Welt Materie',
  ),
  (
    'Betty & Barney Hill UFO-Entführung - New Hampshire',
    'Betty und Barney Hill',
    'Zwei verlorene Stunden, ebenfalls in Materie',
  ),
  (
    'Area 51 Gründung - Nevada',
    'Area 51',
    'Das geheime Gelände in der Wüste, ebenfalls in Materie',
  ),
];

/// A dossier as a row.
class _AktenZeile extends StatelessWidget {
  const _AktenZeile(this.thema);

  final AktenThema thema;

  @override
  Widget build(BuildContext context) {
    final bild = thema.titelbild;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: bild == null
          ? const Icon(Icons.article_outlined, color: Color(0xFFE8D6A0))
          : ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: PagesBild(bild.datei, width: 56, height: 56),
            ),
      title: Text(thema.titel, style: _text),
      subtitle: Text(thema.kurz, style: _quiet),
      trailing: const Icon(Icons.chevron_right, color: Colors.white38),
      onTap: () =>
          _go(context, AktenThemaScreen(world: WBWorld.vorhang, thema: thema)),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.hint, required this.onChanged});

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => TextField(
        onChanged: onChanged,
        style: _text,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white60),
          prefixIcon: const Icon(Icons.search, color: Colors.white70),
          filled: true,
          fillColor: const Color(0x14FFFFFF),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      );
}

/// Entries as rows that open their page.
List<Widget> unseenRows(BuildContext context, List<UnseenEntry> entries) => [
      if (entries.isEmpty)
        const Text('Dazu ist hier noch nichts gesammelt.', style: _text),
      for (final e in entries)
        if (e.photo != null)
          WBPhotoRow(
            photo: e.photo!,
            icon: Icons.nights_stay,
            label: e.title,
            sub: e.sub,
            onTap: () => _go(context, UnseenEntryScreen(entry: e)),
          )
        else
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: e.ki.isEmpty
                ? null
                : ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: PagesBild(e.ki, width: 56, height: 56),
                  ),
            title: Text(e.title, style: _text),
            subtitle: Text(e.sub, style: _quiet),
            trailing: const Icon(Icons.chevron_right, color: Colors.white38),
            onTap: () => _go(context, UnseenEntryScreen(entry: e)),
          ),
    ];

/// One collection, with a map if its entries have places.
class UnseenListScreen extends StatefulWidget {
  const UnseenListScreen({
    super.key,
    required this.title,
    required this.entries,
    this.arten = const {},
  });

  final String title;
  final List<UnseenEntry> entries;

  /// Kind and the titles that belong to it, for the filter.
  final Map<String, List<String>> arten;

  @override
  State<UnseenListScreen> createState() => _UnseenListScreenState();
}

class _UnseenListScreenState extends State<UnseenListScreen> {
  String _words = '';
  String? _art;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.vorhang,
        title: widget.title,
        children: [
          if (widget.entries.first.lat != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                height: 440,
                child: UnseenMap(entries: widget.entries),
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (widget.entries.length > 12) ...[
            _SearchField(
              hint: 'Suchen',
              onChanged: (w) => setState(() => _words = w),
            ),
            const SizedBox(height: 8),
          ],
          if (widget.arten.isNotEmpty) ...[
            Wrap(
              spacing: 8,
              children: [
                for (final a in widget.arten.keys)
                  ChoiceChip(
                    label: Text(a),
                    selected: _art == a,
                    onSelected: (on) => setState(() => _art = on ? a : null),
                  ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          ...unseenRows(
            context,
            findUnseen(
              _words,
              _art == null
                  ? widget.entries
                  : widget.entries
                      .where((e) => widget.arten[_art]!.contains(e.title)),
            ),
          ),
        ],
      );
}

/// Entries with a place as pins.
class UnseenMap extends StatelessWidget {
  const UnseenMap({super.key, required this.entries});

  final List<UnseenEntry> entries;

  @override
  Widget build(BuildContext context) => FlutterMap(
        options: const MapOptions(
          initialCenter: LatLng(49.2, 10.5),
          initialZoom: 4.6,
          minZoom: 1.5,
          maxZoom: 16,
        ),
        children: [
          ...wbSatelliteLayers(context),
          MapClusteringHelper.createClusterLayer(
            clusterColor: const Color(0xFF5A4316),
            maxClusterRadius: 60,
            showPopup: false,
            markers: [
              for (final e in entries)
                Marker(
                  point: LatLng(e.lat!, e.lon!),
                  width: 44,
                  height: 44,
                  child: Semantics(
                    button: true,
                    label: e.title,
                    child: GestureDetector(
                      onTap: () => _go(context, UnseenEntryScreen(entry: e)),
                      child: const Icon(
                        Icons.location_on,
                        color: Color(0xFFE8D6A0),
                        size: 34,
                        shadows: [Shadow(blurRadius: 6)],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      );
}

/// What is told, what is known and where it comes from.
class UnseenEntryScreen extends StatelessWidget {
  const UnseenEntryScreen({super.key, required this.entry});

  final UnseenEntry entry;

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final related = relatedUnseen(e);
    final akte = aktenThema(unseenAkte[e.title] ?? '');
    List<Widget> part(String title, String text) => [
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(color: Color(0xFFE8D6A0), fontSize: 16),
          ),
          const SizedBox(height: 4),
          Text(text, style: _text),
        ];
    return WBSubPage(
      world: WBWorld.vorhang,
      title: e.title,
      children: [
        if (e.photo != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 1,
              child: LivePicture(e.photo!, shade: 0),
            ),
          ),
          const SizedBox(height: 4),
          const Text('Nachgestelltes Bild', style: _quiet),
        ],
        if (e.ki.isNotEmpty) KiBild(e.ki),
        if (e.wiki != null) WbWikiPicture(article: e.wiki!),
        const SizedBox(height: 12),
        Text(e.sub, style: _quiet),
        ...part('Was erzählt wird', e.told),
        if (e.pro != null) ...[
          ...part('Was dafür spricht', e.pro!),
          ...part('Was dagegen spricht', e.known),
        ] else
          ...part('Was man weiß', e.known),
        if (e.quellen.isNotEmpty) ...[
          const SizedBox(height: 12),
          for (final q in e.quellen) QuelleLink(q.name, q.url),
        ],
        ThemenVideos(code: 'unseen:${e.title}'),
        if (akte != null) ...[
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading:
                const Icon(Icons.article_outlined, color: Color(0xFFE8D6A0)),
            title: Text(akte.titel, style: _text),
            subtitle: const Text('Mehr dazu in den Akten', style: _quiet),
            trailing: const Icon(Icons.chevron_right, color: Colors.white38),
            onTap: () => _go(
                context, AktenThemaScreen(world: WBWorld.vorhang, thema: akte)),
          ),
        ],
        if (related.isNotEmpty) ...[
          const SizedBox(height: 20),
          const Text(
            'Verwandt damit',
            style: TextStyle(color: Color(0xFFE8D6A0), fontSize: 16),
          ),
          const SizedBox(height: 4),
          ...unseenRows(context, related),
        ],
      ],
    );
  }
}
