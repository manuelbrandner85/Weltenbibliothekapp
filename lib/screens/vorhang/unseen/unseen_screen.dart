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
import '../../../widgets/live/live_picture.dart';
import '../../../widgets/wb/wb_photo_tile.dart';
import '../../../widgets/wb/wb_satellite_map.dart';
import '../../../widgets/wb/wb_wiki_picture.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/ki_bild.dart';
import '../../../widgets/welten/pages_bild.dart';
import '../../../widgets/welten/themen_videos.dart';
import '../../../widgets/welten/wissen_bausteine.dart' show QuelleLink;
import '../../shared/akten/akten_screen.dart';
import 'unseen_groups.dart';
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

  /// Title of the chosen group, or null for all.
  String? _gruppe;

  @override
  Widget build(BuildContext context) {
    final gruppen = unseenGruppen();
    Widget head(String title) => Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 2),
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: const TextStyle(
                  color: Color(0xFFE8D6A0),
                  fontSize: 18,
                  fontWeight: FontWeight.w600),
            ),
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
          // Shortcut to one group; without a choice all stand below each other.
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final g in gruppen)
                ChoiceChip(
                  label: Text(g.titel),
                  selected: _gruppe == g.titel,
                  onSelected: (on) =>
                      setState(() => _gruppe = on ? g.titel : null),
                ),
            ],
          ),
          if (_gruppe == null) ...[
            head('Fall der Woche'),
            switch (caseOfTheWeek(DateTime.now())) {
              final AktenThema t => _AktenZeile(t),
              final UnseenEntry e => Column(children: unseenRows(context, [e])),
              _ => const SizedBox.shrink(),
            },
          ],
          for (final g in gruppen)
            if (_gruppe == null || _gruppe == g.titel) ...[
              head(g.titel),
              Text(g.satz, style: _quiet),
              const SizedBox(height: 4),
              for (final w in g.wege) _WegZeile(w),
            ],
        ],
      ],
    );
  }
}

/// One way of a group.
class _WegZeile extends StatelessWidget {
  const _WegZeile(this.weg);

  final UnseenWeg weg;

  @override
  Widget build(BuildContext context) {
    final thema = weg.thema;
    if (thema != null) return _AktenZeile(thema);
    final foto = weg.foto;
    if (foto != null) {
      return WBPhotoRow(
        photo: foto,
        icon: weg.icon,
        label: weg.label,
        sub: weg.sub,
        onTap: () => weg.oeffnen(context),
      );
    }
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: SizedBox(
        width: 48,
        child: Icon(weg.icon, color: const Color(0xFFE8D6A0)),
      ),
      title: Text(weg.label, style: _text),
      subtitle: Text(weg.sub, style: _quiet),
      trailing: const Icon(Icons.chevron_right, color: Colors.white38),
      onTap: () => weg.oeffnen(context),
    );
  }
}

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
