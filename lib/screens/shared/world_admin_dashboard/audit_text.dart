// What happened in the admin area, in plain German. One table for the log,
// the user view and the search. Part of world_admin_dashboard library.
part of '../world_admin_dashboard.dart';

/// "20.12.2026, 14:05" in local time, empty without a date.
String _adminWhen(dynamic iso) {
  final t = DateTime.tryParse('${iso ?? ''}')?.toLocal();
  if (t == null) return '';
  String z(int n) => n.toString().padLeft(2, '0');
  return '${z(t.day)}.${z(t.month)}.${t.year}, ${z(t.hour)}:${z(t.minute)}';
}

String _adminWorldName(dynamic world) =>
    const {
      'materie': 'Materie',
      'energie': 'Energie',
      'vorhang': 'Vorhang',
      'ursprung': 'Ursprung',
      'all': 'alle Welten',
      'meta': 'App allgemein',
    }['$world'] ??
    '$world';

String _adminRoleName(dynamic role) =>
    const {
      'root_admin': 'Root-Admin',
      'root-admin': 'Root-Admin',
      'admin': 'Admin',
      'moderator': 'Moderator',
      'content_editor': 'Redaktion',
      'user': 'Mitglied',
    }['$role'] ??
    '$role';

// {a} who, {z} whom, {zd} whom after "von/bei/mit", {t} title, {w} world,
// {r} role, {n} count.
const _auditTexts = <String, String>{
  'ban': '{a} hat {z} gesperrt.',
  'unban': '{a} hat die Sperre von {zd} aufgehoben.',
  'ban_expired': 'Die Sperre von {zd} ist abgelaufen.',
  '3_strike_auto_ban': '{z} wurde nach der dritten Verwarnung gesperrt.',
  'mute': '{a} hat {z} stummgeschaltet.',
  'temp_mute': '{a} hat {z} stummgeschaltet.',
  'unmute': '{a} hat die Stummschaltung von {zd} aufgehoben.',
  'temp_unmute': '{a} hat die Stummschaltung von {zd} aufgehoben.',
  'shadow_ban': '{a} hat die Beiträge von {zd} für andere unsichtbar gemacht.',
  'shadow_unban': '{a} hat die Beiträge von {zd} wieder sichtbar gemacht.',
  'warning': '{a} hat {z} verwarnt.',
  'bulk_warn': '{a} hat {n} Personen verwarnt.',
  'restrict': '{a} hat Bereiche für {z} gesperrt.',
  'unrestrict': '{a} hat Bereiche für {z} wieder freigegeben.',
  'restrict_change': '{a} hat eine Sperre von {zd} geändert.',
  'ban_change': '{a} hat die Sperre von {zd} geändert.',
  'guild_remove': '{a} hat die Gilde „{z}“ entfernt.',
  'role_promote': '{a} hat {zd} die Rolle „{r}“ gegeben.',
  'role_change': '{a} hat {zd} die Rolle „{r}“ gegeben.',
  'role_change_explicit': '{a} hat {zd} die Rolle „{r}“ gegeben.',
  'bulk_role_change': '{a} hat {n} Personen die Rolle „{r}“ gegeben.',
  'xp_grant': '{a} hat {zd} Punkte gegeben.',
  'xp_revoke': '{a} hat {zd} Punkte abgezogen.',
  'profile_update': '{a} hat das Profil von {zd} geändert.',
  'profile_link': '{a} hat ein Konto mit {zd} verknüpft.',
  'user_hard_delete': '{a} hat das Konto von {zd} gelöscht.',
  'user_merge': '{a} hat ein altes Konto mit dem von {zd} zusammengeführt.',
  'blacklist_remove': '{a} hat {z} wieder für die Anmeldung freigegeben.',
  'linked_accounts_query': '{a} hat verknüpfte Konten von {zd} angesehen.',
  'impersonation_view': '{a} hat die App mit den Augen von {zd} angesehen.',
  'module_edit': '{a} hat das Modul „{t}“ bearbeitet.',
  'module_access_remove': '{a} hat {zd} die Freischaltung „{t}“ genommen.',
  'module_access_grant': '{a} hat für {z} das Modul „{t}“ freigeschaltet.',
  'module_cover_generate': '{a} hat ein Bild für das Modul „{t}“ erstellt.',
  'module_workshop_undo':
      '{a} hat eine Änderung am Modul „{t}“ zurückgenommen.',
  'module_workshop_scan': '{a} hat nach neuen Modul-Ideen suchen lassen.',
  'module_workshop_reorder': '{a} hat die Reihenfolge der Module geändert.',
  'module_workshop_delete': '{a} hat das Modul „{t}“ gelöscht.',
  'report_delete_one': '{a} hat eine Meldung gelöscht.',
  'report_clear': '{a} hat {n} Meldungen gelöscht.',
  'report_open': '{a} hat eine Meldung wieder geöffnet.',
  'report_reviewing': '{a} bearbeitet eine Meldung.',
  'report_resolved': '{a} hat eine Meldung erledigt.',
  'report_dismissed': '{a} hat eine Meldung verworfen.',
  'push_broadcast': '{a} hat die Mitteilung „{t}“ an {n} Personen geschickt.',
  'push_topic': '{a} hat die Mitteilung „{t}“ verschickt.',
  'push_history_clear': '{a} hat den Verlauf der Mitteilungen geleert.',
  'direct_push': '{a} hat {zd} die Nachricht „{t}“ geschickt.',
  'announcement_scheduled': '{a} hat die Nachricht „{t}“ geplant.',
  'announcement_edit': '{a} hat die geplante Nachricht „{t}“ geändert.',
  'announcement_delete': '{a} hat die geplante Nachricht „{t}“ gelöscht.',
  'app_config_update': '{a} hat die Update-Angaben geändert.',
  'update_rollout': '{a} hat die Verteilung des Updates geändert.',
  'feature_flag_enable': '{a} hat „{t}“ eingeschaltet.',
  'feature_flag_disable': '{a} hat „{t}“ ausgeschaltet.',
  'article_edit': '{a} hat den Artikel „{t}“ geändert.',
  'article_ai_create': '{a} hat den Artikel „{t}“ erstellt.',
  'article_ai_update': '{a} hat den Artikel „{t}“ geändert.',
  'article_delete': '{a} hat den Artikel „{t}“ gelöscht.',
  'content_create': '{a} hat einen Inhalt angelegt.',
  'content_update': '{a} hat einen Inhalt geändert.',
  'content_delete': '{a} hat einen Inhalt gelöscht.',
  'chat_delete': '{a} hat eine Nachricht von {zd} gelöscht.',
  'edit_message': '{a} hat die eigene Nachricht geändert.',
  'delete_message': 'Eine Nachricht von {zd} wurde gelöscht.',
  'video_create': '{a} hat ein Video hinzugefügt.',
  'video_update': '{a} hat ein Video geändert.',
  'video_confirm': '{a} hat ein Video freigegeben.',
  'video_reject': '{a} hat ein Video ausgeblendet.',
  'video_delete': '{a} hat ein Video gelöscht.',
  'video_batch_confirm': '{a} hat {n} Videos freigegeben.',
  'video_batch_reject': '{a} hat {n} Videos abgelehnt.',
  'podcast_create': '{a} hat die Podcast-Folge „{t}“ angelegt.',
  'podcast_upload': '{a} hat den Ton zur Podcast-Folge „{t}“ hochgeladen.',
  'podcast_audio': '{a} hat den Ton einer Podcast-Folge erstellt.',
  'podcast_voice': '{a} hat den Ton einer Podcast-Folge erstellt.',
  'podcast_probe': '{a} hat eine Hörprobe für den Podcast erstellt.',
  'podcast_cover': '{a} hat das Bild einer Podcast-Folge erstellt.',
  'podcast_voice_samples': '{a} hat Stimmproben für den Podcast erstellt.',
  'podcast_release': '{a} hat die Podcast-Folge „{t}“ veröffentlicht.',
  'podcast_withdraw': '{a} hat eine Podcast-Folge zurückgezogen.',
  'podcast_delete': '{a} hat die Podcast-Folge „{t}“ gelöscht.',
  'karten_video': '{a} hat das Video zum Ort „{t}“ getauscht.',
  'karten_video_weg': '{a} hat das Video vom Ort „{t}“ entfernt.',
  'tool_request': '{a} hat das Werkzeug „{t}“ in Auftrag gegeben.',
  'tool_request_pending': '{a} hat das Werkzeug „{t}“ vorgeschlagen.',
  'tool_request_approved': '{a} hat das Werkzeug „{t}“ genehmigt.',
  'tool_request_rejected': '{a} hat das Werkzeug „{t}“ abgelehnt.',
  'tool_suggestion_accept': '{a} hat die Werkzeug-Idee „{t}“ angenommen.',
  'account_request_approve': '{a} hat den Antrag von {zd} angenommen.',
  'account_request_reject': '{a} hat den Antrag von {zd} abgelehnt.',
  'audit_delete_one': '{a} hat einen Eintrag aus dem Protokoll gelöscht.',
  'livekit_kick': '{a} hat {z} aus dem Livestream entfernt.',
  'livekit_mute': '{a} hat {z} im Livestream stummgeschaltet.',
  'livekit_unmute': '{a} hat {z} im Livestream wieder sprechen lassen.',
  'live_end': '{a} hat einen Livestream beendet.',
};

/// Name of a switch for the team: "Wartung" or "Infokarte in Materie".
String adminSwitchName(String key) => key == 'maintenance'
    ? 'Wartung'
    : key.startsWith('banner_')
        ? 'Infokarte in ${_adminWorldName(key.substring(7))}'
        : 'Schalter $key';

Map<String, dynamic> _auditValues(Map<String, dynamic> l) {
  for (final v in [l['values'], l['details']]) {
    if (v is Map) return Map<String, dynamic>.from(v);
  }
  return const {};
}

String? _auditFirst(Map<String, dynamic> v, List<String> keys) {
  for (final k in keys) {
    final s = '${v[k] ?? ''}'.trim();
    if (s.isNotEmpty && s != 'null') return s;
  }
  return null;
}

final _auditId =
    RegExp(r'^[0-9a-f]{8}-[0-9a-f-]{20,}$|^user_', caseSensitive: false);

/// One entry of the log as a sentence, without its reason.
String auditSentence(Map<String, dynamic> l) {
  final key = '${l['action'] ?? ''}';
  final v = _auditValues(l);
  final who = _auditFirst(l, ['admin_username', 'actor_username']);
  final raw = _auditFirst(l, ['target_username', 'target_identity']) ??
      _auditFirst(v, ['username']);
  // An id is no name: say "a person" instead of showing it.
  final target = raw == null || _auditId.hasMatch(raw) ? null : raw;
  final title = key.startsWith('feature_flag')
      ? adminSwitchName('${v['key'] ?? ''}')
      : _auditFirst(v, [
          'title', 'topic', 'name', 'ort', 'module_code', 'key', //
        ]);
  final count = _auditFirst(v, [
    'count', 'recipients', 'deleted', 'people', //
  ]);

  var text = _auditTexts[key];
  if (text == null && key.startsWith('undo_')) {
    final old = auditSentence({...l, 'action': key.substring(5)});
    return 'Rückgängig gemacht: $old';
  }
  if (text == null && key.startsWith('karten_')) {
    text = '{a} hat den Karten-Vorschlag „{t}“ bearbeitet.';
  }
  if (text == null && key.startsWith('suggestion_accept')) {
    text = '{a} hat eine Idee der KI angenommen.';
  }
  text ??= '{a} hat etwas geändert (${key.replaceAll('_', ' ')}).';

  return text
      .replaceAll(title == null ? ' „{t}“' : '{t}', title ?? '')
      .replaceAll(
          '{a}',
          who == null || who == 'unknown' || who == 'system'
              ? 'Das System'
              : who)
      .replaceAll('{zd}', target ?? 'einer Person')
      .replaceAll('{z}', target ?? 'eine Person')
      .replaceAll('{r}', _adminRoleName(v['new_role'] ?? v['role'] ?? ''))
      .replaceAll('{n}', count ?? 'mehrere')
      .replaceAll('{w}', _adminWorldName(v['world'] ?? ''));
}

/// The rest worth knowing: reason, how long, the text of a message.
String auditExtra(Map<String, dynamic> l) {
  final v = _auditValues(l);
  final until = _adminWhen(v['expires_at'] ?? v['muted_until']);
  final reason = _auditFirst(v, ['reason', 'resolution_note']);
  final text = _auditFirst(v, ['text']);
  final amount = _auditFirst(v, ['amount']);
  final world = _auditFirst(v, ['world', 'welt']);
  final runAt = _adminWhen(v['run_at']);
  return [
    if (amount != null) '$amount Punkte',
    if (until.isNotEmpty) 'bis $until',
    if (until.isEmpty && v['permanent'] == true) 'dauerhaft',
    if (runAt.isNotEmpty) 'für $runAt',
    if (world != null) 'Welt: ${_adminWorldName(world)}',
    if (reason != null) 'Grund: $reason',
    if (text != null) '„$text“',
  ].join(' · ');
}

const _auditGroups = <String, String>{
  'all': 'Alles',
  'sperren': 'Sperren',
  'warnungen': 'Verwarnungen',
  'rollen': 'Rollen und Punkte',
  'chat': 'Chat und Meldungen',
  'inhalte': 'Inhalte',
  'mitteilungen': 'Mitteilungen',
  'live': 'Livestreams',
  'system': 'Sonstiges',
};

String auditGroup(String action) {
  bool has(String pattern) => RegExp(pattern).hasMatch(action);
  if (has('live')) return 'live';
  if (has('warn')) return 'warnungen';
  if (has('role|xp_')) return 'rollen';
  if (has('ban|mute|restrict|blacklist|strike')) return 'sperren';
  if (has('message|chat|report|guild')) return 'chat';
  if (has('push|announcement')) return 'mitteilungen';
  if (has('module|article|video|podcast|karten|content|tool|suggestion')) {
    return 'inhalte';
  }
  return 'system';
}

IconData _auditIcon(String group, String action) {
  if (action.startsWith('undo_')) return Icons.undo_rounded;
  if (action.contains('delete')) return Icons.delete_rounded;
  return switch (group) {
    'sperren' => Icons.block_rounded,
    'warnungen' => Icons.warning_amber_rounded,
    'rollen' => Icons.shield_rounded,
    'chat' => Icons.chat_bubble_rounded,
    'inhalte' => Icons.article_rounded,
    'mitteilungen' => Icons.notifications_active_rounded,
    'live' => Icons.sensors_rounded,
    _ => Icons.history_rounded,
  };
}
