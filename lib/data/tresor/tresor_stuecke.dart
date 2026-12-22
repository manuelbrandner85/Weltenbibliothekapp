// The exhibits of a file: long chapters, both versions, open questions, the
// course of events, photos, documents, messages word for word, recordings and
// the money trail. Rows of the table tresor_exhibits, read when a file opens.

import 'tresor_interaktiv.dart' show tresorBildErlaubt;
import 'tresor_look.dart' show TresorKapitel;
import 'tresor_modell.dart';

String _s(Object? v) => v == null ? '' : '$v';

/// Kind of a message, as it stands above it.
const tresorFormen = <String, String>{
  'brief': 'Brief',
  'telegramm': 'Telegramm',
  'email': 'E-Mail',
  'sms': 'SMS',
  'funk': 'Funkspruch',
  'aussage': 'Aussage',
  'vermerk': 'Vermerk',
  'rede': 'Rede',
  'anruf': 'Telefongespräch',
  'protokoll': 'Protokoll',
};

class TresorStueck {
  const TresorStueck({
    required this.id,
    required this.teil,
    required this.titel,
    this.text = '',
    this.zeit = '',
    this.bildUrl = '',
    this.bildQuelle = '',
    this.medienUrl = '',
    this.quelleTitel = '',
    this.quelleUrl = '',
    this.form = '',
    this.von = '',
    this.an = '',
    this.original = '',
    this.sprache = '',
    this.einordnung = '',
    this.wert = '',
    this.volltext = '',
    this.volltextOriginal = '',
    this.originalSprache = '',
    this.abschrift = const [],
    this.abschriftHinweis = '',
    this.zusammenfassung = '',
  });

  final String id;

  /// kapitel, andere, offiziell, frage, zeit, bild, dokument, nachricht, ton,
  /// video, geld or zahl.
  final String teil;
  final String titel;

  /// Always German; for a message its translation.
  final String text;
  final String zeit;
  final String bildUrl;
  final String bildQuelle;
  final String medienUrl;
  final String quelleTitel;
  final String quelleUrl;
  final String form;
  final String von;
  final String an;

  /// The words as they stand in the source.
  final String original;
  final String sprache;
  final String einordnung;

  /// The number itself for a figure.
  final String wert;

  /// The whole released document in German.
  final String volltext;

  /// The whole document in its own language; empty when only a short
  /// quotation of it is known.
  final String volltextOriginal;

  /// Language the document was written in.
  final String originalSprache;

  /// Transcript of a recording, in the format of [TresorAbschnitt.ausListe].
  final List<TresorAbschnitt> abschrift;

  /// How the transcript was made, for example "Zeitmarken ungefähr".
  final String abschriftHinweis;

  /// What a recording is about, when there is no transcript word for word.
  final String zusammenfassung;

  /// A photo shows only from a trusted place and with its credit.
  bool get hatBild =>
      bildQuelle.trim().isNotEmpty && tresorBildErlaubt(bildUrl);

  bool get hatOriginal => original.isNotEmpty && sprache != 'de';

  bool get hatVolltext => volltext.trim().isNotEmpty;

  /// The full text can be switched to its original words.
  bool get hatVolltextOriginal =>
      hatVolltext && volltextOriginal.isNotEmpty && originalSprache != 'de';

  /// The short original words stand under the text; not when they are the
  /// full text itself.
  bool get hatKurzOriginal =>
      original.isNotEmpty &&
      original.trim() != volltext.trim() &&
      original != volltextOriginal;

  /// Whole text the marks of this exhibit refer to: the description and,
  /// after it, the full text.
  String get markierQuelle =>
      !hatVolltext ? text : (text.isEmpty ? volltext : '$text\n\n$volltext');

  /// Where the full text starts in [markierQuelle].
  int get volltextVersatz => text.isEmpty ? 0 : text.length + 2;

  /// The recording is a file the app can play itself, not a web page.
  bool get spielbar {
    if (medienUrl.isEmpty) return false;
    final pfad = Uri.tryParse(medienUrl)?.path.toLowerCase() ?? '';
    return tresorMedienEndungen.any(pfad.endsWith);
  }

  /// Page to open outside when the recording cannot be played here: its
  /// own page, else the source; empty when there is neither.
  String get aufnahmeSeite {
    if (spielbar) return '';
    if (medienUrl.isNotEmpty) return medienUrl;
    return quelleUrl.startsWith('https://') ? quelleUrl : '';
  }

  factory TresorStueck.aus(Map m) {
    final d = m['data'] is Map ? m['data'] as Map : const {};
    final medien = _s(m['media_url']);
    final sprache = _s(d['sprache']);
    final original = _s(d['original']);
    final volltext = _s(d['full_de']);
    final ursprache =
        _s(d['original_lang']).isEmpty ? sprache : _s(d['original_lang']);
    // The original counts as the full text only when it is about as long;
    // often it is a single quoted sentence.
    var vollOriginal = _s(d['full_original']);
    if (vollOriginal.isEmpty &&
        volltext.isNotEmpty &&
        original.length * 2 >= volltext.length) {
      vollOriginal = original;
    }
    return TresorStueck(
      id: _s(m['id']),
      teil: _s(m['part']),
      titel: _s(m['title']),
      text: _s(m['body']),
      zeit: _s(m['date_text']),
      bildUrl: _s(m['image_url']),
      bildQuelle: _s(m['image_credit']),
      medienUrl: medien.startsWith('https://') ? medien : '',
      quelleTitel: _s(m['source_title']),
      quelleUrl: _s(m['source_url']),
      form: _s(d['form']),
      von: _s(d['von']),
      an: _s(d['an']),
      original: original,
      sprache: sprache,
      einordnung: _s(d['einordnung']),
      wert: _s(d['wert']),
      volltext: volltext,
      volltextOriginal:
          vollOriginal.trim() == volltext.trim() ? '' : vollOriginal,
      originalSprache: ursprache,
      abschrift: [
        for (final t in TresorAbschnitt.ausListe(d['transcript']))
          if (t.text.trim().isNotEmpty) t,
      ],
      abschriftHinweis: _s(d['transcript_note']),
      zusammenfassung: _s(d['summary']),
    );
  }
}

/// Endings of sound and film files the player can open.
const tresorMedienEndungen = <String>[
  '.mp3',
  '.mp4',
  '.m4a',
  '.m4v',
  '.aac',
  '.ogg',
  '.oga',
  '.ogv',
  '.opus',
  '.wav',
  '.webm',
  '.flac',
  '.mov',
  '.m3u8',
  '.mpd',
  '.mpeg',
  '.mpg',
];

/// One tray on the table of exhibits, with the parts that lie in it.
class TresorFach {
  const TresorFach(this.id, this.titel, this.teile);
  final String id;
  final String titel;
  final Set<String> teile;
}

/// The trays in the order they are shown.
const tresorFaecher = <TresorFach>[
  TresorFach('versionen', 'Zwei Versionen', {'andere', 'offiziell'}),
  TresorFach('bilder', 'Fotos', {'bild'}),
  TresorFach('dokumente', 'Dokumente', {'dokument'}),
  TresorFach('nachrichten', 'Im Wortlaut', {'nachricht'}),
  TresorFach('aufnahmen', 'Aufnahmen', {'ton', 'video'}),
  TresorFach('ablauf', 'Ablauf', {'zeit'}),
  TresorFach('fragen', 'Offene Fragen', {'frage'}),
  TresorFach('geld', 'Spur des Geldes', {'geld'}),
];

List<TresorStueck> tresorImFach(List<TresorStueck> alle, TresorFach fach) => [
      for (final s in alle)
        if (fach.teile.contains(s.teil)) s,
    ];

/// Line under the name of a tray.
String tresorFachSatz(TresorFach fach, int n) => switch (fach.id) {
      'versionen' => 'Was erzählt wird, was offiziell gilt',
      'bilder' => n == 1 ? '1 Foto' : '$n Fotos',
      'dokumente' => n == 1 ? '1 Unterlage' : '$n Unterlagen',
      'nachrichten' => n == 1 ? '1 Schriftstück' : '$n Schriftstücke',
      'aufnahmen' => n == 1 ? '1 Aufnahme' : '$n Aufnahmen',
      'ablauf' => n == 1 ? '1 Station' : '$n Stationen',
      'fragen' => n == 1 ? '1 Frage' : '$n Fragen',
      _ => n == 1 ? '1 Zahlung' : '$n Zahlungen',
    };

/// The chapters of „Ganze Geschichte“. The long ones replace the short story;
/// the other side of an older file stays in as well.
List<TresorKapitel> tresorLangeKapitel(
    TresorAkte e, List<TresorStueck> stuecke, List<TresorKapitel> kurz) {
  final lang = [
    for (final s in stuecke)
      if (s.teil == 'kapitel' && s.text.trim().isNotEmpty)
        TresorKapitel(s.titel, s.text.trim()),
  ];
  if (lang.isEmpty) return kurz;
  return [
    ...lang,
    if (e.gegen.trim().isNotEmpty)
      TresorKapitel('Die andere Seite', e.gegen.trim()),
  ];
}

/// The entry a recording is played with, with its transcript to read along.
/// Without a file to play it has no address, so no broken player opens.
TresorAkte tresorAufnahme(TresorAkte e, TresorStueck s) => TresorAkte(
      id: e.id,
      welt: e.welt,
      rubrik: e.rubrik,
      art: s.teil,
      titel: s.titel,
      url: s.quelleUrl,
      kurz: s.zusammenfassung.isEmpty
          ? s.text
          : [s.text, s.zusammenfassung].where((t) => t.isNotEmpty).join('\n\n'),
      sprache: s.sprache.isEmpty ? e.sprache : s.sprache,
      herkunft: s.quelleTitel,
      medienUrl: s.spielbar ? s.medienUrl : null,
      transkript: s.abschrift,
      abschriftHinweis: s.abschriftHinweis,
      quellen: [
        if (s.quelleUrl.startsWith('https://'))
          TresorQuelle(s.quelleTitel, s.quelleUrl),
      ],
    );
