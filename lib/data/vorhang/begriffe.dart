// Short explanations for the research tab. The full text of each topic is the
// lesson it points to, so nothing is told twice.

class Begriff {
  const Begriff(this.name, this.gruppe, this.text, this.lektion);

  final String name;
  final String gruppe;
  final String text;

  /// Code of the lesson with examples, sources and questions.
  final String lektion;
}

const vorhangBegriffe = [
  Begriff(
      '48 Gesetze der Macht',
      'Machtpsychologie',
      'Robert Greene sammelte 1998 Geschichten von Königen, Feldherren und Hochstaplern und machte daraus 48 Regeln. Gesetz 1 rät, den Vorgesetzten nicht in den Schatten zu stellen. Gesetz 26 rät, sich die Hände nicht schmutzig zu machen. Gesetz 33 rät, den wunden Punkt eines Menschen zu suchen. Wer die Regeln kennt, merkt schneller, wenn jemand sie gegen ihn benutzt.',
      'V-01'),
  Begriff(
      'Dunkle Triade',
      'Machtpsychologie',
      'So nennen Psychologen drei Eigenschaften, die oft zusammen auftreten: große Selbstliebe, kaltes Taktieren und wenig Mitgefühl. Menschen mit solchen Zügen können in manchen Berufen weit kommen, anderen schaden sie häufig. Es ist kein Wort, mit dem man jemanden im Alltag abstempeln sollte.',
      'V-08'),
  Begriff(
      'Rangordnung',
      'Machtpsychologie',
      'In jeder Gruppe merken Menschen schnell, auf wen die anderen hören. Das zeigt sich daran, wer unterbricht, wer wartet und wer am Ende entscheidet. Ansehen entsteht durch Druck, aber auch durch Können und Hilfe.',
      'V-05'),
  Begriff(
      'Framing',
      'Machtpsychologie',
      'Das Wort bedeutet Rahmen. Dieselbe Sache klingt anders, je nachdem, wie sie eingerahmt wird. In einem bekannten Versuch wählten 72 von 100 Menschen eine Maßnahme, die „200 von 600 rettet“. Als man dieselbe Maßnahme über die Toten beschrieb, wählten sie viel weniger.',
      'V-13'),
  Begriff(
      'Gaslighting',
      'Manipulation erkennen',
      'Jemand redet dir deine eigene Wahrnehmung aus, bis du dir selbst nicht mehr traust. Der Name kommt vom Theaterstück „Gas Light“ von Patrick Hamilton aus dem Jahr 1938. Es wurde 1940 in Großbritannien und 1944 in den USA verfilmt.',
      'V-07'),
  Begriff(
      'Love Bombing',
      'Manipulation erkennen',
      'Am Anfang bekommst du sehr viel Zuneigung in sehr kurzer Zeit. Das bindet dich, bevor du den Menschen oder die Gruppe richtig kennst. Echte Zuneigung hält auch aus, dass du langsamer machen möchtest.',
      'V-35'),
  Begriff(
      'DARVO',
      'Manipulation erkennen',
      'Die fünf Buchstaben stehen auf Englisch für leugnen, angreifen und die Rollen von Opfer und Täter vertauschen. Die Psychologin Jennifer Freyd prägte das Wort 1997. Auf Deutsch sagt man auch Schuldumkehr.',
      'V-08'),
  Begriff(
      'Sekten-Taktiken',
      'Manipulation erkennen',
      'Robert Lifton beschrieb 1961 acht Merkmale sehr enger Gruppen. Dazu gehören überwachte Kontakte, eine eigene Sprache und eine Lehre, die niemand anzweifeln darf. Eine einfache Faustregel: Je mehr du verlierst, wenn du gehst, desto mehr Macht hat die Gruppe über dich.',
      'V-32'),
  Begriff(
      'Harvard-Konzept',
      'Verhandeln und überzeugen',
      'Roger Fisher und William Ury beschrieben 1981, wie man hart in der Sache und freundlich zum Menschen verhandelt. Man fragt nicht nur, was jemand fordert, sondern warum. Oft passen die Gründe besser zusammen als die Forderungen.',
      'V-12'),
  Begriff(
      'Chris Voss',
      'Verhandeln und überzeugen',
      'Voss verhandelte für das FBI in Entführungsfällen. Er spiegelt die letzten Worte des anderen, benennt dessen Gefühl und fragt mit „Wie“ und „Was“ statt mit „Warum“. So fühlt sich der andere verstanden und redet weiter.',
      'V-11'),
  Begriff(
      'Cialdini: die sieben Hebel',
      'Verhandeln und überzeugen',
      'Robert Cialdini beschrieb 1984 sechs Wege, wie Menschen zum Ja gebracht werden: Gegenseitigkeit, Beständigkeit, andere machen es auch, Sympathie, Ansehen und Knappheit. 2016 fügte er einen siebten hinzu: das Gefühl, zusammenzugehören.',
      'V-06'),
  Begriff(
      'Umdeuten',
      'Verhandeln und überzeugen',
      'Ein anderer Blick auf dieselbe Sache kann helfen. Aus „Ich bin durchgefallen“ wird „Ich weiß jetzt, was ich noch üben muss“. Unehrlich wird es, wenn damit ein echter Schaden verschwinden soll.',
      'V-13'),
  Begriff(
      'Kurze Gesichtsausdrücke',
      'Körpersprache',
      'Manchmal huscht ein Gefühl für weniger als eine halbe Sekunde über ein Gesicht. Paul Ekman machte diese Beobachtung bekannt. Einen Lügner erkennt man daran nicht sicher, denn der Grund für das Gefühl steht nicht im Gesicht.',
      'V-16'),
  Begriff(
      'Breite Haltung',
      'Körpersprache',
      '2010 hieß es, zwei Minuten in einer breiten Haltung veränderten Hormone. Als ein anderes Team es 2015 mit mehr Menschen prüfte, fand es das nicht. Übrig blieb: Viele fühlen sich danach etwas stärker.',
      'V-18'),
  Begriff(
      'Lügen erkennen',
      'Körpersprache',
      'Aus 206 Arbeiten mit über 24.000 Teilnehmern ergab sich: Im Schnitt lagen Menschen in 54 von 100 Fällen richtig. Das ist kaum besser als eine Münze. Mehr hilft es, nach überprüfbaren Einzelheiten zu fragen.',
      'V-17'),
  Begriff(
      'Die Stimme',
      'Körpersprache',
      'Wie jemand spricht, wirkt oft so stark wie das, was er sagt. Margaret Thatcher nahm Unterricht bei einem Stimmlehrer des Theaters. Eine ruhige Stimme ist aber kein Beweis, dass jemand recht hat.',
      'V-20'),
  Begriff(
      'Sunzi',
      'Strategisches Denken',
      'Die alte chinesische Schrift „Die Kunst des Krieges“ rät, erst sich selbst und den anderen zu kennen. Am besten gewinnt, wer nicht kämpfen muss. Heute lesen sie auch Menschen, die verhandeln oder eine Firma führen.',
      'V-21'),
  Begriff(
      'OODA-Schleife',
      'Strategisches Denken',
      'Der amerikanische Flieger John Boyd teilte schnelles Entscheiden in vier Schritte: beobachten, einordnen, entscheiden, handeln. Danach beginnt es von vorn. Wichtig ist der zweite Schritt, denn dort täuschen wir uns am leichtesten.',
      'V-23'),
  Begriff(
      'Spieltheorie',
      'Strategisches Denken',
      'Sie rechnet aus, was geschieht, wenn das Ergebnis auch von anderen abhängt. Im Gefangenendilemma schaden sich beide, obwohl jeder für sich klug handelt. Treffen sich zwei immer wieder, lohnt es sich oft, fair zu sein.',
      'V-22'),
  Begriff(
      'In Zusammenhängen denken',
      'Strategisches Denken',
      'Viele Probleme kommen zurück, weil man nur am Ende der Kette dreht. Ein Bild mit Pfeilen hilft: Was verstärkt sich selbst, was bremst, und was kommt verspätet an?',
      'V-24'),
  Begriff(
      'Der Schatten',
      'Schattenarbeit',
      'C. G. Jung nannte so die Seiten, die wir an uns nicht sehen wollen. Sie verschwinden nicht, sondern melden sich auf Umwegen. Es hilft schon, sie ohne Scham zu benennen.',
      'V-26'),
  Begriff(
      'Projektion',
      'Schattenarbeit',
      'Manchmal stört uns an anderen etwas, das wir bei uns selbst nicht mögen. Das ist kein Gesetz. Der andere kann sich auch wirklich schlecht benehmen. Die Frage an dich lohnt sich trotzdem.',
      'V-28'),
  Begriff(
      'Der goldene Schatten',
      'Schattenarbeit',
      'Nicht nur Schlechtes wird versteckt. Was du an anderen bewunderst, kann eine Seite sein, die du dir selbst nicht zutraust. Such dir eine davon aus und gib ihr diese Woche einen kleinen Platz.',
      'V-29'),
  Begriff(
      'Der innere Kritiker',
      'Schattenarbeit',
      'Das ist die Stimme, die sagt: „Du bist nicht gut genug.“ Oft klingt sie wie jemand von früher. Du kannst sie fragen, wovor sie dich schützen will. Wenn sie dich dauerhaft quält, sprich mit einem Arzt oder einer Therapeutin.',
      'V-27'),
];
