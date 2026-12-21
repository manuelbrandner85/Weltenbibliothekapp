import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/energie/geistfuehrer_lehre.dart';
import 'package:weltenbibliothek/data/energie/geistfuehrer_wege.dart';
import 'package:weltenbibliothek/services/energie/fruehere_leben_ablage.dart';
import 'package:weltenbibliothek/services/energie/fruehere_leben_reise.dart';
import 'package:weltenbibliothek/services/energie/geistfuehrer_galerie.dart';

ReiseNotiz _notiz(int tag, String name) => ReiseNotiz(
      id: '$tag',
      am: DateTime(2026, 1, tag),
      reise: 'wald',
      weg: const [],
      felder: {'name': name},
    );

void main() {
  test('several landscapes, every way ends and leads home', () {
    expect(geistfuehrerReisen.length, greaterThanOrEqualTo(4));
    expect(geistfuehrerReisen.map((r) => r.id).toSet().length,
        geistfuehrerReisen.length);
    for (final r in geistfuehrerReisen) {
      final ids = r.schritte.map((s) => s.id).toList();
      expect(ids.toSet().length, ids.length, reason: r.id);
      expect(ids, contains(r.rueckweg));
      expect(r.schritte.any((s) => s.wahl.length > 1), isTrue, reason: r.id);
      final besucht = <String>{};
      void geh(ReiseSchritt s) {
        if (!besucht.add(s.id)) return;
        for (final w in s.wahl) {
          expect(ids, contains(w.ziel), reason: r.id);
          geh(r.schritt(w.ziel));
        }
        if (s.wahl.isEmpty) {
          final n = r.nach(s);
          if (n == null) {
            expect(s.ende, isTrue, reason: '${r.id} ${s.id}');
          } else {
            geh(n);
          }
        }
      }

      geh(r.schritte.first);
      geh(r.schritt(r.rueckweg));
      expect(besucht, ids.toSet(), reason: r.id);

      final lauf = ReiseLauf(r)..sanftZurueck();
      for (var i = 0; i < 40 && !lauf.fertig; i++) {
        lauf.weiter();
      }
      expect(lauf.fertig, isTrue, reason: r.id);
    }
  });

  test('traditions have sources', () {
    expect(fuehrerLehren.length, greaterThanOrEqualTo(5));
    for (final l in fuehrerLehren) {
      expect(l.quellen, isNotEmpty);
      for (final q in l.quellen) {
        expect(q.url, startsWith('https://'));
      }
    }
  });

  test('guides that came more than once', () {
    final w = wiederkehrende([
      _notiz(1, 'maren'),
      _notiz(5, 'Maren '),
      _notiz(3, 'MAREN'),
      _notiz(2, 'Der Alte'),
      _notiz(4, 'Der Alte'),
      _notiz(6, 'Fuchs'),
      _notiz(7, ' '),
    ]);
    expect(w.map((e) => e.key), ['Maren', 'Der Alte']);
    expect(w.first.value, 3);
    expect(wiederkehrende(const []), isEmpty);
  });
}
