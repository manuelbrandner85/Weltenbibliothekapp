// Questions about the constitution and the counting behind them. The traits
// are the ones the Charaka Samhita names for Vata, Pitta and Kapha (Vimana
// Sthana 8, verses 95 to 100); the questions made from them are ours.

enum Dosha {
  vata('Vata', 'Wind', 'beweglich, leicht, trocken, kühl'),
  pitta('Pitta', 'Feuer', 'heiß, scharf, wach, kraftvoll'),
  kapha('Kapha', 'Wasser und Erde', 'ruhig, fest, weich, ausdauernd');

  const Dosha(this.label, this.bild, this.worte);
  final String label;
  final String bild;
  final String worte;
}

class DoshaFrage {
  const DoshaFrage(
      this.id, this.teil, this.frage, this.vata, this.pitta, this.kapha);
  final String id;
  final String teil;
  final String frage;
  final String vata;
  final String pitta;
  final String kapha;

  String antwort(Dosha d) => switch (d) {
        Dosha.vata => vata,
        Dosha.pitta => pitta,
        Dosha.kapha => kapha,
      };
}

const _k = 'Dein Körper';
const _e = 'Essen und Wärme';
const _t = 'Tempo und Schlaf';
const _g = 'Gefühl und Denken';

const doshaFragen = <DoshaFrage>[
  DoshaFrage(
      'bau',
      _k,
      'Wie ist dein Körper gebaut?',
      'Schmal und leicht, ich nehme schwer zu',
      'Mittel, Muskeln und Gewicht halten sich die Waage',
      'Kräftig und fest, ich nehme leicht zu'),
  DoshaFrage('haut', _k, 'Wie fühlt sich deine Haut an?', 'Trocken und rau',
      'Warm und empfindlich, rötet sich schnell', 'Weich, glatt und kühl'),
  DoshaFrage(
      'flecken',
      _k,
      'Was fällt an deiner Haut auf?',
      'Sie wird schnell rissig',
      'Viele Leberflecken, Sommersprossen oder Pickel',
      'Kaum etwas, sie ist eher ebenmäßig'),
  DoshaFrage('haar', _k, 'Wie ist dein Haar?', 'Trocken und widerspenstig',
      'Fein, früh grau oder lichter', 'Dicht, kräftig und glänzend'),
  DoshaFrage('naegel', _k, 'Und deine Nägel?', 'Rau, brüchig oder rillig',
      'Weich und biegsam', 'Fest und glatt'),
  DoshaFrage('gelenke', _k, 'Wie sind deine Gelenke?', 'Sie knacken oft',
      'Locker und beweglich', 'Fest, gut gepolstert und stabil'),
  DoshaFrage('adern', _k, 'Siehst du Adern und Sehnen an deinen Händen?',
      'Ja, sehr deutlich', 'Ein wenig', 'Kaum'),
  DoshaFrage(
      'hunger',
      _e,
      'Wie ist dein Hunger?',
      'Mal stark, mal vergesse ich das Essen',
      'Groß, und ohne Essen werde ich gereizt',
      'Klein, ich kann gut eine Mahlzeit auslassen'),
  DoshaFrage('essen', _e, 'Wie isst du?', 'Schnell oder nebenbei',
      'Viel und oft', 'Langsam und in Ruhe'),
  DoshaFrage('durst', _e, 'Wie viel Durst hast du?', 'Das wechselt',
      'Viel, ich trinke oft', 'Wenig, ich muss ans Trinken denken'),
  DoshaFrage(
      'temperatur',
      _e,
      'Womit kommst du schlecht zurecht?',
      'Mit Kälte, ich friere schnell',
      'Mit Hitze',
      'Mit beidem komme ich gut klar'),
  DoshaFrage(
      'schweiss',
      _e,
      'Wie viel schwitzt du?',
      'Wenig, Hände und Füße sind eher kalt',
      'Viel, auch ohne Anstrengung',
      'Wenig und gleichmäßig'),
  DoshaFrage('schlaf', _t, 'Wie schläfst du?', 'Leicht, ich wache oft auf',
      'Kurz, aber gut', 'Tief und lange'),
  DoshaFrage('gang', _t, 'Wie bewegst du dich?', 'Schnell und viel',
      'Zielstrebig', 'Ruhig und gleichmäßig'),
  DoshaFrage(
      'stillsitzen',
      _t,
      'Kannst du still sitzen?',
      'Kaum, Füße oder Hände sind immer in Bewegung',
      'Ja, wenn mich etwas packt',
      'Ja, stundenlang'),
  DoshaFrage(
      'kraft',
      _t,
      'Wie steht es um deine Kraft?',
      'Kurze Schübe, dann bin ich müde',
      'Viel Einsatz, aber wenig Ausdauer',
      'Langsam in Gang, dann lange stark'),
  DoshaFrage(
      'beginnen',
      _t,
      'Wie fängst du Neues an?',
      'Sofort und mit Begeisterung',
      'Mit Plan und Ziel',
      'Erst nach langem Überlegen'),
  DoshaFrage(
      'sprechen',
      _g,
      'Wie sprichst du?',
      'Schnell, viel und mit Sprüngen',
      'Klar und auf den Punkt',
      'Langsam und mit ruhiger Stimme'),
  DoshaFrage(
      'lernen',
      _g,
      'Wie lernst du?',
      'Schnell verstanden, schnell vergessen',
      'Schnell verstanden und scharf durchdacht',
      'Langsam verstanden, nie mehr vergessen'),
  DoshaFrage(
      'stress',
      _g,
      'Was passiert bei Stress zuerst?',
      'Ich werde unruhig oder ängstlich',
      'Ich werde ungeduldig oder wütend',
      'Ich ziehe mich zurück und warte ab'),
  DoshaFrage(
      'aerger',
      _g,
      'Wie ist es mit Ärger?',
      'Kommt schnell und geht schnell',
      'Kommt heftig und kann treffen',
      'Kommt selten und geht langsam'),
  DoshaFrage(
      'bindung',
      _g,
      'Wie ist es mit Menschen und Vorlieben?',
      'Ich bin schnell begeistert und schnell weiter',
      'Ich weiß genau, was ich will',
      'Ich bleibe lange treu'),
  DoshaFrage(
      'veraenderung',
      _g,
      'Und wenn sich etwas ändert?',
      'Ich mag Abwechslung',
      'Ich nehme es in die Hand',
      'Ich brauche Zeit, um mich umzustellen'),
];

enum TypArt { einzel, doppel, ausgeglichen }

class DoshaErgebnis {
  const DoshaErgebnis(this.punkte);

  factory DoshaErgebnis.aus(Map<String, Dosha> antworten) => DoshaErgebnis({
        for (final d in Dosha.values)
          d: antworten.values.where((a) => a == d).length,
      });

  final Map<Dosha, int> punkte;

  int get summe => punkte.values.fold(0, (a, b) => a + b);

  /// Share in whole per cent; the three always add up to 100.
  Map<Dosha, int> get anteile {
    if (summe == 0) return {for (final d in Dosha.values) d: 0};
    final genau = {for (final d in Dosha.values) d: punkte[d]! * 100 / summe};
    final aus = {for (final e in genau.entries) e.key: e.value.floor()};
    final rest = [...Dosha.values]
      ..sort((a, b) => (genau[b]! - aus[b]!).compareTo(genau[a]! - aus[a]!));
    final fehlt = 100 - aus.values.fold<int>(0, (a, b) => a + b);
    for (final d in rest.take(fehlt)) {
      aus[d] = aus[d]! + 1;
    }
    return aus;
  }

  /// Strongest first; the same points keep the order Vata, Pitta, Kapha.
  List<Dosha> get folge => [...Dosha.values]..sort((a, b) {
      final p = punkte[b]!.compareTo(punkte[a]!);
      return p != 0 ? p : a.index.compareTo(b.index);
    });

  /// Close means: at most 3 of 23 answers apart (a good tenth).
  bool _nah(Dosha a, Dosha b) => (punkte[a]! - punkte[b]!) * 100 <= 14 * summe;

  TypArt get art {
    final [a, b, c] = folge;
    if (_nah(a, c)) return TypArt.ausgeglichen;
    return _nah(a, b) ? TypArt.doppel : TypArt.einzel;
  }

  /// The doshas that make the type.
  List<Dosha> get typ => switch (art) {
        TypArt.einzel => [folge.first],
        TypArt.doppel => folge.take(2).toList(),
        TypArt.ausgeglichen => folge,
      };

  String get titel => switch (art) {
        TypArt.einzel => folge.first.label,
        TypArt.doppel => '${folge[0].label} und ${folge[1].label}',
        TypArt.ausgeglichen => 'Alle drei im Gleichgewicht',
      };
}
