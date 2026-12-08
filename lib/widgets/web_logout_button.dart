// 🚪 WEB LOGOUT BUTTON
// Nur auf Web sichtbar. Löscht SharedPreferences und kehrt zum Login zurück.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WebLogoutButton extends StatelessWidget {
  const WebLogoutButton({super.key});

  static const Color _accent = Color(0xFF7DA7FF);

  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        backgroundColor: const Color(0xFF141414),
        shape: WBSlabShape(borderRadius: BorderRadius.circular(16)),
        title: const Text('Ausloggen?',
            style: TextStyle(color: Colors.white, fontSize: 20)),
        content: const Text(
          'Du wirst vom Web-Portal abgemeldet.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Abbrechen',
                style: TextStyle(color: Colors.white38)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ausloggen', style: TextStyle(color: _accent)),
          ),
        ],
      ),
    );

    if (confirm != true || !context.mounted) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('web_logged_in');
    await prefs.remove('web_user_name');
    await prefs.remove('web_is_admin');

    if (context.mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) return const SizedBox.shrink();

    return WebBarButton(
      icon: Icons.logout_rounded,
      tooltip: 'Ausloggen',
      onTap: () => _logout(context),
    );
  }
}

/// Round button in the bar of the portal, only in the browser.
class WebBarButton extends StatelessWidget {
  const WebBarButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: 38,
        child: IconButton(
          padding: EdgeInsets.zero,
          icon: Icon(icon, size: 16, color: Colors.white),
          tooltip: tooltip,
          style: IconButton.styleFrom(
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            backgroundColor: Colors.white.withValues(alpha: 0.06),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.10)),
          ),
          onPressed: onTap,
        ),
      );
}
