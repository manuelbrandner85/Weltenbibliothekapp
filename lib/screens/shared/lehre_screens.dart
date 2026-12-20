// The library of a world: teachings, their lessons and the full texts.

import 'dart:convert';

import 'package:flutter/material.dart';

import '../../data/lehre/lehre.dart';
import '../../data/lehre/lehre_bilder.dart';
import '../../data/lehre/lehre_katalog.dart';
import '../../data/lehre/lehre_wege.dart';
import '../../services/gamification_service.dart';
import '../../services/lehre_progress.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/cinematic/wb_remote_asset.dart';
import '../../widgets/merk_knopf.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/wb_section_header.dart';
import '../../widgets/welten/lehre_beispiele.dart';
import '../../widgets/welten/wissen_bausteine.dart';
import 'akten/akten_screen.dart';
import 'erklaert/erklaert_screen.dart';
import 'erklaert/verweis_zeile.dart';
import 'secret_library_screen.dart';

/// Categories of the English source collection that belong to a world.
List<String> _englischeQuellen(WBWorld w) => switch (w) {
      WBWorld.materie => const ['quantenphysik'],
      WBWorld.energie => const ['hermetik', 'alchemie'],
      WBWorld.vorhang => const ['cia'],
      WBWorld.ursprung => const ['philosophie', 'mystik'],
      WBWorld.neutral => const [],
    };

String _quellenName(WBWorld w) => switch (w) {
      WBWorld.materie => 'Originale der Quantenphysik',
      WBWorld.energie => 'Schriften der Hermetik und Alchemie',
      WBWorld.vorhang => 'Freigegebene Akten der CIA',
      WBWorld.ursprung => 'Schriften der Philosophen und Mystiker',
      WBWorld.neutral => 'Originalquellen',
    };

String _worldKey(WBWorld w) => switch (w) {
      WBWorld.materie => 'materie',
      WBWorld.energie => 'energie',
      WBWorld.vorhang => 'vorhang',
      WBWorld.ursprung => 'ursprung',
      WBWorld.neutral => 'materie',
    };

/// Shelf of one world. Each teaching shows how far you are.
class LehreBibliothekScreen extends StatefulWidget {
  const LehreBibliothekScreen({super.key, required this.world});
  final WBWorld world;

  @override
  State<LehreBibliothekScreen> createState() => _LehreBibliothekScreenState();
}

class _LehreBibliothekScreenState extends State<LehreBibliothekScreen> {
  Set<String> _done = {};

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final d = await LehreProgress.load();
    if (mounted) setState(() => _done = d);
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.wb.palette(widget.world).primary;
    final lehren = lehrenDerWelt(_worldKey(widget.world));
    final werke = lehren.where((l) => l.textAsset != null).toList();
    final kurse = lehren.where((l) => l.textAsset == null).toList();
    Widget row(Lehre l) {
      final n = LehreProgress.doneIn(_done, l.id);
      return BildZeile(
        bild: lehreBilder[l.id]?.datei,
        oben: n == 0
            ? ''
            : n >= l.lessons.length
                ? 'Geschafft'
                : '$n von ${l.lessons.length} Lektionen geschafft',
        titel: l.title,
        unter: '${l.author} · ${l.lessons.length} Lektionen',
        onTap: () async {
          await Navigator.push<void>(
            context,
            MaterialPageRoute(
              builder: (_) => LehreScreen(world: widget.world, lehre: l),
            ),
          );
          _reload();
        },
      );
    }

    return WBSubPage(
      world: widget.world,
      // Ursprung calls its page what it shows.
      title: widget.world == WBWorld.ursprung ? 'Lehren' : 'Bibliothek',
      children: [
        Text(
          'Altes und verborgenes Wissen, einfach erklärt. Jede Lektion hat '
          'eine Übung für heute.',
          style: TextStyle(
              color: Colors.white.withValues(alpha: 0.78),
              fontSize: 15,
              height: 1.45),
        ),
        const SizedBox(height: 18),
        if (werke.isNotEmpty) ...[
          const WbSectionHeader(label: 'Werke im Original'),
          for (final l in werke) row(l),
          const SizedBox(height: 18),
        ],
        if (kurse.isNotEmpty) ...[
          WbSectionHeader(
              label: widget.world == WBWorld.ursprung
                  ? 'Alle Lehren'
                  : 'Lehren'),
          for (final l in kurse) row(l),
        ],
        if (_englischeQuellen(widget.world).isNotEmpty) ...[
          const SizedBox(height: 18),
          const WbSectionHeader(label: 'Weitere Originalquellen'),
          WBLinkRow(
            accent: accent,
            link: WBTodayLink(
              icon: Icons.travel_explore_rounded,
              label: _quellenName(widget.world),
              sub: 'Auf Deutsch erklärt, das Original ist oft englisch',
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                  builder: (_) => SecretLibraryScreen(
                      only: _englischeQuellen(widget.world)),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// One teaching: introduction, lessons, and the full text if there is one.
class LehreScreen extends StatefulWidget {
  const LehreScreen({super.key, required this.world, required this.lehre});
  final WBWorld world;
  final Lehre lehre;

  @override
  State<LehreScreen> createState() => _LehreScreenState();
}

class _LehreScreenState extends State<LehreScreen> {
  Set<String> _done = {};
  Future<List<VolltextKapitel>?>? _text;

  @override
  void initState() {
    super.initState();
    _reload();
    final asset = widget.lehre.textAsset;
    if (asset != null) _text = ladeVolltext(asset);
  }

  Future<void> _reload() async {
    final d = await LehreProgress.load();
    if (mounted) setState(() => _done = d);
    final l = widget.lehre;
    final alle = l.lessons.length;
    if (alle > 0 && LehreProgress.doneIn(d, l.id) >= alle) {
      await zaehleErfolg(const ['lehre_ganz', 'lehren_5'], l.id);
    }
  }

  Future<void> _open(int i) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            LektionScreen(world: widget.world, lehre: widget.lehre, index: i),
      ),
    );
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lehre;
    final accent = context.wb.palette(widget.world).primary;
    final soft = Colors.white.withValues(alpha: 0.78);
    final n = LehreProgress.doneIn(_done, l.id);
    final next = List.generate(l.lessons.length, (i) => i).firstWhere(
        (i) => !_done.contains(LehreProgress.keyOf(l.id, i)),
        orElse: () => 0);
    return WBSubPage(
      world: widget.world,
      title: l.title,
      children: [
        if (lehreBilder[l.id] case final bild?)
          AktenBildKarte(widget.world, bild),
        Text(
          [l.author, if (l.year != null) l.year!].join(' · '),
          style: TextStyle(color: accent, fontSize: 14),
        ),
        const SizedBox(height: 10),
        Text(l.intro, style: TextStyle(color: soft, fontSize: 16, height: 1.5)),
        const SizedBox(height: 16),
        LinearProgressIndicator(
          value: l.lessons.isEmpty ? 0 : n / l.lessons.length,
          color: accent,
          backgroundColor: Colors.white.withValues(alpha: 0.1),
          minHeight: 4,
          borderRadius: BorderRadius.circular(2),
        ),
        const SizedBox(height: 6),
        Text('$n von ${l.lessons.length} Lektionen geschafft',
            style: TextStyle(color: soft, fontSize: 13)),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () => _open(next),
          child: Text(n == 0 ? 'Erste Lektion beginnen' : 'Weiterlernen'),
        ),
        MerkKnopf(quelle: 'lehre', id: l.id),
        if (_text != null)
          FutureBuilder<List<VolltextKapitel>?>(
            future: _text,
            builder: (context, snap) {
              final kap = snap.data;
              if (kap == null || kap.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.menu_book_rounded),
                  label: const Text('Originaltext lesen'),
                  onPressed: () => Navigator.push<void>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => VolltextScreen(
                          world: widget.world, lehre: l, kapitel: kap),
                    ),
                  ),
                ),
              );
            },
          ),
        const SizedBox(height: 20),
        const WbSectionHeader(label: 'Lektionen'),
        for (var i = 0; i < l.lessons.length; i++)
          WBLinkRow(
            accent: accent,
            link: WBTodayLink(
              icon: _done.contains(LehreProgress.keyOf(l.id, i))
                  ? Icons.check_circle_outline_rounded
                  : Icons.radio_button_unchecked_rounded,
              label: l.lessons[i].title,
              sub: l.lessons[i].kern,
              onTap: () => _open(i),
            ),
          ),
        VerweisListe(lehreWege[l.id] ?? const [], titel: 'Passt dazu'),
        if (l.source != null) ...[
          const SizedBox(height: 16),
          if (l.sourceUrl case final url?)
            QuelleLink('Originaltext', url, lizenz: l.source!)
          else
            Text('Quelle des Originaltexts: ${l.source}',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5), fontSize: 12)),
        ],
      ],
    );
  }
}

/// One lesson with its parts, an exercise and a "done" button.
class LektionScreen extends StatefulWidget {
  const LektionScreen({
    super.key,
    required this.world,
    required this.lehre,
    required this.index,
  });
  final WBWorld world;
  final Lehre lehre;
  final int index;

  @override
  State<LektionScreen> createState() => _LektionScreenState();
}

class _LektionScreenState extends State<LektionScreen> {
  bool _done = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    LehreProgress.load().then((d) {
      if (mounted) {
        setState(() => _done =
            d.contains(LehreProgress.keyOf(widget.lehre.id, widget.index)));
      }
    });
  }

  Future<void> _toggle() async {
    setState(() => _saving = true);
    try {
      final nowDone = !_done;
      await LehreProgress.set(widget.lehre.id, widget.index, nowDone);
      // A finished lesson counts today for the run of days.
      if (nowDone) {
        GamificationService().checkAndUpdateStreak(widget.lehre.world).ignore();
      }
      if (mounted) setState(() => _done = nowDone);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Das konnte gerade nicht gespeichert werden. '
                'Bitte versuch es gleich noch einmal.')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _goTo(int i) => Navigator.pushReplacement<void, void>(
        context,
        MaterialPageRoute(
          builder: (_) =>
              LektionScreen(world: widget.world, lehre: widget.lehre, index: i),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l = widget.lehre.lessons[widget.index];
    final accent = context.wb.palette(widget.world).primary;
    final text = TextStyle(
        color: Colors.white.withValues(alpha: 0.86),
        fontSize: 16,
        height: 1.55);
    Widget part(String label, Widget child) => Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WbSectionHeader(label: label),
              child,
            ],
          ),
        );
    final last = widget.index == widget.lehre.lessons.length - 1;
    return WBSubPage(
      world: widget.world,
      title: 'Lektion ${widget.index + 1} von ${widget.lehre.lessons.length}',
      children: [
        Text(l.title,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w600,
                height: 1.25)),
        const SizedBox(height: 14),
        WBPanel(
          world: widget.world,
          child: Text(l.kern,
              style: text.copyWith(
                  fontSize: 18, fontStyle: FontStyle.italic, color: accent)),
        ),
        const SizedBox(height: 18),
        part('Was das heißt', Text(l.erklaerung, style: text)),
        part(
          'So wendest du es an',
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < l.schritte.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 26,
                        child: Text('${i + 1}.',
                            style: text.copyWith(color: accent)),
                      ),
                      Expanded(child: Text(l.schritte[i], style: text)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        part('Beispiel', Text(l.beispiel, style: text)),
        part(
          'Beispiele mit Quelle',
          LehreBeispiele(
            key: ValueKey(l.title),
            world: widget.world,
            titel: l.title,
            kern: l.kern,
          ),
        ),
        if (l.schutz != null)
          part('So schützt du dich', Text(l.schutz!, style: text)),
        if (lektionWege['${widget.lehre.id}/${widget.index}']
            case final w?) ...[
          VerweisListe(w, titel: 'Mehr dazu'),
          const SizedBox(height: 18),
        ],
        part(
          'Deine Übung für heute',
          WBPanel(world: widget.world, child: Text(l.uebung, style: text)),
        ),
        FilledButton.icon(
          onPressed: _saving ? null : _toggle,
          icon: Icon(_done ? Icons.check_circle_rounded : Icons.check_rounded),
          label: Text(_done ? 'Geschafft' : 'Als geschafft markieren'),
        ),
        const SizedBox(height: 10),
        Row(children: [
          if (widget.index > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: () => _goTo(widget.index - 1),
                child: const Text('Zurück'),
              ),
            ),
          if (widget.index > 0 && !last) const SizedBox(width: 10),
          if (!last)
            Expanded(
              child: OutlinedButton(
                onPressed: () => _goTo(widget.index + 1),
                child: const Text('Nächste Lektion'),
              ),
            ),
        ]),
      ],
    );
  }
}

/// One chapter of a full public domain text.
class VolltextKapitel {
  const VolltextKapitel(this.title, this.text);
  final String title;
  final String text;
}

/// Loads `{"chapters":[{"title":..,"text":..}]}`. Null if not available.
Future<List<VolltextKapitel>?> ladeVolltext(String asset) async {
  String? alt;
  try {
    alt = utf8.decode(await WBRemoteAsset.bytes(asset));
  } catch (_) {
    // Neither bundled nor reachable; maybe the corrected copy is there.
  }
  if (korrigierteTexte.contains(asset.split('/').last.split('.').first) &&
      (alt == null || !istKorrigiert(alt))) {
    // Apps installed before the correction still carry the old file.
    try {
      final neu = await WBRemoteAsset.corrected(
        asset,
        textFassung,
        (bytes) => istKorrigiert(utf8.decode(bytes, allowMalformed: true)),
      );
      return parseVolltext(utf8.decode(neu));
    } catch (_) {
      // Offline: the old text is better than none.
    }
  }
  return alt == null ? null : parseVolltext(alt);
}

/// Texts that were proofread and put into today's spelling after they had
/// been delivered (`tools/buecher/schreibung.py`).
const korrigierteTexte = {
  'einstein_planck',
  'epiktet_handbuechlein',
  'gracian_handorakel',
  'humboldt_kosmos',
  'le_bon_massen',
  'machiavelli_fuerst',
  'rosenkreuzer',
  'schopenhauer_recht',
  'tabula_smaragdina',
};
const textFassung = 2;

/// True for a file with `"rev": 2` or newer.
bool istKorrigiert(String raw) {
  final rev = RegExp(r'"rev":\s*(\d+)').firstMatch(raw)?[1];
  return rev != null && int.parse(rev) >= textFassung;
}

/// Pure parser, tested.
List<VolltextKapitel> parseVolltext(String raw) {
  final data = jsonDecode(raw);
  final list = data is Map ? data['chapters'] : null;
  if (list is! List) return const [];
  return [
    for (final c in list)
      if (c is Map && c['text'] is String)
        VolltextKapitel('${c['title'] ?? ''}', c['text'] as String),
  ];
}

/// Calm reader: chapter list, then the chapter text in large type.
class VolltextScreen extends StatelessWidget {
  const VolltextScreen({
    super.key,
    required this.world,
    required this.lehre,
    required this.kapitel,
  });
  final WBWorld world;
  final Lehre lehre;
  final List<VolltextKapitel> kapitel;

  @override
  Widget build(BuildContext context) {
    final accent = context.wb.palette(world).primary;
    return WBSubPage(
      world: world,
      title: lehre.title,
      children: [
        for (var i = 0; i < kapitel.length; i++)
          WBLinkRow(
            accent: accent,
            link: WBTodayLink(
              icon: Icons.article_outlined,
              label: kapitel[i].title.isEmpty
                  ? 'Abschnitt ${i + 1}'
                  : kapitel[i].title,
              sub: '${(kapitel[i].text.length / 1200).ceil()} Min. Lesezeit',
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                  builder: (_) => WBSubPage(
                    world: world,
                    title: kapitel[i].title.isEmpty
                        ? 'Abschnitt ${i + 1}'
                        : kapitel[i].title,
                    children: [
                      SelectableText(
                        kapitel[i].text,
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.88),
                            fontSize: 17,
                            height: 1.65),
                      ),
                      if (lehre.source != null) ...[
                        const SizedBox(height: 20),
                        Text('Quelle: ${lehre.source}',
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.5),
                                fontSize: 12)),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
