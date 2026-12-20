import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
// OpenClaw v2.0
import 'package:flutter/services.dart';
import '../../models/knowledge_extended_models.dart';
import '../../services/annotation_service.dart'; // 🖍️ L3 Highlight + Notiz
import '../../data/wissen/artikel_beilage.dart';
import '../../services/eine_ebene_tiefer.dart';
import '../../services/lesestelle.dart';
import '../../services/storage_service.dart';
import '../../services/unified_knowledge_service.dart';
import '../../services/wissen_service.dart' show WissenOrt;
import '../../widgets/wissen/artikel_bild.dart';
import '../../widgets/wissen/artikel_text.dart';
import '../../widgets/wissen/lese_begleiter.dart';
import '../wissen/artikel_verweise.dart';
import '../wissen/eine_ebene_tiefer_screen.dart';
import 'akten/akten_screen.dart';
import 'package:share_plus/share_plus.dart';

/// ============================================
/// READER MODE - OPTIMALE LESEUMGEBUNG
/// Features:
/// - Schriftgrößen-Anpassung (A-, A, A+)
/// - Font-Family Wechsel (Sans, Serif, Mono)
/// - Fortschritts-Bar
/// - Text-to-Speech (placeholder)
/// - Notizen & Highlights
/// ============================================

class KnowledgeReaderMode extends StatefulWidget {
  final KnowledgeEntry entry;
  final String world;

  const KnowledgeReaderMode({
    super.key,
    required this.entry,
    required this.world,
  });

  @override
  State<KnowledgeReaderMode> createState() => _KnowledgeReaderModeState();
}

class _KnowledgeReaderModeState extends State<KnowledgeReaderMode> {
  final _knowledgeService = UnifiedKnowledgeService();
  final _scrollController = ScrollController();
  final _noteController = TextEditingController();

  double _fontSize = 16.0;
  String _fontFamily = 'Sans';
  double _readProgress = 0.0;
  bool _isFavorite = false;
  bool _markedRead = false;
  String _userNote = '';
  bool _savingNote = false;
  bool _showControls = true;

  @override
  void initState() {
    super.initState();
    _loadData();
    if (UnifiedKnowledgeService.istOnlineArtikel(widget.entry.id)) {
      UnifiedKnowledgeService.zaehleOeffnung(widget.entry.id);
    }
    _scrollController.addListener(_updateProgress);

    // Auto-hide controls after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _showControls = false);
    });
  }

  @override
  void dispose() {
    Lesestelle.merke(widget.entry.id, _readProgress);
    _scrollController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final isFav = await _knowledgeService.isFavorite(widget.entry.id);
    final note = await _knowledgeService.getNote(widget.entry.id);
    final groesse = await Lesestelle.schriftgroesse();
    final art = await Lesestelle.schriftart();
    final stelle = await Lesestelle.von(widget.entry.id);

    if (!mounted) return;
    setState(() {
      _fontSize = groesse;
      _fontFamily = art;
      _isFavorite = isFav;
      _userNote = note?.content ?? '';
      _noteController.text = _userNote;
    });
    // A text that fits on the screen is read without scrolling.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final max = _scrollController.position.maxScrollExtent;
      if (max <= 0) {
        _markRead();
      } else if (stelle != null && _scrollController.offset < 10) {
        _scrollController.jumpTo(max * stelle);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Du liest dort weiter, wo du aufgehört hast.'),
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'Zum Anfang',
            onPressed: () {
              if (mounted && _scrollController.hasClients) {
                _scrollController.jumpTo(0);
              }
            },
          ),
        ));
      }
    });
  }

  void _markRead() {
    if (_markedRead) return;
    _markedRead = true;
    _knowledgeService.updateProgress(
      widget.entry.id,
      isRead: true,
      progressPercent: 100,
    );
  }

  void _updateProgress() {
    final max = _scrollController.position.maxScrollExtent;
    final current = _scrollController.position.pixels;
    setState(() {
      _readProgress = max > 0 ? (current / max).clamp(0.0, 1.0) : 0.0;
    });

    // Mark as read when 80% scrolled
    if (_readProgress >= 0.8) _markRead();
  }

  void _adjustFontSize(double delta) {
    setState(() {
      _fontSize = (_fontSize + delta).clamp(12.0, 28.0);
    });
    Lesestelle.schrift(_fontSize, _fontFamily);
  }

  void _changeFontFamily(String family) {
    setState(() => _fontFamily = family);
    Lesestelle.schrift(_fontSize, family);
  }

  Future<void> _toggleFavorite() async {
    if (_isFavorite) {
      await _knowledgeService.removeFavorite(widget.entry.id);
    } else {
      await _knowledgeService.addFavorite(widget.entry.id);
    }

    if (!mounted) return;
    setState(() => _isFavorite = !_isFavorite);

    HapticFeedback.mediumImpact();

    // ignore: use_build_context_synchronously
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isFavorite ? 'Gespeichert' : 'Nicht mehr gespeichert'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _saveNote() async {
    // A double tap must not save twice or pop the reader screen as well.
    if (_savingNote) return;
    _savingNote = true;
    try {
      final text = _noteController.text;
      await _knowledgeService.saveNote(widget.entry.id, text);
      if (!mounted) return;
      setState(() => _userNote = text);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Notiz gespeichert')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Die Notiz konnte nicht gespeichert werden. Bitte versuch es noch einmal.'),
        ),
      );
    } finally {
      _savingNote = false;
    }
  }

  // 🖍️ L3: Annotate-Dialog für markierte Textstellen.
  Future<void> _showAnnotateDialog(
    String highlight, {
    required int offsetStart,
    required int offsetEnd,
  }) async {
    final noteCtrl = TextEditingController();
    String color = 'yellow';
    await showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF100E0C),
      isScrollControlled: true,
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 14,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: StatefulBuilder(
          builder: (ctx, setSheet) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: WBBoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text('Highlight + Notiz',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: WBBoxDecoration(
                  color: Colors.white.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                    '„${highlight.length > 240 ? '${highlight.substring(0, 240)}…' : highlight}"',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 14,
                        fontStyle: FontStyle.italic)),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final c in const ['yellow', 'green', 'blue', 'pink'])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setSheet(() => color = c),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _colorFor(c),
                            border: Border.all(
                              color: color == c
                                  ? Colors.white
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteCtrl,
                maxLines: 3,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Optionale Notiz…',
                  hintStyle:
                      TextStyle(color: Colors.white.withValues(alpha: 0.6)),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.05),
                  border: WBInsetBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                onPressed: () async {
                  final storage = StorageService();
                  final userId = storage.getMaterieProfile()?.userId ??
                      storage.getEnergieProfile()?.userId ??
                      'anon';
                  final ok = await AnnotationService.instance.add(
                    userId: userId,
                    resourceType: 'knowledge',
                    resourceId: widget.entry.id,
                    highlight: highlight,
                    note: noteCtrl.text.trim().isEmpty
                        ? null
                        : noteCtrl.text.trim(),
                    color: color,
                    position: {
                      'offset_start': offsetStart,
                      'offset_end': offsetEnd,
                    },
                  );
                  if (!ctx.mounted) return;
                  Navigator.pop(ctx);
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(ok != null
                        ? '🖍️ Annotation gespeichert'
                        : '❌ Konnte nicht speichern'),
                  ));
                },
                icon: const Icon(Icons.bookmark_add),
                label: const Text('Speichern'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _colorFor(color),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: WBSlabShape(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _colorFor(String name) {
    switch (name) {
      case 'green':
        return const Color(0xFF66BB6A);
      case 'blue':
        return const Color(0xFF42A5F5);
      case 'pink':
        return const Color(0xFFEC407A);
      case 'yellow':
      default:
        return const Color(0xFFFFEB3B);
    }
  }

  void _share() {
    Share.share(
      '${widget.entry.title}\n\n${widget.entry.description}\n\nAus der Weltenbibliothek',
      subject: widget.entry.title,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final world = WBWorld.values.firstWhere(
      (w) => w.name == widget.world,
      orElse: () => WBWorld.energie,
    );
    final primaryColor = context.wb.palette(world).primary;
    final beilage = beilageFuer(widget.entry.id);

    return WBScaffold(
      backgroundColor: isDark ? wbPageTone(world) : Colors.white,
      body: GestureDetector(
        onTap: () => setState(() => _showControls = !_showControls),
        child: Stack(
          children: [
            // Main Content
            CustomScrollView(
              controller: _scrollController,
              slivers: [
                // App Bar
                SliverAppBar(
                  pinned: true,
                  backgroundColor: isDark ? wbPageTone(world) : Colors.white,
                  foregroundColor: isDark ? Colors.white : Colors.black87,
                  leading: IconButton(
                    tooltip: 'Zurück',
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.pop(context),
                  ),
                  actions: [
                    IconButton(
                      tooltip: _isFavorite ? 'Nicht mehr merken' : 'Merken',
                      icon: Icon(
                        _isFavorite ? Icons.bookmark : Icons.bookmark_border,
                        color: _isFavorite ? primaryColor : null,
                      ),
                      onPressed: _toggleFavorite,
                    ),
                    IconButton(
                      tooltip: 'Teilen',
                      icon: const Icon(Icons.share),
                      onPressed: _share,
                    ),
                  ],
                ),

                // Progress Bar
                SliverToBoxAdapter(
                  child: LinearProgressIndicator(
                    value: _readProgress,
                    backgroundColor: Colors.transparent,
                    valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.entry.title,
                          style: TextStyle(
                            fontSize: 20,
                            height: 1.3,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${widget.entry.readingTimeMinutes} Min. Lesezeit, '
                          '${(_readProgress * 100).toInt()} % gelesen',
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark ? Colors.white60 : Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                if ((widget.entry.imageUrl ?? '').startsWith('http'))
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: ArtikelBild(
                          url: widget.entry.imageUrl!,
                          nachweis: widget.entry.imageCredit ?? ''),
                    ),
                  ),

                if (beilage.bilder.isNotEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: AktenBildKarte(world, beilage.bilder.first),
                    ),
                  ),

                // Main Content
                SliverPadding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  sliver: SliverToBoxAdapter(
                    child: SelectableText.rich(
                      TextSpan(
                        children: artikelSpans(
                          widget.entry.fullContent,
                          TextStyle(
                            fontSize: _fontSize,
                            height: 1.8,
                            fontFamily: _getFontFamily(),
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.9)
                                : Colors.black87,
                          ),
                        ),
                      ),
                      // 🖍️ L3: Highlight + Annotate. Tap "Notiz" im
                      // Selection-Toolbar speichert die markierte Textstelle
                      // in user_annotations.
                      contextMenuBuilder: (context, editable) {
                        return AdaptiveTextSelectionToolbar.buttonItems(
                          anchors: editable.contextMenuAnchors,
                          buttonItems: [
                            ...editable.contextMenuButtonItems,
                            ContextMenuButtonItem(
                              label: 'Erklären',
                              onPressed: () {
                                final sel = editable.textEditingValue.selection;
                                final text = sel
                                    .textInside(editable.textEditingValue.text)
                                    .trim();
                                editable.hideToolbar();
                                if (text.length < 2) return;
                                zeigeErklaerung(
                                  this.context,
                                  begriff: text.length > 80
                                      ? text.substring(0, 80)
                                      : text,
                                  kontext: widget.entry.fullContent,
                                  welt: widget.entry.world,
                                );
                              },
                            ),
                            ContextMenuButtonItem(
                              label: 'Notiz',
                              onPressed: () {
                                final sel = editable.textEditingValue.selection;
                                final text = sel
                                    .textInside(editable.textEditingValue.text);
                                editable.hideToolbar();
                                if (text.trim().isEmpty) return;
                                _showAnnotateDialog(
                                  text,
                                  offsetStart: sel.start,
                                  offsetEnd: sel.end,
                                );
                              },
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),

                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverToBoxAdapter(
                    child: EbeneTieferKnopf(
                      world: world,
                      thema: tieferFuerArtikel(
                        id: widget.entry.id,
                        titel: widget.entry.title,
                        beschreibung: widget.entry.description,
                        text: widget.entry.fullContent,
                      ),
                    ),
                  ),
                ),

                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverToBoxAdapter(
                    child: ArtikelAnhang(beilage: beilage, world: world),
                  ),
                ),

                // Reading companion: key points, terms, questions to keep,
                // and the same idea in the other worlds.
                if (widget.entry.fullContent.trim().isNotEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                    sliver: SliverToBoxAdapter(
                      child: LeseBegleiter(
                        welt: widget.entry.world,
                        titel: widget.entry.title,
                        text: widget.entry.fullContent,
                        ort: WissenOrt(art: 'lokal', id: widget.entry.id),
                      ),
                    ),
                  ),

                // User Note Section
                if (_userNote.isNotEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.all(20),
                    sliver: SliverToBoxAdapter(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: WBBoxDecoration(
                          color: primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: primaryColor.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.note, color: primaryColor, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  'Deine Notiz:',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: primaryColor,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _userNote,
                              style: TextStyle(
                                fontSize: 14,
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.8)
                                    : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                // Bottom Padding
                const SliverToBoxAdapter(
                  child: SizedBox(height: 100),
                ),
              ],
            ),

            // Floating Reader Controls
            if (_showControls)
              Positioned(
                bottom: 20,
                left: 20,
                right: 20,
                child: _buildReaderControls(isDark, primaryColor),
              ),
          ],
        ),
      ),

      // Floating Action Buttons
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Add Note FAB
          FloatingActionButton(
            heroTag: 'note_fab',
            backgroundColor: primaryColor,
            onPressed: _showNoteDialog,
            child: const Icon(Icons.note_add),
          ),
          const SizedBox(height: 12),

          // Scroll to Top FAB
          if (_readProgress > 0.2)
            FloatingActionButton(
              heroTag: 'scroll_fab',
              backgroundColor: primaryColor.withValues(alpha: 0.7),
              onPressed: () {
                _scrollController.animateTo(
                  0,
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeInOut,
                );
              },
              child: const Icon(Icons.arrow_upward),
            ),
        ],
      ),
    );
  }

  Widget _buildReaderControls(bool isDark, Color primaryColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        color: isDark
            ? Colors.black.withValues(alpha: 0.9)
            : Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Font Size Controls
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Schriftgröße',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              Row(
                children: [
                  _buildControlButton(
                    icon: Icons.remove,
                    onTap: () => _adjustFontSize(-2),
                    color: primaryColor,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${_fontSize.toInt()}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  _buildControlButton(
                    icon: Icons.add,
                    onTap: () => _adjustFontSize(2),
                    color: primaryColor,
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Font Family Selection
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildFontButton(
                  'Sans', 'Aa', _fontFamily == 'Sans', primaryColor),
              _buildFontButton(
                  'Serif', 'Aa', _fontFamily == 'Serif', primaryColor),
              _buildFontButton(
                  'Mono', 'Aa', _fontFamily == 'Mono', primaryColor),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onTap,
    required Color color,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
          padding: const EdgeInsets.all(6),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: WBBoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: color),
          )),
    );
  }

  Widget _buildFontButton(
      String family, String label, bool isSelected, Color primaryColor) {
    return Expanded(
      child: InkWell(
        onTap: () => _changeFontFamily(family),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: WBBoxDecoration(
            color: isSelected
                ? primaryColor.withValues(alpha: 0.2)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? primaryColor
                  : Colors.grey.withValues(alpha: 0.3),
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 20,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontFamily: _getFontFamily(family),
                color: isSelected ? primaryColor : Colors.grey,
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _getFontFamily([String? family]) {
    switch (family ?? _fontFamily) {
      case 'Sans':
        return 'Roboto';
      case 'Serif':
        return 'Georgia';
      case 'Mono':
        return 'Courier';
      default:
        return 'Roboto';
    }
  }

  void _showNoteDialog() {
    _noteController.text = _userNote;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        decoration: WBBoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Notiz hinzufügen',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _noteController,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: 'Deine Gedanken zu diesem Artikel...',
                  border: WBInsetBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Abbrechen'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _saveNote,
                    child: const Text('Speichern'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ).whenComplete(() {
      // Cancel / swipe-down discards unsaved typing; after a save both match.
      if (mounted) _noteController.text = _userNote;
    });
  }
}
