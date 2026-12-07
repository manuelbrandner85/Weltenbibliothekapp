// The small exercises of the day for people without a connection.

/// Thought of the day, then title, description and minutes of each exercise.
const offlineDays = <String, (String, List<(String, String, int)>)>{
  'morning': (
    'Der Tag ist noch frei. Such dir eine Sache aus, die heute zählt.',
    [
      (
        'Ans Fenster',
        'Öffne das Fenster und atme zehnmal langsam ein und aus.',
        3
      ),
      (
        'Ein Satz für heute',
        'Schreib auf, was dir heute wichtig ist. Ein Satz reicht.',
        5
      ),
      (
        'Ein paar Schritte',
        'Geh kurz vor die Tür und achte nur auf das, was du hörst.',
        10
      ),
    ],
  ),
  'afternoon': (
    'Die Mitte des Tages ist ein guter Moment, kurz anzuhalten.',
    [
      (
        'Schultern lockern',
        'Zieh die Schultern hoch, halte kurz und lass sie fallen. Fünfmal.',
        3
      ),
      (
        'Pause ohne Handy',
        'Trink ein Glas Wasser und schau dabei aus dem Fenster.',
        5
      ),
      (
        'Eins fertig machen',
        'Nimm dir eine kleine Aufgabe vor und bring sie zu Ende.',
        15
      ),
    ],
  ),
  'evening': (
    'Der Tag darf jetzt leiser werden.',
    [
      (
        'Drei gute Dinge',
        'Schreib drei Dinge auf, die heute gut waren. Kleine zählen auch.',
        5
      ),
      (
        'Licht runter',
        'Mach das Licht etwas dunkler und leg das Handy weg.',
        10
      ),
      (
        'Jemandem danken',
        'Schreib oder sag einem Menschen, wofür du ihm dankst.',
        5
      ),
    ],
  ),
  'night': (
    'Für heute ist genug getan.',
    [
      ('Ruhig ausatmen', 'Atme vier Takte ein und sechs aus. Zehn Runden.', 3),
      (
        'Kopf leeren',
        'Schreib auf, was dich noch beschäftigt. Morgen ist es auch noch da.',
        5
      ),
      (
        'Körper spüren',
        'Geh in Gedanken von den Füßen zum Kopf und lass überall locker.',
        10
      ),
    ],
  ),
};
