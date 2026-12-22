// Lucid dreaming school: thirty days with one lesson each, a morning log,
// reminders for reality checks, night techniques and own statistics.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/klartraum_lektionen.dart';
import '../../../data/energie/klartraum_techniken.dart';
import '../../../services/energie/klartraum_erinnerung.dart';
import '../../../services/energie/klartraum_kurs.dart';
import '../../../services/spirit_store.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/spirit_for_you.dart' show openSpiritTool;
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'fruehere_leben_teile_screen.dart';
import 'klartraum_erinnerung_screen.dart';
import 'klartraum_hinweis.dart';
import 'klartraum_morgen_screen.dart';
import 'klartraum_statistik_screen.dart';
import 'klartraum_tag_screen.dart';

class KlartraumScreen extends StatefulWidget {
  const KlartraumScreen({super.key, this.eingebettet = false});

  /// Shown as a tab inside the dream interpretation, without its own bar.
  final bool eingebettet;

  @override
  State<KlartraumScreen> createState() => _KlartraumScreenState();
}

class _KlartraumScreenState extends State<KlartraumScreen> {
  KlartraumStand _stand = const KlartraumStand();
  List<KlartraumNacht> _naechte = const [];
  List<Map<String, dynamic>> _traeume = const [];
  bool _erinnert = false;

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
    // Keeps the next fourteen days filled as long as somebody looks in.
    unawaited(KlartraumErinnerung.plane().catchError((Object e) {
      debugPrint('lucid reminders not planned: $e');
      return false;
    }));
  }

  Future<void> _lade() async {
    try {
      final stand = await KlartraumStand.lade();
      final naechte = await klartraumAblage.alle();
      final an = await KlartraumErinnerung.an();
      if (!mounted) return;
      setState(() {
        _stand = stand;
        _naechte = naechte;
        _erinnert = an;
      });
      final traeume = await SpiritStore.of('dream_journal_v2').rows();
      if (mounted) setState(() => _traeume = traeume);
    } catch (e) {
      debugPrint('lucid course not loaded: $e');
    }
  }

  Future<void> _geh(Widget seite) async {
    await oeffneTeil<void>(context, seite);
    await _lade();
  }

  @override
  Widget build(BuildContext context) {
    final jetzt = DateTime.now();
    final stat = KlartraumStatistik(_naechte, _traeume, jetzt);
    final offen = _stand.offenBis(jetzt);
    final fertigHeute = _stand.heuteFertig(jetzt);
    final heuteNacht = _naechte.any((n) => n.tag == klartraumTagKey(jetzt));
    return RestrictionGate(
      scope: 'spirit_tools',
      page: !widget.eingebettet,
      child: _seite(
        [
          const KopfFoto('energie/klartraum/kopf.webp',
              'Schlafzimmer in der Morgendämmerung, Heft und Stift am Bett'),
          const SizedBox(height: 16),
          const Text(
              'In dreißig Tagen lernst du, im Traum zu merken, dass du träumst. '
              'Jeden Tag eine kurze Lektion, morgens ein paar Worte.',
              style: geburtText),
          const SizedBox(height: 16),
          TeilKarte(children: [
            Text(
                _stand.geschafft
                    ? 'Kurs geschafft'
                    : 'Tag $offen von ${KlartraumStand.tage}',
                style: teilMarke),
            const SizedBox(height: 4),
            Text(klartraumTage[offen - 1].titel, style: teilTitel),
            const SizedBox(height: 8),
            Semantics(
              label: 'Fortschritt im Kurs',
              value: '${_stand.fertig} von ${KlartraumStand.tage} Tagen',
              excludeSemantics: true,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: _stand.fertig / KlartraumStand.tage,
                  minHeight: 6,
                  backgroundColor: Colors.white12,
                  color: geburtAkzent,
                ),
              ),
            ),
            const SizedBox(height: 10),
            if (fertigHeute && !_stand.geschafft) ...[
              const Text('Für heute fertig. Morgen geht es weiter.',
                  style: geburtKlein),
              const SizedBox(height: 6),
            ],
            FilledButton(
              style: teilKnopf,
              onPressed: () => _geh(KlartraumTagScreen(offen)),
              child: Text(fertigHeute || _stand.geschafft
                  ? 'Noch einmal lesen'
                  : 'Lektion öffnen'),
            ),
          ]),
          TeilZeile(
            icon: Icons.wb_twilight,
            titel: heuteNacht ? 'Heutiger Morgen' : 'Wie war deine Nacht?',
            text: heuteNacht
                ? 'Eingetragen. Du kannst es noch ändern.'
                : 'Trag kurz ein, woran du dich erinnerst.',
            onTap: () => _geh(const KlartraumMorgenScreen()),
          ),
          TeilZeile(
            icon: Icons.insights,
            titel: 'Deine Statistik',
            text: stat.gesamt == 0
                ? 'Füllt sich mit deinem ersten Morgen.'
                : 'In ${stat.prozentErinnert} % der Nächte erinnert, '
                    '${stat.klar} klar.',
            onTap: () => _geh(KlartraumStatistikScreen(stat)),
          ),
          TeilZeile(
            icon: Icons.notifications_active,
            titel: 'Erinnerung: Wach oder Traum?',
            text: _erinnert
                ? 'Eingeschaltet'
                : 'Dein Handy fragt dich tagsüber zu deinen Zeiten.',
            onTap: () => _geh(const KlartraumErinnerungScreen()),
          ),
          if (!widget.eingebettet)
            TeilZeile(
              icon: Icons.menu_book,
              titel: 'Dein Traumtagebuch',
              text: 'Alle Träume lesen und deuten lassen',
              onTap: () => openSpiritTool?.call(context, 'Traumdeutung'),
            ),
          const WissenTitel('Techniken für die Nacht'),
          for (final t in klartraumTechniken)
            TeilZeile(
              icon: Icons.nightlight_round,
              titel: t.name,
              text: t.kurz,
              onTap: () => oeffneTeil<void>(context, KlartraumTechnikScreen(t)),
            ),
          const WissenTitel('Alle dreißig Tage'),
          for (var i = 1; i <= KlartraumStand.tage; i++) ...[
            if (klartraumWochen[i] case final woche?)
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 2),
                child: Text(woche, style: teilMarke),
              ),
            _tagZeile(i, offen),
          ],
          const TeilAbschnitt('Wer hat es entdeckt?', klartraumGeschichte,
              quellen: klartraumQuellen),
          const WissenTitel('Das heißt für dich'),
          const Text(
              'Klarträumen ist Übung, kein Talent. Manche schaffen es in der '
              'ersten Woche, andere brauchen Monate. Dein Traumbuch wächst auf '
              'jeden Fall.',
              style: geburtText),
          const WissenTitel('Das kannst du heute tun'),
          const Text(
              'Lies die Lektion von heute und leg etwas zum Schreiben ans Bett.',
              style: geburtText),
          const SizedBox(height: 14),
          const OffenHinweis(
              'Guter Schlaf geht vor. Nach einer Psychose oder wenn du Traum und '
              'Wirklichkeit öfter nicht trennen kannst, lass die Techniken bitte '
              'weg.'),
          const SizedBox(height: 10),
          const Text(klartraumSpeicherHinweis, style: geburtKlein),
        ],
      ),
    );
  }

  Widget _seite(List<Widget> children) => widget.eingebettet
      ? ListView(
          padding: EdgeInsets.fromLTRB(
              16, 12, 16, 32 + MediaQuery.paddingOf(context).bottom),
          children: children,
        )
      : WBSubPage(
          world: WBWorld.energie,
          title: 'Klartraum-Schule',
          children: children,
        );

  Widget _tagZeile(int tag, int offen) {
    final frei = tag <= offen;
    final fertig = tag <= _stand.fertig;
    return Semantics(
      button: frei,
      enabled: frei,
      child: InkWell(
        onTap: frei ? () => _geh(KlartraumTagScreen(tag)) : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(children: [
            Icon(
              fertig
                  ? Icons.check_rounded
                  : frei
                      ? Icons.play_arrow_rounded
                      : Icons.lock_outline,
              size: 20,
              color: frei ? geburtAkzent : Colors.white38,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text('$tag. ${klartraumTage[tag - 1].titel}',
                  style: TextStyle(
                      color: frei ? Colors.white : Colors.white60,
                      fontSize: 16)),
            ),
          ]),
        ),
      ),
    );
  }
}
