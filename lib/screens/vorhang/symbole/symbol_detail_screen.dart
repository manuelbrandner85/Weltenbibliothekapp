// Symbol-Lexikon: one symbol. Picture with its source, meaning, origin, today,
// what is told and what is known, similar symbols. The reader judges.

import 'dart:async';
import 'dart:typed_data';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/symbole/symbol_lexikon.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/merk_knopf.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_world_home.dart' show kWBMargin;
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../wissensraum/symbol_dna_screen.dart';
import '../symbol_ursprung_screen.dart';
import 'symbol_bausteine.dart';
import 'symbol_bild.dart';
import 'symbol_datenbank.dart';
import 'symbol_foto.dart';

const _welten = {
  'materie': 'Materie',
  'energie': 'Energie',
  'vorhang': 'Vorhang',
  'ursprung': 'Ursprung',
};
const _weltFarben = {
  'materie': Color(0xFF6EA4FF),
  'energie': Color(0xFFC08BFF),
  'vorhang': symbolGold,
  'ursprung': Color(0xFF00E9BB),
};

class SymbolDetailScreen extends StatelessWidget {
  const SymbolDetailScreen({super.key, required this.symbol});
  final Symbolzeichen symbol;

  @override
  Widget build(BuildContext context) {
    final s = symbol;
    final bild = s.bild;
    final zeichnung = s.zeichnung;
    final gruppe = symbolGruppe(s.gruppe);
    final aehnlich = [
      for (final id in s.aehnlich)
        if (symbolNachId(id) case final a?) a,
    ];
    return WBScaffold(
      world: WBWorld.vorhang,
      appBar: WBGlassAppBar(
        world: WBWorld.vorhang,
        title: 'Symbol',
        actions: [
          SymbolMerkKnopf(id: s.id, name: s.gruppe.isEmpty ? s.name : ''),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(kWBMargin, 12, kWBMargin,
            32 + MediaQuery.paddingOf(context).bottom),
        children: [
          ErfolgZaehler(erfolge: const ['symbole_25'], was: s.id),
          SymbolBildVergleich(
            name: s.name,
            bild: SymbolBildFlaeche.gross(s, height: s.ohneBild ? 120 : 260),
            schmal: SymbolBildFlaeche.gross(s, height: 180),
            vollUrl: bild?.voll ?? '',
            foto: bild?.foto ?? false,
          ),
          if (bild != null) ...[
            if (bild.zeigt.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(bild.zeigt,
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 15, height: 1.4)),
              ),
            BildNachweis(
                urheber: bild.urheber, lizenz: bild.lizenz, seite: bild.seite),
          ],
          if (zeichnung != null) ...[
            const SizedBox(height: 6),
            Row(children: [
              SymbolBildFlaeche(
                width: 84,
                height: 84,
                url: zeichnung.vorschau,
                asset: s.asset,
                zeichen: s.zeichen,
                icon: gruppe?.icon ?? Icons.category_outlined,
                netzZuerst: true,
                label: 'Zeichnung: ${s.name}',
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Das Zeichen als Zeichnung', style: symbolNeben),
                    BildNachweis(
                        urheber: zeichnung.urheber,
                        lizenz: zeichnung.lizenz,
                        seite: zeichnung.seite),
                  ],
                ),
              ),
            ]),
          ],
          const SizedBox(height: 14),
          SymbolKopf(
            name: s.name,
            weitere: s.weitere,
            zeile:
                {if (gruppe != null) gruppe.name, s.kultur.label}.join(' · '),
          ),
          if (s.ohneBild || s.rechtshinweis) ...[
            const SizedBox(height: 16),
            SymbolHinweis(!s.rechtshinweis
                ? symbolOhneBild
                : s.id == 'swastika'
                    ? symbolRechtshinweisAlt
                    : symbolRechtshinweis),
          ],
          SymbolAbschnitt('Bedeutung', s.bedeutung),
          SymbolAbschnitt('Herkunft', s.herkunft),
          SymbolAbschnitt('Heute', s.heute),
          SymbolAbschnitt('Wo man es sieht', s.wo),
          SymbolAbschnitt('Was darüber erzählt wird', s.erzaehlt),
          SymbolAbschnitt('Was dazu bekannt ist', s.bekannt),
          _Querverweise(s.id),
          if (aehnlich.isNotEmpty) ...[
            const WissenTitel('Ähnliche Symbole'),
            const SizedBox(height: 4),
            LayoutBuilder(builder: (context, box) {
              final n = symbolSpalten(context, box.maxWidth);
              return Column(children: [
                for (var i = 0; i < aehnlich.length; i += n)
                  SymbolReihe(spalten: n, kinder: [
                    for (final a in aehnlich.skip(i).take(n))
                      SymbolKachel.symbol(a),
                  ]),
              ]);
            }),
          ],
          // The page of origins finds pictures by itself, so it stays closed
          // for signs that need a chosen one.
          if (!s.ohneBild && !s.rechtshinweis) ...[
            const SizedBox(height: 14),
            SymbolUrsprungKnopf(s.name),
          ],
          // Item 35: the family of the sign through time and cultures.
          if (s.aehnlich.isNotEmpty) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: symbolGold,
                side: const BorderSide(color: symbolGold),
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () =>
                  unawaited(symbolGeh(context, SymbolDnaScreen(symbol: s))),
              icon: const Icon(Icons.hub_rounded, size: 19),
              label: const Text('Symbol-DNA: Herkunft und Verwandte',
                  style: TextStyle(fontSize: 16)),
            ),
          ],
          if (s.wiki.isNotEmpty || s.wikidata.isNotEmpty) ...[
            const WissenTitel('Quellen'),
            if (s.wiki.isNotEmpty)
              QuelleLink('Wikipedia, ${s.wiki}', s.wikiUrl),
            if (s.wikidata.isNotEmpty)
              QuelleLink('Wikidata, ${s.wikidata}', s.wikidataUrl),
          ],
        ],
      ),
    );
  }
}

class SymbolKopf extends StatelessWidget {
  const SymbolKopf({
    super.key,
    required this.name,
    this.weitere = const [],
    this.zeile = '',
  });
  final String name;
  final List<String> weitere;
  final String zeile;

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(name,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                height: 1.2,
                fontWeight: FontWeight.w600)),
        if (weitere.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text('Auch: ${weitere.join(', ')}', style: symbolNeben),
        ],
        if (zeile.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(zeile, style: const TextStyle(color: symbolGold, fontSize: 14)),
        ],
      ]);
}

/// Heading and text; nothing without text.
class SymbolAbschnitt extends StatelessWidget {
  const SymbolAbschnitt(this.titel, this.text, {super.key});
  final String titel;
  final String text;

  @override
  Widget build(BuildContext context) => text.isEmpty
      ? const SizedBox.shrink()
      : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          WissenTitel(titel),
          Text(text, style: symbolText),
        ]);
}

class SymbolHinweis extends StatelessWidget {
  const SymbolHinweis(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => WBPanel(
        world: WBWorld.vorhang,
        padding: const EdgeInsets.all(14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.gavel, color: symbolGold, size: 19),
          const SizedBox(width: 12),
          Expanded(
              child: Text(text,
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 15, height: 1.45))),
        ]),
      );
}

class SymbolUrsprungKnopf extends StatelessWidget {
  const SymbolUrsprungKnopf(this.name, {super.key});
  final String name;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: symbolGold,
          side: const BorderSide(color: symbolGold),
          minimumSize: const Size.fromHeight(48),
        ),
        onPressed: () =>
            unawaited(symbolGeh(context, SymbolUrsprungScreen(symbol: name))),
        icon: const Icon(Icons.account_tree_outlined, size: 19),
        label: const Text('Ursprung ansehen', style: TextStyle(fontSize: 16)),
      );
}

/// Author and licence of a picture, opens its page.
class BildNachweis extends StatelessWidget {
  const BildNachweis({
    super.key,
    required this.urheber,
    required this.lizenz,
    required this.seite,
  });
  final String urheber;
  final String lizenz;
  final String seite;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: seite.isEmpty
            ? null
            : () => unawaited(oeffneQuelle(context, seite)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
              seite.isEmpty && lizenz.isEmpty
                  ? 'Bild: $urheber'
                  : 'Bild: $urheber · $lizenz · Wikimedia Commons',
              style: TextStyle(
                  color: Colors.white60,
                  fontSize: 14,
                  decoration: seite.isEmpty ? null : TextDecoration.underline,
                  decorationColor: Colors.white24)),
        ),
      );
}

/// The picture alone, or next to the reader's photo.
class SymbolBildVergleich extends StatelessWidget {
  const SymbolBildVergleich({
    super.key,
    required this.name,
    required this.bild,
    required this.schmal,
    this.vollUrl = '',
    this.foto = false,
  });

  final String name;
  final Widget bild;

  /// Smaller version for the place next to the photo.
  final Widget schmal;

  /// Address of the picture to enlarge, empty if there is none.
  final String vollUrl;

  /// It is a photo, not a drawing.
  final bool foto;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Uint8List?>(
        valueListenable: symbolFoto,
        builder: (context, foto, _) {
          if (foto == null) return _antippen(context, bild);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.memory(
                      foto,
                      height: 180,
                      fit: BoxFit.cover,
                      semanticLabel: 'Dein Foto',
                      errorBuilder: (_, __, ___) => const SizedBox(height: 180),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(child: _antippen(context, schmal)),
              ]),
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: Colors.white70),
                onPressed: () => symbolFoto.value = null,
                icon: const Icon(Icons.close_rounded, size: 18),
                label: const Text('Dein Foto entfernen',
                    style: TextStyle(fontSize: 14)),
              ),
            ],
          );
        },
      );

  Widget _antippen(BuildContext context, Widget kind) {
    if (vollUrl.isEmpty || !symbolBilderAusNetz) return kind;
    return Semantics(
      button: true,
      hint: 'Vergrößern',
      child: GestureDetector(
        onTap: () => unawaited(_vergroessern(context)),
        child: kind,
      ),
    );
  }

  Future<void> _vergroessern(BuildContext context) => showDialog<void>(
        context: context,
        builder: (ctx) => Dialog(
          backgroundColor: Colors.black,
          insetPadding: const EdgeInsets.all(12),
          child: Stack(children: [
            InteractiveViewer(
              maxScale: 6,
              child: SymbolBildFlaeche(
                width: double.infinity,
                height: MediaQuery.sizeOf(ctx).height * 0.7,
                url: vollUrl,
                netzZuerst: true,
                foto: foto,
                label: 'Bild: $name',
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: IconButton(
                tooltip: 'Schließen',
                style: IconButton.styleFrom(backgroundColor: Colors.black54),
                icon: const Icon(Icons.close_rounded, color: Colors.white),
                onPressed: () => Navigator.pop(ctx),
              ),
            ),
          ]),
        ),
      );
}

/// Links into the four worlds, as kept in the table vorhang_symbols.
class _Querverweise extends StatelessWidget {
  const _Querverweise(this.id);
  final String id;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<SymbolDatenbank>(
        valueListenable: symbolDatenbank,
        builder: (_, db, __) {
          final refs = db.verweise[id] ?? const <String, String>{};
          if (refs.isEmpty) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const WissenTitel('Querverweise in die Welten'),
              for (final e in refs.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text.rich(
                    TextSpan(children: [
                      TextSpan(
                        text: '${_welten[e.key] ?? e.key}: ',
                        style: TextStyle(
                            color: _weltFarben[e.key] ?? symbolGold,
                            fontWeight: FontWeight.w600),
                      ),
                      TextSpan(text: e.value.replaceAll(' -- ', ', ')),
                    ]),
                    style: symbolText,
                  ),
                ),
            ],
          );
        },
      );
}
