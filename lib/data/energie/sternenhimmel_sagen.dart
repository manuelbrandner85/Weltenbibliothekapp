// What was told about the constellations and the bright stars.
//
// Source of the tales: Hyginus, "Astronomica", book 2, in the public domain
// translation by Mary Grant, read at https://topostext.org/work/207 .
// Hyginus collected what older Greek writers said; where he names one, the
// text names him too. German wording is our own.

const sternenhimmelQuelleName =
    'Hyginus, Astronomica, Buch 2 (übersetzt von Mary Grant)';
const sternenhimmelQuelleUrl = 'https://topostext.org/work/207';

class SternSage {
  const SternSage(this.text, {this.quelle, this.url});

  final String text;

  /// Other source than Hyginus.
  final String? quelle;
  final String? url;
}

/// Tale of each figure, key as in the star catalogue.
const sternenhimmelSagen = <String, SternSage>{
  'And': SternSage(
      'Andromeda ist die Tochter von Kepheus und Kassiopeia. Sie wurde an der '
      'Küste einem Seeungeheuer ausgesetzt, und Perseus befreite sie. Danach '
      'ging sie mit ihm fort, obwohl Vater und Mutter sie halten wollten. '
      'Athene setzte sie an den Himmel.'),
  'Aqr': SternSage(
      'Viele sahen hier Ganymed, den schönen Jungen, den Zeus als Mundschenk '
      'zu den Göttern holte. Darum gießt er Wasser aus einem Krug. '
      'Hegesianax meinte dagegen, es sei Deukalion, zu dessen Zeit die große '
      'Flut kam.'),
  'Aql': SternSage(
      'Das ist der Adler, der Ganymed zum Göttervater Zeus trug. Zeus wählte '
      'ihn unter allen Vögeln aus, weil er als einziger der aufgehenden Sonne '
      'geradewegs entgegenfliegt, so erzählte man.'),
  'Ari': SternSage(
      'Der Widder mit dem goldenen Fell trug die Geschwister Phrixos und '
      'Helle übers Meer. Helle stürzte ab, nach ihr heißt der Hellespont. '
      'Phrixos kam heil an und hängte das Fell in einen Tempel.'),
  'Aur': SternSage(
      'Eratosthenes nennt ihn Erichthonios. Er soll als erster Mensch vier '
      'Pferde vor einen Wagen gespannt haben. Zeus staunte darüber, denn das '
      'hatte vorher nur der Sonnengott getan.'),
  'Boo': SternSage(
      'Der Bärenhüter soll Arkas sein, der Sohn von Zeus und Kallisto. Seine '
      'Mutter steht als Große Bärin neben ihm. Andere sahen in ihm Ikarios, '
      'dem Dionysos den Weinstock schenkte.'),
  'Cnc': SternSage(
      'Als Herakles gegen die Hydra kämpfte, kam ein Krebs aus dem Sumpf und '
      'zwickte ihn in den Fuß. Herakles zertrat ihn. Hera dankte dem kleinen '
      'Tier und gab ihm einen Platz unter den zwölf Zeichen.'),
  'CMa': SternSage(
      'Ein Hund, so schnell, dass ihm kein Tier entkam. Zeus gab ihn Europa '
      'als Wächter, später bekam ihn die Jägerin Prokris. Andere sagen, er '
      'sei der Hund des Orion.'),
  'Cap': SternSage(
      'Das Zeichen gleicht Aigipan, der mit Zeus zusammen aufgezogen wurde. '
      'Im Kampf gegen die Titanen jagte er den Feinden die Angst ein, die '
      'seither Panik heißt. So erzählt es Eratosthenes.'),
  'Cas': SternSage(
      'Kassiopeia prahlte, sie sei schöner als die Meernymphen. Zur Strafe '
      'sitzt sie auf einem Stuhl am Himmel, und wenn der Himmel sich dreht, '
      'liegt sie auf dem Rücken.'),
  'Cen': SternSage(
      'Hier steht Chiron, gerechter als alle anderen Kentauren und auch als '
      'die Menschen. Er zog Asklepios und Achilles groß. Für seine Güte kam '
      'er unter die Sterne.'),
  'Cep': SternSage(
      'Kepheus war König der Äthiopier und Vater der Andromeda. Er steht hier, '
      'damit die ganze Familie am Himmel beisammen ist.'),
  'Cet': SternSage(
      'Das Seeungeheuer, das Poseidon schickte, um Andromeda zu holen. '
      'Perseus tötete es. Wegen seiner Größe kam es an den Himmel.'),
  'CrB': SternSage(
      'Die Krone der Ariadne. Sie bekam sie zur Hochzeit mit Dionysos. Aus '
      'Gold und Edelsteinen soll sie so geleuchtet haben, dass Theseus damit '
      'aus dem dunklen Labyrinth fand.'),
  'Cru': SternSage(
      'Dieses Bild ist jung. Im Altertum gehörten die Sterne zum Zentaur. '
      'Seefahrern half das Kreuz, den Süden zu finden. Von Mitteleuropa aus '
      'geht es nie auf.',
      quelle: 'Wikipedia, Kreuz des Südens',
      url: 'https://de.wikipedia.org/wiki/Kreuz_des_S%C3%BCdens'),
  'Cyg': SternSage(
      'Zeus verwandelte sich in einen Schwan und floh vor einem Adler, der in '
      'Wahrheit Aphrodite war. So suchte er Schutz im Schoß der Nemesis. Zur '
      'Erinnerung an die List fliegt der Schwan am Himmel.'),
  'Dra': SternSage(
      'Der Drache bewachte die goldenen Äpfel der Hesperiden, bis Herakles '
      'kam. Andere erzählen, die Giganten hätten ihn nach Athene geworfen. '
      'Sie fing ihn und schleuderte ihn an den Himmelspol, wo er bis heute '
      'verdreht liegt.'),
  'Eri': SternSage(
      'Ein langer Fluss aus Sternen. Manche nannten ihn den Nil, weil unter '
      'ihm der helle Canopus steht. Viele andere hielten ihn für den '
      'Weltstrom Okeanos.'),
  'Gem': SternSage(
      'Kastor und Pollux. Kein Brüderpaar soll sich so geliebt haben: Sie '
      'stritten nie um den Vorrang und taten nichts ohne den anderen. '
      'Poseidon gab ihnen die Macht, Schiffbrüchigen zu helfen.'),
  'Her': SternSage(
      'Die Alten nannten ihn nur den Knienden. Eratosthenes sagt, es sei '
      'Herakles, das Löwenfell in der linken Hand, die Keule in der rechten. '
      'Er kämpft mit dem Drachen, der die goldenen Äpfel bewacht.'),
  'Hya': SternSage(
      'Apollon schickte den Raben nach Wasser. Der wartete lieber, bis die '
      'Feigen reif waren, und kam zu spät. Darum sitzt er nun durstig auf der '
      'Schlange, und sie hält ihn vom Becher fern.'),
  'Leo':
      SternSage('Er steht am Himmel, weil er als König der Tiere gilt. Einige '
          'schreiben, es sei der Löwe, den Herakles bei seiner ersten Aufgabe '
          'ohne Waffen besiegte.'),
  'Lep': SternSage(
      'Der Hase läuft vor dem Hund des Orion davon. Auf der Insel Leros '
      'erzählte man dazu: Ein junger Mann brachte eine trächtige Häsin mit, '
      'bald fraßen die vielen Hasen das ganze Korn. Das Bild mahnt, dass '
      'aus Freude auch Not werden kann.'),
  'Lib': SternSage(
      'Für die Griechen waren diese Sterne die Scheren des Skorpions. Erst '
      'die Römer machten daraus eine eigene Waage, schreibt Hyginus.'),
  'Lup': SternSage(
      'Bei den Alten war das kein Wolf, sondern ein Opfertier. Der Zentaur '
      'trägt es zum Altar, der daneben am Himmel steht.',
      quelle: 'Wikipedia, Wolf (Sternbild)',
      url: 'https://de.wikipedia.org/wiki/Wolf_(Sternbild)'),
  'Lyr': SternSage(
      'Hermes baute die Leier aus einem Schildkrötenpanzer. Orpheus spielte '
      'sie so schön, dass sogar wilde Tiere zuhörten. Mit ihr stieg er in die '
      'Unterwelt, um seine Frau Eurydike zu suchen.'),
  'Oph': SternSage(
      'Viele hielten ihn für Asklepios, den Arzt. Er heilte so gut, dass er '
      'sogar Tote zurückholte. Dafür traf ihn der Blitz des Zeus. Weil sein '
      'Können so groß war und Apollon sein Vater, kam er unter die Sterne.'),
  'Ori': SternSage(
      'Der Jäger Orion prahlte, er könne jedes Tier der Erde töten. Da '
      'schickte die Erde den Skorpion, und der besiegte ihn. Am Himmel gehen '
      'die beiden sich aus dem Weg: Steigt der eine auf, sinkt der andere.'),
  'Peg': SternSage(
      'Das Pferd Pegasus, Kind des Poseidon und der Medusa. Auf dem Berg '
      'Helikon schlug es mit dem Huf an den Fels, und eine Quelle sprang '
      'hervor: Hippokrene, die Pferdequelle.'),
  'Per': SternSage(
      'Perseus zog gegen die Gorgonen aus. Hermes gab ihm Flügelschuhe und '
      'einen Helm, der ihn unsichtbar machte. Auf dem Heimweg rettete er '
      'Andromeda.'),
  'Psc': SternSage(
      'Aphrodite und ihr Sohn Eros saßen am Euphrat, als das Ungeheuer Typhon '
      'auftauchte. Sie sprangen ins Wasser, wurden zu Fischen und entkamen. '
      'So erzählte es Diognetos von Erythrai.'),
  'Sgr': SternSage(
      'Einige sehen hier Krotos, der am Helikon bei den Musen lebte. Er war '
      'schnell im Wald und klug in den Künsten. Die Musen baten Zeus, ihn '
      'unter die Sterne zu setzen.'),
  'Sco': SternSage(
      'Die Erde schickte diesen Skorpion gegen den prahlenden Orion. Zeus '
      'bewunderte den Mut der beiden und setzte sie an den Himmel, damit '
      'Menschen sich nicht zu sicher fühlen.'),
  'Tau': SternSage(
      'Der Stier trug Europa heil nach Kreta, so sagt es Euripides. Um sein '
      'Gesicht stehen die Hyaden, dahinter die Plejaden, beide Töchter des '
      'Atlas.'),
  'UMa': SternSage(
      'Hesiod nennt sie Kallisto. Sie jagte mit Artemis und verschwieg ihr, '
      'dass sie von Zeus ein Kind erwartete. Beim Baden kam es heraus, und '
      'die Göttin verwandelte sie in eine Bärin.'),
  'UMi': SternSage(
      'Aglaosthenes schreibt, das sei Kynosura, eine der Nymphen vom Berg '
      'Ida, die den kleinen Zeus aufzogen. Am Schwanz der Bärin steht der '
      'Polarstern.'),
  'Vir': SternSage(
      'Aratos erzählt: Im Goldenen Zeitalter lebte sie unter den Menschen und '
      'hieß Gerechtigkeit. Als die Menschen gieriger wurden, kam sie immer '
      'seltener und ging schließlich zu den Sternen.'),
  'Vel': SternSage(
      'Das Segel gehörte früher zum Schiff Argo, mit dem die Argonauten '
      'fuhren. Viele hielten es für das erste Schiff auf dem Meer.'),
};

/// The Milky Way in the same source.
const sternenhimmelMilchstrasse =
    'Eratosthenes erzählt: Hera stillte, ohne es zu wissen, das fremde Kind '
    'Hermes. Als sie es merkte, stieß sie es weg, und die Milch floss über '
    'den Himmel. Andere erzählen dasselbe vom kleinen Herakles.';

/// Name of the brightest stars in the original and where it comes from is
/// told on the page "Namen am Himmel"; here only what helps to find them.
const sternenhimmelSterne = <int, String>{
  424: 'Er steht fast genau über dem Nordpol. Der ganze Himmel dreht sich '
      'um ihn, und unter ihm liegt immer Norden.',
  5291: 'Er war Polarstern, als in Ägypten die Pyramiden gebaut wurden.',
  5563: 'Er gehört zum Kleinen Bären und kreist nah um den Polarstern.',
  5054: 'Der mittlere Stern in der Deichsel des Großen Wagens. Wer gut '
      'sieht, erkennt daneben einen zweiten, schwachen Stern.',
  7001: 'Der hellste Stern im Sommerdreieck, bläulich weiß, in der Leier.',
  7924: 'Der Schwanz des Schwans und eine Ecke des Sommerdreiecks.',
  7557: 'Der helle Stern im Adler und die südliche Ecke des '
      'Sommerdreiecks.',
  2491: 'Der hellste Fixstern am ganzen Himmel. Er steht im Großen Hund. '
      'Verlängere den Gürtel des Orion nach links unten, dann findest du '
      'ihn.',
  2061: 'Die rötliche Schulter des Orion, ein Riesenstern.',
  1713: 'Der bläuliche Fuß des Orion, schräg gegenüber von Beteigeuze.',
  1457: 'Das orange Auge des Stiers.',
  5340: 'Folge dem Bogen der Deichsel des Großen Wagens, dann triffst du '
      'auf diesen hellen, orangen Stern.',
  5056: 'Der helle Stern in der Jungfrau. Du findest ihn, wenn du den '
      'Bogen der Deichsel über Arktur hinaus verlängerst.',
  6134: 'Das rötliche Herz des Skorpions.',
  3982: 'Das Herz des Löwen, dicht an der Bahn der Sonne.',
  1708: 'Der helle, gelbliche Stern im Fuhrmann. Im Winter steht er fast '
      'über dir.',
  2326: 'Nach Sirius der zweithellste Fixstern. Von Deutschland aus geht '
      'er nicht auf.',
  2990: 'Der hellere Kopf der Zwillinge.',
  2943: 'Der helle Stern im Kleinen Hund. Mit Sirius und Beteigeuze bildet '
      'er das Winterdreieck.',
  472: 'Das südliche Ende des Himmelsflusses Eridanus. Von Deutschland '
      'aus geht er nicht auf.',
  8728: 'Der helle Stern im Südlichen Fisch, im Herbst tief im Süden.',
  1165: 'Ein kleines Häufchen Sterne im Stier, auch Siebengestirn genannt. '
      'Hyginus schreibt, sie seien Töchter des Atlas: Sieben sollen es '
      'sein, doch nur sechs könne man sehen.',
};
