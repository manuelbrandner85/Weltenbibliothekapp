// Entries of the knowledge rooms of Weltenbibliothek 7.0 for the app
// search: the rooms themselves, the chapters and stations of the history
// book and the traditions of the spiritual world library.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/wissensraum/epochen.dart';
import '../../data/wissensraum/weltbibliothek_spirituell.dart';
import '../../screens/wissensraum/geschichtsbuch_screen.dart';
import '../../screens/wissensraum/weltbibliothek_screen.dart';
import '../../screens/wissensraum/wr_raeume.dart';
import '../app_suche/app_suche.dart';

SuchOeffner _seite(Widget Function() bauen) =>
    (context) => Navigator.of(context).push<void>(
          MaterialPageRoute(builder: (_) => bauen()),
        );

List<SuchTreffer> wissensraumTreffer() => [
      for (final r in wissensRaeume)
        SuchTreffer(
          id: 'raum/${r.id}',
          titel: r.titel,
          untertitel: 'Wissensraum · ${r.kurz}',
          welt: '',
          worte: r.worte.join(' '),
          oeffnen: _seite(r.seite),
        ),
      for (var i = 0; i < epochen.length; i++) ...[
        SuchTreffer(
          id: 'kapitel/${epochen[i].id}',
          titel: epochen[i].titel,
          untertitel:
              'Geschichtsbuch · Kapitel ${i + 1} · ${epochen[i].zeitraum}',
          welt: 'ursprung',
          worte: epochen[i].einleitung,
          oeffnen: _seite(() => KapitelScreen(index: i)),
        ),
        for (final s in epochen[i].stationen)
          SuchTreffer(
            id: 'station/${epochen[i].id}/${s.jahr}',
            titel: s.titel,
            untertitel: 'Geschichtsbuch · ${s.wann}',
            welt: 'ursprung',
            worte: '${s.text} ${s.artikel}',
            oeffnen: _seite(() => KapitelScreen(index: i)),
          ),
      ],
      for (final t in spirituelleTraditionen)
        SuchTreffer(
          id: 'tradition/${t.id}',
          titel: t.name,
          untertitel:
              'Spirituelle Weltbibliothek · ${t.werke.length} Schriften',
          welt: t.welt,
          worte: '${t.einfuehrung} ${t.werke.map((w) => w.titel).join(' ')}',
          oeffnen: _seite(() => TraditionScreen(tradition: t)),
        ),
    ];
