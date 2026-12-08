// Knopf im Portal, nur sichtbar auf Web + wenn web_is_admin=true.
// Navigiert zum Web-Admin-Panel.

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'web_logout_button.dart';

class WebAdminButton extends StatefulWidget {
  const WebAdminButton({super.key});

  @override
  State<WebAdminButton> createState() => _WebAdminButtonState();
}

class _WebAdminButtonState extends State<WebAdminButton> {
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) _checkAdmin();
  }

  Future<void> _checkAdmin() async {
    final prefs = await SharedPreferences.getInstance();
    final isAdmin = prefs.getBool('web_is_admin') ?? false;
    if (mounted) setState(() => _isAdmin = isAdmin);
  }

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb || !_isAdmin) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: WebBarButton(
        icon: Icons.admin_panel_settings_rounded,
        tooltip: 'Web-Zugänge',
        onTap: () => Navigator.pushNamed(context, '/admin/web-users')
            .then((_) => _checkAdmin()),
      ),
    );
  }
}
