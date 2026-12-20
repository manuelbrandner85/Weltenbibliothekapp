// Short German summaries of famous sources, with the way to the original.
// Open to everyone.

import 'package:weltenbibliothek/widgets/wb_skeleton.dart';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../config/api_config.dart';
import '../../data/lehre/lehre_wege.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_world_home.dart';
import 'book_detail_screen.dart';
import 'erklaert/erklaert_screen.dart';

typedef QuellenLader = Future<List<Map<String, dynamic>>> Function(
    String kategorie);

class SecretLibraryScreen extends StatefulWidget {
  const SecretLibraryScreen({super.key, this.only, this.lader});

  /// Category keys to show (for example the ones of one world). All if null.
  final List<String>? only;

  /// Replaces the server in tests.
  final QuellenLader? lader;

  static const kategorien = {
    'cia': 'CIA',
    'hermetik': 'Hermetik',
    'alchemie': 'Alchemie',
    'quantenphysik': 'Quantenphysik',
    'philosophie': 'Philosophie',
    'mystik': 'Mystik',
  };

  @override
  State<SecretLibraryScreen> createState() => _SecretLibraryScreenState();
}

class _SecretLibraryScreenState extends State<SecretLibraryScreen> {
  final _buecher = <String, List<Map<String, dynamic>>>{};
  final _fehler = <String>{};
  late final List<String> _keys = [
    for (final k in SecretLibraryScreen.kategorien.keys)
      if (widget.only?.contains(k) ?? true) k,
  ];
  late String _key = _keys.isEmpty ? '' : _keys.first;

  @override
  void initState() {
    super.initState();
    if (_key.isNotEmpty) _lade(_key);
  }

  static Future<List<Map<String, dynamic>>> _vomServer(String key) async {
    final res = await http
        .get(
          Uri.parse(
              '${ApiConfig.workerUrl}/api/bibliothek/books?category=$key'),
          headers: ApiConfig.publicHeaders,
        )
        .timeout(const Duration(seconds: 15));
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw StateError('HTTP ${res.statusCode}');
    }
    final json = jsonDecode(utf8.decode(res.bodyBytes));
    final items = json is Map ? json['books'] : json;
    return [
      if (items is List)
        for (final e in items)
          if (e is Map) Map<String, dynamic>.from(e),
    ];
  }

  Future<void> _lade(String key) async {
    try {
      final b = await (widget.lader ?? _vomServer)(key);
      if (!mounted) return;
      setState(() {
        _buecher[key] = b;
        _fehler.remove(key);
      });
    } catch (e) {
      if (kDebugMode) debugPrint('sources $key: $e');
      if (mounted) setState(() => _fehler.add(key));
    }
  }

  void _waehle(String name) {
    final key =
        _keys.firstWhere((k) => SecretLibraryScreen.kategorien[k] == name);
    setState(() => _key = key);
    if (!_buecher.containsKey(key)) _lade(key);
  }

  @override
  Widget build(BuildContext context) {
    final liste = _buecher[_key];
    return WBSubPage(
      world: WBWorld.neutral,
      title: 'Originalquellen',
      onRefresh: () => _lade(_key),
      children: [
        const Text(
          'Berühmte Schriften und Akten, kurz auf Deutsch erklärt. Von hier '
          'kommst du zum Original. Manche Werke stehen ganz auf Deutsch in '
          'der App, dann führt ein Weg dorthin.',
          style: erklaertText,
        ),
        const SizedBox(height: 14),
        if (_keys.length > 1)
          FilterZeile(
            namen: [
              for (final k in _keys) SecretLibraryScreen.kategorien[k]!,
            ],
            gewaehlt: SecretLibraryScreen.kategorien[_key]!,
            onWahl: _waehle,
          ),
        const SizedBox(height: 6),
        if (liste == null && _fehler.contains(_key)) ...[
          const SizedBox(height: 18),
          const Text(
            'Die Liste ließ sich gerade nicht laden. Bitte prüf deine '
            'Verbindung.',
            style: erklaertText,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              setState(() => _fehler.remove(_key));
              _lade(_key);
            },
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Noch einmal versuchen'),
          ),
        ] else if (liste == null)
          const Padding(
            padding: EdgeInsets.only(top: 36),
            child: WBListLoading(),
          )
        else if (liste.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 18),
            child: Text('Hier steht noch nichts.', style: erklaertText),
          )
        else
          for (final b in liste)
            BildZeile(
              oben: [
                if (b['year'] != null) '${b['year']}',
                if (deutschInDerApp.containsKey(b['external_url']))
                  'auf Deutsch in der App',
              ].join(' · '),
              titel: '${b['title'] ?? 'Ohne Titel'}',
              unter: '${b['author'] ?? 'Unbekannt'}',
              onTap: () => Navigator.of(context).push<void>(
                MaterialPageRoute(builder: (_) => BookDetailScreen(book: b)),
              ),
            ),
      ],
    );
  }
}
