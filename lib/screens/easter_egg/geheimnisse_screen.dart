// The hidden area: six stages that open with the points total, and one
// secret per world that opens with the points of that world. Locked stages
// show how many points are missing. Opened from the portal (ten taps or the
// automatic reveal).

import 'package:flutter/services.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/symbole/symbol_lexikon.dart';
import '../../data/verborgenes_archiv.dart';
import '../../services/points_service.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/cinematic/wb_vignette.dart';
import '../vorhang/symbole/symbol_detail_screen.dart';
import '../vorhang/unseen/unseen_archive_screen.dart';
import 'geheime_karte_screen.dart';
import 'geheimnis_stufen.dart';
import 'numerologie_realtime_screen.dart';
import 'portal_defense_game_screen.dart';
import 'raetselpfad_screen.dart';
import 'realitaets_hopper_screen.dart';
import 'sternenkammer_screen.dart';
import 'time_capsule_screen.dart';
import 'verborgenes_archiv_screen.dart';
import 'zufalls_tagebuch_screen.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../widgets/wb/wb_box_decoration.dart';

const _gold = Color(0xFFE7C77A);

/// Symbol of the day from the whole symbol lexicon: the same for everyone
/// on one calendar day.
int symbolDesTagesIndex(DateTime day, int count) {
  final d = DateTime(day.year, day.month, day.day);
  final n = d.difference(DateTime(2024)).inDays;
  return count == 0 ? 0 : (n * 7919) % count;
}

class GeheimnisseScreen extends StatefulWidget {
  const GeheimnisseScreen({
    super.key,
    required this.onHiddenFacts,
    required this.onPortalAchievements,
    required this.onSharePortal,
    required this.onAbout,
  });

  final VoidCallback onHiddenFacts;
  final VoidCallback onPortalAchievements;
  final VoidCallback onSharePortal;
  final VoidCallback onAbout;

  @override
  State<GeheimnisseScreen> createState() => _GeheimnisseScreenState();
}

class _GeheimnisseScreenState extends State<GeheimnisseScreen> {
  final _points = PointsService.instance;

  @override
  void initState() {
    super.initState();
    // Fresh world points from the server; the page works with the last
    // known values meanwhile.
    _points.restore().catchError((_) => null).ignore();
  }

  void _open(Widget screen) {
    HapticFeedback.selectionClick();
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  List<_Tuer> _tueren(String stufe) => switch (stufe) {
        'fluestern' => [
            _Tuer('Schon gewusst?', 'Kurze wahre Geschichten mit Quelle',
                Icons.lightbulb_outline_rounded, widget.onHiddenFacts),
            _Tuer('Symbol des Tages', 'Jeden Tag ein Symbol aus dem Lexikon',
                Icons.auto_awesome_rounded, () {
              final s = alleSymbole[
                  symbolDesTagesIndex(DateTime.now(), alleSymbole.length)];
              _open(SymbolDetailScreen(symbol: s));
            }),
            _Tuer(
                'Heute in Zahlen',
                'Datum und Uhrzeit, numerologisch erklärt',
                Icons.calculate_rounded,
                () => _open(const NumerologieRealtimeScreen())),
          ],
        'portal' => [
            _Tuer(
                'Zeitkapsel',
                'Ein Brief an dich, der später aufgeht',
                Icons.hourglass_bottom_rounded,
                () => _open(const TimeCapsuleScreen())),
            _Tuer(
                'Tagebuch der Zufälle',
                'Zufälle und Déjà-vus festhalten',
                Icons.edit_note_rounded,
                () => _open(const ZufallsTagebuchScreen())),
            _Tuer(
                'Welt-Quiz',
                'Welche der vier Welten passt zu dir?',
                Icons.public_rounded,
                () => _open(const RealitaetsHopperScreen())),
            _Tuer(
                'Portal verteidigen',
                'Ein Spiel mit Bestwert',
                Icons.shield_rounded,
                () => _open(const PortalDefenseGameScreen())),
          ],
        'karte' => [
            _Tuer('Geheime Karte', '24 Orte mit Originalfotos',
                Icons.map_rounded, () => _open(const GeheimeKarteScreen())),
            _Tuer(
                'Rätselpfad',
                'Acht Rätsel, von Ort zu Ort',
                Icons.psychology_rounded,
                () => _open(const RaetselpfadScreen())),
          ],
        'archiv' => [
            _Tuer(
                'Originale ansehen',
                '${verborgenesArchiv.length} seltene Schriften',
                Icons.inventory_2_outlined,
                () => _open(const VerborgenesArchivScreen())),
          ],
        'hueter' => [
            _Tuer(
                'Dein Hüter-Abzeichen',
                'Steht neben deinem Namen in der Bestenliste',
                Icons.workspace_premium_rounded,
                _zeigeAbzeichen),
          ],
        'sterne' => [
            _Tuer('Sternenkammer betreten', 'Jeder Erfolg ein Stern',
                Icons.star_rounded, () => _open(const SternenkammerScreen())),
          ],
        _ => const [],
      };

  void _zeigeAbzeichen() {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF14110F),
        icon:
            const Icon(Icons.workspace_premium_rounded, color: _gold, size: 48),
        title: const Text('Hüter der Weltenbibliothek',
            style: TextStyle(color: Colors.white)),
        content: Text(
          'Ab $hueterPunkte Punkten steht in der Bestenliste ein goldenes '
          'Abzeichen neben deinem Namen. Alle anderen sehen es dort auch.',
          style: const TextStyle(color: Colors.white70, height: 1.4),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Schön')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      backgroundColor: const Color(0xFF070605),
      appBar: WBGlassAppBar(world: WBWorld.neutral, title: 'Geheimnisse'),
      body: Stack(children: [
        ValueListenableBuilder<int>(
          valueListenable: _points.total,
          builder: (context, total, _) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
            children: [
              _Kopf(total: total),
              const SizedBox(height: 16),
              for (final s in geheimnisStufen) ...[
                _StufeKarte(
                  stufe: s,
                  total: total,
                  tueren: _tueren(s.id),
                ),
                const SizedBox(height: 14),
              ],
              const SizedBox(height: 8),
              const _Ueberschrift('Welt-Geheimnisse',
                  'Je $weltGeheimnisPunkte Punkte in einer Welt öffnen ihr Original aus dem Archiv früher.'),
              ValueListenableBuilder<Map<String, int>>(
                valueListenable: _points.worlds,
                builder: (context, worlds, _) => Column(children: [
                  for (final o in verborgenesArchiv)
                    if (o.welt != null)
                      _WeltGeheimnis(
                        original: o,
                        punkte: worlds[o.welt] ?? 0,
                        archivOffen: total >=
                            geheimnisStufen
                                .firstWhere((s) => s.id == 'archiv')
                                .ab,
                        onOpen: () => _open(ArchiveReadScreen(item: o.item)),
                      ),
                ]),
              ),
              const SizedBox(height: 20),
              const _Ueberschrift(
                  'Dein Portal', 'Was du am Portal erlebt hast.'),
              _Zeile(Icons.emoji_events, 'Portal-Auszeichnungen',
                  widget.onPortalAchievements),
              _Zeile(Icons.share_rounded, 'Deinen Weg teilen',
                  widget.onSharePortal),
              _Zeile(Icons.info_outline, 'Über das Portal', widget.onAbout),
            ],
          ),
        ),
        const IgnorePointer(child: WBVignette()),
      ]),
    );
  }
}

class _Tuer {
  const _Tuer(this.titel, this.unter, this.icon, this.onTap);
  final String titel;
  final String unter;
  final IconData icon;
  final VoidCallback onTap;
}

class _Kopf extends StatelessWidget {
  const _Kopf({required this.total});
  final int total;

  @override
  Widget build(BuildContext context) {
    final next = naechsteStufe(total);
    final offen = geheimnisStufen.where((s) => stufeOffen(s, total)).length;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF15110D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _gold.withValues(alpha: 0.35)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
            '$total Punkte · $offen von ${geheimnisStufen.length} Stufen offen',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: fortschrittZurNaechsten(total),
            minHeight: 8,
            backgroundColor: Colors.white12,
            color: _gold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          next == null
              ? 'Alle Stufen sind offen. Du kennst jedes Geheimnis.'
              : 'Noch ${next.ab - total} Punkte bis „${next.name}“',
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
        const SizedBox(height: 4),
        const Text(
            'Punkte sammelst du überall in der App: lesen, recherchieren, '
            'Werkzeuge nutzen, chatten und Erfolge.',
            style: TextStyle(color: Colors.white38, fontSize: 13, height: 1.4)),
      ]),
    );
  }
}

class _StufeKarte extends StatelessWidget {
  const _StufeKarte(
      {required this.stufe, required this.total, required this.tueren});
  final GeheimnisStufe stufe;
  final int total;
  final List<_Tuer> tueren;

  @override
  Widget build(BuildContext context) {
    final offen = stufeOffen(stufe, total);
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF110E0B),
          border: Border.all(
              color: offen ? _gold.withValues(alpha: 0.5) : Colors.white12),
          borderRadius: BorderRadius.circular(18),
        ),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(
            height: 150,
            child: Stack(fit: StackFit.expand, children: [
              ColorFiltered(
                colorFilter: offen
                    ? const ColorFilter.mode(Colors.transparent, BlendMode.dst)
                    : const ColorFilter.matrix(<double>[
                        0.2, 0.5, 0.1, 0, -10, //
                        0.2, 0.5, 0.1, 0, -10, //
                        0.2, 0.5, 0.1, 0, -10, //
                        0, 0, 0, 1, 0,
                      ]),
                child: Image.asset(stufe.bild,
                    fit: BoxFit.cover,
                    semanticLabel: stufe.name,
                    errorBuilder: (_, __, ___) =>
                        const ColoredBox(color: Color(0xFF1A1511))),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xE6000000)],
                    stops: [0.35, 1],
                  ),
                ),
              ),
              Positioned(
                left: 14,
                right: 14,
                bottom: 12,
                child:
                    Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('AB ${stufe.ab} PUNKTEN',
                              style: TextStyle(
                                  color: offen ? _gold : Colors.white54,
                                  fontSize: 12,
                                  letterSpacing: 1.6,
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text(stufe.name,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold)),
                        ]),
                  ),
                  Icon(offen ? Icons.lock_open_rounded : Icons.lock_rounded,
                      color: offen ? _gold : Colors.white54),
                ]),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
            child: Text(stufe.kurz,
                style: const TextStyle(
                    color: Colors.white70, fontSize: 14, height: 1.4)),
          ),
          if (offen)
            for (final t in tueren)
              Material(
                  type: MaterialType.transparency,
                  child: ListTile(
                    leading: Icon(t.icon, color: _gold),
                    title: Text(t.titel,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 15)),
                    subtitle: Text(t.unter,
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 13)),
                    trailing:
                        const Icon(Icons.chevron_right, color: Colors.white38),
                    onTap: t.onTap,
                  ))
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
              child: Text(
                  'Noch ${stufe.ab - total} Punkte, dann öffnet sich diese Stufe.',
                  style: const TextStyle(color: Colors.white38, fontSize: 13)),
            ),
          const SizedBox(height: 6),
        ]),
      ),
    );
  }
}

class _WeltGeheimnis extends StatelessWidget {
  const _WeltGeheimnis({
    required this.original,
    required this.punkte,
    required this.archivOffen,
    required this.onOpen,
  });
  final ArchivOriginal original;
  final int punkte;
  final bool archivOffen;
  final VoidCallback onOpen;

  static const _namen = {
    'materie': 'Materie',
    'energie': 'Energie',
    'vorhang': 'Vorhang',
    'ursprung': 'Ursprung',
  };

  @override
  Widget build(BuildContext context) {
    final offen = archivOffen || punkte >= weltGeheimnisPunkte;
    final welt = _namen[original.welt] ?? '';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF15110D),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: offen ? _gold.withValues(alpha: 0.4) : Colors.white10),
      ),
      child: Material(
          type: MaterialType.transparency,
          child: ListTile(
            leading: Icon(offen ? Icons.lock_open_rounded : Icons.lock_rounded,
                color: offen ? _gold : Colors.white38),
            title: Text(offen ? original.item.title : 'Siegel der $welt',
                style: const TextStyle(color: Colors.white, fontSize: 15)),
            subtitle: Text(
              offen
                  ? '$welt · ${original.jahr}'
                  : '$punkte von $weltGeheimnisPunkte Punkten in $welt',
              style: const TextStyle(color: Colors.white54, fontSize: 13),
            ),
            trailing: offen
                ? const Icon(Icons.chevron_right, color: Colors.white38)
                : null,
            onTap: offen ? onOpen : null,
          )),
    );
  }
}

class _Ueberschrift extends StatelessWidget {
  const _Ueberschrift(this.titel, this.unter);
  final String titel;
  final String unter;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(titel,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(unter,
              style: const TextStyle(color: Colors.white54, fontSize: 13)),
        ]),
      );
}

class _Zeile extends StatelessWidget {
  const _Zeile(this.icon, this.titel, this.onTap);
  final IconData icon;
  final String titel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon, color: Colors.white60),
        title: Text(titel, style: const TextStyle(color: Colors.white)),
        trailing: const Icon(Icons.chevron_right, color: Colors.white38),
        onTap: () {
          Navigator.pop(context);
          onTap();
        },
      );
}
