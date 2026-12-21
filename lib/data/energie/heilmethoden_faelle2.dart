// Cases six to nine: Reich, Hoxsey, Prioré, Hamer.
// All quotes are taken from the linked papers.

import '../akten/akten_modell.dart';
import 'heilmethoden_bilder.dart';
import 'heilmethoden_modell.dart';

const _reichUrteil = 'https://static.case.law/f2d/239/html/0134-01.html';
const _reichWiki = 'https://en.wikipedia.org/wiki/Wilhelm_Reich';
const _hoxUrteil = 'https://static.case.law/f2d/198/html/0273-01.html';
const _hoxUrteil2 = 'https://static.case.law/f2d/207/html/0567-01.html';
const _hoxWiki = 'https://en.wikipedia.org/wiki/Hoxsey_Therapy';
const _prioFrage =
    'https://questions.assemblee-nationale.fr/dyn/10/questions/QANR5L10QE5686.pdf';
const _prioWiki = 'https://en.wikipedia.org/wiki/Antoine_Prior%C3%A9';
const _hamerWiki = 'https://de.wikipedia.org/wiki/Ryke_Geerd_Hamer';

const heilReich = HeilFall(
  id: 'reich',
  name: 'Wilhelm Reich',
  titel: 'Der Kasten und das Feuer',
  wann: '1938 bis 1957',
  kurz: 'Ein Schüler Freuds glaubte, die Lebensenergie gefunden zu haben. '
      'Seine Bücher wurden verbrannt, er starb im Gefängnis.',
  bild: heilBildReich,
  behauptung:
      'Reich nannte die Energie Orgon. Sie sei überall, im Himmel, im Blut '
      'und in der Lust. In einem Kasten aus Schichten von Holz und Metall '
      'sollte sie sich sammeln und Kranken helfen, auch bei Krebs.',
  heute: 'Das Wilhelm-Reich-Museum in Maine bewahrt sein Haus und seine Sicht. '
      'In Princeton gibt es seit 1968 ein amerikanisches Kolleg für '
      'Orgonomie. Einfache Orgonkästen und Orgonite werden im Netz '
      'verkauft.',
  ablauf: [
    AktenStation('24. März 1897', 'Geboren in Dobzau, heute Ukraine.'),
    AktenStation('1922', 'Er arbeitet in Freuds Ambulatorium in Wien.'),
    AktenStation('1939', 'Er geht nach New York.'),
    AktenStation(
        '7. Februar 1941',
        'Einstein prüft den Kasten und erklärt die Wärme mit der Luft im '
            'Raum.'),
    AktenStation('12. Dezember 1941',
        'Das FBI nimmt ihn fest. Am 5. Januar kommt er wieder frei.'),
    AktenStation(
        '1947',
        'Nach zwei kritischen Artikeln beginnt die Behörde FDA zu '
            'ermitteln.'),
    AktenStation(
        '19. März 1954', 'Ein Gericht in Maine verbietet Versand und Werbung.'),
    AktenStation(
        '7. Mai 1956',
        'Weil weiter Teile verschickt wurden, verurteilt ihn eine Jury. '
            'Strafe: zwei Jahre Haft.'),
    AktenStation('5. Juni 1956',
        'Auf seinem Gelände werden Kästen mit Äxten zerschlagen.'),
    AktenStation(
        '23. August 1956',
        'Sechs Tonnen Bücher und Schriften brennen in einer Müllverbrennung '
            'in New York.'),
    AktenStation('3. November 1957',
        'Reich stirbt im Gefängnis Lewisburg an Herzversagen.'),
  ],
  dokumente: [
    HeilDokument(
      titel: 'Das Urteil des Berufungsgerichts, 1956',
      text: 'Der Text zeigt, worüber die Richter entschieden: über den '
          'Verstoß gegen das Verbot. Ob es Orgon gibt, prüften sie nicht.',
      zitat: 'None of these contentions have any merit.',
      deutsch: 'Keiner dieser Einwände ist begründet.',
      url: _reichUrteil,
    ),
    HeilDokument(
      titel: 'Einstein an Reich, 7. Februar 1941',
      text: 'Zehn Tage lang maß Einstein in seinem Keller. Reich antwortete '
          'mit einem Brief von 25 Seiten.',
      zitat: 'Through these experiments I regard the matter as completely '
          'solved.',
      deutsch: 'Durch diese Versuche halte ich die Sache für vollständig '
          'geklärt.',
      url: _reichWiki,
    ),
    HeilDokument(
      titel: 'Das Wilhelm-Reich-Museum',
      text: 'Hier erzählen seine Freunde den Fall und zeigen Briefe und '
          'Gerichtspapiere.',
      url: 'https://wilhelmreichmuseum.org/',
      bild: AktenBild(
        datei: 'akten/tesla_7.webp',
        breite: 1280,
        hoehe: 960,
        text: 'Ein Orgonkasten mit geöffneter Tür.',
        herkunft: 'Gulpen, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Orgone_Energy_Accumulator_(wide-angle,_open).JPG',
      ),
    ),
  ],
  andere:
      'Hier wurde ein Forscher vernichtet, weil er an das Tabu von Lust und '
      'Leben rührte. Bücher verbrennt nur, wer Angst vor ihnen hat. Es traf '
      'auch Werke, die lange vor dem Orgon geschrieben waren. Das Museum '
      'sagt, unter den Benutzern habe die Behörde keine Klagen gefunden.',
  offiziell: 'Reich ging nicht vor Gericht, als er sich gegen das Verbot hätte '
      'wehren können. Er schrieb dem Richter, ein Gericht sei für die '
      'Naturforschung nicht zuständig. Verurteilt wurde er, weil das Verbot '
      'gebrochen wurde. Ein anerkannter Nachweis für die Heilkraft der '
      'Kästen fehlt bis heute.',
  offen: [
    'Durfte ein Gericht Bücher verbrennen lassen, die kaum vom Kasten '
        'handelten? Viele nennen das eine der schlimmsten Zensuren der '
        'US-Geschichte.',
    'Hätte man Reich mit einem fairen Versuch widerlegen oder bestätigen '
        'können, statt mit Feuer?',
    'Wie krank war Reich in den letzten Jahren? Die Ärzte im Gefängnis '
        'waren sich nicht einig.',
  ],
  geld: 'Die Behörde zählte 250 Kästen, viele waren vermietet. Reichs Stiftung '
      'musste 10.000 Dollar Strafe zahlen. Den Aufwand der Behörde über '
      'zehn Jahre bezahlten die Steuerzahler.',
  befunde: [
    HeilBefund(
        HeilAntwort.nein,
        'Einstein prüfte nur die Wärme und fand eine andere Erklärung. Eine '
        'anerkannte Wiederholung an Kranken fehlt.'),
    HeilBefund(
        HeilAntwort.nein,
        'Reich berichtete über einzelne Kranke. Eine unabhängige Prüfung '
        'der Akten ist nicht bekannt.'),
    HeilBefund(
        HeilAntwort.ja,
        'Kästen wurden vermietet und verkauft. Reich sah das als Geld für '
        'die Forschung.'),
    HeilBefund(
        HeilAntwort.ja,
        'Und wie: Verbot, Haft, zerstörte Kästen, sechs Tonnen verbrannte '
        'Schriften.'),
    HeilBefund(
        HeilAntwort.unklar,
        'Wir haben keine belegten Todesfälle gefunden. Gefährlich wird es, '
        'wenn jemand deshalb auf Hilfe verzichtet.'),
  ],
  heisst: 'Zwei Dinge können zugleich wahr sein: Der Kasten heilt nicht '
      'nachweisbar, und das Feuer war ein Unrecht.',
  tun: 'Nimm ein Buch zur Hand, das jemand anderem nicht gefällt, und lies '
      'zehn Seiten darin.',
  frage: 'Wo hat dir jemand das Denken verbieten wollen?',
  wege: [
    HeilWeg('Die Akte: Wilhelm Reich', 'akte:tesla_reich'),
  ],
  quellen: [
    AktenQuelle(
        'Berufungsgericht, Reich gegen USA, 239 F.2d 134', _reichUrteil),
    AktenQuelle('Wikipedia, Wilhelm Reich (englisch)', _reichWiki),
    AktenQuelle('Wilhelm-Reich-Museum', 'https://wilhelmreichmuseum.org/'),
  ],
);

const heilHoxsey = HeilFall(
  id: 'hoxsey',
  name: 'Harry Hoxsey',
  titel: 'Das Pferd auf der Wiese',
  wann: '1924 bis heute',
  kurz: 'Ein früherer Bergmann verkaufte ein Kräutermittel gegen Krebs, '
      'führte eine der größten Kliniken der Welt und siegte sogar gegen '
      'eine Ärztezeitung.',
  warnung: 'Ein Nutzen gegen Krebs wurde nie belegt. Wer deshalb auf eine '
      'Behandlung verzichtet, verliert Zeit, die nicht wiederkommt.',
  behauptung:
      'Sein Urgroßvater habe ein Pferd mit einer Geschwulst beobachtet. Es '
      'fraß bestimmte Pflanzen auf der Wiese und wurde gesund. Aus diesen '
      'Kräutern sei das Mittel der Familie entstanden.',
  heute:
      'Die Klinik in Tijuana, 1963 von seiner Krankenschwester Mildred Nelson '
      'gegründet, warb noch lange nach ihr mit dem Mittel. Ein Dokumentarfilm '
      'von 1987 machte die Geschichte wieder bekannt.',
  ablauf: [
    AktenStation(
        '1920er Jahre',
        'Erste Klinik in Taylorville, Illinois. Ärger wegen Behandlung ohne '
            'Zulassung.'),
    AktenStation('1930', 'Er arbeitet mit dem Radiomann Norman Baker in Iowa.'),
    AktenStation('1936', 'Er eröffnet die Klinik in Dallas.'),
    AktenStation(
        '1949',
        'Er verklagt die Zeitschrift des Ärzteverbands und gewinnt. '
            'Zugesprochen werden ihm zwei Dollar.'),
    AktenStation(
        '1950',
        'Er reicht 77 Fälle beim Krebsinstitut ein. Nur 6 enthalten eine '
            'Gewebeprobe.'),
    AktenStation('31. Juli 1952',
        'Das Berufungsgericht hebt ein Urteil zu seinen Gunsten auf.'),
    AktenStation(
        '21. September 1960', 'Die FDA verbietet den Verkauf in den USA.'),
    AktenStation(
        '1967',
        'Hoxsey bekommt selbst Krebs. Sein Mittel hilft ihm nicht, er lässt '
            'sich operieren.'),
    AktenStation('1974', 'Er stirbt.'),
  ],
  dokumente: [
    HeilDokument(
      titel: 'Der erste Richter gab ihm recht',
      text: 'So gibt das Berufungsgericht den Satz des Richters aus Dallas '
          'wieder. Hoxseys Anhänger zitieren ihn bis heute.',
      zitat: 'cures some, and some it does not cure, and some it relieves '
          'somewhat',
      deutsch: 'heilt manche, und manche heilt es nicht, und manchen '
          'verschafft es etwas Linderung',
      url: _hoxUrteil,
    ),
    HeilDokument(
      titel: 'Und die nächste Instanz hob es auf',
      text: 'Die Richter lasen die Krankengeschichten noch einmal und '
          'schrieben, warum sie dem ersten Urteil nicht folgen.',
      zitat: 'left with the definite and firm conviction that a mistake has '
          'been committed',
      deutsch: 'haben die klare und feste Überzeugung, dass ein Fehler '
          'begangen wurde',
      url: _hoxUrteil,
    ),
    HeilDokument(
      titel: 'Der Streit geht weiter, 1953',
      text: 'Ein Jahr später musste das Gericht noch einmal eingreifen, weil '
          'das Verbot nicht so erlassen wurde, wie es angeordnet war.',
      url: _hoxUrteil2,
    ),
  ],
  andere:
      'Ein einfacher Mann half Tausenden mit Pflanzen und wurde dafür immer '
      'wieder vor Gericht gezerrt. Ein Richter und eine Jury sahen Geheilte. '
      'Der Ärzteverband bekämpfte ihn, und am Ende musste die Klinik ins '
      'Ausland.',
  offiziell:
      'Eine Prüfung von 400 Kranken fand keine Heilung, die sich belegen '
      'ließ. 1956 schickte die FDA einen gesunden Mann als Patienten. Ihm '
      'sagte die Klinik, er habe Krebs und es werde lange dauern, ihn zu '
      'heilen.',
  offen: [
    'Warum forderte das Krebsinstitut die fehlenden Unterlagen nicht selbst '
        'an? Hoxsey verlangte genau das.',
    'Einzelne Pflanzen darin sind als Wirkstoffe spannend. Wer hat sie '
        'sauber einzeln geprüft?',
  ],
  geld: 'In den 1950er Jahren nahm Hoxsey in einem Jahr bis zu 1,5 Millionen '
      'Dollar von 8.000 Kranken ein. Er sagte, der Ärzteverband kämpfe um '
      'sein eigenes Geschäft.',
  befunde: [
    HeilBefund(HeilAntwort.nein, 'Keine Prüfung fand belegte Heilungen.'),
    HeilBefund(
        HeilAntwort.nein,
        'Er reichte 77 Fälle ein, doch fast überall fehlte die '
        'Gewebeprobe.'),
    HeilBefund(HeilAntwort.ja, 'Bis zu 1,5 Millionen Dollar in einem Jahr.'),
    HeilBefund(
        HeilAntwort.ja, 'Klagen, öffentliche Warnungen und 1960 das Verbot.'),
    HeilBefund(
        HeilAntwort.unklar,
        'Eine Zahl haben wir nicht gefunden. Der Direktor des '
        'Krebsinstituts warnte 1953 vor verlorener Zeit bis zur '
        'wirksamen Behandlung.'),
  ],
  heisst: 'Ein Sieg vor Gericht ist noch kein Beweis für eine Heilung. Und '
      'eine Niederlage macht einen Menschen nicht zum Lügner.',
  tun: 'Lies die beiden Sätze der Richter nacheinander. Welcher überzeugt '
      'dich mehr, und warum?',
  frage: 'Welche Geschichte deiner Familie glaubst du, ohne sie je geprüft '
      'zu haben?',
  quellen: [
    AktenQuelle('USA gegen Hoxsey Cancer Clinic, 198 F.2d 273', _hoxUrteil),
    AktenQuelle('Berufungsgericht 1953, 207 F.2d 567', _hoxUrteil2),
    AktenQuelle('Wikipedia, Hoxsey Therapy (englisch)', _hoxWiki),
  ],
);

const heilPriore = HeilFall(
  id: 'priore',
  name: 'Antoine Prioré',
  titel: 'Die Maschine von Bordeaux',
  wann: '1950 bis 1983',
  kurz: 'Ein Radartechniker baute riesige Strahlenmaschinen. Angesehene '
      'Forscher sahen kranke Tiere gesund werden. Der Staat zahlte, dann '
      'endete alles.',
  bild: AktenBild(
    datei: 'energie/heilmethoden/patent_priore.webp',
    breite: 720,
    hoehe: 1058,
    text: 'Erstes von fünf Blättern aus Priorés US-Patent, erteilt am 25. '
        'Oktober 1966. Ein freies Foto von ihm haben wir nicht gefunden.',
    herkunft: 'Patentschrift, gemeinfrei, über Google Patents',
    url: 'https://patents.google.com/patent/US3280816A/en',
  ),
  behauptung:
      'Eine Mischung aus Magnetfeldern und Mikrowellen stärke die Abwehr so, '
      'dass Geschwülste und Infektionen verschwinden. Den genauen Aufbau '
      'verriet er nicht, aus Angst vor Diebstahl.',
  heute: 'Für viele ist er der stärkste Fall überhaupt, weil Professoren und '
      'sogar der Nobelpreisträger André Lwoff ihn ernst nahmen. Das Buch von '
      'Jean-Michel Graille und Texte von Christopher Bird erzählen seine '
      'Geschichte weiter.',
  ablauf: [
    AktenStation('10. April 1912', 'Geboren in Triest.'),
    AktenStation(
        '1944',
        'Der Polizist und Widerstandskämpfer Louis Durand rettet ihn in '
            'Bordeaux aus deutscher Haft.'),
    AktenStation(
        '1950 bis 1975', 'Er baut in Bordeaux immer größere Maschinen.'),
    AktenStation(
        '1965',
        'Die „Affäre Prioré“ beginnt: Mäuse aus einem englischen Institut '
            'sind geheilt, doch dort zweifelt man, ob es dieselben Mäuse '
            'sind.'),
    AktenStation('25. Oktober 1966', 'Er bekommt ein US-Patent.'),
    AktenStation('16. August 1978',
        'Ein Bericht für die US-Marine wertet seine Patente aus.'),
    AktenStation('1980', 'Die Arbeiten enden.'),
    AktenStation('9. Mai 1983', 'Prioré stirbt an einem Schlaganfall.'),
    AktenStation(
        '1993',
        'Ein Abgeordneter fragt im französischen Parlament nach. Das '
            'Ministerium antwortet.'),
  ],
  dokumente: [
    HeilDokument(
      titel: 'Antwort des Ministeriums an das Parlament, 1993',
      text: 'Zehn Jahre nach seinem Tod fasst die Regierung zusammen, was '
          'geschah: Es floss viel Geld, der Beweis fehlte, und am Ende '
          'konnte niemand die Maschine nachbauen.',
      zitat: 'des financements importants, y compris des crédits publics, '
          'ont été dégagés',
      deutsch: 'Es wurden bedeutende Mittel bereitgestellt, darunter auch '
          'öffentliche Gelder',
      url: _prioFrage,
    ),
    HeilDokument(
      titel: 'Der entscheidende Satz derselben Antwort',
      text: 'Hier steht, warum die Frage bis heute offen ist.',
      zitat: 'aucune preuve irréfutable de l’efficacité thérapeutique n’a '
          'pu être apportée',
      deutsch: 'Es konnte kein unwiderlegbarer Beweis für die Heilwirkung '
          'erbracht werden',
      url: _prioFrage,
    ),
    HeilDokument(
      titel: 'Das Patent von 1966',
      text: 'Fünf Blätter mit Zeichnungen. Prüfer der US-Marine fanden seine '
          'Patente so unklar, dass man die Maschine daraus kaum verstehen '
          'kann.',
      url: 'https://patents.google.com/patent/US3280816A/en',
    ),
  ],
  andere: 'Hier irrten nicht ein paar Gläubige. Professoren aus Bordeaux '
      'veröffentlichten Berichte in den Schriften der Akademie der '
      'Wissenschaften: Tiere wurden gesund und blieben geschützt. Weil '
      'Prioré kein Studium hatte, ließ man die Sache sterben.',
  offiziell:
      'Mitglieder der Akademie warfen ihm vor, Daten zu verfälschen. Der '
      'Physiker Pierre Aigrain sagte, die Wirkungen der Strahlen hätten mit '
      'Krebs nichts zu tun. Weil Prioré den Aufbau geheim hielt, konnte '
      'niemand unabhängig prüfen.',
  offen: [
    'Was geschah wirklich mit den Mäusen aus England? Waren sie vertauscht '
        'oder immun geworden?',
    'Was stand in den Versuchsbüchern aus Bordeaux, und wo liegen sie '
        'heute?',
    'Würde ein Nachbau heute etwas zeigen? Laut Ministerium wurde der Aufbau '
        'nie genau genug beschrieben.',
  ],
  geld: 'Der frühere Premierminister Jacques Chaban-Delmas half, öffentliches '
      'Geld für die letzte große Maschine zu bekommen. Das Ministerium '
      'bestätigt bedeutende Mittel, nennt aber keine Summe.',
  befunde: [
    HeilBefund(
        HeilAntwort.unklar,
        'Mehrere Forscher sahen Wirkungen bei Tieren, doch immer an seiner '
        'Maschine. Anderswo wurde sie nicht nachgebaut.'),
    HeilBefund(
        HeilAntwort.nein,
        'Er sprach von geheilten Menschen. Geprüfte Akten dazu haben wir '
        'nicht gefunden.'),
    HeilBefund(HeilAntwort.ja,
        'Es flossen private und öffentliche Gelder in die Maschinen.'),
    HeilBefund(
        HeilAntwort.nein,
        'Der Staat half sogar mit Geld. Von einem Verbot haben wir nichts '
        'gefunden.'),
    HeilBefund(HeilAntwort.unklar, 'In unseren Quellen steht dazu nichts.'),
  ],
  heisst: 'Ein Geheimnis schützt eine Idee und kann sie zugleich töten. Wer '
      'nichts zeigt, dem kann auch niemand helfen.',
  tun: 'Erzähl heute einem Menschen von einer Idee, die du sonst für dich '
      'behältst.',
  frage: 'Was hältst du geheim, obwohl es andere weiterbringen könnte?',
  quellen: [
    AktenQuelle('Assemblée nationale, Anfrage 5686 und Antwort', _prioFrage),
    AktenQuelle('Patent US 3,280,816 von 1966',
        'https://patents.google.com/patent/US3280816A/en'),
    AktenQuelle('Wikipedia, Antoine Prioré (englisch)', _prioWiki),
  ],
);

const heilHamer = HeilFall(
  id: 'hamer',
  name: 'Ryke Geerd Hamer',
  titel: 'Eine Lehre, an der Menschen starben',
  wann: '1981 bis 2017',
  kurz: 'Nach dem Tod seines Sohnes erklärte ein Arzt jeden Krebs mit einem '
      'Schock. Viele, die ihm glaubten, leben nicht mehr.',
  warnung: 'Menschen starben, weil sie auf diese Lehre vertrauten und eine '
      'wirksame Behandlung abbrachen. Bis 1995 untersuchten Behörden über 80 '
      'Todesfälle. Eine Fachjournalistin schätzt rund 500 Tote. Folge dieser '
      'Lehre nicht. Wir zeigen sie nur, damit du sie erkennst.',
  behauptung:
      'Jeder Krebs beginne mit einem seelischen Schock. Sei der Streit in der '
      'Seele gelöst, heile der Körper von selbst. Hamer nannte das die '
      '„Eiserne Regel des Krebs“. Seinen Kranken riet er von Chemotherapie '
      'ab.',
  heute: 'Die Lehre heißt heute „Germanische Neue Medizin“ oder „Germanische '
      'Heilkunde“. Sie wird in Kursen, Büchern und Gruppen im Netz '
      'weitergegeben, manchmal ohne Hamers Namen.',
  ablauf: [
    AktenStation('17. Mai 1935', 'Geboren in Mettmann.'),
    AktenStation('Dezember 1978',
        'Sein Sohn Dirk stirbt mit 19 Jahren an den Folgen eines Schusses.'),
    AktenStation('1979', 'Hamer hat Hodenkrebs und lässt sich operieren.'),
    AktenStation(
        '1981',
        'Die Universität Tübingen lehnt seine Arbeit wegen schwerer Mängel '
            'ab.'),
    AktenStation('8. April 1986', 'Er verliert die Zulassung als Arzt.'),
    AktenStation(
        '1995',
        'Die Eltern der sechsjährigen Olivia fliehen mit ihr zu ihm nach '
            'Spanien. Nach der Rückkehr wird sie mit üblicher Medizin '
            'gerettet.'),
    AktenStation(
        '1997', 'Ein Gericht in Köln verurteilt ihn zu 19 Monaten Haft.'),
    AktenStation(
        '2004 bis 2006',
        'Er sitzt in Frankreich in Haft, nach dem Tod mehrerer '
            'Krebskranker.'),
    AktenStation(
        'Ende 2009',
        'Ein zwölfjähriges Mädchen stirbt. Sechs Wochen zuvor nannte er es '
            'in einem Gutachten „quasi gesund“.'),
    AktenStation('2. Juli 2017', 'Hamer stirbt in Norwegen.'),
  ],
  dokumente: [
    HeilDokument(
      titel: 'Was er über die Toten sagte',
      text: 'In einem Fernsehgespräch, wiedergegeben in der Wikipedia mit '
          'Quelle.',
      zitat: 'wenn da wirklich hundert bei mir gestorben wären, die vorher '
          'schulmedizinisch behandelt waren, das wäre gar nichts',
      url: _hamerWiki,
    ),
    HeilDokument(
      titel: 'Der Fall Olivia Pilhar',
      text: 'Die Ärzte in Österreich gaben dem Kind bei früher Behandlung eine '
          'Chance von 95 Prozent. Nach der Flucht waren es noch 10. Olivia '
          'überlebte, weil sie doch noch behandelt wurde.',
      url: _hamerWiki,
    ),
    HeilDokument(
      titel: 'Der Krebsinformationsdienst',
      text: 'Kostenlos und vertraulich, täglich von 8 bis 20 Uhr: 0800 420 30 '
          '40. Dort kannst du auch fragen, wenn dir jemand so eine Lehre '
          'empfiehlt.',
      url: 'https://www.krebsinformationsdienst.de/',
    ),
  ],
  andere: 'Seine Anhänger sagen, er habe den Zusammenhang von Seele und '
      'Krankheit gefunden und werde deshalb verfolgt. Er selbst behauptete, '
      'es gebe einen geheimen jüdischen Plan gegen seine Lehre. Das ist '
      'Judenhass und frei erfunden.',
  offiziell: 'Die Lehre ist widerlegt. Gerichte in Deutschland, Österreich und '
      'Frankreich hatten mit Kranken zu tun, die durch sie zu Schaden kamen. '
      'Dass Kummer den Körper belastet, stimmt. Dass gelöster Kummer eine '
      'Geschwulst verschwinden lässt, stimmt nicht.',
  offen: [
    'Warum konnte er nach dem Entzug der Zulassung noch so lange '
        'weitermachen?',
    'Wie erreicht man Menschen in Angst, bevor es ein falscher Helfer tut?',
  ],
  geld: 'Er verdiente an Büchern im eigenen Verlag und an Behandlungen. '
      'Nachfolger verkaufen Kurse und Schriften.',
  befunde: [
    HeilBefund(
        HeilAntwort.nein,
        'Die Lehre ist wissenschaftlich '
        'widerlegt.'),
    HeilBefund(
        HeilAntwort.nein,
        'Nach Recherchen des Stern lebten in einer seiner Kliniken nach '
        'einem Jahr nur noch 7 von 50 Kranken.'),
    HeilBefund(HeilAntwort.ja, 'Mit Büchern, Behandlungen und Kursen.'),
    HeilBefund(
        HeilAntwort.ja,
        'Er verlor die Zulassung und saß in Deutschland und Frankreich in '
        'Haft.'),
    HeilBefund(
        HeilAntwort.ja, 'Über 80 untersuchte Todesfälle allein bis 1995.'),
  ],
  heisst: 'Wenn dir jemand sagt, du seist an deiner Krankheit selbst schuld '
      'und brauchst keinen Arzt, dann geh. Krankheit ist keine Strafe.',
  tun: 'Speichere die Nummer 0800 420 30 40 für jemanden, der sie einmal '
      'brauchen könnte.',
  frage: 'Wem vertraust du, wenn du Angst hast?',
  quellen: [
    AktenQuelle('Wikipedia, Ryke Geerd Hamer', _hamerWiki),
    AktenQuelle(
        'Krebsinformationsdienst des Deutschen '
            'Krebsforschungszentrums',
        'https://www.krebsinformationsdienst.de/'),
  ],
);
