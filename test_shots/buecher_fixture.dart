// A complete sample book and a service without network for the pictures of the
// library. The bindings come from pages_extra/, as the app gets them.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:weltenbibliothek/data/buecher/buch_katalog.dart';
import 'package:weltenbibliothek/services/buecher_service.dart';

const _absaetze = [
  'Als der alte Bibliothekar am Abend die letzte Lampe löschte, blieb nur das '
      'Mondlicht auf den Regalen liegen. Er kannte jedes Buch an seinem '
      'Geruch, an der Rauheit des Leinens, am Gewicht in der Hand, und er '
      'behauptete, die Bücher kennten auch ihn. An diesem Abend aber stand '
      'eines an einem Platz, den er nie vergeben hatte.',
  'Er nahm es heraus, wog es eine Weile und setzte sich ans Fenster. Auf dem '
      'Einband stand *kein Titel*, nur ein kleiner Baum war in das Leder '
      'geprägt, dessen Wurzeln ebenso weit reichten wie seine Krone.',
  '„Wer liest“, sagte er halblaut, „der fragt, und wer fragt, der findet '
      'selten, was er gesucht hat.“ Dann schlug er die erste Seite auf.',
  'Draußen ging der Wind durch die Linden, und vom Turm her schlug es zehn. '
      'Die Schrift war dunkel und klar, als wäre sie gestern gesetzt worden, '
      'und doch erzählte sie von einer Reise, die vor langer Zeit begonnen '
      'hatte: über das Gebirge, an den Flüssen entlang und bis an das Meer, '
      'das niemand aus dem Dorf je gesehen hatte.',
];

BuchInhalt beispielBuch(Buch b) => BuchInhalt.fromJson({
      'id': b.id,
      'title': b.titel,
      'subtitle': '',
      'author': b.autor,
      'year': b.jahr,
      'source': b.quelle,
      'chapters': [
        for (final (i, titel) in [
          'Vorrede',
          'Erstes Buch',
          'Das Buch ohne Titel',
          'Über das Gebirge',
          'Am Fluss',
          'Zweites Buch',
          'Das Meer',
          'Die Heimkehr',
        ].indexed)
          {
            'title': titel,
            'level': titel.endsWith('Buch') || i == 0 ? 1 : 2,
            'blocks': [
              for (final x in _absaetze) {'t': 'p', 'x': x},
              {'t': 'h', 'x': 'Was auf der zweiten Seite stand'},
              {'t': 'p', 'x': _absaetze[3]},
              {
                't': 'v',
                'x': 'Ein Blatt ist leicht,\nein Baum ist schwer,\n'
                    'ein Wort reicht weiter\nals das Meer.',
              },
              for (final x in _absaetze.reversed) {'t': 'p', 'x': x},
              {
                't': 'n',
                'x': '* Dieser Text ist ein Beispiel für die Bildprüfung.',
              },
            ],
          },
      ],
    });

class BeispielBuecher extends BuecherService {
  BeispielBuecher([this.papierton = 'hell']);

  final String papierton;

  @override
  Future<BuchInhalt> laden(String id) async => beispielBuch(buchMitId(id)!);

  @override
  Future<Uint8List?> bild(String pfad) async {
    final datei = File('pages_extra/buecher/$pfad');
    return datei.existsSync() ? datei.readAsBytesSync() : null;
  }

  @override
  Future<ui.Image?> papier() async {
    final bytes = await bild('papier.webp');
    if (bytes == null) return null;
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: 1080);
    return (await codec.getNextFrame()).image;
  }

  @override
  Future<Set<String>> aufDemHandy() async => {'darwin_arten'};

  @override
  Future<bool> istAufDemHandy(String id) async => id == 'darwin_arten';

  @override
  Future<LeseEinstellung> einstellung() async =>
      LeseEinstellung(papier: papierton);

  @override
  Future<BuchStand?> stand(String id) async => null;

  @override
  Future<void> merkeStand(String id, BuchStelle stelle, double anteil) async {}

  @override
  Future<List<BuchStand>> zuletzt({String? welt}) async => [
        for (final b in buchKatalog.where((b) => b.welt == welt).take(2))
          BuchStand(
            id: b.id,
            stelle: const BuchStelle(2, 0),
            anteil: 0.27,
            zeit: DateTime(2026, 12, 12),
          ),
      ];
}
