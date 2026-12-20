// Remote viewing as a blind test after the released SRI protocol: the target
// is drawn and sealed first, then the notes, then the choice among four
// pictures. Hits are compared with chance.

import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/ursprung/originalakten.dart';
import '../../../data/verborgene_lehren/rv_akten.dart';
import '../../../data/verborgene_lehren/rv_ziele.dart';
import '../../../services/rv_blindversuch.dart';
import '../../../widgets/ursprung/original_seiten.dart';
import '../../../widgets/wb_empty_text.dart';
import '../../../widgets/welten/pages_bild.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/erklaert/erklaert_screen.dart' show BildZeile;
import '../../shared/original/original_leser_screen.dart';

class RvTrainerScreen extends StatefulWidget {
  const RvTrainerScreen({
    super.key,
    this.world = WBWorld.ursprung,
    this.neueRunde = RvRunde.neu,
    this.speicher = const RvSpeicher(),
  });

  final WBWorld world;

  /// Draws a round; tests hand in a fixed one.
  final RvRunde Function() neueRunde;
  final RvSpeicher speicher;

  @override
  State<RvTrainerScreen> createState() => _RvTrainerScreenState();
}

/// Steps of one round.
enum _Schritt { start, form, sinne, einzelheiten, zeichnen, waehlen, ergebnis }

class _RvTrainerScreenState extends State<RvTrainerScreen> {
  static const _bgDeep = Color(0xFF090705);
  static const _text =
      TextStyle(color: Colors.white70, fontSize: 15, height: 1.45);
  static const _soft =
      TextStyle(color: Colors.white54, fontSize: 14, height: 1.4);

  final _formCtrl = TextEditingController();
  final _sinneCtrl = TextEditingController();
  final _einzelCtrl = TextEditingController();
  final _striche = <List<Offset>>[];

  /// Fixed before the first note. Nothing of it is shown until the choice.
  late RvRunde _runde = widget.neueRunde();
  _Schritt _schritt = _Schritt.start;
  RvVerlauf _verlauf = const RvVerlauf();
  RvZiel? _wahl;

  Color get _cyan => widget.world == WBWorld.ursprung
      ? const Color(0xFF00E9BB)
      : context.wb.palette(widget.world).primary;

  /// Small letters need a lighter tone than the violet of Energie.
  Color get _hell =>
      widget.world == WBWorld.ursprung ? _cyan : const Color(0xFFEBBE3A);

  @override
  void initState() {
    super.initState();
    _ladeVerlauf();
  }

  @override
  void dispose() {
    _formCtrl.dispose();
    _sinneCtrl.dispose();
    _einzelCtrl.dispose();
    super.dispose();
  }

  Future<void> _ladeVerlauf() async {
    final v = await widget.speicher.lade();
    if (mounted) setState(() => _verlauf = v);
  }

  void _weiter() {
    FocusScope.of(context).unfocus();
    final next = _Schritt.values[_schritt.index + 1];
    if (next == _Schritt.waehlen) {
      unawaited(widget.speicher.merkeAufgedeckt());
    }
    setState(() => _schritt = next);
  }

  Future<void> _waehle(RvZiel z) async {
    if (_wahl != null) return;
    setState(() {
      _wahl = z;
      _schritt = _Schritt.ergebnis;
    });
    final v = await widget.speicher.speichere(RvDurchgang(
      wann: DateTime.now(),
      ziel: _runde.zielBild.id,
      wahl: z.id,
      notiz: _notiz,
    ));
    if (mounted) setState(() => _verlauf = v);
  }

  String get _notiz => [
        _formCtrl.text.trim(),
        _sinneCtrl.text.trim(),
        _einzelCtrl.text.trim(),
      ].where((s) => s.isNotEmpty).join('\n');

  void _nochmal() {
    _formCtrl.clear();
    _sinneCtrl.clear();
    _einzelCtrl.clear();
    setState(() {
      _striche.clear();
      _wahl = null;
      _runde = widget.neueRunde();
      _schritt = _Schritt.start;
    });
  }

  Future<void> _loesche() async {
    final ja = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Alle Durchgänge löschen?'),
        content: const Text(
            'Deine Treffer und Notizen auf diesem Gerät sind dann weg.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Behalten')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Löschen')),
        ],
      ),
    );
    if (ja != true) return;
    await widget.speicher.loesche();
    await _ladeVerlauf();
  }

  /// Loads the user's past RV sessions and shows aggregate stats + history.
  Future<void> _showAlterVerlauf() async {
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    if (user == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bitte zuerst anmelden')),
      );
      return;
    }

    List<Map<String, dynamic>> sessions = [];
    String? loadError;
    try {
      final res = await client
          .from('rv_sessions')
          .select('score_percent,created_at,duration_seconds')
          .eq('user_id', user.id)
          .order('created_at', ascending: false)
          .limit(50);
      sessions = (res as List).cast<Map<String, dynamic>>();
    } catch (e) {
      loadError = e.toString();
    }
    if (!mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: _bgDeep,
      isScrollControlled: true,
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _buildStatsSheet(sessions, loadError),
    );
  }

  Widget _buildStatsSheet(
      List<Map<String, dynamic>> sessions, String? loadError) {
    final scores = sessions
        .map((s) => (s['score_percent'] as num?)?.toInt() ?? 0)
        .toList();
    final count = scores.length;
    final avg =
        count == 0 ? 0 : (scores.reduce((a, b) => a + b) / count).round();
    final best = count == 0 ? 0 : scores.reduce((a, b) => a > b ? a : b);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder: (_, scrollCtrl) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: ListView(
          controller: scrollCtrl,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: WBBoxDecoration(
                  world: widget.world,
                  color: _cyan.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Ältere Übungen mit Stichwörtern',
              style: TextStyle(
                color: _cyan,
                fontSize: 14,
                fontWeight: FontWeight.w700,
                letterSpacing: 0,
              ),
            ),
            const SizedBox(height: 16),
            if (loadError != null)
              Text(
                'Verlauf konnte nicht geladen werden.',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
              )
            else if (count == 0)
              WBEmptyText(
                'Hier stehen nur Übungen aus der ersten Fassung. Damals wurde '
                'nach Stichwörtern gezählt.',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6), height: 1.5),
              )
            else ...[
              Row(
                children: [
                  _statTile('$count', 'Übungen'),
                  const SizedBox(width: 10),
                  _statTile('$avg%', 'Ø Trefferquote'),
                  const SizedBox(width: 10),
                  _statTile('$best%', 'Bester Wert'),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Letzte Versuche',
                style: TextStyle(
                  color: _cyan.withValues(alpha: 0.7),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(height: 10),
              for (final s in sessions) _historyRow(s),
            ],
          ],
        ),
      ),
    );
  }

  Widget _statTile(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: WBBoxDecoration(
          world: widget.world,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _cyan.withValues(alpha: 0.25)),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_cyan.withValues(alpha: 0.1), _bgDeep],
          ),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _historyRow(Map<String, dynamic> s) {
    final score = (s['score_percent'] as num?)?.toInt() ?? 0;
    final createdRaw = s['created_at'] as String?;
    final created = createdRaw != null ? DateTime.tryParse(createdRaw) : null;
    final dateStr = created != null
        ? '${created.day.toString().padLeft(2, '0')}.'
            '${created.month.toString().padLeft(2, '0')}.${created.year}'
        : '—';
    // Color the score: green high, amber mid, red low.
    final Color scoreColor = score >= 60
        ? const Color(0xFF66BB6A)
        : score >= 30
            ? const Color(0xFFFFB74D)
            : const Color(0xFFEF5350);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(Icons.remove_red_eye,
              size: 16, color: _cyan.withValues(alpha: 0.6)),
          const SizedBox(width: 10),
          Text(
            dateStr,
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.75), fontSize: 14),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: WBBoxDecoration(
              world: widget.world,
              color: scoreColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$score%',
              style: TextStyle(
                color: scoreColor,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => WBScaffold(
        world: widget.world,
        backgroundColor: _bgDeep,
        appBar: AppBar(
          flexibleSpace: WBAppBarWall(world: widget.world),
          backgroundColor: _bgDeep,
          elevation: 0,
          iconTheme: IconThemeData(color: _cyan),
          title: const Text('Fernwahrnehmung üben',
              maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        body: SafeArea(child: _seite()),
      );

  Widget _seite() => switch (_schritt) {
        _Schritt.start => _start(),
        _Schritt.form => _notizSeite(
            'Schritt 1: Form',
            'Was kommt zuerst? Form, Größe, Material. Kurze Wörter reichen.',
            'groß, hart, senkrecht, hell',
            _formCtrl),
        _Schritt.sinne => _notizSeite(
            'Schritt 2: Sinne',
            'Farben, Oberfläche, warm oder kalt, Geräusche, Gerüche.',
            'warm, beige, sandig, leise',
            _sinneCtrl),
        _Schritt.einzelheiten => _notizSeite(
            'Schritt 3: Einzelheiten',
            'Beschreib, was du genauer siehst. Rate nicht, was es ist.',
            'drei spitze Formen in einer Reihe',
            _einzelCtrl),
        _Schritt.zeichnen => _zeichnen(),
        _Schritt.waehlen => _waehlen(),
        _Schritt.ergebnis => _ergebnis(),
      };

  Widget _liste(List<Widget> children) => ListView(
        key: ValueKey(_schritt),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: children,
      );

  Widget _knopf(String text, VoidCallback onTap) => ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: _cyan,
          foregroundColor:
              widget.world == WBWorld.ursprung ? _bgDeep : Colors.white,
          minimumSize: const Size(0, 52),
          shape: WBSlabShape(borderRadius: BorderRadius.circular(14)),
        ),
        child: Text(text,
            textAlign: TextAlign.center,
            style:
                const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0)),
      );

  Widget _kasten(Widget child) => Container(
        padding: const EdgeInsets.all(18),
        decoration: WBBoxDecoration(
          world: widget.world,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _cyan.withValues(alpha: 0.30)),
          color: _cyan.withValues(alpha: 0.06),
        ),
        child: child,
      );

  Widget _siegel() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Das Siegel dieser Runde',
              style: TextStyle(color: _hell, fontSize: 14)),
          const SizedBox(height: 4),
          SelectableText(_runde.siegel,
              style: const TextStyle(
                  color: Colors.white, fontSize: 14, height: 1.4)),
        ],
      );

  Widget _start() => _liste([
        const Text(
          'Das Ziel steht schon fest, du siehst es nur noch nicht. Es ist '
          'ein echtes Foto von einem Ort, einem Tier oder einem Ding. '
          'Schreib und zeichne, was dir dazu in den Sinn kommt. Danach '
          'suchst du es unter vier Bildern.',
          style: _text,
        ),
        const SizedBox(height: 16),
        _knopf('Starten', _weiter),
        const SizedBox(height: 18),
        _kasten(Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _siegel(),
            const SizedBox(height: 8),
            const Text(
              'Diese Zeichen sind aus dem Ziel errechnet. Nach deiner Wahl '
              'kannst du nachprüfen, dass niemand es ausgetauscht hat.',
              style: _soft,
            ),
          ],
        )),
        const WissenTitel('Deine Treffer'),
        _statistik(),
        const WissenTitel('So lief es bei den echten Versuchen'),
        const Text(
          'Ab den 1970er Jahren bezahlten die CIA und die US-Armee solche '
          'Versuche in Kalifornien. Die Akten sind heute frei.',
          style: _text,
        ),
        _akten(),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            style: TextButton.styleFrom(
                foregroundColor: Colors.white70,
                minimumSize: const Size(48, 48),
                padding: EdgeInsets.zero),
            onPressed: _showAlterVerlauf,
            child: const Text('Ältere Übungen ansehen'),
          ),
        ),
      ]);

  Widget _akten() => Column(children: [
        for (final a in rvAkten)
          BildZeile(
            titel: a.titel,
            unter: a.unter,
            onTap: () => oeffneOriginal(context, widget.world,
                a.fund.werk(erklaerungen: a.erklaerungen)),
          ),
      ]);

  Widget _statistik() {
    final s = RvStatistik.aus(_verlauf);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (s.anzahl > 0) ...[
          Text('${s.treffer} von ${s.anzahl} richtig',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Semantics(
            label: 'Deine Trefferquote ${(s.quote * 100).round()} Prozent, '
                'beim Raten 25 Prozent',
            child: ExcludeSemantics(
              child: _Balken(quote: s.quote, farbe: _cyan),
            ),
          ),
          const SizedBox(height: 8),
        ],
        Text(s.erklaerung, style: _text),
        if (s.abgebrochen > 0)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              s.abgebrochen == 1
                  ? 'Einmal hast du die Bilder gesehen und nicht gewählt. '
                      'Das zählt hier nicht mit, steht aber da.'
                  : '${s.abgebrochen} Mal hast du die Bilder gesehen und '
                      'nicht gewählt. Das zählt hier nicht mit, steht aber '
                      'da.',
              style: _soft,
            ),
          ),
        if (_verlauf.aufgedeckt > 0)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              style: TextButton.styleFrom(
                  foregroundColor: Colors.white54,
                  minimumSize: const Size(48, 48),
                  padding: EdgeInsets.zero),
              onPressed: _loesche,
              child: const Text('Von vorn zählen'),
            ),
          ),
      ],
    );
  }

  Widget _notizSeite(
          String titel, String text, String hint, TextEditingController c) =>
      Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(titel,
                style: const TextStyle(color: Colors.white, fontSize: 20)),
            const SizedBox(height: 6),
            Text(text, style: _text),
            const SizedBox(height: 14),
            Expanded(
              child: TextField(
                key: ValueKey(_schritt),
                controller: c,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                style: const TextStyle(color: Colors.white, height: 1.5),
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: const TextStyle(color: Colors.white38),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.04),
                  border: WBInsetBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: _cyan.withValues(alpha: 0.4)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _knopf('Weiter', _weiter),
          ],
        ),
      );

  Widget _zeichnen() => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Schritt 4: Zeichnen',
                style: TextStyle(color: Colors.white, fontSize: 20)),
            const SizedBox(height: 6),
            const Text(
                'Zeichne mit dem Finger, was du siehst. Ein paar '
                'Striche reichen.',
                style: _text),
            const SizedBox(height: 14),
            Expanded(
              child: Semantics(
                label: 'Zeichenfläche',
                child: GestureDetector(
                  onPanStart: (d) =>
                      setState(() => _striche.add([d.localPosition])),
                  onPanUpdate: (d) =>
                      setState(() => _striche.last.add(d.localPosition)),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CustomPaint(
                      painter: _Skizze(_striche, _striche.length),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
            ),
            if (_striche.isNotEmpty)
              TextButton(
                style: TextButton.styleFrom(
                    foregroundColor: Colors.white70,
                    minimumSize: const Size(48, 48)),
                onPressed: () => setState(_striche.removeLast),
                child: const Text('Letzten Strich löschen'),
              ),
            const SizedBox(height: 12),
            _knopf('Vier Bilder zeigen', _weiter),
          ],
        ),
      );

  Widget _waehlen() => _liste([
        const Text('Welches Bild war dein Ziel?',
            style: TextStyle(color: Colors.white, fontSize: 20)),
        const SizedBox(height: 6),
        const Text(
          'Vergleich mit deinen Notizen und tipp auf das Bild, das am besten '
          'passt. Du hast eine Wahl.',
          style: _text,
        ),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          children: [
            for (final z in _runde.bilder)
              Semantics(
                button: true,
                label: z.text,
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    key: ValueKey('wahl_${z.id}'),
                    onTap: () => _waehle(z),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: PagesBild(z.datei),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 18),
        _eigenes(),
      ]);

  Widget _ergebnis() {
    final ziel = _runde.zielBild;
    final wahl = _wahl!;
    final treffer = wahl.id == ziel.id;
    return _liste([
      Semantics(
        liveRegion: true,
        child: Text(treffer ? 'Treffer' : 'Diesmal nicht',
            style: TextStyle(
                color: treffer ? _hell : Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w600)),
      ),
      const SizedBox(height: 4),
      Text(
        treffer
            ? 'Du hast das richtige Bild gefunden. Ein einzelner Treffer '
                'gelingt durch Raten in einem von vier Fällen.'
            : 'Das hier war das Ziel:',
        style: _text,
      ),
      const SizedBox(height: 12),
      _bildMitText(ziel),
      if (!treffer) ...[
        const SizedBox(height: 8),
        const Text('Das hast du gewählt:', style: _text),
        const SizedBox(height: 8),
        _bildMitText(wahl),
      ],
      const SizedBox(height: 10),
      _knopf('Nächster Durchgang', _nochmal),
      const WissenTitel('Deine Treffer'),
      _statistik(),
      const WissenTitel('Deine Notizen'),
      _eigenes(),
      const WissenTitel('War alles ehrlich?'),
      _kasten(Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _siegel(),
          const SizedBox(height: 10),
          Text('Dieser Satz war versiegelt',
              style: TextStyle(color: _hell, fontSize: 14)),
          const SizedBox(height: 4),
          SelectableText(_runde.klartext,
              style: const TextStyle(
                  color: Colors.white, fontSize: 14, height: 1.4)),
          const SizedBox(height: 8),
          Text(
            RvRunde.passt(_runde.klartext, _runde.siegel)
                ? 'Beides passt zusammen. Du kannst es mit jedem '
                    'SHA-256-Rechner im Internet selbst nachrechnen.'
                : 'Das passt nicht zusammen. Bitte zähl diesen Durchgang '
                    'nicht.',
            style: _soft,
          ),
        ],
      )),
      const SizedBox(height: 16),
      OriginalSeiten(
        world: widget.world,
        titel: 'So sahen die echten Versuche aus',
        text: 'Für die CIA und die US-Armee zeichneten Versuchspersonen '
            'in den 1970er Jahren Orte, die sie nicht kannten. Hier '
            'sind zwei Skizzen aus den freigegebenen Akten und das, was '
            'die Prüfer dazu schrieben. Vergleich sie mit deinem '
            'eigenen Versuch.',
        bilder: fernwahrnehmungSkizzen,
      ),
      _akten(),
    ]);
  }

  Widget _bildMitText(RvZiel z) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            image: true,
            label: z.text,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AspectRatio(aspectRatio: 4 / 3, child: PagesBild(z.datei)),
            ),
          ),
          const SizedBox(height: 6),
          ExcludeSemantics(child: Text(z.text, style: _soft)),
          QuelleLink(z.herkunft, z.url),
        ],
      );

  /// Own notes and the sketch.
  Widget _eigenes() {
    if (_notiz.isEmpty && _striche.isEmpty) {
      return const Text('Du hast nichts aufgeschrieben.', style: _soft);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_notiz.isNotEmpty) Text(_notiz, style: _text),
        if (_striche.isNotEmpty) ...[
          const SizedBox(height: 10),
          Semantics(
            image: true,
            label: 'Deine Zeichnung',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AspectRatio(
                aspectRatio: 1,
                child: CustomPaint(
                    painter:
                        _Skizze(_striche, _striche.length, einpassen: true)),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Own rate as a bar, with a mark where guessing alone ends up.
class _Balken extends StatelessWidget {
  const _Balken({required this.quote, required this.farbe});

  final double quote;
  final Color farbe;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 22,
            child: LayoutBuilder(
              builder: (_, c) => Stack(children: [
                Positioned.fill(
                  top: 5,
                  bottom: 5,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: ColoredBox(
                      color: Colors.white12,
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: quote.clamp(0.0, 1.0),
                        child: ColoredBox(color: farbe),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: c.maxWidth * RvStatistik.chance - 1,
                  top: 0,
                  bottom: 0,
                  width: 2,
                  child: const ColoredBox(color: Colors.white),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 4),
          Text(
              'Du ${(quote * 100).round()} Prozent, der weiße Strich zeigt '
              'das Raten mit 25 Prozent',
              style: const TextStyle(color: Colors.white54, fontSize: 14)),
        ],
      );
}

/// Strokes of the finger. [einpassen] scales the sketch into the area.
class _Skizze extends CustomPainter {
  _Skizze(this.striche, this.anzahl, {this.einpassen = false});

  final List<List<Offset>> striche;
  final int anzahl;
  final bool einpassen;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = const Color(0xFFF3EEE2));
    final punkte = [for (final s in striche) ...s];
    if (punkte.isEmpty) return;
    if (einpassen) {
      var b = Rect.fromPoints(punkte.first, punkte.first);
      for (final p in punkte) {
        b = b.expandToInclude(Rect.fromPoints(p, p));
      }
      b = b.inflate(12);
      final f = (size.width / b.width) < (size.height / b.height)
          ? size.width / b.width
          : size.height / b.height;
      canvas
        ..translate(
            (size.width - b.width * f) / 2, (size.height - b.height * f) / 2)
        ..scale(f)
        ..translate(-b.left, -b.top);
    }
    final stift = Paint()
      ..color = const Color(0xFF1E1B16)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final s in striche) {
      if (s.length == 1) {
        canvas.drawCircle(s.first, 1.5, stift);
        continue;
      }
      final path = Path()..moveTo(s.first.dx, s.first.dy);
      for (final p in s.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, stift);
    }
  }

  @override
  bool shouldRepaint(_Skizze old) => true;
}
