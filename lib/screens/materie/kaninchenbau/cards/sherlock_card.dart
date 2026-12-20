/// 👤 DIGITALER FUSSABDRUCK — Username in 25 Netzwerken finden.
///
/// Quelle: Worker-Endpoint /api/sherlock/check (Sherlock-Lite-Implementierung).
/// User gibt Username ein → Worker prüft 25 Plattformen parallel via HEAD-Requests.
library;

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/thread.dart';
import '../services/kaninchenbau_service.dart';
import '../services/kb_result.dart';
import '../widgets/kb_design.dart';
import '../widgets/kb_result_list.dart';
import 'package:weltenbibliothek/utils/link_helfer.dart';

class SherlockCard extends StatefulWidget {
  /// Vorausgefüllter Username aus dem Thema (wird normalisiert: lowercase, ohne Leerzeichen).
  final String topic;

  const SherlockCard({super.key, required this.topic});

  @override
  State<SherlockCard> createState() => _SherlockCardState();
}

class _SherlockCardState extends State<SherlockCard> {
  final _service = KaninchenbauService();
  final _ctrl = TextEditingController();
  KbResult<SherlockHit> _hits = KbResult(const []);
  bool _loading = false;
  bool _searched = false;

  @override
  void initState() {
    super.initState();
    // Username-Vorschlag aus Topic generieren
    _ctrl.text = widget.topic
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), '')
        .replaceAll(RegExp(r'[^a-z0-9._-]'), '');
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final u = _ctrl.text.trim();
    if (u.length < 2) return;
    HapticFeedback.lightImpact();
    setState(() {
      _loading = true;
      _searched = true;
    });
    final hits = await _service.sherlockCheck(u);
    if (!mounted) return;
    setState(() {
      _hits = hits;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final found = _hits.where((h) => h.found).toList();
    // Gesperrt oder keine Antwort: Das sagt nichts über das Profil aus.
    final unclear = _hits
        .where((h) => !h.found && h.statusCode != 404 && h.statusCode != 410)
        .map((h) => h.platform)
        .toList();
    return Container(
      decoration: KbDesign.glassBox(tint: const Color(0xFF4CE8FC)),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.fingerprint, color: Color(0xFF4CE8FC), size: 18),
              const SizedBox(width: 8),
              const Text(
                'Digitaler Fußabdruck',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  letterSpacing: 0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (_searched && !_loading && !_hits.failed)
                Text(
                  '${found.length} / ${_hits.length} Treffer',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 14,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Username in 25 Netzwerken aufspüren',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: WBBoxDecoration(
                    world: WBWorld.materie,
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.white.withValues(alpha: 0.05),
                    border: Border.all(
                      color: const Color(0xFF4CE8FC).withValues(alpha: 0.3),
                    ),
                  ),
                  child: TextField(
                    controller: _ctrl,
                    onSubmitted: (_) => _check(),
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: const InputDecoration(
                      hintText: 'username',
                      hintStyle: TextStyle(color: Colors.white60, fontSize: 14),
                      prefixIcon: Icon(Icons.alternate_email,
                          color: Color(0xFF4CE8FC), size: 18),
                      border: InputBorder.none,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _loading ? null : _check,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CE8FC),
                  foregroundColor: Colors.black,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  shape: WBSlabShape(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _loading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.black,
                        ),
                      )
                    : const Icon(Icons.search, size: 18),
              ),
            ],
          ),
          if (_searched && !_loading) ...[
            const SizedBox(height: 14),
            if (_hits.failed)
              KbUnavailable(onRetry: _check)
            else if (found.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(
                  'Keine bekannten Profile mit diesem Namen gefunden.',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: found.map((h) => _buildHit(h)).toList(),
              ),
            if (unclear.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                'Nicht prüfbar: ${unclear.join(', ')}',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 14,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildHit(SherlockHit h) {
    return InkWell(
      onTap: () async {
        HapticFeedback.lightImpact();
        final uri = Uri.tryParse(h.url);
        if (uri != null && await kannOeffnen(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: WBBoxDecoration(
          world: WBWorld.materie,
          borderRadius: BorderRadius.circular(8),
          color: const Color(0xFF4CE8FC).withValues(alpha: 0.12),
          border: Border.all(
            color: const Color(0xFF4CE8FC).withValues(alpha: 0.5),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, size: 12, color: Color(0xFF4CE8FC)),
            const SizedBox(width: 6),
            Text(
              h.platform,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
