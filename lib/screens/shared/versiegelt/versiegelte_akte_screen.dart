// "Die versiegelte Akte": the file of the week with its puzzle, and all
// earlier files.

import 'package:flutter/services.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/versiegelt/versiegelte_akte.dart';
import '../../../services/versiegelte_akte_service.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../akten/akten_screen.dart';
import 'versiegelte_akte_inhalt_screen.dart';
import 'wachssiegel.dart';

const _gold = Color(0xFFEBBE3A);
const _text = TextStyle(color: Colors.white, fontSize: 16, height: 1.5);
const _sub = TextStyle(color: Color(0xFFB9B6BE), fontSize: 14, height: 1.4);

/// The door on the start pages of the four worlds.
WBTodayLink versiegelteAkteTuer(BuildContext context, WBWorld world) =>
    WBTodayLink(
      icon: Icons.lock_outline,
      label: 'Die versiegelte Akte',
      sub: 'Jede Woche ein echter Fall hinter einem Rätsel',
      onTap: () => Navigator.push<void>(
        context,
        MaterialPageRoute(builder: (_) => VersiegelteAkteScreen(world: world)),
      ),
    );

class VersiegelteAkteScreen extends StatefulWidget {
  const VersiegelteAkteScreen({super.key, required this.world, this.jetzt});

  final WBWorld world;

  /// For tests.
  final DateTime? jetzt;

  @override
  State<VersiegelteAkteScreen> createState() => _VersiegelteAkteScreenState();
}

class _VersiegelteAkteScreenState extends State<VersiegelteAkteScreen> {
  late final _woche = VersiegelteWoche(widget.jetzt ?? DateTime.now());
  final _eingabe = TextEditingController();
  Set<String>? _geloest;
  var _tipps = 0;
  var _falsch = false;
  var _geradeGeloest = false;

  @override
  void initState() {
    super.initState();
    VersiegelteAkteService.geloest().then((ids) {
      if (mounted) setState(() => _geloest = ids);
    });
  }

  @override
  void dispose() {
    _eingabe.dispose();
    super.dispose();
  }

  Future<void> _pruefen() async {
    final akte = _woche.akte;
    if (_eingabe.text.trim().isEmpty) return;
    if (!akte.passt(_eingabe.text)) {
      HapticFeedback.lightImpact();
      setState(() => _falsch = true);
      return;
    }
    FocusScope.of(context).unfocus();
    HapticFeedback.mediumImpact();
    final neu = await VersiegelteAkteService.loesen(akte);
    if (!mounted) return;
    setState(() {
      _geloest = {...?_geloest, akte.id};
      _geradeGeloest = neu;
      _falsch = false;
    });
  }

  void _oeffnen(VersiegelteAkte akte) => Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (_) =>
              VersiegelteAkteInhaltScreen(world: widget.world, akte: akte),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final geloest = _geloest;
    final akte = _woche.akte;
    // While the repeated file is sealed again it is not listed twice.
    final fruehere = _woche.fruehere.where((a) => a.id != akte.id).toList();
    return WBSubPage(
      world: widget.world,
      title: 'Die versiegelte Akte',
      children: [
        const Text(
            'Jede Woche liegt hier ein echter, wenig bekannter Fall. Löse das '
            'Rätsel, dann öffnet sich die Akte mit den Originalen.',
            style: _text),
        const SizedBox(height: 18),
        if (geloest == null)
          const WissenLaden('Die Akte wird geholt')
        else ...[
          _deckel(akte, offen: geloest.contains(akte.id)),
          if (!geloest.contains(akte.id)) ..._raetsel(akte),
          if (fruehere.isNotEmpty) ...[
            const SizedBox(height: 30),
            const WissenTitel('Frühere Akten'),
            const Text('Ihre Woche ist vorbei. Sie stehen jetzt allen offen.',
                style: _sub),
            const SizedBox(height: 6),
            for (final a in fruehere)
              _Zeile(
                akte: a,
                geloest: geloest.contains(a.id),
                onTap: () => _oeffnen(a),
              ),
          ],
        ],
      ],
    );
  }

  Widget _deckel(VersiegelteAkte akte, {required bool offen}) => WBPanel(
        world: widget.world,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Akte ${akte.zeichen}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(
                      'Kalenderwoche ${_woche.kw}, bis Sonntag, '
                      '${tagUndMonat(_woche.letzterTag)}',
                      style: _sub),
                ],
              ),
            ),
            const SizedBox(width: 12),
            WachsSiegel(gebrochen: offen),
          ]),
          const SizedBox(height: 14),
          if (offen) ...[
            Semantics(
              liveRegion: true,
              child: Text(
                  _geradeGeloest
                      ? 'Richtig! Das Siegel ist gebrochen. Du bekommst '
                          '${VersiegelteAkteService.punkte} Punkte.'
                      : 'Du hast diese Akte schon geöffnet.',
                  style: _text),
            ),
            const SizedBox(height: 8),
            Text(akte.titel,
                style: const TextStyle(
                    color: _gold, fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 14),
            _Knopf('Akte lesen', () => _oeffnen(akte)),
          ] else ...[
            Text(akte.andeutung, style: _text),
            const SizedBox(height: 10),
            Text(
                _woche.schonEinmalOffen
                    ? 'Diese Akte war schon einmal an der Reihe. Du kannst das '
                        'Rätsel noch lösen oder sie gleich lesen.'
                    : 'Am Montag, ${tagUndMonat(_woche.letzterTag.add(const Duration(days: 1)))}, '
                        'öffnet sie sich für alle, auch ohne Lösung.',
                style: _sub),
            if (_woche.schonEinmalOffen)
              TextButton(
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  padding: EdgeInsets.zero,
                  foregroundColor: _gold,
                ),
                onPressed: () => _oeffnen(akte),
                child: const Text('Ohne Rätsel lesen'),
              ),
          ],
        ]),
      );

  List<Widget> _raetsel(VersiegelteAkte akte) => [
        const SizedBox(height: 24),
        const WissenTitel('Das Rätsel'),
        Text(akte.raetsel, style: _text),
        const SizedBox(height: 14),
        for (final b in akte.raetselBilder) AktenBildKarte(widget.world, b),
        TextField(
          controller: _eingabe,
          style: const TextStyle(color: Colors.white, fontSize: 18),
          textInputAction: TextInputAction.done,
          autocorrect: false,
          onSubmitted: (_) => _pruefen(),
          onChanged: (_) {
            if (_falsch) setState(() => _falsch = false);
          },
          decoration: InputDecoration(
            labelText: 'Deine Lösung',
            labelStyle: _sub,
            errorText: _falsch
                ? 'Das passt noch nicht. Schau noch einmal genau hin.'
                : null,
            errorMaxLines: 3,
            filled: true,
            fillColor: const Color(0xFF15161A),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.white24),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _gold, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.redAccent),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _Knopf('Siegel brechen', _pruefen),
        const SizedBox(height: 8),
        for (var i = 0; i < _tipps; i++)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Semantics(
              liveRegion: true,
              child: Text('Tipp ${i + 1}: ${akte.tipps[i]}', style: _text),
            ),
          ),
        if (_tipps < akte.tipps.length)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.only(right: 12),
                foregroundColor: _gold,
              ),
              onPressed: () => setState(() => _tipps++),
              icon: const Icon(Icons.lightbulb_outline, size: 19),
              label: Text(_tipps == 0 ? 'Einen Tipp zeigen' : 'Noch ein Tipp'),
            ),
          ),
      ];
}

class _Knopf extends StatelessWidget {
  const _Knopf(this.text, this.onTap);
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: _gold,
          foregroundColor: Colors.black,
          minimumSize: const Size.fromHeight(50),
        ),
        onPressed: onTap,
        child: Text(text, style: const TextStyle(fontSize: 16)),
      );
}

class _Zeile extends StatelessWidget {
  const _Zeile(
      {required this.akte, required this.geloest, required this.onTap});
  final VersiegelteAkte akte;
  final bool geloest;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0x1FFFFFFF))),
            ),
            child: Row(children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(akte.titel, style: _text),
                    const SizedBox(height: 2),
                    Text(
                        'Akte ${akte.zeichen}'
                        '${geloest ? ', von dir gelöst' : ''}',
                        style: _sub),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded, color: Colors.white38),
            ]),
          ),
        ),
      );
}
