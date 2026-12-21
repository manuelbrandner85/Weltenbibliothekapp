// Lighting a light: for whom, a few words, a rough place. Also the list of
// places.

import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/lichtkreis_orte.dart';
import '../../../services/energie/lichtkreis.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';

/// Returns true when a light was lit.
class LichtkreisNeuScreen extends StatefulWidget {
  const LichtkreisNeuScreen(this.kreis, {super.key});
  final Lichtkreis kreis;

  @override
  State<LichtkreisNeuScreen> createState() => _LichtkreisNeuScreenState();
}

class _LichtkreisNeuScreenState extends State<LichtkreisNeuScreen> {
  static const _merke = 'lichtkreis_ort_v1';

  final _fuer = TextEditingController();
  final _gruss = TextEditingController();
  LichtOrt? _ort;
  bool _mitName = false;
  bool _sendet = false;

  @override
  void initState() {
    super.initState();
    unawaited(_letzterOrt());
  }

  Future<void> _letzterOrt() async {
    final p = await SharedPreferences.getInstance();
    final o = lichtOrt(p.getString(_merke) ?? '');
    if (o != null && _ort == null && mounted) setState(() => _ort = o);
  }

  @override
  void dispose() {
    _fuer.dispose();
    _gruss.dispose();
    super.dispose();
  }

  void _sag(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _waehleOrt() async {
    final o = await Navigator.push<LichtOrt>(
        context,
        MaterialPageRoute<LichtOrt>(
            builder: (_) => const LichtkreisOrtScreen()));
    if (o != null && mounted) setState(() => _ort = o);
  }

  Future<void> _zuende() async {
    final ort = _ort;
    if (_fuer.text.trim().length < 2) {
      _sag('Schreib bitte, für wen oder wofür das Licht ist.');
      return;
    }
    if (ort == null) {
      _sag('Wähl bitte ein Land oder eine Region.');
      return;
    }
    if (_sendet) return;
    setState(() => _sendet = true);
    try {
      await widget.kreis
          .zuende(_fuer.text, _gruss.text, ort.code, mitName: _mitName);
    } on LichtkreisFehler catch (e) {
      if (!mounted) return;
      setState(() => _sendet = false);
      _sag(e.text);
      return;
    }
    final p = await SharedPreferences.getInstance();
    await p.setString(_merke, ort.code);
    if (mounted) Navigator.pop(context, true);
  }

  InputDecoration _feld(String hinweis) => InputDecoration(
        hintText: hinweis,
        hintStyle: const TextStyle(color: Colors.white54),
        filled: true,
        fillColor: const Color(0xFF15161A),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      );

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: WBSubPage(
          world: WBWorld.energie,
          title: 'Ein Licht anzünden',
          children: [
            const Text('Für wen oder wofür?', style: geburtText),
            const SizedBox(height: 8),
            TextField(
              controller: _fuer,
              maxLength: 40,
              style: geburtText,
              textCapitalization: TextCapitalization.sentences,
              decoration: _feld('Zum Beispiel: Oma'),
            ),
            const Text(
                'Nur ein Vorname oder ein Anlass. Bitte keine Nachnamen, '
                'Adressen oder Krankheiten anderer Menschen.',
                style: geburtKlein),
            const SizedBox(height: 18),
            const Text('Möchtest du etwas dazu sagen?', style: geburtText),
            const SizedBox(height: 8),
            TextField(
              controller: _gruss,
              maxLength: 280,
              minLines: 2,
              maxLines: 6,
              style: geburtText,
              textCapitalization: TextCapitalization.sentences,
              decoration: _feld('Muss nicht sein'),
            ),
            const SizedBox(height: 10),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.place, color: geburtAkzent),
              title: Text(_ort?.ganz ?? 'Land oder Region wählen',
                  style: geburtText),
              subtitle: const Text(
                  'Mehr als das wird nicht gespeichert, auch nicht dein '
                  'Standort.',
                  style: geburtKlein),
              trailing: const Icon(Icons.chevron_right_rounded,
                  color: Colors.white54),
              onTap: _waehleOrt,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Meinen Profilnamen zeigen', style: geburtText),
              subtitle: const Text('Sonst steht nur „von jemandem“ dabei.',
                  style: geburtKlein),
              value: _mitName,
              onChanged: (v) => setState(() => _mitName = v),
            ),
            const SizedBox(height: 14),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: geburtAkzent,
                foregroundColor: const Color(0xFF16121C),
                minimumSize: const Size.fromHeight(50),
              ),
              onPressed: _sendet ? null : _zuende,
              child: Text(_sendet ? 'Einen Moment …' : 'Anzünden'),
            ),
            const SizedBox(height: 10),
            const Text(
                'Alle in der App können dein Licht sehen. Nach sieben Tagen '
                'geht es von selbst aus und wird gelöscht. Du kannst es '
                'jederzeit vorher löschen.',
                style: geburtKlein),
          ],
        ),
      );
}

class LichtkreisOrtScreen extends StatefulWidget {
  const LichtkreisOrtScreen({super.key});

  @override
  State<LichtkreisOrtScreen> createState() => _LichtkreisOrtScreenState();
}

class _LichtkreisOrtScreenState extends State<LichtkreisOrtScreen> {
  String _suche = '';

  @override
  Widget build(BuildContext context) {
    final s = _suche.trim().toLowerCase();
    final orte = [
      for (final o in lichtOrte)
        if (s.isEmpty || o.ganz.toLowerCase().contains(s)) o,
    ];
    return RestrictionGate(
      scope: 'spirit_tools',
      page: true,
      child: WBScaffold(
        world: WBWorld.energie,
        appBar: const WBGlassAppBar(
            world: WBWorld.energie, title: 'Land oder Region'),
        body: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: TextField(
                style: geburtText,
                onChanged: (t) => setState(() => _suche = t),
                decoration: InputDecoration(
                  hintText: 'Suchen',
                  hintStyle: const TextStyle(color: Colors.white54),
                  prefixIcon: const Icon(Icons.search, color: Colors.white54),
                  filled: true,
                  fillColor: const Color(0xFF15161A),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            Expanded(
              child: orte.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Nicht gefunden. Nimm ein Land in der Nähe.',
                          style: geburtText),
                    )
                  : ListView.builder(
                      itemCount: orte.length,
                      itemBuilder: (_, i) => ListTile(
                        contentPadding: EdgeInsets.only(
                            left: orte[i].region ? 32 : 16, right: 16),
                        title: Text(orte[i].name, style: geburtText),
                        onTap: () => Navigator.pop(context, orte[i]),
                      ),
                    ),
            ),
          ]),
        ),
      ),
    );
  }
}
