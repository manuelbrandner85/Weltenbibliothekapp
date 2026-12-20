// Menu on the left of every world map. Closed it is a narrow rail: sign and
// name of every tool, readable without trying them out. The first entry
// opens the wide panel with all topics of the map and how many places each
// of them has.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

/// A tool in the menu.
class KartenWerkzeug {
  const KartenWerkzeug({
    required this.icon,
    required this.label,
    required this.hilfe,
    required this.onTap,
    this.an = false,
  });

  final IconData icon;

  /// Short name under the sign.
  final String label;

  /// What it does, for the tooltip and the wide panel.
  final String hilfe;
  final VoidCallback onTap;
  final bool an;
}

/// A topic that can be shown alone.
class KartenThema {
  const KartenThema({
    required this.id,
    required this.label,
    required this.icon,
    required this.farbe,
    required this.anzahl,
    required this.an,
  });

  /// Null stands for "everything".
  final String? id;
  final String label;
  final IconData icon;
  final Color farbe;
  final int anzahl;
  final bool an;
}

class KartenMenue extends StatefulWidget {
  const KartenMenue({
    super.key,
    required this.farbe,
    required this.flaeche,
    required this.werkzeuge,
    required this.themen,
    required this.onThema,
    this.themenTitel = 'Themen',
    this.mehrfach = false,
  });

  final Color farbe;
  final Color flaeche;
  final List<KartenWerkzeug> werkzeuge;
  final List<KartenThema> themen;
  final void Function(String? id) onThema;
  final String themenTitel;

  /// Several topics at once: the panel stays open after a tap.
  final bool mehrfach;

  @override
  State<KartenMenue> createState() => _KartenMenueState();
}

class _KartenMenueState extends State<KartenMenue> {
  bool _themen = false;

  /// Stays folded while the app runs, on every map.
  static bool _schmal = false;

  static const _breite = 84.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      return Align(
        alignment: Alignment.topLeft,
        child: AnimatedSize(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topLeft,
          child: _schmal
              ? _griff()
              : _themen
                  ? _tafel((c.maxWidth * 0.84).clamp(240.0, 340.0))
                  : _leiste(),
        ),
      );
    });
  }

  Widget _rahmen({required double breite, required Widget child}) => Container(
        width: breite,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(widget.flaeche, widget.farbe, 0.10)!
                  .withValues(alpha: 0.95),
              widget.flaeche.withValues(alpha: 0.95),
            ],
          ),
          borderRadius:
              const BorderRadius.horizontal(right: Radius.circular(18)),
          border: Border.all(color: widget.farbe.withValues(alpha: 0.28)),
          boxShadow: const [
            BoxShadow(
                color: Color(0x80000000), blurRadius: 14, offset: Offset(3, 4)),
          ],
        ),
        child: Material(type: MaterialType.transparency, child: child),
      );

  /// The folded menu.
  Widget _griff() => _rahmen(
        breite: 52,
        child: IconButton(
          tooltip: 'Menü zeigen',
          icon: Icon(Icons.tune, color: widget.farbe),
          onPressed: () => setState(() => _schmal = false),
        ),
      );

  Widget _leiste() {
    final gewaehlt =
        widget.mehrfach ? null : widget.themen.where((t) => t.an).firstOrNull;
    return _rahmen(
      breite: _breite,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Flexible(
            child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 6),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            _Eintrag(
              icon:
                  gewaehlt?.id == null ? Icons.layers_outlined : gewaehlt!.icon,
              label:
                  gewaehlt?.id == null ? widget.themenTitel : gewaehlt!.label,
              hilfe: '${widget.themenTitel} auswählen',
              farbe: gewaehlt?.id == null ? widget.farbe : gewaehlt!.farbe,
              an: gewaehlt?.id != null,
              onTap: () => setState(() => _themen = true),
            ),
            Divider(
                height: 9,
                indent: 14,
                endIndent: 14,
                color: widget.farbe.withValues(alpha: 0.25)),
            for (final w in widget.werkzeuge)
              _Eintrag(
                icon: w.icon,
                label: w.label,
                hilfe: w.hilfe,
                farbe: widget.farbe,
                an: w.an,
                onTap: w.onTap,
              ),
          ]),
        )),
        // Outside the scrolling part, so it can always be reached.
        IconButton(
          tooltip: 'Menü einklappen',
          icon: const Icon(Icons.chevron_left, color: Colors.white54),
          onPressed: () => setState(() => _schmal = true),
        ),
      ]),
    );
  }

  Widget _tafel(double breite) => _rahmen(
        breite: breite,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 4, top: 4),
            child: Row(children: [
              Expanded(
                child: Text(widget.themenTitel,
                    style: TextStyle(
                        color: widget.farbe,
                        fontSize: 17,
                        fontWeight: FontWeight.w700)),
              ),
              IconButton(
                tooltip: 'Auswahl schließen',
                icon: const Icon(Icons.close, color: Colors.white70),
                onPressed: () => setState(() => _themen = false),
              ),
            ]),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: 10),
              children: [for (final t in widget.themen) _thema(t)],
            ),
          ),
        ]),
      );

  Widget _thema(KartenThema t) => Semantics(
        button: true,
        selected: t.an,
        child: InkWell(
          onTap: () {
            widget.onThema(t.id);
            if (!widget.mehrfach) setState(() => _themen = false);
          },
          child: Container(
            constraints: const BoxConstraints(minHeight: 54),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            color: t.an ? t.farbe.withValues(alpha: 0.16) : null,
            child: Row(children: [
              _Plakette(icon: t.icon, farbe: t.farbe, an: t.an, groesse: 36),
              const SizedBox(width: 12),
              Expanded(
                child: Text(t.label,
                    style: TextStyle(
                        color: t.an ? Colors.white : Colors.white70,
                        fontSize: 15,
                        height: 1.25,
                        fontWeight: t.an ? FontWeight.w600 : FontWeight.w400)),
              ),
              const SizedBox(width: 8),
              Text('${t.anzahl}',
                  style: TextStyle(
                      color: t.an ? t.farbe : Colors.white54,
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
              if (widget.mehrfach) ...[
                const SizedBox(width: 10),
                Icon(t.an ? Icons.visibility : Icons.visibility_off,
                    size: 18, color: t.an ? t.farbe : Colors.white38),
              ],
            ]),
          ),
        ),
      );
}

class _Eintrag extends StatelessWidget {
  const _Eintrag({
    required this.icon,
    required this.label,
    required this.hilfe,
    required this.farbe,
    required this.an,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String hilfe;
  final Color farbe;
  final bool an;
  final VoidCallback onTap;

  /// A single long word gets a little smaller instead of being cut in two.
  Widget _wort(Text text) => label.contains(RegExp(r'[ \-]'))
      ? text
      : FittedBox(fit: BoxFit.scaleDown, child: text);

  @override
  Widget build(BuildContext context) => Tooltip(
        message: hilfe,
        child: Semantics(
          button: true,
          selected: an,
          child: InkWell(
            onTap: onTap,
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 60),
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 5),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                _Plakette(icon: icon, farbe: farbe, an: an, groesse: 36),
                const SizedBox(height: 3),
                _wort(Text(label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: an ? Colors.white : Colors.white70,
                        fontSize: 12,
                        height: 1.15,
                        fontWeight: an ? FontWeight.w700 : FontWeight.w500))),
              ]),
            ),
          ),
        ),
      );
}

/// Rounded plate for a sign: quiet when off, in full colour when on.
class _Plakette extends StatelessWidget {
  const _Plakette({
    required this.icon,
    required this.farbe,
    required this.an,
    required this.groesse,
  });

  final IconData icon;
  final Color farbe;
  final bool an;
  final double groesse;

  @override
  Widget build(BuildContext context) => Container(
        width: groesse,
        height: groesse,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(11),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: an
                ? [
                    Color.lerp(farbe, Colors.white, 0.25)!,
                    Color.lerp(farbe, Colors.black, 0.18)!,
                  ]
                : [
                    Color.lerp(farbe, Colors.black, 0.55)!,
                    Color.lerp(farbe, Colors.black, 0.78)!,
                  ],
          ),
          border: Border.all(color: farbe.withValues(alpha: an ? 0.95 : 0.45)),
        ),
        child: Icon(icon,
            size: 19,
            color: an
                ? (farbe.computeLuminance() > 0.35
                    ? Colors.black
                    : Colors.white)
                : Color.lerp(farbe, Colors.white, 0.45)),
      );
}
