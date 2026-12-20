// "Noch nicht gesendet": what was written without internet. Waiting entries
// leave the list by themselves; what was refused can be sent again or thrown
// away.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/mitnahme/mitnahme_dienst.dart';
import '../../services/offline_sync_service.dart';
import '../../services/profile_sync_service.dart';
import '../../services/sende_status.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../mein_wissen/mw_teile.dart';
import 'profile_editor_screen.dart';

String _was(OfflineActionType t) => switch (t) {
      OfflineActionType.sendMessage => 'Nachricht im Chat',
      OfflineActionType.editMessage => 'Geänderte Nachricht',
      OfflineActionType.deleteMessage => 'Gelöschte Nachricht',
      OfflineActionType.createPost => 'Beitrag',
      OfflineActionType.updatePost => 'Geänderter Beitrag',
      OfflineActionType.deletePost => 'Gelöschter Beitrag',
      OfflineActionType.uploadFile => 'Datei',
      OfflineActionType.updateProfile => 'Profil',
    };

class NochNichtGesendetScreen extends StatefulWidget {
  const NochNichtGesendetScreen({super.key, this.start});

  /// Shown right away (tests and pictures).
  final List<WartenderEintrag>? start;

  /// Whether the page is open already.
  static bool offen = false;

  @override
  State<NochNichtGesendetScreen> createState() =>
      _NochNichtGesendetScreenState();
}

class _NochNichtGesendetScreenState extends State<NochNichtGesendetScreen> {
  List<WartenderEintrag>? _liste;
  bool _fehlt = false;
  bool _sendet = false;

  @override
  void initState() {
    super.initState();
    NochNichtGesendetScreen.offen = true;
    _liste = widget.start;
    if (_liste == null) {
      OfflineSyncService().addListener(_laden);
      _laden();
    }
  }

  @override
  void dispose() {
    NochNichtGesendetScreen.offen = false;
    OfflineSyncService().removeListener(_laden);
    super.dispose();
  }

  Future<void> _laden() async {
    if (widget.start != null) return;
    try {
      final liste = await OfflineSyncService().eintraege();
      if (mounted) {
        setState(() {
          _liste = liste;
          _fehlt = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _liste ??= const [];
          _fehlt = true;
        });
      }
    }
  }

  Future<void> _alles() async {
    setState(() => _sendet = true);
    await SendeStatus.instance.sendeAlles();
    if (!mounted) return;
    setState(() => _sendet = false);
    await _laden();
    if (mounted && SendeStatus.instance.warten > 0) {
      mwMeldung(context, 'Noch keine Verbindung. Es wird weiter versucht.');
    }
  }

  Future<void> _verwerfen(WartenderEintrag e) async {
    if (!await mwFrageLoeschen(
        context, 'Nicht mehr senden? Der Text ist dann weg.',
        ja: 'Verwerfen')) {
      return;
    }
    await OfflineSyncService().verwerfen(e.id);
  }

  @override
  Widget build(BuildContext context) {
    final liste = _liste;
    return ValueListenableBuilder<String?>(
      valueListenable: ProfileSyncService.wartet,
      builder: (context, profil, _) {
        final offen = [
          for (final e in liste ?? const <WartenderEintrag>[])
            if (e.fehler == null) e,
        ];
        final fehler = [
          for (final e in liste ?? const <WartenderEintrag>[])
            if (e.fehler != null) e,
        ];
        final profilFehler = profil != null && profil.isNotEmpty;
        final mitnahme = MitnahmeDienst.instance;
        final mitnahmeWartet =
            mitnahme.lage == MitnahmeLage.wartet && mitnahme.offen > 0;
        final leer = liste != null &&
            liste.isEmpty &&
            profil == null &&
            !mitnahmeWartet;
        return WBSubPage(
          world: WBWorld.neutral,
          title: 'Noch nicht gesendet',
          onRefresh: _alles,
          children: [
            const Text(
              'Was du ohne Internet schreibst, bleibt hier liegen und geht '
              'von selbst raus, sobald du wieder Internet hast.',
              style: mwGrau,
            ),
            if (_fehlt)
              const MwHinweis('Die Liste ließ sich nicht lesen. Zieh die '
                  'Seite nach unten, um es noch einmal zu versuchen.'),
            if (liste == null)
              const Padding(
                  padding: EdgeInsets.only(top: 20),
                  child: LinearProgressIndicator())
            else if (leer && !_fehlt)
              const Padding(
                padding: EdgeInsets.only(top: 24),
                child: Text('Alles ist gesendet.', style: mwText),
              ),
            if (fehler.isNotEmpty || profilFehler) ...[
              const MwTitel('Nicht gesendet'),
              if (profilFehler) _profil(profil),
              for (final e in fehler) _karte(e),
            ],
            if (offen.isNotEmpty || profil == '' || mitnahmeWartet) ...[
              const MwTitel('Wartet auf Internet'),
              if (profil == '') _profil(null),
              for (final e in offen) _karte(e),
              if (mitnahmeWartet)
                MwKarte(
                  child: Text(
                    mitnahme.offen == 1
                        ? 'Eine gemerkte Sache kommt noch in dein Konto.'
                        : '${mitnahme.offen} gemerkte Sachen kommen noch in '
                            'dein Konto.',
                    style: mwText,
                  ),
                ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: MwKnopf('Jetzt versuchen',
                    icon: Icons.refresh_rounded,
                    busy: _sendet,
                    onPressed: _alles),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _profil(String? fehler) => MwKarte(
        rand: fehler == null ? null : const Color(0x66FFA58A),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Dein Profil', style: mwText),
            const SizedBox(height: 4),
            Text(
                fehler ??
                    'Auf diesem Handy gespeichert, noch nicht in deinem Konto.',
                style: mwGrau),
            if (fehler != null) ...[
              const SizedBox(height: 10),
              MwKnopf('Profil öffnen',
                  icon: Icons.person_outline_rounded,
                  onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                          builder: (_) =>
                              const ProfileEditorScreen(world: 'energie')))),
            ],
          ],
        ),
      );

  Widget _karte(WartenderEintrag e) {
    final welt = weltTitel(e.welt);
    final fehler = e.fehler;
    final zeit = e.zeit.toLocal();
    final uhr = '${zeit.hour.toString().padLeft(2, '0')}:'
        '${zeit.minute.toString().padLeft(2, '0')}';
    return MwKarte(
      rand: fehler == null ? null : const Color(0x66FFA58A),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
              [
                _was(e.type),
                if (welt.isNotEmpty) welt,
                '${mwDatum(zeit)}, $uhr Uhr',
              ].join(' · '),
              style: mwGrau),
          const SizedBox(height: 6),
          if (e.fremd)
            const Text(
                'Mit einem anderen Konto geschrieben. Es wird gesendet, wenn '
                'dieses Konto wieder hier angemeldet ist.',
                style: mwText)
          else if (e.text.isNotEmpty)
            PlainText(e.text,
                maxLines: 6, overflow: TextOverflow.ellipsis, style: mwText),
          if (fehler != null) ...[
            const SizedBox(height: 8),
            Text(fehler.isEmpty ? 'Das wurde nicht angenommen.' : fehler,
                style: const TextStyle(
                    color: Color(0xFFFFA58A), fontSize: 14, height: 1.4)),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              if (fehler != null && !e.fremd)
                MwKnopf('Nochmal senden',
                    icon: Icons.send_rounded,
                    onPressed: () => OfflineSyncService().nochmalSenden(e.id)),
              TextButton(
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: () => _verwerfen(e),
                child: const Text('Verwerfen'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
