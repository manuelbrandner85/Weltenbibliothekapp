// Verworfene Entdeckungen: laughed at, then proven, or believed and wrong.

import 'fund.dart';
import 'fund_bilder.dart';

final List<Fund> verworfeneEntdeckungen = [
  Fund(
    id: 'wegener',
    titel: 'Die Kontinente bewegen sich',
    zeit: 'Alfred Wegener, 1912',
    kurz: 'Ein Wetterforscher behauptet, Afrika und Südamerika hätten '
        'einst zusammengehangen.',
    bilder: const [fbTWegener],
    abschnitte: const [
      FundAbschnitt(
          'Wie man reagierte',
          'Geologen lachten über den Außenseiter. Auf einer Tagung in New '
              'York lehnten 1926 fast alle ab. Wegener konnte nicht sagen, '
              'welche Kraft die Erdteile schiebt.'),
      FundAbschnitt(
          'Wie es ausging',
          'In den 1960er Jahren zeigten magnetische Streifen am '
              'Meeresboden, dass er sich ausdehnt. Wegener war da seit '
              'dreißig Jahren tot.'),
    ],
    originale: [
      archivWerk(
          'dieentstehungder00wege',
          'Wegener: Die Entstehung der Kontinente und Ozeane, 1920',
          'Die zweite Auflage.'),
      archivWerk('Entstehung1929', 'Wegener: Die letzte Fassung, 1929',
          'Mit allen Belegen, die er bis dahin gesammelt hatte.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Alfred Wegener',
          'https://en.wikipedia.org/wiki/Alfred_Wegener'),
      FundQuelle('Wikipedia: Continental drift',
          'https://en.wikipedia.org/wiki/Continental_drift'),
    ],
  ),
  Fund(
    id: 'semmelweis',
    titel: 'Ärzte sollen sich die Hände waschen',
    zeit: 'Ignaz Semmelweis, 1847',
    kurz: 'Ein Arzt sagt seinen Kollegen, dass sie selbst den Tod zu den '
        'Müttern bringen.',
    bilder: const [fbTSemmelweis],
    abschnitte: const [
      FundAbschnitt(
          'Wie man reagierte',
          'Im April 1847 starben in seiner Wiener Klinik 18 von 100 '
              'Müttern. Nach dem Waschen mit Chlorkalk waren es im Juni 2. '
              'Viele Ärzte waren beleidigt, denn erklären konnte er es nicht. '
              'Semmelweis starb 1865 in einer Anstalt.'),
      FundAbschnitt(
          'Wie es ausging',
          'Pasteur, Lister und Koch wiesen kurz darauf Keime als Ursache '
              'nach.'),
    ],
    originale: [
      archivWerk('offenerbriefsm00semm', 'Semmelweis: Offener Brief, 1862',
          'Er wirft den Professoren darin Mord vor.'),
      archivWerk('semmelweisgesamm00semm', 'Semmelweis: Gesammelte Werke',
          'Mit den Tabellen der Todesfälle.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Ignaz Semmelweis',
          'https://en.wikipedia.org/wiki/Ignaz_Semmelweis'),
    ],
  ),
  Fund(
    id: 'chladni',
    titel: 'Steine fallen vom Himmel',
    zeit: 'Ernst Chladni, 1794',
    kurz: 'Ein Physiker behauptet, Eisenklumpen kämen aus dem Weltall.',
    bilder: const [fbTChladni],
    abschnitte: const [
      FundAbschnitt(
          'Wie man reagierte',
          'Berichte von Bauern über fallende Steine galten als '
              'Aberglaube. Chladni wurde verspottet.'),
      FundAbschnitt(
          'Wie es ausging',
          'Am 26. April 1803 gingen bei L’Aigle in Frankreich über 3000 '
              'Steine nieder. Die Akademie schickte den jungen Jean-Baptiste '
              'Biot. Sein Bericht überzeugte fast alle.'),
    ],
    originale: [
      archivWerk(
          'ueberfeuermeteo00schrgoog',
          'Chladni: Über Feuer-Meteore, 1819',
          'Mit einer Liste aller Fälle, die er finden konnte.'),
      archivWerk('jean-baptiste-biot-orne-aigle-1803-french',
          'Biot: Bericht über L’Aigle, 1803', 'Auf Französisch, mit Karte.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Ernst Chladni',
          'https://en.wikipedia.org/wiki/Ernst_Chladni'),
      FundQuelle('Wikipedia: L\'Aigle (meteorite)',
          'https://en.wikipedia.org/wiki/L%27Aigle_(meteorite)'),
    ],
  ),
  Fund(
    id: 'mendel',
    titel: 'Vererbung folgt festen Zahlen',
    zeit: 'Gregor Mendel, 1866',
    kurz: 'Ein Mönch zählt Erbsen und findet ein Verhältnis von drei zu '
        'eins.',
    bilder: const [fbTMendel],
    abschnitte: const [
      FundAbschnitt(
          'Wie man reagierte',
          'Kaum jemand verstand, was er da gefunden hatte. Über dreißig '
              'Jahre blieb die Arbeit fast unbeachtet.'),
      FundAbschnitt(
          'Wie es ausging',
          'Um 1900 kamen mehrere Forscher auf dieselben Regeln und fanden '
              'dann Mendels Aufsatz. Heute ist er der Anfang der Genetik.'),
    ],
    originale: [
      archivWerk(
          'versucheberpfla00tschgoog',
          'Mendel: Versuche über Pflanzenhybriden',
          'Neudruck von 1901, gleich nach der Wiederentdeckung.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Gregor Mendel',
          'https://en.wikipedia.org/wiki/Gregor_Mendel'),
    ],
  ),
  Fund(
    id: 'mcclintock',
    titel: 'Gene können springen',
    zeit: 'Barbara McClintock, 1950',
    kurz: 'Eine Forscherin liest in gefleckten Maiskörnern, dass '
        'Erbanlagen ihren Platz wechseln.',
    abschnitte: const [
      FundAbschnitt(
          'Wie man reagierte',
          'Die Kollegen reagierten verwirrt und feindselig, so beschrieb '
              'sie es selbst. 1953 hörte sie auf, ihre Daten zu '
              'veröffentlichen.'),
      FundAbschnitt(
          'Wie es ausging',
          'In den 1960er und 1970er Jahren fanden andere dasselbe. 1983 '
              'bekam sie den Nobelpreis, ungeteilt.'),
    ],
    quellen: const [
      FundQuelle('McClintock 1950, Originalarbeit',
          'https://doi.org/10.1073/pnas.36.6.344'),
      FundQuelle('Wikipedia: Barbara McClintock',
          'https://en.wikipedia.org/wiki/Barbara_McClintock'),
    ],
  ),
  Fund(
    id: 'marshall',
    titel: 'Magengeschwüre kommen von Bakterien',
    zeit: 'Barry Marshall und Robin Warren, 1982',
    kurz: 'Damit man ihm glaubt, trinkt ein Arzt eine Brühe voller '
        'Bakterien.',
    abschnitte: const [
      FundAbschnitt(
          'Wie man reagierte',
          'Geschwüre galten als Folge von Stress und scharfem Essen. Ein '
              'Vortrag von 1983 landete bei den schlechtesten zehn Prozent '
              'der Einsendungen.'),
      FundAbschnitt(
          'Wie es ausging',
          'Marshall trank 1984 eine Kultur und bekam nach wenigen Tagen '
              'eine Magenentzündung. Damit war gezeigt, dass das Bakterium '
              'krank macht. 2005 gab es den Nobelpreis.'),
    ],
    quellen: const [
      FundQuelle('Nobelpreis 2005',
          'https://www.nobelprize.org/prizes/medicine/2005/summary/'),
      FundQuelle('Wikipedia: Barry Marshall',
          'https://en.wikipedia.org/wiki/Barry_Marshall'),
    ],
  ),
  Fund(
    id: 'shechtman',
    titel: 'Kristalle mit verbotener Ordnung',
    zeit: 'Dan Shechtman, 1982',
    kurz: 'Ein Muster im Mikroskop, das es nach allen Lehrbüchern nicht '
        'geben durfte.',
    abschnitte: const [
      FundAbschnitt(
          'Wie man reagierte',
          'Der zweifache Nobelpreisträger Linus Pauling spottete, es gebe '
              'keine Quasikristalle, nur Quasi-Wissenschaftler. Er blieb bis '
              'zu seinem Tod dabei.'),
      FundAbschnitt(
          'Wie es ausging',
          'Andere Labore stellten solche Stoffe selbst her. 2011 bekam '
              'Shechtman den Nobelpreis.'),
    ],
    quellen: const [
      FundQuelle('Nobelpreis 2011',
          'https://www.nobelprize.org/prizes/chemistry/2011/summary/'),
      FundQuelle('Wikipedia: Dan Shechtman',
          'https://en.wikipedia.org/wiki/Dan_Shechtman'),
    ],
  ),
  Fund(
    id: 'bretz',
    titel: 'Eine Flut formte das Land in Tagen',
    zeit: 'J Harlen Bretz, 1923',
    kurz: 'Ein Geologe sieht im trockenen Washington die Spuren einer '
        'Riesenflut.',
    bilder: const [fbTBretz],
    abschnitte: const [
      FundAbschnitt(
          'Wie man reagierte',
          'Landschaften entstehen langsam, das war die Lehre. Bei einer '
              'Sitzung 1927 in Washington stand er gegen alle. Außerdem klang '
              'es nach Sintflut.'),
      FundAbschnitt(
          'Wie es ausging',
          'Ein Eisdamm hatte einen See gestaut und war viele Male '
              'gebrochen. Das Wasser floss bis zu 130 Kilometer in der '
              'Stunde. 1979 bekam Bretz mit 96 Jahren die höchste '
              'Auszeichnung seines Fachs.'),
    ],
    originale: [
      archivWerk(
          'bretz-2015-the-channeled-scablands-of-the-columbia-plateau',
          'Bretz: The Channeled Scablands, 1923',
          'Der Aufsatz, mit dem der Streit begann.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Missoula floods',
          'https://en.wikipedia.org/wiki/Missoula_floods'),
      FundQuelle('Wikipedia: J Harlen Bretz',
          'https://en.wikipedia.org/wiki/J_Harlen_Bretz'),
    ],
  ),
  Fund(
    id: 'prionen',
    titel: 'Ein Eiweiß, das ansteckt',
    zeit: 'Stanley Prusiner, 1982',
    kurz: 'Eine Krankheit ohne Virus, ohne Bakterium und ohne Erbgut.',
    abschnitte: const [
      FundAbschnitt(
          'Wie man reagierte',
          'Ein Erreger ohne Erbgut widersprach allem, was man über '
              'Ansteckung wusste.'),
      FundAbschnitt(
          'Wie es ausging',
          'Falsch gefaltete Eiweiße geben ihre Form an gesunde weiter. So '
              'entstehen BSE und die Creutzfeldt-Jakob-Krankheit. 1997 gab es '
              'den Nobelpreis. Ob noch andere Stoffe mithelfen, wird weiter '
              'erforscht.'),
    ],
    quellen: const [
      FundQuelle('Nobelpreis 1997',
          'https://www.nobelprize.org/prizes/medicine/1997/summary/'),
      FundQuelle('Wikipedia: Prion', 'https://en.wikipedia.org/wiki/Prion'),
    ],
  ),
  Fund(
    id: 'schnabeltier',
    titel: 'Ein Tier mit Schnabel und Pelz',
    zeit: 'George Shaw, 1799',
    kurz: 'Der Zoologe sucht mit der Schere nach den Nähten.',
    abschnitte: const [
      FundAbschnitt(
          'Wie man reagierte',
          'Shaw schrieb, man könne an einen Scherz denken. Viele hielten '
              'das Fell mit dem Entenschnabel für eine Fälschung.'),
      FundAbschnitt(
          'Wie es ausging',
          'Das Schnabeltier ist echt. Dass es Eier legt, glaubte man auch '
              'dann noch nicht. William Caldwell bewies es 1884.'),
    ],
    quellen: const [
      FundQuelle(
          'Wikipedia: Platypus', 'https://en.wikipedia.org/wiki/Platypus'),
    ],
  ),
  Fund(
    id: 'nstrahlen',
    titel: 'N-Strahlen aus Menschen und Metall',
    zeit: 'René Blondlot, 1903',
    kurz: 'Ein geachteter Physiker entdeckt neue Strahlen. Über hundert '
        'Forscher sehen sie auch.',
    bilder: const [fbTNstrahlen],
    abschnitte: const [
      FundAbschnitt(
          'Was dafür sprach',
          'Rund 120 Wissenschaftler schrieben etwa 300 Artikel. Man sah '
              'im Dunkeln ein schwaches Leuchten stärker werden.'),
      FundAbschnitt(
          'Wie es aufflog',
          'Der Amerikaner Robert Wood besuchte das Labor. Im Dunkeln nahm '
              'er heimlich das Prisma aus dem Gerät. Die Forscher sahen die '
              'Strahlen weiter. Sie hatten gesehen, was sie erwarteten.'),
    ],
    originale: [
      archivWerk('nrayscollectiono00blon', 'Blondlot: N Rays, 1905',
          'Alle Berichte, mit einer Anleitung zum Selbersehen.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: N-ray', 'https://en.wikipedia.org/wiki/N-ray'),
    ],
  ),
  Fund(
    id: 'polywasser',
    titel: 'Wasser, dick wie Sirup',
    zeit: 'Nikolai Fedjakin, 1961',
    kurz: 'In haarfeinen Glasröhren entsteht Wasser, das erst bei 150 '
        'Grad kocht.',
    abschnitte: const [
      FundAbschnitt(
          'Was dafür sprach',
          'Viele Labore stellten es her. Die Presse fürchtete einen '
              'Vorsprung der Sowjetunion.'),
      FundAbschnitt(
          'Wie es aufflog',
          'Denis Rousseau untersuchte nach dem Handball seinen eigenen '
              'Schweiß und fand dieselben Eigenschaften. Das Wunderwasser war '
              'verschmutzt. 1973 gab das auch der wichtigste Verfechter Boris '
              'Derjagin zu.'),
    ],
    quellen: const [
      FundQuelle(
          'Wikipedia: Polywater', 'https://en.wikipedia.org/wiki/Polywater'),
    ],
  ),
  Fund(
    id: 'phlogiston',
    titel: 'In allem Brennbaren steckt Phlogiston',
    zeit: 'Georg Ernst Stahl, 1703',
    kurz: 'Was brennt, gibt einen Stoff ab. Hundert Jahre lang glaubte '
        'das fast jeder Chemiker.',
    bilder: const [fbTStahl, fbTLavoisier],
    abschnitte: const [
      FundAbschnitt(
          'Was dafür sprach',
          'Holz wird beim Brennen leichter. Die Lehre erklärte auch, wie '
              'aus Erz Metall wird.'),
      FundAbschnitt(
          'Wie es aufflog',
          'Metalle werden beim Verbrennen schwerer. Antoine Lavoisier wog '
              'genau nach: Es kommt etwas dazu, der Sauerstoff. Joseph '
              'Priestley hatte das Gas entdeckt und hielt trotzdem an '
              'Phlogiston fest.'),
    ],
    originale: [
      archivWerk('gestahlszufallig00stah', 'Stahl: Zufällige Gedanken, 1718',
          'Auf Deutsch, über den Streit um den Schwefel.'),
      archivWerk(
          'experimentsobser01prie',
          'Priestley: Versuche über Arten der Luft, 1775',
          'Er nennt den Sauerstoff Luft ohne Phlogiston.'),
      archivWerk(
          'traitlmentairede01lavo',
          'Lavoisier: Lehrbuch der Chemie, 1789',
          'Das Buch, das die Lehre beendete.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Phlogiston theory',
          'https://en.wikipedia.org/wiki/Phlogiston_theory'),
    ],
  ),
  Fund(
    id: 'marskanaele',
    titel: 'Auf dem Mars gibt es Kanäle',
    zeit: 'Percival Lowell, 1895',
    kurz: 'Schnurgerade Linien auf dem Mars, gesehen von vielen '
        'Astronomen.',
    bilder: const [fbTMars],
    abschnitte: const [
      FundAbschnitt(
          'Was dafür sprach',
          'Giovanni Schiaparelli zeichnete sie 1877. Er nannte sie '
              '„canali“, Rinnen. Auf Englisch wurden daraus gebaute Kanäle. '
              'Lowell sah darin das Werk einer durstenden Zivilisation.'),
      FundAbschnitt(
          'Wie es aufflog',
          'Größere Fernrohre zeigten einzelne Flecken, die das Auge zu '
              'Linien verbindet. Die Bilder der Raumsonden bestätigten das.'),
    ],
    originale: [
      archivWerk('marsitscanals00loweuoft', 'Lowell: Mars and Its Canals, 1906',
          'Mit seinen Karten der Kanäle.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Martian canals',
          'https://en.wikipedia.org/wiki/Martian_canals'),
    ],
  ),
  Fund(
    id: 'phrenologie',
    titel: 'Am Schädel liest man den Charakter',
    zeit: 'Franz Joseph Gall, 1796',
    kurz: 'Siebenundzwanzig Organe im Hirn, jedes mit einer Beule.',
    bilder: const [fbTPhrenologie],
    abschnitte: const [
      FundAbschnitt(
          'Was dafür sprach',
          'Gall hatte recht, dass verschiedene Teile des Gehirns '
              'Verschiedenes tun.'),
      FundAbschnitt(
          'Wie es aufflog',
          'Mit der Form des Kopfes hat das nichts zu tun. Versuche von '
              'Pierre Flourens und anderen widerlegten die Organe. Die Lehre '
              'diente außerdem dazu, Menschen in höhere und niedere '
              'einzuteilen.'),
    ],
    originale: [
      archivWerk(
          'physiognomicalsy00spur',
          'Spurzheim: Das System von Gall und Spurzheim, 1815',
          'Mit den berühmten Tafeln der Köpfe.'),
    ],
    quellen: const [
      FundQuelle(
          'Wikipedia: Phrenology', 'https://en.wikipedia.org/wiki/Phrenology'),
    ],
  ),
  Fund(
    id: 'piltdown',
    titel: 'Der erste Engländer',
    zeit: 'Charles Dawson, 1912',
    kurz: 'Das fehlende Glied zwischen Affe und Mensch lag in einer '
        'Kiesgrube in Sussex.',
    bilder: const [fbTPiltdown],
    abschnitte: const [
      FundAbschnitt(
          'Was dafür sprach',
          'Großes Gehirn, Affenkiefer. Genau das hatte man erwartet, und '
              'es lag in England.'),
      FundAbschnitt(
          'Wie es aufflog',
          '1953 zeigte eine Messung von Fluor, dass Schädel und Kiefer '
              'nicht zusammengehören. Es waren ein Menschenschädel aus dem '
              'Mittelalter und der Kiefer eines Orang-Utans mit abgefeilten '
              'Zähnen. 2016 ergab eine Untersuchung, dass Dawson selbst der '
              'Fälscher war.'),
    ],
    originale: [
      archivWerk('b22441165', 'Der Piltdown-Fund, 1913',
          'Wie man den Fund damals der Öffentlichkeit vorstellte.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Piltdown Man',
          'https://en.wikipedia.org/wiki/Piltdown_Man'),
    ],
  ),
  Fund(
    id: 'vulkan',
    titel: 'Ein Planet vor dem Merkur',
    zeit: 'Urbain Le Verrier, 1859',
    kurz: 'Derselbe Mann hatte den Neptun ausgerechnet. Warum sollte er '
        'sich jetzt irren?',
    abschnitte: const [
      FundAbschnitt(
          'Was dafür sprach',
          'Die Bahn des Merkurs dreht sich etwas schneller, als sie '
              'dürfte. Ein Landarzt meldete, er habe den neuen Planeten vor '
              'der Sonne gesehen. Man gab ihm den Namen Vulkan.'),
      FundAbschnitt(
          'Wie es aufflog',
          'Niemand fand ihn bei Sonnenfinsternissen. 1915 erklärte Albert '
              'Einstein die Bahn des Merkurs mit der gekrümmten Raumzeit, '
              'ganz ohne Planeten.'),
    ],
    buecher: const ['einstein_relativitaet'],
    quellen: const [
      FundQuelle('Wikipedia: Vulcan (hypothetical planet)',
          'https://en.wikipedia.org/wiki/Vulcan_(hypothetical_planet)'),
    ],
  ),
  Fund(
    id: 'kaltefusion',
    titel: 'Kernfusion im Wasserglas',
    zeit: 'Stanley Pons und Martin Fleischmann, 1989',
    kurz: 'Zwei angesehene Chemiker melden Energie ohne Ende, auf einem '
        'Labortisch.',
    abschnitte: const [
      FundAbschnitt(
          'Was dafür sprach',
          'Ihr Versuch mit Palladium und schwerem Wasser gab mehr Wärme '
              'ab, als sie erklären konnten.'),
      FundAbschnitt(
          'Wie es aufflog',
          'Die meisten Labore konnten es nicht wiederholen. Schon Ende '
              '1989 galt die Sache als erledigt. Das amerikanische '
              'Energieministerium prüfte 1989 und 2004 und fand keine '
              'überzeugenden Belege. Einige forschen bis heute weiter.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Cold fusion',
          'https://en.wikipedia.org/wiki/Cold_fusion'),
    ],
  ),
];

/// Finds that turned out to be right. All others were wrong.
const bestaetigt = <String>{
  'wegener',
  'semmelweis',
  'chladni',
  'mendel',
  'mcclintock',
  'marshall',
  'shechtman',
  'bretz',
  'prionen',
  'schnabeltier'
};
