import 'package:weltenbibliothek/config/meldungsfarben.dart';
import 'package:weltenbibliothek/widgets/wb/wb_world_home.dart';
import 'package:weltenbibliothek/screens/shared/stats_dashboard_screen.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
// OpenClaw v2.0
import '../config/wb_design.dart'; // 🎨 Design-Tokens
import '../widgets/cinematic/wb_glass_app_bar.dart';
import '../widgets/cinematic/wb_vignette.dart';
import '../widgets/responsive_web_container.dart';
import '../data/datenschutz.dart';
import '../services/profile_sync_service.dart';
import '../services/storage_service.dart';
import 'achievements_screen.dart';
import 'easter_egg/cosmic_reset_ritual_screen.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart'; // 📸 Image Picker
import '../models/materie_profile.dart';
import '../models/energie_profile.dart';
import '../services/avatar_upload_service.dart'; // 👤 AVATAR UPLOAD
import '../services/supabase_service.dart'; // 🔥 Supabase Auth
import '../services/tresor_heft_service.dart';
import '../services/chat/freunde_zaehler.dart';
import '../services/haptic_service.dart';
import '../services/haptic_feedback_service.dart'; // 📳 NEW: Haptic Feedback
import '../services/privacy_mode_service.dart'; // 🛡️ D3
import '../services/account_service.dart'; // ⚠️ v117 Konto-Verwaltung
import '../services/unified_profile_service.dart'; // v117 Identitaet
import '../utils/wb_network_image.dart';
import 'shared/profile_editor_input.dart';
import 'shared/profile_editor_screen.dart'; // 🆕 NEW EDITOR
import 'onboarding/whats_new_screen.dart';
import 'shared/update_history_screen.dart';
import '../widgets/cross_world_overview_card.dart';
import '../widgets/mitnahme/mitnahme_karte.dart';
import '../widgets/wb/wb_tabs.dart';
import 'gespeichert/gespeichert_screen.dart';
import 'onboarding/konto_wahl_screen.dart';
import 'settings/push_preferences_screen.dart';
import 'shared/blocked_people_screen.dart';
import 'shared/global_bookmarks_screen.dart';
import 'shared/noch_nicht_gesendet_screen.dart';
import 'shared/notification_center_screen.dart';
import 'wissen/lernkarten_screen.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../widgets/wb/wb_emoji_icon.dart';
import '../services/wb_gender_store.dart';
import '../widgets/live/wb_call_avatar.dart';
import '../widgets/wb/wb_remote_picture.dart';
import '../widgets/admin_dashboard_button.dart';
import '../widgets/wb/wb_modul_intro.dart';

/// The parts of the page, in the order of its tabs.
enum EinstellungsTeil {
  profil('Profil'),
  nachrichten('Nachrichten'),
  gemerktes('Gemerktes'),
  app('App'),
  konto('Konto');

  const EinstellungsTeil(this.titel);
  final String titel;
}

/// "Profil und Einstellungen": the one place for the own profile,
/// notifications, saved things, the app itself and the account.
class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key, this.teil = EinstellungsTeil.profil});

  /// Part shown first.
  final EinstellungsTeil teil;

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  final StorageService _storageService = StorageService();

  MaterieProfile? _materieProfile;
  EnergieProfile? _energieProfile;

  bool _isLoading = true;
  bool _isUploadingAvatar = false;
  String? _avatarUrl;
  Future<String?> _anfrage = ProfileSyncService.openClaim();

  /// Mappt technische Avatar-Upload-Errors auf nutzerfreundliche deutsche Texte.
  String _avatarErrorMessage(Object e) {
    final s = e.toString().toLowerCase();
    if (s.contains('socket') ||
        s.contains('failed host lookup') ||
        s.contains('network')) {
      return '📡 Keine Internet-Verbindung — bitte WLAN/Mobilfunk prüfen.';
    }
    if (s.contains('timeout') || s.contains('timed out')) {
      return '⏱️ Upload-Timeout — bitte später erneut versuchen.';
    }
    if (s.contains('413') || s.contains('too large')) {
      return '📏 Bild zu groß — bitte ein kleineres wählen (max 5 MB).';
    }
    if (s.contains('401') || s.contains('unauthorized')) {
      return '🔒 Nicht angemeldet — bitte App neu starten und einloggen.';
    }
    return '⚠️ Upload fehlgeschlagen — bitte später erneut versuchen.';
  }

  @override
  void initState() {
    super.initState();
    _loadProfiles();
  }

  Future<void> _loadProfiles() async {
    _anfrage = ProfileSyncService.openClaim();
    setState(() => _isLoading = true);

    try {
      final materieProfile = _storageService.getMaterieProfile();
      final energieProfile = _storageService.getEnergieProfile();

      setState(() {
        _materieProfile = materieProfile;
        _energieProfile = energieProfile;
        _avatarUrl = energieProfile?.avatarUrl;
        _isLoading = false;
      });
    } catch (e) {
      // 2026-06-07: Sichtbarer roter SnackBar mit Retry statt nur "loading=false"
      // (Spinner haengt sonst optisch im Hintergrund weiter, weil das Profil
      // nicht angezeigt werden kann).
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
                'Profil konnte nicht geladen werden. Bitte erneut versuchen.'),
            backgroundColor: meldungFehler,
            duration: const Duration(seconds: 6),
            action: SnackBarAction(
              label: 'Erneut versuchen',
              textColor: Colors.white,
              onPressed: _loadProfiles,
            ),
          ),
        );
      }
    }
  }

  /// Keeps a new picture on the phone too. Without it the sync at the next
  /// start would send the old one again.
  Future<void> _keepAvatar(String url) async {
    final profile = _storageService.getEnergieProfile();
    if (profile != null) {
      await UnifiedProfileService.instance
          .save(profile.copyWith(avatarUrl: url));
    }
    if (mounted) await _loadProfiles();
    if (mounted) setState(() => _avatarUrl = url);
  }

  /// The own picture, or the chosen symbol without one.
  Widget _profilePicture(String emoji) {
    final symbol = WBEmojiIcon(emoji, size: 28);
    final url = remoteAvatarUrlOrNull(_avatarUrl);
    if (url == null) return symbol;
    return ClipOval(
      child: Image(
        image: wbNetworkImage(url),
        width: 56,
        height: 56,
        fit: BoxFit.cover,
        semanticLabel: 'Dein Profilbild',
        errorBuilder: (_, __, ___) => symbol,
      ),
    );
  }

  /// Materie-Profil bearbeiten
  Future<void> _editMaterieProfile() async {
    HapticService.selectionClick();

    if (!mounted) return;
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfileEditorScreen(
          world: 'materie',
        ),
      ),
    );

    if (result == true) {
      await _loadProfiles();

      // Without internet the editor has already said where it was saved.
      if (mounted && ProfileSyncService.lastSaveReached) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Materie-Profil aktualisiert'),
            backgroundColor: meldungErfolg,
          ),
        );
      }
    }
  }

  /// Profil bearbeiten — öffnet unified Energie-Editor (Spirit-Daten + Username)
  Future<void> _editEnergieProfile() async {
    HapticService.selectionClick();

    if (!mounted) return;
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfileEditorScreen(
          world: 'energie',
        ),
      ),
    );

    if (result == true) {
      await _loadProfiles();

      // Without internet the editor has already said where it was saved.
      if (mounted && ProfileSyncService.lastSaveReached) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profil aktualisiert'),
            backgroundColor: Color(0xFF7C4DFF),
          ),
        );
      }
    }
  }

  /// Materie-Profil löschen mit Bestätigung
  Future<void> _deleteMaterieProfile() async {
    HapticService.selectionClick();

    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => WBAlertDialog(
        title: const Text('Materie-Profil löschen?'),
        content: const Text(
          'Das Profil wird nur von diesem Handy entfernt. Dein Konto bleibt '
          'auf dem Server und kann beim nächsten Start wieder hier sein.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Löschen'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _storageService.deleteMaterieProfile();
      await _loadProfiles();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Materie-Profil gelöscht'),
            backgroundColor: meldungFehler,
          ),
        );
      }
    }
  }

  /// Energie-Profil löschen mit Bestätigung
  Future<void> _deleteEnergieProfile() async {
    HapticService.selectionClick();

    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => WBAlertDialog(
        title: const Text('Energie-Profil löschen?'),
        content: const Text(
          'Das Profil wird nur von diesem Handy entfernt. Dein Konto bleibt '
          'auf dem Server und kann beim nächsten Start wieder hier sein.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Löschen'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _storageService.deleteEnergieProfile();
      await _loadProfiles();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Energie-Profil gelöscht'),
            backgroundColor: meldungFehler,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      backgroundColor: const Color(0xFF000004),
      appBar: const WBGlassAppBar(
        title: 'Profil und Einstellungen',
        world: WBWorld.neutral,
      ),
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: WBBoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF0E0C0B),
                    Color(0xFF080706),
                    Color(0xFF000004)
                  ],
                ),
              ),
            ),
          ),
          const Positioned.fill(child: IgnorePointer(child: WBVignette())),
          _isLoading
              ? const WBLoading()
              : WBTabbedView(
                  world: WBWorld.neutral,
                  start: widget.teil.index,
                  labels: [for (final t in EinstellungsTeil.values) t.titel],
                  pages: [
                    for (final t in EinstellungsTeil.values) _teil(t),
                  ],
                ),
        ],
      ),
    );
  }

  Widget _teil(EinstellungsTeil t) {
    if (t == EinstellungsTeil.nachrichten) {
      return ResponsiveWebContainer(
        variant: WebContainerVariant.compact,
        child: PushEinstellungen(oben: _nachrichten()),
      );
    }
    return ResponsiveWebContainer(
      variant: WebContainerVariant.compact,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            16, 16, 16, 32 + MediaQuery.paddingOf(context).bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: switch (t) {
            EinstellungsTeil.gemerktes => _gemerktes(),
            EinstellungsTeil.app => _app(),
            EinstellungsTeil.konto => _konto(),
            _ => _profil(),
          },
        ),
      ),
    );
  }

  Widget _weg(IconData icon, String label, String sub, Widget seite) =>
      WBLinkRow(
        accent: const Color(0xFFEBBE3A),
        link: WBTodayLink(
          icon: icon,
          label: label,
          sub: sub,
          onTap: () => Navigator.push<void>(
              context, MaterialPageRoute(builder: (_) => seite)),
        ),
      );

  List<Widget> _nachrichten() => [
        _weg(
            Icons.notifications_none_rounded,
            'Nachrichten für dich',
            'Alles, was bei dir angekommen ist',
            const NotificationCenterScreen()),
        _weg(
            Icons.schedule_rounded,
            'Noch nicht gesendet',
            'Was ohne Internet geschrieben wurde',
            const NochNichtGesendetScreen()),
        const SizedBox(height: 12),
      ];

  List<Widget> _gemerktes() => [
        _buildSectionHeader('Gespeichert', const Color(0xFFEBBE3A)),
        const SizedBox(height: 12),
        _weg(Icons.bookmarks_rounded, 'Alles Gespeicherte',
            'Aus allen vier Welten, mit Suche', const GespeichertScreen()),
        _weg(Icons.school_outlined, 'Lernkarten',
            'Fragen, die du dir gemerkt hast', const LernkartenScreen()),
        _weg(
            Icons.history_rounded,
            'Zuletzt gelesen',
            'Bücher und Wissen, die du geöffnet hast',
            const GlobalBookmarksScreen()),
        const SizedBox(height: 32),
        _buildSectionHeader('Neues Handy', const Color(0xFFEBBE3A)),
        const SizedBox(height: 4),
        const MitnahmeEinstellung(),
      ];

  List<Widget> _app() => [
        _buildSectionHeader('Vibration', Colors.orange),
        const SizedBox(height: 12),
        _buildHapticFeedbackCard(),
        const SizedBox(height: 32),
        _buildSectionHeader('Einführungen', const Color(0xFFE7C77A)),
        const SizedBox(height: 12),
        _rahmen(const ModulIntrosResetTile()),
        const SizedBox(height: 32),
        _buildSectionHeader('Neuigkeiten', const Color(0xFFEBBE3A)),
        const SizedBox(height: 12),
        WBLinkRow(
          accent: const Color(0xFFEBBE3A),
          link: WBTodayLink(
            icon: Icons.auto_awesome_rounded,
            label: 'Was ist neu',
            sub: 'Das letzte Update in einfachen Worten',
            onTap: () => Navigator.push<void>(
              context,
              MaterialPageRoute(builder: (_) => const WhatsNewScreen()),
            ),
          ),
        ),
        WBLinkRow(
          accent: const Color(0xFFEBBE3A),
          link: WBTodayLink(
            icon: Icons.history_rounded,
            label: 'Update-Verlauf',
            sub: 'Alle bisherigen Updates',
            onTap: () => Navigator.push<void>(
              context,
              MaterialPageRoute(builder: (_) => const UpdateHistoryScreen()),
            ),
          ),
        ),
      ];

  List<Widget> _konto() => [
        _buildSectionHeader('Konto', Colors.redAccent),
        const SizedBox(height: 12),
        _buildAccountCard(),
        const SizedBox(height: 32),
        _buildSectionHeader('Privatsphäre', const Color(0xFF00E9BB)),
        const SizedBox(height: 12),
        const _PrivacyModeCard(),
        WBLinkRow(
          accent: const Color(0xFF00E9BB),
          link: WBTodayLink(
            icon: Icons.block,
            label: 'Blockierte Personen',
            sub: 'Ansehen und wieder aufheben',
            onTap: () => Navigator.push<void>(
              context,
              MaterialPageRoute(builder: (_) => const BlockedPeopleScreen()),
            ),
          ),
        ),

        const SizedBox(height: 32),
        _buildSectionHeader('Neu beginnen', const Color(0xFFE7C77A)),
        const SizedBox(height: 12),
        _rahmen(_neuBeginnen()),
        const SizedBox(height: 32),

        // DATENSCHUTZ-HINWEIS
        _buildPrivacyNotice(),
      ];

  List<Widget> _profil() => [
        // Staff only: entry to the admin area.
        const AdminProfileEntry(),

        // UNIFIED PROFIL SEKTION (eine Karte für alle 4 Welten)
        _buildSectionHeader('Mein Profil', const Color(0xFF7C4DFF)),
        const SizedBox(height: 12),

        if (_energieProfile != null && _energieProfile!.isValid)
          _buildUnifiedProfileCard()
        else if (_materieProfile != null && _materieProfile!.isValid)
          _buildUnifiedProfileCard()
        else
          _buildEmptyProfileCard(
            worldName: 'Profil',
            worldColor: const Color(0xFF7C4DFF),
            onCreateTap: _editEnergieProfile,
          ),
        if (_energieProfile == null && _materieProfile == null) _altesKonto(),

        const SizedBox(height: 32),

        // Figur im Livestream passend zum Geschlecht
        _buildSectionHeader('Figur im Livestream', const Color(0xFFFFB84A)),
        const SizedBox(height: 12),
        const _GenderCard(),

        const SizedBox(height: 32),

        // A2: CROSS-WORLD-UEBERSICHT
        _buildSectionHeader('Welten-Fortschritt', Colors.amber),
        const SizedBox(height: 12),
        const CrossWorldOverviewCard(),
        WBLinkRow(
          accent: Colors.amber,
          link: WBTodayLink(
            icon: Icons.emoji_events_outlined,
            label: 'Alle Welten zusammen',
            sub: 'Stufe, Erfolge und Gelesenes',
            onTap: () => Navigator.pushNamed(context, '/global_profile'),
          ),
        ),
        for (final w in const [
          WBWorld.materie,
          WBWorld.energie,
          WBWorld.vorhang,
          WBWorld.ursprung,
        ])
          WBLinkRow(
            accent: context.wb.palette(w).primary,
            link: WBTodayLink(
              icon: Icons.insights_rounded,
              label: w.name[0].toUpperCase() + w.name.substring(1),
              sub: 'Stufe, Beiträge und Tage in Folge',
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                  builder: (_) => StatsDashboardScreen(world: w.name),
                ),
              ),
            ),
          ),

        const SizedBox(height: 32),
        _buildSectionHeader('Erfolge', const Color(0xFFE7C77A)),
        const SizedBox(height: 12),
        _rahmen(_erfolge()),
      ];

  Widget _rahmen(Widget child) => Container(
        decoration: WBBoxDecoration(
          color: const Color(0xFF14110F),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0x40E7C77A)),
        ),
        child: Material(type: MaterialType.transparency, child: child),
      );

  /// The way back to an account of another phone, or the state of the request.
  Widget _altesKonto() => FutureBuilder<String?>(
        future: _anfrage,
        builder: (context, snap) {
          final name = snap.data;
          return Padding(
            padding: const EdgeInsets.only(top: 8),
            child: WBLinkRow(
              accent: const Color(0xFFEBBE3A),
              link: WBTodayLink(
                icon: name == null
                    ? Icons.person_search_rounded
                    : Icons.schedule_rounded,
                label: name == null
                    ? 'Ich habe schon ein Konto'
                    : 'Deine Anfrage ist beim Team',
                sub: name == null
                    ? 'Von einem anderen Handy oder von früher'
                    : 'Konto „$name“. Antippen, um nachzusehen',
                onTap: () async {
                  await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                        builder: (_) => KontoFindenScreen(angefragt: name)),
                  );
                  if (mounted) await _loadProfiles();
                },
              ),
            ),
          );
        },
      );

  Widget _erfolge() => ListTile(
        leading: const Icon(Icons.emoji_events, color: Color(0xFFE7C77A)),
        title: const Text('Erfolge',
            style: TextStyle(color: Colors.white, fontSize: 14)),
        subtitle: const Text('Alle Erfolge und wie weit du bist.',
            style: TextStyle(color: Colors.white60, fontSize: 14)),
        trailing: const Icon(Icons.chevron_right, color: Colors.white38),
        onTap: () => Navigator.push<void>(context,
            MaterialPageRoute(builder: (_) => const AchievementsScreen())),
      );

  Widget _neuBeginnen() => ListTile(
        leading:
            const Icon(Icons.restart_alt_rounded, color: Colors.orangeAccent),
        title: const Text('Neu beginnen',
            style: TextStyle(color: Colors.white, fontSize: 14)),
        subtitle: const Text(
            'Deine Einträge in dieser App auf dem Gerät löschen.',
            style: TextStyle(color: Colors.white60, fontSize: 14)),
        trailing: const Icon(Icons.chevron_right, color: Colors.white38),
        onTap: () => Navigator.push<void>(context,
            MaterialPageRoute(builder: (_) => const CosmicResetRitualScreen())),
      );

  /// v117: Konto-Verwaltung -- Einspruch gegen Sperre + Selbst-Loeschung.
  Widget _buildAccountCard() {
    return Container(
      decoration: WBBoxDecoration(
        color: const Color(0xFF14110F),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.redAccent.withValues(alpha: 0.25)),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(children: [
          ListTile(
            leading:
                const Icon(Icons.gavel_rounded, color: Colors.orangeAccent),
            title: const Text('Einspruch gegen Sperre',
                style: TextStyle(color: Colors.white, fontSize: 14)),
            subtitle: const Text(
                'Wenn du gesperrt wurdest, kannst du hier Einspruch einlegen.',
                style: TextStyle(color: Colors.white60, fontSize: 14)),
            trailing: const Icon(Icons.chevron_right, color: Colors.white38),
            onTap: _showAppealDialog,
          ),
          const Divider(height: 1, color: Colors.white10),
          ListTile(
            leading: const Icon(Icons.delete_forever_rounded,
                color: Colors.redAccent),
            title: const Text('Konto-Löschung beantragen',
                style: TextStyle(color: Colors.white, fontSize: 14)),
            subtitle: const Text(
                'Ein Admin prüft und löscht dein Konto endgültig.',
                style: TextStyle(color: Colors.white60, fontSize: 14)),
            trailing: const Icon(Icons.chevron_right, color: Colors.white38),
            onTap: _showSelfDeleteDialog,
          ),
        ]),
      ),
    );
  }

  Future<void> _showAppealDialog() async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        backgroundColor: const Color(0xFF14110F),
        title: const Text('Einspruch einlegen',
            style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: ctrl,
          maxLines: 4,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Beschreibe, warum die Sperre aufgehoben werden soll...',
            hintStyle: TextStyle(color: Colors.white60),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Abbrechen')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Senden',
                  style: TextStyle(color: Colors.orangeAccent))),
        ],
      ),
    );
    if (ok != true) return;
    final uid = UnifiedProfileService.instance.userId;
    if (uid == null) return;
    final sent = await AccountService.instance.submitAppeal(
      userId: uid,
      username: UnifiedProfileService.instance.username,
      message: ctrl.text.trim(),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(sent
          ? 'Einspruch gesendet. Ein Admin prüft ihn.'
          : 'Senden fehlgeschlagen.'),
    ));
  }

  Future<void> _showSelfDeleteDialog() async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        backgroundColor: const Color(0xFF14110F),
        title:
            const Text('Konto-Löschung', style: TextStyle(color: Colors.white)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Dein Antrag geht an einen Admin. Erst wenn er ihn bestätigt, '
                'wird dein Konto endgültig gelöscht.',
                style: TextStyle(color: Colors.white60, fontSize: 14),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: WBBoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                  border:
                      Border.all(color: Colors.amber.withValues(alpha: 0.3)),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Icon(Icons.privacy_tip_rounded,
                          color: Colors.amber, size: 14),
                      SizedBox(width: 6),
                      Text('Was dann passiert',
                          style: TextStyle(
                              color: Colors.amber,
                              fontWeight: FontWeight.w700,
                              fontSize: 14)),
                    ]),
                    SizedBox(height: 6),
                    Text(
                      'Dein Profil mit allen Angaben wird vom Server gelöscht. '
                      'Damit sich niemand mit denselben Daten neu anmeldet, '
                      'bleiben Benutzername, Name, Geburtsdatum und '
                      'Geburtsort auf einer Sperrliste, dazu ein Vermerk über '
                      'die Löschung. Die Kopie deiner gemerkten Sachen wird '
                      'ebenfalls gelöscht. Was auf diesem Gerät liegt, löschst du '
                      'mit der App.',
                      style: TextStyle(
                          color: Colors.white70, fontSize: 14, height: 1.4),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                maxLines: 2,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Grund (optional)',
                  hintStyle: TextStyle(color: Colors.white60),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Abbrechen')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Löschung beantragen',
                  style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
    if (ok != true) return;
    final ups = UnifiedProfileService.instance;
    if (ups.userId == null) return;
    final sent = await AccountService.instance.requestSelfDeletion(
      userId: ups.userId!,
      username: ups.username,
      fullName: ups.displayName,
      birthDate: ups.birthDate?.toIso8601String().split('T').first,
      birthPlace: ups.birthPlace,
      message: ctrl.text.trim(),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content:
          Text(sent ? 'Löschungs-Antrag gesendet.' : 'Senden fehlgeschlagen.'),
    ));
  }

  /// Section-Header mit Gradient-Bar
  Widget _buildSectionHeader(String title, Color color) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 24,
          decoration: WBBoxDecoration(
            gradient: LinearGradient(
              colors: [color, color.withValues(alpha: 0.3)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  /// Unified Profil Card — zeigt EnergieProfile (mit Geburtsdaten) bevorzugt,
  /// fällt auf MaterieProfile zurück wenn EnergieProfile nicht existiert.
  Widget _buildUnifiedProfileCard() {
    final dateFormat = DateFormat('dd.MM.yyyy');
    // EnergieProfile ist primary; MaterieProfile als Fallback für username
    final hasEnergie = _energieProfile != null && _energieProfile!.isValid;
    final displayName = hasEnergie
        ? _energieProfile!.displayName
        : (_materieProfile?.displayName ?? '');
    final username = hasEnergie
        ? _energieProfile!.username
        : (_materieProfile?.username ?? '');
    final avatarEmoji = hasEnergie
        ? (_energieProfile!.avatarEmoji ?? '👤')
        : (_materieProfile?.avatarEmoji ?? '👤');

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: WBBoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF7C4DFF).withValues(alpha: 0.12),
            const Color(0xFFEBBE3A).withValues(alpha: 0.06),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF7C4DFF).withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar + Name
          Row(
            children: [
              GestureDetector(
                onTap: _isUploadingAvatar
                    ? null
                    : () async {
                        final source =
                            await AvatarUploadService.showImageSourceDialog(
                                context);
                        if (source == null || !mounted) return;
                        final avatarService = AvatarUploadService();
                        final file = source == ImageSource.gallery
                            ? await avatarService.pickImageFromGallery()
                            : await avatarService.pickImageFromCamera();
                        if (file == null || !mounted) return;
                        setState(() => _isUploadingAvatar = true);
                        try {
                          final userId = supabase.auth.currentUser?.id ??
                              _energieProfile?.userId ??
                              _materieProfile?.userId ??
                              'anonymous';
                          final url =
                              await avatarService.uploadAvatar(file, userId);
                          if (url != null) await _keepAvatar(url);
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(url != null
                                ? '✅ Profilbild gespeichert'
                                : '⚠️ Upload fehlgeschlagen'),
                            backgroundColor:
                                url != null ? Colors.green : Colors.orange,
                          ));
                        } catch (e) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(_avatarErrorMessage(e)),
                            backgroundColor: meldungFehler,
                          ));
                        } finally {
                          if (mounted) {
                            setState(() => _isUploadingAvatar = false);
                          }
                        }
                      },
                child: Stack(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF7C4DFF), Color(0xFFEBBE3A)],
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: const Color(0xFF7C4DFF), width: 2),
                      ),
                      child: Center(
                        child: _isUploadingAvatar
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    valueColor:
                                        AlwaysStoppedAnimation(Colors.white)),
                              )
                            : _profilePicture(avatarEmoji),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF7C4DFF),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Icon(
                          _isUploadingAvatar
                              ? Icons.hourglass_top
                              : Icons.camera_alt,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '@$username',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.6),
                      ),
                    ),
                    if (hasEnergie) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Spirit-Profil aktiv',
                        style: TextStyle(
                          fontSize: 14,
                          color: const Color(0xFF7C4DFF).withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),

          // Geburtsdaten (nur wenn EnergieProfile vorhanden)
          if (hasEnergie) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: WBBoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoRow(
                    'Geburtsdatum',
                    _energieProfile!.birthDateKnown
                        ? dateFormat.format(_energieProfile!.birthDate)
                        : 'Nicht angegeben',
                  ),
                  if (_energieProfile!.birthTime != null) ...[
                    const SizedBox(height: 8),
                    _buildInfoRow('Geburtszeit', _energieProfile!.birthTime!),
                  ],
                  const SizedBox(height: 8),
                  _buildInfoRow('Geburtsort', _energieProfile!.birthPlace),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Aktionen
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _editEnergieProfile,
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text('Bearbeiten'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF7C4DFF),
                    side: const BorderSide(color: Color(0xFF7C4DFF)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _deleteUnifiedProfile,
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Entfernen'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Unified Profil (beide Profile) von diesem Handy entfernen. Gelöscht
  /// wird das Konto nur über den Antrag (_showSelfDeleteDialog).
  Future<void> _deleteUnifiedProfile() async {
    HapticService.selectionClick();
    if (!mounted) return;
    final choice = await showDialog<String>(
      context: context,
      builder: (context) => WBAlertDialog(
        title: const Text('Profil von diesem Handy entfernen?'),
        content: const Text(
          'Dein Profil wird nur hier entfernt. Dein Konto mit allen Angaben '
          'bleibt auf dem Server und kann beim nächsten Start wieder hier '
          'sein.\n\n'
          'Soll dein Konto ganz weg? Dann beantrage die Löschung.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Abbrechen'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 'account'),
            child: const Text('Konto löschen lassen'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, 'phone'),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Nur hier entfernen'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (choice == 'account') {
      await _showSelfDeleteDialog();
    } else if (choice == 'phone') {
      // The Tresor notebook of this person leaves the phone as well.
      final wer = supabase.auth.currentUser?.id;
      await TresorHeftService.instance.vorAbmelden();
      await TresorHeftService.instance.abmelden(wer);
      // So do the friendships and missed calls noted on this phone.
      await FriendAcceptLog.instance.clear(wer);
      await CallMissedBadge.instance.clear(wer);
      await _storageService.deleteEnergieProfile();
      await _storageService.deleteMaterieProfile();
      await WbGenderStore.clear();
      await _loadProfiles();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profil von diesem Handy entfernt'),
            backgroundColor: meldungFehler,
          ),
        );
      }
    }
  }

  /// Materie-Profil Card (Legacy — noch intern, aber nicht mehr im Layout)
  Widget _buildMaterieProfileCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: WBBoxDecoration(
        gradient: LinearGradient(
          colors: [
            WbDesign.materieBlue.withValues(alpha: 0.1),
            WbDesign.materieBlue.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: WbDesign.materieBlue.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar + Name (mit Upload-Funktion)
          Row(
            children: [
              GestureDetector(
                onTap: _isUploadingAvatar
                    ? null
                    : () async {
                        final source =
                            await AvatarUploadService.showImageSourceDialog(
                                context);
                        if (source == null || !mounted) return;

                        final avatarService = AvatarUploadService();
                        final file = source == ImageSource.gallery
                            ? await avatarService.pickImageFromGallery()
                            : await avatarService.pickImageFromCamera();
                        if (file == null || !mounted) return;

                        setState(() => _isUploadingAvatar = true);
                        try {
                          final userId = supabase.auth.currentUser?.id ??
                              _materieProfile?.userId ??
                              _energieProfile?.userId ??
                              'anonymous';
                          final url =
                              await avatarService.uploadAvatar(file, userId);
                          if (url != null) await _keepAvatar(url);
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(url != null
                                  ? '✅ Profilbild gespeichert'
                                  : '⚠️ Upload fehlgeschlagen — bitte später erneut versuchen'),
                              backgroundColor:
                                  url != null ? Colors.green : Colors.orange,
                              duration: const Duration(seconds: 3),
                            ),
                          );
                        } catch (e) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(_avatarErrorMessage(e)),
                              backgroundColor: meldungFehler,
                              duration: const Duration(seconds: 4),
                            ),
                          );
                        } finally {
                          if (mounted) {
                            setState(() => _isUploadingAvatar = false);
                          }
                        }
                      },
                child: Stack(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF2196F3), Color(0xFF00D3ED)],
                        ),
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: WbDesign.materieBlue, width: 2),
                      ),
                      child: Center(
                        child: _isUploadingAvatar
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  valueColor:
                                      AlwaysStoppedAnimation(Colors.white),
                                ),
                              )
                            : const Text(
                                '🔵',
                                style: TextStyle(fontSize: 28),
                              ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: WbDesign.materieBlue,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Icon(
                          _isUploadingAvatar
                              ? Icons.hourglass_top
                              : Icons.camera_alt,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _materieProfile!.displayName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '@${_materieProfile!.username}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Aktionen
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _editMaterieProfile,
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text('Bearbeiten'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: WbDesign.materieBlue,
                    side: const BorderSide(color: WbDesign.materieBlue),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _deleteMaterieProfile,
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Löschen'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Energie-Profil Card
  Widget _buildEnergieProfileCard() {
    final dateFormat = DateFormat('dd.MM.yyyy');

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: WBBoxDecoration(
        gradient: LinearGradient(
          colors: [
            WbDesign.energiePurple.withValues(alpha: 0.1),
            WbDesign.energiePurple.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: WbDesign.energiePurple.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar + Name (mit Upload-Funktion)
          Row(
            children: [
              GestureDetector(
                onTap: () async {
                  final source =
                      await AvatarUploadService.showImageSourceDialog(context);
                  if (source != null && mounted) {
                    final avatarService = AvatarUploadService();
                    final file = source == ImageSource.gallery
                        ? await avatarService.pickImageFromGallery()
                        : await avatarService.pickImageFromCamera();

                    if (file != null && mounted) {
                      // ✅ Upload avatar to server (Energie section)
                      final userId = supabase.auth.currentUser?.id ??
                          _energieProfile?.userId ??
                          _materieProfile?.userId ??
                          'anonymous';
                      final avatarSvc = AvatarUploadService();
                      final url = await avatarSvc.uploadAvatar(file, userId);
                      if (url != null) await _keepAvatar(url);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text(url != null
                                  ? '✅ Profilbild gespeichert'
                                  : '⚠️ Upload fehlgeschlagen')),
                        );
                      }
                    }
                  }
                },
                child: Stack(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFAD22C5), Color(0xFF6E39CD)],
                        ),
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: WbDesign.energiePurple, width: 2),
                      ),
                      child: const Center(
                        child: Text(
                          '🟣',
                          style: TextStyle(fontSize: 28),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: WbDesign.energiePurple,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _energieProfile!.displayName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '@${_energieProfile!.username}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Geburtsdaten
          Container(
            padding: const EdgeInsets.all(12),
            decoration: WBBoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow(
                  'Geburtsdatum',
                  _energieProfile!.birthDateKnown
                      ? dateFormat.format(_energieProfile!.birthDate)
                      : 'Nicht angegeben',
                ),
                if (_energieProfile!.birthTime != null) ...[
                  const SizedBox(height: 8),
                  _buildInfoRow(
                    'Geburtszeit',
                    _energieProfile!.birthTime!,
                  ),
                ],
                const SizedBox(height: 8),
                _buildInfoRow(
                  'Geburtsort',
                  _energieProfile!.birthPlace,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Aktionen
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _editEnergieProfile,
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text('Bearbeiten'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: WbDesign.energiePurple,
                    side: const BorderSide(color: WbDesign.energiePurple),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _deleteEnergieProfile,
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Löschen'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Info-Row (Label + Value)
  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.6),
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  /// Empty Profile Card (Profil erstellen)
  Widget _buildEmptyProfileCard({
    required String worldName,
    required Color worldColor,
    required VoidCallback onCreateTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: WBBoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: worldColor.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.person_add_outlined,
            size: 48,
            color: worldColor.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            worldName == 'Profil'
                ? 'Noch kein Profil'
                : 'Kein $worldName-Profil',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: worldColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Damit kannst du schreiben, anrufen und Punkte sammeln.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onCreateTap,
            icon: const Icon(Icons.add, size: 20),
            label: const Text('Profil erstellen'),
            style: FilledButton.styleFrom(
              backgroundColor: worldColor,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  /// Datenschutz-Hinweis
  Widget _buildPrivacyNotice() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.privacy_tip_outlined,
            color: Colors.white.withValues(alpha: 0.5),
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Datenschutz: was wo gespeichert wird',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                for (final (kopf, text) in datenschutzAbsaetze) ...[
                  const SizedBox(height: 12),
                  Text(
                    kopf,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    text,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withValues(alpha: 0.7),
                      height: 1.45,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 📳 Haptic Feedback Card (NEU)
  Widget _buildHapticFeedbackCard() {
    return FutureBuilder<bool>(
      future: HapticFeedbackService()
          .initialize()
          .then((_) => HapticFeedbackService().isEnabled),
      builder: (context, snapshot) {
        final isEnabled = snapshot.data ?? true;

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: WBBoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.orange.withValues(alpha: 0.1),
                Colors.orange.withValues(alpha: 0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.orange.withValues(alpha: 0.3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.vibration,
                      color: Colors.orange,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Vibration beim Tippen',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isEnabled
                              ? 'An: Du spürst, wenn du etwas antippst'
                              : 'Aus: keine Vibration',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: isEnabled,
                    onChanged: (value) async {
                      await HapticFeedbackService().setEnabled(value);
                      if (value) {
                        await HapticFeedbackService().success();
                      }
                      if (mounted) setState(() {}); // Rebuild to update UI
                    },
                    activeColor: Colors.orange,
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Feedback-Typ Beispiele
              Text(
                'Feedback-Typen:',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildHapticTestButton(
                    label: 'Leicht',
                    icon: Icons.touch_app,
                    color: Colors.green,
                    onTap: () => HapticFeedbackService().light(),
                  ),
                  _buildHapticTestButton(
                    label: 'Mittel',
                    icon: Icons.touch_app,
                    color: Colors.orange,
                    onTap: () => HapticFeedbackService().medium(),
                  ),
                  _buildHapticTestButton(
                    label: 'Stark',
                    icon: Icons.touch_app,
                    color: Colors.red,
                    onTap: () => HapticFeedbackService().heavy(),
                  ),
                  _buildHapticTestButton(
                    label: 'Erfolg',
                    icon: Icons.check_circle,
                    color: Colors.green,
                    onTap: () => HapticFeedbackService().success(),
                  ),
                  _buildHapticTestButton(
                    label: 'Fehler',
                    icon: Icons.error,
                    color: Colors.red,
                    onTap: () => HapticFeedbackService().error(),
                  ),
                  _buildHapticTestButton(
                    label: 'Warnung',
                    icon: Icons.warning,
                    color: Colors.orange,
                    onTap: () => HapticFeedbackService().warning(),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Info
              Container(
                padding: const EdgeInsets.all(12),
                decoration: WBBoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.white.withValues(alpha: 0.5),
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tippe auf einen Knopf, um die Vibration auszuprobieren',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Haptic Test Button Widget
  Widget _buildHapticTestButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: WBBoxDecoration(
          color: color.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: color.withValues(alpha: 0.5),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    // 🧹 PHASE B: Proper resource disposal
    super.dispose();
  }
}

// 🛡️ D3: Privacy-Mode-Toggle für OSINT-Tools-Calls über Worker-Proxy
class _PrivacyModeCard extends StatefulWidget {
  const _PrivacyModeCard();
  @override
  State<_PrivacyModeCard> createState() => _PrivacyModeCardState();
}

class _PrivacyModeCardState extends State<_PrivacyModeCard> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    PrivacyModeService.instance.load().then((_) {
      if (mounted) setState(() => _loading = false);
    });
    PrivacyModeService.instance.addListener(_onChange);
  }

  @override
  void dispose() {
    PrivacyModeService.instance.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const SizedBox(height: 70);
    }
    final enabled = PrivacyModeService.instance.enabled;
    return Container(
      decoration: WBBoxDecoration(
        color: const Color(0xFF161311),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color:
              const Color(0xFF00E9BB).withValues(alpha: enabled ? 0.4 : 0.12),
        ),
      ),
      child: Material(
          type: MaterialType.transparency,
          child: SwitchListTile(
            title: const Text('Anonym recherchieren',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w600)),
            subtitle: Text(
              enabled
                  ? 'An: Wo es geht, fragt unser Server für dich, etwa bei '
                      'Studien, Flügen, Reisewarnungen und Webarchiven. Die Quelle '
                      'sieht dann nicht die Adresse deines Geräts. Andere '
                      'Werkzeuge fragen weiter direkt.'
                  : 'Aus: Die Werkzeuge fragen die Quellen direkt ab.',
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6), fontSize: 14),
            ),
            value: enabled,
            activeColor: const Color(0xFF00E9BB),
            onChanged: (v) => PrivacyModeService.instance.setEnabled(v),
            secondary: Icon(
              enabled ? Icons.privacy_tip : Icons.privacy_tip_outlined,
              color: enabled ? const Color(0xFF00E9BB) : Colors.white38,
            ),
          )),
    );
  }
}

/// Gender for the statue figure people see in live rooms when there is no
/// profile picture. The gender stays on this phone; the room gets only the
/// figure number.
class _GenderCard extends StatefulWidget {
  const _GenderCard();
  @override
  State<_GenderCard> createState() => _GenderCardState();
}

class _GenderCardState extends State<_GenderCard> {
  WbGender? _gender;

  @override
  void initState() {
    super.initState();
    WbGenderStore.load().then((g) {
      if (mounted) setState(() => _gender = g);
    });
  }

  Future<void> _set(WbGender g) async {
    setState(() => _gender = g);
    try {
      await WbGenderStore.save(g);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content:
              Text('Konnte nicht gespeichert werden. Bitte erneut wählen.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = _gender;
    if (g == null) return const SizedBox(height: 70);
    return Container(
      decoration: WBBoxDecoration(
        color: const Color(0xFF161311),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x33FFB84A)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      // The rows paint their ripples on this, not below the box.
      child: Material(
          type: MaterialType.transparency,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipOval(
                    child: WBRemotePicture(
                      wbCallAvatarAsset('vorhang', '', g),
                      width: 64,
                      height: 64,
                      fallback: const SizedBox(width: 64, height: 64),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Ohne Profilbild zeigt der Livestream eine Steinfigur, '
                      'passend zu deiner Wahl. Die anderen sehen die Figur und '
                      'damit, ob sie männlich, weiblich oder divers ist. '
                      'Gespeichert wird die Angabe nur auf diesem Handy. Bei '
                      '„Keine Angabe“ sehen alle eine neutrale Figur.',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 14,
                          height: 1.35),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              for (final option in WbGender.values)
                RadioListTile<WbGender>(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  value: option,
                  groupValue: g,
                  activeColor: const Color(0xFFFFB84A),
                  title: Text(option.label,
                      style:
                          const TextStyle(color: Colors.white, fontSize: 15)),
                  subtitle: option == WbGender.diverse
                      ? Text('Figur mit Zügen von beiden',
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.55),
                              fontSize: 13))
                      : null,
                  onChanged: (v) {
                    if (v != null) _set(v);
                  },
                ),
            ],
          )),
    );
  }
}
