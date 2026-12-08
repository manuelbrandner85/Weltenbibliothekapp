// PWA-Install-Hint — Web-only Banner mit Tipp zur Installation.
//
// Erscheint nur im Browser, bis er geschlossen wird.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:flutter/foundation.dart' show kIsWeb, kDebugMode, debugPrint;
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PwaInstallHint extends StatefulWidget {
  const PwaInstallHint({super.key});

  @override
  State<PwaInstallHint> createState() => _PwaInstallHintState();
}

class _PwaInstallHintState extends State<PwaInstallHint> {
  static const _prefKey = 'pwa_install_hint_dismissed';
  bool _show = false;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) _check();
  }

  Future<void> _check() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dismissed = prefs.getBool(_prefKey) ?? false;
      if (!dismissed && mounted) setState(() => _show = true);
    } catch (e) {
      if (kDebugMode) debugPrint('pwa_install_hint: silent catch -> $e');
    }
  }

  Future<void> _dismiss() async {
    setState(() => _show = false);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefKey, true);
    } catch (e) {
      if (kDebugMode) debugPrint('pwa_install_hint: silent catch -> $e');
    }
  }

  void _explain() {
      showDialog<void>(
        context: context,
        builder: (context) => WBAlertDialog(
          backgroundColor: const Color(0xFF201B18),
          shape: WBSlabShape(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(Icons.install_mobile, color: Colors.white),
              SizedBox(width: 12),
              Text(
                'App installieren',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'So installierst du die Weltenbibliothek:',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Chrome/Android
              _buildInstructionItem(
                icon: Icons.android,
                title: 'Chrome (Android)',
                steps: [
                  'Tippe auf Menü (⋮)',
                  'Wähle "App installieren"',
                  'Bestätige die Installation',
                ],
              ),

              const SizedBox(height: 16),

              // Safari/iOS
              _buildInstructionItem(
                icon: Icons.apple,
                title: 'Safari (iOS)',
                steps: [
                  'Tippe auf Teilen-Icon (□↑)',
                  'Scrolle zu "Zum Home-Bildschirm"',
                  'Tippe auf "Hinzufügen"',
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _dismiss();
              },
              child: const Text(
                'Verstanden',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      );
  }

  Widget _buildInstructionItem({
    required IconData icon,
    required String title,
    required List<String> steps,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.white70, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...steps.map((step) => Padding(
              padding: const EdgeInsets.only(left: 28, bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '• ',
                    style: TextStyle(color: Colors.white60),
                  ),
                  Expanded(
                    child: Text(
                      step,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb || !_show) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
        decoration: WBBoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: const Color(0xFF1F1F23),
        ),
        child: Row(
          children: [
            const Icon(Icons.install_mobile_rounded,
                color: Colors.white70, size: 18),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Du kannst die Weltenbibliothek wie eine App installieren.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ),
            TextButton(onPressed: _explain, child: const Text('So geht es')),
            IconButton(
              tooltip: 'Schließen',
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              icon: const Icon(Icons.close_rounded,
                  size: 16, color: Colors.white38),
              onPressed: _dismiss,
            ),
          ],
        ),
      ),
    );
  }
}
