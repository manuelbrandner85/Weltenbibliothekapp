// Runden, Stiftungen und wem die Medien gehören.

import '../akten/akten_modell.dart';
import 'erklaert_modell.dart';

const netzwerkeBereich = ErklaertBereich(
  id: 'netzwerke',
  titel: 'Netzwerke der Macht',
  kurz: 'Runden, Stiftungen und wem die Medien gehören',
  einleitung:
      'Einflussreiche Menschen treffen sich seit jeher. Manche Runden '
      'veröffentlichen ihre Gästelisten, andere schweigen. Hier steht, wer '
      'eingeladen hat, wer bezahlt und wo du selbst nachsehen kannst.',
  foto: 'assets/images/tools/vorhang_netzwerke.webp',
  hinweis:
      'Wer an einem Treffen teilnimmt, hat damit noch nichts beschlossen und '
      'nichts Unrechtes getan. Die Frage ist immer, worüber gesprochen wurde '
      'und wer davon erfährt.',
  verweise: [
    Verweis('Machtkarte', 'werkzeug', 'materie/Machtkarte'),
    Verweis('Wer gehört zu wem?', 'werkzeug', 'materie/Wer gehört zu wem?'),
    Verweis('Lobby-Radar', 'werkzeug', 'materie/Lobby-Radar'),
  ],
  themen: [
    ErklaertThema(
      id: 'bilderberg',
      titel: 'Bilderberg: Orte und Gästelisten',
      kurz:
          'Seit 1954 jedes Jahr woanders',
      gruppe: 'Runden',
      titelbild: AktenBild(
        datei: 'erklaert/n_bilderberg.webp',
        breite: 1216,
        hoehe: 745,
        text:
            'Das Hotel De Bilderberg in Oosterbeek. Hier fand 1954 das erste '
            'Treffen statt.',
        herkunft: 'Michiel1972, CC BY-SA 3.0',
        url:
            'https://commons.wikimedia.org/wiki/File:Bilderberg_-_Oosterbeek.'
            'jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Wo du die Listen findest',
          'Was die Konferenz ist und worüber gestritten wird, steht in der '
          'Akte. Hier geht es um das Nachprüfen. Die Veranstalter nennen auf '
          'ihrer Seite alle Orte, Themen und seit einigen Jahren auch die '
          'Namen der Gäste. Protokolle veröffentlichen sie nicht.',
          quellen: [
            AktenQuelle(
                'Orte und Themen aller Treffen',
                'https://www.bilderbergmeetings.org/meetings/meetings-overvie'
                'w'),
            AktenQuelle(
                'Wer einlädt: der Lenkungsausschuss',
                'https://www.bilderbergmeetings.org/background/steering-commi'
                'ttee/steering-committee'),
          ],
        ),
        AktenAbschnitt(
          'Wer dazugehört',
          'Im Lenkungsausschuss sitzen Chefs von Banken, Technikfirmen und '
          'Verlagen, darunter Mathias Döpfner von Axel Springer und die '
          'Chefredakteurin des „Economist“. Zeitungen haben also Zugang, '
          'berichten aber kaum darüber. Alle Gäste verpflichten sich, '
          'niemanden namentlich zu zitieren.',
        ),
      ],
      stationen: [
        AktenStation(
            '1954',
            'Oosterbeek in den Niederlanden, im Hotel De Bilderberg'),
        AktenStation(
            '2022',
            'Washington'),
        AktenStation(
            '2023',
            'Lissabon'),
        AktenStation(
            '2024',
            'Madrid'),
        AktenStation(
            '2025',
            'Stockholm'),
        AktenStation(
            '2026',
            'Washington'),
      ],
      stationenTitel: 'Einige Treffpunkte',
      verweise: [
        Verweis(
            'Akte: Die Bilderberg-Konferenz',
            'akte',
            'akten_schrank/akten_schrank_bilderberg'),
        Verweis('Artikel: Bilderberg', 'artikel', 'mat_026'),
      ],
    ),
    ErklaertThema(
      id: 'sicherheitskonferenz',
      titel: 'Münchner Sicherheitskonferenz',
      kurz:
          'Seit 1963 im Bayerischen Hof',
      gruppe: 'Runden',
      titelbild: AktenBild(
        datei: 'erklaert/n_msc.webp',
        breite: 500,
        hoehe: 375,
        text:
            'Die Hauptbühne der Sicherheitskonferenz im Februar 2026.',
        herkunft: 'MSC/Hase, CC BY-SA 4.0',
        url:
            'https://commons.wikimedia.org/wiki/File:Munich_Security_Conferen'
            'ce%2C_Main_Stage_at_Hotel_Bayrischer_Hof.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Wie sie entstand',
          'Der Verleger Ewald von Kleist lud 1963 zu einer „Wehrkundetagung“ '
          'ein. Er hatte zum Widerstand gegen Hitler gehört. Anfangs kamen '
          'rund 60 Gäste, heute sind es jedes Jahr Hunderte, darunter viele '
          'Staats- und Regierungschefs.',
          quellen: [
            AktenQuelle(
                'Münchner Sicherheitskonferenz',
                'https://securityconference.org/'),
          ],
        ),
        AktenAbschnitt(
          'Wer bezahlt',
          'Die Konferenz gehört einer Stiftung. Geld kommt vom Bund, von '
          'Firmen und anderen Stiftungen. Unter den Förderern sind auch '
          'Rüstungsunternehmen. Die Reden auf der Hauptbühne kann jeder im '
          'Netz ansehen. Die vielen Gespräche in den Hinterzimmern nicht.',
          quellen: [
            AktenQuelle(
                'Geschichte und Geldgeber mit Quellen',
                'https://de.wikipedia.org/wiki/M%C3%BCnchner_Sicherheitskonfe'
                'renz'),
          ],
        ),
      ],
      stationen: [
        AktenStation(
            '2007',
            'Präsident Putin wirft den USA in einer harten Rede vor, die '
            'Welt allein beherrschen zu wollen.'),
        AktenStation(
            '2022',
            'Fünf Tage vor dem russischen Angriff spricht Präsident '
            'Selenskyj in München.'),
      ],
      verweise: [
        Verweis(
            'Russland und der Westen',
            'erklaert',
            'weltpolitik/feindbild'),
      ],
    ),
    ErklaertThema(
      id: 'aspen',
      titel: 'Aspen Institute',
      kurz:
          'Nachdenken in den Bergen',
      gruppe: 'Runden',
      titelbild: AktenBild(
        datei: 'erklaert/n_aspen.webp',
        breite: 1216,
        hoehe: 912,
        text:
            'Das Haus des Aspen Institute in Aspen, Colorado.',
        herkunft: 'Bluerasberry, CC BY-SA 4.0',
        url:
            'https://commons.wikimedia.org/wiki/File:Front_of_the_Doerr-Hosie'
            'r_Center_at_the_Aspen_Institute_-_2.JPG',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Wie es entstand',
          '1949 feierte der Unternehmer Walter Paepcke in einem alten '
          'Bergbauort in Colorado den 200. Geburtstag Goethes. Albert '
          'Schweitzer hielt den Festvortrag. Daraus wurde 1950 ein Institut, '
          'in dem Führungskräfte über große Texte sprechen.',
        ),
        AktenAbschnitt(
          'Was es heute macht',
          'Es gibt Ableger in vielen Ländern, in Deutschland seit 1974. '
          'Firmen, Stiftungen und Staaten bezahlen. Das deutsche Institut '
          'lädt Politiker und Journalisten zu vertraulichen Gesprächen ein '
          'und veröffentlicht Berichte.',
          quellen: [
            AktenQuelle(
                'Aspen Institute Deutschland',
                'https://www.aspeninstitute.de/'),
            AktenQuelle(
                'Aspen Institute mit Quellen',
                'https://en.wikipedia.org/wiki/Aspen_Institute'),
          ],
        ),
      ],
    ),
    ErklaertThema(
      id: 'davos',
      titel: 'Davos und das Weltwirtschaftsforum',
      kurz:
          'Jedes Jahr im Januar in den Schweizer Bergen',
      gruppe: 'Runden',
      titelbild: AktenBild(
        datei: 'erklaert/n_wef.webp',
        breite: 500,
        hoehe: 712,
        text:
            'Das Kongresszentrum in Davos im Januar 2005.',
        herkunft: 'World Economic Forum, CC BY-SA 2.0',
        url:
            'https://commons.wikimedia.org/wiki/File:Flickr_-_World_Economic_'
            'Forum_-_Congress_Centre_-_-_World_Economic_Forum_Annual_Meeting_'
            'Davos_2005.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Vom Seminar zum Gipfel',
          '1971 lud Klaus Schwab Firmenchefs zu einem Treffen nach Davos '
          'ein. 1974 kamen erstmals führende Politiker. Seit 1987 heißt die '
          'Veranstaltung Weltwirtschaftsforum. Bezahlt wird sie vor allem '
          'von großen Konzernen, dazu kommen öffentliche Zuschüsse.',
          quellen: [
            AktenQuelle(
                'Weltwirtschaftsforum mit Quellen',
                'https://de.wikipedia.org/wiki/Weltwirtschaftsforum'),
          ],
        ),
        AktenAbschnitt(
          'Worüber gestritten wird',
          'Das Forum wirbt dafür, dass Regierungen, Firmen und Verbände '
          'Probleme gemeinsam lösen. Kritiker sagen: Dann reden Konzerne '
          'dort mit, wo eigentlich gewählte Parlamente entscheiden. Viele '
          'Reden kannst du auf der Seite des Forums ansehen, die Gespräche '
          'am Rand nicht.',
          quellen: [
            AktenQuelle(
                'Seite des Forums',
                'https://www.weforum.org/'),
          ],
        ),
      ],
      stationen: [
        AktenStation(
            '2020',
            'Im Juni stellt das Forum den „Great Reset“ vor.'),
        AktenStation(
            '2025',
            'Im April tritt Gründer Klaus Schwab auch aus dem '
            'Aufsichtsgremium zurück.'),
      ],
      verweise: [
        Verweis('Artikel: Der Great Reset', 'artikel', 'mat_049'),
      ],
    ),
    ErklaertThema(
      id: 'denkfabriken',
      titel: 'Drei Häuser der Außenpolitik',
      kurz:
          'CFR, Chatham House und Trilaterale Kommission',
      gruppe: 'Runden',
      titelbild: AktenBild(
        datei: 'erklaert/n_cfr.webp',
        breite: 1216,
        hoehe: 1216,
        text:
            'Der Council on Foreign Relations in New York.',
        herkunft: 'ajay_suresh, CC BY 4.0',
        url:
            'https://commons.wikimedia.org/wiki/File:Council_on_Foreign_Relat'
            'ions_%2855515337138%29.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'New York',
          'Der Council on Foreign Relations entstand 1921 in New York. Er '
          'gibt die Zeitschrift „Foreign Affairs“ heraus. Viele '
          'Außenminister der USA waren Mitglied. Mehr dazu steht im Artikel.',
          quellen: [
            AktenQuelle(
                'Seite des Council on Foreign Relations',
                'https://www.cfr.org/'),
          ],
        ),
        AktenAbschnitt(
          'London',
          'Das Institut im Chatham House traf sich zum ersten Mal im Juli '
          '1920. Von dort stammt eine Regel aus dem Jahr 1927, die heute auf '
          'vielen Treffen gilt: Du darfst erzählen, was gesagt wurde, aber '
          'nicht, wer es gesagt hat. Das schützt offene Worte. Es verhindert '
          'aber auch, dass jemand später dafür geradestehen muss.',
          quellen: [
            AktenQuelle(
                'Die Regel im Wortlaut',
                'https://www.chathamhouse.org/about-us/chatham-house-rule'),
          ],
          bilder: [
            AktenBild(
              datei: 'erklaert/n_chatham.webp',
              breite: 1216,
              hoehe: 912,
              text:
                  'Chatham House am St James\'s Square in London.',
              herkunft: 'Robert Lamb, CC BY-SA 2.0',
              url:
                  'https://commons.wikimedia.org/wiki/File:View_of_Chatham_Ho'
                  'use_and_the_London_Library_from_St_James%27_Square_-_geogr'
                  'aph.org.uk_-_2928857.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Drei Erdteile an einem Tisch',
          '1973 gründeten David Rockefeller und Zbigniew Brzeziński die '
          'Trilaterale Kommission. Rund 400 Mitglieder kommen aus '
          'Nordamerika, Europa, Asien und dem Pazifikraum. Wer dazugehört, '
          'steht auf der Seite der Kommission.',
          quellen: [
            AktenQuelle(
                'Trilaterale Kommission',
                'https://www.trilateral.org/'),
          ],
        ),
      ],
      verweise: [
        Verweis('Artikel: Council on Foreign Relations', 'artikel', 'mat_027'),
      ],
    ),
    ErklaertThema(
      id: 'atlantikbruecke',
      titel: 'Atlantik-Brücke',
      kurz:
          'Ein Verein zwischen Berlin und Washington',
      gruppe: 'Runden',
      titelbild: AktenBild(
        datei: 'erklaert/n_atlantikbruecke.webp',
        breite: 1080,
        hoehe: 853,
        text:
            'Eine Veranstaltung der Atlantik-Brücke, fotografiert von der '
            'US-Botschaft in Berlin.',
        herkunft: 'US-Botschaft Berlin, gemeinfrei',
        url:
            'https://commons.wikimedia.org/wiki/File:Dr._David_Dei%C3%9Fner_'
            'of_the_Atlantik-Br%C3%BCcke_welcomes_the_guests_(27252885677)'
            '.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Wie sie entstand',
          '1952 gründeten in Hamburg unter anderem der Bankier Eric Warburg, '
          'der Politiker Erik Blumenfeld und Marion Gräfin Dönhoff von der '
          'Zeit den Verein. Den Anstoß gab auch der Amerikaner John McCloy. '
          'Deutsche und Amerikaner sollten sich nach dem Krieg wieder '
          'kennenlernen. Zuerst hieß er Transatlantik-Brücke.',
          quellen: [
            AktenQuelle(
                'Wikipedia: Atlantik-Brücke mit Quellen',
                'https://de.wikipedia.org/wiki/Atlantik-Br%C3%BCcke'),
          ],
        ),
        AktenAbschnitt(
          'Wer dabei ist und wer bezahlt',
          'Rund 800 Menschen aus Banken, Firmen, Politik und Medien gehören '
          'dazu. Der Verein lebt von Beiträgen, einzelne Veranstaltungen '
          'haben auch Banken, Konzerne und das Auswärtige Amt gefördert. '
          'Kritiker stört, dass Journalisten und Politiker dort im selben '
          'Verein sitzen. Der Verein sagt, er wolle das Gespräch zwischen '
          'beiden Ländern fördern.',
          quellen: [
            AktenQuelle(
                'Atlantik-Brücke: Mitglieder',
                'https://www.atlantik-bruecke.org/verein/mitglieder/'),
          ],
        ),
        AktenAbschnitt(
          'Eine Anzeige für 140.000 Dollar',
          'Im Februar 2003 stand der Irakkrieg bevor, und die deutsche '
          'Regierung sagte Nein. Der Verein kaufte eine ganze Seite in der '
          'New York Times und versicherte den USA dort deutsche '
          'Solidarität. Kosten: 140.000 Dollar.',
        ),
      ],
    ),
    ErklaertThema(
      id: 'bohemiangrove',
      titel: 'Bohemian Grove',
      kurz:
          'Zwei Wochen im Wald, unter einer steinernen Eule',
      gruppe: 'Runden',
      titelbild: AktenBild(
        datei: 'erklaert/n_bohemian.webp',
        breite: 1216,
        hoehe: 854,
        text:
            'Links die große, bemooste Eule am See im Bohemian Grove, 2004.',
        herkunft: 'Aarkwilde, CC BY-SA 3.0',
        url:
            'https://commons.wikimedia.org/wiki/File:Owl_Shrine.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Ein Club von Künstlern',
          'Der Bohemian Club entstand 1872 in San Francisco, gegründet von '
          'Journalisten und Künstlern. Bald kamen reiche Geschäftsleute '
          'dazu. Seit 1878 fährt der Club im Sommer in den Wald, 1899 kaufte '
          'er das Gelände unter den Mammutbäumen bei Monte Rio. Mitglied '
          'werden nur Männer, die Wartezeit dauert oft viele Jahre.',
          quellen: [
            AktenQuelle(
                'Wikipedia, englisch: Bohemian Grove',
                'https://en.wikipedia.org/wiki/Bohemian_Grove'),
          ],
          bilder: [
            AktenBild(
              datei: 'erklaert/n_bohemian_2.webp',
              breite: 1216,
              hoehe: 856,
              text:
                  'Gäste im Lager, aus dem Nachlass eines Generals der '
                  'US-Marineinfanterie. Das Jahr ist nicht vermerkt.',
              herkunft: 'USMC Archives, CC BY 2.0',
              url:
                  'https://commons.wikimedia.org/wiki/File:Bohemian_Club,_'
                  'Bohemian_Grove,_California,_n.d._(48299046496).jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Wer dort war',
          'Im September 1942 trafen sich dort Robert Oppenheimer, Ernest '
          'Lawrence und andere, um über den Bau der Atombombe zu beraten. Im '
          'Juli 1950 saßen Dwight Eisenhower und Richard Nixon beim '
          'Mittagessen von Herbert Hoover am selben Tisch. Beide wurden '
          'später Präsident.',
        ),
        AktenAbschnitt(
          'Die Feier vor der Eule',
          'Zu Beginn verbrennen Männer in Kutten vor einer großen Eule eine '
          'Puppe, die für die Sorgen des Alltags steht. „Cremation of Care“ '
          'heißt die Feier. Der Radiomoderator Alex Jones filmte sie 2000 '
          'heimlich und sprach von einem Opferritual. Der Soziologe William '
          'Domhoff, der den Club erforschte, nennt sie ein Spiel, mit dem '
          'die Gäste ihre Pflichten ablegen. Ihn beschäftigt etwas anderes: '
          'wie gut sich mächtige Leute dort kennenlernen.',
          quellen: [
            AktenQuelle(
                'William Domhoff, Universität Santa Cruz, englisch',
                'https://whorulesamerica.ucsc.edu/power/'
                    'bohemian_grove.html'),
          ],
        ),
      ],
    ),
    ErklaertThema(
      id: 'lecercle',
      titel: 'Le Cercle',
      kurz:
          'Eine Runde, die fast niemand kennt',
      gruppe: 'Runden',
      abschnitte: [
        AktenAbschnitt(
          'Wie sie entstand',
          'In den fünfziger Jahren gründeten der frühere französische '
          'Regierungschef Antoine Pinay und der Anwalt Jean Violet einen '
          'Gesprächskreis. Es ging um die Aussöhnung mit Deutschland und um '
          'den Kampf gegen den Kommunismus. Auch Konrad Adenauer und Franz '
          'Josef Strauß gehörten dazu.',
        ),
        AktenAbschnitt(
          'Was man weiß',
          'Der Kreis trifft sich zweimal im Jahr, einmal davon in '
          'Washington. Er hat keine eigene Seite mit Gästelisten. Bekannt '
          'wurde er durch Nachlässe von Teilnehmern und durch Angaben '
          'britischer Abgeordneter, die Reisen melden müssen. Weil so wenig '
          'veröffentlicht ist, bleibt auch vieles offen, was darüber erzählt '
          'wird.',
          quellen: [
            AktenQuelle(
                'Le Cercle mit den Quellen',
                'https://en.wikipedia.org/wiki/Le_Cercle'),
          ],
        ),
      ],
    ),
    ErklaertThema(
      id: 'clubofrome',
      titel: 'Club of Rome',
      kurz:
          'Das Buch, das die Welt aufschreckte',
      gruppe: 'Runden',
      titelbild: AktenBild(
        datei: 'erklaert/n_rom.webp',
        breite: 960,
        hoehe: 720,
        text:
            'Der Palazzo Corsini in Rom, Sitz der Accademia dei Lincei. Bei '
            'dieser Akademie traf sich der Kreis im April 1968 zum ersten '
            'Mal.',
        herkunft: 'Gobbler, CC BY-SA 3.0',
        url:
            'https://commons.wikimedia.org/wiki/File:Roma_Palazzo_Corsini_all'
            'a_Lungara.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Wie er entstand',
          '1968 trafen sich in Rom rund 30 Fachleute auf Einladung des '
          'Italieners Aurelio Peccei und des Schotten Alexander King. 1972 '
          'erschien ihr Bericht „Die Grenzen des Wachstums“. Die '
          'Volkswagenstiftung hatte ihn bezahlt.',
          quellen: [
            AktenQuelle(
                'Club of Rome',
                'https://www.clubofrome.org/'),
          ],
        ),
        AktenAbschnitt(
          'Was darin steht',
          'Ein Computer rechnete durch, was geschieht, wenn Bevölkerung, '
          'Industrie und Verbrauch immer weiterwachsen. Das Ergebnis hieß: '
          'Innerhalb von hundert Jahren stößt die Welt an Grenzen, aber man '
          'kann umsteuern. Ein Weltuntergang im Jahr 2000 steht nicht darin, '
          'obwohl das oft behauptet wird.',
        ),
        AktenAbschnitt(
          'Worum gestritten wird',
          'Kritiker sagen, das Modell habe Erfindungen unterschätzt. Andere '
          'verglichen es Jahrzehnte später mit den echten Zahlen und fanden '
          'erstaunliche Ähnlichkeit. Im Netz heißt es auch, der Club plane '
          'eine Verringerung der Menschheit. Im Bericht geht es um '
          'Geburtenraten und Verbrauch, nicht um Zwang.',
          quellen: [
            AktenQuelle(
                'Die Grenzen des Wachstums',
                'https://de.wikipedia.org/wiki/Die_Grenzen_des_Wachstums'),
          ],
        ),
      ],
    ),
    ErklaertThema(
      id: 'g30',
      titel: 'Group of Thirty',
      kurz:
          'Dreißig Fachleute und das Geld der Welt',
      gruppe: 'Runden',
      titelbild: AktenBild(
        datei: 'erklaert/geld_biz.webp',
        breite: 1144,
        hoehe: 1216,
        text:
            'Der Turm der Bank für Internationalen Zahlungsausgleich am '
            'Bahnhof in Basel.',
        herkunft: 'Wladyslaw Sojka, Freie Kunst Lizenz',
        url:
            'https://commons.wikimedia.org/wiki/File:Basel_-_Bank_f%C3%BCr_in'
            'ternationalen_Zahlungsausgleich2.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Wer dabei ist',
          'Die Gruppe wurde 1978 mit Hilfe der Rockefeller-Stiftung '
          'gegründet. Ihr gehören rund 30 Chefs von Zentralbanken, '
          'Bankvorstände und Professoren an. Namen und Berichte stehen auf '
          'der eigenen Seite.',
          quellen: [
            AktenQuelle(
                'Group of Thirty',
                'https://www.group30.org/'),
          ],
        ),
        AktenAbschnitt(
          'Der Streit um Mario Draghi',
          'Der frühere EZB-Präsident war Mitglied, während er zugleich '
          'Banken beaufsichtigte, deren Leute ebenfalls dort saßen. Die '
          'Europäische Bürgerbeauftragte empfahl 2018, die Mitgliedschaft '
          'ruhen zu lassen. Die EZB lehnte ab.',
          quellen: [
            AktenQuelle(
                'Empfehlung der Europäischen Bürgerbeauftragten',
                'https://www.ombudsman.europa.eu/en/case/en/49139'),
          ],
        ),
      ],
      verweise: [
        Verweis('Was macht eine Zentralbank?', 'erklaert', 'geld/zentralbank'),
      ],
    ),
    ErklaertThema(
      id: 'ford',
      titel: 'Ford-Stiftung',
      kurz:
          'Vom Autogeld zur Weltpolitik',
      gruppe: 'Stiftungen',
      titelbild: AktenBild(
        datei: 'erklaert/n_ford.webp',
        breite: 1216,
        hoehe: 912,
        text:
            'Der Sitz der Ford-Stiftung in New York.',
        herkunft: 'Stakhanov, CC BY 3.0',
        url:
            'https://commons.wikimedia.org/wiki/File:Ford_foundation_building'
            '_1.JPG',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Herkunft des Geldes',
          'Edsel Ford gründete sie 1936 mit 25.000 Dollar. Nach dem Tod von '
          'Vater Henry Ford erbte sie den größten Teil der Firma und wurde '
          'in den fünfziger Jahren zur reichsten Stiftung der Welt. Heute '
          'gehört ihr keine Ford-Aktie mehr.',
          quellen: [
            AktenQuelle(
                'Die eigene Geschichte der Stiftung',
                'https://www.fordfoundation.org/about/about-ford/our-origins/'),
          ],
        ),
        AktenAbschnitt(
          'Was sie tat',
          'Sie bezahlte Universitäten, Kindersendungen, Bürgerrechtler und '
          'die Freie Universität Berlin. In den fünfziger und sechziger '
          'Jahren arbeitete sie auch mit der CIA zusammen, unter anderem '
          'beim Kongress für kulturelle Freiheit.',
          quellen: [
            AktenQuelle(
                'Ford Foundation mit Quellen',
                'https://en.wikipedia.org/wiki/Ford_Foundation'),
          ],
        ),
      ],
    ),
    ErklaertThema(
      id: 'rockefeller',
      titel: 'Rockefeller-Stiftung',
      kurz:
          'Öl, Medizin und Weizen',
      gruppe: 'Stiftungen',
      titelbild: AktenBild(
        datei: 'erklaert/n_rockefeller.webp',
        breite: 903,
        hoehe: 1216,
        text:
            'Das Rockefeller Center in New York, gebaut ab 1931.',
        herkunft: 'David Shankbone, CC BY-SA 3.0',
        url:
            'https://commons.wikimedia.org/wiki/File:GE_Building_by_David_Sha'
            'nkbone.JPG',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Herkunft des Geldes',
          'John D. Rockefeller hatte mit Standard Oil ein Vermögen gemacht. '
          '1911 zerschlug das höchste Gericht seinen Konzern. Zwei Jahre '
          'später gründete er die Stiftung „zum Wohl der Menschheit in der '
          'ganzen Welt“.',
          quellen: [
            AktenQuelle(
                'Die eigene Geschichte der Stiftung',
                'https://www.rockefellerfoundation.org/about-us/our-history/'),
          ],
        ),
        AktenAbschnitt(
          'Zwei Seiten',
          'Sie half beim Kampf gegen Hakenwurm und Gelbfieber und förderte '
          'Getreidesorten, die Millionen Menschen satt machten. Sie bezahlte '
          'aber auch deutsche Institute, an denen in den zwanziger und '
          'dreißiger Jahren Rassenlehre betrieben wurde. Auf ihrer Seite '
          'entschuldigt sich die Stiftung inzwischen für ihren Anteil an der '
          'Eugenik.',
        ),
      ],
      verweise: [
        Verweis('Artikel: Rockefeller und die Medizin', 'artikel', 'mat_033'),
      ],
    ),
    ErklaertThema(
      id: 'bertelsmann',
      titel: 'Bertelsmann-Stiftung',
      kurz:
          'Wenn ein Medienkonzern einer Stiftung gehört',
      gruppe: 'Stiftungen',
      titelbild: AktenBild(
        datei: 'erklaert/n_bertelsmann.webp',
        breite: 1216,
        hoehe: 808,
        text:
            'Der Sitz der Bertelsmann-Stiftung in Gütersloh.',
        herkunft: 'Bertelsmann Stiftung, CC BY-SA 3.0 DE',
        url:
            'https://commons.wikimedia.org/wiki/File:Bertelsmann_Stiftung_200'
            '7-01.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Wie sie entstand',
          'Reinhard Mohn gründete sie 1977. Später übertrug er ihr die '
          'Mehrheit am Kapital des Konzerns. Rund vier Fünftel der Aktien '
          'gehören Stiftungen. Über die Stimmen in der Hauptversammlung '
          'verfügt eine Gesellschaft, in der die Familie Mohn den Ton angibt.',
          quellen: [
            AktenQuelle(
                'Die Stiftung über sich selbst',
                'https://www.bertelsmann-stiftung.de/de/ueber-uns'),
          ],
        ),
        AktenAbschnitt(
          'Was sie tut',
          'Sie veröffentlicht Ranglisten und Studien zu Schule, Pflege, '
          'Krankenhäusern und Europa. Minister greifen Vorschläge gern auf. '
          'Befürworter loben die gute Vorarbeit. Kritiker fragen, warum eine '
          'Stiftung so viel Einfluss hat, die niemand gewählt hat und die '
          'Steuern spart.',
          quellen: [
            AktenQuelle(
                'Bertelsmann-Stiftung mit Kritik und Quellen',
                'https://de.wikipedia.org/wiki/Bertelsmann_Stiftung'),
          ],
        ),
      ],
      verweise: [
        Verweis('Wem gehören die Medien?', 'erklaert', 'netzwerke/medien'),
      ],
    ),
    ErklaertThema(
      id: 'medien',
      titel: 'Wem gehören Zeitungen und Sender?',
      kurz:
          'Eine Übersicht für Deutschland',
      gruppe: 'Medien',
      titelbild: AktenBild(
        datei: 'erklaert/n_springer.webp',
        breite: 1019,
        hoehe: 1216,
        text:
            'Das Axel-Springer-Haus in Berlin.',
        herkunft: 'Johann H. Addicks, CC BY-SA 3.0',
        url:
            'https://commons.wikimedia.org/wiki/File:Berlin_-_Axel-Springer-H'
            'ochhaus.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Fernsehen',
          'ARD und ZDF gehören keiner Person. Sie werden über den '
          'Rundfunkbeitrag bezahlt, Räte mit Vertretern aus Politik, Kirchen '
          'und Verbänden beaufsichtigen sie. RTL, Vox und n-tv gehören zur '
          'RTL Group und damit zu Bertelsmann. ProSieben und Sat.1 '
          'kontrolliert seit September 2025 die Firma MediaForEurope der '
          'Familie Berlusconi. Im Jahr 2024 kamen RTL auf 21,5 und '
          'ProSiebenSat.1 auf 14,2 Prozent der Fernsehzeit.',
          quellen: [
            AktenQuelle(
                'Wissenschaftliche Dienste des Bundestags: Eigentum in der '
                'Medienlandschaft, 2025',
                'https://www.bundestag.de/resource/blob/1122026/WD-1-022-25.p'
                'df'),
            AktenQuelle(
                'Europarat zum Konzentrationsbericht der KEK 2025',
                'https://merlin.obs.coe.int/article/10369'),
          ],
        ),
        AktenAbschnitt(
          'Zeitungen und Zeitschriften',
          '„Bild“ und „Welt“ gehören Axel Springer. Seit April 2025 liegt '
          'der Verlag wieder in der Hand von Friede Springer und Mathias '
          'Döpfner. Beim „Spiegel“ gehört gut die Hälfte den eigenen '
          'Mitarbeitern. Die „Frankfurter Allgemeine“ gehört überwiegend '
          'einer Stiftung, die „taz“ Tausenden Genossen. Die „Süddeutsche '
          'Zeitung“ gehört zur Südwestdeutschen Medienholding, „Focus“ und '
          '„Bunte“ der Familie Burda.',
          bilder: [
            AktenBild(
              datei: 'zeit/spiegel.webp',
              breite: 852,
              hoehe: 1216,
              text:
                  'Am 31. Oktober 1962 fordern Menschen in Hamburg vor dem '
                  'Gefängnis die Freilassung von Rudolf Augstein.',
              herkunft: 'Fritz Peyer, CC BY-SA 4.0',
              url:
                  'https://commons.wikimedia.org/wiki/File:Spiegel-Aff%C3%A4r'
                  'e_Demonstranten_vor_Untersuchungsgef%C3%A4ngnis.jpg',
            ),
          ],
        ),
        AktenAbschnitt(
          'Die Riesen, die keiner kennt',
          'Viele Heimatzeitungen drucken fast denselben überregionalen Teil. '
          'Er kommt vom Redaktionsnetzwerk Deutschland des Madsack-Konzerns '
          'oder von der Ippen-Gruppe. An Madsack ist über eine Holding auch '
          'die SPD beteiligt.',
          quellen: [
            AktenQuelle(
                'Beteiligung von Parteien an Medien, Bundestag',
                'https://www.bundestag.de/resource/blob/880614/WD-10-051-21-p'
                'df.pdf'),
          ],
        ),
        AktenAbschnitt(
          'Selbst nachsehen',
          'Die Kommission zur Ermittlung der Konzentration im Medienbereich, '
          'kurz KEK, führt eine Datenbank. Dort kannst du jeden Sender '
          'eingeben und bis zum letzten Eigentümer verfolgen.',
          quellen: [
            AktenQuelle(
                'Datenbank der KEK',
                'https://www.kek-online.de/medienkonzentration'),
            AktenQuelle(
                'Media Ownership Monitor Deutschland',
                'https://germany.mom-gmr.org/de/'),
          ],
        ),
      ],
      verweise: [
        Verweis('Tonfall der Weltpresse', 'werkzeug', 'materie/medien'),
        Verweis(
            'Artikel: Wer bestimmt, was in der Zeitung steht?',
            'artikel',
            'mat_005'),
      ],
    ),
    ErklaertThema(
      id: 'agenturen',
      titel: 'Woher die Nachrichten kommen',
      kurz:
          'dpa, Reuters, AP und AFP',
      gruppe: 'Medien',
      abschnitte: [
        AktenAbschnitt(
          'Vier Namen unter fast jedem Artikel',
          'Keine Redaktion hat überall eigene Leute. Deshalb kaufen fast '
          'alle bei Nachrichtenagenturen ein. Weltweit sind Reuters, '
          'Associated Press und Agence France-Presse die größten, in '
          'Deutschland die dpa.',
        ),
        AktenAbschnitt(
          'Wem sie gehören',
          'Die dpa gehört rund 170 Verlagen und Sendern, keiner darf zu viel '
          'davon besitzen. Die AP ist ein Zusammenschluss amerikanischer '
          'Zeitungen. Reuters gehört zum kanadischen Konzern Thomson '
          'Reuters. Die AFP ist öffentlich und bekommt einen großen Teil '
          'ihres Geldes vom französischen Staat.',
          quellen: [
            AktenQuelle(
                'dpa: Gesellschafter und Regeln',
                'https://www.dpa.com/de/unternehmen'),
            AktenQuelle(
                'Agence France-Presse mit Quellen',
                'https://de.wikipedia.org/wiki/Agence_France-Presse'),
          ],
        ),
        AktenAbschnitt(
          'Was daraus folgt',
          'Macht eine Agentur einen Fehler, steht er überall. Deshalb ist es '
          'wenig wert, wenn zwanzig Zeitungen dasselbe schreiben. Schau '
          'nach, ob unter den Artikeln zwanzigmal dasselbe Kürzel steht.',
        ),
      ],
      verweise: [
        Verweis(
            'Akte: Wie die Presse gelenkt wurde',
            'akte',
            'massenlenkung/massenlenkung_presse'),
      ],
      frage:
          'Nimm eine Nachricht von heute. Findest du jemanden, der sie '
          'wirklich selbst gesehen hat?',
    ),
    ErklaertThema(
      id: 'hollywood',
      titel: 'Das Pentagon im Kino',
      kurz:
          'Panzer gegen Mitsprache',
      gruppe: 'Medien',
      titelbild: AktenBild(
        datei: 'erklaert/n_hollywood.webp',
        breite: 330,
        hoehe: 206,
        text:
            'Der Schriftzug über Los Angeles warb 1923 für ein Baugebiet.',
        herkunft: 'Thomas Wolf, CC BY-SA 3.0',
        url:
            'https://commons.wikimedia.org/wiki/File:Hollywood_Sign_%28Zuschn'
            'itt%29.jpg',
      ),
      abschnitte: [
        AktenAbschnitt(
          'Der Tausch',
          'Wer in Hollywood echte Flugzeuge, Schiffe oder Soldaten filmen '
          'will, kann sie beim Verteidigungsministerium bekommen. Dafür muss '
          'das Drehbuch vorgelegt werden. Die Regeln dafür sind öffentlich. '
          'Geholfen wird, wenn der Film die Streitkräfte wirklichkeitsnah '
          'zeigt, das Verständnis für sie fördert oder bei der Werbung neuer '
          'Soldaten hilft.',
          quellen: [
            AktenQuelle(
                'Die Vorschrift im Wortlaut, 32 CFR 238',
                'https://www.ecfr.gov/current/title-32/part-238'),
          ],
        ),
        AktenAbschnitt(
          'Wie oft das geschieht',
          'Forscher haben über Auskunftsgesetze Tausende Seiten Akten '
          'bekommen. Darin stehen Änderungswünsche zu Drehbüchern und Listen '
          'mit Hunderten Filmen, von „Top Gun“ bis zu Kochsendungen. Filme, '
          'die ein schlechtes Licht auf das Militär warfen, bekamen oft '
          'keine Hilfe und wurden dann anders gedreht.',
          quellen: [
            AktenQuelle(
                'Akten aus dem Lesesaal des Verteidigungsministeriums',
                'https://www.esd.whs.mil/Records-Declass/FOIA/Reading-Room/Re'
                'ading-Room-List_2/Public_Affairs/'),
          ],
        ),
        AktenAbschnitt(
          'Was das bedeutet',
          'Niemand wird gezwungen, so einen Film zu drehen. Aber wer '
          'mitmacht, bekommt Bilder, die sonst Millionen kosten. So entsteht '
          'eine Auswahl, die im Abspann nur als Dank auftaucht.',
        ),
      ],
      verweise: [
        Verweis(
            'Akte: Edward Bernays',
            'akte',
            'massenlenkung/massenlenkung_bernays'),
        Verweis(
            'Akte: Das Tavistock-Institut',
            'akte',
            'massenlenkung/massenlenkung_tavistock'),
      ],
    ),
  ],
);
