// What the user is looking at right now, so the mentor can answer about it.
//
// A page that shows content (lesson, book, article, tool result) calls
//   MentorKontext.setzen(welt: 'vorhang', titel: ..., text: ...)
// when its content is loaded and MentorKontext.loesen(titel) in dispose().
// The mentor button in the world's top bar opens the mentor with this
// context; the worker then answers about the page and names sources.
// The context itself is kept in memory only. The title of the page is also
// added to the user's path (MentorWeg, item 32): on this phone only, visible,
// deletable and switchable off in the mentor's memory sheet.

import 'dart:async';

import 'package:flutter/foundation.dart';

import 'wissensraum/mentor_weg.dart';

class MentorKontextDaten {
  const MentorKontextDaten(this.welt, this.titel, this.text);
  final String welt;
  final String titel;
  final String text;

  Map<String, dynamic> toJson() => {
        'titel': titel,
        'text': text.length > 1500 ? text.substring(0, 1500) : text,
      };
}

class MentorKontext {
  MentorKontext._();

  static final ValueNotifier<MentorKontextDaten?> aktuell =
      ValueNotifier<MentorKontextDaten?>(null);

  static void setzen({
    required String welt,
    required String titel,
    String text = '',
  }) {
    if (titel.trim().isEmpty) return;
    aktuell.value = MentorKontextDaten(welt, titel.trim(), text.trim());
    unawaited(MentorWeg.merken(welt: welt, titel: titel));
  }

  /// Clears the context, but only if it is still the one of [titel].
  static void loesen(String titel) {
    if (aktuell.value?.titel == titel.trim()) aktuell.value = null;
  }

  /// The context for [welt], or null when the user looks at another world.
  static MentorKontextDaten? fuer(String welt) {
    final k = aktuell.value;
    return k != null && k.welt == welt ? k : null;
  }
}
