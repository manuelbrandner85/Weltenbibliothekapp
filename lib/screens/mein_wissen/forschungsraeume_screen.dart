// "Forschungsräume" (point 41): workspaces for one topic. Private until the
// owner invites someone by user name; invited people see only the name of
// the room and who invites, and decide themselves. Inside: notes, links and
// sources, each with its author; everyone deletes their own, the owner can
// remove people and delete the room.

import 'package:weltenbibliothek/widgets/loeschen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/mein_wissen/forschungsraum.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/wb/wb_world_home.dart';
import 'mw_teile.dart';

class ForschungsraeumeScreen extends StatefulWidget {
  const ForschungsraeumeScreen({super.key, this.speicher, this.start});

  final RaumSpeicher? speicher;

  /// Shown right away (tests and pictures).
  final List<Forschungsraum>? start;

  @override
  State<ForschungsraeumeScreen> createState() => _ForschungsraeumeScreenState();
}

class _ForschungsraeumeScreenState extends State<ForschungsraeumeScreen> {
  late final RaumSpeicher _s = widget.speicher ?? Forschungsraeume.instance;
  List<Forschungsraum>? _liste;
  String? _meldung;

  /// Null until known (not signed in or still loading).
  bool? _einladungen;
  int _gesperrt = 0;

  @override
  void initState() {
    super.initState();
    _liste = widget.start;
    if (_liste == null)
      WidgetsBinding.instance.addPostFrameCallback((_) => _laden());
  }

  Future<void> _laden() async {
    if (!mounted) return;
    if (!_s.angemeldet) {
      setState(() {
        _liste = const [];
        _meldung = 'Für Forschungsräume musst du angemeldet sein.';
      });
      return;
    }
    try {
      final l = await _s.meine();
      if (mounted) setState(() => _liste = l);
      final erlaubt = await _s.einladungenErlaubt();
      final gesperrt = await _s.gesperrte();
      if (mounted) {
        setState(() {
          _einladungen = erlaubt;
          _gesperrt = gesperrt;
        });
      }
    } on RaumFehler catch (e) {
      if (mounted) {
        setState(() {
          _liste ??= const [];
          _meldung = e.text;
        });
      }
    }
  }

  Future<void> _neu() async {
    final titel = TextEditingController();
    final thema = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1B1C21),
        title: const Text('Neuer Forschungsraum',
            style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titel,
              autofocus: true,
              maxLength: 80,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                  labelText: 'Name, zum Beispiel Die Templer'),
            ),
            TextField(
              controller: thema,
              maxLength: 300,
              maxLines: 3,
              minLines: 1,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                  labelText: 'Worum es geht (freiwillig)'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Abbrechen')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Anlegen')),
        ],
      ),
    );
    final t = titel.text;
    final th = thema.text;
    titel.dispose();
    thema.dispose();
    if (ok != true) return;
    final f = pruefeRaumTitel(t);
    if (f != null) {
      setState(() => _meldung = f);
      return;
    }
    try {
      await _s.neu(t, th);
      await _laden();
    } on RaumFehler catch (e) {
      if (mounted) setState(() => _meldung = e.text);
    }
  }

  Future<void> _antworten(Forschungsraum r, bool ja) async {
    try {
      await _s.antworten(r.id, ja);
      await _laden();
    } on RaumFehler catch (e) {
      if (mounted) setState(() => _meldung = e.text);
    }
  }

  Future<void> _einladungenAendern(bool erlaubt) async {
    final vorher = _einladungen;
    setState(() => _einladungen = erlaubt);
    try {
      await _s.setzeEinladungen(erlaubt);
    } on RaumFehler catch (e) {
      if (mounted) {
        setState(() {
          _einladungen = vorher;
          _meldung = e.text;
        });
      }
    }
  }

  Future<void> _sperren(Forschungsraum r) async {
    try {
      await _s.sperren(r.id);
      await _laden();
    } on RaumFehler catch (e) {
      if (mounted) setState(() => _meldung = e.text);
    }
  }

  Future<void> _sperrenAufheben() async {
    try {
      await _s.sperrenAufheben();
      await _laden();
    } on RaumFehler catch (e) {
      if (mounted) setState(() => _meldung = e.text);
    }
  }

  Future<void> _oeffne(Forschungsraum r) async {
    await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ForschungsraumScreen(raum: r, speicher: _s)));
    await _laden();
  }

  @override
  Widget build(BuildContext context) {
    final l = _liste;
    final einladungen = [
      for (final r in l ?? const <Forschungsraum>[])
        if (r.eingeladen) r
    ];
    final raeume = [
      for (final r in l ?? const <Forschungsraum>[])
        if (!r.eingeladen) r
    ];
    return WBSubPage(
      world: WBWorld.neutral,
      title: 'Forschungsräume',
      onRefresh: _laden,
      children: [
        const Text(
          'Ein Raum für ein Thema: Notizen, Links und Quellen sammeln, allein '
          'oder mit Menschen, die du einlädst. Niemand sonst sieht hinein.',
          style: mwGrau,
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child:
              MwKnopf('Neuer Raum', icon: Icons.add_rounded, onPressed: _neu),
        ),
        if (_meldung != null) MwHinweis(_meldung!),
        if (l == null)
          const Padding(
              padding: EdgeInsets.only(top: 20),
              child: LinearProgressIndicator())
        else ...[
          if (einladungen.isNotEmpty) ...[
            const MwTitel('Einladungen',
                unter:
                    'Du entscheidest. Erst wenn du annimmst, siehst du den Inhalt. '
                    'Lehnst du ab, kann dich diese Person 30 Tage lang nicht mehr einladen.'),
            for (final r in einladungen)
              MwKarte(
                rand: mwGold.withValues(alpha: 0.5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PlainText(r.titel,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600)),
                    Text('${r.von} lädt dich ein', style: mwGrau),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, children: [
                      TextButton.icon(
                          onPressed: () => _antworten(r, true),
                          icon: const Icon(Icons.check_rounded, size: 18),
                          label: const Text('Mitmachen')),
                      TextButton.icon(
                          onPressed: () => _antworten(r, false),
                          icon: const Icon(Icons.close_rounded, size: 18),
                          label: const Text('Ablehnen')),
                      TextButton.icon(
                          onPressed: () => _sperren(r),
                          icon: const Icon(Icons.block, size: 18),
                          label: Text('Von ${r.von} nicht mehr einladen')),
                    ]),
                  ],
                ),
              ),
          ],
          MwTitel('Meine Räume (${raeume.length})'),
          if (raeume.isEmpty)
            const MwHinweis(
                'Noch kein Raum. Lege einen an, zum Beispiel für ein Thema, das du gerade erforschst.')
          else
            for (final r in raeume)
              MwKarte(
                onTap: () => _oeffne(r),
                child: Row(
                  children: [
                    const Icon(Icons.folder_open_rounded, color: mwGold),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PlainText(r.titel,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600)),
                          Text(
                              [
                                r.meiner ? 'von dir' : 'von ${r.von}',
                                r.mitglieder == 1
                                    ? 'nur du'
                                    : '${r.mitglieder} Personen',
                                '${r.eintraege} Einträge',
                              ].join(' · '),
                              style: const TextStyle(
                                  color: Colors.white54, fontSize: 13)),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded,
                        color: Colors.white38),
                  ],
                ),
              ),
          if (_einladungen != null) ...[
            const MwTitel('Einladungen von anderen'),
            MwKarte(
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _einladungen!,
                onChanged: _einladungenAendern,
                title: const Text('Andere dürfen mich einladen',
                    style: TextStyle(color: Colors.white)),
                subtitle: const Text(
                    'Aus: niemand kann dich in einen Forschungsraum einladen, '
                    'und du bekommst dazu keine Mitteilung.',
                    style: mwGrau),
              ),
            ),
            if (_gesperrt > 0)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: _sperrenAufheben,
                  child: Text(_gesperrt == 1
                      ? '1 Person darf dich nicht einladen. Wieder erlauben'
                      : '$_gesperrt Personen dürfen dich nicht einladen. Wieder erlauben'),
                ),
              ),
          ],
        ],
      ],
    );
  }
}

class ForschungsraumScreen extends StatefulWidget {
  const ForschungsraumScreen({
    super.key,
    required this.raum,
    required this.speicher,
    this.start,
    this.personenStart,
  });

  final Forschungsraum raum;
  final RaumSpeicher speicher;
  final List<RaumEintrag>? start;
  final List<RaumPerson>? personenStart;

  @override
  State<ForschungsraumScreen> createState() => _ForschungsraumScreenState();
}

class _ForschungsraumScreenState extends State<ForschungsraumScreen> {
  RaumSpeicher get _s => widget.speicher;
  Forschungsraum get _r => widget.raum;
  List<RaumEintrag>? _eintraege;
  List<RaumPerson> _personen = const [];
  final _text = TextEditingController();
  final _link = TextEditingController();
  String _art = 'notiz';
  bool _busy = false;
  String? _meldung;

  @override
  void initState() {
    super.initState();
    _eintraege = widget.start;
    _personen = widget.personenStart ?? const [];
    if (_eintraege == null)
      WidgetsBinding.instance.addPostFrameCallback((_) => _laden());
  }

  @override
  void dispose() {
    _text.dispose();
    _link.dispose();
    super.dispose();
  }

  Future<void> _laden() async {
    try {
      final e = await _s.eintraege(_r.id);
      final p = await _s.personen(_r.id);
      if (mounted) {
        setState(() {
          _eintraege = e;
          _personen = p;
        });
      }
    } on RaumFehler catch (f) {
      if (mounted) {
        setState(() {
          _eintraege ??= const [];
          _meldung = f.text;
        });
      }
    }
  }

  Future<void> _legen() async {
    setState(() {
      _busy = true;
      _meldung = null;
    });
    try {
      final url = _art == 'link' ? _link.text.trim() : null;
      await _s.lege(_r.id, _art, _text.text, url: url);
      _text.clear();
      _link.clear();
      await _laden();
    } on RaumFehler catch (f) {
      if (mounted) setState(() => _meldung = f.text);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _einladen() async {
    final c = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1B1C21),
        title: const Text('Jemanden einladen',
            style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
                'Die Person bekommt eine Nachricht und entscheidet selbst. Höchstens 12 Personen.',
                style: mwGrau),
            TextField(
              controller: c,
              autofocus: true,
              style: const TextStyle(color: Colors.white),
              decoration:
                  const InputDecoration(labelText: 'Name wie im Profil'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Abbrechen')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, c.text),
              child: const Text('Einladen')),
        ],
      ),
    );
    c.dispose();
    if (name == null || name.trim().isEmpty) return;
    try {
      await _s.einladen(_r.id, name);
      await _laden();
      if (mounted)
        mwMeldung(context,
            'Eingeladen. Sobald ${name.trim()} annimmt, ist sie oder er dabei.');
    } on RaumFehler catch (f) {
      if (mounted) setState(() => _meldung = f.text);
    }
  }

  Future<void> _verlassenOderLoeschen() async {
    final loeschen = _r.meiner;
    final ok = await mwFrageLoeschen(
        context,
        loeschen
            ? 'Den Raum „${_r.titel}“ mit allen Einträgen für alle löschen? Das lässt sich nicht rückgängig machen.'
            : 'Den Raum „${_r.titel}“ verlassen? Deine Einträge bleiben, bis du sie löschst.',
        ja: loeschen ? 'Raum löschen' : 'Verlassen');
    if (!ok) return;
    try {
      if (loeschen) {
        await _s.loeschen(_r.id);
      } else {
        await _s.verlassen(_r.id);
      }
      if (mounted) Navigator.of(context).pop();
    } on RaumFehler catch (f) {
      if (mounted) setState(() => _meldung = f.text);
    }
  }

  Future<void> _weg(RaumEintrag e) async {
    if (!await fragLoeschen(context,
        titel: 'Eintrag löschen?',
        text: 'Der Eintrag verschwindet für alle im Raum.')) {
      return;
    }
    try {
      await _s.entferneEintrag(e.id);
      await _laden();
    } on RaumFehler catch (f) {
      if (mounted) setState(() => _meldung = f.text);
    }
  }

  Future<void> _personWeg(RaumPerson p) async {
    final ok = await mwFrageLoeschen(context, '${p.name} aus dem Raum nehmen?',
        ja: 'Herausnehmen');
    if (!ok) return;
    try {
      await _s.entferneMitglied(_r.id, p.id);
      await _laden();
    } on RaumFehler catch (f) {
      if (mounted) setState(() => _meldung = f.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = _eintraege;
    return WBSubPage(
      world: WBWorld.neutral,
      title: _r.titel,
      onRefresh: _laden,
      children: [
        if (_r.thema.isNotEmpty) Text(_r.thema, style: mwText),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final p in _personen)
              InputChip(
                label: Text(p.leitet
                    ? '${p.name} (leitet)'
                    : p.eingeladen
                        ? '${p.name} (eingeladen)'
                        : p.name),
                backgroundColor: mwKarte,
                labelStyle: const TextStyle(color: Colors.white),
                onDeleted: _r.meiner && !p.leitet ? () => _personWeg(p) : null,
                deleteButtonTooltipMessage: 'Aus dem Raum nehmen',
              ),
            if (_r.meiner)
              TextButton.icon(
                  onPressed: _einladen,
                  icon: const Icon(Icons.person_add_rounded, size: 18),
                  label: const Text('Einladen')),
          ],
        ),
        const MwTitel('Etwas hineinlegen'),
        Wrap(
          spacing: 8,
          children: [
            for (final (k, n) in const [
              ('notiz', 'Notiz'),
              ('link', 'Link'),
              ('quelle', 'Quelle')
            ])
              ChoiceChip(
                label: Text(n),
                selected: _art == k,
                onSelected: (_) => setState(() => _art = k),
              ),
          ],
        ),
        TextField(
          controller: _text,
          minLines: 2,
          maxLines: 6,
          maxLength: 4000,
          style: const TextStyle(color: Colors.white, fontSize: 16),
          decoration: InputDecoration(
            labelText: switch (_art) {
              'link' => 'Wozu der Link (freiwillig)',
              'quelle' => 'Zitat oder Quelle, mit Fundort',
              _ => 'Deine Notiz',
            },
            labelStyle: const TextStyle(color: Colors.white70),
          ),
        ),
        if (_art == 'link')
          TextField(
            controller: _link,
            keyboardType: TextInputType.url,
            style: const TextStyle(color: Colors.white, fontSize: 16),
            decoration: const InputDecoration(
              labelText: 'Adresse, mit https://',
              labelStyle: TextStyle(color: Colors.white70),
            ),
          ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: MwKnopf('Hineinlegen',
              icon: Icons.add_rounded, busy: _busy, onPressed: _legen),
        ),
        if (_meldung != null)
          MwHinweis(_meldung!, icon: Icons.error_outline_rounded),
        MwTitel('Im Raum (${e?.length ?? 0})'),
        if (e == null)
          const LinearProgressIndicator()
        else if (e.isEmpty)
          const MwHinweis('Noch leer. Leg die erste Notiz hinein.')
        else
          for (final x in e) _eintrag(x),
        const SizedBox(height: 18),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _verlassenOderLoeschen,
            icon: Icon(
                _r.meiner ? Icons.delete_forever_rounded : Icons.close_rounded,
                size: 18),
            label: Text(_r.meiner ? 'Raum löschen' : 'Raum verlassen'),
          ),
        ),
      ],
    );
  }

  Widget _eintrag(RaumEintrag x) => MwKarte(
        onTap: x.url == null
            ? null
            : () => launchUrl(Uri.parse(x.url!),
                mode: LaunchMode.externalApplication),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  switch (x.art) {
                    'link' => Icons.link_rounded,
                    'quelle' => Icons.format_quote_rounded,
                    _ => Icons.sticky_note_2_outlined,
                  },
                  color: mwGold,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('${x.vonMir ? 'Du' : x.von} · ${mwDatum(x.zeit)}',
                      style:
                          const TextStyle(color: Colors.white54, fontSize: 13)),
                ),
                if (x.vonMir || _r.meiner)
                  IconButton(
                    tooltip: 'Löschen',
                    onPressed: () => _weg(x),
                    icon: const Icon(Icons.delete_outline_rounded,
                        color: Colors.white54, size: 20),
                  ),
              ],
            ),
            if (x.text.isNotEmpty) PlainText(x.text, style: mwText),
            if (x.url != null) ...[
              const SizedBox(height: 4),
              PlainText(x.url!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      const TextStyle(color: Color(0xFF8AB4F8), fontSize: 14)),
            ],
          ],
        ),
      );
}
