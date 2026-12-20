// Admin: map suggestions of users (approve or reject) and the video of a
// place (swap the built-in video for a better one). All changes go through
// the worker (/api/admin/karten), which checks the role and writes the log.

import 'package:weltenbibliothek/widgets/wb_skeleton.dart';
import 'package:flutter/material.dart';

import '../../../data/karten_modell.dart';
import '../../../services/admin_api_client.dart';
import '../../../services/karten_daten_service.dart';
import '../../../widgets/karten/karten_tab.dart' show KartenKategorie;
import '../../../widgets/karten/karten_welten.dart';

const _bg = Color(0xFF0A0907);
const _card = Color(0xFF15110F);

const _welten = {
  'materie': 'Materie',
  'energie': 'Energie',
  'vorhang': 'Vorhang',
  'ursprung': 'Ursprung',
};

const _statusNamen = {
  'offen': 'Offen',
  'freigegeben': 'Freigegeben',
  'abgelehnt': 'Abgelehnt',
};

class KartenAdminSection extends StatefulWidget {
  const KartenAdminSection(
      {super.key, required this.accent, this.demo, this.demoVideos});
  final Color accent;

  /// Sample suggestions for preview pictures; skips the worker.
  final List<KartenVorschlag>? demo;
  final List<KartenVideoWahl>? demoVideos;

  @override
  State<KartenAdminSection> createState() => _KartenAdminSectionState();
}

class _KartenAdminSectionState extends State<KartenAdminSection> {
  final _api = AdminApiClient.instance;
  int _reiter = 0;
  String _status = 'offen';
  String _welt = 'materie';
  bool _laedt = false;
  String? _fehler;
  List<KartenVorschlag> _vorschlaege = const [];
  List<KartenVideoWahl> _videos = const [];

  final _ortSuche = TextEditingController();
  final _link = TextEditingController();
  KartenOrt? _ort;

  @override
  void initState() {
    super.initState();
    _laden();
  }

  @override
  void dispose() {
    _ortSuche.dispose();
    _link.dispose();
    super.dispose();
  }

  String _text(Object e) =>
      e is AdminApiException ? e.userMessage : 'Keine Verbindung zum Server.';

  Future<void> _laden() async {
    final demo = widget.demo;
    if (demo != null) {
      setState(() {
        _vorschlaege = [
          for (final v in demo)
            if (v.status == _status) v,
        ];
        _videos = widget.demoVideos ?? const [];
      });
      return;
    }
    setState(() {
      _laedt = true;
      _fehler = null;
    });
    try {
      if (_reiter == 0) {
        final j =
            await _api.getJson('/api/admin/karten/vorschlaege?status=$_status');
        _vorschlaege = [
          for (final r in (j['vorschlaege'] as List? ?? const []))
            KartenVorschlag.ausJson(Map<String, dynamic>.from(r as Map)),
        ];
      } else {
        final j = await _api.getJson('/api/admin/karten/videos?world=$_welt');
        _videos = [
          for (final r in (j['videos'] as List? ?? const []))
            KartenVideoWahl(
              '${r['ort']}',
              '${r['video_id']}',
              KartenVideo('${r['titel']}', '${r['kanal']}'),
            ),
        ];
      }
    } catch (e) {
      _fehler = _text(e);
    }
    if (mounted) setState(() => _laedt = false);
  }

  Future<void> _entscheiden(KartenVorschlag v, bool ja) async {
    String grund = '';
    if (!ja) {
      final c = TextEditingController();
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Vorschlag ablehnen'),
          content: TextField(
            controller: c,
            maxLength: 500,
            decoration: const InputDecoration(
                labelText:
                    'Grund (sieht die Person, die ihn vorgeschlagen hat)'),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Abbrechen')),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Ablehnen')),
          ],
        ),
      );
      grund = c.text;
      c.dispose();
      if (ok != true) return;
    }
    if (widget.demo != null) return;
    try {
      await _api.postJson(
        '/api/admin/karten/vorschlaege/${v.id}/${ja ? 'freigeben' : 'ablehnen'}',
        body: ja ? null : {'grund': grund},
      );
      _meldung(ja
          ? '„${v.name}“ steht jetzt auf der Karte.'
          : '„${v.name}“ wurde abgelehnt.');
      await _laden();
    } catch (e) {
      _meldung(_text(e));
    }
  }

  Future<void> _videoSetzen() async {
    final o = _ort;
    final id = kartenVideoId(_link.text);
    if (o == null) return _meldung('Bitte zuerst einen Ort wählen.');
    if (id == null) {
      return _meldung('Das ist kein YouTube-Link. Beispiel: '
          'https://www.youtube.com/watch?v=…');
    }
    if (widget.demo != null) return;
    try {
      await _api.putJson('/api/admin/karten/videos',
          body: {'world': _welt, 'ort': o.name, 'videoId': id});
      _link.clear();
      _meldung('Das Video von „${o.name}“ ist getauscht.');
      await _laden();
    } catch (e) {
      _meldung(_text(e));
    }
  }

  Future<void> _videoWeg(KartenVideoWahl v) async {
    if (widget.demo != null) return;
    try {
      await _api.deleteJson('/api/admin/karten/videos?world=$_welt'
          '&ort=${Uri.encodeQueryComponent(v.ort)}');
      _meldung('„${v.ort}“ zeigt wieder das mitgelieferte Video.');
      await _laden();
    } catch (e) {
      _meldung(_text(e));
    }
  }

  void _meldung(String t) => ScaffoldMessenger.maybeOf(context)
      ?.showSnackBar(SnackBar(content: Text(t)));

  @override
  Widget build(BuildContext context) {
    final a = widget.accent;
    return ColoredBox(
      color: _bg,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          const Text('Karten',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text(
              'Vorschläge der Nutzer prüfen und das Video eines Ortes tauschen.',
              style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 12),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: Text('Vorschläge')),
              ButtonSegment(value: 1, label: Text('Videos')),
            ],
            selected: {_reiter},
            onSelectionChanged: (s) {
              setState(() => _reiter = s.first);
              _laden();
            },
          ),
          const SizedBox(height: 12),
          if (_reiter == 0) ..._vorschlagTeil(a) else ..._videoTeil(a),
        ],
      ),
    );
  }

  List<Widget> _vorschlagTeil(Color a) => [
        Wrap(spacing: 8, children: [
          for (final s in _statusNamen.entries)
            ChoiceChip(
              label: Text(s.value),
              selected: _status == s.key,
              onSelected: (_) {
                setState(() => _status = s.key);
                _laden();
              },
            ),
        ]),
        const SizedBox(height: 8),
        if (_laedt) WBListLoading(rows: 3),
        if (_fehler != null)
          Text(_fehler!, style: const TextStyle(color: Color(0xFFFF8A80))),
        if (!_laedt && _fehler == null && _vorschlaege.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('Hier gibt es gerade keine Vorschläge.',
                style: TextStyle(color: Colors.white60)),
          ),
        for (final v in _vorschlaege) _vorschlagKarte(v, a),
      ];

  Widget _vorschlagKarte(KartenVorschlag v, Color a) => Card(
        color: _card,
        margin: const EdgeInsets.only(top: 10),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(v.name,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            Text(
                '${_welten[v.welt] ?? v.welt} · ${_kategorieName(v)} · '
                '${v.lat.toStringAsFixed(4)}°, ${v.lng.toStringAsFixed(4)}°',
                style: TextStyle(color: a, fontSize: 13)),
            const SizedBox(height: 8),
            Text(v.beschreibung,
                style: const TextStyle(color: Colors.white70, height: 1.4)),
            const SizedBox(height: 6),
            SelectableText('Quelle: ${v.quelle}',
                style: const TextStyle(color: Colors.white54, fontSize: 13)),
            if ((v.grund ?? '').isNotEmpty)
              Text('Grund: ${v.grund}',
                  style: const TextStyle(color: Colors.white54, fontSize: 13)),
            if (v.status == 'offen')
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _entscheiden(v, false),
                      child: const Text('Ablehnen'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: a, foregroundColor: Colors.black),
                      onPressed: () => _entscheiden(v, true),
                      child: const Text('Freigeben'),
                    ),
                  ),
                ]),
              ),
          ]),
        ),
      );

  List<Widget> _videoTeil(Color a) {
    final suche = _ortSuche.text.trim().toLowerCase();
    final treffer = suche.length < 2
        ? const <KartenOrt>[]
        : kartenOrteDerWelt(_welt)
            .where((o) => o.name.toLowerCase().contains(suche))
            .take(8)
            .toList();
    return [
      Wrap(spacing: 8, children: [
        for (final w in _welten.entries)
          ChoiceChip(
            label: Text(w.value),
            selected: _welt == w.key,
            onSelected: (_) {
              setState(() {
                _welt = w.key;
                _ort = null;
              });
              _laden();
            },
          ),
      ]),
      const SizedBox(height: 8),
      TextField(
        controller: _ortSuche,
        onChanged: (_) => setState(() {}),
        style: const TextStyle(color: Colors.white),
        decoration: const InputDecoration(
            labelText: 'Ort suchen', prefixIcon: Icon(Icons.search)),
      ),
      for (final o in treffer)
        ListTile(
          dense: true,
          title: Text(o.name, style: const TextStyle(color: Colors.white)),
          subtitle: Text(
              o.videos.isEmpty
                  ? 'noch kein Video'
                  : '${o.videos.length} mitgelieferte Videos',
              style: const TextStyle(color: Colors.white54)),
          trailing: _ort == o ? Icon(Icons.check, color: a) : null,
          onTap: () => setState(() => _ort = o),
        ),
      if (_ort != null) ...[
        const SizedBox(height: 8),
        Text('Gewählt: ${_ort!.name}',
            style: TextStyle(color: a, fontWeight: FontWeight.w600)),
        TextField(
          controller: _link,
          keyboardType: TextInputType.url,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
              labelText: 'Neues Video (YouTube-Link)',
              hintText: 'https://www.youtube.com/watch?v=…'),
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          style: FilledButton.styleFrom(
              backgroundColor: a,
              foregroundColor: Colors.black,
              minimumSize: const Size.fromHeight(48)),
          onPressed: _videoSetzen,
          icon: const Icon(Icons.swap_horiz),
          label: const Text('Video tauschen'),
        ),
        const Text(
            'Der Server prüft, ob es das Video gibt und ob es eingebettet '
            'werden darf.',
            style: TextStyle(color: Colors.white54, fontSize: 13)),
      ],
      const SizedBox(height: 16),
      Text('Getauschte Videos in ${_welten[_welt]}',
          style: const TextStyle(
              color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
      if (_laedt) WBListLoading(rows: 3),
      if (_fehler != null)
        Text(_fehler!, style: const TextStyle(color: Color(0xFFFF8A80))),
      if (!_laedt && _videos.isEmpty)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Text('Alle Orte zeigen ihre mitgelieferten Videos.',
              style: TextStyle(color: Colors.white60)),
        ),
      for (final v in _videos)
        ListTile(
          leading: Icon(Icons.video_library, color: a),
          title: Text(v.ort, style: const TextStyle(color: Colors.white)),
          subtitle: Text('${v.video.titel} · ${v.video.kanal}',
              style: const TextStyle(color: Colors.white54)),
          trailing: IconButton(
            tooltip: 'Zurück zum mitgelieferten Video',
            icon: const Icon(Icons.close, color: Colors.white54),
            onPressed: () => _videoWeg(v),
          ),
        ),
    ];
  }
}

/// Readable category name for Materie and Energie; other maps keep the id.
String _kategorieName(KartenVorschlag v) {
  if (v.kategorie.isEmpty) return 'ohne Kategorie';
  final liste = v.welt == 'materie'
      ? materieKategorien
      : v.welt == 'energie'
          ? energieKategorien
          : const <KartenKategorie>[];
  for (final k in liste) {
    if (k.id == v.kategorie) return k.label;
  }
  return v.kategorie;
}
