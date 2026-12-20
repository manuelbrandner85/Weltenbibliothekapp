// Tells in one sentence that saved things move along with the account, asks
// once, and shows when something still waits for the internet.

import 'dart:convert';

import 'package:share_plus/share_plus.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/mitnahme/mitnahme_dienst.dart';

const _gold = Color(0xFFEBBE3A);
const _grau = TextStyle(color: Colors.white70, fontSize: 14, height: 1.4);
const _hell = TextStyle(
    color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600);

/// The one sentence. Also used in the question after the start.
const mitnahmeSatz =
    'Deine gemerkten Sachen, dein Wissenstresor und deine Lernkarten werden '
    'mit deinem Konto auf unserem Server gespeichert, damit sie auf einem '
    'neuen Handy wieder da sind.';

/// What "with the account" means for the own notes. The vault has no lock of
/// its own, so nothing here may promise one.
const mitnahmeEhrlich =
    'Andere Menschen in der App sehen davon nichts. Deine Notizen sind auf '
    'dem Server aber nicht mit einem eigenen Schlüssel gesperrt. Schreibe '
    'deshalb keine Passwörter hinein.';

/// Shared by the card, the settings and the question after the start.
Future<void> mitnahmeAusschalten(BuildContext context) async {
  final d = MitnahmeDienst.instance;
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      backgroundColor: const Color(0xFF1B1C21),
      title: const Text('Nicht mehr mitnehmen?', style: _hell),
      content: const SingleChildScrollView(
        child: Text(
          'Die Kopie bei deinem Konto wird gelöscht. Auf diesem Handy bleibt '
          'alles, wie es ist. Auf einem neuen Handy fängst du dann leer an.',
          style: _grau,
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Abbrechen')),
        TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Ausschalten')),
      ],
    ),
  );
  if (ok != true) return;
  final fertig = await d.ausschalten();
  if (!context.mounted) return;
  ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(
    content: Text(fertig
        ? 'Ausgeschaltet. Die Kopie bei deinem Konto ist gelöscht.'
        : 'Ausgeschaltet. Die Kopie wird gelöscht, sobald du Internet hast.'),
  ));
}

/// On the pages with saved things: the question while nobody answered it,
/// afterwards only a quiet line.
class MitnahmeKarte extends StatelessWidget {
  const MitnahmeKarte({super.key});

  @override
  Widget build(BuildContext context) {
    final d = MitnahmeDienst.instance;
    return ListenableBuilder(
      listenable: d,
      builder: (context, _) => switch (d.lage) {
        MitnahmeLage.unbekannt ||
        MitnahmeLage.ohneName ||
        MitnahmeLage.aus =>
          const SizedBox.shrink(),
        MitnahmeLage.ungefragt => const _Frage(),
        MitnahmeLage.anderesKonto => const _AnderesKonto(),
        MitnahmeLage.wartet => _zeile(
            Icons.cloud_off_outlined,
            d.offen == 0
                ? 'Wartet auf Internet. Auf diesem Handy ist alles da.'
                : 'Wartet auf Internet (${d.offen}). Auf diesem Handy ist '
                    'alles da.'),
        MitnahmeLage.laeuft =>
          _zeile(Icons.sync_rounded, 'Wird mit deinem Konto abgeglichen …'),
        MitnahmeLage.aktuell => _zeile(Icons.smartphone_rounded,
            'Zieht mit deinem Konto auf ein neues Handy um.'),
      },
    );
  }

  Widget _zeile(IconData icon, String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(icon, color: Colors.white54, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(text, style: _grau)),
          ],
        ),
      );
}

class _Rahmen extends StatelessWidget {
  const _Rahmen({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF15161A),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0x40EBBE3A)),
        ),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: children),
      );
}

class _Frage extends StatelessWidget {
  const _Frage();

  @override
  Widget build(BuildContext context) => _Rahmen(children: [
        Semantics(
            header: true,
            child: const Text('Auf ein neues Handy mitnehmen?', style: _hell)),
        const SizedBox(height: 6),
        const Text(mitnahmeSatz, style: _grau),
        const SizedBox(height: 6),
        const Text(mitnahmeEhrlich, style: _grau),
        const SizedBox(height: 12),
        const _JaNein(),
      ]);
}

class _JaNein extends StatelessWidget {
  const _JaNein({this.danach});
  final VoidCallback? danach;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _gold,
              foregroundColor: Colors.black,
              minimumSize: const Size(48, 48),
            ),
            onPressed: () {
              danach?.call();
              MitnahmeDienst.instance.einschalten();
            },
            child: const Text('In Ordnung'),
          ),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white70,
              side: const BorderSide(color: Colors.white24),
              minimumSize: const Size(48, 48),
            ),
            onPressed: () {
              danach?.call();
              MitnahmeDienst.instance.ausschalten();
            },
            child: const Text('Lieber nicht'),
          ),
        ],
      );
}

class _AnderesKonto extends StatelessWidget {
  const _AnderesKonto();

  @override
  Widget build(BuildContext context) => _Rahmen(children: [
        const Text('Hier ist jetzt ein anderes Konto', style: _hell),
        const SizedBox(height: 6),
        const Text(
            'Was auf diesem Handy gemerkt ist, gehört zu einem anderen Konto. '
            'Soll es auch in das Konto, das jetzt hier angemeldet ist?',
            style: _grau),
        const SizedBox(height: 12),
        Wrap(spacing: 10, runSpacing: 10, children: [
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _gold,
              foregroundColor: Colors.black,
              minimumSize: const Size(48, 48),
            ),
            onPressed: () => MitnahmeDienst.instance.inDiesesKonto(),
            child: const Text('Ja, zusammenlegen'),
          ),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white70,
              side: const BorderSide(color: Colors.white24),
              minimumSize: const Size(48, 48),
            ),
            onPressed: () => mitnahmeAusschalten(context),
            child: const Text('Nein, nicht mitnehmen'),
          ),
        ]),
      ]);
}

/// Once after the start, for people who have something to take along.
Future<void> zeigeMitnahmeFrage(BuildContext context) => showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: const Color(0xFF1B1C21),
        title: const Text('Auf ein neues Handy mitnehmen?', style: _hell),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(mitnahmeSatz, style: _grau),
              const SizedBox(height: 8),
              const Text(mitnahmeEhrlich, style: _grau),
              const SizedBox(height: 8),
              const Text('Das kannst du in den Einstellungen jederzeit ändern.',
                  style: _grau),
              const SizedBox(height: 16),
              _JaNein(danach: () => Navigator.of(c).pop()),
            ],
          ),
        ),
      ),
    );

/// The part of the settings: switch, state, copy to take away.
class MitnahmeEinstellung extends StatefulWidget {
  const MitnahmeEinstellung({super.key});

  @override
  State<MitnahmeEinstellung> createState() => _MitnahmeEinstellungState();
}

class _MitnahmeEinstellungState extends State<MitnahmeEinstellung> {
  bool _holt = false;

  Future<void> _kopie() async {
    setState(() => _holt = true);
    final text = await MitnahmeDienst.instance.kopie();
    if (!mounted) return;
    setState(() => _holt = false);
    if (text == null) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(
          content: Text('Keine Verbindung. Bitte gleich noch einmal '
              'versuchen.')));
      return;
    }
    await Share.shareXFiles([
      XFile.fromData(utf8.encode(text),
          mimeType: 'application/json', name: 'weltenbibliothek-kopie.json'),
    ]);
  }

  String _stand(MitnahmeDienst d) => switch (d.lage) {
        MitnahmeLage.unbekannt => 'Wird geprüft, sobald du Internet hast.',
        MitnahmeLage.ohneName => 'Dafür brauchst du zuerst ein Profil.',
        MitnahmeLage.ungefragt => 'Noch nicht eingeschaltet.',
        MitnahmeLage.aus => d.loeschenOffen
            ? 'Aus. Die Kopie wird gelöscht, sobald du Internet hast.'
            : 'Aus. Alles bleibt nur auf diesem Handy.',
        MitnahmeLage.wartet => d.offen == 0
            ? 'An. Wartet auf Internet.'
            : 'An. Wartet auf Internet (${d.offen}).',
        MitnahmeLage.laeuft => 'An. Wird gerade abgeglichen …',
        MitnahmeLage.aktuell => 'An. Alles ist bei deinem Konto.',
        MitnahmeLage.anderesKonto => 'Wartet auf deine Antwort.',
      };

  @override
  Widget build(BuildContext context) {
    final d = MitnahmeDienst.instance;
    return ListenableBuilder(
      listenable: d,
      builder: (context, _) {
        final gesperrt = d.lage == MitnahmeLage.unbekannt ||
            d.lage == MitnahmeLage.ohneName ||
            d.lage == MitnahmeLage.anderesKonto;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Material(
              type: MaterialType.transparency,
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Gemerktes mitnehmen', style: _hell),
                subtitle: Text(_stand(d), style: _grau),
                value: d.an,
                activeColor: _gold,
                onChanged: gesperrt
                    ? null
                    : (v) => v ? d.einschalten() : mitnahmeAusschalten(context),
              ),
            ),
            if (d.lage == MitnahmeLage.anderesKonto) const _AnderesKonto(),
            const SizedBox(height: 4),
            const Text(mitnahmeSatz, style: _grau),
            const SizedBox(height: 6),
            const Text(mitnahmeEhrlich, style: _grau),
            if (d.nichtMitgenommen > 0) ...[
              const SizedBox(height: 8),
              Text(
                d.nichtMitgenommen == 1
                    ? 'Ein Eintrag ist zu lang oder es sind zu viele. Er '
                        'bleibt nur auf diesem Handy.'
                    : '${d.nichtMitgenommen} Einträge sind zu lang oder es '
                        'sind zu viele. Sie bleiben nur auf diesem Handy.',
                style: const TextStyle(
                    color: Color(0xFFE3C58A), fontSize: 14, height: 1.4),
              ),
            ],
            if (d.an) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: _gold,
                  side: const BorderSide(color: Color(0xFF6B5A33)),
                  minimumSize: const Size(48, 48),
                ),
                onPressed: _holt ? null : _kopie,
                icon: const Icon(Icons.ios_share_rounded, size: 18),
                label: Text(_holt ? 'Einen Moment …' : 'Kopie herunterladen'),
              ),
            ],
          ],
        );
      },
    );
  }
}
