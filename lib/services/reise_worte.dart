// The end of a shamanic journey in the user's own terms: the question asked,
// the power animal that came along and what was written down afterwards.

import '../data/krafttiere.dart';
import '../data/spirit_practice.dart';
import 'eigene_worte.dart';

/// The power animal of the lexicon with this [name], null for own names.
Krafttier? krafttierNamens(String name) {
  final n = name.trim().toLowerCase();
  if (n.isEmpty) return null;
  for (final k in krafttiere) {
    if (k.name.toLowerCase() == n) return k;
  }
  return null;
}

/// Lexicon animals named in [text], e.g. "Wolf, ein alter Mann, Rabe".
List<Krafttier> krafttiereIn(String text) {
  final t = text.toLowerCase();
  return [
    for (final k in krafttiere)
      if (RegExp('(^|[^a-zäöüß])${RegExp.escape(k.name.toLowerCase())}'
              '(\$|[^a-zäöüß])')
          .hasMatch(t))
        k
  ];
}

/// [basis] for the world travelled, made personal.
PracticeWords reiseWorte(
  PracticeWords basis, {
  String frage = '',
  String tier = '',
  String notiz = '',
}) {
  final f = frage.trim();
  final t = tier.trim();
  final zitat = eigenesZitat([notiz]);
  final k = krafttierNamens(t);
  final meaning = StringBuffer();
  if (f.isNotEmpty) {
    meaning.write('Du bist mit deiner Frage „${kuerzeZitat(f, max: 120)}“ '
        'gereist. ');
  }
  if (t.isNotEmpty) {
    meaning.write(k == null
        ? '$t hat dich begleitet. '
        : '$t hat dich begleitet, es steht für '
            '${k.eigenschaften.join(', ')}. ');
  }
  if (zitat != null) {
    meaning.write('Du hast aufgeschrieben: „$zitat“ Das ist deine Antwort, '
        'nicht die eines Buches. ');
  }
  meaning.write(basis.meaning);

  final String today;
  if (zitat != null && f.isNotEmpty) {
    today = 'Leg deine Notiz neben deine Frage und schreib einen Satz: Was '
        'davon kann ich heute tun? Dann tu genau das.';
  } else if (k != null) {
    today = '${basis.today} Frag dich dabei: ${k.frage}';
  } else if (t.isNotEmpty) {
    today = '${basis.today} Frag dich dabei: Was würde $t an meiner Stelle '
        'heute tun?';
  } else {
    today = basis.today;
  }
  return PracticeWords(meaning.toString().trim(), today, basis.question);
}
