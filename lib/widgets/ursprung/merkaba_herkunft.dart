// Where the word Merkaba comes from, below the turning model.

import '../lektion/lektion_quellen.dart';
import '../wb/wb_material.dart';

class MerkabaHerkunft extends StatelessWidget {
  const MerkabaHerkunft({super.key});

  static const _gold = Color(0xFFFFD479);

  static const _quellen = [
    {
      'title': 'Jewish Encyclopedia: Merkabah (englisch)',
      'url': 'https://www.jewishencyclopedia.com/articles/10698-merkabah',
    },
    {
      'title': 'Wikipedia: Stern aus zwei Tetraedern (englisch)',
      'url': 'https://en.wikipedia.org/wiki/Stellated_octahedron',
    },
    {
      'title': 'Mitschrift zur Atemübung von Drunvalo Melchizedek (englisch)',
      'url': 'https://www.iasos.com/metaphys/merkabah/',
    },
  ];

  @override
  Widget build(BuildContext context) {
    const stil = TextStyle(color: Colors.white70, fontSize: 16, height: 1.5);
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Woher der Name kommt',
            style: TextStyle(
              color: _gold,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Merkaba ist Hebräisch und heißt Wagen. Der Prophet Ezechiel '
            'beschreibt in der Bibel einen Thronwagen Gottes mit Rädern und '
            'geflügelten Wesen. Jüdische Mystiker suchten später mit Fasten, '
            'Gebet und Gesang eine Reise durch die Himmel bis zu diesem Thron.',
            style: stil,
          ),
          SizedBox(height: 12),
          Text(
            'Der Stern aus zwei ineinandergesteckten Tetraedern ist eine Figur '
            'der Mathematik. Johannes Kepler nannte ihn 1609 Stella octangula. '
            'Mit dem Wort Merkaba verband ihn erst Drunvalo Melchizedek im 20. '
            'Jahrhundert. Für ihn ist der Stern ein Lichtfeld um den Körper, '
            'das man mit Atemübungen weckt. In den alten jüdischen Texten '
            'steht davon nichts.',
            style: stil,
          ),
          LektionQuellen(_quellen, farbe: _gold),
        ],
      ),
    );
  }
}
