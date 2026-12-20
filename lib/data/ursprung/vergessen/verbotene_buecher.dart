// Verbotene Buecher: what church and states banned or burned, and why.

import '../../../services/original_werk.dart';
import 'fund.dart';
import 'fund_bilder.dart';

final List<Fund> verboteneBuecher = [
  Fund(
    id: 'index',
    titel: 'Der Index selbst',
    zeit: '1559 bis 1966',
    kurz: 'Die Liste, auf der stand, was Katholiken nicht lesen durften.',
    bilder: const [fbTIndexTitel],
    abschnitte: const [
      FundAbschnitt(
          'Was es war',
          'Papst Paul IV. ließ 1559 ein Verzeichnis verbotener Bücher '
              'drucken. Von rund 550 Verfassern war gleich das ganze Werk '
              'gesperrt. Selbst katholische Gelehrte fanden das zu streng, '
              'und nach dem Konzil von Trient wurde es gelockert.'),
      FundAbschnitt(
          'Wie lange es galt',
          'Die letzte gedruckte Ausgabe erschien 1948 und nannte rund '
              '4000 Titel. Am 14. Juni 1966 gab der Vatikan bekannt, dass das '
              'Verbot nicht mehr als Kirchenrecht gilt.'),
      FundAbschnitt(
          'Was erzählt wird und nicht stimmt',
          'Charles Darwin stand nie auf dem Index, sein Großvater Erasmus '
              'schon. Auch Hitlers „Mein Kampf“ fehlte. Der Vatikan prüfte '
              'das Buch drei Jahre lang und setzte es nicht auf die Liste.'),
    ],
    originale: [
      archivWerk('bub_gb_t_L4X76VcN8C', 'Index von 1559',
          'Das erste gedruckte Verzeichnis aus Rom.'),
      archivWerk('case_wing_z1020_i39_1664', 'Index von 1664',
          'Über hundert Jahre später, schon ein dickes Buch.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Index Librorum Prohibitorum',
          'https://en.wikipedia.org/wiki/Index_Librorum_Prohibitorum'),
      FundQuelle('Wikipedia: Liste der Verfasser und Werke',
          'https://en.wikipedia.org/wiki/List_of_authors_and_works_on_the_Index_Librorum_Prohibitorum'),
    ],
  ),
  Fund(
    id: 'kopernikus',
    titel: 'Kopernikus: Über die Umläufe',
    zeit: '1543, gesperrt 1616',
    kurz: 'Die Erde kreist um die Sonne. Siebzig Jahre lang störte das '
        'kaum jemanden.',
    bilder: const [fbTKopernikus],
    abschnitte: const [
      FundAbschnitt(
          'Warum verboten',
          'Erst als Galilei für die Lehre stritt, griff Rom ein. Am 5. '
              'März 1616 wurde das Buch gesperrt, „bis es verbessert ist“. '
              '1620 erschien eine Liste der Stellen, die zu ändern waren. Sie '
              'sollten klingen wie eine bloße Rechenhilfe.'),
      FundAbschnitt(
          'Das fremde Vorwort',
          'Gleich vorn steht ein Text ohne Namen. Er behauptet, alles sei '
              'nur zum Rechnen gedacht. Geschrieben hat ihn nicht Kopernikus, '
              'sondern Andreas Osiander, der den Druck betreute.'),
      FundAbschnitt(
          'Wann es frei wurde',
          '1758 fiel das allgemeine Verbot solcher Bücher, das Werk '
              'selbst verschwand erst 1835 von der Liste.'),
    ],
    originale: [
      archivWerk('nicolaicopernici00cope_1', 'Kopernikus, Erstausgabe 1543',
          'Aufgeschlagen ist die Zeichnung mit der Sonne in der Mitte.',
          start: 39),
    ],
    quellen: const [
      FundQuelle('Wikipedia: De revolutionibus orbium coelestium',
          'https://en.wikipedia.org/wiki/De_revolutionibus_orbium_coelestium'),
    ],
  ),
  Fund(
    id: 'galilei',
    titel: 'Galilei: Dialog über die Weltsysteme',
    zeit: '1632, gesperrt 1633',
    kurz: 'Drei Männer reden über den Himmel, und der Einfältige vertritt '
        'die Ansicht des Papstes.',
    bilder: const [fbTGalilei],
    abschnitte: const [
      FundAbschnitt(
          'Warum verboten',
          'Galilei hatte versprochen, beide Lehren gleich zu behandeln. '
              'Das Buch tat es nicht. Am 22. Juni 1633 musste er abschwören '
              'und kam unter Hausarrest. Der Dialog kam auf den Index und '
              'blieb dort bis 1835.'),
      FundAbschnitt(
          'Was erzählt wird',
          '„Und sie bewegt sich doch“ soll Galilei nach dem Urteil '
              'gemurmelt haben. In den Prozessakten steht das nicht.'),
    ],
    originale: [
      archivWerk('dialogodigalileo00gali', 'Galilei: Dialogo, 1632',
          'Die Erstausgabe auf Italienisch.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Dialogue Concerning the Two Chief World Systems',
          'https://en.wikipedia.org/wiki/Dialogue_Concerning_the_Two_Chief_World_Systems'),
      FundQuelle('Wikipedia: Galileo affair',
          'https://en.wikipedia.org/wiki/Galileo_affair'),
    ],
  ),
  Fund(
    id: 'kepler',
    titel: 'Kepler: Abriss der Astronomie',
    zeit: '1618, gesperrt 1619',
    kurz: 'Das erste Lehrbuch, in dem die Planeten auf Ellipsen laufen.',
    bilder: const [fbTKepler],
    abschnitte: const [
      FundAbschnitt(
          'Warum verboten',
          'Kepler erklärt die Welt mit der Sonne in der Mitte. Der erste '
              'Band kam schon am 28. Februar 1619 auf den Index, noch bevor '
              'die letzten Bücher 1621 erschienen.'),
    ],
    originale: [
      archivWerk('epitomeastronomi01kepl', 'Kepler: Epitome, 1618',
          'Der verbotene erste Band.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Epitome Astronomiae Copernicanae',
          'https://en.wikipedia.org/wiki/Epitome_Astronomiae_Copernicanae'),
    ],
  ),
  Fund(
    id: 'talmud',
    titel: 'Der Talmud auf dem Scheiterhaufen',
    zeit: 'Paris 1242, Rom 1553',
    kurz: 'Vierundzwanzig Wagen voller Handschriften brannten in Paris.',
    abschnitte: const [
      FundAbschnitt(
          'Was geschah',
          'Am 12. Juni 1240 musste sich der Talmud in Paris vor einem '
              'Gericht verteidigen. Vier Rabbiner sprachen für ihn. 1242 '
              'wurden 24 Wagenladungen verbrannt, geschätzt bis zu 10.000 '
              'Bände, alle von Hand geschrieben.'),
      FundAbschnitt(
          'Es blieb nicht dabei',
          'Am 9. September 1553 brannten in Rom auf dem Campo de’ Fiori '
              'wieder die Bücher. Deshalb gibt es aus dem Mittelalter nur '
              'noch eine vollständige Handschrift des babylonischen Talmuds. '
              'Sie liegt in München.'),
    ],
    originale: [
      const OriginalWerk(
          titel: 'Der Münchner Talmud, 1342',
          herkunft: 'Bayerische Staatsbibliothek, gemeinfrei',
          url: 'https://www.digitale-sammlungen.de/de/view/bsb00003409',
          manifest:
              'https://api.digitale-sammlungen.de/iiif/presentation/v2/bsb00003409/manifest',
          satz: 'Geschrieben hundert Jahre nach dem Feuer von Paris. Lies von '
              'rechts nach links.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Disputation of Paris',
          'https://en.wikipedia.org/wiki/Disputation_of_Paris'),
      FundQuelle('Wikipedia: Talmud', 'https://en.wikipedia.org/wiki/Talmud'),
    ],
  ),
  Fund(
    id: 'tyndale',
    titel: 'Tyndale: Das Neue Testament auf Englisch',
    zeit: '1526',
    kurz: 'Der Bischof kaufte die Auflage auf, um sie zu verbrennen.',
    bilder: const [fbTTyndale],
    abschnitte: const [
      FundAbschnitt(
          'Warum verboten',
          'Die Bibel in der Sprache des Volkes galt in England als '
              'gefährlich. Bischof Tunstall ließ die Bücher aufkaufen und '
              'verbrennen. Von der Ausgabe von 1526 sind nur drei Stücke '
              'erhalten.'),
      FundAbschnitt(
          'Was aus ihm wurde',
          'William Tyndale wurde erwürgt und verbrannt. Große Teile '
              'seiner Sätze stehen bis heute in der englischen Bibel.'),
    ],
    originale: [
      archivWerk('newtestamentofou00tynd', 'Tyndales Text, Nachdruck von 1836',
          'Der Wortlaut der Ausgabe von 1526.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Tyndale Bible',
          'https://en.wikipedia.org/wiki/Tyndale_Bible'),
    ],
  ),
  Fund(
    id: 'machiavelli',
    titel: 'Machiavelli: Der Fürst',
    zeit: 'gedruckt 1532, gesperrt 1559',
    kurz: 'Ein Buch darüber, wie Macht wirklich funktioniert.',
    bilder: const [fbTMachiavelli],
    abschnitte: const [
      FundAbschnitt(
          'Warum verboten',
          'Machiavelli beschreibt, was Herrscher tun, und nicht, was sie '
              'tun sollten. Auf dem Index stand er mit seinem gesamten Werk.'),
    ],
    originale: [
      archivWerk('ilprincipe00machuoft', 'Il principe, Ausgabe von 1891',
          'Der italienische Text mit Erläuterungen.'),
    ],
    quellen: const [
      FundQuelle(
          'Wikipedia: The Prince', 'https://en.wikipedia.org/wiki/The_Prince'),
      FundQuelle('Wikipedia: Liste der Verfasser und Werke',
          'https://en.wikipedia.org/wiki/List_of_authors_and_works_on_the_Index_Librorum_Prohibitorum'),
    ],
  ),
  Fund(
    id: 'descartes',
    titel: 'Descartes: Meditationen',
    zeit: '1641',
    kurz: 'Der Philosoph, der an allem zweifelte, außer am Zweifeln.',
    bilder: const [fbTDescartes],
    abschnitte: const [
      FundAbschnitt(
          'Warum verboten',
          'Descartes wollte Gott mit der Vernunft beweisen. Gerade das '
              'war den Prüfern zu eigenmächtig. Mehrere seiner Schriften '
              'standen auf dem Index.'),
    ],
    originale: [
      archivWerk('ned-kbn-all-00003573-001', 'Descartes: Meditationes, 1642',
          'Die zweite Ausgabe aus Amsterdam.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Meditations on First Philosophy',
          'https://en.wikipedia.org/wiki/Meditations_on_First_Philosophy'),
      FundQuelle('Wikipedia: Liste der Verfasser und Werke',
          'https://en.wikipedia.org/wiki/List_of_authors_and_works_on_the_Index_Librorum_Prohibitorum'),
    ],
  ),
  Fund(
    id: 'spinoza',
    titel: 'Spinoza: Theologisch-politischer Traktat',
    zeit: '1670, verboten 1674',
    kurz: 'Auf dem Titelblatt stimmt fast nichts, weder Ort noch '
        'Verleger.',
    bilder: const [fbTSpinoza],
    abschnitte: const [
      FundAbschnitt(
          'Warum verboten',
          'Spinoza liest die Bibel wie jedes andere alte Buch und fordert '
              'die Freiheit zu denken. Das Buch erschien ohne seinen Namen. '
              'Als Druckort steht Hamburg darauf, gedruckt wurde es in '
              'Amsterdam. Der genannte Verleger war seit 1605 tot.'),
      FundAbschnitt(
          'Was geschah',
          'Ein Gegner nannte es in der Hölle geschmiedet. 1674 wurde es '
              'in Holland offiziell verboten. Auch Rom setzte es auf den '
              'Index.'),
    ],
    originale: [
      archivWerk('ned-kbn-all-00004178-001', 'Spinoza: Tractatus, 1670',
          'Mit dem erfundenen Druckort auf dem Titel.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Tractatus Theologico-Politicus',
          'https://en.wikipedia.org/wiki/Tractatus_Theologico-Politicus'),
    ],
  ),
  Fund(
    id: 'candide',
    titel: 'Voltaire: Candide',
    zeit: '1759',
    kurz: 'Ein dünner Roman, der in Paris und in Genf zugleich verboten '
        'wurde.',
    bilder: const [fbTCandide],
    abschnitte: const [
      FundAbschnitt(
          'Warum verboten',
          'Candide glaubt, in der besten aller Welten zu leben, und '
              'erlebt Krieg, Erdbeben und Inquisition. Paris und Genf '
              'verboten das Buch im Jahr des Erscheinens. 1762 folgte der '
              'Index.'),
      FundAbschnitt(
          'Und noch einmal',
          '1929 hielt der amerikanische Zoll eine Lieferung für eine '
              'Harvard-Vorlesung als unzüchtig fest.'),
    ],
    originale: [
      archivWerk('candideouloptimi00volt_1', 'Candide, Ausgabe von 1761',
          'Auf Französisch. Auch hier fehlt Voltaires Name.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Candide', 'https://en.wikipedia.org/wiki/Candide'),
    ],
  ),
  Fund(
    id: 'encyclopedie',
    titel: 'Diderot: Die Enzyklopädie',
    zeit: '1751 bis 1772, verboten 1759',
    kurz: 'Alles Wissen der Zeit in einem Werk, heimlich zu Ende '
        'gedruckt.',
    bilder: const [fbTEncyclopedie],
    abschnitte: const [
      FundAbschnitt(
          'Warum verboten',
          'Die Artikel prüften Kirche und König mit denselben Maßstäben '
              'wie das Handwerk. 1759 entzog die Regierung nach dem siebten '
              'Band die Druckerlaubnis, im selben Jahr kam das Werk auf den '
              'Index.'),
      FundAbschnitt(
          'Wie es weiterging',
          'Man arbeitete heimlich weiter, geschützt vom obersten Zensor '
              'Malesherbes und von Madame de Pompadour. Louis de Jaucourt '
              'schrieb allein 17.266 Artikel, rund acht am Tag.'),
    ],
    originale: [
      archivWerk('encyclopdieoud01soci', 'Enzyklopädie, erster Band',
          'Aus der dritten Ausgabe, 1778.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Encyclopédie',
          'https://en.wikipedia.org/wiki/Encyclop%C3%A9die'),
    ],
  ),
  Fund(
    id: 'rousseau',
    titel: 'Rousseau: Der Gesellschaftsvertrag',
    zeit: '1762',
    kurz: 'In Genf verbrannt, in Paris verboten, in der Revolution '
        'gefeiert.',
    bilder: const [fbTRousseau],
    abschnitte: const [
      FundAbschnitt(
          'Warum verboten',
          'Die Macht gehört dem Volk, schreibt Rousseau. Seine '
              'Heimatstadt Genf ließ das Buch verbrennen, Paris verbot es, '
              'Rom setzte es auf den Index.'),
      FundAbschnitt(
          'Voltaire dazu',
          'Voltaire mochte Rousseau nicht. Trotzdem schrieb er: Wer ein '
              'Buch mit Gründen verbrennt, gibt zu, dass ihm der Geist für '
              'eine Antwort fehlt.'),
    ],
    originale: [
      archivWerk('ducontratso00rous', 'Du contrat social, 1762',
          'Aus dem Jahr des Verbots.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: The Social Contract',
          'https://en.wikipedia.org/wiki/The_Social_Contract'),
    ],
  ),
  Fund(
    id: 'paine',
    titel: 'Paine: Die Rechte des Menschen',
    zeit: '1791',
    kurz: 'In England als Aufruhr verurteilt, während der Verfasser in '
        'Frankreich saß.',
    bilder: const [fbTPaine],
    abschnitte: const [
      FundAbschnitt(
          'Warum verboten',
          'Paine verteidigt die Französische Revolution und greift die '
              'Erbmonarchie an. In London wurde er in Abwesenheit wegen '
              'Aufruhrs gegen die Krone verurteilt. Er kehrte nie nach '
              'England zurück.'),
    ],
    originale: [
      archivWerk('rightsofmanbeing1791pain', 'Rights of Man, 1791',
          'Das verurteilte Buch.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Rights of Man',
          'https://en.wikipedia.org/wiki/Rights_of_Man'),
    ],
  ),
  Fund(
    id: 'zoonomia',
    titel: 'Erasmus Darwin: Zoonomia',
    zeit: '1794',
    kurz: 'Der verbotene Darwin war der Großvater.',
    bilder: const [fbTZoonomia],
    abschnitte: const [
      FundAbschnitt(
          'Warum verboten',
          'Der Arzt Erasmus Darwin vermutete, dass alles warmblütige '
              'Leben aus einem einzigen lebendigen Faden entstanden sei. Das '
              'war Jahrzehnte vor seinem Enkel. Rom setzte das Buch auf den '
              'Index.'),
      FundAbschnitt(
          'Der Enkel',
          'Charles Darwins „Entstehung der Arten“ stand nie darauf. Du '
              'findest das ganze Buch auf Deutsch in der Bibliothek.'),
    ],
    originale: [
      archivWerk('zoonomiaorlawsof1794darw', 'Zoonomia, 1794',
          'Das Kapitel über die Entstehung heißt „Of Generation“.'),
    ],
    buecher: const ['darwin_arten'],
    quellen: const [
      FundQuelle(
          'Wikipedia: Zoonomia', 'https://en.wikipedia.org/wiki/Zoonomia'),
      FundQuelle('Wikipedia: Index Librorum Prohibitorum',
          'https://en.wikipedia.org/wiki/Index_Librorum_Prohibitorum'),
    ],
  ),
  Fund(
    id: 'kant',
    titel: 'Kant: Kritik der reinen Vernunft',
    zeit: '1781',
    kurz: 'Das schwierigste Buch auf dem Index.',
    bilder: const [fbTKant],
    abschnitte: const [
      FundAbschnitt(
          'Warum verboten',
          'Kant zeigt, dass die Vernunft Gott weder beweisen noch '
              'widerlegen kann. Das Werk wurde im 19. Jahrhundert auf den '
              'Index gesetzt.'),
    ],
    originale: [
      archivWerk('bub_gb_qZEPAAAAQAAJ', 'Kritik der reinen Vernunft, 1787',
          'Die zweite, stark veränderte Auflage.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Critique of Pure Reason',
          'https://en.wikipedia.org/wiki/Critique_of_Pure_Reason'),
      FundQuelle('Wikipedia: Liste der Verfasser und Werke',
          'https://en.wikipedia.org/wiki/List_of_authors_and_works_on_the_Index_Librorum_Prohibitorum'),
    ],
  ),
  Fund(
    id: 'hugo',
    titel: 'Victor Hugo: Der Glöckner von Notre-Dame',
    zeit: '1831',
    kurz: 'Ein Roman rettete eine Kirche und wurde von der Kirche '
        'verboten.',
    bilder: const [fbTHugo],
    abschnitte: const [
      FundAbschnitt(
          'Warum verboten',
          'Ein Priester, der eine junge Frau begehrt und ins Unglück '
              'stürzt: Das genügte für den Index. Später wurde Hugo wieder '
              'von der Liste genommen.'),
    ],
    originale: [
      archivWerk('1831notredamedep01hugo', 'Notre-Dame de Paris, 1831',
          'Der erste Band auf Französisch.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: The Hunchback of Notre-Dame',
          'https://en.wikipedia.org/wiki/The_Hunchback_of_Notre-Dame'),
      FundQuelle('Wikipedia: Liste der Verfasser und Werke',
          'https://en.wikipedia.org/wiki/List_of_authors_and_works_on_the_Index_Librorum_Prohibitorum'),
    ],
  ),
  Fund(
    id: 'heine',
    titel: 'Heine: Reisebilder',
    zeit: '1826 bis 1831, verboten und 1933 verbrannt',
    kurz: 'Er schrieb den Satz über die Bücher und die Menschen schon '
        '1820.',
    bilder: const [fbTHeine],
    abschnitte: const [
      FundAbschnitt(
          'Warum verboten',
          'Heines Spott traf Kirche und Fürsten. Mehrere Werke standen '
              'auf dem Index.'),
      FundAbschnitt(
          'Der Satz von 1820',
          'In seinem Stück „Almansor“ heißt es: „Das war ein Vorspiel '
              'nur, dort wo man Bücher verbrennt, verbrennt man auch am Ende '
              'Menschen.“ Gemeint war eine Koranverbrennung in Spanien. 1933 '
              'brannten auch seine Bücher.'),
    ],
    originale: [
      archivWerk('reisebilder00hein', 'Reisebilder, 1830',
          'Ein Band der Reihe im Original.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Nazi book burnings',
          'https://en.wikipedia.org/wiki/Nazi_book_burnings'),
      FundQuelle('Wikipedia: Liste der Verfasser und Werke',
          'https://en.wikipedia.org/wiki/List_of_authors_and_works_on_the_Index_Librorum_Prohibitorum'),
    ],
  ),
  Fund(
    id: 'berlin1933',
    titel: 'Der Opernplatz in Berlin',
    zeit: '10. Mai 1933',
    kurz: 'Studenten warfen mehr als 25.000 Bücher ins Feuer.',
    abschnitte: const [
      FundAbschnitt(
          'Was geschah',
          'Am 10. Mai 1933 brannten in vielen deutschen '
              'Universitätsstädten Bücher. In Berlin kamen rund 40.000 '
              'Menschen und hörten Goebbels. Geplant und getragen hatte die '
              'Aktion die Deutsche Studentenschaft.'),
      FundAbschnitt(
          'Wen es traf',
          'Unter anderen Sigmund Freud, Albert Einstein, Karl Marx, Rosa '
              'Luxemburg, Bertha von Suttner, Heinrich Mann und Erich Maria '
              'Remarque. Bücher, deren Schutzfrist abgelaufen ist, kannst du '
              'hier ganz lesen.'),
      FundAbschnitt(
          'Ein Jahr danach',
          'Am 10. Mai 1934 öffnete in Paris eine Bibliothek der '
              'verbrannten Bücher, gegründet von Geflohenen.'),
    ],
    buecher: const [
      'freud_traumdeutung',
      'freud_totem',
      'freud_massen',
      'freud_unheimlich',
      'einstein_relativitaet',
      'manifest'
    ],
    quellen: const [
      FundQuelle('Wikipedia: Nazi book burnings',
          'https://en.wikipedia.org/wiki/Nazi_book_burnings'),
      FundQuelle('Wikipedia: Liste der verbrannten Bücher 1933',
          'https://de.wikipedia.org/wiki/Liste_der_verbrannten_B%C3%BCcher_1933'),
    ],
  ),
  Fund(
    id: 'hirschfeld',
    titel: 'Hirschfeld: Die Homosexualität',
    zeit: '1914, verbrannt 1933',
    kurz: 'Sein Institut wurde vier Tage vor dem großen Feuer geplündert.',
    bilder: const [fbTHirschfeld],
    abschnitte: const [
      FundAbschnitt(
          'Was geschah',
          'Der Arzt Magnus Hirschfeld gründete in Berlin das erste '
              'Institut für Sexualwissenschaft. Am 6. Mai 1933 stürmten '
              'Studenten das Haus, am Nachmittag räumte die SA die Bibliothek '
              'aus. Vier Tage später brannte sie. Hirschfeld war auf '
              'Vortragsreise und kam nie zurück.'),
    ],
    originale: [
      archivWerk(
          'DieHomosexualittDesMannesUndDesWeibes1914',
          'Die Homosexualität des Mannes und des Weibes, 1914',
          'Sein Hauptwerk, über tausend Seiten.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Magnus Hirschfeld',
          'https://en.wikipedia.org/wiki/Magnus_Hirschfeld'),
    ],
  ),
  Fund(
    id: 'suttner',
    titel: 'Suttner: Die Waffen nieder!',
    zeit: '1889, verbrannt 1933',
    kurz: 'Ein Roman gegen den Krieg von der ersten Frau mit dem '
        'Friedensnobelpreis.',
    bilder: const [fbTSuttner],
    abschnitte: const [
      FundAbschnitt(
          'Warum verbrannt',
          'Eine Frau verliert durch den Krieg zwei Männer und hört auf, '
              'ihn für ehrenhaft zu halten. Bertha von Suttner bekam 1905 den '
              'Friedensnobelpreis. 1933 stand sie auf den Listen für das '
              'Feuer.'),
    ],
    originale: [
      archivWerk('diewaffenniedere01suttuoft',
          'Die Waffen nieder!, erster Band', 'Der ganze Roman auf Deutsch.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Nazi book burnings',
          'https://en.wikipedia.org/wiki/Nazi_book_burnings'),
    ],
  ),
  Fund(
    id: 'marx',
    titel: 'Marx: Das Kapital',
    zeit: '1867, verbrannt 1933',
    kurz: 'Mit seinen Büchern begann das Feuer in Berlin.',
    bilder: const [fbTMarx],
    abschnitte: const [
      FundAbschnitt(
          'Warum verbrannt',
          'In Berlin wurden die Schriften von Marx und Kautsky als erste '
              'ins Feuer geworfen, begleitet von einem Spruch gegen den '
              'Klassenkampf. Auf dem Index der Kirche stand Marx dagegen nie.'),
    ],
    originale: [
      archivWerk('daskapitalkritik67marx', 'Das Kapital, erster Band 1867',
          'Die Erstausgabe aus Hamburg.'),
    ],
    buecher: const ['manifest'],
    quellen: const [
      FundQuelle('Wikipedia: Nazi book burnings',
          'https://en.wikipedia.org/wiki/Nazi_book_burnings'),
      FundQuelle('Wikipedia: Index Librorum Prohibitorum',
          'https://en.wikipedia.org/wiki/Index_Librorum_Prohibitorum'),
    ],
  ),
  Fund(
    id: 'luxemburg',
    titel: 'Luxemburg: Die Krise der Sozialdemokratie',
    zeit: '1916, verbrannt 1933',
    kurz: 'Im Gefängnis geschrieben und heimlich verbreitet.',
    bilder: const [fbTLuxemburg],
    abschnitte: const [
      FundAbschnitt(
          'Warum verboten',
          'Rosa Luxemburg schrieb mitten im Weltkrieg gegen den '
              'Weltkrieg. Die Schrift erschien unter dem Decknamen Junius. '
              '1933 gehörten ihre Bücher zu den verbrannten.'),
    ],
    originale: [
      archivWerk(
          'DieKriseDerSozialdemokratie',
          'Die Krise der Sozialdemokratie, 1916',
          'Bekannt als Junius-Broschüre.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Nazi book burnings',
          'https://en.wikipedia.org/wiki/Nazi_book_burnings'),
    ],
  ),
  Fund(
    id: 'ulysses',
    titel: 'Joyce: Ulysses',
    zeit: '1922',
    kurz: 'Die amerikanische Post verbrannte das Buch, bis ein Richter es '
        'las.',
    bilder: const [fbTUlysses],
    abschnitte: const [
      FundAbschnitt(
          'Warum verboten',
          'Ein Kapitel in einer Zeitschrift führte 1921 in New York zur '
              'Verurteilung wegen Unzucht. Danach verbrannte die Post '
              'eingeschickte Bücher. In Großbritannien war der Roman bis 1936 '
              'verboten.'),
      FundAbschnitt(
          'Wie es frei wurde',
          '1933 las der Richter John Woolsey das ganze Buch. Es sei nicht '
              'leicht zu lesen, urteilte er, aber keine Pornografie.'),
    ],
    originale: [
      archivWerk('ulysses00joyc_1', 'Ulysses, Paris 1922',
          'Gedruckt von Sylvia Beachs Buchladen Shakespeare and Company.'),
    ],
    quellen: const [
      FundQuelle('Wikipedia: Ulysses',
          'https://en.wikipedia.org/wiki/Ulysses_(novel)'),
      FundQuelle('Wikipedia: United States v. One Book Called Ulysses',
          'https://en.wikipedia.org/wiki/United_States_v._One_Book_Called_Ulysses'),
    ],
  ),
];
