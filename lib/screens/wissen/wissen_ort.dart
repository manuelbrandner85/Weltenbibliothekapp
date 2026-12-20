// Jumps from a "Fundstelle" to its page in the app.
//
//   oeffneWissenOrt(context, treffer.ort, titel: treffer.titel, welt: ...)
//
// Every kind of place of WissenOrt has a real page: lessons, books, the four
// lenses, the timeline, symbols, articles and open web sources. The kind "app"
// is an entry of the search register: code is its source, id the entry.

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/symbole/symbol_lexikon.dart';
import '../../services/app_suche/app_suche_quellen.dart';
import '../../services/cross_world_topics_service.dart';
import '../../services/unified_knowledge_service.dart';
import '../../services/wissen_service.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/wissen/artikel_bild.dart';
import '../../widgets/wissen/artikel_text.dart';
import '../../widgets/wissen/lese_begleiter.dart';
import '../shared/book_detail_screen.dart';
import '../shared/knowledge_reader_mode.dart';
import '../shared/vier_linsen_screen.dart';
import '../ursprung/ursprung_lesson_screen.dart';
import '../ursprung/ursprung_timeline_screen.dart';
import '../vorhang/symbole/symbol_detail_screen.dart';
import '../vorhang/vorhang_lesson_screen.dart';
import '../vorhang/vorhang_symbol_decoder_screen.dart';

WBWorld weltAus(String? welt) => WBWorld.values.firstWhere(
      (w) => w.name == welt,
      orElse: () => WBWorld.neutral,
    );

/// The symbol itself for a hit of the server, whose ids differ from ours.
Symbolzeichen? symbolZuOrt(WissenOrt ort, String titel) {
  final id = ort.id ?? '';
  final direkt = symbolNachId(id) ?? symbolNachId(id.replaceAll('-', '_'));
  if (direkt != null) return direkt;
  final name = symbolNorm(titel);
  for (final s in alleSymbole) {
    if (symbolNorm(s.name) == name ||
        s.weitere.any((w) => symbolNorm(w) == name)) {
      return s;
    }
  }
  return null;
}

void _hinweis(BuildContext context, String text) =>
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(text)));

Future<void> oeffneWissenOrt(
  BuildContext context,
  WissenOrt ort, {
  String titel = '',
  String welt = '',
}) async {
  Future<void> go(Widget page) => Navigator.of(context).push<void>(
        MaterialPageRoute(builder: (_) => page),
      );
  try {
    switch (ort.art) {
      case 'vorhang_modul':
        if (ort.code == null) break;
        return go(VorhangLessonScreen(moduleCode: ort.code!));
      case 'ursprung_modul':
        if (ort.code == null) break;
        return go(UrsprungLessonScreen(moduleCode: ort.code!));
      case 'buch':
        final row = await Supabase.instance.client
            .from('bibliothek_books')
            .select()
            .eq('id', ort.id ?? '')
            .maybeSingle();
        if (!context.mounted) return;
        if (row == null) break;
        return go(BookDetailScreen(book: Map<String, dynamic>.from(row)));
      case 'thema':
        final topics = await CrossWorldTopicsService.instance.fetch();
        if (!context.mounted) return;
        final t = topics.where((x) => x.slug == ort.id).toList();
        if (t.isEmpty) break;
        return go(VierLinsenScreen(topic: t.first));
      case 'zeitleiste':
        return go(UrsprungTimelineScreen(slug: ort.id));
      case 'symbol':
        final symbol = symbolZuOrt(ort, titel);
        return go(symbol == null
            ? const VorhangSymbolDecoderScreen()
            : SymbolDetailScreen(symbol: symbol));
      case 'app':
        if (await appSuche.oeffne(context, ort.code ?? '', ort.id ?? '')) {
          return;
        }
      case 'artikel':
        if (ort.id == null) break;
        return go(WissenArtikelScreen(id: ort.id!, titel: titel, welt: welt));
      case 'lokal':
        final entry = await UnifiedKnowledgeService().getEntry(ort.id ?? '');
        if (!context.mounted) return;
        if (entry == null) break;
        return go(KnowledgeReaderMode(entry: entry, world: entry.world));
      case 'web':
        final uri = Uri.tryParse(ort.url ?? '');
        if (uri == null) break;
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return;
    }
    if (context.mounted) {
      _hinweis(context, 'Diese Stelle gibt es nicht mehr in der App.');
    }
  } catch (_) {
    if (context.mounted) {
      _hinweis(context,
          'Die Stelle ließ sich gerade nicht öffnen. Bitte prüfe dein Internet.');
    }
  }
}

/// Plain reader for articles of the library, with the reading companion.
class WissenArtikelScreen extends StatefulWidget {
  const WissenArtikelScreen({
    super.key,
    required this.id,
    this.titel = '',
    this.welt = '',
  });

  final String id;
  final String titel;
  final String welt;

  @override
  State<WissenArtikelScreen> createState() => _WissenArtikelScreenState();
}

class _WissenArtikelScreenState extends State<WissenArtikelScreen> {
  Map<String, dynamic>? _row;
  String? _fehler;

  @override
  void initState() {
    super.initState();
    _laden();
    UnifiedKnowledgeService.zaehleOeffnung(widget.id);
  }

  Future<void> _laden() async {
    setState(() => _fehler = null);
    try {
      final row = await Supabase.instance.client
          .from('articles')
          .select('id,title,content,world,image_url,image_credit')
          .eq('id', widget.id)
          .maybeSingle();
      if (!mounted) return;
      setState(() {
        _row = row == null ? null : Map<String, dynamic>.from(row);
        _fehler = row == null ? 'Diesen Artikel gibt es nicht mehr.' : null;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _fehler =
            'Der Artikel ließ sich nicht laden. Bitte prüfe dein Internet.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final row = _row;
    final welt = (row?['world'] ?? widget.welt).toString();
    final titel = (row?['title'] ?? widget.titel).toString();
    final text = (row?['content'] ?? '').toString();
    return WBSubPage(
      world: weltAus(welt),
      title: titel.isEmpty ? 'Artikel' : titel,
      onRefresh: _laden,
      children: [
        if (_fehler != null)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(_fehler!,
                style: const TextStyle(color: Colors.white70, fontSize: 16)),
          )
        else if (row == null)
          const Padding(
            padding: EdgeInsets.only(top: 40),
            child: Center(child: CircularProgressIndicator()),
          )
        else ...[
          if ('${row['image_url'] ?? ''}'.startsWith('http')) ...[
            ArtikelBild(
                url: '${row['image_url']}',
                nachweis: '${row['image_credit'] ?? ''}'),
            const SizedBox(height: 18),
          ],
          SelectableText.rich(
            TextSpan(
              children: artikelSpans(
                text,
                const TextStyle(color: Colors.white, fontSize: 16, height: 1.6),
              ),
            ),
          ),
          const SizedBox(height: 24),
          LeseBegleiter(
            welt: welt,
            titel: titel,
            text: text,
            ort: WissenOrt(art: 'artikel', id: widget.id),
            quelleTabelle: 'articles',
            quelleId: widget.id,
          ),
        ],
      ],
    );
  }
}
