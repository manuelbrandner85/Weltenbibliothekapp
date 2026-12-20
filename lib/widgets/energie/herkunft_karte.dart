// Where a Spirit tool comes from: what the tradition says, its history, what
// is known about it, old pictures and matching videos from the archive.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/akten/akten_modell.dart';
import '../../data/iging_bilder.dart';
import '../../data/runen_bilder.dart';
import '../../data/spirit_ueberlieferung.dart';
import '../../data/werkzeug_bilder.dart';
import '../../screens/shared/akten/akten_screen.dart';
import '../../screens/shared/mediathek_screen.dart' show ArchivVideoScreen;
import '../../services/archive_video_service.dart';
import '../welten/wissen_bausteine.dart';
import '../wb/wb_box_decoration.dart';

/// Title of the tool to the key in [ueberlieferungen] and [_videoTitel].
const werkzeugHerkunft = <String, String>{
  'Numerologie': 'numerologie',
  'Alltags-Numerologie': 'alltagszahlen',
  'Ihr zwei': 'numerologie',
  'Chakren': 'chakren',
  'Kabbala': 'kabbala',
  'Hermetik': 'hermetik',
  'Reality-Check': 'hermetik',
  'Gematria': 'gematria',
  'Mondkalender': 'mondkalender',
  'Mondphasen': 'mondkalender',
  'Geburtshoroskop 360°': 'horoskop',
  'Planeten & Transite': 'horoskop',
  'Human Design': 'human_design',
  'Biorhythmus': 'biorhythmus',
  'Tarot': 'tarot',
  'Tarot-Orakel': 'tarot',
  'Tarot-Lexikon': 'tarot',
  'Runen-Orakel': 'runen',
  'Galdr-Meditation': 'runen',
  'Binderune': 'runen',
  'I-Ging Münzwurf': 'iging',
  'Kristalle': 'kristalle',
  'Kristall-Finder': 'kristalle',
  'Kristall-Kombi': 'kristalle',
  'Kristall-Foto-KI': 'kristalle',
  'Geburtsstein-Matcher': 'kristalle',
  'Meine Kristalle': 'kristalle',
  'Pendel': 'pendel',
  'Aura-Quiz': 'aura',
  'Akasha-Chronik': 'akasha',
  'Frequenzen': 'frequenzen',
  'Frequenz-Generator': 'frequenzen',
  'Traumdeutung': 'traum',
  'Traum-Muster KI': 'traum',
  'Schamanen-Reise': 'schamanen',
  'Trommel-Timer': 'schamanen',
  'Krafttiere': 'krafttiere',
  'Yoga Asanas': 'yoga',
  'Mantras': 'mantras',
  'Mantra-Guide': 'mantras',
  'Mantra-Praxis': 'mantras',
  'Tages-Mantra': 'mantras',
  'Enneagramm': 'enneagramm',
  'Ikigai': 'ikigai',
  'Handlinien': 'handlinien',
  'Heilige Geometrie': 'geometrie',
  'Astralreisen': 'astralreise',
  'Jahreshoroskop': 'jahreshoroskop',
  'Chinesisches Horoskop': 'chinesisch',
  'Maya und Baumkreis': 'maya',
  'Vedisches Horoskop': 'vedisch',
  'Feng Shui': 'feng_shui',
  'Lo-Shu-Quadrat': 'lo_shu',
  'Namen vergleichen': 'numerologie',
  'Planetenstunden': 'planetenstunden',
  'Guter Tag': 'guter_tag',
  'Jahresherrscher': 'profektion',
  'Tarot-Geburtskarte': 'geburtskarte',
  'Buchorakel': 'buchorakel',
  'Neumond-Wünsche': 'neumond',
};

/// Old pictures by key.
const herkunftBilder = <String, List<AktenBild>>{
  'iging': [igingLeibnizBild, igingDruckBild],
  'runen': runenFunde,
  ...werkzeugBilder,
};

/// Titles of the archive videos that belong to a tool. Only those that are
/// really in the archive are shown.
const _videoTitel = <String, List<String>>{
  'runen': ['Runen - Klang'],
  'pendel': ['Geist und Materie: Im Gespr'],
  'schamanen': ['Transpersonale Psychologie'],
  'horoskop': ['Hermetische Astrologie'],
  'chakren': ['Meridian System'],
  'yoga': ['Samadhi'],
  'geometrie': ['Heilige Geometrie', 'Blume des Lebens'],
};

class HerkunftKarte extends StatefulWidget {
  const HerkunftKarte(this.schluessel, {super.key});

  /// Key in [ueberlieferungen].
  final String schluessel;

  @override
  State<HerkunftKarte> createState() => _HerkunftKarteState();
}

class _HerkunftKarteState extends State<HerkunftKarte> {
  static const _text =
      TextStyle(color: Color(0xFFF3ECE0), fontSize: 16, height: 1.5);
  List<ArchiveVideo> _videos = const [];

  @override
  void initState() {
    super.initState();
    final titel = _videoTitel[widget.schluessel];
    if (titel != null) _lade(titel);
  }

  Future<void> _lade(List<String> titel) async {
    final gefunden = [
      for (final t in titel)
        ...await ArchiveVideoService.instance.fetchByTitle(t),
    ];
    if (mounted && gefunden.isNotEmpty) setState(() => _videos = gefunden);
  }

  @override
  Widget build(BuildContext context) {
    final u = ueberlieferungen[widget.schluessel];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (u != null) ...[
          const WissenTitel('Was man damit verbindet'),
          Text(u.tradition, style: _text),
          const WissenTitel('Woher es kommt'),
          Text(u.herkunft, style: _text),
          const WissenTitel('Was man darüber weiß'),
          Text(u.wirkung, style: _text),
        ],
        for (final b
            in herkunftBilder[widget.schluessel] ?? const <AktenBild>[])
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: AktenBildKarte(WBWorld.energie, b),
          ),
        if (_videos.isNotEmpty) ...[
          const WissenTitel('Videos aus dem Archiv'),
          for (final v in _videos)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.play_circle_outline,
                  color: Color(0xFFEBBE3A)),
              title: Text(v.title, style: _text),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ArchivVideoScreen(
                      video: v, primary: const Color(0xFFEBBE3A)),
                ),
              ),
            ),
        ],
        if (u != null) QuelleLink(u.quelle, u.url),
      ],
    );
  }
}
