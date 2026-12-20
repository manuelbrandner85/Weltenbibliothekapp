// Three levels of the net and checked onion pages. Every address comes from
// the operator's own website: either from its Onion-Location header or from
// the text of its own page, read on 20.12.2026.

import 'verborgen_modell.dart';

class NetzEbene {
  const NetzEbene({
    required this.id,
    required this.titel,
    required this.kurz,
    required this.text,
    required this.ziele,
  });

  final String id;
  final String titel;
  final String kurz;
  final String text;
  final List<VerborgenZiel> ziele;
}

const deepWebQuelle = 'https://en.wikipedia.org/wiki/Deep_web';

const netzEbenen = <NetzEbene>[
  NetzEbene(
    id: 'oberflaeche',
    titel: 'Das normale Netz',
    kurz: 'Was eine Suchmaschine findet',
    text: 'Suchmaschinen folgen Links von Seite zu Seite und merken sich, was '
        'sie dabei sehen. Alles, was so erreichbar ist, gehört zur Oberfläche. '
        'Selbst dort geht vieles unter, weil es auf hinteren Plätzen steht.',
    ziele: [
      VerborgenZiel(
          'Wikipedia',
          'Offenes Lexikon, das jede Suchmaschine kennt.',
          'https://de.wikipedia.org/'),
      VerborgenZiel(
          'Wayback Machine',
          'Zeigt alte Fassungen von Webseiten, auch von gelöschten.',
          'https://web.archive.org/'),
    ],
  ),
  NetzEbene(
    id: 'deepweb',
    titel: 'Das Deep Web',
    kurz: 'Was in Datenbanken liegt',
    text:
        'Den Begriff prägte der Informatiker Michael K. Bergman im Jahr 2001. '
        'Gemeint sind Inhalte, die erst entstehen, wenn jemand ein Suchfeld '
        'ausfüllt oder sich anmeldet. Dein Postfach gehört dazu, und ebenso '
        'Register und Archive, die jeder kostenlos abfragen darf. Eine '
        'Suchmaschine sieht davon meist nur die Eingangsseite. Verboten ist '
        'daran nichts.',
    ziele: [
      VerborgenZiel(
          'Handelsregister',
          'Wer eine Firma führt und welche Verträge dort liegen.',
          'https://www.handelsregister.de/'),
      VerborgenZiel(
          'Unternehmensregister',
          'Jahresabschlüsse deutscher Firmen.',
          'https://www.unternehmensregister.de/'),
      VerborgenZiel(
          'Lobbyregister des Bundestags',
          'Wer Einfluss nimmt und wie viel Geld er dafür ausgibt.',
          'https://www.lobbyregister.bundestag.de/suche'),
      VerborgenZiel(
          'Parlamentsmaterialien DIP',
          'Drucksachen und Protokolle des Bundestags.',
          'https://dip.bundestag.de/'),
      VerborgenZiel(
          'Urteile der Bundesgerichte',
          'Entscheidungen im vollen Wortlaut.',
          'https://www.rechtsprechung-im-internet.de/'),
      VerborgenZiel(
          'Archivportal-D',
          'Bestände vieler deutscher Archive in einer Suche.',
          'https://www.archivportal-d.de/'),
      VerborgenZiel(
          'Stasi-Mediathek',
          'Akten, Fotos, Filme und Tonbänder der Stasi.',
          'https://www.stasi-mediathek.de/'),
      VerborgenZiel(
          'Deutsches Zeitungsportal',
          'Historische Zeitungen im Volltext.',
          'https://www.deutsche-digitale-bibliothek.de/newspaper'),
      VerborgenZiel(
          'ANNO',
          'Alte Zeitungen der Österreichischen Nationalbibliothek.',
          'https://anno.onb.ac.at/'),
      VerborgenZiel(
          'DEPATISnet',
          'Patentschriften aus aller Welt mit Zeichnungen.',
          'https://depatisnet.dpma.de/'),
      VerborgenZiel(
          'Lesesaal der CIA',
          'Freigegebene Papiere des Geheimdienstes.',
          'https://www.cia.gov/readingroom/'),
      VerborgenZiel(
          'The Vault', 'Freigegebene Akten des FBI.', 'https://vault.fbi.gov/'),
      VerborgenZiel(
          'US-Außenministerium',
          'Freigegebene Telegramme und Berichte der Botschaften.',
          'https://foia.state.gov/Search/Search.aspx'),
      VerborgenZiel('US-Nationalarchiv', 'Katalog mit vielen gescannten Akten.',
          'https://catalog.archives.gov/'),
      VerborgenZiel(
          'Britisches Nationalarchiv',
          'Akten aus vielen Jahrhunderten, auch die der Geheimdienste.',
          'https://discovery.nationalarchives.gov.uk/'),
      VerborgenZiel(
          'HUDOC',
          'Urteile des Europäischen Gerichtshofs für Menschenrechte.',
          'https://hudoc.echr.coe.int/eng'),
      VerborgenZiel(
          'Offshore Leaks',
          'Briefkastenfirmen aus den Recherchen des ICIJ.',
          'https://offshoreleaks.icij.org/'),
      VerborgenZiel(
          'NASA-Berichte',
          'Technische Berichte der Raumfahrtbehörde.',
          'https://ntrs.nasa.gov/'),
      VerborgenZiel(
          'OSTI',
          'Berichte des US-Energieministeriums, auch aus der Atomforschung.',
          'https://www.osti.gov/'),
      VerborgenZiel('CORE', 'Frei lesbare Forschungsarbeiten aus aller Welt.',
          'https://core.ac.uk/'),
    ],
  ),
  NetzEbene(
    id: 'darknet',
    titel: 'Das Darknet',
    kurz: 'Was nur über Tor erreichbar ist',
    text: 'Hier enden die Adressen auf .onion. Jede Verbindung läuft über '
        'mehrere fremde Rechner, sodass weder der Leser noch der Betreiber den '
        'Standort des anderen sieht. Diese Technik schützt Reporter, '
        'Hinweisgeber und Menschen in Ländern mit Zensur. Auch Händler '
        'verbotener Waren haben sie genutzt, davon erzählen die Darknet-Akten.',
    ziele: [],
  ),
];

/// One checked onion page.
class VerborgenTuer {
  const VerborgenTuer({
    required this.id,
    required this.name,
    required this.satz,
    required this.onion,
    required this.normal,
    required this.beleg,
    this.belegText = 'Die Adresse schickt die offizielle Website selbst mit',
    this.moreHosts = const [],
    this.briefkasten = false,
  });

  final String id;
  final String name;
  final String satz;
  final String onion;

  /// The same operator in the normal net.
  final String normal;

  /// Where the operator names the onion address.
  final String beleg;
  final String belegText;
  final List<String> moreHosts;

  /// A SecureDrop box where sources reach a newsroom unseen.
  final bool briefkasten;
}

const _eigeneSeite = 'Die Adresse steht auf der eigenen Seite';

const _secureDrop =
    'Die Adresse steht im SecureDrop-Verzeichnis der Freedom of the Press Foundation und auf der Hinweisseite der Redaktion';

const gepruefteTueren = <VerborgenTuer>[
  VerborgenTuer(
    id: 'dw',
    name: 'Deutsche Welle',
    satz: 'Nachrichten des deutschen Auslandssenders, auch für Länder, in '
        'denen er gesperrt ist.',
    onion:
        'http://www.dwnewsgngmhlplxy6o2twtfgjnrnjxbegbwqx6wnotdhkzt562tszfid.onion/de/themen/s-9077',
    normal: 'https://www.dw.com/de/themen/s-9077',
    beleg: 'https://www.dw.com/de/themen/s-9077',
  ),
  VerborgenTuer(
    id: 'taz',
    name: 'taz',
    satz: 'Die Tageszeitung aus Berlin.',
    onion:
        'http://zervmwoc5flabhlh3heegnspbpoebbgr3kgkaarkpnz2gtsuunlxgqyd.onion/',
    normal: 'https://taz.de/',
    beleg: 'https://taz.de/',
  ),
  VerborgenTuer(
    id: 'bbc',
    name: 'BBC News',
    satz: 'Der britische Sender eröffnete seine Darknet-Seite 2019.',
    onion:
        'https://www.bbcnewsd73hkzno2ini43t4gblxvycyac5aw4gnv7t2rccijh7745uqd.onion/',
    normal: 'https://www.bbc.co.uk/news',
    beleg: 'https://www.bbc.co.uk/news/technology-50150981',
    belegText: _eigeneSeite,
    moreHosts: [
      'bbcweb3hytmzhn5d532owbu6oqadra5z3ar726vq5kgwwn6aucdccrad.onion',
    ],
  ),
  VerborgenTuer(
    id: 'guardian',
    name: 'The Guardian',
    satz: 'Die britische Zeitung, die 2013 die Snowden-Papiere mit '
        'veröffentlichte.',
    onion:
        'https://www.guardian2zotagl6tmjucg3lrhxdk4dw3lhbqnkvvkywawy3oqfoprid.onion/international',
    normal: 'https://www.theguardian.com/international',
    beleg: 'https://www.theguardian.com/international',
  ),
  VerborgenTuer(
    id: 'rferl',
    name: 'Radio Free Europe',
    satz: 'Nachrichten für Osteuropa und Zentralasien. Bis 1972 bezahlte '
        'die CIA den Sender heimlich.',
    onion:
        'https://www.rferlo2zxgv23tct66v45s5mecftol5vod3hf4rqbipfp46fqu2q56ad.onion/',
    normal: 'https://www.rferl.org/',
    beleg: 'https://www.rferl.org/',
  ),
  VerborgenTuer(
    id: 'voa',
    name: 'Voice of America',
    satz: 'Der Auslandssender der USA.',
    onion:
        'https://www.voanews5aitmne6gs2btokcacixclgfl43cv27sirgbauyyjylwpdtqd.onion/',
    normal: 'https://www.voanews.com/',
    beleg: 'https://www.voanews.com/',
  ),
  VerborgenTuer(
    id: 'bellingcat',
    name: 'Bellingcat',
    satz: 'Rechercheure, die mit offenen Quellen arbeiten, zum Beispiel zum '
        'Abschuss von Flug MH17.',
    onion:
        'http://bellcatmbguthn3age23lrbseln2lryzv3mt7whis7ktjw4qrestbzad.onion/',
    normal: 'https://www.bellingcat.com/',
    beleg: 'https://www.bellingcat.com/',
    belegText: _eigeneSeite,
  ),
  VerborgenTuer(
    id: 'fragdenstaat',
    name: 'FragDenStaat',
    satz: 'Anfragen an Behörden und die Akten, die dabei herauskamen.',
    onion:
        'http://fdstaat23zv6kdmntgkvdzkr7hipl5oqswwi3xawzkj2w2gwsbxmrwyd.onion/',
    normal: 'https://fragdenstaat.de/',
    beleg: 'https://fragdenstaat.de/',
  ),
  VerborgenTuer(
    id: 'cia',
    name: 'CIA',
    satz: 'Der Geheimdienst hat selbst eine Seite im Darknet, seit 2019.',
    onion:
        'http://ciadotgov4sjwlzihbbgxnqg3xiyrg7so2r2o3lt5wz5ypk4sxyjstad.onion/',
    normal: 'https://www.cia.gov/',
    beleg: 'https://www.cia.gov/stories/story/cias-latest-layer-an-onion-site/',
    belegText: _eigeneSeite,
  ),
  VerborgenTuer(
    id: 'amnesty',
    name: 'Amnesty International',
    satz: 'Berichte über Menschenrechte, lesbar auch dort, wo die Seite '
        'gesperrt ist.',
    onion:
        'https://www.amnestyl337aduwuvpf57irfl54ggtnuera45ygcxzuftwxjvvmpuzqd.onion/',
    normal: 'https://www.amnesty.org/',
    beleg: 'https://www.amnesty.org/',
  ),
  VerborgenTuer(
    id: 'securedrop',
    name: 'SecureDrop',
    satz: 'Das Postfach, über das Hinweisgeber Redaktionen geschützt '
        'erreichen.',
    onion:
        'http://sdolvtfhatvsysc6l34d65ymdwxcujausv7k5jk4cy5ttzhjoi6fzvyd.onion/',
    normal: 'https://securedrop.org/',
    beleg: 'https://securedrop.org/',
  ),
  VerborgenTuer(
    id: 'freedompress',
    name: 'Freedom of the Press Foundation',
    satz: 'Die Stiftung, die SecureDrop entwickelt und Reporter schult.',
    onion:
        'http://fpfjxcrmw437h6z2xl3w4czl55kvkmxpapg37bbopsafdu7q454byxid.onion/',
    normal: 'https://freedom.press/',
    beleg: 'https://freedom.press/',
  ),
  VerborgenTuer(
    id: 'proton',
    name: 'Proton',
    satz: 'E-Mail-Anbieter aus der Schweiz mit verschlüsselten Postfächern.',
    onion:
        'https://protonmailrmez3lotccipshtkleegetolb73fuirgj7r4o4vfu7ozyd.onion/',
    normal: 'https://proton.me/',
    beleg: 'https://proton.me/',
  ),
  VerborgenTuer(
    id: 'riseup',
    name: 'Riseup',
    satz: 'E-Mail und Gruppenlisten von einem Kollektiv aus Seattle.',
    onion:
        'http://vww6ybal4bd7szmgncyruucpgfkqahzddi37ktceo3ah7ngmcopnpyyd.onion/index.en.html',
    normal: 'https://riseup.net/',
    beleg: 'https://riseup.net/',
  ),
  VerborgenTuer(
    id: 'tor',
    name: 'Tor Project',
    satz: 'Der Verein hinter dem Netz, auf dem alle diese Seiten laufen.',
    onion:
        'http://2gzyxa5ihm7nsggfxnu52rck2vv4rvmdlkiu3zzui5du4xyclen53wid.onion/',
    normal: 'https://www.torproject.org/',
    beleg: 'https://www.torproject.org/',
  ),
  VerborgenTuer(
    id: 'archivetoday',
    name: 'Archive Today',
    satz:
        'Speichert Webseiten so, wie sie in einem Moment aussahen, auch wenn sie später gelöscht werden.',
    onion:
        'http://archiveiya74codqgiixo33q62qlrqtkgmcitqx5u2oeqnmn5bpcbiyd.onion/',
    normal: 'https://archive.ph/',
    beleg: 'https://archive.ph/',
  ),
  VerborgenTuer(
    id: 'onionshare',
    name: 'OnionShare',
    satz: 'Werkzeug, mit dem man Dateien anonym über das Tor-Netz weitergibt.',
    onion:
        'http://lldan5gahapx5k7iafb3s4ikijc4ni7gx5iywdflkba5y2ezyg6sjgyd.onion/',
    normal: 'https://onionshare.org/',
    beleg: 'https://onionshare.org/',
  ),
  VerborgenTuer(
    id: 'whonix',
    name: 'Whonix',
    satz: 'Betriebssystem, das jede Verbindung durch das Tor-Netz zwingt.',
    onion:
        'http://www.dds6qkxpwdeubwucdiaord2xgbbeyds25rbsgr73tbfpqpt4a6vjwsyd.onion/',
    normal: 'https://www.whonix.org/',
    beleg: 'https://www.whonix.org/',
  ),
  VerborgenTuer(
    id: 'sd_spiegel',
    name: 'Der Spiegel',
    satz:
        'Briefkasten des Nachrichtenmagazins aus Hamburg für vertrauliche Hinweise.',
    onion:
        'http://q6vdlj2ukulrqk37piqgxucpcwtxzdjhvjzqrfbevuhrzimsgjltmpqd.onion/',
    normal: 'https://www.spiegel.de/',
    beleg:
        'https://www.spiegel.de/extra/so-nehmen-informanten-sicheren-kontakt-zum-spiegel-auf-a-1030502.html',
    belegText: _secureDrop,
    briefkasten: true,
  ),
  VerborgenTuer(
    id: 'sd_sz',
    name: 'Süddeutsche Zeitung',
    satz: 'Briefkasten der Zeitung, die mit den Panama Papers bekannt wurde.',
    onion:
        'http://udhauo3m3fh7v6yfiuornjzxn3fh6vlp4ooo3wogvghcnv5xik6mnayd.onion/',
    normal: 'https://www.sueddeutsche.de/',
    beleg: 'https://www.sueddeutsche.de/projekte/kontakt/',
    belegText: _secureDrop,
    briefkasten: true,
  ),
  VerborgenTuer(
    id: 'sd_guardian',
    name: 'The Guardian',
    satz:
        'Briefkasten der britischen Zeitung, die die Snowden-Akten veröffentlichte.',
    onion:
        'http://xp44cagis447k3lpb4wwhcqukix6cgqokbuys24vmxmbzmaq2gjvc2yd.onion/',
    normal: 'https://www.theguardian.com/',
    beleg: 'https://www.theguardian.com/securedrop',
    belegText: _secureDrop,
    briefkasten: true,
  ),
  VerborgenTuer(
    id: 'sd_nyt',
    name: 'The New York Times',
    satz: 'Briefkasten der Zeitung aus New York.',
    onion:
        'http://ej3kv4ebuugcmuwxctx5ic7zxh73rnxt42soi3tdneu2c2em55thufqd.onion/',
    normal: 'https://www.nytimes.com/',
    beleg: 'https://www.nytimes.com/tips',
    belegText: _secureDrop,
    briefkasten: true,
  ),
  VerborgenTuer(
    id: 'sd_wapo',
    name: 'The Washington Post',
    satz: 'Briefkasten der Zeitung, die einst den Watergate-Skandal aufdeckte.',
    onion:
        'http://vfnmxpa6fo4jdpyq3yneqhglluweax2uclvxkytfpmpkp5rsl75ir5qd.onion/',
    normal: 'https://www.washingtonpost.com/',
    beleg: 'https://www.washingtonpost.com/securedrop',
    belegText: _secureDrop,
    briefkasten: true,
  ),
  VerborgenTuer(
    id: 'sd_propublica',
    name: 'ProPublica',
    satz: 'Briefkasten der gemeinnützigen Recherche-Redaktion aus New York.',
    onion:
        'http://33xu4yhum2eiisxm6fntaslayop76fvaqgt3ak5dakdm3t7cub25cead.onion/',
    normal: 'https://www.propublica.org/',
    beleg: 'https://www.propublica.org/tips',
    belegText: _secureDrop,
    briefkasten: true,
  ),
  VerborgenTuer(
    id: 'sd_ft',
    name: 'Financial Times',
    satz: 'Briefkasten der Wirtschaftszeitung aus London.',
    onion:
        'http://nqu6crmtnzs2hs5abo2uqni53yqsnnwqnerdxuzyz5yxairxlzjzt6yd.onion/',
    normal: 'https://www.ft.com/',
    beleg: 'https://www.ft.com/news-tips/',
    belegText: _secureDrop,
    briefkasten: true,
  ),
  VerborgenTuer(
    id: 'sd_bloomberg',
    name: 'Bloomberg News',
    satz: 'Briefkasten der Finanznachrichten-Agentur.',
    onion:
        'http://ogdwaroarq4p6rnfn2hl4crvldyruyc2g24435qtxmd3twhevg7dsqid.onion/',
    normal: 'https://www.bloomberg.com/',
    beleg: 'https://www.bloomberg.com/tips/',
    belegText: _secureDrop,
    briefkasten: true,
  ),
  VerborgenTuer(
    id: 'sd_forbidden',
    name: 'Forbidden Stories',
    satz:
        'Netzwerk, das die Recherchen bedrohter und ermordeter Journalisten weiterführt.',
    onion:
        'http://fg25fqpu2dnxp24xs3jlcley4hp2inshpzek44q3czkhq3zffoqk26id.onion/',
    normal: 'https://forbiddenstories.org/',
    beleg: 'https://forbiddenstories.org/safebox-network-tutorial/',
    belegText: _secureDrop,
    briefkasten: true,
  ),
  VerborgenTuer(
    id: 'sd_whistleblower_aid',
    name: 'Whistleblower Aid',
    satz:
        'Anwälte, die Hinweisgeber vertreten, etwa die Facebook-Hinweisgeberin Frances Haugen.',
    onion:
        'http://kogbxf4ysay2qzozmg7ar45ijqmj2vxrwqa4upzqq2i7sqj7wv7wcdqd.onion/',
    normal: 'https://whistlebloweraid.org/',
    beleg: 'https://whistlebloweraid.org/become-a-whistleblower/securedrop/',
    belegText: _secureDrop,
    briefkasten: true,
  ),
];
