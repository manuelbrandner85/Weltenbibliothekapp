// Morning log of the lucid dreaming course. The dream itself goes into the
// dream journal of the app, only on this phone.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/klartraum_techniken.dart';
import '../../../services/dream_patterns.dart';
import '../../../services/energie/klartraum_kurs.dart';
import '../../../services/spirit_store.dart';
import '../../../utils/entwurf.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'fruehere_leben_teile_screen.dart';
import 'klartraum_hinweis.dart';

class KlartraumMorgenScreen extends StatefulWidget {
  const KlartraumMorgenScreen({super.key, this.jetzt});

  /// Fixed day for pictures and tests.
  final DateTime? jetzt;

  @override
  State<KlartraumMorgenScreen> createState() => _KlartraumMorgenScreenState();
}

class _KlartraumMorgenScreenState extends State<KlartraumMorgenScreen> {
  final _titel = TextEditingController();
  final _text = TextEditingController();

  /// Keeps an unsaved dream for the next visit.
  final _entwurf = EntwurfController('klartraum_morgen');
  late DateTime _tag = widget.jetzt ?? DateTime.now();
  bool? _erinnert;
  bool _klar = false;
  String _technik = klartraumOhneTechnik;
  String _stimmung = 'neutral';
  String? _traum;
  bool _speichert = false;

  SpiritStore get _buch => SpiritStore.of('dream_journal_v2');

  @override
  void initState() {
    super.initState();
    unawaited(_start());
  }

  Future<void> _start() async {
    await _ladeTag();
    try {
      if (_traum == null && await _entwurf.laden() && mounted) {
        setState(() {
          _erinnert ??= true;
          _text.text = _entwurf.text;
        });
      }
    } catch (e) {
      debugPrint('draft of the dream not loaded: $e');
    }
    if (mounted) _text.addListener(_merke);
  }

  void _merke() {
    if (_traum == null) _entwurf.text = _text.text;
  }

  @override
  void dispose() {
    _titel.dispose();
    _text.dispose();
    _entwurf.dispose();
    super.dispose();
  }

  /// Fills the page with what was written down for the chosen day.
  Future<void> _ladeTag() async {
    final tag = _tag;
    final key = klartraumTagKey(tag);
    try {
      final n =
          (await klartraumAblage.alle()).where((n) => n.tag == key).firstOrNull;
      final traum = n?.traum;
      final zeile = traum == null
          ? null
          : (await _buch.rows()).where((r) => r['id'] == traum).firstOrNull;
      if (!mounted || tag != _tag) return;
      setState(() {
        _erinnert = n?.erinnert;
        _klar = n?.klar ?? false;
        _technik = n?.technik ?? klartraumOhneTechnik;
        if (zeile != null) {
          _traum = traum;
          _titel.text = '${zeile['title'] ?? ''}';
          _text.text = '${zeile['description'] ?? ''}';
          final m = '${zeile['mood']}';
          _stimmung = dreamMoods.containsKey(m) ? m : 'neutral';
        }
      });
    } catch (e) {
      debugPrint('night not loaded: $e');
    }
  }

  void _waehleTag(DateTime tag) {
    if (klartraumTagKey(tag) == klartraumTagKey(_tag)) return;
    setState(() {
      _tag = tag;
      if (_traum != null) {
        _titel.clear();
        _text.clear();
        _traum = null;
      }
      _stimmung = 'neutral';
    });
    unawaited(_ladeTag());
  }

  Future<void> _speichere() async {
    final erinnert = _erinnert;
    if (erinnert == null) {
      sagKurz(context, 'Sag zuerst, ob du dich an einen Traum erinnerst.');
      return;
    }
    setState(() => _speichert = true);
    final key = klartraumTagKey(_tag);
    var ok = false;
    try {
      final text = _text.text.trim();
      final titel = _titel.text.trim();
      if (erinnert && (text.isNotEmpty || titel.isNotEmpty)) {
        final felder = {
          'title': titel.isEmpty ? null : titel,
          'description': text.isEmpty ? titel : text,
          'mood': _stimmung,
          'lucid': _klar,
        };
        final alt = _traum;
        if (alt == null) {
          final zeile = await _buch.insert({
            ...felder,
            'dream_date': key,
            'symbol_tags': <String>[],
            'recurring': false,
          }, onlyHere: true);
          // Kept, so that a second try does not write the dream twice.
          _traum = zeile['id'] as String;
        } else {
          await _buch.update(alt, felder);
        }
      }
      ok = await klartraumAblage.speichere(KlartraumNacht(
        tag: key,
        erinnert: erinnert,
        klar: erinnert && _klar,
        technik: _technik,
        traum: _traum,
      ));
      if (ok) await _entwurf.fertig();
    } catch (e) {
      debugPrint('night not saved: $e');
      ok = false;
    }
    if (!mounted) return;
    setState(() => _speichert = false);
    if (ok) {
      Navigator.pop(context);
    } else {
      sagKurz(context, nichtGespeichert);
    }
  }

  Widget _chip(String text, bool an, VoidCallback tun) => ChoiceChip(
        label: Text(text),
        selected: an,
        onSelected: (_) => tun(),
        showCheckmark: false,
        materialTapTargetSize: MaterialTapTargetSize.padded,
        labelStyle: TextStyle(
            color: an ? const Color(0xFF16121C) : Colors.white, fontSize: 15),
        selectedColor: geburtAkzent,
        backgroundColor: const Color(0xFF15161A),
        side: const BorderSide(color: Colors.white24),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      );

  @override
  Widget build(BuildContext context) {
    final heute = widget.jetzt ?? DateTime.now();
    final gestern = DateTime(heute.year, heute.month, heute.day - 1);
    final istHeute = klartraumTagKey(_tag) == klartraumTagKey(heute);
    return RestrictionGate(
      scope: 'spirit_tools',
      page: true,
      child: WBSubPage(
        world: WBWorld.energie,
        title: 'Dein Morgen',
        children: [
          Wrap(spacing: 10, runSpacing: 6, children: [
            _chip('Heute', istHeute, () => _waehleTag(heute)),
            _chip('Gestern', !istHeute, () => _waehleTag(gestern)),
          ]),
          const SizedBox(height: 6),
          Text('Aufgewacht am ${datumLang(_tag)}', style: geburtKlein),
          const WissenTitel('Erinnerst du dich an einen Traum?'),
          Wrap(spacing: 10, runSpacing: 6, children: [
            _chip('Ja', _erinnert ?? false,
                () => setState(() => _erinnert = true)),
            _chip('Nein', !(_erinnert ?? true),
                () => setState(() => _erinnert = false)),
          ]),
          if (!(_erinnert ?? true)) ...[
            const SizedBox(height: 10),
            const Text(
                'Das ist völlig in Ordnung. Auch eine leere Nacht gehört in die '
                'Statistik.',
                style: geburtKlein),
          ],
          if (_erinnert ?? false) ...[
            const WissenTitel('Wusstest du, dass du träumst?'),
            Wrap(spacing: 10, runSpacing: 6, children: [
              _chip('Ja, klar', _klar, () => setState(() => _klar = true)),
              _chip('Nein', !_klar, () => setState(() => _klar = false)),
            ]),
            const SizedBox(height: 18),
            TextField(
              controller: _titel,
              maxLength: 80,
              textCapitalization: TextCapitalization.sentences,
              style: geburtText,
              decoration: teilFeld('Überschrift', hint: 'Wie bei einem Film'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _text,
              minLines: 5,
              maxLines: 20,
              maxLength: 8000,
              textCapitalization: TextCapitalization.sentences,
              style: geburtText,
              decoration:
                  teilFeld('Der Traum', hint: 'Ich gehe durch ein Haus …'),
            ),
            const WissenTitel('Wie war die Stimmung?'),
            Wrap(spacing: 8, runSpacing: 6, children: [
              for (final m in dreamMoods.entries)
                _chip(m.value, _stimmung == m.key,
                    () => setState(() => _stimmung = m.key)),
            ]),
          ],
          const WissenTitel('Was hast du nachts geübt?'),
          Wrap(spacing: 8, runSpacing: 6, children: [
            _chip('Nichts', _technik == klartraumOhneTechnik,
                () => setState(() => _technik = klartraumOhneTechnik)),
            for (final t in klartraumTechniken)
              _chip(t.name, _technik == t.id,
                  () => setState(() => _technik = t.id)),
          ]),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              style: teilKnopf,
              onPressed: _speichert ? null : _speichere,
              child: const Text('Speichern'),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
              'Der Traum steht danach auch in deinem Traumtagebuch. '
              '$klartraumSpeicherHinweis',
              style: geburtKlein),
        ],
      ),
    );
  }
}
