// Shared look of the knowledge rooms (Weltenbibliothek 7.0, items 28-37):
// world colours and names, the photo header, calm cards and the row of
// rooms on the knowledge tab.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../widgets/wb/wb_box_decoration.dart';

const wrWeltFarben = {
  'materie': Color(0xFF1970FF),
  'energie': Color(0xFF9E38FF),
  'vorhang': Color(0xFFEBBE3A),
  'ursprung': Color(0xFF00E9BB),
};

const wrWeltNamen = {
  'materie': 'Materie',
  'energie': 'Energie',
  'vorhang': 'Vorhang',
  'ursprung': 'Ursprung',
};

/// What each world looks at, in one line.
const wrWeltBlick = {
  'materie': 'Was man sehen und messen kann',
  'energie': 'Was man spüren und üben kann',
  'vorhang': 'Was dahintersteckt',
  'ursprung': 'Was die Alten erzählten',
};

/// Readable tone of a world colour on the dark page.
Color wrHell(String welt) =>
    Color.lerp(wrWeltFarben[welt] ?? Colors.white, Colors.white, 0.35)!;

const wrText = TextStyle(color: Colors.white70, fontSize: 15.5, height: 1.5);
const wrLeise = TextStyle(color: Colors.white54, fontSize: 13.5, height: 1.4);
const wrTitel = TextStyle(
    color: Colors.white,
    fontSize: 17,
    fontWeight: FontWeight.w600,
    height: 1.3);

/// Photo at the top of a room with a short line under it.
class WrKopf extends StatelessWidget {
  const WrKopf({
    super.key,
    required this.foto,
    required this.text,
    this.hoehe = 170,
  });

  /// Asset of the app.
  final String foto;
  final String text;
  final double hoehe;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                height: hoehe,
                width: double.infinity,
                child: Stack(fit: StackFit.expand, children: [
                  Image.asset(foto,
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                      errorBuilder: (_, __, ___) =>
                          const ColoredBox(color: Color(0xFF15161A))),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x00000000), Color(0x99000000)],
                      ),
                    ),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 12),
            Text(text, style: wrText),
          ],
        ),
      );
}

/// A calm card, optionally with a world colour line on the left.
class WrKarte extends StatelessWidget {
  const WrKarte({
    super.key,
    required this.child,
    this.welt,
    this.onTap,
    this.padding = const EdgeInsets.fromLTRB(16, 14, 16, 14),
  });

  final Widget child;
  final String? welt;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final farbe = welt == null ? null : wrWeltFarben[welt];
    final radius = BorderRadius.circular(14);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DecoratedBox(
        decoration: WBBoxDecoration(
          color: const Color(0xFF15161A),
          borderRadius: radius,
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (farbe != null)
                    Container(
                      width: 4,
                      margin: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: farbe,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  Expanded(child: Padding(padding: padding, child: child)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small coloured dot with the name of a world.
class WrWeltMarke extends StatelessWidget {
  const WrWeltMarke(this.welt, {super.key});
  final String welt;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: wrWeltFarben[welt] ?? Colors.white54,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(wrWeltNamen[welt] ?? 'Ganze App',
              style: TextStyle(color: wrHell(welt), fontSize: 13)),
        ],
      );
}

/// Button to the next room, used at the end of a page.
class WrWeiter extends StatelessWidget {
  const WrWeiter(
      {super.key, required this.icon, required this.text, required this.onTap});
  final IconData icon;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: onTap,
          icon: Icon(icon, color: Colors.white70, size: 20),
          label: Text(text,
              style: const TextStyle(color: Colors.white, fontSize: 15)),
        ),
      );
}

/// Honest note when a source did not answer.
class WrHinweis extends StatelessWidget {
  const WrHinweis(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(Icons.info_outline_rounded,
                size: 16, color: Colors.white54),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: wrLeise)),
        ]),
      );
}

Future<T?> wrOeffne<T>(BuildContext context, Widget seite) =>
    Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => seite));
