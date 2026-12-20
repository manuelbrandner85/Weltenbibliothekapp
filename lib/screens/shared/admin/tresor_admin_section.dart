// Admin: who may open the Tresor. Only the root admin sees this section; the
// database checks it again in every function (tresor_grant, tresor_revoke,
// tresor_access_list).

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../services/tresor_service.dart';

const _card = Color(0xFF15110F);

class TresorAdminSection extends StatefulWidget {
  const TresorAdminSection(
      {super.key,
      required this.accent,
      this.service,
      this.demo,
      this.demoTreffer});
  final Color accent;
  final TresorService? service;

  /// Fixed list for preview pictures; skips the database.
  final List<TresorFreigabe>? demo;
  final List<TresorTreffer>? demoTreffer;

  @override
  State<TresorAdminSection> createState() => _TresorAdminSectionState();
}

class _TresorAdminSectionState extends State<TresorAdminSection> {
  TresorService get _service => widget.service ?? TresorService.instance;
  final _name = TextEditingController();
  List<TresorFreigabe>? _liste;
  List<TresorTreffer> _treffer = const [];
  String? _fehler;
  String? _suchFehler;
  bool _sucht = false;
  String? _arbeitetAn;
  Timer? _warte;
  int _anfrage = 0;

  @override
  void initState() {
    super.initState();
    _treffer = widget.demoTreffer ?? const [];
    unawaited(_laden());
  }

  @override
  void dispose() {
    _warte?.cancel();
    _name.dispose();
    super.dispose();
  }

  Future<void> _laden() async {
    final demo = widget.demo;
    if (demo != null) {
      setState(() => _liste = demo);
      return;
    }
    try {
      final l = await _service.freigaben();
      if (mounted) {
        setState(() {
          _liste = l;
          _fehler = null;
        });
      }
    } on TresorFehler catch (e) {
      if (mounted) setState(() => _fehler = e.text);
    }
  }

  void _melde(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  void _tippt(String text) {
    _warte?.cancel();
    _warte =
        Timer(const Duration(milliseconds: 350), () => unawaited(_suche()));
  }

  Future<void> _suche() async {
    final text = _name.text.trim();
    final nr = ++_anfrage;
    if (text.length < 2) {
      setState(() {
        _treffer = const [];
        _suchFehler = null;
        _sucht = false;
      });
      return;
    }
    setState(() => _sucht = true);
    try {
      final t = await _service.suchen(text);
      if (!mounted || nr != _anfrage) return;
      setState(() {
        _treffer = t;
        _suchFehler = null;
      });
    } on TresorFehler catch (e) {
      if (mounted && nr == _anfrage) setState(() => _suchFehler = e.text);
    } finally {
      if (mounted && nr == _anfrage) setState(() => _sucht = false);
    }
  }

  Future<void> _freischalten(TresorTreffer t) async {
    setState(() => _arbeitetAn = t.userId);
    try {
      await _service.freischalten(t.userId);
      if (mounted) _melde('${t.titel} kann den Tresor jetzt öffnen.');
      await _laden();
      await _suche();
    } on TresorFehler catch (e) {
      if (mounted) _melde(e.text);
    } finally {
      if (mounted) setState(() => _arbeitetAn = null);
    }
  }

  Future<void> _sperren(TresorFreigabe f) async {
    final ja = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Tresor sperren?'),
        content: Text('${f.name} sieht den Tresor danach nicht mehr.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Abbrechen')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Sperren')),
        ],
      ),
    );
    if (ja != true) return;
    try {
      await _service.sperren(f.userId);
      if (mounted) _melde('${f.name} ist wieder gesperrt.');
      await _laden();
      await _suche();
    } on TresorFehler catch (e) {
      if (mounted) _melde(e.text);
    }
  }

  Widget _trefferZeile(TresorTreffer t) {
    final Widget rechts;
    if (t.istRoot) {
      rechts =
          const Text('Hauptadmin', style: TextStyle(color: Colors.white60));
    } else if (t.freigeschaltet) {
      rechts =
          const Text('Freigeschaltet', style: TextStyle(color: Colors.white60));
    } else {
      rechts = FilledButton(
        onPressed:
            _arbeitetAn == null ? () => unawaited(_freischalten(t)) : null,
        style: FilledButton.styleFrom(
            backgroundColor: widget.accent, minimumSize: const Size(48, 48)),
        child: Semantics(
            label: '${t.titel} freischalten',
            excludeSemantics: true,
            child: const Text('Freischalten')),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        const Icon(Icons.person_add_alt_1_rounded, color: Colors.white54),
        const SizedBox(width: 10),
        Expanded(
          child: Text(t.titel,
              style: const TextStyle(color: Colors.white, fontSize: 16)),
        ),
        rechts,
      ]),
    );
  }

  String _datum(DateTime? d) {
    if (d == null) return '';
    final l = d.toLocal();
    String z(int v) => v.toString().padLeft(2, '0');
    return 'seit ${z(l.day)}.${z(l.month)}.${l.year}';
  }

  @override
  Widget build(BuildContext context) {
    final liste = _liste;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Den Tresor sehen nur du und die Menschen, die du hier aus der Liste freischaltest. '
          'Alle anderen sehen weder die Kachel noch die Akten.',
          style: TextStyle(color: Colors.white70, fontSize: 15, height: 1.45),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: _card, borderRadius: BorderRadius.circular(14)),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            TextField(
              controller: _name,
              onChanged: _tippt,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => unawaited(_suche()),
              style: const TextStyle(color: Colors.white, fontSize: 16),
              decoration: const InputDecoration(
                labelText: 'Person suchen',
                hintText: 'Benutzername oder Anzeigename',
              ),
            ),
            const SizedBox(height: 8),
            if (_sucht)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_suchFehler != null)
              Text(_suchFehler!, style: const TextStyle(color: Colors.white70))
            else if (_name.text.trim().length >= 2 && _treffer.isEmpty)
              const Text('Niemand gefunden.',
                  style: TextStyle(color: Colors.white70, fontSize: 15))
            else
              for (final t in _treffer) _trefferZeile(t),
          ]),
        ),
        const SizedBox(height: 20),
        Text('Freigeschaltet',
            style: TextStyle(
                color: widget.accent,
                fontSize: 17,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        if (_fehler != null)
          Text(_fehler!, style: const TextStyle(color: Colors.white70))
        else if (liste == null)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (liste.isEmpty)
          const Text('Noch niemand. Nur du siehst den Tresor.',
              style: TextStyle(color: Colors.white70, fontSize: 15))
        else
          for (final f in liste)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                  color: _card, borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                title: Text(f.name,
                    style: const TextStyle(color: Colors.white, fontSize: 16)),
                subtitle: Text(_datum(f.seit),
                    style: const TextStyle(color: Colors.white60)),
                trailing: IconButton(
                  tooltip: 'Tresor für ${f.name} sperren',
                  icon: const Icon(Icons.person_remove_rounded,
                      color: Colors.white70),
                  onPressed: () => unawaited(_sperren(f)),
                ),
              ),
            ),
      ],
    );
  }
}
