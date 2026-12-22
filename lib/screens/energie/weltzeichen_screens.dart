// Signs from other parts of the world for a birth date: China, the Maya and
// the tree circle, India, and Feng Shui with Nine Star Ki. Each one also
// shows how it stands today: the Maya day, the star of the year and the
// next vedic period.

import 'dart:convert';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/krafttier_bilder.dart';
import '../../data/weltzeichen_texte.dart';
import '../../services/chinesischer_kalender.dart';
import '../../services/feng_shui.dart';
import '../../services/maya_kalender.dart';
import '../../services/vedisch.dart';
import '../../services/weltzeichen_alltag.dart';
import '../../widgets/energie/geburt_seite.dart';
import '../../widgets/energie/rechenweg_box.dart';
import '../../widgets/spirit/fachwort.dart';
import '../../widgets/spirit_for_you.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../shared/akten/akten_screen.dart';

String _grad(double v) => v.toStringAsFixed(1).replaceAll('.', ',');

/// Technical words of a card, each one explained on tap.
class _Fachwoerter extends StatelessWidget {
  const _Fachwoerter(this.woerter);

  /// Word and its explanation.
  final List<(String, String)> woerter;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 14,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Text('Antippen erklärt:', style: geburtKlein),
          for (final (wort, erklaerung) in woerter)
            Fachwort(wort, erklaerung: erklaerung, style: geburtKlein),
        ],
      );
}

const _fwSaeule = (
  'Säule',
  'Eine Säule ist ein Paar aus einem Himmelsstamm und einem Erdzweig. Es '
      'gibt vier: für das Jahr, den Monat, den Tag und die Stunde deiner '
      'Geburt. Zusammen heißen sie Ba Zi, „acht Zeichen“.'
);
const _fwStamm = (
  'Himmelsstamm',
  'Der obere Teil einer Säule. Es gibt zehn Stämme: jedes der fünf '
      'Elemente einmal als Yang und einmal als Yin. Im Namen steht er vorn, '
      'zum Beispiel „Jia“ in Jia-Zi.'
);
const _fwZweig = (
  'Erdzweig',
  'Der untere Teil einer Säule. Es gibt zwölf Zweige, einer für jedes der '
      'zwölf Tiere. Im Namen steht er hinten, zum Beispiel „Zi“ (Ratte) in '
      'Jia-Zi.'
);
const _fwTagesmeister = (
  'Tagesmeister',
  'Der Himmelsstamm deiner Tagessäule. Im Ba Zi steht er für dich selbst, '
      'alle anderen Zeichen werden von ihm aus gelesen.'
);
const _fwYinYang = (
  'Yin und Yang',
  'Zwei Seiten von allem: Yang ist nach außen gerichtet, hell und tätig, '
      'Yin nach innen gerichtet, ruhig und aufnehmend. Keine ist besser.'
);

/// Yang turns outward, Yin inward: what that adds to the day master.
const _yinYangSinn = {
  true: 'Als Yang zeigt sich das eher nach außen: du gehst auf Dinge zu.',
  false: 'Als Yin zeigt sich das eher nach innen: du wirkst leise und '
      'beständig.',
};

// ── China ────────────────────────────────────────────────────────────────

/// Real animal photos by sign. Drache, Ziege and Affe have none in the app.
const _tierFotos = {
  'Ratte': 'Maus',
  'Büffel': 'Kuh',
  'Tiger': 'Tiger',
  'Hase': 'Hase',
  'Schlange': 'Schlange',
  'Pferd': 'Pferd',
  'Hahn': 'Hahn',
  'Hund': 'Hund',
  'Schwein': 'Wildschwein',
};

const _tierFotoSatz = {
  'Ratte': 'Im Chinesischen ist es dasselbe Wort für Ratte und Maus.',
  'Büffel': 'Das Zeichen heißt auch Rind.',
};

class ChinesischScreen extends StatelessWidget {
  const ChinesischScreen({super.key, this.daten});

  /// For pictures and tests.
  final GeburtDaten? daten;

  Widget _saeule(String label, Saeule s, {Saeule? oder}) => ZeichenZeile(
        label,
        '${s.deutsch}${oder == null ? '' : ' oder ${oder.deutsch}'}'
        '\n${s.name}',
      );

  List<Widget> _ergebnis(BuildContext context, GeburtDaten d) {
    final jahr = tierjahr(d.local);
    final tier = jahr.saeule;
    final text = tierTexte[tier.zweig];
    final foto = krafttierBilder[_tierFotos[tier.tier]];
    final fotoSatz = _tierFotoSatz[tier.tier];
    final s = vierSaeulen(
      local: d.local,
      utc: d.utc,
      zeitBekannt: d.zeitBekannt,
      longitude: d.person.longitude,
    );
    final elemente = s.elemente;
    final meiste = elemente.values.reduce((a, b) => a > b ? a : b);
    final stark = [
      for (final e in elemente.entries)
        if (e.value == meiste) e.key,
    ];
    final fehlt = [
      for (final e in elemente.entries)
        if (e.value == 0) e.key,
    ];
    final vorNeujahr = jahr.beginn.year < d.local.year;
    final meister = s.tag;
    return [
      ZeichenKarte(
        titel: 'Dein Tierzeichen',
        wert: tier.deutsch,
        children: [
          Text(
            'Dein chinesisches Jahr lief vom ${datumLang(jahr.beginn)} bis zum '
            '${datumLang(jahr.ende)}.',
            style: geburtText,
          ),
          if (vorNeujahr)
            const Text(
                'Du bist vor dem Neujahrsfest geboren. Deshalb zählt für dich '
                'noch das Jahr davor.',
                style: geburtText),
          if (foto != null) AktenBildKarte(WBWorld.energie, foto),
          if (fotoSatz != null) Text(fotoSatz, style: geburtKlein),
        ],
      ),
      ZeichenKarte(
        titel: 'Ba Zi',
        wert: s.stunde == null ? 'Deine drei Säulen' : 'Deine vier Säulen',
        children: [
          const Text(
              'Jede Säule verbindet ein Element mit einem Tier. Der Tag steht '
              'für dich selbst, das Jahr für deine Herkunft, der Monat für '
              'deine Arbeit, die Stunde für deine Pläne.',
              style: geburtText),
          const _Fachwoerter([_fwSaeule, _fwStamm, _fwZweig]),
          Column(children: [
            _saeule('Jahr', s.jahr, oder: s.jahrAndere),
            _saeule('Monat', s.monat, oder: s.monatAndere),
            _saeule('Tag', s.tag),
            if (s.stunde != null) _saeule('Stunde', s.stunde!),
          ]),
          if (s.stunde == null)
            const OffenHinweis(
                'Für die vierte Säule fehlt die Geburtszeit. Du kannst sie in '
                'deinem Profil nachtragen.'),
          if (s.jahrAndere != null || s.monatAndere != null)
            const OffenHinweis(
                'Am Tag der Geburt wechselte der Abschnitt. Deshalb sind zwei '
                'Säulen möglich.'),
          if (s.stundeNachSonne != null)
            OffenHinweis(
                'Wir nehmen die Uhr am Geburtsort. Manche rechnen mit dem '
                'Stand der Sonne. Dann wäre die Stunde '
                '${s.stundeNachSonne!.deutsch}.'),
          if (!s.jahr.gleich(tier))
            OffenHinweis(
                'Hier steht beim Jahr ein anderes Tier als oben. Das ist '
                'richtig: Das Tierzeichen beginnt mit dem Neujahrsfest, die '
                'Säule mit dem Sonnenstand um den 4. Februar.'),
        ],
      ),
      ZeichenKarte(
        titel: 'Dein Tagesmeister',
        wert: '${meister.element} als ${meister.yang ? 'Yang' : 'Yin'}',
        children: [
          Text(
              'Über deinem Geburtstag steht ${himmelsstaemme[meister.stamm]}, '
              'das ist ${meister.element} als ${meister.yang ? 'Yang' : 'Yin'}. '
              '${elementTexte[meister.element]}',
              style: geburtText),
          Text(_yinYangSinn[meister.yang]!, style: geburtText),
          if (elemente[meister.element]! > 1)
            Text(
                '${meister.element} kommt in deinen Säulen '
                '${elemente[meister.element]}-mal vor. Es ist also auch sonst '
                'kräftig bei dir.',
                style: geburtKlein),
          const _Fachwoerter([_fwTagesmeister, _fwYinYang]),
        ],
      ),
      ZeichenKarte(
        titel: 'Fünf Elemente',
        wert: 'Am stärksten: ${stark.join(' und ')}',
        children: [
          Column(children: [
            for (final e in elemente.entries)
              ZeichenZeile(
                e.key,
                e.value == 0 ? 'nicht dabei' : '${e.value}-mal',
                stark: e.value == meiste,
              ),
          ]),
          if (fehlt.isNotEmpty)
            Text(
                'Nicht dabei: ${fehlt.join(' und ')}. Das ist nichts '
                'Schlechtes. Viele haben nicht alle fünf.',
                style: geburtKlein),
        ],
      ),
      SpiritForYou(
        meaning: '${text.sinn} Dein Tagesmeister ist ${meister.element}. '
            '${elementTexte[meister.element] ?? ''}',
        today: text.heute,
        question: 'Was davon erkennst du an dir wieder?',
        source: 'Chinesisches Horoskop',
      ),
      const SizedBox(height: 6),
      RechenwegBox(
        tool: 'Chinesisches Horoskop',
        ueberlieferung: 'chinesisch',
        accent: geburtAkzent,
        schritte: [
          RechenSchritt('Tierzeichen', tier.deutsch,
              merken: d.istIch,
              rechnung: 'Das neue Jahr beginnt mit dem Neumond im zweiten '
                  'Monat nach der Wintersonnenwende, nach der Zeit in China. '
                  'Das war am ${datumLang(jahr.beginn)}.'),
          RechenSchritt(
              'Jahr und Monat der Säulen', '${s.jahr.name}, ${s.monat.name}',
              merken: false,
              rechnung: 'Das Jahr beginnt, wenn die Sonne bei 315 Grad steht. '
                  'Danach beginnt alle 30 Grad ein neuer Monat. Der Wechsel '
                  'ist auf etwa eine Viertelstunde genau berechnet.'),
          RechenSchritt('Tagessäule', s.tag.name,
              merken: false,
              rechnung: 'Die Tage laufen seit alter Zeit in einer Runde von '
                  '60. Der 1. Januar 2000 war Wu-Wu. Der Tag beginnt hier um '
                  'Mitternacht.'),
          RechenSchritt('Tagesmeister',
              '${meister.element} (${meister.yang ? 'Yang' : 'Yin'})',
              merken: d.istIch,
              rechnung: 'Der Stamm der Tagessäule ist '
                  '${himmelsstaemme[meister.stamm]}. Die zehn Stämme gehören '
                  'paarweise zu Holz, Feuer, Erde, Metall und Wasser, der '
                  'erste jedes Paars ist Yang, der zweite Yin.'),
          if (s.stunde != null)
            RechenSchritt('Stundensäule', s.stunde!.name,
                merken: false,
                rechnung: 'Eine chinesische Stunde dauert zwei Stunden. Die '
                    'erste geht von 23 bis 1 Uhr. Ab 23 Uhr zählt für die '
                    'Stunde schon der nächste Tag.'),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) => GeburtSeite(
        titel: 'Chinesisches Horoskop',
        einleitung: 'In China zählen zwölf Tiere und fünf Elemente. Das Jahr '
            'beginnt dort nicht am 1. Januar, sondern mit einem Neumond im '
            'Winter. Darum rechnen wir deinen Tag genau nach.',
        ausschnitt: -0.2,
        daten: daten,
        ergebnis: _ergebnis,
      );
}

// ── Maya and the tree circle ─────────────────────────────────────────────

class MayaKeltenScreen extends StatelessWidget {
  const MayaKeltenScreen({super.key, this.daten, this.jetzt});

  final GeburtDaten? daten;
  final DateTime? jetzt;

  List<Widget> _ergebnis(BuildContext context, GeburtDaten d) {
    final tag = mayaTag(d.local);
    final maya = mayaTexte[tag.zeichen];
    final baum = baumFuer(d.local);
    final now = jetzt ?? DateTime.now();
    final naechster = naechsterMayaTag(d.local, now);
    final v = mayaVergleich(d.local, now);
    final heuteText = mayaTexte[v.heute.zeichen];
    return [
      ZeichenKarte(
        titel: 'Dein Tag bei den Maya',
        wert: tag.name,
        children: [
          Text('Das Zeichen steht für: ${maya.bild}. ${maya.sinn}',
              style: geburtText),
          Text(
              'Dein Tag kommt alle 260 Tage wieder. Das nächste Mal am '
              '${datumLang(naechster)}.',
              style: geburtText),
          const OffenHinweis(
              'Im Netz gibt es auch einen „Maya-Kalender“ aus dem Jahr 1990, '
              'Dreamspell genannt. Er zählt anders und nennt dir ein anderes '
              'Zeichen. Wir nehmen die alte Zählung, die im Hochland von '
              'Guatemala bis heute gilt.'),
        ],
      ),
      ZeichenKarte(
        titel: 'Heute bei den Maya',
        wert: v.gleicherTag ? '${v.heute.name}: dein Tag' : v.heute.name,
        children: [
          ZeichenZeile('Heute', '${v.heute.name}, ${heuteText.bild}',
              stark: v.gleicherTag),
          ZeichenZeile('Dein Tag', '${v.deiner.name}, ${maya.bild}'),
          Text(
              v.gleicherTag
                  ? 'Heute ist genau dein Tag. Er kommt nur alle 260 Tage. '
                      'Viele in Guatemala feiern ihn wie einen kleinen '
                      'Geburtstag.'
                  : v.gleichesZeichen
                      ? 'Heute steht dein Zeichen am Himmel, nur mit einer '
                          'anderen Zahl. Dein ganzer Tag kommt in '
                          '${v.tageBis} Tagen.'
                      : v.gleicherTon
                          ? 'Heute hat dieselbe Zahl wie dein Tag, '
                              '${v.heute.zahl}, aber ein anderes Zeichen. '
                              'Dein ganzer Tag kommt in ${v.tageBis} Tagen.'
                          : 'Heute steht ein anderes Zeichen. Dein Tag kommt '
                              'in ${v.tageBis} Tagen wieder.',
              style: geburtText),
          if (!v.gleicherTag)
            Text('Das Zeichen von heute steht für: ${heuteText.sinn}',
                style: geburtKlein),
          const _Fachwoerter([
            (
              'Zahl',
              'Bei den Maya läuft eine Zahl von 1 bis 13 neben den 20 Zeichen '
                  'her. Nach 13 beginnt sie wieder bei 1. Erst nach 260 '
                  'Tagen treffen dieselbe Zahl und dasselbe Zeichen wieder '
                  'zusammen.'
            ),
            (
              'Tzolkin',
              'So heißt die Runde von 260 Tagen. Sie wird im Hochland von '
                  'Guatemala bis heute gezählt.'
            ),
          ]),
        ],
      ),
      ZeichenKarte(
        titel: 'Dein Baum im Baumkreis',
        wert: baum.name,
        children: [
          Text(baum.sinn, style: geburtText),
          if (baum.anderswo.isNotEmpty)
            Text('In anderen Listen steht hier: ${baum.anderswo}.',
                style: geburtKlein),
          const OffenHinweis(
              'Ehrlich gesagt: Der Baumkreis ist nicht keltisch. Er wurde im '
              '20. Jahrhundert erfunden und stand um 1971 in einer '
              'französischen Zeitschrift. Schön ist er trotzdem.'),
        ],
      ),
      SpiritForYou(
        meaning: 'Als Maya-Zeichen: ${maya.sinn}\n\n'
            'Als Baum im Baumkreis: ${baum.sinn}',
        today: v.gleicherTag
            ? 'Heute ist dein Maya-Tag. ${maya.heute}'
            : maya.heute,
        question: 'Welches der beiden Bilder passt besser zu dir?',
        source: 'Maya und Baumkreis',
      ),
      const SizedBox(height: 6),
      RechenwegBox(
        tool: 'Maya und Baumkreis',
        ueberlieferung: 'maya',
        accent: geburtAkzent,
        schritte: [
          RechenSchritt('Maya-Tag', tag.name,
              merken: d.istIch,
              rechnung: 'Zahlen von 1 bis 13 und 20 Zeichen laufen '
                  'nebeneinander her. Am 21. Dezember 2012 war 4 Ahau. Von '
                  'dort zählen wir zu deinem Tag.'),
          RechenSchritt('Lange Zählung', tag.langeZaehlung,
              merken: false,
              rechnung: 'So hätten die Maya dein Datum in Stein gemeißelt.'),
          RechenSchritt('Heute', v.heute.name,
              merken: false,
              rechnung: v.gleicherTag
                  ? 'Genauso gezählt für heute: Der Abstand zu deinem '
                      'Geburtstag ist durch 260 teilbar. Heute ist dein Tag.'
                  : 'Genauso gezählt für heute. Bis zu deinem Tag sind es '
                      '${v.tageBis} Tage: So viel fehlt dem Abstand zu deinem '
                      'Geburtstag noch bis zur nächsten vollen Runde von 260.'),
        ],
      ),
      const SizedBox(height: 6),
      RechenwegBox(
        tool: 'Maya und Baumkreis',
        ueberlieferung: 'baumkreis',
        accent: geburtAkzent,
        schritte: [
          RechenSchritt('Baum', baum.name,
              merken: d.istIch,
              rechnung: 'Der Baum hängt nur von Tag und Monat ab.'),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) => GeburtSeite(
        titel: 'Maya und Baumkreis',
        einleitung: 'Zwei Zeichen, für die dein Geburtstag genügt: der Tag im '
            'alten Kalender der Maya und dein Baum im Baumkreis.',
        daten: daten,
        ergebnis: _ergebnis,
      );
}

// ── India ────────────────────────────────────────────────────────────────

class VedischScreen extends StatelessWidget {
  const VedischScreen({super.key, this.daten, this.jetzt});

  final GeburtDaten? daten;
  final DateTime? jetzt;

  String _monat(DateTime d) => '${monatsnamen[d.month - 1]} ${d.year}';

  static const _fwDasha = (
    'Lebensphase',
    'Auf Sanskrit Dasha. Neun Planeten regieren nacheinander dein Leben, '
        'jeder eine feste Zahl von Jahren, zusammen 120. Mit welchem es '
        'beginnt, hängt vom Mondhaus bei deiner Geburt ab.'
  );
  static const _fwTeil = (
    'kleiner Abschnitt',
    'Auf Sanskrit Antardasha. Jede große Phase ist noch einmal in neun '
        'Abschnitte geteilt, im selben Verhältnis wie die 120 Jahre.'
  );
  static const _fwMondhaus = (
    'Mondhaus',
    'Auf Sanskrit Nakshatra. Der Mond läuft in rund 27 Tagen einmal um den '
        'Himmel. Dieser Weg ist in 27 gleich große Häuser geteilt.'
  );

  List<Widget> _phasen(GeburtDaten d, DateTime now) {
    final alle = lebensphasen(d.utc);
    Lebensphase? jetzige;
    for (final p in alle) {
      if (p.enthaelt(now)) jetzige = p;
    }
    Lebensphase? teil;
    if (jetzige != null) {
      for (final p in teilphasen(jetzige)) {
        if (p.enthaelt(now)) teil = p;
      }
    }
    final naechste = naechstePhase(d.utc, now);
    return [
      ZeichenKarte(
        titel: 'Deine Lebensphase jetzt',
        wert: jetzige == null ? 'Nach 120 Jahren' : 'Zeit von ${jetzige.name}',
        children: [
          if (jetzige != null)
            Text(
                'Sie geht bis ${_monat(jetzige.bis)}. '
                '${phasenTexte[jetzige.name]!.sinn}',
                style: geburtText),
          if (teil != null)
            Text(
                'Darin läuft gerade ein kleiner Abschnitt von ${teil.name}, '
                'bis ${_monat(teil.bis)}.',
                style: geburtText),
          const _Fachwoerter([_fwDasha, _fwTeil]),
        ],
      ),
      if (naechste.naechste != null || naechste.teilNaechste != null)
        ZeichenKarte(
          titel: 'Was als Nächstes beginnt',
          wert: naechste.teilNaechste == null
              ? 'Zeit von ${naechste.naechste!.name}'
              : 'Ab ${_monat(naechste.teilNaechste!.von)}: '
                  '${naechste.teilNaechste!.name}',
          children: [
            if (naechste.teilNaechste case final t?)
              Text(
                  'Im ${_monat(t.von)} beginnt der kleine Abschnitt von '
                  '${t.name}. Er dauert bis ${_monat(t.bis)}. '
                  '${phasenTexte[t.name]!.sinn}',
                  style: geburtText),
            if (naechste.naechste case final n?)
              Text(
                  'Deine nächste große Phase ist die Zeit von ${n.name}. Sie '
                  'beginnt im ${_monat(n.von)} und dauert '
                  '${dashaJahre[n.herrscher]} Jahre. '
                  '${phasenTexte[n.name]!.sinn}',
                  style: geburtText),
            const Text(
                'Ein Wechsel kündigt sich nicht über Nacht an. Die Lehre '
                'sagt: Das Neue wird über einige Monate spürbar.',
                style: geburtKlein),
          ],
        ),
      ZeichenKarte(
        titel: 'Alle neun Phasen',
        wert: 'Dein Weg in 120 Jahren',
        children: [
          Column(children: [
            for (final p in alle)
              ZeichenZeile(
                p.name,
                '${_monat(p.von)} bis ${_monat(p.bis)}',
                stark: p == jetzige,
              ),
          ]),
          const OffenHinweis(
              'Die Grenzen sind auf einige Wochen genau. Ist die Geburtszeit '
              'gerundet, verschieben sie sich. Ketu und Rahu sind die beiden '
              'Mondknoten.'),
        ],
      ),
    ];
  }

  List<Widget> _ergebnis(BuildContext context, GeburtDaten d) {
    final now = (jetzt ?? DateTime.now()).toUtc();
    final haeuser = moeglicheNakshatras(d.utc, zeitBekannt: d.zeitBekannt);
    final texte = [for (final n in haeuser) nakshatraTexte[n]];
    final lon = siderischerMond(d.utc);
    final herrscher = d.zeitBekannt
        ? [
            for (final p in lebensphasen(d.utc))
              if (p.enthaelt(now)) p.name,
          ]
        : moeglicheHerrscher(d.utc, now);
    final schritt = herrscher.length == 1
        ? phasenTexte[herrscher.first]!.heute
        : 'Schau heute Abend nach dem Mond und frag dich, was dir gerade '
            'guttut.';
    return [
      ZeichenKarte(
        titel: 'Dein Mondhaus',
        wert: texte.map((t) => t.name).join(' oder '),
        children: [
          for (final t in texte)
            Text(
                '${texte.length > 1 ? '${t.name}: ' : ''}Sein Bild ist '
                '${t.bild}. ${t.sinn}',
                style: geburtText),
          if (texte.length > 1)
            OffenHinweis(d.zeitBekannt
                ? 'Der Mond stand fast genau auf der Grenze. Darum sind zwei '
                    'Häuser möglich.'
                : 'Der Mond wechselte an deinem Geburtstag das Haus. Mit der '
                    'Geburtszeit wüssten wir, welches es ist.'),
          const _Fachwoerter([_fwMondhaus]),
        ],
      ),
      if (d.zeitBekannt)
        ..._phasen(d, now)
      else
        ZeichenKarte(
          titel: 'Deine Lebensphase jetzt',
          wert: 'Dafür fehlt die Geburtszeit',
          children: [
            Text(
                'Die Phasen hängen am genauen Stand des Mondes. Schon ein paar '
                'Stunden verschieben sie um Jahre. Möglich sind für dich '
                'gerade: ${herrscher.join(', ')}.',
                style: geburtText),
          ],
        ),
      SpiritForYou(
        meaning: [
          if (texte.length == 1) texte.first.sinn,
          if (texte.length > 1)
            'Lies beide Häuser und nimm das, was sich nach dir anfühlt.',
          if (herrscher.length == 1) phasenTexte[herrscher.first]!.sinn,
        ].join(' '),
        today: schritt,
        question: 'Was ist dir in diesem Abschnitt deines Lebens wichtig?',
        source: 'Vedisches Horoskop',
      ),
      const SizedBox(height: 6),
      RechenwegBox(
        tool: 'Vedisches Horoskop',
        ueberlieferung: 'vedisch',
        accent: geburtAkzent,
        schritte: [
          if (texte.length == 1)
            RechenSchritt('Mondhaus', texte.first.name,
                merken: d.istIch,
                rechnung: d.zeitBekannt
                    ? 'Der Mond stand bei ${_grad(lon)} Grad, gemessen an den '
                        'Sternen. Jedes der 27 Häuser ist 13 Grad und 20 '
                        'Minuten breit. Das ergibt Haus ${haeuser.first + 1}.'
                    : 'Der Mond blieb den ganzen Geburtstag in Haus '
                        '${haeuser.first + 1} von 27.'),
          if (d.zeitBekannt && herrscher.length == 1)
            RechenSchritt('Lebensphase', herrscher.first,
                merken: d.istIch,
                rechnung: 'Das Mondhaus bei der Geburt bestimmt den ersten '
                    'Planeten. Wie weit der Mond schon durch sein Haus '
                    'gelaufen war, so viel von dieser ersten Phase war schon '
                    'vorbei. Danach folgen die Phasen in fester Reihe: '
                    '${[
                      for (var i = 0; i < 9; i++)
                        '${dashaHerrscher[i]} ${dashaJahre[i]}',
                    ].join(', ')} Jahre.'),
          const RechenSchritt('Tierkreis', 'nach den Sternen',
              merken: false,
              rechnung: 'In Indien misst man an den Sternen, bei uns am '
                  'Frühlingspunkt. Der Unterschied beträgt heute rund 24 '
                  'Grad. Wir nehmen den amtlichen Wert nach Lahiri.'),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) => GeburtSeite(
        titel: 'Vedisches Horoskop',
        einleitung: 'In Indien zählt vor allem der Mond. Er wandert durch 27 '
            'Häuser. Aus seinem Platz bei der Geburt ergeben sich neun '
            'Phasen deines Lebens.',
        daten: daten,
        ergebnis: _ergebnis,
      );
}

// ── Feng Shui and Nine Star Ki ───────────────────────────────────────────

class FengShuiScreen extends StatefulWidget {
  const FengShuiScreen({super.key, this.daten, this.jetzt});

  final GeburtDaten? daten;
  final DateTime? jetzt;

  @override
  State<FengShuiScreen> createState() => _FengShuiScreenState();
}

class _FengShuiScreenState extends State<FengShuiScreen> {
  /// Chosen calculation per person, true for the one for women. Kept on the
  /// phone so that the choice is there next time.
  final _wahl = <String, bool>{};

  static const _wahlKey = 'feng_shui_kua_wahl_v1';

  @override
  void initState() {
    super.initState();
    _ladeWahl();
  }

  Future<void> _ladeWahl() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_wahlKey);
      if (raw == null) return;
      final map = jsonDecode(raw);
      if (map is! Map || !mounted) return;
      setState(() {
        map.forEach((k, v) {
          // A choice made in this visit wins over the stored one.
          if (v is bool) _wahl.putIfAbsent('$k', () => v);
        });
      });
    } catch (e) {
      debugPrint('Feng Shui Wahl lesen: $e');
    }
  }

  Future<void> _waehle(String person, bool frau) async {
    setState(() => _wahl[person] = frau);
    try {
      await (await SharedPreferences.getInstance())
          .setString(_wahlKey, jsonEncode(_wahl));
    } catch (e) {
      // The choice still counts for this visit.
      debugPrint('Feng Shui Wahl speichern: $e');
    }
  }

  bool? _frau(GeburtDaten d) {
    final w = _wahl[d.person.id];
    if (w != null) return w;
    if (d.geschlecht == 'female') return true;
    if (d.geschlecht == 'male') return false;
    return null;
  }

  Widget _chip(GeburtDaten d, String label, bool wert) => ChoiceChip(
        label: Text(label),
        selected: _frau(d) == wert,
        onSelected: (_) => _waehle(d.person.id, wert),
      );

  List<Widget> _ergebnis(BuildContext context, GeburtDaten d) {
    final stern = neunSterne(d.utc, zeitBekannt: d.zeitBekannt);
    final text = sternTexte[stern.jahr - 1];
    final monatsSinn = _klein(sternTexte[stern.monat - 1].sinn);
    final frau = _frau(d);
    final kua = frau == null ? null : kuaZahl(sonnenjahr(d.utc), frau: frau);
    final gruppe = kua == null || ostgruppe(kua) ? 'Ostgruppe' : 'Westgruppe';
    final richtungen = kua == null ? null : kuaRichtungen[kua]!;
    final beste =
        richtungen == null ? null : himmelsrichtungen[richtungen.first]!;
    final j = jahresSternVergleich(
        stern.jahr, (widget.jetzt ?? DateTime.now()).toUtc());
    final jahrElement = sternElemente[j.jahresStern - 1];
    final deinElement = sternElemente[stern.jahr - 1];
    final bezug = switch (j.bezug) {
      ElementBezug.gleich => 'Beide sind $deinElement. Das Jahr ist dir '
          'vertraut, du kannst gut mit ihm gehen.',
      ElementBezug.naehrtDich => '$jahrElement nährt $deinElement. Die Lehre '
          'sagt: Das Jahr gibt dir Rückenwind.',
      ElementBezug.duNaehrst => '$deinElement nährt $jahrElement. Du gibst '
          'in diesem Jahr viel. Achte darauf, dass auch etwas zurückkommt.',
      ElementBezug.bremstDich => '$jahrElement bremst $deinElement. Das Jahr '
          'fordert dich. Langsamer gehen hilft.',
      ElementBezug.duBremst => '$deinElement bremst $jahrElement. Du hast '
          'viel Einfluss in diesem Jahr. Setz ihn mit Bedacht ein.',
    };
    return [
      ZeichenKarte(
        titel: 'Neun-Sterne-Ki',
        wert: 'Dein Stern: ${stern.jahr}, ${sternNamen[stern.jahr - 1]}',
        children: [
          Text(text.sinn, style: geburtText),
          Text(
              'Dein Monatsstern ist die ${stern.monat}, '
              '${sternNamen[stern.monat - 1]}. Er zeigt, wie du reagierst, '
              'wenn es schnell gehen muss: $monatsSinn',
              style: geburtText),
          if (stern.unsicher)
            const OffenHinweis(
                'Dein Geburtstag liegt auf einem Wechsel. Es kann auch der '
                'Stern davor oder danach sein.'),
        ],
      ),
      ZeichenKarte(
        titel: 'Dein Stern im Jahr ${j.jahr}',
        wert: 'Stern ${j.jahresStern} in der Mitte, deiner im Haus ${j.haus}',
        children: [
          ZeichenZeile('Stern des Jahres',
              '${j.jahresStern}, ${sternNamen[j.jahresStern - 1]}'),
          ZeichenZeile(
              'Dein Stern', '${stern.jahr}, ${sternNamen[stern.jahr - 1]}'),
          Text(bezug, style: geburtText),
          Text(
              j.inDerMitte
                  ? 'Dein Stern steht in diesem Jahr selbst in der Mitte. Man '
                      'sagt: ein Jahr, in dem viel auf dich zukommt und du '
                      'gut auf dich achten darfst.'
                  : 'Dein Stern wandert in diesem Jahr ins Haus ${j.haus}, '
                      'das im ${hausRichtungen[j.haus - 1]} liegt. Es ist das '
                      'Haus von ${sternNamen[j.haus - 1]}: '
                      '${_klein(sternTexte[j.haus - 1].sinn)}',
              style: geburtText),
          const Text(
              'Das Jahr wechselt um den 4. Februar. Das ist eine alte Lehre '
              'zum Nachdenken, keine Vorhersage.',
              style: geburtKlein),
          const _Fachwoerter([
            (
              'Haus',
              'Die neun Felder des Lo-Shu-Quadrats. Jedes Jahr rückt ein '
                  'anderer Stern in die Mitte, alle anderen rücken mit. So '
                  'kommt dein Stern jedes Jahr in ein anderes Feld.'
            ),
            (
              'Kua-Zahl',
              'Die Zahl für deine guten Himmelsrichtungen. Sie kommt aus dem '
                  'Geburtsjahr, für Frauen und Männer verschieden gerechnet.'
            ),
          ]),
        ],
      ),
      ZeichenKarte(
        titel: 'Deine guten Himmelsrichtungen',
        wert: kua == null ? 'Wähle eine Rechnung' : 'Kua-Zahl $kua',
        children: [
          const Text(
              'Feng Shui kennt zwei alte Rechnungen, eine für Frauen und eine '
              'für Männer. Nimm die, die zu dir passt.',
              style: geburtText),
          Wrap(spacing: 8, runSpacing: 8, children: [
            _chip(d, 'Für Frauen', true),
            _chip(d, 'Für Männer', false),
          ]),
          if (richtungen != null) ...[
            Text(
                'Du gehörst zur $gruppe. Diese vier Richtungen sollen dir '
                'guttun:',
                style: geburtText),
            Column(children: [
              for (var i = 0; i < richtungen.length; i++)
                ZeichenZeile(
                  himmelsrichtungen[richtungen[i]]!,
                  '${richtungTexte[i].wofuer} (${richtungTexte[i].name})',
                  stark: i == 0,
                ),
            ]),
            const Text(
                'Gemeint ist die Richtung, in die du beim Sitzen schaust oder '
                'in die dein Kopf im Bett zeigt. Die anderen vier sind nicht '
                'gefährlich, sie gelten nur als weniger stärkend.',
                style: geburtKlein),
          ],
        ],
      ),
      SpiritForYou(
        meaning: beste == null
            ? '${text.sinn} $bezug'
            : '${text.sinn} Zum Arbeiten und Planen gilt für dich der Blick '
                'nach $beste als gut. $bezug',
        today: beste == null
            ? text.heute
            : 'Öffne den Kompass auf deinem Handy und setz dich heute einmal '
                'mit Blick nach $beste hin. Spür, ob es sich anders anfühlt.',
        question: 'An welchem Platz zu Hause geht es dir am besten?',
        source: 'Feng Shui',
      ),
      const SizedBox(height: 6),
      RechenwegBox(
        tool: 'Feng Shui',
        ueberlieferung: 'feng_shui',
        accent: geburtAkzent,
        schritte: [
          RechenSchritt('Jahresstern', '${stern.jahr}',
              merken: d.istIch && !stern.unsicher,
              rechnung: 'Das Jahr ${sonnenjahr(d.utc)} zählt, denn hier '
                  'beginnt es um den 4. Februar. Im Jahr 2000 war die 9 dran, '
                  'danach wird es jedes Jahr eins weniger.'),
          RechenSchritt('Monatsstern', '${stern.monat}',
              merken: false,
              rechnung: 'Der erste Monat hängt vom Jahresstern ab. Danach '
                  'wird es jeden Monat eins weniger.'),
          RechenSchritt('Stern des Jahres ${j.jahr}', '${j.jahresStern}',
              merken: false,
              rechnung: '9 minus den Rest von (${j.jahr} − 2000) geteilt durch '
                  '9. Dein Stern ${stern.jahr} rückt im selben Schritt wie '
                  'alle anderen: Steht ${j.jahresStern} in der Mitte, steht '
                  'die ${stern.jahr} im Haus ${j.haus}.'),
          if (kua != null)
            RechenSchritt('Kua-Zahl', '$kua',
                merken: false,
                rechnung: 'Bei Männern ist sie gleich dem Jahresstern, bei '
                    'Frauen zählt sie in die andere Richtung. Eine 5 gibt es '
                    'nicht: Sie wird zur 2 oder zur 8.'),
        ],
      ),
    ];
  }

  /// "Du gehst tief." becomes "du gehst tief." after a colon.
  String _klein(String s) => s[0].toLowerCase() + s.substring(1);

  @override
  Widget build(BuildContext context) => GeburtSeite(
        titel: 'Feng Shui',
        einleitung: 'Aus deinem Geburtsjahr ergeben sich dein Stern und vier '
            'Himmelsrichtungen, die dir guttun sollen. Du kannst es beim '
            'Sitzen und Schlafen einfach ausprobieren.',
        ausschnitt: 0.2,
        daten: widget.daten,
        ergebnis: _ergebnis,
      );
}
