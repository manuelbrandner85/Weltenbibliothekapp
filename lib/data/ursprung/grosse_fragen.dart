// Great questions with five levels each. Other questions lead to the page
// that already has the answer.

import '../akten/akten_modell.dart';
import '../erklaert/erklaert_modell.dart';
import 'grosse_fragen_modell.dart';

const grosseFragen = <GrosseFrage>[
  GrosseFrage(
    id: 'bewusstsein',
    titel: 'Was ist Bewusstsein?',
    kurz: 'Warum fühlt sich dein Leben nach etwas an?',
    ebenen: [
      AktenAbschnitt(
        'Das Rot, das nur du siehst',
        'Schau auf etwas Rotes. Dein Auge schickt ein Signal, dein Gehirn '
            'verarbeitet es. Das kann man messen. Aber warum fühlt sich Rot nach '
            'etwas an? Eine Kamera erkennt auch Rot, und wir glauben nicht, dass '
            'sie dabei etwas erlebt.\n\nDer Philosoph David Chalmers nannte das '
            'in den 1990er Jahren das schwierige Problem. Leicht ist für ihn '
            'alles, was sich als Vorgang erklären lässt, etwa Schlaf oder '
            'Aufmerksamkeit. Schwierig ist die Frage, warum dabei überhaupt '
            'jemand zu Hause ist.',
        quellen: [
          AktenQuelle(
              'Wikipedia: Schwieriges Problem des Bewusstseins',
              'https://de.wikipedia.org/wiki/Schwieriges_Problem_des_Bewussts'
                  'eins'),
        ],
      ),
      AktenAbschnitt(
        'Was, wenn der Geist zuerst da war?',
        'Viele Überlieferungen drehen die Reihenfolge um. Für sie macht '
            'nicht das Gehirn das Bewusstsein. Das Bewusstsein war zuerst da, '
            'und die Welt erscheint in ihm.\n\nIn der indischen Lehre des '
            'Advaita sind das innerste Selbst, Atman, und das Ganze, Brahman, '
            'ein und dasselbe. Auch heute vertreten manche Philosophen eine '
            'verwandte Idee. Sie heißt Panpsychismus und sagt: Ein wenig Erleben '
            'steckt in allem, sogar im Stein. Aus vielen kleinen Funken wird '
            'dann ein großer.',
        quellen: [
          AktenQuelle('Wikipedia: Advaita Vedanta',
              'https://de.wikipedia.org/wiki/Advaita_Vedanta'),
          AktenQuelle('Stanford-Lexikon der Philosophie: Panpsychism, englisch',
              'https://plato.stanford.edu/entries/panpsychism/'),
          AktenQuelle(
              'Video im Archiv: Die Brücke zum universellen Bewusstsein, 36 '
                  'Minuten',
              'https://t.me/ArchivWeltenBibliothek/80'),
        ],
      ),
      AktenAbschnitt(
        'Zwei Theorien im Wettkampf',
        'Im Jahr 2025 erschien ein ungewöhnlicher Versuch. Die Anhänger '
            'zweier Theorien schrieben vorher auf, was ihre Theorie voraussagt. '
            'Dann sahen 256 Menschen Bilder, und neutrale Teams maßen dabei ihr '
            'Gehirn.\n\nDie eine Theorie sagt, Bewusstsein entsteht, wenn eine '
            'Nachricht im ganzen Gehirn verbreitet wird. Die andere sagt, es '
            'steckt in der Art, wie der hintere Teil des Gehirns mit sich selbst '
            'verbunden ist. Am Ende passten die Messungen zu keiner von beiden '
            'ganz. Beide müssen nachbessern.',
        quellen: [
          AktenQuelle('Cogitate Consortium in Nature, 2025, englisch',
              'https://www.nature.com/articles/s41586-025-08888-1'),
        ],
      ),
      AktenAbschnitt(
        'Quanten im Kopf?',
        'Der Physiker Roger Penrose und der Narkosearzt Stuart Hameroff '
            'haben eine eigene Idee. In Nervenzellen liegen winzige Röhren aus '
            'Eiweiß. Dort sollen Quantenvorgänge ablaufen, und jeder davon wäre '
            'ein kleiner Moment des Erlebens.\n\nDer Physiker Max Tegmark '
            'rechnete im Jahr 2000 dagegen. Im warmen, feuchten Gehirn zerfallen '
            'solche Zustände seiner Rechnung nach viel zu schnell. Hameroff '
            'widersprach, seine Gruppe kam auf längere Zeiten. Penrose bekam '
            '2020 den Nobelpreis, allerdings für seine Arbeit über Schwarze '
            'Löcher, nicht für diese Theorie.',
        quellen: [
          AktenQuelle('Wikipedia, englisch: Orchestrated objective reduction',
              'https://en.wikipedia.org/wiki/Orchestrated_objective_reduction'),
          AktenQuelle('Nobelpreis 2020 für Roger Penrose',
              'https://www.nobelprize.org/prizes/physics/2020/penrose/facts/'),
        ],
      ),
      AktenAbschnitt(
        'Wer schaut gerade?',
        'Niemand kennt die Antwort. Das Nächste, was wir haben, verstehen '
            'wir am wenigsten.\n\nProbier etwas aus. Setz dich eine Minute still '
            'hin. Bemerke ein Geräusch, dann einen Gedanken, dann das Gefühl '
            'deiner Füße auf dem Boden. Alles drei kommt und geht. Frag dich '
            'dann: Wer hat es bemerkt, und ist dieser Jemand auch gekommen und '
            'gegangen?\n\nManche finden dabei nichts, andere Stille. Schreib dir '
            'auf, was du gefunden hast.',
      ),
    ],
    spruenge: [
      FragenSprung(2, 'Kann der Geist den Körper verlassen?', 'schamanen', 2),
      FragenSprung(4, 'Macht erst der Beobachter die Welt?', 'beobachter', 2),
    ],
    verweise: [
      Verweis('Was Menschen an der Schwelle des Todes erleben', 'unseen',
          'Was Menschen immer wieder erzählen|Nahtod'),
      Verweis('Akte: Samadhi', 'akte', 'bewusstsein/bewusstsein_samadhi'),
    ],
  ),
  GrosseFrage(
    id: 'beobachter',
    titel: 'Ist die Welt da, wenn niemand hinsieht?',
    kurz: 'Was ein Beobachter in der Physik wirklich ist',
    titelbild: AktenBild(
      datei: 'ursprung/solvay.webp',
      breite: 1216,
      hoehe: 880,
      text: 'Das Treffen in Brüssel im Oktober 1927. Vorne in der Mitte sitzt '
          'Albert Einstein, links Marie Curie, hinten rechts steht Werner '
          'Heisenberg.',
      herkunft: 'Benjamin Couprie, gemeinfrei, Wikimedia Commons',
      url: 'https://commons.wikimedia.org/wiki/File:Solvay_conference_1927.jpg',
    ),
    ebenen: [
      AktenAbschnitt(
        'Der Mond, wenn keiner schaut',
        'Albert Einstein fragte auf einem Spaziergang einmal, ob sein '
            'Begleiter wirklich glaube, der Mond sei nur da, wenn jemand '
            'hinschaut. So erzählte es der Physiker Abraham Pais.\n\nDer Grund '
            'war die neue Quantenphysik. Sie sagt für ein Elektron nur '
            'Wahrscheinlichkeiten voraus. Erst wenn man misst, steht ein Ort '
            'fest. War es vorher nirgends? Oder wussten wir es nur nicht?',
        quellen: [
          AktenQuelle(
              'Stanford-Lexikon der Philosophie: Messung in der '
                  'Quantenphysik, englisch',
              'https://plato.stanford.edu/entries/qt-measurement/'),
        ],
      ),
      AktenAbschnitt(
        'Erschafft dein Blick die Wirklichkeit?',
        'Du hast den Satz bestimmt schon gehört: Das Bewusstsein erschafft '
            'die Welt, das habe die Quantenphysik gezeigt. Er hat einen echten '
            'Ursprung. Der Physiker Eugene Wigner schrieb in den 1960er Jahren, '
            'erst der Geist eines Beobachters lege ein Ergebnis fest.\n\nSpäter '
            'gab Wigner diese Idee selbst wieder auf. In Büchern und Filmen lebt '
            'sie weiter, oft ohne diesen zweiten Teil der Geschichte.',
        quellen: [
          AktenQuelle('Wikipedia, englisch: Consciousness causes collapse',
              'https://en.wikipedia.org/wiki/Consciousness_causes_collapse'),
        ],
      ),
      AktenAbschnitt(
        'Ein Gerät genügt',
        'Im Labor braucht es für eine Beobachtung keinen Menschen. Ein '
            'Detektor reicht, sogar ein einzelnes Lichtteilchen, das vorbeikommt '
            'und etwas mitnimmt. Forscher in Wien schickten große Moleküle durch '
            'feine Gitter. Waren die Moleküle heiß und strahlten Wärme ab, '
            'verschwand das Wellenmuster. Das Licht hatte ihren Ort verraten, '
            'obwohl niemand es ansah.\n\nBeobachten heißt in der Physik also: '
            'Eine Spur bleibt in der Umgebung zurück. Deshalb verhalten sich '
            'Tische und Katzen nicht wie Elektronen. Ihre Umgebung schaut immer '
            'zu.',
        quellen: [
          AktenQuelle(
              'Hackermüller und andere in Nature, 2004, frei bei arXiv, '
                  'englisch',
              'https://arxiv.org/abs/quant-ph/0402146'),
        ],
      ),
      AktenAbschnitt(
        'Ein Ergebnis, viele Deutungen',
        'Wie sicher die Rechnungen sind, daran zweifelt kaum jemand. Was sie '
            'bedeuten, ist offen. Niels Bohr fand, man solle nur über das reden, '
            'was man messen kann. David Bohm baute 1952 eine Theorie, in der die '
            'Teilchen immer einen Ort haben und von einer Welle geführt werden. '
            'Hugh Everett schlug 1957 vor, dass jedes mögliche Ergebnis '
            'eintritt, nur in verschiedenen Zweigen der Welt.\n\nAlle drei sagen '
            'dieselben Messwerte voraus. Deshalb hat bisher kein Versuch '
            'entschieden, wer recht hat.',
        quellen: [
          AktenQuelle('Stanford-Lexikon: Viele Welten, englisch',
              'https://plato.stanford.edu/entries/qm-manyworlds/'),
          AktenQuelle('Stanford-Lexikon: Bohm, englisch',
              'https://plato.stanford.edu/entries/qm-bohm/'),
        ],
      ),
      AktenAbschnitt(
        'Was dein Blick wirklich verändert',
        'Mit den Augen allein verschiebst du kein Elektron. Trotzdem '
            'verändert Aufmerksamkeit viel. Worauf du achtest, das merkst du '
            'dir. Wem du zuhörst, der erzählt anders. Wer aufschreibt, wie er '
            'schläft oder übt, ändert oft schon dadurch sein Verhalten.\n\nMach '
            'heute einen kleinen Versuch. Such auf einem bekannten Weg zehn '
            'Dinge, die du nie bemerkt hast. Sie waren immer da. Für dich '
            'entstehen sie erst jetzt.',
      ),
    ],
    spruenge: [
      FragenSprung(2, 'Und was ist Bewusstsein überhaupt?', 'bewusstsein', 1),
      FragenSprung(4, 'Ist die Welt vielleicht ein Hologramm?', 'hologramm', 1),
    ],
    verweise: [
      Verweis('Doppelspalt selbst ausprobieren', 'werkzeug',
          'ursprung/Quantenphysik'),
      Verweis('Wie die Quanten entdeckt wurden', 'erklaert',
          'physik/wie_es_anfing'),
    ],
  ),
  GrosseFrage(
    id: 'geometrie',
    titel: 'Folgt die Natur einem Bauplan?',
    kurz: 'Der Goldene Schnitt, Spiralen und die Körper des Platon',
    titelbild: AktenBild(
      datei: 'ursprung/fragen/leonardo.webp',
      breite: 1197,
      hoehe: 1216,
      text: 'Ein Körper mit aufgesetzten Spitzen, gezeichnet von Leonardo da '
          'Vinci für das Buch von Luca Pacioli.',
      herkunft: 'Leonardo da Vinci, gemeinfrei, Wikimedia Commons',
      url: 'https://commons.wikimedia.org/wiki/File:De_divina_proportione_-_Do'
          'decaedron_Elevatum_Vacuum.jpg',
    ),
    ebenen: [
      AktenAbschnitt(
        'Die göttliche Proportion',
        '1509 erschien in Venedig ein Buch mit dem Titel „Von der göttlichen '
            'Proportion“. Der Mönch Luca Pacioli schrieb es, Leonardo da Vinci '
            'zeichnete dafür die Körper. Es geht um eine einzige Teilung: Eine '
            'Strecke wird so geteilt, dass der kurze Teil sich zum langen '
            'verhält wie der lange zur ganzen Strecke. Die Zahl dazu ist rund '
            '1,618.\n\nPacioli fand sie göttlich, weil sie sich nie ganz '
            'ausschreiben lässt. Seither suchen Menschen sie überall.',
        quellen: [
          AktenQuelle('Das Buch von 1509 bei archive.org',
              'https://archive.org/details/divinaproportion00paci'),
          AktenQuelle('Wikipedia: Luca Pacioli',
              'https://de.wikipedia.org/wiki/Luca_Pacioli'),
        ],
        bilder: [
          AktenBild(
            datei: 'ursprung/fragen/pacioli.webp',
            breite: 757,
            hoehe: 1216,
            text: 'Das Titelblatt von „De divina proportione“.',
            herkunft: 'Luca Pacioli, Attribution, Wikimedia Commons',
            url: 'https://commons.wikimedia.org/wiki/File:De_divina_proportion'
                'e_title_page.png',
          ),
        ],
      ),
      AktenAbschnitt(
        'Formen, aus denen die Welt besteht',
        'Platon schrieb vor rund 2.400 Jahren, die Elemente hätten Formen. '
            'Feuer sei eine spitze Pyramide, Erde ein Würfel, Luft ein '
            'Achtflächner und Wasser ein Zwanzigflächner. Der fünfte Körper '
            'stehe für das Ganze.\n\nAus diesem Gedanken wuchs, was heute '
            'Heilige Geometrie heißt. Viele sehen in der Blume des Lebens, in '
            'Kirchenfenstern und Mandalas dieselbe Ordnung wie in einer Blüte. '
            'Wer so ein Muster zeichnet, kommt oft zur Ruhe, und das allein ist '
            'schon etwas wert.',
        quellen: [
          AktenQuelle('Wikipedia: Platonischer Körper',
              'https://de.wikipedia.org/wiki/Platonischer_K%C3%B6rper'),
        ],
      ),
      AktenAbschnitt(
        'Was die Sonnenblume zählt',
        'Zähl die Spiralen im Korb einer Sonnenblume. Oft sind es 34 in die '
            'eine und 55 in die andere Richtung, oder 21 und 34. Das sind Zahlen '
            'aus einer Reihe, in der jede Zahl die Summe der beiden vorigen ist. '
            'Teilst du zwei Nachbarn, kommst du nahe an 1,618.\n\nDer Grund ist '
            'einfacher, als man denkt. Jeder neue Kern rückt um rund 137,5 Grad '
            'weiter. So liegt er fast nie hinter einem anderen, und alle haben '
            'Platz. 1992 ließen zwei französische Forscher Tropfen einer '
            'magnetischen Flüssigkeit in eine Schale fallen. Die Tropfen stießen '
            'sich ab und bildeten von selbst dieselben Spiralen.',
        quellen: [
          AktenQuelle('Wikipedia: Phyllotaxis, die Stellung der Blätter',
              'https://de.wikipedia.org/wiki/Phyllotaxis'),
          AktenQuelle('Douady und Couder, 1992, englisch',
              'https://pubmed.ncbi.nlm.nih.gov/10045303/'),
        ],
      ),
      AktenAbschnitt(
        'Wo die Zahl nur hineingelesen wird',
        'Nicht jede schöne Spirale ist golden. Das Gehäuse des Nautilus gilt '
            'als Paradebeispiel. Misst man nach, wächst es zwar gleichmäßig, '
            'aber meist mit einem anderen Wert. Bei Spiralgalaxien ändert sich '
            'der Winkel sogar von innen nach außen.\n\nAuch an alten Bauwerken '
            'findet man den Goldenen Schnitt oft nur, wenn man sich die '
            'passenden Kanten aussucht. Unser Gehirn ist sehr gut darin, Muster '
            'zu finden. Manchmal findet es auch welche, die keiner hineingelegt '
            'hat.',
        quellen: [
          AktenQuelle('Wikipedia, englisch: Golden spiral',
              'https://en.wikipedia.org/wiki/Golden_spiral'),
          AktenQuelle('Wikipedia: Goldener Schnitt',
              'https://de.wikipedia.org/wiki/Goldener_Schnitt'),
        ],
      ),
      AktenAbschnitt(
        'Ordnung ohne Baumeister?',
        'Die Natur folgt Regeln, und manche davon lassen sich in einer '
            'einzigen Zahl schreiben. Offen bleibt, warum die Welt sich '
            'überhaupt in Zahlen schreiben lässt.\n\nFür die einen steht '
            'dahinter ein Geist, der plant. Für die anderen genügt, dass '
            'sparsame Lösungen sich durchsetzen. Nimm einen Kiefernzapfen und '
            'zähl seine Spiralen in beide Richtungen. Welche zwei Zahlen hast du '
            'gefunden?',
      ),
    ],
    spruenge: [
      FragenSprung(
          2, 'Wer lehrte solche Geheimnisse in alter Zeit?', 'mysterien', 2),
      FragenSprung(4, 'Gibt es die Muster auch ohne uns?', 'beobachter', 1),
    ],
    verweise: [
      Verweis('Symbol: Blume des Lebens', 'symbol', 'blume_des_lebens'),
    ],
  ),
  GrosseFrage(
    id: 'tempel',
    titel: 'Wer baute den ersten Tempel?',
    kurz: 'Göbekli Tepe und die Frage, was zuerst kam',
    titelbild: AktenBild(
      datei: 'ursprung/zeit/goebekli.webp',
      breite: 1216,
      hoehe: 808,
      text: 'Der Steinkreis von Göbekli Tepe während der Grabung.',
      herkunft: 'Teomancimit, CC BY-SA 3.0, Wikimedia Commons',
      url: 'https://commons.wikimedia.org/wiki/File:G%C3%B6bekli_Tepe,_Urfa.jp'
          'g',
    ),
    ebenen: [
      AktenAbschnitt(
        'Ein Hügel voller Pfeiler',
        'Im Südosten der Türkei liegt ein runder Hügel. 1994 sah der '
            'Archäologe Klaus Schmidt dort behauene Steine aus dem Boden ragen. '
            'Darunter lagen Kreise aus Pfeilern, die höchsten über fünf Meter '
            'hoch, mit Füchsen, Schlangen und Geiern im Relief.\n\nDie Anlage '
            'wurde ab etwa 9.500 v. Chr. gebaut. Das ist rund 6.000 Jahre vor '
            'den ältesten Teilen von Stonehenge. Es gab dort noch keine Töpfe, '
            'keine Räder und keine Schrift.',
        quellen: [
          AktenQuelle('Wikipedia: Göbekli Tepe',
              'https://de.wikipedia.org/wiki/G%C3%B6bekli_Tepe'),
        ],
      ),
      AktenAbschnitt(
        'Zuerst der Tempel, dann die Stadt',
        'So fasste Klaus Schmidt seine Idee zusammen. Lange hieß es: Erst '
            'kamen Ackerbau und Dörfer, dann hatten die Menschen Zeit für '
            'Religion. In Göbekli Tepe schien es umgekehrt. Jäger und Sammler '
            'trafen sich zum Feiern und Bauen, und um alle satt zu bekommen, '
            'begannen sie Getreide anzubauen.\n\nAndere gingen weiter. Sie lasen '
            'im Pfeiler 43 das Bild eines Kometen, der die Erde traf, oder '
            'vermuteten hier den Garten Eden. Die Ausgräber haben beides nie '
            'bestätigt.',
        quellen: [
          AktenQuelle('Wikipedia, englisch: Göbekli Tepe',
              'https://en.wikipedia.org/wiki/G%C3%B6bekli_Tepe'),
        ],
      ),
      AktenAbschnitt(
        'Häuser, Zisternen, Reibsteine',
        'Spätere Grabungen zeigten mehr als Kreise. Neben den großen Anlagen '
            'standen von Anfang an kleine Häuser. Menschen fingen Regenwasser in '
            'Becken auf und mahlten große Mengen wildes Getreide. Darüber '
            'erschien 2019 eine Arbeit. Es war also wohl kein einsamer '
            'Wallfahrtsort. Hier wurde auch gewohnt, zumindest einen Teil des '
            'Jahres.\n\nIn der Nähe liegt Karahan Tepe, ein zweiter Hügel mit '
            'Pfeilern und Figuren. Viele weitere Fundorte der Gegend sind noch '
            'kaum angerührt.',
        quellen: [
          AktenQuelle(
              'Dietrich und andere, 2019: Getreide in Göbekli Tepe, englisch',
              'https://journals.plos.org/plosone/article?id=10.1371/journal.p'
                  'one.0215214'),
          AktenQuelle('Wikipedia, englisch: Karahan Tepe',
              'https://en.wikipedia.org/wiki/Karahan_Tepe'),
        ],
      ),
      AktenAbschnitt(
        'Wurde der Ort absichtlich begraben?',
        'Lange hieß es, die Erbauer hätten die Kreise am Ende feierlich '
            'zugeschüttet. Heute gehen die Ausgräber eher davon aus, dass der '
            'Hang rutschte, vielleicht nach einem Erdbeben, und die Anlagen mit '
            'Schutt füllte.\n\nAuch das Wort Tempel ist umstritten. Wir wissen '
            'nicht, ob die Menschen dort zwischen heilig und alltäglich '
            'unterschieden haben. Vielleicht waren die Kreise '
            'Versammlungshäuser, in denen man auch betete, stritt und feierte.',
        quellen: [
          AktenQuelle('Wikipedia: Göbekli Tepe, auch über die Verfüllung',
              'https://de.wikipedia.org/wiki/G%C3%B6bekli_Tepe'),
        ],
      ),
      AktenAbschnitt(
        'Was trägt, wenn viele zusammen bauen?',
        'Die Pfeiler wiegen viele Tonnen. Kein einzelner Mensch und keine '
            'einzelne Familie hätte sie bewegt. Es brauchte eine Geschichte, die '
            'viele teilten, und wohl auch ein gutes Essen.\n\nWir wissen nicht, '
            'wie diese Geschichte hieß. Aber sie war stark genug, dass Menschen '
            'dafür Steine brachen, lange bevor es einen König gab, der es '
            'befahl. Wofür würdest du mit hundert anderen einen Stein tragen?',
      ),
    ],
    spruenge: [
      FragenSprung(
          3, 'Wurde eine ältere Welt durch eine Flut zerstört?', 'cuvier', 2),
      FragenSprung(4, 'Waren die Menschen damals friedlicher?', 'saharasia', 3),
    ],
    verweise: [
      Verweis('Göbekli Tepe in der Zeitleiste', 'urzeit', 'goebekli-tepe'),
      Verweis('Akte: Atlantis', 'akte',
          'versunkene_welten/versunkene_welten_atlantis'),
    ],
  ),
  GrosseFrage(
    id: 'schamanen',
    titel: 'Kann der Geist auf Reisen gehen?',
    kurz: 'Trommeln, Trance und die Welt der Schamanen',
    titelbild: AktenBild(
      datei: 'ursprung/fragen/schamane.webp',
      breite: 758,
      hoehe: 400,
      text: 'Ein tungusischer Schamane in einem Buch des Niederländers '
          'Nicolaes Witsen, gedruckt um 1700. Der Zeichner gab ihm Krallen '
          'an den Füßen.',
      herkunft: 'gemeinfrei, Wikimedia Commons',
      url: 'https://commons.wikimedia.org/wiki/File:Witsen%27s_Shaman.JPG',
    ),
    ebenen: [
      AktenAbschnitt(
        'Ein Wort aus Sibirien',
        'Das Wort Schamane stammt von den Tungusen im Osten Sibiriens. Bei '
            'ihnen heißt so ein Mensch, der im Auftrag der Gemeinschaft mit '
            'Geistern spricht. Reisende brachten das Wort nach Europa.\n\nEine '
            'Schamanin oder ein Schamane heilt, sucht verlorene Seelen und '
            'begleitet Tote. Man wählt das Amt selten selbst. Es wird vererbt, '
            'oder Geister der Ahnen berufen jemanden, oft durch eine schwere '
            'Krankheit.',
        quellen: [
          AktenQuelle('Wikipedia: Schamanismus',
              'https://de.wikipedia.org/wiki/Schamanismus'),
        ],
      ),
      AktenAbschnitt(
        'Auf dem Schlag der Trommel',
        'Vom Amazonas bis zur sibirischen Tundra kennen Menschen Wege, den '
            'Geist zu verändern. In manchen Erzählungen aus Sibirien ist die '
            'Trommel ein Reittier. Auf ihr reist der Schamane in die obere oder '
            'die untere Welt. Der Forscher Mircea Eliade machte daraus 1951 ein '
            'großes Bild: Überall auf der Erde gebe es dieselbe alte Technik der '
            'Ekstase.\n\nDer Amerikaner Michael Harner baute darauf Kurse auf. '
            'Teilnehmer legen sich hin, hören schnelle Trommelschläge und '
            'stellen sich einen Eingang in die Erde vor. Viele berichten danach '
            'von Tieren, die sie begleiten.',
        quellen: [
          AktenQuelle('Wikipedia, englisch: Neoshamanism',
              'https://en.wikipedia.org/wiki/Neoshamanism'),
        ],
      ),
      AktenAbschnitt(
        'Was im Gehirn geschieht',
        'Forscher legten erfahrene Teilnehmer in den Scanner und spielten '
            'ihnen Trommeln vor. Bei gleichmäßigem schnellem Schlag kamen sie in '
            'Trance, bei unregelmäßigem nicht. In der Trance arbeiteten Gebiete '
            'enger zusammen, die mit inneren Bildern zu tun haben. Die Hörbahn '
            'war dagegen stärker abgekoppelt. Der Klang trat in den Hintergrund, '
            'die innere Welt nach vorn.\n\nDas erklärt, warum sich eine solche '
            'Reise echt anfühlt. Ob es die Orte der Reise auch außerhalb des '
            'Kopfes gibt, kann ein Scanner nicht zeigen.',
        quellen: [
          AktenQuelle('Hove und andere, Cerebral Cortex 2016, englisch',
              'https://pubmed.ncbi.nlm.nih.gov/26108612/'),
        ],
      ),
      AktenAbschnitt(
        'Ein Name für sehr verschiedene Menschen',
        'Viele Völkerkundler halten das große gemeinsame Bild für eine '
            'Erfindung aus Büchern. Heilkundige der Lakota, der Mongolen und am '
            'Amazonas tun Verschiedenes und nennen sich auch verschieden. Manche '
            'von ihnen ärgern sich, wenn ihr Wissen als Wochenendkurs verkauft '
            'wird.\n\nVorsicht gilt bei Pflanzen wie Ayahuasca. Sie können '
            'gefährlich sein, vor allem zusammen mit Medikamenten oder bei einer '
            'Neigung zu Psychosen. Der Wirkstoff DMT ist in Deutschland '
            'verboten. Für eine Trance reicht auch der Rhythmus.',
        quellen: [
          AktenQuelle('Wikipedia: Schamanismus, Abschnitt Kritik',
              'https://de.wikipedia.org/wiki/Schamanismus'),
          AktenQuelle('Wikipedia: Ayahuasca',
              'https://de.wikipedia.org/wiki/Ayahuasca'),
        ],
      ),
      AktenAbschnitt(
        'Hören, gehen, zurückkommen',
        'In vielen Berichten gibt es drei Teile: Man geht los, man begegnet '
            'jemandem, man bringt etwas für die anderen mit. Der dritte Teil '
            'wird oft vergessen. Die Reise galt dem Kranken oder dem Dorf, nicht '
            'dem eigenen Erlebnis.\n\nWenn du magst, hör zehn Minuten einer '
            'gleichmäßigen Trommel oder dem Regen zu. Schreib danach ein Bild '
            'auf, das kam. Wem könnte es nützen?',
      ),
    ],
    spruenge: [
      FragenSprung(
          2, 'Was geschah in den Mysterien der Griechen?', 'mysterien', 1),
      FragenSprung(
          3, 'Was ist dieses Bewusstsein, das da reist?', 'bewusstsein', 3),
    ],
    verweise: [
      Verweis('Krafttiere und Totems', 'erklaert', 'voelkerwissen/krafttiere'),
      Verweis('Tengri, der blaue Himmel', 'erklaert', 'voelkerwissen/tengri'),
      Verweis('Gateway-Kammer: Reise mit zwei Tönen', 'werkzeug',
          'ursprung/Gateway-Kammer'),
    ],
  ),
  GrosseFrage(
    id: 'mysterien',
    titel: 'Was geschah in Eleusis?',
    kurz: 'Das bestgehütete Geheimnis der Antike',
    titelbild: AktenBild(
      datei: 'ursprung/fragen/ninnion.webp',
      breite: 1014,
      hoehe: 1216,
      text: 'Die Tafel der Ninnion aus Eleusis, um 370 v. Chr. Sie zeigt '
          'Eingeweihte auf dem Weg zu den beiden Göttinnen.',
      herkunft: 'Foto: Marsyas, gemeinfrei, Wikimedia Commons',
      url: 'https://commons.wikimedia.org/wiki/File:NAMA_Myst%C3%A8res_d%27Ele'
          'usis.jpg',
    ),
    ebenen: [
      AktenAbschnitt(
        'Eine Nacht, über die niemand sprach',
        'Jeden Herbst zogen viele Menschen von Athen nach Eleusis, gut '
            'zwanzig Kilometer weit. Sie hatten gefastet. Am Ziel tranken sie '
            'einen Trank aus Gerste und Minze, den Kykeon. Dann gingen sie in '
            'eine große Halle, und was dort geschah, durfte keiner erzählen. '
            'Darauf stand der Tod.\n\nMitmachen konnten Männer und Frauen, Freie '
            'und Sklaven, wenn sie Griechisch verstanden und niemanden getötet '
            'hatten. Das Fest gab es weit über tausend Jahre lang.',
        quellen: [
          AktenQuelle('Wikipedia: Mysterien von Eleusis',
              'https://de.wikipedia.org/wiki/Mysterien_von_Eleusis'),
        ],
      ),
      AktenAbschnitt(
        'Mutter und Tochter',
        'Die Geschichte dahinter kannte jeder. Hades raubt Persephone in die '
            'Unterwelt. Ihre Mutter Demeter sucht sie, und solange sie trauert, '
            'wächst nichts auf der Erde. Am Ende darf die Tochter für einen Teil '
            'des Jahres zurück. Mit ihr kommt das Korn.\n\nCicero war selbst '
            'eingeweiht. Er schrieb, man lerne dort, mit Freude zu leben und mit '
            'einer besseren Hoffnung zu sterben. Mehr verriet auch er nicht.',
        quellen: [
          AktenQuelle('Wikipedia, englisch: Eleusinian Mysteries',
              'https://en.wikipedia.org/wiki/Eleusinian_Mysteries'),
        ],
      ),
      AktenAbschnitt(
        'War etwas im Trank?',
        '1978 schlugen der Pilzforscher Gordon Wasson, der Chemiker Albert '
            'Hofmann und der Altphilologe Carl Ruck eine Erklärung vor. Auf '
            'Getreide wächst ein Pilz, das Mutterkorn. Er enthält Stoffe, die '
            'mit LSD verwandt sind, und Hofmann hatte LSD entdeckt. Vielleicht '
            'war der Trank also ein Rauschmittel.\n\nAus Eleusis selbst kennen '
            'wir keinen Fund, der das zeigt. Mutterkorn ist außerdem sehr '
            'giftig, im Mittelalter starben daran viele Menschen. Versuche, den '
            'Trank nachzubauen, brachten kein klares Ergebnis. Müdigkeit, '
            'Fasten, Dunkelheit und plötzliches Licht können auch ohne Pilz '
            'überwältigen.',
        quellen: [
          AktenQuelle(
              'Wikipedia, englisch: Eleusinian Mysteries, auch über den Trank',
              'https://en.wikipedia.org/wiki/Eleusinian_Mysteries'),
          AktenQuelle('Wikipedia: Mutterkorn',
              'https://de.wikipedia.org/wiki/Mutterkorn'),
        ],
      ),
      AktenAbschnitt(
        'Wie die Mysterien endeten',
        'Oft heißt es, die Kirche habe alle diese Schulen zerstört. Genauer '
            'war es so: Der christliche Kaiser Theodosius verbot im Jahr 392 die '
            'Feiern. 395 verwüsteten die Goten unter Alarich das Heiligtum. Auch '
            'der Kult des Mithras verschwand in wenigen Generationen, weil sich '
            'das Christentum durchsetzte.\n\nDas Alter der Lehren wird ebenfalls '
            'gern übertrieben. Die Schriften des Hermes Trismegistos galten als '
            'so alt wie Moses. 1614 zeigte der Gelehrte Isaac Casaubon an der '
            'Sprache, dass sie erst aus der Zeit nach Christus stammen. „Wie '
            'oben, so unten“ geht auf die Smaragdtafel zurück, deren älteste '
            'bekannte Fassung arabisch ist.',
        quellen: [
          AktenQuelle('Wikipedia: Mithraismus',
              'https://de.wikipedia.org/wiki/Mithraismus'),
          AktenQuelle('Wikipedia: Corpus Hermeticum',
              'https://de.wikipedia.org/wiki/Corpus_Hermeticum'),
          AktenQuelle('Wikipedia: Tabula Smaragdina',
              'https://de.wikipedia.org/wiki/Tabula_Smaragdina'),
        ],
      ),
      AktenAbschnitt(
        'Muss ein Geheimnis geheim bleiben?',
        'Vielleicht schwiegen die Eingeweihten nicht nur aus Angst. '
            'Vielleicht ließ sich das Erlebte einfach nicht erzählen. Wer nur '
            'hört, dass man ihm in der Dunkelheit ein Licht zeigte, weiß noch '
            'nicht, wie das war.\n\nDenk an einen Augenblick, der dich verändert '
            'hat. Eine Geburt, ein Abschied, eine Nacht im Freien. Könntest du '
            'ihn jemandem so beschreiben, dass er ihn auch erlebt?',
      ),
    ],
    spruenge: [
      FragenSprung(3, 'Suchten auch Schamanen diesen Zustand?', 'schamanen', 3),
      FragenSprung(
          4, 'Welche Ordnung sahen die Alten in der Welt?', 'geometrie', 2),
    ],
  ),
  GrosseFrage(
    id: 'hologramm',
    titel: 'Ist die Welt ein Hologramm?',
    kurz: 'Von Michael Talbot bis zu den Schwarzen Löchern',
    titelbild: AktenBild(
      datei: 'ursprung/fragen/hologramm.webp',
      breite: 494,
      hoehe: 728,
      text: 'Zwei Fotos desselben Hologramms aus verschiedenen Blickwinkeln. '
          'Es ist flach und zeigt trotzdem einen Gegenstand mit Tiefe.',
      herkunft: 'Holo-Mouse.jpg: Georg-Johann Lay derivative work: Epzcaw, '
          'gemeinfrei, Wikimedia Commons',
      url: 'https://commons.wikimedia.org/wiki/File:Holomouse2.jpg',
    ),
    ebenen: [
      AktenAbschnitt(
        'Ein Bild, das in jedem Teil ganz ist',
        'Ein Hologramm ist ein flacher Film. Scheint das richtige Licht '
            'darauf, siehst du einen Gegenstand im Raum und kannst ein Stück um '
            'ihn herumschauen. Schneidest du den Film durch, zeigt jede Hälfte '
            'noch das ganze Bild, nur etwas unschärfer.\n\nDas brachte Menschen '
            'auf einen Gedanken. Was, wenn auch unsere Welt so gebaut ist? Wenn '
            'das Feste und Räumliche nur erscheint, während die eigentliche '
            'Auskunft woanders steht?',
        quellen: [
          AktenQuelle('Wikipedia: Holografie',
              'https://de.wikipedia.org/wiki/Holografie'),
        ],
      ),
      AktenAbschnitt(
        'Talbots Buch',
        '1991 schrieb Michael Talbot das Buch „Das holographische '
            'Universum“. Er verband zwei Forscher. Der Physiker David Bohm '
            'sprach von einer eingefalteten Ordnung, in der alles mit allem '
            'zusammenhängt. Der Hirnforscher Karl Pribram vermutete, dass '
            'Erinnerungen im Gehirn verteilt gespeichert sind wie Licht in einem '
            'Hologramm.\n\nTalbot erklärte damit auch Wunderheilungen, '
            'Nahtoderlebnisse und Gedankenübertragung. Wenn jeder Teil das Ganze '
            'enthält, so sein Gedanke, dann ist nichts wirklich getrennt. Er '
            'starb schon 1992, mit 38 Jahren. Sein Buch ist noch geschützt. Beim '
            'Internet Archive kannst du es mit einem kostenlosen Konto '
            'ausleihen, der Link steht unten.',
        quellen: [
          AktenQuelle(
              'Internet Archive: Das Buch ausleihen (englisch, Konto nötig)',
              'https://archive.org/details/holographicunive0000mich'),
          AktenQuelle('Wikipedia, englisch: Michael Talbot',
              'https://en.wikipedia.org/wiki/Michael_Talbot_(author)'),
          AktenQuelle('Wikipedia, englisch: Holonomic brain theory',
              'https://en.wikipedia.org/wiki/Holonomic_brain_theory'),
        ],
      ),
      AktenAbschnitt(
        'Was Physiker mit dem Wort meinen',
        'In der Physik gibt es wirklich ein holografisches Prinzip. Es '
            'entstand bei der Arbeit über Schwarze Löcher. Wie viel Auskunft in '
            'ein Schwarzes Loch passt, hängt von seiner Oberfläche ab und nicht '
            'von seinem Rauminhalt. Gerard ’t Hooft schlug 1993 vor, dass es '
            'überall so sein könnte. Leonard Susskind baute den Gedanken '
            'aus.\n\n1997 fand Juan Maldacena ein Rechenmodell, in dem eine Welt '
            'mit Schwerkraft genau einer flacheren Welt ohne Schwerkraft '
            'entspricht. Es beschreibt allerdings ein anderes Weltall als '
            'unseres, eines mit einer Art Rand.',
        quellen: [
          AktenQuelle('Wikipedia: Holografisches Prinzip',
              'https://de.wikipedia.org/wiki/Holografisches_Prinzip'),
          AktenQuelle('Wikipedia, englisch: Holographic principle',
              'https://en.wikipedia.org/wiki/Holographic_principle'),
        ],
      ),
      AktenAbschnitt(
        'Nachgemessen in Illinois',
        'Am Fermilab bei Chicago suchten Forscher mit zwei Lasergeräten nach '
            'einem feinen Zittern des Raumes. Ein bestimmtes Modell eines '
            'holografischen Raumes hatte es vorausgesagt. 2015 meldeten sie: '
            'Dieses Zittern gibt es nicht. Damit ist ein Modell vom Tisch, das '
            'Prinzip selbst nicht.\n\nTalbots Schluss auf Wunder und '
            'Gedankenübertragung folgt aus der Physik aber nicht. Das Prinzip '
            'sagt etwas darüber, wie viel Auskunft in den Raum passt. Es sagt '
            'nichts darüber, dass ein Teil von dir die ganze Welt enthält.',
        quellen: [
          AktenQuelle(
              'Fermilab über die Messung, 2015, englisch',
              'https://news.fnal.gov/2015/12/holometer-rules-out-first-theory'
                  '-of-space-time-correlations/'),
        ],
      ),
      AktenAbschnitt(
        'Wäre der Tisch dann weniger echt?',
        'Nimm an, die Physiker finden eines Tages heraus, dass der Raum aus '
            'etwas Flacherem entsteht. Dein Kaffee wäre immer noch heiß. Auch '
            'Wärme entsteht aus etwas anderem, aus dem Gezappel von Teilchen, '
            'und niemand nennt sie deshalb Täuschung.\n\nDas Bild vom Teil, der '
            'das Ganze spiegelt, ist sehr alt. Vielleicht sagt es weniger über '
            'Schwarze Löcher und mehr darüber, wie wir uns fühlen, wenn wir in '
            'den Nachthimmel schauen. Wann hast du dich zuletzt als Teil von '
            'etwas Ganzem gefühlt?',
      ),
    ],
    spruenge: [
      FragenSprung(
          2, 'Was sahen Menschen in solchen Zuständen?', 'schamanen', 2),
      FragenSprung(4, 'Wer schaut sich das Bild an?', 'bewusstsein', 5),
    ],
    verweise: [
      Verweis('Akte: Leben wir in einer Simulation?', 'akte',
          'bewusstsein/bewusstsein_simulation'),
      Verweis('Was ist Verschränkung?', 'erklaert', 'physik/verschraenkung'),
    ],
  ),
  GrosseFrage(
    id: 'urzeitcode',
    titel: 'Steckt die Urzeit noch in den Samen?',
    kurz: 'Der Urzeit-Code von Ebner und Schürch',
    ebenen: [
      AktenAbschnitt(
        'Ein Farn, den es nicht mehr gibt',
        'In den 1980er Jahren arbeiteten Guido Ebner und Heinz Schürch beim '
            'Chemiekonzern Ciba-Geigy in Basel. Sie legten Farnsporen einige '
            'Tage zwischen zwei Metallplatten, an denen eine hohe Gleichspannung '
            'lag. Strom sollte dabei nicht fließen, es ging nur um das ruhende '
            'elektrische Feld.\n\nDaraus wuchs nach ihrer Aussage ein Farn, wie '
            'man ihn sonst nur aus Versteinerungen kennt. Beim Mais bildeten '
            'sich mehrere Kolben. Forellen aus behandelten Eiern wuchsen '
            'schneller und kräftiger.',
        quellen: [
          AktenQuelle(
              'Beobachter: Mysteriöser Wachstumsschub',
              'https://www.beobachter.ch/umwelt/forschung-innovation/mysterio'
                  'ser-wachstumsschub-11316'),
        ],
      ),
      AktenAbschnitt(
        'Die verschwundene Entdeckung',
        'Im Dezember 1988 zeigten die beiden ihre Pflanzen in der Sendung '
            '„Supertreffer“. Moderator Kurt Felix sprach von einer Sensation. '
            'Vier Jahre später ließ die Firma die Arbeit einstellen. Als Grund '
            'nannte sie, das Thema passe zu keinem ihrer Schwerpunkte.\n\nDer '
            'Basler Autor Luc Bürgin schrieb 2007 ein Buch darüber. Er vermutet, '
            'der Konzern habe um sein Geschäft mit Pflanzenmitteln gefürchtet. '
            'Ein Schriftstück der Firma, das diesen Grund nennt, kennen wir '
            'nicht.',
        quellen: [
          AktenQuelle(
              'Beobachter über das Buch und das Ende der Versuche',
              'https://www.beobachter.ch/umwelt/forschung-innovation/mysterio'
                  'ser-wachstumsschub-11316'),
          AktenQuelle('Video im Archiv: Der Urzeit-Code, 1 Stunde 10 Minuten',
              'https://t.me/ArchivWeltenBibliothek/452'),
        ],
      ),
      AktenAbschnitt(
        'Was in der Patentschrift steht',
        'Ein Teil der Arbeit ist bis heute nachzulesen. Ciba-Geigy meldete '
            'ein Patent für die Fischzucht an, Erfinder sind Ebner und Schürch. '
            'Darin steht, wie Fischeier zwischen zwei Platten liegen, am besten '
            'bei 500 bis 3.000 Volt.\n\nEin Patent ist allerdings kein Nachweis, '
            'dass etwas wirkt. Das Amt prüft vor allem, ob die Erfindung neu '
            'ist. Es wiederholt die Versuche nicht.',
        quellen: [
          AktenQuelle('Patentschrift EP 0351357 bei Google Patents',
              'https://patents.google.com/patent/EP0351357A1/de'),
        ],
      ),
      AktenAbschnitt(
        'Wer hat es nachgemacht?',
        'Der Pflanzenforscher Edgar Wagner von der Universität Freiburg war '
            'mit Schürch befreundet und versuchte es selbst. Er konnte das '
            'Ergebnis nicht wiederholen. Er hielt es trotzdem für möglich, dass '
            'etwas dran ist, und meinte, Zeitpunkt, Dauer und Spannung müssten '
            'genau stimmen. Ebners Sohn Daniel, auch er Biologe, berichtet von '
            'mehr Weizen ohne Dünger und suchte Geld für größere '
            'Versuche.\n\nEine unabhängige Arbeit in einer Fachzeitschrift, die '
            'den Urfarn noch einmal zeigt, haben wir nicht gefunden. Solange sie '
            'fehlt, weiß niemand sicher, was damals in der Schale geschah.',
        quellen: [
          AktenQuelle(
              'Beobachter: Gespräche mit Wagner und Daniel Ebner',
              'https://www.beobachter.ch/umwelt/forschung-innovation/mysterio'
                  'ser-wachstumsschub-11316'),
        ],
      ),
      AktenAbschnitt(
        'Ein Versuch für die Fensterbank',
        'Alte Baupläne schlummern wirklich in Lebewesen. Manchmal kommt ein '
            'Wal mit kleinen Hinterbeinen zur Welt oder ein Pferd mit einer '
            'zusätzlichen Zehe. Die Frage ist also nicht dumm. Sie wartet auf '
            'jemanden, der sauber nachprüft.\n\nWie das geht, kannst du mit '
            'Kresse lernen, ganz ohne Hochspannung. Säe zwei gleiche Schalen, '
            'ändere nur eine einzige Sache, zum Beispiel das Licht, und miss '
            'jeden Tag. Lass am besten jemand anderen messen, der nicht weiß, '
            'welche Schale welche ist. Bastle bitte nicht mit hoher Spannung, '
            'sie kann töten.',
        quellen: [
          AktenQuelle('Wikipedia: Atavismus',
              'https://de.wikipedia.org/wiki/Atavismus'),
        ],
      ),
    ],
    spruenge: [
      FragenSprung(
          2, 'Was geschah mit den Arten, die verschwanden?', 'cuvier', 1),
      FragenSprung(4, 'Folgt das Wachsen einem Bauplan?', 'geometrie', 3),
    ],
  ),
  GrosseFrage(
    id: 'saharasia',
    titel: 'Waren die Menschen einmal friedlich?',
    kurz: 'Die Saharasia-These und die Frage nach der Gewalt',
    ebenen: [
      AktenAbschnitt(
        'Als die Sahara grün war',
        'Bis vor etwa 5.000 bis 6.000 Jahren gab es in der Sahara Gras, '
            'Bäume und Seen. Dann blieb der Regen weg, und das Land wurde zur '
            'Wüste. Viele Menschen zogen an den Nil und in andere Flusstäler. '
            'Dort entstanden bald die ersten Staaten.\n\nUngefähr in dieselbe '
            'Zeit fallen Könige, Heere und Mauern. Gehört das zusammen?',
        quellen: [
          AktenQuelle('Wikipedia, englisch: African humid period',
              'https://en.wikipedia.org/wiki/African_humid_period'),
        ],
      ),
      AktenAbschnitt(
        'Die Idee von James DeMeo',
        'Der Amerikaner James DeMeo sagt ja. Er nannte den Trockengürtel von '
            'der Sahara über Arabien bis nach Zentralasien „Saharasia“. Vor etwa '
            '6.000 Jahren habe dort die Dürre das Zusammenleben zerbrochen. '
            'Kinder seien hart behandelt worden, Männer hätten über Frauen '
            'geherrscht, und diese Lebensweise habe sich durch Eroberung über '
            'die Welt verbreitet. Vorher seien die Menschen liebevoll und '
            'friedlich gewesen.\n\nEr stützte sich auf Karten und auf eine '
            'Sammlung über mehr als tausend Völker. Sein Institut steht in der '
            'Nachfolge des Arztes Wilhelm Reich, der Gewalt auf unterdrückte '
            'Gefühle zurückführte.',
        quellen: [
          AktenQuelle(
              'James DeMeo über sein Buch, englisch',
              'https://web.archive.org/web/20260925014116/'
                  'http://www.orgonelab.org/saharasia.htm'),
          AktenQuelle('Video im Archiv: Saharasia-These, 1 Stunde 21 Minuten',
              'https://t.me/ArchivWeltenBibliothek/840'),
        ],
      ),
      AktenAbschnitt(
        'Was die Gräber erzählen',
        'Knochen sind hier strenge Zeugen. In Jebel Sahaba im Norden des '
            'Sudan liegen Tote, die mehr als 13.000 Jahre alt sind. Bei rund '
            'zwei Dritteln fanden Forscher Spuren von Verletzungen, viele davon '
            'von Pfeilen und Speeren. In Nataruk in Kenia wurden die Überreste '
            'von 27 Menschen gefunden, rund 10.000 Jahre alt, manche mit '
            'schweren Wunden. In Talheim bei Heilbronn wurden um 5100 v. Chr. 34 '
            'Menschen erschlagen, darunter 16 Kinder und Jugendliche.\n\nAll das '
            'geschah lange vor der großen Trockenheit, und Talheim lag weit weg '
            'von jeder Wüste.',
        quellen: [
          AktenQuelle(
              'Crevecoeur und andere, 2021, über Jebel Sahaba, englisch',
              'https://www.nature.com/articles/s41598-021-89386-y'),
          AktenQuelle('Wikipedia, englisch: Nataruk',
              'https://en.wikipedia.org/wiki/Nataruk'),
          AktenQuelle('Wikipedia: Massaker von Talheim',
              'https://de.wikipedia.org/wiki/Massaker_von_Talheim'),
        ],
      ),
      AktenAbschnitt(
        'Was trotzdem übrig bleibt',
        'DeMeo schließt von Völkern der Neuzeit auf Menschen vor 6.000 '
            'Jahren. Das ist unsicher, denn Bräuche ändern sich. Auch gibt es '
            'Wüstenvölker, bei denen Frauen viel zu sagen haben, etwa die '
            'Tuareg. In der Fachwelt hat sich die These nicht '
            'durchgesetzt.\n\nEin Teil der Frage bleibt aber ernst. Trockenheit '
            'und Hunger bringen Menschen gegeneinander auf, das sieht man auch '
            'heute. Und nicht jede alte Siedlung hatte Mauern. Gewalt ist alt, '
            'aber sie war nie überall und nie immer.',
        quellen: [
          AktenQuelle(
              'Wikipedia: Tuareg', 'https://de.wikipedia.org/wiki/Tuareg'),
        ],
      ),
      AktenAbschnitt(
        'Ist der Mensch gut?',
        'Vielleicht ist die Frage falsch gestellt. Auch für das Gute gibt es '
            'sehr alte Spuren: geheilte Brüche, die jemand gepflegt haben muss, '
            'und Muscheln, die über weite Strecken getauscht wurden.\n\nWir '
            'können beides. Was davon stärker wird, hängt auch davon ab, wie wir '
            'leben und wie wir mit Kindern umgehen. Wo hast du zuletzt erlebt, '
            'dass ein Streit gut ausging, und woran lag es?',
      ),
    ],
    spruenge: [
      FragenSprung(
          1, 'Änderte sich die Erde schon öfter so plötzlich?', 'cuvier', 3),
      FragenSprung(3, 'Wer baute lange vorher gemeinsam Tempel?', 'tempel', 1),
    ],
    verweise: [
      Verweis('Völker der Erde', 'werkzeug', 'ursprung/Völker der Erde'),
      Verweis('Zeitleiste der Menschheit', 'werkzeug', 'ursprung/Zeitleiste'),
    ],
  ),
  GrosseFrage(
    id: 'cuvier',
    titel: 'Wie oft ging die Welt schon unter?',
    kurz: 'Cuvier und die großen Katastrophen der Erde',
    titelbild: AktenBild(
      datei: 'ursprung/fragen/cuvier.webp',
      breite: 814,
      hoehe: 1018,
      text: 'Georges Cuvier, der Begründer der Lehre von den ausgestorbenen '
          'Tieren.',
      herkunft:
          'Georges_Cuvier.jpg: Unknown derivative work: Beao, gemeinfrei, '
          'Wikimedia Commons',
      url: 'https://commons.wikimedia.org/wiki/File:Georges_Cuvier.png',
    ),
    ebenen: [
      AktenAbschnitt(
        'Tiere, die es nicht mehr gibt',
        'Um 1800 bezweifelten viele, dass eine Tierart je ganz verschwinden '
            'kann. Der Naturforscher Georges Cuvier in Paris verglich riesige '
            'Knochen mit denen lebender Tiere. Sie passten nicht. Mammut, '
            'Mastodon und Riesenfaultier waren für immer fort.\n\nIn den '
            'Gesteinsschichten bei Paris fand er Lücken und Wechsel. Cuvier '
            'schloss, dass große Umwälzungen das Leben immer wieder ausgelöscht '
            'hatten.',
        quellen: [
          AktenQuelle('Wikipedia: Georges Cuvier',
              'https://de.wikipedia.org/wiki/Georges_Cuvier'),
        ],
      ),
      AktenAbschnitt(
        'Die Flut in vielen Sprachen',
        'Viele lasen Cuvier als Bestätigung der Sintflut. Von einer großen '
            'Flut erzählen auch die Sumerer, die Griechen, die Inder und viele '
            'Völker Amerikas. Bis heute nehmen manche an, eine hochstehende '
            'Kultur sei in einer einzigen Nacht versunken. Andere erwarten die '
            'nächste Umwälzung bald, durch die Sonne oder einen Sprung der '
            'Erdachse.\n\nIn den 1950er Jahren schrieb Immanuel Velikovsky, eine '
            'Beinahe-Begegnung mit einem anderen Himmelskörper habe die Plagen '
            'Ägyptens ausgelöst. Seine Bücher wurden viel gelesen, die Fachleute '
            'lehnten sie ab.',
        quellen: [
          AktenQuelle('Wikipedia, englisch: Catastrophism',
              'https://en.wikipedia.org/wiki/Catastrophism'),
          AktenQuelle('Video im Archiv: Kataklysmus, 1 Stunde 16 Minuten',
              'https://t.me/ArchivWeltenBibliothek/440'),
        ],
      ),
      AktenAbschnitt(
        'Fünfmal fast am Ende',
        'Die Forschung des 20. Jahrhunderts gab Cuvier zum Teil recht. '
            'Fünfmal starb in kurzer Zeit ein großer Teil aller Arten aus. Vor '
            'rund 252 Millionen Jahren war es am schlimmsten, vermutlich durch '
            'gewaltige Vulkane in Sibirien. Vor 66 Millionen Jahren schlug bei '
            'der Halbinsel Yucatán ein Brocken aus dem All ein. Drei Viertel '
            'aller Arten verschwanden, auch die großen Dinosaurier.\n\n1980 fand '
            'die Gruppe um Luis und Walter Alvarez die Spur: eine dünne Schicht '
            'mit Iridium, einem Metall, das auf der Erde selten und in '
            'Meteoriten häufig ist.',
        quellen: [
          AktenQuelle(
              'Wikipedia, englisch: Cretaceous–Paleogene extinction event',
              'https://en.wikipedia.org/wiki/Cretaceous%E2%80%93Paleogene_ext'
                  'inction_event'),
          AktenQuelle('Wikipedia: Massenaussterben',
              'https://de.wikipedia.org/wiki/Massenaussterben'),
        ],
        bilder: [
          AktenBild(
            datei: 'ursprung/zeit/chicxulub.webp',
            breite: 715,
            hoehe: 799,
            text: 'Karte der Halbinsel Yucatán nach Radardaten der NASA. Die '
                'gestrichelte Linie folgt dem Rand des Kraters von Chicxulub.',
            herkunft:
                'NASA/JPL-Caltech, modified b, gemeinfrei, Wikimedia Commons',
            url: 'https://commons.wikimedia.org/wiki/File:Yucatan_chix_crater.'
                'jpg',
          ),
        ],
      ),
      AktenAbschnitt(
        'Fluten, die es wirklich gab',
        'Eine Flut über die ganze Erde hat es nach allem, was in den '
            'Schichten steht, nicht gegeben. Riesige Fluten schon. Im Nordwesten '
            'der USA brachen in der Eiszeit immer wieder gewaltige Wassermassen '
            'los und rissen Schluchten in den Fels. Der Geologe Harlen Bretz '
            'beschrieb diese Landschaft in den 1920er Jahren. Seine Flut glaubte '
            'ihm lange kaum jemand.\n\nIn der Nordsee versank nach und nach das '
            'Doggerland, auf dem Menschen jagten. Vor etwa 8.200 Jahren '
            'überrollten mehrere Tsunamis, was davon noch übrig war. Solche '
            'Erinnerungen können in Sagen weiterleben.',
        quellen: [
          AktenQuelle('Wikipedia, englisch: Channeled Scablands',
              'https://en.wikipedia.org/wiki/Channeled_Scablands'),
          AktenQuelle('Wikipedia: Doggerland',
              'https://de.wikipedia.org/wiki/Doggerland'),
        ],
        bilder: [
          AktenBild(
            datei: 'ursprung/zeit/doggerland.webp',
            breite: 1142,
            hoehe: 1216,
            text: 'So schrumpfte das Doggerland in der heutigen Nordsee. Karte '
                'der Forschungsgruppe von James Walker.',
            herkunft: 'James Walker, Vincent Gaffney,Simon Fitch,Merle Muru, '
                'Andrew, CC BY 4.0, Wikimedia Commons',
            url: 'https://commons.wikimedia.org/wiki/File:Doggerland.png',
          ),
        ],
      ),
      AktenAbschnitt(
        'Danach kam immer etwas Neues',
        'Ohne den Einschlag vor 66 Millionen Jahren gäbe es uns vermutlich '
            'nicht. Erst danach hatten die Säugetiere Platz, groß und vielfältig '
            'zu werden. Katastrophen sind in der Erdgeschichte beides, Ende und '
            'Anfang.\n\nAngst hilft dabei wenig, Vorbereitung schon. Ein Vorrat '
            'an Wasser und Essen für einige Tage, eine Taschenlampe und ein '
            'Radio reichen für die meisten Notlagen, die dir wirklich begegnen '
            'können. Welcher Umbruch in deinem Leben hat Platz für etwas Neues '
            'gemacht?',
        quellen: [
          AktenQuelle(
              'Bundesamt für Bevölkerungsschutz: Vorsorge',
              'https://www.bbk.bund.de/DE/Warnung-Vorsorge/Vorsorge/vorsorge_'
                  'node.html'),
        ],
      ),
    ],
    spruenge: [
      FragenSprung(2, 'Gab es vor der Flut schon Tempel?', 'tempel', 2),
      FragenSprung(3, 'Wie veränderte die Dürre die Menschen?', 'saharasia', 1),
    ],
    verweise: [
      Verweis('Die Flut auf der Tontafel', 'urzeit', 'sintflut'),
      Verweis('Akte: Atlantis', 'akte',
          'versunkene_welten/versunkene_welten_atlantis'),
      Verweis('Naturphänomene jetzt', 'werkzeug', 'ursprung/Naturphänomene'),
    ],
  ),
];

/// Questions the app answers on another page.
const fragenAnderswo = <Verweis>[
  Verweis('Leben wir in einer Simulation?', 'akte',
      'bewusstsein/bewusstsein_simulation'),
  Verweis('Was ist Zeit?', 'erklaert', 'wissenschaft/zeit'),
  Verweis('Was erleben Menschen an der Schwelle des Todes?', 'unseen',
      'Was Menschen immer wieder erzählen|Nahtod'),
  Verweis(
      'Hat die Welt ein Gedächtnis? Die Akasha-Chronik', 'artikel', 'ene_045'),
  Verweis('Was steht im Gateway-Bericht der Armee?', 'akte',
      'bewusstsein/bewusstsein_tonband'),
  Verweis('Kann man sehen, was weit weg ist?', 'werkzeug',
      'ursprung/Fernwahrnehmung'),
  Verweis('Wie sehen die Völker der Erde die Welt?', 'werkzeug',
      'ursprung/Völker der Erde'),
  Verweis('Was können Quanten wirklich?', 'erklaert', 'physik/verschraenkung'),
];
