// 🏛️ GÖTTER-ORAKEL, 12-TAGE OLYMPISCHER PANTHEON
// Die 12 Olympier, Hesiod & Homer. Jeden Tag eine archetypische Energie.

import '../widgets/lesson_series_screen.dart';

const List<LessonSeriesEntry> olympianGods12 = [
  LessonSeriesEntry(
    code: 'g01',
    symbol: '⚡',
    title: 'Tag 1: Zeus',
    gott: 'Zeus',
    subtitle: 'Himmel · Donner · Souveränität',
    meaning:
        'König der Götter. Archetyp des reifen Herrschers, der Verantwortung '
        'trägt und Ordnung schafft. Schatten: Tyrannei, Untreue, Übergriff.',
    reflection:
        'In welchem Bereich deines Lebens bist du eigentlich schon König, '
        'lebst es aber noch nicht?',
  ),
  LessonSeriesEntry(
    code: 'g02',
    symbol: '👑',
    title: 'Tag 2: Hera',
    gott: 'Hera',
    subtitle: 'Ehe · Treue · Würde',
    meaning: 'Königin und Gattin. Archetyp der bewussten Partnerschaft, der '
        'Würde im Verbund. Schatten: Eifersucht, Rache, Verbitterung.',
    reflection:
        'Welche Vereinbarung in einer Beziehung darfst du gerade klar erneuern?',
  ),
  LessonSeriesEntry(
    code: 'g03',
    symbol: '🌊',
    title: 'Tag 3: Poseidon',
    gott: 'Poseidon',
    subtitle: 'Meer · Erdbeben · Tiefe',
    meaning: 'Gott der Meere und der unergründlichen Tiefen. Archetyp der '
        'rohen Emotion. Schatten: Wut-Stürme, Selbstmitleid-Wellen.',
    reflection:
        'Welche emotionale Welle schwillt gerade an, und wie surfst du sie?',
  ),
  LessonSeriesEntry(
    code: 'g04',
    symbol: '🌾',
    title: 'Tag 4: Demeter',
    gott: 'Demeter',
    subtitle: 'Erde · Ernte · Mutterliebe',
    meaning: 'Göttin der Fruchtbarkeit und mütterlichen Bindung. Archetyp '
        'des Nährens. Schatten: Klammern, Kontroll-Liebe, Trauer ohne Ende.',
    reflection: 'Was nährst du gerade, und wirst du selbst genährt?',
  ),
  LessonSeriesEntry(
    code: 'g05',
    symbol: '☀️',
    title: 'Tag 5: Apollon',
    gott: 'Apollon',
    subtitle: 'Sonne · Heilung · Kunst',
    meaning: 'Lichtgott, Heiler, Musen-Anführer. Archetyp der bewussten '
        'Schönheit und Klarheit. Schatten: Perfektionismus, Kühle.',
    reflection:
        'Welche Form von Schönheit oder Klarheit fehlt heute in deinem Leben?',
  ),
  LessonSeriesEntry(
    code: 'g06',
    symbol: '🏹',
    title: 'Tag 6: Artemis',
    gott: 'Artemis',
    subtitle: 'Mond · Wildnis · Unabhängigkeit',
    meaning: 'Jagende Mondgöttin, Schwester Apollons. Archetyp der wilden '
        'Frau, der intuitiven Stärke. Schatten: Isolation, Härte gegen Schwache.',
    reflection:
        'Wo in dir lebt eine wilde, ungezähmte Energie, die zu wenig Raum bekommt?',
  ),
  LessonSeriesEntry(
    code: 'g07',
    symbol: '⚔️',
    title: 'Tag 7: Ares',
    gott: 'Ares',
    subtitle: 'Krieg · Wut · Mut',
    meaning: 'Kriegsgott, von vielen verachtet, von wenigen verstanden. '
        'Archetyp des gerechten Zorns. Schatten: Blinde Aggression.',
    reflection: 'Welcher gesunde Zorn hat in dir keinen Ausdruck gefunden?',
  ),
  LessonSeriesEntry(
    code: 'g08',
    symbol: '💖',
    title: 'Tag 8: Aphrodite',
    gott: 'Aphrodite',
    subtitle: 'Liebe · Schönheit · Sinnlichkeit',
    meaning: 'Aus Meerschaum geboren. Archetyp der Liebe, die alles bewegt. '
        'Schatten: Verführung als Macht-Spiel, Eitelkeit.',
    reflection:
        'Wo verbietest du dir Sinnlichkeit, Schönheit, einfach Genießen?',
  ),
  LessonSeriesEntry(
    code: 'g09',
    symbol: '🔨',
    title: 'Tag 9: Hephaistos',
    gott: 'Hephaistos',
    subtitle: 'Feuer · Handwerk · Unvollkommenheit',
    meaning: 'Hinkender Schmiedegott. Archetyp des Schöpfers durch '
        'eigene Wunde, des Meisterhandwerks. Schatten: Verbitterung.',
    reflection:
        'Welche eigene "Unvollkommenheit" ist eigentlich deine Quelle der Kunst?',
  ),
  LessonSeriesEntry(
    code: 'g10',
    symbol: '🦉',
    title: 'Tag 10: Athene',
    gott: 'Athene',
    subtitle: 'Weisheit · Strategie · Handwerk',
    meaning: 'Aus Zeus\' Kopf entsprungen. Archetyp der klaren Strategie, '
        'der Mentor-Liebe. Schatten: Kopflastigkeit, Empathielosigkeit.',
    reflection:
        'Welche aktuelle Herausforderung braucht weniger Gefühl, mehr klare Strategie?',
  ),
  LessonSeriesEntry(
    code: 'g11',
    symbol: '🪽',
    title: 'Tag 11: Hermes',
    gott: 'Hermes',
    subtitle: 'Bote · Übersetzer · Trickster',
    meaning:
        'Schneller Götterbote, Reisende und Diebe, Übersetzer zwischen Welten. '
        'Archetyp der Kommunikation. Schatten: Manipulation, Oberflächlichkeit.',
    reflection: 'Welche Botschaft (an wen) trägst du seit Tagen unzugestellt?',
  ),
  LessonSeriesEntry(
    code: 'g12',
    symbol: '🍇',
    title: 'Tag 12: Dionysos',
    gott: 'Dionysos',
    subtitle: 'Wein · Ekstase · Auflösung',
    meaning:
        'Gott der Ekstase, des Theaters, der heiligen Trunkenheit. Archetyp der '
        'Auflösung des Egos. Schatten: Sucht, Wahnsinn, Maßlosigkeit.',
    reflection:
        'Wann hast du dich zuletzt erlaubt, dich völlig zu verlieren, bewusst?',
  ),
];
