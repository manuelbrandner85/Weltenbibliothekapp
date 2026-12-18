part of '../world_admin_dashboard.dart';

// Update control centre (Weltenbibliothek 7.0, item 25): current release,
// staged rollout with pause/cap, anonymous update reports per version and
// the latest build/patch history. Data from GET /api/admin/updates.
class _UpdateCenterSection extends StatefulWidget {
  final Color accent, accentBright;

  /// Replaces the worker request (preview pictures only).
  final Future<Map<String, dynamic>> Function()? loader;
  const _UpdateCenterSection(
      {required this.accent, required this.accentBright, this.loader});
  @override
  State<_UpdateCenterSection> createState() => _UpdateCenterSectionState();
}

class _UpdateCenterSectionState extends State<_UpdateCenterSection> {
  Map<String, dynamic>? _data;
  String? _error;
  bool _loading = false;
  bool _saving = false;

  static const _outcomeLabels = {
    'installed': 'installiert',
    'download_failed': 'Download fehlgeschlagen',
    'verify_failed': 'Prüfung fehlgeschlagen',
    'install_failed': 'Installation fehlgeschlagen',
    'permission_missing': 'Erlaubnis fehlte',
    'manifest_invalid': 'Unterschrift ungültig',
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final d = await (widget.loader?.call() ??
          AdminApiClient.instance.getJson('/api/admin/updates'));
      if (!mounted) return;
      setState(() {
        _data = d;
        _loading = false;
      });
    } on AdminApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Update-Daten nicht ladbar (Fehler ${e.statusCode}).';
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Update-Daten nicht ladbar. Bitte Verbindung prüfen.';
        _loading = false;
      });
    }
  }

  Future<void> _setRollout({bool? paused, int? percent}) async {
    setState(() => _saving = true);
    try {
      await AdminApiClient.instance
          .postJson('/api/admin/updates/rollout', body: {
        if (paused != null) 'paused': paused,
        if (percent != null) 'percent': percent,
      });
      await _load();
      _snack(paused == null
          ? 'Höchstanteil auf $percent % gesetzt.'
          : (paused ? 'Verteilung angehalten.' : 'Verteilung läuft wieder.'));
    } on AdminApiException catch (e) {
      _snack(e.statusCode == 403
          ? 'Dafür fehlen die Rechte (Admin oder Root-Admin).'
          : 'Speichern fehlgeschlagen (Fehler ${e.statusCode}).');
    } catch (_) {
      _snack('Speichern fehlgeschlagen. Bitte Verbindung prüfen.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickPercent(int current) async {
    final picked = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        backgroundColor: const Color(0xFF161311),
        title: const Text('Höchstens so viele Geräte',
            style: TextStyle(color: Colors.white, fontSize: 15)),
        children: [
          for (final p in const [0, 5, 25, 50, 100])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, p),
              child: Text(
                '$p %${p == current ? '  (jetzt)' : ''}',
                style: TextStyle(
                    color: p == current ? widget.accentBright : Colors.white70),
              ),
            ),
        ],
      ),
    );
    if (picked != null && picked != current) _setRollout(percent: picked);
  }

  /// German wording for the technical reasons the app reports.
  static String _reasonText(String r) {
    if (r == 'no_space') return 'zu wenig Speicher';
    final attempt = RegExp(r'^attempt (\d+)$').firstMatch(r);
    if (attempt != null)
      return 'Installation abgebrochen (${attempt[1]}. Versuch)';
    const dio = {
      'connectionTimeout': 'Verbindung zu langsam',
      'receiveTimeout': 'Download stockte',
      'sendTimeout': 'Verbindung zu langsam',
      'connectionError': 'keine Verbindung',
      'badResponse': 'Server-Antwort fehlerhaft',
      'cancel': 'abgebrochen',
      'unknown': 'unbekannter Netzfehler',
    };
    final head = r.split(' ').first;
    if (dio.containsKey(head)) {
      final code =
          r.length > head.length ? r.substring(head.length).trim() : '';
      return code.isEmpty ? dio[head]! : '${dio[head]} ($code)';
    }
    return r;
  }

  String _date(Object? iso) {
    final d = DateTime.tryParse('${iso ?? ''}')?.toLocal();
    if (d == null) return '–';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}.${two(d.month)}. ${two(d.hour)}:${two(d.minute)}';
  }

  String _size(Object? bytes) {
    final n = bytes is num ? bytes.toDouble() : double.tryParse('$bytes');
    if (n == null || n <= 0) return '–';
    return '${(n / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Widget _card(List<Widget> children) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: WBBoxDecoration(
          color: Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: widget.accent.withValues(alpha: 0.25)),
        ),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: children),
      );

  Widget _line(String label, String value, {Color? color}) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            width: 120,
            child: Text(label,
                style: const TextStyle(color: Colors.white54, fontSize: 12)),
          ),
          Expanded(
            child: Text(value,
                style: TextStyle(color: color ?? Colors.white, fontSize: 12)),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[
      Row(children: [
        Expanded(
          child: _SectionLabel(
              'Update-Zentrale', Icons.system_update_rounded, widget.accent),
        ),
        IconButton(
          tooltip: 'Neu laden',
          icon: const Icon(Icons.refresh_rounded, color: Colors.white54),
          onPressed: _loading ? null : _load,
        ),
      ]),
      const SizedBox(height: 6),
    ];
    if (_loading && _data == null) {
      children.add(const WBLoading());
    } else if (_error != null) {
      children.add(_EmptyHint(_error!));
    } else if (_data != null) {
      children.addAll(_content(_data!));
    }
    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
  }

  List<Widget> _content(Map<String, dynamic> d) {
    final cfg = Map<String, dynamic>.from(d['config'] as Map? ?? const {});
    final paused = cfg['rolloutPaused'] == true;
    final cap = (cfg['rolloutPercent'] as num?)?.toInt() ?? 100;
    final released = DateTime.tryParse('${cfg['releasedAt'] ?? ''}');
    final stage = released == null
        ? 100
        : UpdateRollout.stagePercent(released, DateTime.now().toUtc());
    final effective = paused ? 0 : (stage < cap ? stage : cap);
    final versions = (d['versions'] as List? ?? const [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final history = (d['history'] as List? ?? const [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    return [
      _card([
        _line('Aktuelles Release', '${cfg['latestVersion'] ?? '–'}'),
        _line('Mindestversion', '${cfg['minVersion'] ?? '–'}'),
        _line('Dateigröße', _size(cfg['apkSize'])),
        _line('Prüfsumme', cfg['hasChecksum'] == true ? 'vorhanden' : 'fehlt',
            color: cfg['hasChecksum'] == true ? null : Colors.orangeAccent),
        _line(
            'Unterschrift',
            cfg['signed'] == true
                ? 'vorhanden'
                : 'noch keine (kommt mit dem nächsten Release)',
            color: cfg['signed'] == true ? null : Colors.white54),
        _line('Veröffentlicht', _date(cfg['releasedAt'])),
      ]),
      _card([
        Text(
          paused
              ? 'Verteilung angehalten'
              : 'Verteilung: $effective % der Geräte',
          style: TextStyle(
              color: paused ? Colors.orangeAccent : widget.accentBright,
              fontWeight: FontWeight.bold,
              fontSize: 13),
        ),
        const SizedBox(height: 4),
        Text(
          paused
              ? (cfg['rolloutPausedReason'] as String? ??
                  'Neue Releases werden gerade niemandem angeboten. '
                      'Pflicht-Updates gehen trotzdem an alle.')
              : 'Stufen: 5 % in den ersten 6 Stunden, 25 % bis 24 Stunden, '
                  '50 % bis 48 Stunden, danach alle. Höchstanteil: $cap %.',
          style: const TextStyle(color: Colors.white54, fontSize: 11),
        ),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              icon: Icon(
                  paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                  size: 16,
                  color: paused ? widget.accentBright : Colors.orangeAccent),
              label: Text(paused ? 'Fortsetzen' : 'Anhalten',
                  style: const TextStyle(fontSize: 12, color: Colors.white)),
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                    color: (paused ? widget.accent : Colors.orangeAccent)
                        .withValues(alpha: 0.6)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed: _saving ? null : () => _setRollout(paused: !paused),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton.icon(
              icon: Icon(Icons.tune_rounded,
                  size: 16, color: widget.accentBright),
              label: Text('Höchstanteil $cap %',
                  style: const TextStyle(fontSize: 12, color: Colors.white)),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: widget.accent.withValues(alpha: 0.5)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed: _saving ? null : () => _pickPercent(cap),
            ),
          ),
        ]),
      ]),
      _SectionLabel('Rückmeldungen der Geräte (14 Tage)',
          Icons.check_circle_rounded, widget.accent),
      const SizedBox(height: 8),
      if (d['reportsAvailable'] == false)
        _EmptyHint('Rückmeldungen gerade nicht lesbar.')
      else if (versions.isEmpty)
        _EmptyHint('Noch keine Rückmeldungen. Sie entstehen, sobald Geräte '
            'ein Release-Update laden.')
      else
        ...versions.map(_versionCard),
      const Padding(
        padding: EdgeInsets.only(bottom: 12),
        child: Text(
          'Anonym: nur Version und Ergebnis, ohne Nutzer- oder Gerätekennung. '
          'Die Zahlen ändern die Verteilung nicht von selbst.',
          style: TextStyle(color: Colors.white38, fontSize: 11),
        ),
      ),
      if (history.isNotEmpty) ...[
        _SectionLabel('Letzte Releases und Patches',
            Icons.rocket_launch_rounded, widget.accent),
        const SizedBox(height: 8),
        _card([
          for (final h in history.take(8))
            _line(
                _date(h['published_at']),
                h['type'] == 'patch'
                    ? 'Patch ${h['patch_number'] ?? ''} für ${h['version'] ?? ''}'
                    : 'Release ${h['version'] ?? ''}'),
        ]),
      ],
    ];
  }

  Widget _versionCard(Map<String, dynamic> v) {
    final outcomes = Map<String, dynamic>.from(v['outcomes'] as Map? ?? {});
    final reasons = (v['topReasons'] as List? ?? const [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final rate = (v['failRate'] as num?)?.toInt() ?? 0;
    return _card([
      Row(children: [
        Expanded(
          child: Text('Version ${v['version']}',
              style: TextStyle(
                  color: widget.accentBright,
                  fontWeight: FontWeight.bold,
                  fontSize: 13)),
        ),
        Text('${v['installed'] ?? 0} ok · ${v['failed'] ?? 0} Fehler',
            style: TextStyle(
                color: rate >= 20 ? Colors.orangeAccent : Colors.white54,
                fontSize: 11)),
      ]),
      const SizedBox(height: 6),
      for (final e in outcomes.entries)
        _line(_outcomeLabels[e.key] ?? e.key, '${e.value}'),
      if (reasons.isNotEmpty) ...[
        const SizedBox(height: 4),
        const Text('Häufigste Gründe',
            style: TextStyle(color: Colors.white54, fontSize: 11)),
        for (final r in reasons)
          Text('• ${_reasonText('${r['reason']}')} (${r['count']})',
              style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ],
      _line('Zuletzt', _date(v['last'])),
    ]);
  }
}

/// The update centre with fixed data, for preview pictures.
@visibleForTesting
Widget updateCenterPreview(Map<String, dynamic> data,
        {Color accent = const Color(0xFFC9A24A),
        Color accentBright = const Color(0xFFE8C77A)}) =>
    _UpdateCenterSection(
        accent: accent, accentBright: accentBright, loader: () async => data);
