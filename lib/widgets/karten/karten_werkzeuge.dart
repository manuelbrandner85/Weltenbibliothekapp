// Sheets of the world map: map style, places nearby, guided tours, the AI
// guide and "Ort vorschlagen".

import 'package:geolocator/geolocator.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/karten_modell.dart';
import '../../data/karten_touren.dart';
import '../../services/free_api_service.dart';
import '../../services/karten_daten_service.dart';
import 'karten_logik.dart';
import 'karten_stile.dart';
import 'karten_tab.dart';

Future<T?> _blatt<T>(BuildContext context, Color flaeche, Widget kind) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: flaeche,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: kind,
        ),
      ),
    );

Widget _kopf(String titel, String text, Color farbe) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(titel,
            style: TextStyle(
                color: farbe, fontSize: 17, fontWeight: FontWeight.bold)),
        if (text.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(text,
              style: const TextStyle(
                  color: Colors.white70, fontSize: 14, height: 1.4)),
        ],
      ]),
    );

/// Lets the user pick satellite, terrain, night or street map.
Future<String?> kartenStilWaehlen(BuildContext context,
        {required String aktuell,
        required Color farbe,
        required Color flaeche}) =>
    _blatt<String>(
      context,
      flaeche,
      Column(mainAxisSize: MainAxisSize.min, children: [
        _kopf(
            'Kartenansicht', 'Alle Karten stammen aus freien Quellen.', farbe),
        for (final s in kartenStile)
          ListTile(
            minVerticalPadding: 12,
            leading:
                Icon(s.icon, color: s.id == aktuell ? farbe : Colors.white70),
            title: Text(s.label,
                style: TextStyle(
                    color: Colors.white,
                    fontWeight:
                        s.id == aktuell ? FontWeight.w700 : FontWeight.normal)),
            subtitle: Text(s.nachweis,
                style: const TextStyle(color: Colors.white54, fontSize: 12)),
            trailing: s.id == aktuell ? Icon(Icons.check, color: farbe) : null,
            onTap: () => Navigator.pop(context, s.id),
          ),
        const SizedBox(height: 12),
      ]),
    );

/// Asks for the position once and returns it. This function neither stores
/// nor sends it; "In der Nähe" only sorts places with it on the phone.
/// Returns null with [fehler] filled when it is not available. [ohneRecht]
/// says what does not work without the permission.
Future<Position?> kartenPositionHolen(
  void Function(String) fehler, {
  String ohneRecht =
      'Ohne Erlaubnis für den Standort kann die Karte keine Orte in '
          'deiner Nähe zeigen.',
}) async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) {
      fehler('Die Standortfunktion des Handys ist aus. Schalte sie ein und '
          'versuche es noch einmal.');
      return null;
    }
    var recht = await Geolocator.checkPermission();
    if (recht == LocationPermission.denied) {
      recht = await Geolocator.requestPermission();
    }
    if (recht == LocationPermission.denied ||
        recht == LocationPermission.deniedForever) {
      fehler(ohneRecht);
      return null;
    }
    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.low,
        timeLimit: Duration(seconds: 10),
      ),
    );
  } catch (_) {
    fehler('Der Standort konnte gerade nicht bestimmt werden.');
    return null;
  }
}

/// List of the nearest places; returns the one tapped.
Future<KartenOrt?> kartenNaeheZeigen(BuildContext context,
        {required List<KartenNaehe> liste,
        required Color farbe,
        required Color flaeche}) =>
    _blatt<KartenOrt>(
      context,
      flaeche,
      ConstrainedBox(
        constraints:
            BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
        child: ListView(shrinkWrap: true, children: [
          _kopf(
              'In deiner Nähe',
              'Dein Standort bleibt auf dem Handy. Er wird nicht gespeichert '
                  'und nicht gesendet.',
              farbe),
          for (final n in liste)
            ListTile(
              minVerticalPadding: 10,
              leading: Icon(Icons.place, color: farbe),
              title:
                  Text(n.ort.name, style: const TextStyle(color: Colors.white)),
              subtitle: Text(
                  [kartenKmText(n.km), if (n.ort.land.isNotEmpty) n.ort.land]
                      .join(' · '),
                  style: const TextStyle(color: Colors.white60)),
              onTap: () => Navigator.pop(context, n.ort),
            ),
          const SizedBox(height: 12),
        ]),
      ),
    );

/// The tours of a world; returns the one chosen.
Future<KartenTour?> kartenTourWaehlen(BuildContext context,
        {required String welt,
        required List<KartenOrt> orte,
        required Color farbe,
        required Color flaeche}) =>
    _blatt<KartenTour>(
      context,
      flaeche,
      ConstrainedBox(
        constraints:
            BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
        child: ListView(shrinkWrap: true, children: [
          _kopf(
              'Geführte Touren',
              'Die Karte fliegt von Ort zu Ort und liest jede Station vor.',
              farbe),
          for (final t in kartenTouren)
            if (t.welt == welt)
              ListTile(
                minVerticalPadding: 10,
                leading: Icon(Icons.explore, color: farbe),
                title:
                    Text(t.titel, style: const TextStyle(color: Colors.white)),
                subtitle: Text(
                    '${kartenTourOrte(orte, t.orte).length} Stationen · ${t.text}',
                    style: const TextStyle(color: Colors.white60)),
                onTap: () => Navigator.pop(context, t),
              ),
          const SizedBox(height: 12),
        ]),
      ),
    );

/// The AI guide: a question becomes a selection of places and a short tour.
Future<KartenFuehrerAntwort?> kartenFuehrerFragen(BuildContext context,
        {required List<KartenOrt> orte,
        required Color farbe,
        required Color flaeche,
        Future<String?> Function(String frage, String anweisung)? ki}) =>
    _blatt<KartenFuehrerAntwort>(
      context,
      flaeche,
      KartenFuehrerBlatt(orte: orte, farbe: farbe, ki: ki),
    );

class KartenFuehrerBlatt extends StatefulWidget {
  const KartenFuehrerBlatt(
      {super.key, required this.orte, required this.farbe, this.ki});
  final List<KartenOrt> orte;
  final Color farbe;

  /// Asks the AI; by default the free AI path of the worker.
  final Future<String?> Function(String frage, String anweisung)? ki;

  @override
  State<KartenFuehrerBlatt> createState() => _KartenFuehrerBlattState();
}

class _KartenFuehrerBlattState extends State<KartenFuehrerBlatt> {
  final _frage = TextEditingController();
  bool _laedt = false;
  KartenFuehrerAntwort? _antwort;

  static const _beispiele = [
    'Wo wurde abgehört?',
    'Orte mit Steinkreisen',
    'Was hat mit Geld zu tun?',
  ];

  @override
  void dispose() {
    _frage.dispose();
    super.dispose();
  }

  Future<void> _fragen() async {
    final frage = _frage.text.trim();
    if (frage.isEmpty || _laedt) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _laedt = true;
      _antwort = null;
    });
    final anweisung = kartenFuehrerAnweisung(widget.orte, frage);
    String? roh;
    try {
      roh = await (widget.ki ??
          (f, a) => FreeApiService.instance.fetchWorkersAI(
              question: f, systemPrompt: a, maxTokens: 500, mode: 'karten'))(
        frage,
        anweisung,
      );
    } catch (_) {
      roh = null;
    }
    if (!mounted) return;
    setState(() {
      _laedt = false;
      _antwort = kartenFuehrerAuswerten(widget.orte, frage, roh);
    });
  }

  @override
  Widget build(BuildContext context) {
    final a = _antwort;
    final farbe = widget.farbe;
    return ConstrainedBox(
      constraints:
          BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
      child: ListView(shrinkWrap: true, children: [
        _kopf(
            'Kartenführer',
            'Frag nach einem Thema. Der Führer sucht passende Orte heraus.',
            farbe),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: _frage,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _fragen(),
                style: const TextStyle(color: Colors.white, fontSize: 15),
                decoration: const InputDecoration(
                  hintText: 'Zum Beispiel: Wo wurde abgehört?',
                  hintStyle: TextStyle(color: Colors.white54),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Fragen',
              onPressed: _laedt ? null : _fragen,
              icon: Icon(Icons.send, color: farbe),
            ),
          ]),
        ),
        if (a == null && !_laedt)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Wrap(spacing: 8, runSpacing: 8, children: [
              for (final b in _beispiele)
                ActionChip(
                  label: Text(b),
                  onPressed: () {
                    _frage.text = b;
                    _fragen();
                  },
                ),
            ]),
          ),
        if (_laedt)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator(color: farbe)),
          ),
        if (a != null) ...[
          if (!a.vonKi)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Text(
                'Die KI ist gerade nicht erreichbar. Diese Orte hat die '
                'Stichwortsuche auf dem Handy gefunden.',
                style: TextStyle(color: farbe, fontSize: 14, height: 1.4),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
            child: Text(a.text,
                style: const TextStyle(
                    color: Colors.white, fontSize: 15, height: 1.5)),
          ),
          for (final o in a.orte)
            ListTile(
              dense: true,
              leading: Icon(Icons.place, color: farbe),
              title: Text(o.name, style: const TextStyle(color: Colors.white)),
            ),
          if (a.orte.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                    backgroundColor: farbe,
                    foregroundColor: Colors.black,
                    minimumSize: const Size.fromHeight(48)),
                onPressed: () => Navigator.pop(context, a),
                icon: const Icon(Icons.map),
                label: const Text('Auf der Karte zeigen'),
              ),
            ),
        ],
        const SizedBox(height: 12),
      ]),
    );
  }
}

/// Form to suggest a place. The middle of the map is taken as position.
Future<bool?> kartenOrtVorschlagen(BuildContext context,
        {required String welt,
        required double lat,
        required double lng,
        required List<KartenKategorie> kategorien,
        required Color farbe,
        required Color flaeche}) =>
    _blatt<bool>(
      context,
      flaeche,
      KartenVorschlagBlatt(
          welt: welt, lat: lat, lng: lng, kategorien: kategorien, farbe: farbe),
    );

class KartenVorschlagBlatt extends StatefulWidget {
  const KartenVorschlagBlatt({
    super.key,
    required this.welt,
    required this.lat,
    required this.lng,
    required this.kategorien,
    required this.farbe,
  });
  final String welt;
  final double lat;
  final double lng;
  final List<KartenKategorie> kategorien;
  final Color farbe;

  @override
  State<KartenVorschlagBlatt> createState() => _KartenVorschlagBlattState();
}

class _KartenVorschlagBlattState extends State<KartenVorschlagBlatt> {
  final _name = TextEditingController();
  final _text = TextEditingController();
  final _quelle = TextEditingController();
  String _kategorie = '';
  String? _fehler;
  bool _sendet = false;

  @override
  void initState() {
    super.initState();
    if (widget.kategorien.isNotEmpty) _kategorie = widget.kategorien.first.id;
  }

  @override
  void dispose() {
    _name.dispose();
    _text.dispose();
    _quelle.dispose();
    super.dispose();
  }

  Future<void> _senden() async {
    setState(() {
      _sendet = true;
      _fehler = null;
    });
    final fehler = await KartenDatenService.instance.vorschlagen(
      welt: widget.welt,
      name: _name.text,
      beschreibung: _text.text,
      quelle: _quelle.text,
      kategorie: _kategorie,
      lat: widget.lat,
      lng: widget.lng,
    );
    if (!mounted) return;
    if (fehler == null) {
      Navigator.pop(context, true);
      return;
    }
    setState(() {
      _sendet = false;
      _fehler = fehler;
    });
  }

  InputDecoration _feld(String label, String hint) => InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(color: Colors.white70),
        hintStyle: const TextStyle(color: Colors.white60),
      );

  @override
  Widget build(BuildContext context) {
    final farbe = widget.farbe;
    return ConstrainedBox(
      constraints:
          BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          _kopf(
              'Ort vorschlagen',
              'Fehlt ein Ort? Schlag ihn mit einer Quelle vor. Das Team prüft '
                  'ihn, bevor er auf der Karte erscheint.',
              farbe),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                'Position: Mitte der Karte, '
                '${widget.lat.toStringAsFixed(4)}°, ${widget.lng.toStringAsFixed(4)}°. '
                'Verschiebe die Karte vorher, wenn es nicht passt.',
                style: const TextStyle(color: Colors.white60, fontSize: 13),
              ),
              TextField(
                controller: _name,
                maxLength: 120,
                style: const TextStyle(color: Colors.white),
                decoration:
                    _feld('Name des Ortes', 'Zum Beispiel: Kloster Maulbronn'),
              ),
              TextField(
                controller: _text,
                maxLength: 3000,
                minLines: 3,
                maxLines: 6,
                style: const TextStyle(color: Colors.white),
                decoration: _feld('Was war oder ist dort?',
                    'Ein paar Sätze, sachlich und in eigenen Worten'),
              ),
              TextField(
                controller: _quelle,
                keyboardType: TextInputType.url,
                style: const TextStyle(color: Colors.white),
                decoration: _feld('Quelle (Link)', 'https://…'),
              ),
              if (widget.kategorien.isNotEmpty) ...[
                const SizedBox(height: 12),
                DropdownButton<String>(
                  value: _kategorie,
                  isExpanded: true,
                  dropdownColor: Colors.black,
                  items: [
                    for (final k in widget.kategorien)
                      DropdownMenuItem(
                        value: k.id,
                        child: Text(k.label,
                            style: const TextStyle(color: Colors.white)),
                      ),
                  ],
                  onChanged: (v) => setState(() => _kategorie = v ?? ''),
                ),
              ],
              if (_fehler != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(_fehler!,
                      style: const TextStyle(color: Color(0xFFFF8A80))),
                ),
              const SizedBox(height: 12),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                    backgroundColor: farbe,
                    foregroundColor: Colors.black,
                    minimumSize: const Size.fromHeight(48)),
                onPressed: _sendet ? null : _senden,
                icon: const Icon(Icons.send),
                label: Text(_sendet ? 'Wird gesendet …' : 'Vorschlag senden'),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}
