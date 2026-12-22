// Photo of a stone: the server names it, the app opens its own entry.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../config/api_config.dart';
import '../../../services/my_crystals.dart';
import '../../../data/crystal_library.dart';
import '../../../services/crystal_match.dart';
import '../../../utils/wb_error_text.dart';
import '../../../widgets/crystal_widgets.dart';
import '../../../widgets/local_file_image.dart';
import '../../../widgets/spirit_for_you.dart';
import 'crystal_ritual_screen.dart';
import '../../../widgets/restriction_gate.dart';

class CrystalPhotoIdScreen extends StatefulWidget {
  const CrystalPhotoIdScreen({super.key, this.eingebettet = false});

  /// Inside the tabs of "Kristalle": without its own title bar.
  final bool eingebettet;

  @override
  State<CrystalPhotoIdScreen> createState() => _CrystalPhotoIdScreenState();
}

class _CrystalPhotoIdScreenState extends State<CrystalPhotoIdScreen> {
  static const _bg = Color(0xFF070608);
  static const _surface = Color(0xFF1E1922);
  static const _accent = Color(0xFF9E38FF);

  XFile? _picked;
  bool _analyzing = false;

  /// What the server said, in plain words.
  String? _result;
  CrystalEntry? _stone;
  String? _error;

  Future<void> _pickPhoto(ImageSource source) async {
    final picker = ImagePicker();
    final p = await picker.pickImage(
        source: source, maxWidth: 1024, imageQuality: 85);
    if (p == null) return;
    setState(() {
      _picked = p;
      _result = null;
      _stone = null;
      _error = null;
    });
  }

  Future<void> _analyze() async {
    if (_picked == null) return;
    setState(() {
      _analyzing = true;
      _result = null;
      _stone = null;
      _error = null;
    });
    try {
      final bytes = await _picked!.readAsBytes();
      final base64 = base64Encode(bytes);
      final token =
          Supabase.instance.client.auth.currentSession?.accessToken ?? '';
      // Worker-Endpoint (existiert seit H4): /api/crystal/identify mit
      // {imageBase64} → {name, confidence, properties, model}
      final res = await http
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/crystal/identify'),
            headers: {
              'Content-Type': 'application/json',
              if (token.isNotEmpty) 'Authorization': 'Bearer $token',
            },
            body: jsonEncode({'imageBase64': base64}),
          )
          .timeout(const Duration(seconds: 60));
      if (!mounted) return;
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final name = (data['name'] as String?) ?? 'Unbekannt';
        // The number is the model's own guess, not a measurement. Only an
        // answer it could not give clearly is said as such.
        final unsure = data['unsicher'] == true;
        final props = (data['properties'] as List?)?.cast<String>() ?? const [];
        final stone = findCrystal(name);
        setState(() {
          _stone = stone;
          _added = false;
          _result = [
            stone == null
                ? 'Die KI sagt: $name. Diesen Stein haben wir noch nicht in '
                    'der Sammlung.'
                : 'Das könnte ${stone.name} sein. '
                    '${unsure ? 'Die Antwort der KI war unklar. ' : ''}'
                    'Eine Bilderkennung schätzt nur nach Farbe und Form und '
                    'kann sich irren. Vergleiche Farbe, Glanz und Härte '
                    'selbst.',
            if (stone == null && props.isNotEmpty)
              'Eigenschaften: ${props.join(', ')}',
          ].join('\n\n');
        });
      } else if (res.statusCode == 503) {
        setState(() => _error =
            'Die Bilderkennung ist gerade ausgelastet. Bitte später noch einmal versuchen.');
      } else {
        setState(() => _error =
            'Die Bilderkennung hat nicht geantwortet. Bitte später noch einmal versuchen.');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Das hat nicht geklappt: ${wbErrorText(e)}');
    } finally {
      if (mounted) setState(() => _analyzing = false);
    }
  }

  Future<void> _choose() async {
    final c = await pickCrystal(context, 'Welcher Stein ist es?');
    if (c == null || !mounted) return;
    setState(() {
      _stone = c;
      _added = false;
      _result = 'Du hast ${c.name} ausgewählt.';
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _bg,
      appBar: widget.eingebettet
          ? null
          : AppBar(
              flexibleSpace: const WBAppBarWall(world: WBWorld.energie),
              backgroundColor: _accent,
              title: const Text('Foto-Stein-Erkennung'),
            ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  gradient: LinearGradient(
                      colors: [_accent.withValues(alpha: 0.4), _surface]),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text(
                  'Fotografiere deinen Stein bei Tageslicht. Das Bild geht über '
                  'das Internet an eine KI, die den Namen vorschlägt. Sie kann '
                  'sich irren.',
                  style:
                      TextStyle(color: Colors.white, fontSize: 14, height: 1.5),
                ),
              ),
              const SizedBox(height: 16),
              // Photo preview
              AspectRatio(
                aspectRatio: 1,
                child: Container(
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: _surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _accent.withValues(alpha: 0.4)),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _picked == null
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo,
                                  color: const Color(0xFF5097DD)
                                      .withValues(alpha: 0.6),
                                  size: 64),
                              const SizedBox(height: 12),
                              const Text('Tippe unten zum Aufnehmen',
                                  style: TextStyle(color: Colors.white60)),
                            ],
                          ),
                        )
                      : kIsWeb
                          ? Image.network(_picked!.path, fit: BoxFit.cover)
                          : localFileImage(_picked!.path),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  if (!kIsWeb)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _pickPhoto(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('Kamera'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _accent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  if (!kIsWeb) const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickPhoto(ImageSource.gallery),
                      icon: const Icon(Icons.image, color: Color(0xFF5097DD)),
                      label: const Text('Galerie',
                          style: TextStyle(color: const Color(0xFF5097DD))),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: _accent),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (_picked != null)
                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _analyzing ? null : _analyze,
                    icon: _analyzing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.auto_awesome),
                    label: Text(_analyzing ? 'Einen Moment…' : 'Stein erkennen',
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7C4DFF),
                      foregroundColor: Colors.white,
                      shape:
                          WBSlabShape(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              const SizedBox(height: 18),
              if (_result != null)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    gradient: LinearGradient(colors: [
                      const Color(0xFF7C4DFF).withValues(alpha: 0.3),
                      _surface
                    ]),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF7C4DFF)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(children: [
                        Icon(Icons.auto_awesome, color: Color(0xFF7C4DFF)),
                        SizedBox(width: 8),
                        Text('Dein Stein',
                            style: TextStyle(
                                color: Color(0xFFBB85FF),
                                fontSize: 14,
                                letterSpacing: 0,
                                fontWeight: FontWeight.bold)),
                      ]),
                      const SizedBox(height: 10),
                      SelectableText(_result!,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 14, height: 1.6)),
                    ],
                  ),
                ),
              if (_stone != null) ..._forStone(_stone!),
              if (_error != null)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: Colors.redAccent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: Colors.redAccent.withValues(alpha: 0.4)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.warning_amber, color: Colors.redAccent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(_error!,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 14, height: 1.5)),
                    ),
                  ]),
                ),
              TextButton.icon(
                style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: _choose,
                icon: const Icon(Icons.search),
                label: const Text('Stein selbst auswählen'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _added = false;

  Future<void> _addToMine(CrystalEntry c) async {
    try {
      await setMyCrystal(c, true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Das ließ sich nicht speichern. Bitte versuch es '
              'noch einmal.')));
      return;
    }
    if (!mounted) return;
    setState(() => _added = true);
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${c.name} steht jetzt in „Meine Kristalle“.')));
  }

  List<Widget> _forStone(CrystalEntry c) {
    final goal = crystalGoalOf(c) ?? crystalGoals.first;
    return [
      const SizedBox(height: 10),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
          onPressed: _added ? null : () => _addToMine(c),
          icon: Icon(_added ? Icons.check_circle : Icons.add_circle_outline),
          label: Text(_added
              ? 'In „Meine Kristalle“ gelegt'
              : 'Zu „Meine Kristalle“ legen'),
        ),
      ),
      CrystalPanel(
        crystal: c,
        text: 'Reinigen, aufladen, anwenden: alles zu diesem Stein.',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => CrystalRitualScreen(crystal: c)),
        ),
        trailing:
            const Icon(Icons.chevron_right_rounded, color: Colors.white60),
      ),
      const SizedBox(height: 10),
      SpiritForYou(
        meaning: crystalWhy(c, goal),
        today: goal.step,
        question: goal.question,
        source: 'Kristall per Foto',
        tool: 'Meine Kristalle',
      ),
      const SizedBox(height: 10),
    ];
  }
}
