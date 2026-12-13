// Vorhang: the detector learns patterns. Signed-in readers may count a
// checked text for its source, once per source. Sent: the source name, its
// kind, the techniques found and the session token to check the sign-in.
// Stored: a keyed hash instead of the account, no text. A source shows up
// with three different contributors, and only if it is a listed medium or
// party or an admin released it.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/admin_auth_service.dart';
import '../../services/upload_auth.dart';
import '../../services/welten_wissen_service.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/welten/wissen_bausteine.dart';

const _gold = Color(0xFFEBBE3A);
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

/// Made up, shown while no real source has enough texts.
const musterBeispiel = QuellenMuster(
  quelle: 'Beispiel: ein ausgedachter Onlineshop',
  genug: true,
  texte: 10,
  art: 'marke',
  techniken: [
    QuelleTechnik('zeitdruck', 'Zeitdruck', 8, 80),
    QuelleTechnik('knappheit', 'Künstlich knapp', 6, 60),
    QuelleTechnik('anker', 'Scheinrabatt', 5, 50),
    QuelleTechnik('sozial', 'Alle machen das', 2, 20),
  ],
);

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
  late final WeltenWissenService _svc = widget.service ?? WeltenWissenService();
  final _name = TextEditingController();
  String _art = 'marke';
  bool _busy = false;
  QuelleGezaehlt? _done;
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
    final auth = uploadAuthHeaders();
    if (auth.isEmpty) {
      setState(() => _error =
          'Zum Mitzählen bitte anmelden. So zählt jede Person nur einmal je '
              'Quelle.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final r = await _svc.quelleZaehlen(name, _art, widget.techniken,
          authHeaders: auth);
      if (mounted) setState(() => _done = r);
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
                done.schonGezaehlt
                    ? 'Du hast für „${done.name}“ schon einmal gezählt. Jede '
                        'Person zählt nur einmal je Quelle.'
                    : 'Danke. Dein Beitrag zählt jetzt für „${done.name}“. '
                        'Gespeichert sind nur die Quelle und '
                        '${widget.techniken.length} '
                        '${widget.techniken.length == 1 ? 'Technik' : 'Techniken'}, '
                        'nicht der Text und nicht dein Konto.',
                style: _text),
            const SizedBox(height: 6),
            Text(
                done.frei
                    ? 'Die Quelle erscheint, sobald drei verschiedene '
                        'Personen gezählt haben.'
                    : 'Diese Quelle steht nicht auf unserer Liste von Medien '
                        'und Parteien. Ab drei Beiträgen prüft sie zuerst '
                        'jemand aus dem Team, bevor sie öffentlich erscheint.',
                style: _soft),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                    builder: (_) => QuellenMusterScreen(start: done.name)),
              ),
              child: const Text('Muster dieser Quelle ansehen'),
            ),
          ] else ...[
            const Text(
              'Von wem stammt der Text? Wenn du ihn mitzählst, sieht man mit '
              'der Zeit, welche Druckmittel eine Quelle immer wieder nutzt. '
              'Dafür musst du angemeldet sein, jede Person zählt einmal je '
              'Quelle. Gespeichert werden nur die Quelle und die gefundenen '
              'Techniken, nicht der Text und nicht dein Konto.',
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
  late final WeltenWissenService _svc = widget.service ?? WeltenWissenService();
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
    if (widget.initialListe == null) _checkAdmin();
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

  Map<String, String> _admin = const {};

  Future<void> _checkAdmin() async {
    try {
      final h = await AdminAuthService.instance.headers();
      if (mounted) setState(() => _admin = h);
    } catch (_) {
      // Not an admin.
    }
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
          'Texte, die angemeldete Leserinnen und Leser im Detektor geprüft '
          'und einer Quelle zugeordnet haben, jede Person einmal je Quelle. '
          'Zu sehen sind Medien und Parteien ab drei Beiträgen, andere '
          'Quellen erst nach Prüfung durch das Team.',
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
            'Noch hat keine Quelle drei Beiträge. Prüf einen Text im '
            'Detektor und zähl ihn mit.',
            style: _text,
          ),
        if (m == null && (liste == null || liste.isEmpty)) ...[
          const WissenTitel('So sieht ein fertiges Muster aus'),
          const Text(
            'Dieses Beispiel ist erfunden, damit du siehst, was hier später '
            'steht. Es geht um Werbung eines ausgedachten Onlineshops.',
            style: _text,
          ),
          ..._musterTeil(musterBeispiel),
          const Text(
            'So liest du es: In acht von zehn Texten drängt der Shop zur '
            'Eile. Das sagt nichts über seine Ware, aber viel darüber, wie er '
            'mit dir spricht.',
            style: _text,
          ),
        ],
        if (liste != null)
          for (final q in liste)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(q.quelle,
                  style: const TextStyle(color: Colors.white, fontSize: 16)),
              subtitle: Text(
                  '${quelleArten[q.art] ?? 'Sonstiges'} · ${q.texte} Beiträge',
                  style: _soft),
              trailing: const Icon(Icons.chevron_right_rounded,
                  color: Colors.white54),
              onTap: () {
                _query.text = q.quelle;
                _open(q.quelle);
              },
            ),
        if (_admin.isNotEmpty) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => Navigator.push<void>(
              context,
              MaterialPageRoute(
                  builder: (_) => QuellenPruefenScreen(
                      adminHeaders: _admin, service: _svc)),
            ),
            icon: const Icon(Icons.verified_outlined),
            label: const Text('Quellen prüfen (Team)'),
          ),
        ],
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
          'Für „${m.quelle}“ gibt es noch keine Auswertung. Sie erscheint '
          'ab ${m.mindestens} Beiträgen verschiedener Personen, bei Quellen '
          'außerhalb unserer Liste erst nach Prüfung.',
          style: _text,
        ),
      ];
    }
    return [
      WissenTitel(m.quelle),
      Text('${quelleArten[m.art] ?? 'Sonstiges'} · ${m.texte} Beiträge',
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
              Text('in ${t.anzahl} von ${m.texte} Beiträgen', style: _soft),
            ],
          ),
        ),
    ];
  }
}

/// Team only: sources outside the fixed list wait here once three people
/// counted them. Released ones appear in Muster der Quellen.
class QuellenPruefenScreen extends StatefulWidget {
  const QuellenPruefenScreen(
      {super.key, required this.adminHeaders, required this.service});
  final Map<String, String> adminHeaders;
  final WeltenWissenService service;

  @override
  State<QuellenPruefenScreen> createState() => _QuellenPruefenScreenState();
}

class _QuellenPruefenScreenState extends State<QuellenPruefenScreen> {
  List<QuelleKurz>? _list;
  String? _error;
  final Set<String> _busy = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final l = await widget.service.quellenPruefen(widget.adminHeaders);
      if (mounted) setState(() => _list = l);
    } on WissenNetError catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _decide(QuelleKurz q, bool frei) async {
    setState(() => _busy.add(q.key));
    try {
      await widget.service.quelleEntscheiden(q.key, frei, widget.adminHeaders);
      if (mounted) setState(() => _list?.removeWhere((x) => x.key == q.key));
    } on WissenNetError catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy.remove(q.key));
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = _list;
    return WBSubPage(
      world: WBWorld.vorhang,
      title: 'Quellen prüfen',
      onRefresh: _load,
      children: [
        const Text(
          'Diese Quellen stehen nicht auf der festen Liste von Medien und '
          'Parteien und haben drei Beiträge. Erst nach Freigabe erscheinen '
          'sie öffentlich. Personen nur freigeben, wenn sie öffentlich für '
          'eine Organisation sprechen.',
          style: _text,
        ),
        const SizedBox(height: 12),
        if (_error != null) WissenFehler(_error!, onRetry: _load),
        if (list == null && _error == null) const WissenLaden('Ich lade …'),
        if (list != null && list.isEmpty)
          const Text('Nichts zu prüfen.', style: _text),
        if (list != null)
          for (final q in list)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(q.quelle,
                  style: const TextStyle(color: Colors.white, fontSize: 16)),
              subtitle: Text(quelleArten[q.art] ?? 'Sonstiges', style: _soft),
              trailing: _busy.contains(q.key)
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : Row(mainAxisSize: MainAxisSize.min, children: [
                      TextButton(
                          onPressed: () => _decide(q, false),
                          child: const Text('Ablehnen')),
                      TextButton(
                          onPressed: () => _decide(q, true),
                          child: const Text('Freigeben')),
                    ]),
            ),
      ],
    );
  }
}
