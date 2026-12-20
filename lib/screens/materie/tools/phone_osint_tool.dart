import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:convert';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:http/http.dart' as http;
import '../../../services/osint_history_service.dart';
import '../../../config/api_config.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/materie/osint_source_banner.dart';
import '../../../utils/wb_error_text.dart';
import '../kaninchenbau/services/kb_result.dart';
import '../../../utils/osint_result_share.dart';
import '../../../widgets/restriction_gate.dart';

// ─────────────────────────────────────────────────────────────────────────────
// E — Telefon-OSINT
// ─────────────────────────────────────────────────────────────────────────────

const _kBg = Color(0xFF050606);
const _kSurface = Color(0xFF0D0D0F);
const _kAccent = Color(0xFF1970FF);
const _kText = Colors.white;
const _kMuted = Color(0xFFB0A0A0);
const _kBorder = Color(0x331970FF);

/// Puts the German country code before a number written the local way:
/// 0171 ... is a German mobile number. 00 stands for a plus.
String phoneWithCountry(String number) {
  // The (0) in +49 (0) 171 is not dialled after a country code.
  final n = number
      .replaceFirst(RegExp(r'(?<=^\s*(\+|00).*)\(0\)'), '')
      .replaceAll(RegExp(r'[^0-9+]'), '');
  if (n.startsWith('00')) return '+${n.substring(2)}';
  if (n.startsWith('0')) return '+49${n.substring(1)}';
  return n;
}

class PhoneOsintTool extends StatefulWidget {
  const PhoneOsintTool({super.key, this.query});

  /// Searched at once when the tool opens.
  final String? query;

  @override
  State<PhoneOsintTool> createState() => _PhoneOsintToolState();
}

class _PhoneOsintToolState extends State<PhoneOsintTool> {
  final _phoneCtrl = TextEditingController();
  bool _loading = false;
  String? _error;
  Map<String, dynamic>? _result;

  @override
  void initState() {
    super.initState();
    if (widget.query != null) {
      _phoneCtrl.text = widget.query!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _lookup();
      });
    }
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _lookup() async {
    final number = _phoneCtrl.text.trim();
    if (number.isEmpty) return;
    OsintHistoryService.instance.add('telefon', number);
    setState(() {
      _loading = true;
      _error = null;
      _result = null;
    });
    try {
      final uri = Uri.parse(
        '${ApiConfig.workerUrl}/api/tools/phone?number=${Uri.encodeComponent(phoneWithCountry(number))}',
      );
      final resp = await http.get(uri).timeout(const Duration(seconds: 20));
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      if (data['error'] != null) {
        throw KbSourceException(const [400, 404].contains(resp.statusCode)
            ? data['error'].toString()
            : 'Quelle gerade nicht erreichbar. Bitte erneut versuchen.');
      }
      if (!mounted) return;
      setState(() {
        _result = data;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e is KbSourceException ? e.message : wbErrorText(e);
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  Widget _card(Widget child) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: WBBoxDecoration(
          world: WBWorld.materie,
          color: _kSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _kBorder),
        ),
        child: child,
      );

  Widget _row(String label, String? value) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
            width: 120,
            child: Text(label,
                style: const TextStyle(color: _kMuted, fontSize: 14))),
        Expanded(
            child: Text(value,
                style: const TextStyle(color: _kText, fontSize: 14))),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'research_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    return WBScaffold(
      world: WBWorld.materie,
      backgroundColor: const Color(0xFF070808),
      appBar: WBGlassAppBar(
        world: WBWorld.materie,
        titleWidget: Row(children: [
          Icon(Icons.phone_in_talk_rounded,
              color: const Color(0xFF1970FF), size: 22),
          const SizedBox(width: 8),
          const Text('Telefon-OSINT',
              style: TextStyle(color: _kText, fontWeight: FontWeight.bold)),
        ]),
        actions: [
          OsintResultShare.actionButton(
            context,
            toolName: 'Telefon-OSINT',
            query: _phoneCtrl.text,
            result: _result,
            color: _kAccent,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Telefonnummer eingeben',
                style: TextStyle(color: _kMuted, fontSize: 14)),
            const SizedBox(height: 8),
            TextField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              style: const TextStyle(color: _kText),
              decoration: InputDecoration(
                hintText: '+49 123 4567890',
                hintStyle: TextStyle(color: _kMuted.withValues(alpha: 0.6)),
                prefixIcon:
                    const Icon(Icons.phone_rounded, color: _kMuted, size: 18),
                filled: true,
                fillColor: const Color(0x66000000),
                border: WBInsetBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: _kBorder)),
                enabledBorder: WBInsetBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: _kBorder)),
                focusedBorder: WBInsetBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: _kAccent)),
              ),
              onSubmitted: (_) => _lookup(),
            ),
            const SizedBox(height: 4),
            const Text(
                'Beginnt die Nummer mit 0, gilt sie als deutsche Nummer. '
                'Für andere Länder die Vorwahl mit eingeben, zum Beispiel +43.',
                style: TextStyle(color: _kMuted, fontSize: 12)),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : _lookup,
                icon: _loading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.search_rounded, size: 18),
                label: const Text('Nummer analysieren'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _kAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: WBSlabShape(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
          ])),
          const OsintSourceBanner(
            source: 'Rufnummern-Analyse (Land, Carrier, Typ) über den '
                'Weltenbibliothek-Worker. Keine Klarnamen-Auflösung.',
            accent: _kAccent,
          ),
          if (_error != null)
            _card(Row(children: [
              const Icon(Icons.error_outline,
                  color: Color(0xFFEB6965), size: 18),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(_error!,
                      style: const TextStyle(
                          color: Color(0xFFEB6965), fontSize: 14))),
            ])),
          if (_result != null) ...[
            _card(
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.flag_rounded,
                    color: Color(0xFF1970FF), size: 16),
                const SizedBox(width: 6),
                const Text('Nummer-Informationen',
                    style: TextStyle(
                        color: const Color(0xFF1970FF),
                        fontWeight: FontWeight.bold,
                        fontSize: 14)),
              ]),
              const SizedBox(height: 10),
              if (_result!['countryFlag'] != null &&
                  _result!['country'] != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(children: [
                    Text(_result!['countryFlag'].toString(),
                        style: const TextStyle(fontSize: 24)),
                    const SizedBox(width: 10),
                    Text(_result!['country'].toString(),
                        style: const TextStyle(
                            color: _kText,
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
                  ]),
                ),
              _row('Ländercode', _result!['countryCode']?.toString()),
              _row('Vorwahl', _result!['callingCode']?.toString()),
              _row('Typ', _result!['lineType']?.toString()),
              _row('Zeitzone', _result!['timezone']?.toString()),
              _row('Kontinent', _result!['continent']?.toString()),
              _row('Formatiert', _result!['formatted']?.toString()),
            ])),
            if (_result!['prefixInfo'] != null)
              _card(Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Vorwahlbereich',
                        style: TextStyle(color: _kMuted, fontSize: 14)),
                    const SizedBox(height: 8),
                    Text(_result!['prefixInfo'].toString(),
                        style: const TextStyle(
                            color: _kText, fontSize: 14, height: 1.5)),
                  ])),
            _card(
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Hinweis',
                  style: TextStyle(color: _kMuted, fontSize: 14)),
              const SizedBox(height: 4),
              const Text(
                'Diese Analyse basiert auf öffentlich verfügbaren Vorwahl-Daten. '
                'Genaue Anbieter- und Teilnehmer-Daten erfordern Behörden-Anfragen.',
                style: TextStyle(color: _kMuted, fontSize: 14, height: 1.5),
              ),
            ])),
          ],
        ]),
      ),
    );
  }
}
