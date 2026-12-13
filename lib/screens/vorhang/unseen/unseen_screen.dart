// "Übernatürliches": own area inside Vorhang with its own search and map.

import 'dart:convert';

import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/akten/akten_katalog.dart';
import '../../../data/unseen.dart';
import '../../../data/unseen_world.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/beleg_staerke.dart'
    show kBelegtText, kBerichtetText, kOffenText, kWiderlegtText;
import '../../../widgets/live/live_picture.dart';
import '../../../widgets/wb/wb_photo_tile.dart';
import '../../../widgets/wb/wb_satellite_map.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../shared/akten/akten_screen.dart';
import 'unseen_archive_screen.dart';
import 'unseen_checker_screen.dart';
import 'unseen_people_screen.dart';
import 'unseen_world_screen.dart';

const _text = TextStyle(color: Colors.white, fontSize: 16, height: 1.45);
const _quiet = TextStyle(color: Colors.white70, fontSize: 14, height: 1.4);

/// How sure an entry is, in words.
/// Same words as the shared BelegStaerke widget.
const proofText = {
  Proof.belegt: kBelegtText,
  Proof.berichtet: kBerichtetText,
  Proof.offen: kOffenText,
  Proof.widerlegt: kWiderlegtText,
};

void _go(BuildContext context, Widget screen) => Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );

/// Entries whose title, place or text contains [words].
List<UnseenEntry> findUnseen(String words, [List<UnseenEntry>? entries]) {
  final w = words.trim().toLowerCase();
  final all = entries ??
      const [
        ...unseenPlaces,
        ...unseenCases,
        ...unseenBeings,
        ...unseenLegends,
        ...unseenNearDeath,
        ...unseenMore,
        ...unseenCalm,
      ];
  return [
    for (final e in all)
      if ('${e.title} ${e.sub} ${e.told} ${e.known}'.toLowerCase().contains(w))
        e,
  ];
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
      List<UnseenEntry> entries,
    ) =>
        way(photo, icon, label, sub,
            UnseenListScreen(title: label, entries: entries));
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
          'Was Menschen erleben, was belegt ist und was offen bleibt. '
          'Bei allem steht dabei, wie sicher es ist.',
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
          head('Nachschlagen'),
          list('yurei', Icons.public, 'Lexikon der Wesen',
              '${unseenBeings.length} Wesen aus aller Welt', unseenBeings),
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
              'Was geschah, was dafür und dagegen spricht', unseenCases),
          list('irrlicht', Icons.nights_stay, 'Nahtod',
              'Berichte und große Studien', unseenNearDeath),
          list('lemuren', Icons.explore, 'Sind wir mehr?',
              'Energie des Menschen und starke Hinweise', unseenMore),
          way('greyfriar', Icons.forum, 'Frag das Archiv',
              'Antworten nur aus dieser Sammlung', const AskArchiveScreen()),
          head('Originale'),
          way('gespensterschiff', Icons.photo_library, 'Bilder, Filme, Akten',
              'Echte Aufnahmen mit Herkunft', const UnseenArchiveScreen()),
          head('Orte'),
          list('weissefrau', Icons.place, 'Spukorte',
              '${unseenPlaces.length} Orte mit Geschichte', unseenPlaces),
          way('wildejagd', Icons.map, 'Sagen aus deiner Gegend',
              'Mit Karte und Entfernung', const LegendsScreen()),
          way('llorona', Icons.public, 'Weltkarte der Spukorte',
              '${hauntedPins.length} Orte', const HauntedWorldScreen()),
          head('Selbst prüfen'),
          way(
              'kopfloser',
              Icons.help_outline,
              'Spuk-Prüfer',
              'Etwas erlebt? Mögliche Ursachen finden',
              const UnseenCheckerScreen()),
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
            title: Text(e.title, style: _text),
            subtitle: Text('${e.sub}\n${proofText[e.proof]}', style: _quiet),
            isThreeLine: true,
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
  });

  final String title;
  final List<UnseenEntry> entries;

  @override
  State<UnseenListScreen> createState() => _UnseenListScreenState();
}

class _UnseenListScreenState extends State<UnseenListScreen> {
  String _words = '';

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
          ...unseenRows(context, findUnseen(_words, widget.entries)),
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
          MarkerLayer(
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
        if (e.wiki != null) _WikiPicture(article: e.wiki!),
        const SizedBox(height: 12),
        Text('${e.sub}. ${proofText[e.proof]}.', style: _quiet),
        ...part('Was erzählt wird', e.told),
        if (e.pro != null) ...[
          ...part('Was dafür spricht', e.pro!),
          ...part('Was dagegen spricht', e.known),
        ] else
          ...part('Was man weiß', e.known),
      ],
    );
  }
}

/// Real picture of the article, with a link to its origin.
class _WikiPicture extends StatefulWidget {
  const _WikiPicture({required this.article});

  final String article;

  @override
  State<_WikiPicture> createState() => _WikiPictureState();
}

class _WikiPictureState extends State<_WikiPicture> {
  late final bool _english = widget.article.startsWith('en:');
  late final String _host = '${_english ? 'en' : 'de'}.wikipedia.org';
  late final String _title =
      (_english ? widget.article.substring(3) : widget.article)
          .replaceAll(' ', '_');
  late final Future<String?> _picture = _load();

  Future<String?> _load() async {
    try {
      final r = await http
          .get(Uri.https(_host, '/api/rest_v1/page/summary/$_title'))
          .timeout(const Duration(seconds: 12));
      if (r.statusCode != 200) return null;
      final data = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
      return (data['thumbnail'] as Map<String, dynamic>?)?['source'] as String?;
    } catch (_) {
      // The page works without the picture.
      return null;
    }
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FutureBuilder<String?>(
            future: _picture,
            builder: (_, s) => s.data == null
                ? const SizedBox.shrink()
                : ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      s.data!,
                      width: double.infinity,
                      height: 260,
                      fit: BoxFit.contain,
                      alignment: Alignment.centerLeft,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  ),
          ),
          TextButton.icon(
            onPressed: () => launchUrl(
              Uri.https(_host, '/wiki/$_title'),
              mode: LaunchMode.externalApplication,
            ),
            icon: const Icon(Icons.open_in_new, size: 18),
            label: Text(
              _english
                  ? 'Quelle und Bildrechte: Wikipedia (englisch)'
                  : 'Quelle und Bildrechte: Wikipedia',
            ),
          ),
        ],
      );
}
