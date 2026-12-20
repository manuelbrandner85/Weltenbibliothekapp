// Teachings of mystics, hermetics and sufis: the words of the old editions,
// each line with a plain explanation and the page of the scan it stands on.

import '../akten/akten_modell.dart';
import 'bilder.dart';
import 'modell.dart';

const geheimschriften = <Geheimschrift>[
  Geheimschrift(
    id: 'eckhart_armut',
    titel: 'Von der Armut',
    wer: 'Meister Eckhart, um 1300',
    kurz: 'Ein Prediger sagt, dass ein freier Mensch sogar Gott loslässt.',
    hintergrund:
        'Meister Eckhart war Mönch im Orden der Dominikaner. Er predigte auf '
        'Deutsch, damit ihn alle verstehen. Am Ende seines Lebens musste er '
        'sich vor einem Glaubensgericht verantworten. Diese Predigt gehört zu '
        'seinen schärfsten. Mit Armut meint er nicht leere Taschen, sondern '
        'ein Inneres, das nichts mehr festhält.',
    fund: Fund('mystische-schriften', 105,
        'Meister Eckharts mystische Schriften, übertragen von Gustav Landauer, Berlin 1903'),
    bild: bildBuchEckhart,
    zeilen: [
      LehrZeile(
          105,
          'Das ist ein armer Mensch, der nichts will und nichts weiss und nichts hat.',
          'Eckhart nennt drei Dinge, die man loslassen kann: das Wollen, das Besserwissen und das Haben.'),
      LehrZeile(
          106,
          'solange ihr den Willen habt, den Willen Gottes zu erfüllen … so lange seid ihr nicht richtig arm',
          'Auch der fromme Wunsch ist noch ein Wunsch. Wer unbedingt gut sein will, kreist weiter um sich selbst.'),
      LehrZeile(
          107,
          'Als ich in meiner ersten Ursache stand, da hatte ich keinen Gott und gehörte mir selbst',
          'Bevor etwas geschaffen war, gab es keine Trennung. Das Wort Gott braucht man erst, wenn einer dem anderen gegenübersteht.'),
      LehrZeile(107, 'Deshalb bitten wir darum, dass wir Gottes entledigt werden',
          'Eckhart meint das Bild, das wir uns von Gott machen. Dieses Bild soll weg, damit nichts mehr dazwischen steht.'),
      LehrZeile(108, 'der Mensch sollte so leben als ob er nicht lebte',
          'Tu, was zu tun ist, ohne es dir selbst anzurechnen.'),
      LehrZeile(
          112,
          'Was ich nach der Zeit bin, das soll sterben und soll zunichte werden',
          'Alles, was einmal angefangen hat, hört auch auf: Name, Rolle, Körper. Er sucht, was davor schon da war.'),
      LehrZeile(
          112,
          'Ein grosser Meister sagt, sein Münden stünde höher als sein Entspringen.',
          'Das Zurückfließen in den Ursprung ist für ihn mehr als das Herauskommen. Das Bild ist ein Fluss, der ins Meer mündet.'),
      LehrZeile(113, 'dass ich und Gott eins sind',
          'An dieser Stelle erregte Eckhart Anstoß. Er meint den innersten Grund des Menschen und nicht den Alltagsmenschen mit seinem Namen.'),
      LehrZeile(
          113,
          'Wer diese Rede nicht versteht, der bekümmere sein Herz nicht damit.',
          'Er wusste, dass viele den Kopf schütteln. Niemand muss das auf Anhieb verstehen.'),
    ],
    quellen: [
      AktenQuelle(
          'Predigt im Scan, Seite 105 bis 113 der Bildfolge', 'https://archive.org/details/mystische-schriften'),
      AktenQuelle('Wikipedia: Meister Eckhart',
          'https://de.wikipedia.org/wiki/Meister_Eckhart'),
    ],
  ),
  Geheimschrift(
    id: 'poimandres',
    titel: 'Poimandres',
    wer: 'Hermes Trismegistos zugeschrieben, Antike',
    kurz: 'Eine riesige Gestalt ruft einen Menschen und zeigt ihm, wie die '
        'Welt entstand.',
    hintergrund:
        'Der Poimandres steht am Anfang des Corpus Hermeticum, einer Sammlung '
        'griechischer Schriften. Als Verfasser galt schon in der Antike '
        'Hermes Trismegistos. Wer sie wirklich schrieb, weiß niemand. Du '
        'liest hier eine deutsche Übersetzung von 1781 in alter '
        'Rechtschreibung.',
    fund: Fund('11912493bsb', 28,
        'Hermes Trismegists Poemander, übersetzt von Dieterich Tiedemann, 1781',
        herkunft: 'Bayerische Staatsbibliothek, gemeinfrei'),
    bild: bildBuchHermes,
    zeilen: [
      LehrZeile(
          28,
          'Als ich einmal über der Dinge Natur nachdachte, und mein Verstand, bey stark gefesselten Sinnen … sich empor schwang',
          'Die Augen und Ohren werden still, das Denken bleibt wach. So beginnt auch heute manche Meditation.'),
      LehrZeile(
          28,
          'ich bin Poemander, der selbständige Verstand, ich weiß, was du verlangst, und bin überall bey dir.',
          'Die Gestalt stellt sich als Geist vor. Sie kommt nicht von weit her, sie war schon immer da.'),
      LehrZeile(
          29,
          'behalte in deinem Herzen, was du zu erfahren begehrst, und ich will dich lehren',
          'Halte deine Frage fest und warte. Die Antwort kommt als Bild und nicht als Vortrag.'),
      LehrZeile(
          29,
          'Ich sahe ein gränzenloses Schauspiel, alles zu einem angenehmen und sanften Lichte geworden',
          'Am Anfang steht in dieser Erzählung nur Licht.'),
      LehrZeile(30, 'Aus dem Lichte schwebte das heilige Wort über die Natur',
          'Ein Wort bringt Ordnung in das Dunkle. Das erinnert an den Anfang der Bibel, wo Gott ebenfalls spricht.'),
      LehrZeile(
          31,
          'Jenes Licht, sprach er, bin ich, das denkende Wesen, dein Gott',
          'Das Licht und der Geist sind hier dasselbe.'),
      LehrZeile(
          39,
          'der Mensch wurde aus Leben und Licht, Seele und Verstand. Aus dem Leben bekam er Seele, aus dem Lichte Verstand.',
          'Der Mensch besteht aus zwei Gaben von oben: Er lebt, und er kann erkennen.'),
      LehrZeile(
          40,
          'wer sich selbst erkannt hatte, gelangte zum vorzüglichen Gut',
          'Der Weg zurück führt über die Frage, wer du im Innersten bist.'),
      LehrZeile(
          40,
          'wer aber aus verkehrter Liebe den Körper liebte, bleibt im Irrthum herumschweifend',
          'Wer sich nur für den Körper hält, findet nach dieser Lehre nicht heim. Viele andere Schulen sehen den Körper freundlicher.'),
    ],
    quellen: [
      AktenQuelle('Scan der Ausgabe von 1781',
          'https://archive.org/details/11912493bsb'),
      AktenQuelle('Wikipedia: Corpus Hermeticum',
          'https://de.wikipedia.org/wiki/Corpus_Hermeticum'),
    ],
  ),
  Geheimschrift(
    id: 'mechthild_tanz',
    titel: 'Das fließende Licht: Der Tanz der Seele',
    wer: 'Mechthild von Magdeburg, 13. Jahrhundert',
    kurz: 'Eine Frau redet mit Gott wie mit einem Geliebten, der sie zum Tanz '
        'auffordert.',
    hintergrund:
        'Mechthild schrieb nicht auf Latein, sondern auf Deutsch. Ihr Buch '
        'mischt Gespräch, Lied und Vision. Der Druck zeigt die alte Sprache '
        'einer mittelalterlichen Handschrift. Lies die Zeilen laut, dann '
        'verstehst du mehr, als du denkst.',
    fund: Fund('10743772bsb', 55,
        'Offenbarungen der Schwester Mechthild von Magdeburg, herausgegeben von Gall Morel, Regensburg 1869',
        herkunft: 'Bayerische Staatsbibliothek, gemeinfrei'),
    bild: bildBuchMechthild,
    zeilen: [
      LehrZeile(55, 'Ich mag nit tanzen, herre, du enleitest mich.',
          'Ich kann nicht tanzen, Herr, wenn du mich nicht führst.'),
      LehrZeile(
          55,
          'Wilt du das ich sere springe, So müst du selber voran singen',
          'Willst du, dass ich hoch springe, dann musst du selbst vorsingen. Sie wartet auf den ersten Ton von drüben.'),
      LehrZeile(
          55,
          'So springe ich in die miñe, Von der miñe in bekantnisse',
          'Dann springe ich in die Liebe und von der Liebe in das Erkennen. Das alte Wort Minne heißt Liebe.'),
      LehrZeile(
          55,
          'Von bekantnisse in gebruchunge, Von gebruchunge über alle mönschliche siñe',
          'Vom Erkennen geht es in den Genuss und von dort über alles hinaus, was Menschen fühlen können.'),
      LehrZeile(
          56,
          'Der visch mag in dem wasser nit ertrinken, Der vogel in dem lufte nit versinken',
          'Ein Fisch ertrinkt nicht im Wasser, ein Vogel stürzt nicht aus der Luft. Jedes Wesen hat einen Ort, der es trägt.'),
      LehrZeile(
          56,
          'Das gold mag in dem füre nit verderben, Wan es enpfat da sin klarheit',
          'Gold geht im Feuer nicht kaputt, es wird dort erst klar. Das sagt sie auch über schwere Zeiten.'),
      LehrZeile(
          56,
          'Got hat allen creaturen das gegeben, Das si ir nature pflegen',
          'Gott gab allen Wesen, dass sie nach ihrer Natur leben dürfen.'),
      LehrZeile(
          57,
          'Wie möhte ich denne miner nature widerstan? Ich müste von allen dingen in got gan',
          'Wie könnte ich mich dann gegen meine Natur stellen? Ihre Natur ist es, zu Gott zu gehen.'),
    ],
    quellen: [
      AktenQuelle('Scan der Ausgabe von 1869',
          'https://archive.org/details/10743772bsb'),
      AktenQuelle('Wikipedia: Mechthild von Magdeburg',
          'https://de.wikipedia.org/wiki/Mechthild_von_Magdeburg'),
    ],
  ),
  Geheimschrift(
    id: 'rumi_rohrfloete',
    titel: 'Das Lied der Rohrflöte',
    wer: 'Dschalal ad-Din Rumi, 13. Jahrhundert',
    kurz: 'Warum die Flöte weint: der Anfang des Mesnevi.',
    hintergrund:
        'Mit diesen Versen beginnt das große Lehrgedicht Rumis. Die Flöte '
        'steht für den Menschen. Sie wurde vom Schilf abgeschnitten und '
        'klingt gerade deshalb. Die deutsche Fassung ist gereimt und hält '
        'sich nicht in jedem Wort an das Persische.',
    fund: Fund('jalal-al-rosen', 69,
        'Mesnevi oder Doppelverse des Scheich Mewlana Dschelal ed din Rumi, übertragen von Georg Rosen'),
    bild: bildBuchRumi,
    zeilen: [
      LehrZeile(
          69,
          'Hör’ auf der Flöte Rohr, was es verkündet, Hör’, wie es klagt, von Sehnsuchtsschmerz entzündet:',
          'Rumi beginnt mit Zuhören. Das erste Wort des ganzen Werkes ist eine Bitte um Stille.'),
      LehrZeile(
          69,
          'Als man mich abschnitt am beschilften See, Da weinte alle Welt bei meinem Weh.',
          'Das Schilf am See ist der Ursprung. Geboren werden heißt hier: abgeschnitten werden.'),
      LehrZeile(
          69,
          'Ich such’ ein sehnend Herz, in dessen Wunde Ich gieße meines Trennungsleides Kunde',
          'Sehnsucht versteht nur, wer selbst welche hat.'),
      LehrZeile(
          70,
          'Sehnt doch nach des Zusammenweilens Glück Der Heimatferne allzeit sich zurück.',
          'Wer weit weg ist von daheim, will zurück. Für Rumi ist das der Motor jeder Suche.'),
      LehrZeile(
          70,
          'Kein Hauch, nein Feuer sich dem Rohr entwindet. Verderben dem, den diese Glut nicht zündet!',
          'Aus der Flöte kommt kein bloßer Atem, sondern Feuer. Wer das nicht spürt, hat nach Rumi das Wichtigste verpasst.'),
      LehrZeile(
          70,
          'Der Liebe Glut ist’s, die im Rohre saust, Der Liebe Seufzen, das im Wein aufbraust.',
          'Dieselbe Kraft klingt in der Musik und gärt im Wein. Sufis nennen sie Liebe.'),
      LehrZeile(71, 'Sei frei, mein Knabe, und durchbrich die Schranke',
          'Gemeint sind Gold und Besitz. Im Vers danach geht es um die Fesseln des Geldes.'),
      LehrZeile(
          71,
          'Denn gössest du das Meer in einen Krug, Was faßt er? Kaum für einen Tag genug.',
          'Ein Krug bleibt ein Krug, auch am Meer. Mehr zu wollen, als man fassen kann, macht nicht satt.'),
    ],
    quellen: [
      AktenQuelle('Scan der Übersetzung von Georg Rosen',
          'https://archive.org/details/jalal-al-rosen'),
      AktenQuelle(
          'Wikipedia: Rumi', 'https://de.wikipedia.org/wiki/Rumi_(Dichter)'),
    ],
  ),
  Geheimschrift(
    id: 'hafis_rose',
    titel: 'Rose, Sprosser und der Kelch des Dschem',
    wer: 'Hafis aus Schiras, 14. Jahrhundert',
    kurz: 'Verse, die wie Liebeslieder klingen und für viele mehr bedeuten.',
    hintergrund:
        'Hafis spricht von Rosen, Wein und Schönheit. Manche lesen ihn '
        'wörtlich, andere sehen in jedem Bild einen Hinweis auf Gott. Beides '
        'hat seit Jahrhunderten Anhänger. Hafis selbst hat es nicht '
        'aufgelöst. Der Sprosser ist ein Singvogel, nahe verwandt mit der '
        'Nachtigall.',
    fund: Fund('derdiwandesgros00goog', 107,
        'Der Diwan des großen lyrischen Dichters Hafis, übersetzt von Vincenz von Rosenzweig-Schwannau'),
    bild: bildBuchHafis,
    zeilen: [
      LehrZeile(
          107,
          'Morgens ging ich in den Garten Eine Rose mir zu pflücken, Als die Töne eines Sprossers Plötzlich mir das Ohr durchzücken.',
          'Er will etwas Schönes mitnehmen und wird von einem Klagelied aufgehalten.'),
      LehrZeile(
          107,
          'Liebesschmerz um eine Rose Fühlet, so wie ich, der Arme, Und erfüllt die ganze Wiese Nun mit seinem lauten Harme.',
          'Der Vogel liebt die Rose und bekommt sie nicht. Hafis erkennt sich in ihm wieder.'),
      LehrZeile(
          107,
          'Freilich blühen gar viele Rosen Hier in diesem Erdenhaine: Doch, vom Dorne unverwundet, Pflückte d’rin noch Keiner eine.',
          'Nichts Schönes gibt es ohne Stich. Das gilt für die Liebe und bei den Sufis auch für die Suche nach Gott.'),
      LehrZeile(
          105,
          'Der Juwel in Dschem’s Pocale Stammt aus anderer Welten Schacht, Du hingegen forderst einen Nur aus Töpferthon gemacht.',
          'Der sagenhafte König Dschem hatte einen Kelch, in dem er die ganze Welt sah. Du kannst diesen Kelch nicht beim Töpfer kaufen.'),
      LehrZeile(
          105,
          'Ist die Welt doch nur vergänglich: Was erwartest du von ihr?',
          'Hafis tröstet sich selbst: Von etwas, das vergeht, darf man nicht alles erwarten.'),
      LehrZeile(
          101,
          'Der Rohe, der noch nie gewandert, Kennt nicht der Liebe Seligkeit',
          'Wer nie aufgebrochen ist, weiß nicht, was Ankommen heißt.'),
    ],
    quellen: [
      AktenQuelle('Scan der Übersetzung von Rosenzweig-Schwannau',
          'https://archive.org/details/derdiwandesgros00goog'),
      AktenQuelle(
          'Wikipedia: Hafis', 'https://de.wikipedia.org/wiki/Hafis'),
    ],
  ),
  Geheimschrift(
    id: 'plotin_flucht',
    titel: 'Die Flucht des Einen zum Einen',
    wer: 'Plotin, 3. Jahrhundert',
    kurz: 'Ein Philosoph versucht zu beschreiben, was man nicht beschreiben '
        'kann.',
    hintergrund:
        'Plotin lehrte in Rom. Seine Schriften heißen Enneaden. Hier steht '
        'der Schluss der letzten Schrift. Er vergleicht das Erlebnis der '
        'Einheit mit dem innersten Raum eines Tempels, den nur Eingeweihte '
        'betreten.',
    fund: Fund('muller-die-enneaden-des-plotin-deu-v.-2-1880', 452,
        'Die Enneaden des Plotin, übersetzt von Hermann Friedrich Müller, Band 2, Berlin 1880'),
    bild: bildBuchPlotin,
    zeilen: [
      LehrZeile(
          452,
          'Da jenes nicht mittheilbar sei, so verbot es das Göttliche jemandem zu offenbaren, dem es nicht auch selber vergönnt gewesen sei zu schauen.',
          'So erklärt Plotin das Schweigen der Mysterien: Man kann es nicht weitersagen, weil Worte nicht reichen.'),
      LehrZeile(
          452,
          'sondern wie entzückt und gottbegeistert steht er gelassen in einsamer Ruhe und ohne Wandel da',
          'Kein Zorn, kein Wunsch, kein Gedanke. Es ist ganz still und trotzdem hellwach.'),
      LehrZeile(
          452,
          'eine Ekstase, eine Vereinfachung und Hingabe seiner selbst, ein Streben nach Berührung, eine Ruhe',
          'Er sucht nach Wörtern und legt mehrere nebeneinander. Vereinfachung ist das ungewöhnlichste davon.'),
      LehrZeile(
          453,
          'in sich allein sein und nicht in dem Seienden, heisst in jenem sein',
          'Wer ganz bei sich ankommt, ist nach Plotin schon beim Einen.'),
      LehrZeile(
          453,
          'wenn er von sich selbst aus hinübergeht wie das Abbild zum Urbild, so hat er das Ziel der Reise erreicht',
          'Du bist das Spiegelbild und gehst zu dem, was sich spiegelt.'),
      LehrZeile(
          453,
          'Ist er aber aus dem Schauen gefallen, so wird er die Tugend in sich erwecken',
          'Der Zustand bleibt nicht. Dann hilft ein gutes, einfaches Leben, um wieder hinzufinden.'),
      LehrZeile(
          453,
          'eine Befreiung von allen Erdenfesseln, ein Leben ohne irdisches Lustgefühl, eine Flucht des einzig Einen zum einzig Einen.',
          'Mit diesem Satz endet das ganze Werk.'),
    ],
    quellen: [
      AktenQuelle('Scan der Ausgabe von 1880',
          'https://archive.org/details/muller-die-enneaden-des-plotin-deu-v.-2-1880'),
      AktenQuelle('Wikipedia: Plotin', 'https://de.wikipedia.org/wiki/Plotin'),
    ],
  ),
  Geheimschrift(
    id: 'theologia_augen',
    titel: 'Die zwei Augen der Seele',
    wer: 'Der Frankfurter, 14. Jahrhundert',
    kurz: 'Ein Auge sieht in die Ewigkeit, das andere in die Zeit.',
    hintergrund:
        'Das Buch heißt Theologia deutsch. Der Verfasser hat seinen Namen '
        'nicht genannt. Vermutlich war er Priester des Deutschen Ordens in '
        'Sachsenhausen bei Frankfurt. Der Druck von 1851 bringt die alte '
        'Sprache, deshalb steht unter jeder Zeile eine Übertragung.',
    fund: Fund('theologiadeutsc00deutgoog', 33,
        'Theologia deutsch, herausgegeben von Franz Pfeiffer, Stuttgart 1851'),
    bild: bildBuchTheologia,
    zeilen: [
      LehrZeile(
          33,
          'der bronne oder ursprunk uber alles das, das dar ûs flüßet oder immer gefließen mag',
          'Der Brunnen ist mehr als alles, was aus ihm fließt. Das Vollkommene ist mehr als jedes einzelne Ding.'),
      LehrZeile(
          33,
          'die sêle Kristi hête zwei ougen, ein rechtes und ein linkes ouge',
          'Die Seele Christi hatte zwei Augen, ein rechtes und ein linkes.'),
      LehrZeile(34, 'das recht ouge in die êwigkeit und in die gotheit',
          'Das rechte Auge blickte in die Ewigkeit und blieb dort ruhig, egal was geschah.'),
      LehrZeile(
          34,
          'Aber mit dem linken ouge sach si in die crêatûre und erkante dâ alle dink',
          'Mit dem linken Auge sah sie die Welt und konnte alles unterscheiden: besser und schlechter, edel und gewöhnlich.'),
      LehrZeile(
          34,
          'das das inwendig und das recht ouge unbewegt, ungehindert und unberüret bleib',
          'Außen war Schmerz, innen blieb ein Teil unberührt. Auf diesen Teil will das Buch zeigen.'),
    ],
    quellen: [
      AktenQuelle('Scan der Ausgabe von 1851',
          'https://archive.org/details/theologiadeutsc00deutgoog'),
      AktenQuelle('Wikipedia: Theologia deutsch',
          'https://de.wikipedia.org/wiki/Theologia_deutsch'),
    ],
  ),
  Geheimschrift(
    id: 'sefer_jezira',
    titel: 'Das Buch der Schöpfung',
    wer: 'Sefer Jezira, Verfasser unbekannt',
    kurz: 'Die Welt entsteht aus zehn Zahlen und zweiundzwanzig Buchstaben.',
    hintergrund:
        'Das Sefer Jezira ist sehr kurz und sehr dunkel. Es gilt als ein '
        'wichtiges Werk der Kabbala. Zehn Zahlen und zweiundzwanzig Buchstaben '
        'ergeben zusammen zweiunddreißig Wege. Der Druck von 1894 stellt den '
        'hebräischen Text und die deutsche Übersetzung nebeneinander.',
    fund: Fund('seferyetsirahse00goldgoog', 60,
        'Sepher Jesirah, herausgegeben und übersetzt von Lazarus Goldschmidt, Frankfurt 1894'),
    bild: bildBuchJezira,
    zeilen: [
      LehrZeile(
          60,
          'In zweiunddreissig verborgenen Bahnen der Weisheit zeichnete Jah Jahve Sebaoth',
          'Schöpfung wird hier wie Schreiben oder Zeichnen beschrieben. Die Bahnen sind Wege, auf denen Weisheit fließt.'),
      LehrZeile(
          60,
          'er schuf seine Welt durch drei Zählprinzipien: Zahl, Zähler und Gezähltes.',
          'Es braucht etwas zum Zählen, jemanden, der zählt, und das, was gezählt wird. Erst zusammen entsteht eine Welt.'),
      LehrZeile(60,
          'Zehn Zahlen ohne etwas und zweiundzwanzig Grundbuchstaben',
          'Die Zahlen stehen für sich allein, noch ohne Dinge. Die Buchstaben sind die des hebräischen Alphabets.'),
      LehrZeile(
          61,
          'zehn und nicht neun, zehn und nicht elf; verstehe mit Weisheit und erkenne mit Einsicht',
          'Nichts weglassen und nichts dazu erfinden. Eine gute Regel für jede Suche.'),
      LehrZeile(
          62,
          'ihr Ende ist in ihrem Anfang gesteckt und ebenso ihr Anfang in ihrem Ende, wie die Flamme an die Kohle gebunden ist',
          'Anfang und Ende gehören zusammen. Eine Flamme gibt es nicht ohne Glut.'),
      LehrZeile(62, 'vor eins was zählst du?',
          'Was war vor dem Ersten? Darauf gibt es keine Antwort, und genau dort soll man anhalten.'),
      LehrZeile(
          62,
          'verschliesse deinen Mund, dass er nicht rede und dein Herz, dass es nicht denke',
          'Wenn die Gedanken davonlaufen, kehre an die Stelle zurück, von der du ausgegangen bist. So steht es im nächsten Halbsatz.'),
    ],
    quellen: [
      AktenQuelle('Scan der Ausgabe von 1894',
          'https://archive.org/details/seferyetsirahse00goldgoog'),
      AktenQuelle('Wikipedia: Sefer Jetzira',
          'https://de.wikipedia.org/wiki/Sefer_Jetzira'),
    ],
  ),
];

/// Works the app already explains elsewhere: here only the old print.
const tabulaDruck = Fund('inhocvoluminede00garlgoog', 383,
    'De Alchemia, Nürnberg 1541, mit der Tabula Smaragdina');
const silesiusDruck = Fund('bub_gb_YeI8AAAAcAAJ', 0,
    'Angelus Silesius, Cherubinischer Wandersmann, Ausgabe von 1737');

const tabulaErklaerungen = <int, String>{
  383: '„Verum sine mendacio, certum, & verissimum“: Wahr ist es, ohne Lüge, '
      'sicher und ganz wahrhaftig.\n\n'
      '„Quod est inferius, est sicut quod est superius“: Was unten ist, ist '
      'wie das, was oben ist.',
  384: 'Hier beginnt die Auslegung eines mittelalterlichen Gelehrten, der '
      'sich Hortulanus nannte.',
};
