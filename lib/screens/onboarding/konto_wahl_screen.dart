// First question on a new phone: "Neu hier" or "Ich habe schon ein Konto".
// People used to type their old name, read that it is taken, and made a
// second account. Here the old one is asked for before anything is created.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/intro_content.dart';
import '../../services/konto_wahl.dart';
import '../../services/profile_restore_service.dart';
import '../../services/profile_sync_service.dart';
import '../../services/username_availability_service.dart';
import '../../widgets/wb/wb_remote_picture.dart';
import '../shared/konto_wiederfinden_dialog.dart';
import '../shared/profile_editor_screen.dart';

const _gold = Color(0xFFEBBE3A);
const _grund = Color(0xFF0B0A09);
const _text = TextStyle(color: Colors.white70, fontSize: 16, height: 1.5);
const _kopf = TextStyle(
    color: Colors.white,
    fontSize: 26,
    height: 1.2,
    fontWeight: FontWeight.w600);

/// The names of the team sign in with their password in the profile itself.
bool _mitPasswort(String name) => const {
      'weltenbibliothek',
      'weltenbibliothekedit',
    }.contains(name.trim().toLowerCase());

class KontoWahlScreen extends StatelessWidget {
  const KontoWahlScreen(
      {super.key, required this.onFertig, this.amStart = true});

  /// True: a new profile may be created.
  final void Function(bool neu) onFertig;

  /// False: the person was about to create a profile; that page is waiting
  /// behind this one.
  final bool amStart;

  Future<void> _neu(BuildContext context) async {
    await KontoWahl.merke(KontoWahl.neu);
    if (amStart && context.mounted) {
      await Navigator.of(context).push<void>(MaterialPageRoute(
          builder: (_) => const ProfileEditorScreen(world: 'energie')));
    }
    onFertig(true);
  }

  Future<void> _konto(BuildContext context) async {
    final fertig = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => const KontoFindenScreen()));
    if (fertig == true) onFertig(false);
  }

  Future<void> _spaeter() async {
    if (amStart) await KontoWahl.merke(KontoWahl.spaeter);
    onFertig(false);
  }

  @override
  Widget build(BuildContext context) {
    final hoehe = MediaQuery.sizeOf(context).height * 0.3;
    return Scaffold(
      backgroundColor: _grund,
      body: SingleChildScrollView(
        padding:
            EdgeInsets.only(bottom: 24 + MediaQuery.paddingOf(context).bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: hoehe,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  WBRemotePicture(
                    introPhoto('intro_halle'),
                    width: double.infinity,
                    height: hoehe,
                    fit: BoxFit.cover,
                    fallback: Container(color: const Color(0xFF1B1A18)),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x000B0A09), _grund],
                        stops: [0.5, 1],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                      header: true,
                      child: const Text('Warst du schon einmal hier?',
                          style: _kopf)),
                  const SizedBox(height: 10),
                  const Text(
                      'Dann bekommst du dein altes Konto zurück, mit deinen '
                      'Punkten und Beiträgen. So entsteht kein zweites.',
                      style: _text),
                  const SizedBox(height: 22),
                  _Wahl(
                    icon: Icons.person_add_alt_1_rounded,
                    titel: 'Neu hier',
                    satz: 'Ich lege mir ein Profil an.',
                    onTap: () => _neu(context),
                  ),
                  const SizedBox(height: 12),
                  _Wahl(
                    icon: Icons.person_search_rounded,
                    titel: 'Ich habe schon ein Konto',
                    satz: 'Von einem anderen Handy oder von früher.',
                    onTap: () => _konto(context),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white70,
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: _spaeter,
                    child: Text(
                        amStart ? 'Erst einmal umsehen' : 'Jetzt kein Profil'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Wahl extends StatelessWidget {
  const _Wahl({
    required this.icon,
    required this.titel,
    required this.satz,
    required this.onTap,
  });
  final IconData icon;
  final String titel;
  final String satz;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: Material(
          color: const Color(0xFF17140F),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0x66EBBE3A)),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Icon(icon, color: _gold, size: 28),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(titel,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text(satz,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 14)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      color: Colors.white38),
                ],
              ),
            ),
          ),
        ),
      );
}

enum _Schritt { name, unbekannt, gefunden, gesendet }

/// Finds the old account by its name and sends the request to the team.
/// Returns true when the person is done here.
class KontoFindenScreen extends StatefulWidget {
  const KontoFindenScreen({super.key, this.angefragt});

  /// Name of a request that is already with the team.
  final String? angefragt;

  @override
  State<KontoFindenScreen> createState() => _KontoFindenScreenState();
}

class _KontoFindenScreenState extends State<KontoFindenScreen> {
  late final _name = TextEditingController(text: widget.angefragt);
  late _Schritt _schritt =
      widget.angefragt == null ? _Schritt.name : _Schritt.gesendet;
  bool _sucht = false;
  String? _meldung;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _suchen() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _meldung = 'Bitte gib deinen Benutzernamen ein.');
      return;
    }
    if (_mitPasswort(name)) {
      await KontoWahl.merke(KontoWahl.konto);
      if (!mounted) return;
      await Navigator.of(context).push<void>(MaterialPageRoute(
          builder: (_) => const ProfileEditorScreen(world: 'energie')));
      if (mounted) Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _sucht = true;
      _meldung = null;
    });
    final r = await UsernameAvailabilityService.instance.check(name);
    if (!mounted) return;
    setState(() {
      _sucht = false;
      switch (r.status) {
        case UsernameStatus.available:
          _schritt = _Schritt.unbekannt;
        case UsernameStatus.checkFailed:
          _meldung = 'Keine Verbindung. Deine Eingabe bleibt stehen. Bitte '
              'gleich noch einmal versuchen.';
        case UsernameStatus.taken || UsernameStatus.invalidFormat:
          // Older accounts may have names that are not allowed any more.
          _schritt = _Schritt.gefunden;
      }
    });
  }

  Future<void> _anfragen() async {
    final name = _name.text.trim();
    await showDialog<void>(
      context: context,
      builder: (_) => KontoWiederfindenDialog(username: name),
    );
    final offen = await ProfileSyncService.openClaim();
    if (offen == null || offen.toLowerCase() != name.toLowerCase()) return;
    await KontoWahl.merke(KontoWahl.konto);
    if (mounted) setState(() => _schritt = _Schritt.gesendet);
  }

  Future<void> _nochmal() async {
    setState(() => _sucht = true);
    final r = await ProfileRestoreService().checkAndRestoreProfiles();
    if (!mounted) return;
    setState(() {
      _sucht = false;
      _meldung = r.anyProfilePresent
          ? 'Dein Konto ist wieder da.'
          : 'Noch nicht freigegeben. Sobald das Team dich erkannt hat, kommt '
              'dein Konto beim nächsten Start von selbst zurück.';
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: _grund,
        appBar: AppBar(
          backgroundColor: _grund,
          title: const Text('Konto zurückholen'),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: switch (_schritt) {
                _Schritt.name => _nameTeil(),
                _Schritt.unbekannt => _unbekanntTeil(),
                _Schritt.gefunden => _gefundenTeil(),
                _Schritt.gesendet => _gesendetTeil(),
              },
            ),
          ),
        ),
      );

  List<Widget> _nameTeil() => [
        const Text('Wie war dein Benutzername?', style: _kopf),
        const SizedBox(height: 10),
        const Text(
            'Das ist der Name, der in der App bei deinen Beiträgen und '
            'Nachrichten stand.',
            style: _text),
        const SizedBox(height: 18),
        TextField(
          controller: _name,
          enabled: !_sucht,
          autocorrect: false,
          textInputAction: TextInputAction.search,
          style: const TextStyle(color: Colors.white, fontSize: 17),
          decoration: const InputDecoration(labelText: 'Benutzername'),
          onSubmitted: (_) => _suchen(),
        ),
        ..._meldungTeil(),
        const SizedBox(height: 20),
        _knopf(_sucht ? 'Wird gesucht …' : 'Weiter', _sucht ? null : _suchen),
      ];

  List<Widget> _unbekanntTeil() => [
        const Text('Diesen Namen gibt es nicht', style: _kopf),
        const SizedBox(height: 10),
        Text(
            '„${_name.text.trim()}“ haben wir nicht gefunden. Achte auf die '
            'genaue Schreibweise, auch auf Zahlen und Striche.',
            style: _text),
        const SizedBox(height: 20),
        _knopf('Anderen Namen versuchen',
            () => setState(() => _schritt = _Schritt.name)),
        const SizedBox(height: 8),
        _leise('Zurück zur Auswahl', () => Navigator.of(context).pop(false)),
      ];

  List<Widget> _gefundenTeil() => [
        const Text('Bist du das?', style: _kopf),
        const SizedBox(height: 10),
        Text(
            'Das Konto heißt „${_name.text.trim()}“. Den Namen kann jeder '
            'kennen. Deshalb vergleicht das Team deinen Namen, dein '
            'Geburtsdatum und deinen Geburtsort mit dem Konto. Erst danach '
            'kommt es auf dieses Handy.',
            style: _text),
        const SizedBox(height: 20),
        _knopf('Das bin ich', _anfragen),
        const SizedBox(height: 8),
        _leise('Anderen Namen versuchen',
            () => setState(() => _schritt = _Schritt.name)),
      ];

  List<Widget> _gesendetTeil() => [
        const Text('Deine Anfrage ist beim Team', style: _kopf),
        const SizedBox(height: 10),
        Text(
            'Sobald das Team dich erkannt hat, kommt dein Konto '
            '„${_name.text.trim()}“ beim nächsten Start von selbst auf dieses '
            'Handy.\n\nLege bis dahin bitte kein neues Profil an. Sonst kann '
            'das Team das alte Konto nicht mehr mit diesem Handy verbinden. '
            'Lesen und umsehen kannst du dich schon.',
            style: _text),
        ..._meldungTeil(),
        const SizedBox(height: 20),
        _knopf('Zur Weltenbibliothek', () => Navigator.of(context).pop(true)),
        const SizedBox(height: 8),
        _leise(_sucht ? 'Wird geprüft …' : 'Jetzt prüfen',
            _sucht ? null : _nochmal),
      ];

  List<Widget> _meldungTeil() => [
        if (_meldung case final m?) ...[
          const SizedBox(height: 14),
          Semantics(
            liveRegion: true,
            child: Text(m,
                style: const TextStyle(
                    color: Color(0xFFE3C58A), fontSize: 15, height: 1.4)),
          ),
        ],
      ];

  Widget _knopf(String text, VoidCallback? tun) => FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: _gold,
          foregroundColor: Colors.black,
          minimumSize: const Size.fromHeight(54),
        ),
        onPressed: tun,
        child: Text(text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
      );

  Widget _leise(String text, VoidCallback? tun) => TextButton(
        style: TextButton.styleFrom(
          foregroundColor: Colors.white70,
          minimumSize: const Size(48, 48),
        ),
        onPressed: tun,
        child: Text(text),
      );
}
