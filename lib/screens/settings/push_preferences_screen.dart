import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import '../../config/wb_design.dart';
import '../../services/push_notification_manager.dart';
import '../../services/push_preferences_service.dart';
import '../../services/raunacht_tagebuch.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/cinematic/wb_vignette.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../widgets/wb/wb_emoji_icon.dart';
import '../shared/notification_center_screen.dart';

/// 🔔 Push Preferences Screen
///
/// User kann pro Notification-Typ entscheiden welche er bekommt.
/// Filter wird im PushNotificationManager._showLocal angewandt — die
/// Items bleiben in der notifications-Tabelle für das In-App-Center,
/// aber die OS-Push wird unterdrückt.
///
/// Design-Stil passend zum Home-Bereich (dunkel, glassmorphic, welt-
/// neutraler Cyan-Akzent für System-Settings).
class PushPreferencesScreen extends StatefulWidget {
  const PushPreferencesScreen({super.key});

  @override
  State<PushPreferencesScreen> createState() => _PushPreferencesScreenState();
}

class _PushPreferencesScreenState extends State<PushPreferencesScreen> {
  final _prefs = PushPreferencesService.instance;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await _prefs.init();
    if (mounted) setState(() => _loading = false);
  }

  /// The daily reminder is planned on the device, so it has to follow both its
  /// own switch and the main switch.
  Future<void> _planDailyTarot() => _prefs.isMasterEnabled && _prefs.dailyTarot
      ? PushNotificationManager.instance.scheduleDailyTarot()
      : PushNotificationManager.instance.cancelDailyTarot();

  Future<void> _toggleAndRefresh(Future<void> Function() action) async {
    await action();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      backgroundColor: const Color(0xFF000004),
      appBar: WBGlassAppBar(
        title: 'Benachrichtigungen',
        world: WBWorld.neutral,
        actions: [
          TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const NotificationCenterScreen(),
              ),
            ),
            child: const Text('Nachrichten'),
          ),
        ],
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
          _loading
              ? const WBLoading()
              : ListView(
                  padding: const EdgeInsets.all(WbDesign.space16),
                  children: [
                    _buildMasterCard(),
                    const SizedBox(height: WbDesign.space20),
                    _buildSection(
                      icon: Icons.chat_bubble_outline,
                      title: 'Chat und Erwähnungen',
                      children: [
                        _buildToggle(
                          icon: '💬',
                          title: 'Chat-Nachrichten',
                          subtitle: 'Neue Nachrichten in Räumen',
                          value: _prefs.chat,
                          onChanged: (v) =>
                              _toggleAndRefresh(() => _prefs.setChat(v)),
                        ),
                        _buildToggle(
                          icon: '📣',
                          title: 'Erwähnungen',
                          subtitle: 'Wenn dich jemand mit @Name erwähnt',
                          value: _prefs.mention,
                          onChanged: (v) =>
                              _toggleAndRefresh(() => _prefs.setMention(v)),
                        ),
                        _buildToggle(
                          icon: '↩️',
                          title: 'Antworten',
                          subtitle: 'Antworten auf deine Nachrichten',
                          value: _prefs.reply,
                          onChanged: (v) =>
                              _toggleAndRefresh(() => _prefs.setReply(v)),
                        ),
                      ],
                    ),
                    _buildSection(
                      icon: Icons.favorite_border,
                      title: 'Gemeinschaft',
                      children: [
                        _buildToggle(
                          icon: '❤️',
                          title: 'Gefällt mir',
                          subtitle: 'Wenn jemand deinen Beitrag mag',
                          value: _prefs.like,
                          onChanged: (v) =>
                              _toggleAndRefresh(() => _prefs.setLike(v)),
                        ),
                        _buildToggle(
                          icon: '💬',
                          title: 'Kommentare',
                          subtitle: 'Wenn jemand deinen Beitrag kommentiert',
                          value: _prefs.comment,
                          onChanged: (v) =>
                              _toggleAndRefresh(() => _prefs.setComment(v)),
                        ),
                        _buildToggle(
                          icon: '👤',
                          title: 'Jemand folgt dir',
                          subtitle: 'Wenn jemand deine Beiträge abonniert',
                          value: _prefs.follow,
                          onChanged: (v) =>
                              _toggleAndRefresh(() => _prefs.setFollow(v)),
                        ),
                      ],
                    ),
                    _buildSection(
                      icon: Icons.auto_stories_outlined,
                      title: 'Neu in der Bibliothek',
                      children: [
                        _buildToggle(
                          icon: '📖',
                          title: 'Neues Buch',
                          subtitle: 'Wenn ein ganzes Buch dazukommt',
                          value: _prefs.neues('neu_buch'),
                          onChanged: (v) => _toggleAndRefresh(
                              () => _prefs.setNeues('neu_buch', v)),
                        ),
                        _buildToggle(
                          icon: '🗂️',
                          title: 'Neue Akte',
                          subtitle: 'Wenn eine Akte dazukommt',
                          value: _prefs.neues('neu_akte'),
                          onChanged: (v) => _toggleAndRefresh(
                              () => _prefs.setNeues('neu_akte', v)),
                        ),
                        _buildToggle(
                          icon: '📍',
                          title: 'Neuer Ort',
                          subtitle: 'Wenn ein Ort auf der Karte dazukommt',
                          value: _prefs.neues('neu_ort'),
                          onChanged: (v) => _toggleAndRefresh(
                              () => _prefs.setNeues('neu_ort', v)),
                        ),
                        _buildToggle(
                          icon: '🎬',
                          title: 'Neues Video',
                          subtitle: 'Wenn ein Video in die Mediathek kommt',
                          value: _prefs.neues('neu_video'),
                          onChanged: (v) => _toggleAndRefresh(
                              () => _prefs.setNeues('neu_video', v)),
                        ),
                        _buildToggle(
                          icon: '📅',
                          title: 'Einmal am Tag gesammelt',
                          subtitle: _prefs.neuesGesammelt
                              ? 'An: höchstens eine Meldung am Tag für alles '
                                  'Neue'
                              : 'Aus: für jede Art von Neuem eine eigene '
                                  'Meldung',
                          value: _prefs.neuesGesammelt,
                          onChanged: (v) => _toggleAndRefresh(
                              () => _prefs.setNeuesGesammelt(v)),
                        ),
                      ],
                    ),
                    _buildSection(
                      icon: Icons.article_outlined,
                      title: 'Artikel und Hinweise',
                      children: [
                        _buildToggle(
                          icon: '📰',
                          title: 'Neue Artikel',
                          subtitle: 'In abonnierten Welten',
                          value: _prefs.article,
                          onChanged: (v) =>
                              _toggleAndRefresh(() => _prefs.setArticle(v)),
                        ),
                        _buildToggle(
                          icon: '🏆',
                          title: 'Erfolge und Hinweise',
                          subtitle: 'Belohnungen, Updates, wichtige Hinweise',
                          value: _prefs.system,
                          onChanged: (v) =>
                              _toggleAndRefresh(() => _prefs.setSystem(v)),
                        ),
                        _buildToggle(
                          icon: '🔮',
                          title: 'Tägliche Tarot-Karte',
                          subtitle: 'Einmal am Tag eine Erinnerung',
                          value: _prefs.dailyTarot,
                          onChanged: (v) => _toggleAndRefresh(() async {
                            await _prefs.setDailyTarot(v);
                            await _planDailyTarot();
                          }),
                        ),
                      ],
                    ),
                    const SizedBox(height: WbDesign.space24),
                    _buildHint(),
                    TextButton(
                      onPressed: PushNotificationManager.instance.showTest,
                      child: const Text('Benachrichtigung ausprobieren'),
                    ),
                    const SizedBox(height: WbDesign.space40),
                  ],
                ),
        ],
      ),
    );
  }

  Widget _buildMasterCard() {
    return Container(
      padding: const EdgeInsets.all(WbDesign.space16),
      decoration: WBBoxDecoration(
        gradient: WbDesign.updateAccent,
        borderRadius: BorderRadius.circular(WbDesign.radiusLarge),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00E5FF).withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: WBBoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(WbDesign.radiusMedium),
            ),
            child: const Icon(
              Icons.notifications_active,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: WbDesign.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Alle Benachrichtigungen',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _prefs.isMasterEnabled
                      ? 'An: Du wirst benachrichtigt'
                      : 'Aus: Du wirst nicht benachrichtigt',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: _prefs.isMasterEnabled,
            onChanged: (v) => _toggleAndRefresh(() async {
              await _prefs.setMaster(v);
              await _planDailyTarot();
              await RaunachtErinnerung.plane();
            }),
            activeColor: Colors.white,
            activeTrackColor: Colors.white.withValues(alpha: 0.3),
            inactiveThumbColor: Colors.white.withValues(alpha: 0.6),
            inactiveTrackColor: Colors.white.withValues(alpha: 0.15),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.only(top: WbDesign.space12),
      padding: const EdgeInsets.symmetric(
        horizontal: WbDesign.space16,
        vertical: WbDesign.space8,
      ),
      decoration: WBBoxDecoration(
        color: const Color(0xFF151210),
        borderRadius: BorderRadius.circular(WbDesign.radiusCard),
        border: Border.all(color: WbDesign.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: WbDesign.space12),
            child: Row(
              children: [
                Icon(icon, color: WbDesign.energiePurpleLight, size: 18),
                const SizedBox(width: WbDesign.space8),
                Text(
                  title,
                  style: TextStyle(
                    color: WbDesign.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildToggle({
    required String icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final isMasterDisabled = !_prefs.isMasterEnabled;
    return Opacity(
      opacity: isMasterDisabled ? 0.4 : 1.0,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: WbDesign.space8),
        child: Row(
          children: [
            WBEmojiIcon(icon, size: 22),
            const SizedBox(width: WbDesign.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: WbDesign.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: WbDesign.textTertiary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: value && _prefs.isMasterEnabled,
              onChanged: isMasterDisabled ? null : onChanged,
              activeColor: WbDesign.energiePurpleLight,
              activeTrackColor: WbDesign.energiePurple.withValues(alpha: 0.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHint() {
    return Container(
      padding: const EdgeInsets.all(WbDesign.space12),
      decoration: WBBoxDecoration(
        color: const Color(0xFF00E5FF).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(WbDesign.radiusMedium),
        border:
            Border.all(color: const Color(0xFF00E5FF).withValues(alpha: 0.20)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: Color(0xFF00E5FF), size: 18),
          const SizedBox(width: WbDesign.space8),
          Expanded(
            child: Text(
              'Auch Ausgeschaltetes steht weiterhin in deinen Nachrichten. '
              'Es wird nur nicht auf dem Handy angezeigt. Nach neuen Büchern, '
              'Akten, Orten und Videos schaut die App, wenn du sie öffnest.',
              style: TextStyle(
                color: WbDesign.textSecondary,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
