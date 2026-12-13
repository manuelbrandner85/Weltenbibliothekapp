// What is really handed down by peoples, and what is not.

import '../akten/akten_modell.dart';
import '../erklaert/erklaert_modell.dart';

const voelkerBereich = ErklaertBereich(
  id: 'voelkerwissen',
  titel: 'Himmel, Tiere und Pflanzen der Völker',
  kurz: 'Tengri, Krafttiere, eine berühmte Rede und ein dickes Pflanzenbuch',
  einleitung: 'Vieles, was im Internet als Weisheit der Naturvölker herumgeht, '
      'stammt gar nicht von ihnen. Hier erfährst du an vier Beispielen, was '
      'wirklich überliefert ist und woran du es erkennst.',
  foto: 'assets/images/tools/ursprung_sprachen.webp',
  hinweis: 'Heilpflanzen können giftig sein oder Medikamente stören. Frag bei '
      'Beschwerden eine Ärztin oder einen Arzt.',
  verweise: [
    Verweis(
        'Alle Völker ansehen',
        'werkzeug',
        'ursprung/Völker der Erde'),
    Verweis(
        'Weisheit der Urvölker, acht Lektionen',
        'lehre',
        'weisheit_urvoelker'),
  ],
  themen: [
    ErklaertThema(
      id: 'tengri',
      titel: 'Tengri, der ewige blaue Himmel',
      kurz: 'Was Türken und Mongolen vor dem Islam und dem Buddhismus verehrten',
      titelbild: AktenBild(
        datei: 'ursprung/voelker/altai.webp',
        breite: 395,
        hoehe: 607,
        text:
            'Ein Schamane im Altai mit seiner Trommel, Foto aus dem frühen '
            '20. Jahrhundert.',
        herkunft: 'Sergei Ivanovich Borisov, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:SB_-_Altay_shaman_with_d'
            'rum.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Himmel oben, Erde unten',
          'In der Steppe ist der Himmel riesig. Für viele frühe türkische '
          'und mongolische Völker war er selbst göttlich, und sie nannten '
          'ihn Tengri. Auf Steinen am Fluss Orchon in der heutigen Mongolei '
          'steht aus dem 8. Jahrhundert, dass zuerst der blaue Himmel oben '
          'und die braune Erde unten entstanden. Zwischen beiden entstanden '
          'die Menschen.',
          quellen: [
            AktenQuelle(
                'Wikipedia über die Orchon-Runen',
                'https://de.wikipedia.org/wiki/Orchon-Runen'),
            AktenQuelle(
                'Wikipedia (en) über den Glauben an Tengri',
                'https://en.wikipedia.org/wiki/Tengrism'),
          ],
        ),
        AktenAbschnitt(
          'Ein Brief an den Papst',
          'Im Jahr 1246 schrieb der Großkhan Güyük an Papst Innozenz IV. Er '
          'berief sich dabei auf die Kraft des ewigen Himmels und lehnte es '
          'ab, Christ zu werden. Solche Briefe zeigen, dass Tengri auch die '
          'Macht des Herrschers begründete.',
        ),
        AktenAbschnitt(
          'Berge, Quellen und Steinhaufen',
          'Neben dem Himmel galten die Erde, Berge und Quellen als belebt. '
          'Noch heute stehen in der Mongolei auf Pässen Steinhaufen mit '
          'blauen Tüchern, die Owoo heißen. Wer vorbeikommt, geht um sie '
          'herum und legt einen Stein dazu.',
          quellen: [
            AktenQuelle(
                'Wikipedia (en) über Owoo',
                'https://en.wikipedia.org/wiki/Ovoo'),
          ],
          bilder: [
            AktenBild(
              datei: 'ursprung/voelker/ovoo.webp',
              breite: 1216,
              hoehe: 810,
              text:
                  'Ein Owoo in der Gobi. Wer vorbeikommt, legt einen Stein '
                  'dazu und umrundet ihn.',
              herkunft: 'Marcin Konsek, CC BY-SA 4.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Gobi,_krajobraz_pu'
                  'styni_(14).jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Was unsicher ist',
          'Ein heiliges Buch gibt es nicht. Das Wort Tengrismus haben '
          'Forscher erst im 20. Jahrhundert eingeführt. Sie streiten bis '
          'heute, ob es eine einzige Religion war oder viele verwandte '
          'Bräuche. Seit den 1990er Jahren beleben Menschen in Kirgisistan, '
          'Kasachstan, der Mongolei und in Teilen Russlands den alten '
          'Glauben neu.',
          quellen: [
            AktenQuelle(
                'Video im Archiv: Tengrismus, 15 Minuten',
                'https://t.me/ArchivWeltenBibliothek/1180'),
          ],
        ),
      ],
      verweise: [
        Verweis(
            'Ewenken, Nachbarn in der Taiga',
            'volk',
            'ewenken'),
      ],
    ),
    ErklaertThema(
      id: 'krafttiere',
      titel: 'Krafttiere',
      kurz: 'Woher die Idee kommt, und was Völker wirklich mit Tieren verbinden',
      abschnitte: [
        AktenAbschnitt(
          'Ein Buch von 1980',
          'In vielen Kursen sucht man mit der Trommel sein persönliches '
          'Krafttier. Diese Form geht vor allem auf den amerikanischen '
          'Völkerkundler Michael Harner zurück. Sein Buch „The Way of the '
          'Shaman“ erschien 1980. Er nahm Bräuche verschiedener Völker, ließ '
          'alles Örtliche weg und nannte den Rest Kern-Schamanismus.',
          quellen: [
            AktenQuelle(
                'Wikipedia (en) über Michael Harner',
                'https://en.wikipedia.org/wiki/Michael_Harner'),
          ],
        ),
        AktenAbschnitt(
          'Was daran kritisiert wird',
          'Vertreter mehrerer Völker und Forscher wenden ein, dass so etwas '
          'Gemeinsames nie gelebt wurde. Harner nannte auch nicht, bei wem '
          'in Nordamerika er gelernt haben wollte. Die Übung kann trotzdem '
          'ruhig machen. Sie ist aber eine neue Übung und keine alte '
          'Zeremonie eines bestimmten Volkes.',
        ),
        AktenAbschnitt(
          'Das Tier der Familie',
          'Bei den Anishinaabe in Nordamerika gehört man durch Geburt zu '
          'einem Clan, der oft nach einem Tier heißt, zum Beispiel Kranich, '
          'Bär oder Fisch. Das Wort dafür ist doodem, und daraus wurde unser '
          'Wort Totem. Man sucht es sich nicht aus. Jeder Clan hatte früher '
          'seine eigene Aufgabe im Volk.',
          quellen: [
            AktenQuelle(
                'Wikipedia (en) über die Clans der Anishinaabe',
                'https://en.wikipedia.org/wiki/Anishinaabe_clan_system'),
          ],
        ),
      ],
      verweise: [
        Verweis(
            'Die Anishinaabe',
            'volk',
            'anishinaabe'),
        Verweis(
            'Die Haida und ihre Tiere',
            'volk',
            'haida'),
      ],
      frage: 'Welches Tier lebt wirklich in deiner Nähe, und was weißt du über '
          'sein Leben?',
    ),
    ErklaertThema(
      id: 'seattle',
      titel: 'Die Rede des Häuptlings Seattle',
      kurz: 'Der berühmteste Satz stammt aus einem Film',
      abschnitte: [
        AktenAbschnitt(
          'Was man kennt',
          'Auf Postern und in Schulbüchern steht eine Rede, in der Häuptling '
          'Seattle die Erde unsere Mutter nennt und fragt, wie man den '
          'Himmel kaufen könne. Sie wird oft auf 1854 oder 1855 datiert.',
        ),
        AktenAbschnitt(
          'Was wirklich überliefert ist',
          'Seattle war ein Anführer der Duwamish und Suquamish und hielt '
          'damals tatsächlich eine Rede. Gedruckt wurde sie aber erst am 29. '
          'Oktober 1887, gut dreißig Jahre später. Der Arzt Henry Smith '
          'schrieb sie nach alten Notizen auf. Seattle hatte in seiner '
          'eigenen Sprache gesprochen, und zwischen ihm und Smith lagen wohl '
          'zwei Übersetzungen. Wie viel davon seine Worte sind, weiß niemand.',
          quellen: [
            AktenQuelle(
                'Wikipedia (en) über die Rede',
                'https://en.wikipedia.org/wiki/Chief_Seattle%27s_speech'),
          ],
        ),
        AktenAbschnitt(
          'Der Film von 1972',
          'Die bekannte Fassung über Umwelt und Erde schrieb der '
          'Drehbuchautor Ted Perry für den Film „Home“. Auftraggeber war ein '
          'Sender der Baptisten in den USA. Perry wollte als Autor genannt '
          'werden, doch sein Name fiel weg. So hielten Millionen Menschen '
          'den Text für ein altes Zeugnis.',
        ),
        AktenAbschnitt(
          'Woran du so etwas merkst',
          'Frag immer, wer die Worte wann aufgeschrieben hat. Fehlt das, ist '
          'Vorsicht gut. Deshalb steht bei jedem Volk in dieser App, von wem '
          'eine Erzählung stammt. Wo wir nichts Sicheres gefunden haben, '
          'steht das auch da.',
        ),
      ],
      verweise: [
        Verweis(
            'Die Lakota',
            'volk',
            'lakota'),
      ],
    ),
    ErklaertThema(
      id: 'heilpflanzen',
      titel: 'Die Heilpflanzen der Völker',
      kurz: 'Ein Apotheker sammelt 1898, was Menschen überall gegen '
          'Krankheiten nahmen',
      titelbild: AktenBild(
        datei: 'ursprung/voelker/dragendorff.webp',
        breite: 749,
        hoehe: 1216,
        text:
            'Georg Dragendorff. Sein Buch von 1898 beschreibt die '
            'Heilpflanzen vieler Völker.',
        herkunft: 'Theodor John, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Johann_Georg_Noel_Dragen'
            'dorff.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Der Sammler',
          'Georg Dragendorff aus Rostock lehrte dreißig Jahre Pharmazie in '
          'Dorpat, dem heutigen Tartu in Estland. Er fand ein Mittel, mit '
          'dem man Pflanzengifte im Labor nachweist. Es heißt bis heute '
          'Dragendorff-Reagenz. Sein großes Buch „Die Heilpflanzen der '
          'verschiedenen Völker und Zeiten“ erschien 1898, kurz nach seinem '
          'Tod.',
          quellen: [
            AktenQuelle(
                'Wikipedia über Georg Dragendorff',
                'https://de.wikipedia.org/wiki/Georg_Dragendorff'),
            AktenQuelle(
                'Das Buch im Archiv der Weltenbibliothek',
                'https://t.me/weltenbibliothekpdf/1161'),
            AktenQuelle(
                'Das Buch von 1898 als Scan beim Internet Archive',
                'https://archive.org/details/dieheilpflanzen00draggoog'),
          ],
        ),
        AktenAbschnitt(
          'Wie man das Buch liest',
          'Es ist ein Nachschlagewerk, nach Pflanzenfamilien geordnet. Zu '
          'jeder Pflanze steht knapp, welches Volk sie wofür benutzt hat. Ob '
          'es geholfen hat, steht meist nicht dabei. Manche Anwendungen '
          'waren gefährlich. Nimm es als Geschichtsbuch und nicht als '
          'Ratgeber.',
        ),
        AktenAbschnitt(
          'Was daraus wurde',
          'Aus altem Pflanzenwissen kamen wirkliche Arzneien, zum Beispiel '
          'Chinin aus der Rinde des Chinarindenbaums in den Anden gegen '
          'Malaria. Heute fragen viele Völker, wer daran verdient. Seit 2014 '
          'gilt das Nagoya-Protokoll. Es verlangt, dass Herkunftsländer und '
          'Gemeinschaften zustimmen und einen Anteil bekommen.',
          quellen: [
            AktenQuelle(
                'Wikipedia über Chinin',
                'https://de.wikipedia.org/wiki/Chinin'),
            AktenQuelle(
                'Nagoya-Protokoll, Vereinte Nationen (en)',
                'https://www.cbd.int/abs/'),
          ],
        ),
      ],
      verweise: [
        Verweis(
            'Die Quechua',
            'volk',
            'quechua'),
      ],
    ),
  ],
);
