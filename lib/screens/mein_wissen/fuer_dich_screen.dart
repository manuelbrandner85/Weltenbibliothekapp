// "Für dich" (point 45, Selbstlernende Bibliothek): suggestions from all
// four worlds, each with the reason in plain words. "Passt" and "Nicht für
// mich" teach the library on this phone; "Was die Bibliothek über dich
// weiß" shows every theme it counts and lets the person forget each one.
// Computed on the phone, nothing is sent anywhere.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/mein_wissen/lese_spur.dart';
import '../../services/mein_wissen/mein_wissen.dart';
import '../../services/mein_wissen/wissens_profil.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/wb/wb_world_home.dart';
import 'mw_teile.dart';

class FuerDichScreen extends StatefulWidget {
  const FuerDichScreen({super.key, this.empfehlungen, this.profil});

  /// Shown right away instead of computing (tests and pictures).
  final List<Empfehlung>? empfehlungen;
  final WissensProfil? profil;

  @override
  State<FuerDichScreen> createState() => _FuerDichScreenState();
}

class _FuerDichScreenState extends State<FuerDichScreen> {
  List<Empfehlung>? _liste;
  WissensProfil? _profil;
  final Set<String> _beantwortet = {};
  bool _zeigeProfil = false;
  String? _fehler;

  @override
  void initState() {
    super.initState();
    _liste = widget.empfehlungen;
    _profil = widget.profil;
    if (_liste == null)
      WidgetsBinding.instance.addPostFrameCallback((_) => _laden());
  }

  Future<void> _laden() async {
    try {
      final p = await MeinWissen.profil();
      final l = p.leer ? const <Empfehlung>[] : await MeinWissen.empfehlungen();
      if (mounted) {
        setState(() {
          _profil = p;
          _liste = l;
          _fehler = null;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _liste ??= const [];
          _fehler = 'Die Vorschläge ließen sich gerade nicht berechnen.';
        });
      }
    }
  }

  Future<void> _rueckmeldung(Empfehlung e, bool passt) async {
    await Vorlieben.rueckmeldung(e.kandidat.schluessel, e.themen, passt);
    setState(() => _beantwortet.add(e.kandidat.schluessel));
    if (mounted) {
      mwMeldung(
          context,
          passt
              ? 'Danke. Mehr davon kommt.'
              : 'Verstanden. Das kommt nicht wieder, Ähnliches seltener.');
    }
  }

  Future<void> _vergiss(ThemaGewicht t) async {
    await Vorlieben.vergiss(t.norm);
    await LeseSpur.vergissWort(t.norm);
    await _laden();
  }

  @override
  Widget build(BuildContext context) {
    final liste = _liste;
    final profil = _profil;
    return WBSubPage(
      world: WBWorld.neutral,
      title: 'Für dich',
      onRefresh: _laden,
      children: [
        const Text(
          'Vorschläge aus allen vier Welten, passend zu dem, was du liest. '
          'Bei jedem steht, warum. Je öfter du „Passt“ oder „Nicht für mich“ '
          'tippst, desto besser wird es.',
          style: mwGrau,
        ),
        if (_fehler != null)
          MwHinweis(_fehler!, icon: Icons.error_outline_rounded),
        const SizedBox(height: 12),
        if (liste == null)
          const LinearProgressIndicator()
        else if (liste.isEmpty)
          const MwKarte(
            child: Text(
              'Noch kein Vorschlag: Lies ein paar Lektionen, Akten oder Bücher, '
              'oder merke dir etwas. Danach weiß die Bibliothek, was dich interessiert.',
              style: mwText,
            ),
          )
        else
          for (final e in liste)
            if (!_beantwortet.contains(e.kandidat.schluessel)) _karte(e),
        if (profil != null && !profil.leer) ...[
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => setState(() => _zeigeProfil = !_zeigeProfil),
            icon: const Icon(Icons.insights_rounded, color: mwGold),
            label: Text(
                _zeigeProfil
                    ? 'Ausblenden, was die Bibliothek über dich weiß'
                    : 'Was die Bibliothek über dich weiß',
                style: const TextStyle(color: mwGold)),
          ),
          if (_zeigeProfil) ..._profilTeil(profil),
        ],
      ],
    );
  }

  List<Widget> _profilTeil(WissensProfil p) => [
        const MwHinweis(
            'Diese Themen zählt die Bibliothek auf deinem Handy. Tippe auf das '
            'Kreuz, damit sie ein Thema vergisst.'),
        for (final t in p.themen.take(30))
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.anzeige, style: mwText),
                      PlainText('zuletzt aus „${t.herkunft}“',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 13)),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: '„${t.anzeige}“ vergessen',
                onPressed: () => _vergiss(t),
                icon: const Icon(Icons.close_rounded,
                    color: Colors.white54, size: 20),
              ),
            ],
          ),
      ];

  Widget _karte(Empfehlung e) {
    final k = e.kandidat;
    return MwKarte(
      rand: weltFarbe(k.welt).withValues(alpha: 0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              MwWelt(k.welt),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: () => MeinWissen.oeffne(context, k.quelle, k.id),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PlainText(k.titel,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600)),
                if (k.untertitel.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  PlainText(k.untertitel,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: mwGrau),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.lightbulb_outline_rounded,
                  color: mwGold, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(e.gruende.join(' '),
                    style: const TextStyle(
                        color: Color(0xFFE6DCC3), fontSize: 14, height: 1.4)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              TextButton.icon(
                onPressed: () => MeinWissen.oeffne(context, k.quelle, k.id),
                icon: const Icon(Icons.menu_book_rounded, size: 18),
                label: const Text('Öffnen'),
              ),
              TextButton.icon(
                onPressed: () => _rueckmeldung(e, true),
                icon: const Icon(Icons.thumb_up_alt_outlined, size: 18),
                label: const Text('Passt'),
              ),
              TextButton.icon(
                onPressed: () => _rueckmeldung(e, false),
                icon: const Icon(Icons.block_rounded, size: 18),
                label: const Text('Nicht für mich'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
