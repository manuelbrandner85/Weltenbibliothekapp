// GENERATED SPLIT (TEIL 1B): part of world_admin_dashboard library.
// No logic changes -- structural extraction only.
part of '../world_admin_dashboard.dart';

// ═════════════════════════════════════════════════════════════════════════════
// TAB 4 – SYSTEM / HEALTH
// ═════════════════════════════════════════════════════════════════════════════
class _SystemTab extends StatefulWidget {
  final Color accent, accentBright;
  final AdminState admin;
  const _SystemTab(
      {required this.accent, required this.accentBright, required this.admin});
  @override
  State<_SystemTab> createState() => _SystemTabState();
}

class _SystemTabState extends State<_SystemTab> {
  final _health = HealthCheckService();
  bool _ready = false;
  bool _checking = false;

  // App-Config state
  List<Map<String, dynamic>>? _appConfigRows;
  bool _appConfigLoading = false;
  final _starts = StartDauer.alle();

  @override
  void initState() {
    super.initState();
    _init();
    // PERF-FIX (#1): Statt Timer.periodic alle 2s (= bis zu 1800 leere
    // Rebuilds/Stunde, Akku-Drain) hoeren wir auf den ChangeNotifier.
    // Rebuild nur wenn sich der Health-Status tatsaechlich aendert.
    _health.addListener(_onHealthChanged);
    if (widget.admin.isRootAdmin) _loadAppConfig();
  }

  void _onHealthChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _init() async {
    await _health.initialize();
    _health.startMonitoring(interval: const Duration(seconds: 30));
    if (mounted) setState(() => _ready = true);
  }

  Future<void> _loadAppConfig() async {
    if (!mounted) return;
    setState(() => _appConfigLoading = true);
    final rows = await WorldAdminServiceV162.getAppConfig();
    if (mounted)
      setState(() {
        _appConfigRows = rows;
        _appConfigLoading = false;
      });
  }

  Future<void> _editAppConfig(Map<String, dynamic> row) async {
    final platform = row['platform'] as String? ?? 'android';
    final latestCtrl =
        TextEditingController(text: row['latest_version'] as String? ?? '');
    final minCtrl =
        TextEditingController(text: row['min_version'] as String? ?? '');
    final urlCtrl =
        TextEditingController(text: row['apk_download_url'] as String? ?? '');
    final changelogCtrl =
        TextEditingController(text: row['changelog'] as String? ?? '');
    final patchCtrl =
        TextEditingController(text: row['patch_changelog'] as String? ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        backgroundColor: const Color(0xFF161311),
        shape: WBSlabShape(borderRadius: BorderRadius.circular(20)),
        title: Row(children: [
          Icon(Icons.system_update_rounded, color: widget.accent, size: 20),
          const SizedBox(width: 8),
          const Expanded(
            child: Text('Update-Einstellungen',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ]),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                  'Das trägt jede neue Version von selbst ein. Ändere hier nur '
                  'etwas, wenn es wirklich sein muss.',
                  style: TextStyle(
                      color: Colors.white70, fontSize: 14, height: 1.4)),
              const SizedBox(height: 14),
              _buildConfigField(latestCtrl, 'Neueste Version', '5.81.0',
                  Icons.new_releases_rounded),
              const SizedBox(height: 10),
              _buildConfigField(minCtrl, 'Ältere Versionen müssen updaten ab',
                  '5.0.0', Icons.block_rounded),
              const SizedBox(height: 10),
              _buildConfigField(urlCtrl, 'Adresse der App-Datei', 'https://',
                  Icons.download_rounded),
              const SizedBox(height: 10),
              _buildConfigField(changelogCtrl, 'Was ist neu in dieser Version?',
                  '', Icons.notes_rounded,
                  maxLines: 4),
              const SizedBox(height: 10),
              _buildConfigField(
                  patchCtrl,
                  'Was ist neu im letzten kleinen Update?',
                  '',
                  Icons.auto_fix_high_rounded,
                  maxLines: 3),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Abbrechen',
                style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: widget.accent),
            child:
                const Text('Speichern', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (saved != true || !mounted) return;

    // Only what was really changed goes out.
    final changes = {
      for (final e in {
        'latest_version': latestCtrl,
        'min_version': minCtrl,
        'apk_download_url': urlCtrl,
        'changelog': changelogCtrl,
        'patch_changelog': patchCtrl,
      }.entries)
        if (e.value.text.trim() != '${row[e.key] ?? ''}'.trim())
          e.key: e.value.text.trim(),
    };
    if (changes.isEmpty) return;
    if (changes.keys.any((k) => !k.endsWith('changelog'))) {
      final sure = await _askAdmin(context,
          title: 'Wirklich ändern?',
          text: 'Das gilt sofort für alle Handys. Eine falsche Version oder '
              'Adresse kann Updates für alle stoppen.',
          action: 'Ändern');
      if (!sure || !mounted) return;
    }
    setState(() => _appConfigLoading = true);
    try {
      await AdminDashboardApi.saveAppConfig(platform, changes);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Gespeichert.'), backgroundColor: Color(0xFF2E6B33)));
      }
    } catch (e) {
      if (mounted) {
        await _tellAdmin(
            context, 'Nicht gespeichert', _adminErr(e, what: 'Das Speichern'));
      }
    }
    if (mounted) _loadAppConfig();
  }

  Widget _buildConfigField(
      TextEditingController ctrl, String label, String hint, IconData icon,
      {int maxLines = 1}) {
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white, fontSize: 13),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54, fontSize: 12),
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white60),
        prefixIcon: Icon(icon, color: Colors.white38, size: 16),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        border: WBInsetBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.white12),
        ),
        enabledBorder: WBInsetBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.white12),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    );
  }

  Future<void> _checkAll() async {
    setState(() => _checking = true);
    await _health.checkAllServices();
    if (mounted) setState(() => _checking = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Alles ist durchgeprüft.'),
        backgroundColor: const Color(0xFF3A3220),
        duration: const Duration(seconds: 2),
      ));
    }
  }

  // ── 2026-06-07: Wartungs-Aktionen verschoben aus Uebersicht-Tab ─────────
  // Sync, Diagnose und Reparatur leben jetzt unter System (klare Trennung:
  // Uebersicht = nur Anzeige, System = Wartung). Implementierung 1:1 wie
  // vorher im overview_tab.dart.

  Future<void> _sysSync() async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(const SnackBar(
      content: Text('Profile werden abgeglichen …'),
      duration: Duration(seconds: 2),
    ));
    // One call: the worker syncs auth users into profiles. The former second
    // "legacy" call repeated the same request and read a key the worker
    // never sends, so it always showed 0. A failure is now reported instead
    // of "all profiles are up to date".
    Map<String, dynamic>? result;
    try {
      result = await WorldAdminServiceV162.syncUsers();
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ Auth-Sync: $e');
    }
    if (!mounted) return;
    if (result == null) {
      messenger.showSnackBar(SnackBar(
        content: Text('Abgleich hat nicht geklappt: ${_lastAdminError()}'),
        backgroundColor: meldungHinweis,
        duration: const Duration(seconds: 4),
      ));
      return;
    }
    final inserted = (result['profiles_inserted'] as num?)?.toInt() ?? 0;
    final seen = (result['auth_users_seen'] as num?)?.toInt() ?? 0;
    messenger.showSnackBar(SnackBar(
      content: Text(inserted > 0
          ? '$inserted fehlende Profile angelegt ($seen Konten geprüft).'
          : 'Alle Profile sind aktuell ($seen Konten geprüft).'),
      duration: const Duration(seconds: 3),
    ));
  }

  Future<void> _sysDiagnose() async {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const WBLoading(),
    );
    Map<String, dynamic> diag;
    try {
      diag = await AdminApiClient.instance.diagnose();
    } catch (e) {
      diag = {'error': e.toString()};
    }
    if (!mounted) return;
    Navigator.of(context).pop();
    final pretty = const JsonEncoder.withIndent('  ').convert(diag);
    final adminUsers = diag['admin_users'] as Map?;
    final hasError = adminUsers != null && adminUsers['ok'] != true;
    await showDialog<void>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        backgroundColor: const Color(0xFF161311),
        title: Row(children: [
          Icon(
            hasError ? Icons.warning_rounded : Icons.check_circle_rounded,
            color: hasError ? Colors.orange : const Color(0xFF22BAAC),
          ),
          const SizedBox(width: 8),
          const Text('Verbindung zum Server',
              style: TextStyle(color: Colors.white, fontSize: 16)),
        ]),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (hasError)
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: WBBoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: Colors.orange.withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      'Der Admin-Bereich antwortet nicht richtig (Nummer '
                      '${adminUsers['status']}). Tippe unten auf „Reparieren“, '
                      'dann werden deine Rechte neu geladen.',
                      style: const TextStyle(
                          color: Colors.orangeAccent, fontSize: 12),
                    ),
                  ),
                if (hasError) const SizedBox(height: 12),
                SelectableText(
                  pretty,
                  style: const TextStyle(
                    color: Colors.white,
                    fontFamily: 'monospace',
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.build_rounded, size: 16),
            label: const Text('Reparieren'),
            style: TextButton.styleFrom(foregroundColor: Colors.orange),
            onPressed: () async {
              Navigator.of(ctx).pop();
              await _sysRepair();
            },
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Schließen'),
          ),
        ],
      ),
    );
  }

  Future<void> _sysRepair() async {
    final messenger = ScaffoldMessenger.of(context);
    AdminApiClient.instance.invalidateCache();
    try {
      await AdminResolver.resolveCurrentRole();
    } catch (_) {/* best-effort */}
    if (!mounted) return;
    messenger.showSnackBar(const SnackBar(
      content: Text('Deine Rechte sind neu geladen.'),
      duration: Duration(seconds: 2),
    ));
  }

  @override
  void dispose() {
    _health.removeListener(_onHealthChanged);
    _health.stopMonitoring();
    super.dispose();
  }

  // FIX (#2): Metric-Cards hatten leere onTap-Handler (tote Buttons).
  // Jetzt zeigen sie eine kurze Erklaerung der jeweiligen Metrik.
  void _explainMetric(String title, String body) {
    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        backgroundColor: const Color(0xFF161311),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        content: Text(body,
            style: const TextStyle(color: Colors.white70, height: 1.4)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Verstanden'),
          ),
        ],
      ),
    );
  }

  Color _latencyColor(double ms) {
    if (ms < 300) return Colors.green;
    if (ms < 800) return Colors.orange;
    return Colors.red;
  }

  Color _statusColor(HealthStatus s) {
    switch (s) {
      case HealthStatus.healthy:
        return Colors.green;
      case HealthStatus.degraded:
        return Colors.orange;
      case HealthStatus.unhealthy:
        return Colors.red;
      case HealthStatus.unknown:
        return Colors.grey;
    }
  }

  double _calcUptime() {
    final svcs = _health.serviceHealth;
    // No check yet: no number instead of a fake green 100 %.
    if (svcs.isEmpty) return -1;
    final healthy =
        svcs.values.where((s) => s.status == HealthStatus.healthy).length;
    return (healthy / svcs.length) * 100;
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const WBListLoading();
    }

    final svcs = _health.serviceHealth;
    final anyUnhealthy =
        svcs.values.any((s) => s.status == HealthStatus.unhealthy);
    final allOk = svcs.values.every((s) => s.status == HealthStatus.healthy);

    final overallColor = anyUnhealthy
        ? Colors.red
        : allOk
            ? Colors.green
            : Colors.orange;
    final overallLabel = anyUnhealthy
        ? 'Probleme erkannt'
        : allOk
            ? 'Alle Systeme OK'
            : 'Eingeschränkt';
    final overallIcon = anyUnhealthy
        ? Icons.error_rounded
        : allOk
            ? Icons.check_circle_rounded
            : Icons.warning_amber_rounded;

    final uptime = _calcUptime();
    final errRate = _health.errorRate;
    final avgLatency = _health.averageLatency;

    return RefreshIndicator(
      onRefresh: _checkAll,
      color: widget.accent,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionLabel(
              'System-Status', Icons.monitor_heart_rounded, widget.accent),
          const SizedBox(height: 12),

          // ── Gesamt-Status ─────────────────────────────────────────
          GestureDetector(
            onTap: _checkAll,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: WBBoxDecoration(
                color: overallColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: overallColor.withValues(alpha: 0.4)),
              ),
              child: Row(children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: overallColor.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(overallIcon, color: overallColor, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(overallLabel,
                            style: TextStyle(
                                color: overallColor,
                                fontSize: 18,
                                fontWeight: FontWeight.bold)),
                        Text(
                            '${svcs.length} Dienste überwacht · Tippen zum Prüfen',
                            style: const TextStyle(
                                color: Colors.white54, fontSize: 12)),
                      ]),
                ),
                Icon(Icons.arrow_forward_ios_rounded,
                    color: overallColor.withValues(alpha: 0.6), size: 14),
              ]),
            ),
          ),

          const SizedBox(height: 20),

          // ── Metriken ──────────────────────────────────────────────
          _SectionLabel('Metriken', Icons.speed_rounded, widget.accent),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
                child: _ClickableMetricCard(
                    label: 'Ø Latenz',
                    value: '${avgLatency.round()} ms',
                    icon: Icons.timer_rounded,
                    color: _latencyColor(avgLatency),
                    onTap: () => _explainMetric(
                        'Ø Latenz',
                        'Durchschnittliche Antwortzeit aller überwachten '
                            'Dienste. Unter 300 ms = sehr gut, über 800 ms '
                            '= langsam.'))),
            const SizedBox(width: 10),
            Expanded(
                child: _ClickableMetricCard(
                    label: 'Fehlerrate',
                    value: '${errRate.toStringAsFixed(1)} %',
                    icon: Icons.error_outline_rounded,
                    color: errRate > 10 ? Colors.red : Colors.green,
                    onTap: () => _explainMetric(
                        'Fehlerrate',
                        'Anteil der fehlgeschlagenen Prüfungen, seit der '
                            'Admin-Bereich geöffnet ist. 0 % = keine Fehler.'))),
            const SizedBox(width: 10),
            Expanded(
                child: _ClickableMetricCard(
                    label: 'Erreichbar',
                    value: uptime < 0 ? '–' : '${uptime.toStringAsFixed(0)} %',
                    icon: Icons.power_rounded,
                    color: uptime < 0
                        ? Colors.grey
                        : (uptime > 95 ? Colors.green : Colors.orange),
                    onTap: () => _explainMetric(
                        'Erreichbar',
                        'Anteil der Dienste, die bei der letzten Prüfung '
                            'geantwortet haben. 100 % = alle erreichbar.'))),
          ]),

          const SizedBox(height: 20),

          // ── Einzelne Dienste ──────────────────────────────────────
          _SectionLabel('Dienste', Icons.dns_rounded, widget.accent),
          const SizedBox(height: 10),

          if (svcs.isEmpty)
            _EmptyHint('Keine Dienste überwacht.\nTippe auf „Jetzt prüfen".')
          else
            ...svcs.entries.map((e) => _ClickableServiceRow(
                  name: e.key,
                  health: e.value,
                  statusColor: _statusColor(e.value.status),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => WBAlertDialog(
                        backgroundColor: const Color(0xFF201B18),
                        shape: WBSlabShape(
                            borderRadius: BorderRadius.circular(20)),
                        title: Text(e.key,
                            style: TextStyle(
                                color: widget.accentBright,
                                fontWeight: FontWeight.bold)),
                        content:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                          _InfoRow2(Icons.speed_rounded,
                              'Latenz: ${e.value.latencyMs} ms'),
                          const SizedBox(height: 6),
                          _InfoRow2(Icons.circle, e.value.statusText),
                        ]),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text('OK',
                                style: TextStyle(color: widget.accent)),
                          ),
                        ],
                      ),
                    );
                  },
                )),

          const SizedBox(height: 20),

          // ── Check-Button ──────────────────────────────────────────
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _checking ? null : _checkAll,
              icon: _checking
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.refresh_rounded, color: Colors.white),
              label: Text(_checking ? 'Prüfe…' : 'Jetzt prüfen',
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.accent,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: WBSlabShape(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
            ),
          ),

          const SizedBox(height: 24),

          // ── Wartung (Sync / Diagnose / Reparatur) ─────────────────
          // 2026-06-07: Verschoben aus der Uebersicht. Uebersicht zeigt nur
          // noch Anzeige-Werte; Wartungs-Buttons leben jetzt hier unter System.
          _SectionLabel('Wartung', Icons.build_rounded, widget.accent),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: Icon(Icons.sync_rounded,
                    size: 16, color: widget.accentBright),
                label: const Text('Profile abgleichen',
                    style: TextStyle(fontSize: 12, color: Colors.white)),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: widget.accent.withValues(alpha: 0.5)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: _sysSync,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                icon: Icon(Icons.medical_services_rounded,
                    size: 16, color: widget.accentBright),
                label: const Text('Diagnose',
                    style: TextStyle(fontSize: 12, color: Colors.white)),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: widget.accent.withValues(alpha: 0.5)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: _sysDiagnose,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.build_rounded,
                    size: 16, color: Colors.orangeAccent),
                label: const Text('Reparatur',
                    style: TextStyle(fontSize: 12, color: Colors.white)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.orangeAccent),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: _sysRepair,
              ),
            ),
          ]),
          const SizedBox(height: 6),
          const Text(
            'Abgleich legt fehlende Profile an. Diagnose prüft die Verbindung '
            'zum Server. Reparatur lädt deine Rechte neu.',
            style: TextStyle(color: Colors.white60, fontSize: 12),
          ),

          const SizedBox(height: 24),

          _AppErrorsSection(accent: widget.accent),
          FutureBuilder<List<int>>(
            future: _starts,
            builder: (_, s) {
              final satz = StartDauer.satz(s.data ?? const []);
              return satz.isEmpty
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(satz,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 13)),
                    );
            },
          ),
          const SizedBox(height: 24),

          // ── App-Releases-Konfiguration (nur root_admin) ───────────
          // Aktuelle / Mindest-Version, APK-Download-URL und beide
          // Changelog-Felder (Release + OTA-Patch). Persistiert in
          // app_config pro Plattform via Worker.
          if (widget.admin.isRootAdmin) ...[
            _UpdatePeopleSection(
                accent: widget.accent, accentBright: widget.accentBright),
            const SizedBox(height: 16),
            _UpdateCenterSection(
                accent: widget.accent, accentBright: widget.accentBright),
            const SizedBox(height: 16),
            _SectionLabel('Update-Einstellungen', Icons.system_update_rounded,
                widget.accent),
            const SizedBox(height: 10),
            if (_appConfigLoading)
              const WBLoading()
            else if (_appConfigRows == null)
              _AdminLoadError(
                  message:
                      'Die Versions-Einstellungen ließen sich nicht laden.',
                  onRetry: _loadAppConfig)
            else if (_appConfigRows!.isEmpty)
              _EmptyHint('Noch keine Versions-Einstellungen gespeichert.')
            else
              ..._appConfigRows!.map((row) {
                final platform = row['platform'] as String? ?? '?';
                final latest = row['latest_version'] as String? ?? '-';
                final minV = row['min_version'] as String? ?? '-';
                final url =
                    (row['apk_download_url'] as String? ?? '').isNotEmpty;
                return GestureDetector(
                  onTap: () => _editAppConfig(row),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: WBBoxDecoration(
                      color: Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: widget.accent.withValues(alpha: 0.25)),
                    ),
                    child: Row(children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: WBBoxDecoration(
                          color: widget.accent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          platform == 'android'
                              ? Icons.android_rounded
                              : Icons.apple_rounded,
                          color: widget.accent,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              platform == 'android' ? 'Android' : platform,
                              style: TextStyle(
                                  color: widget.accentBright,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Neueste Version $latest, Pflicht ab $minV'
                              '${url ? '' : ', Adresse der App-Datei fehlt'}',
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.edit_rounded, color: Colors.white38, size: 16),
                    ]),
                  ),
                );
              }),
            const SizedBox(height: 8),
          ],

          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// GEMEINSAME WIDGETS
// ═════════════════════════════════════════════════════════════════════════════
