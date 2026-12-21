// Sections of rounds that were told twice in the app, see elitentreffen.dart.

import 'akten_modell.dart';

const rundeBilderberg = <AktenAbschnitt>[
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
        AktenAbschnitt('Orte und Jahre', '1954: Oosterbeek in den Niederlanden, im Hotel De Bilderberg\n\n2022: Washington\n\n2023: Lissabon\n\n2024: Madrid\n\n2025: Stockholm\n\n2026: Washington'),
];

const rundeDavos = <AktenAbschnitt>[
        AktenAbschnitt(
          'Vom Seminar zum Gipfel',
          '1971 lud Klaus Schwab Firmenchefs zu einem Treffen nach Davos '
              'ein. 1974 kamen erstmals führende Politiker. Seit 1987 heißt die '
              'Veranstaltung Weltwirtschaftsforum. Bezahlt wird sie vor allem '
              'von großen Konzernen, dazu kommen öffentliche Zuschüsse.',
          quellen: [
            AktenQuelle('Weltwirtschaftsforum mit Quellen',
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
            AktenQuelle('Seite des Forums', 'https://www.weforum.org/'),
          ],
        ),
        AktenAbschnitt('Orte und Jahre', '2020: Im Juni stellt das Forum den „Great Reset“ vor.\n\n2025: Im April tritt Gründer Klaus Schwab auch aus dem Aufsichtsgremium zurück.'),
];

const rundeBohemiangrove = <AktenAbschnitt>[
        AktenAbschnitt(
          'Ein Club von Künstlern',
          'Der Bohemian Club entstand 1872 in San Francisco, gegründet von '
              'Journalisten und Künstlern. Bald kamen reiche Geschäftsleute '
              'dazu. Seit 1878 fährt der Club im Sommer in den Wald, 1899 kaufte '
              'er das Gelände unter den Mammutbäumen bei Monte Rio. Mitglied '
              'werden nur Männer, die Wartezeit dauert oft viele Jahre.',
          quellen: [
            AktenQuelle('Wikipedia, englisch: Bohemian Grove',
                'https://en.wikipedia.org/wiki/Bohemian_Grove'),
          ],
          bilder: [
            AktenBild(
              datei: 'erklaert/n_bohemian_2.webp',
              breite: 1216,
              hoehe: 856,
              text: 'Gäste im Lager, aus dem Nachlass eines Generals der '
                  'US-Marineinfanterie. Das Jahr ist nicht vermerkt.',
              herkunft: 'USMC Archives, CC BY 2.0',
              url: 'https://commons.wikimedia.org/wiki/File:Bohemian_Club,_'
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
];

const rundeLecercle = <AktenAbschnitt>[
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
            AktenQuelle('Le Cercle mit den Quellen',
                'https://en.wikipedia.org/wiki/Le_Cercle'),
          ],
        ),
];
