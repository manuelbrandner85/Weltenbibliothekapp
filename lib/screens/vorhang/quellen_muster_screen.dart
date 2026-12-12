// Vorhang: the detector learns patterns. Readers may count a checked text for
// its source (a party, brand, channel …). Only the source name, its kind and
// the techniques found are sent; no text, no account. A source shows up once
// at least three texts were counted.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/welten_wissen_service.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/welten/wissen_bausteine.dart';

const _gold = Color(0xFFC9A84C);
const _text = TextStyle(color: Colors.white70, fontSize: 15, height: 1.45);
const _soft = TextStyle(color: Colors.white54, fontSize: 13, height: 1.4);

const quelleArten = {
  'partei': 'Partei',
  'marke': 'Marke',
  'sender': 'Sender',
  'zeitung': 'Zeitung',
  'person': 'Person des öffentlichen Lebens',
  'sonstiges': 'Sonstiges',
};

/// Below the detector result: count this text for a source, anonymously.
class QuelleZaehlenKarte extends StatefulWidget {
  const QuelleZaehlenKarte({super.key, required this.techniken, this.service});

  /// Ids of the techniques found in the text.
  final List<String> techniken;
  final WeltenWissenService? service;

  @override
  State<QuelleZaehlenKarte> createState() => _QuelleZaehlenKarteState();
}

class _QuelleZaehlenKarteState extends State<QuelleZaehlenKarte> {
  late final WeltenWissenService _svc =
      widget.service ?? WeltenWissenService();
  final _name = TextEditingController();
  String _art = 'marke';
  bool _busy = false;
  String? _done;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final name = _name.text.trim();
    if (name.length < 2) {
      setState(() => _error = 'Bitte gib an, von wem der Text stammt.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _svc.quelleZaehlen(name, _art, widget.techniken);
      if (mounted) setState(() => _done = name);
    } on WissenNetError catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final done = _done;
    return WBPanel(
      world: WBWorld.vorhang,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Muster einer Quelle',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          if (done != null) ...[
            Text(
                'Danke. Der Text zählt jetzt für „$done“. Gezählt wurden nur '
                'der Name, die Art und ${widget.techniken.length} '
                '${widget.techniken.length == 1 ? 'Technik' : 'Techniken'}.',
                style: _text),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                    builder: (_) => QuellenMusterScreen(start: done)),
              ),
              child: const Text('Muster dieser Quelle ansehen'),
            ),
          ] else ...[
            const Text(
              'Von wem stammt der Text? Wenn du ihn mitzählst, sieht man mit '
              'der Zeit, welche Druckmittel eine Quelle immer wieder nutzt. '
              'Gesendet werden nur Name, Art und die gefundenen Techniken, '
              'nicht der Text und nicht dein Name.',
              style: _text,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _name,
              maxLength: 60,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Zum Beispiel eine Marke oder ein Sender',
                counterText: '',
              ),
            ),
            const SizedBox(height: 8),
            DropdownButton<String>(
              value: _art,
              isExpanded: true,
              dropdownColor: const Color(0xFF15161A),
              items: [
                for (final e in quelleArten.entries)
                  DropdownMenuItem(value: e.key, child: Text(e.value)),
              ],
              onChanged: (v) => setState(() => _art = v ?? 'sonstiges'),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(_error!,
                    style: const TextStyle(
                        color: Colors.orangeAccent, fontSize: 14)),
              ),
            const SizedBox(height: 8),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _gold,
                foregroundColor: Colors.black,
                minimumSize: const Size.fromHeight(46),
              ),
              onPressed: _busy ? null : _send,
              child: Text(_busy ? 'Wird gezählt …' : 'Anonym mitzählen'),
            ),
          ],
        ],
      ),
    );
  }
}

class QuellenMusterScreen extends StatefulWidget {
  const QuellenMusterScreen({
    super.key,
    this.start,
    this.initialListe,
    this.initialMuster,
    this.service,
  });

  /// Source to open right away.
  final String? start;

  /// Data to show without loading (pictures, tests).
  final List<QuelleKurz>? initialListe;
  final QuellenMuster? initialMuster;
  final WeltenWissenService? service;

  @override
  State<QuellenMusterScreen> createState() => _QuellenMusterScreenState();
}

class _QuellenMusterScreenState extends State<QuellenMusterScreen> {
  late final WeltenWissenService _svc =
      widget.service ?? WeltenWissenService();
  final _query = TextEditingController();
  List<QuelleKurz>? _liste;
  QuellenMuster? _muster;
  String? _listError;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _liste = widget.initialListe;
    _muster = widget.initialMuster;
    if (_liste == null) _loadList();
    final s = widget.start;
    if (_muster == null && s != null) {
      _query.text = s;
      _open(s);
    }
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _loadList() async {
    try {
      final l = await _svc.quellen();
      if (mounted) setState(() => _liste = l);
    } on WissenNetError catch (e) {
      if (mounted) setState(() => _listError = e.message);
    }
  }

  Future<void> _open(String q) async {
    final name = q.trim();
    if (name.length < 2) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final m = await _svc.quellenMuster(name);
      if (mounted) setState(() => _muster = m);
    } on WissenNetError catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = _muster;
    final liste = _liste;
    return WBSubPage(
      world: WBWorld.vorhang,
      title: 'Muster der Quellen',
      children: [
        const Text(
          'Welche Druckmittel nutzt eine Quelle immer wieder? Gezählt werden '
          'Texte, die Leserinnen und Leser im Detektor geprüft und freiwillig '
          'einer Quelle zugeordnet haben. Anonym und zusammengefasst.',
          style: _text,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _query,
          textInputAction: TextInputAction.search,
          onSubmitted: _open,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Quelle suchen',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: IconButton(
              tooltip: 'Suchen',
              icon: const Icon(Icons.chevron_right_rounded),
              onPressed: () => _open(_query.text),
            ),
          ),
        ),
        if (_busy) const WissenLaden('Ich zähle zusammen …'),
        if (_error != null)
          WissenFehler(_error!, onRetry: () => _open(_query.text)),
        if (!_busy && m != null) ..._musterTeil(m),
        const WissenTitel('Quellen mit genug Texten'),
        if (liste == null && _listError == null)
          const WissenLaden('Ich lade die Liste …'),
        if (_listError != null) WissenFehler(_listError!, onRetry: _loadList),
        if (liste != null && liste.isEmpty)
          const Text(
            'Noch hat keine Quelle drei gezählte Texte. Prüf einen Text im '
            'Detektor und zähl ihn mit.',
            style: _text,
          ),
        if (liste != null)
          for (final q in liste)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(q.quelle,
                  style: const TextStyle(color: Colors.white, fontSize: 16)),
              subtitle: Text(
                  '${quelleArten[q.art] ?? 'Sonstiges'} · ${q.texte} Texte',
                  style: _soft),
              trailing:
                  const Icon(Icons.chevron_right_rounded, color: Colors.white54),
              onTap: () {
                _query.text = q.quelle;
                _open(q.quelle);
              },
            ),
        const SizedBox(height: 12),
        const Text(
          'Wichtig: Gezählt wird, was die Wortregeln und der KI-Zweitblick '
          'gefunden haben. Wer welche Texte prüft, ist nicht zufällig. Das '
          'Bild zeigt eine Tendenz, kein Urteil über die Quelle.',
          style: _soft,
        ),
      ],
    );
  }

  List<Widget> _musterTeil(QuellenMuster m) {
    if (!m.genug) {
      return [
        const SizedBox(height: 12),
        Text(
          m.texte == 0
              ? 'Für „${m.quelle}“ wurde noch kein Text gezählt.'
              : 'Für „${m.quelle}“ gibt es erst ${m.texte} gezählte '
                  '${m.texte == 1 ? 'Text' : 'Texte'}. Ab ${m.mindestens} '
                  'zeigen wir die Auswertung.',
          style: _text,
        ),
      ];
    }
    return [
      WissenTitel(m.quelle),
      Text('${quelleArten[m.art] ?? 'Sonstiges'} · ${m.texte} geprüfte Texte',
          style: _soft),
      const SizedBox(height: 12),
      if (m.techniken.isEmpty)
        const Text('In den gezählten Texten wurde kein Druckmittel gefunden.',
            style: _text),
      for (final t in m.techniken)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Expanded(
                    child: Text(t.name,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 15))),
                Text('${t.anteil} %',
                    style: const TextStyle(color: _gold, fontSize: 15)),
              ]),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: t.anteil / 100,
                  minHeight: 6,
                  backgroundColor: Colors.white10,
                  color: _gold,
                ),
              ),
              const SizedBox(height: 2),
              Text('in ${t.anzahl} von ${m.texte} Texten', style: _soft),
            ],
          ),
        ),
    ];
  }
}
