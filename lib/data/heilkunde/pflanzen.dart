// Healing plants: how to recognise them, what they are used for and what
// to watch out for. Photos from Wikimedia Commons.

import '../akten/akten_modell.dart';
import 'heilkunde_modell.dart';

const List<HeilPflanze> heilPflanzen = [
  HeilPflanze(
    id: 'ackerschachtelhalm',
    name: 'Ackerschachtelhalm',
    lat: 'Equisetum arvense',
    weitere: ['Zinnkraut', 'Katzenwedel', 'Scheuerkraut', 'Pfannenputzer'],
    familie: 'Schachtelhalmgewächse',
    erkennen:
        'Im zeitigen Frühling kommen zuerst blassbraune Triebe mit einem Zapfen an der Spitze. Danach wachsen die grünen Sommertriebe, 10 bis 50 Zentimeter hoch, die wie kleine Tannenbäume aussehen. Stängel und Äste sind gerippt, rau und lassen sich an den Gliedern auseinanderziehen. Blüten oder Duft gibt es keine.',
    ort: 'Er wächst auf Äckern, an Wegrändern, Bahndämmen und Böschungen.',
    monate: [5, 6, 7],
    teile: 'Grüne Sommertriebe',
    schutz:
        'Wenn du die Arten nicht ganz sicher unterscheiden kannst, nimm das Kraut aus der Apotheke.',
    doppel: [
      Doppelgaenger('Sumpf-Schachtelhalm', 'Equisetum palustre',
          'Er steht auf nassen Wiesen. Bei ihm ist das unterste Glied der Seitenäste kürzer als die Scheide am Stängel, beim Ackerschachtelhalm ist es deutlich länger. Sammle niemals auf feuchtem, sumpfigem Boden.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_equisetum_palustre.webp',
              breite: 900,
              hoehe: 1200,
              text: 'Sumpf-Schachtelhalm, Equisetum palustre, giftig',
              herkunft: 'Kieran Roy Powell, CC BY 4.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Equisetum_palustre_Trefdraeth_2025.jpg'))
    ],
    nutzen:
        'Lange vor den Blumen gab es baumhohe Verwandte des Schachtelhalms, aus ihren Wäldern entstand ein Teil unserer Steinkohle. Weil viel Kieselsäure in ihm steckt, scheuerten Hausfrauen damit ihr Zinngeschirr blank, so kam der Name Zinnkraut zustande. Pfarrer Sebastian Kneipp machte ihn als Heilkraut wieder bekannt. Traditionell trinkt man ihn zur Durchspülung der Harnwege. Äußerlich nutzt man Umschläge und Bäder bei kleinen, oberflächlichen Wunden.',
    zubereitung:
        'Koche zwei Teelöffel getrocknetes Kraut in einem Viertelliter Wasser etwa fünf Minuten leise und lass es dann noch 10 bis 15 Minuten ziehen. Trinke den Tee über den Tag verteilt und nimm reichlich Wasser dazu. Abgekühlt eignet sich der Sud auch für Umschläge.',
    achtung:
        'Verzichte darauf, wenn du wegen Herz oder Nieren wenig trinken sollst oder Wassereinlagerungen hast. Innerlich nicht für Kinder unter zwölf Jahren, nicht in Schwangerschaft und Stillzeit ohne Rücksprache. Frage bei Entwässerungsmitteln nach. Trinke ihn nicht dauerhaft. Beschwerden über eine Woche, Fieber oder Blut im Urin gehören zum Arzt.',
    fachleute:
        'Schachtelhalmkraut ist von der Europäischen Arzneimittel-Agentur als traditionelles pflanzliches Arzneimittel zur Durchspülung bei leichten Harnwegsbeschwerden und äußerlich bei oberflächlichen Wunden eingestuft.',
    hilft: ['blase', 'wunden', 'haut'],
    jahr:
        'Ab Mai sammelst du die grünen Triebe an trockenen Stellen, und im Garten spritzen viele einen Sud davon auf Rosen und Tomaten.',
    bild: AktenBild(
        datei: 'heilkunde/ackerschachtelhalm.webp',
        breite: 960,
        hoehe: 720,
        text: 'Ackerschachtelhalm, Equisetum arvense',
        herkunft: 'MPF, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Equisetum_arvense_foliage.jpg'),
  ),
  HeilPflanze(
    id: 'aloe',
    name: 'Aloe vera',
    lat: 'Aloe vera',
    weitere: ['Echte Aloe', 'Wüstenlilie', 'Curaçao-Aloe'],
    familie: 'Affodillgewächse',
    erkennen:
        'Aus einer Rosette wachsen dicke, graugrüne Blätter, die nach oben spitz zulaufen und am Rand kleine, weiche Zähne tragen. Beim Aufschneiden siehst du klares, glibberiges Gel. Direkt unter der Haut fließt ein gelblicher, bitterer Saft. Ältere Pflanzen treiben einen hohen Stiel mit gelben Röhrenblüten.',
    ort:
        'Sie stammt wohl von der Arabischen Halbinsel, wächst heute in vielen warmen Ländern und steht bei uns auf der hellen Fensterbank.',
    monate: [],
    teile: 'Klares Gel aus dem Inneren der Blätter',
    schutz:
        'Ernte nur von einer sicher bestimmten Aloe vera aus eigenem Topf oder nimm fertiges Gel.',
    doppel: [
      Doppelgaenger('Amerikanische Agave', 'Agave americana',
          'Agavenblätter sind hart und faserig und enden in einem starken, dunklen Stachel. Ihr Saft kann die Haut heftig reizen.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_agave_americana.webp',
              breite: 900,
              hoehe: 1200,
              text: 'Amerikanische Agave, Agave americana, giftig',
              herkunft: 'Kolforn, CC BY-SA 4.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:14_November_2016,_Century_plant_or_Maguey_(Agave_Americana),_Mosqueira.JPG')),
      Doppelgaenger('Andere Aloe-Arten', 'Aloe spp.',
          'Viele Zierarten haben rote Blüten, gefleckte Blätter oder einen Stamm. Manche sind giftig und gehören nicht auf Haut oder in den Mund.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_aloe_spp_.webp',
              breite: 960,
              hoehe: 897,
              text: 'Andere Aloe-Arten, Aloe spp., giftig',
              herkunft: 'Diego Delso, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Aloe_hybrid,_jard%C3%ADn_del_molino,_Sierra_de_San_Felipe,_Set%C3%BAbal,_Portugal,_2012-05-11,_DD_01.jpg'))
    ],
    nutzen:
        'Im alten Ägypten kannte man Aloe bereits, der Papyrus Ebers nennt sie in mehreren Rezepten. Im Mittelmeerraum und in Arabien war sie ein begehrtes Handelsgut. Das klare Gel wird traditionell zum Kühlen bei leichtem Sonnenbrand, trockener Haut und kleinen, oberflächlichen Reizungen genutzt. Davon streng zu unterscheiden ist der gelbe Saft unter der Blatthaut, denn er ist ein sehr starkes Abführmittel.',
    zubereitung:
        'Schneide ein äußeres Blatt ab und stelle es etwa eine halbe Stunde aufrecht hin, bis der gelbe Saft abgelaufen ist. Dann schälst du es, spülst das klare Gel ab und streichst es dünn auf unverletzte, gereizte Haut. Teste es vorher in der Armbeuge.',
    achtung:
        'Iss das Blatt nicht. Der gelbe Saft kann starke Krämpfe und Salzverlust auslösen und ist in Schwangerschaft, Stillzeit und für Kinder unter zwölf Jahren verboten. Er verträgt sich nicht mit Herzmitteln und Entwässerungstabletten. Das Gel nicht auf tiefe Wunden geben. Verbrennungen mit Blasen gehören ärztlich versorgt. Allergien sind möglich.',
    fachleute:
        'Das HMPC erkennt den getrockneten Saft der Blätter nur als Arznei zur kurzen Behandlung gelegentlicher Verstopfung bei Erwachsenen und Jugendlichen ab zwölf an. Das gilt nicht für das Gel.',
    hilft: ['haut'],
    jahr:
        'Topfe sie im Frühjahr um, kühle im Sommer mit dem Gel sonnenwarme Haut und gieße im Winter nur sehr selten.',
    bild: AktenBild(
        datei: 'heilkunde/aloe.webp',
        breite: 960,
        hoehe: 638,
        text: 'Aloe vera, Aloe vera',
        herkunft: 'Wouter Hagens, gemeinfrei, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Aloe_vera_A.jpg'),
  ),
  HeilPflanze(
    id: 'anis',
    name: 'Anis',
    lat: 'Pimpinella anisum',
    weitere: ['Süßer Kümmel', 'Brotsame', 'Runder Fenchel'],
    familie: 'Doldenblütler',
    erkennen:
        'Die einjährige Pflanze wird etwa 30 bis 60 Zentimeter hoch und ist fein behaart. Unten trägt sie rundliche, gezähnte Blätter, weiter oben werden sie immer feiner geteilt. Die kleinen, weißen Blüten stehen in lockeren Dolden. Ihre graugrünen, eiförmigen Früchte duften und schmecken süß und würzig.',
    ort:
        'Anis stammt aus dem östlichen Mittelmeerraum und wächst bei uns nur im warmen Garten.',
    monate: [],
    teile: 'Reife Früchte',
    schutz:
        'Kaufe ihn als Gewürz oder in der Apotheke oder säe ihn selbst, wild solltest du ihn nie suchen.',
    doppel: [
      Doppelgaenger('Gefleckter Schierling', 'Conium maculatum',
          'Seine Früchte sehen ähnlich aus, haben aber wellige Rippen und riechen nach Mäuseharn. Die ganze Pflanze ist tödlich giftig.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_conium_maculatum.webp',
              breite: 800,
              hoehe: 1200,
              text: 'Gefleckter Schierling, Conium maculatum, giftig',
              herkunft:
                  'Eric Coombs, Oregon Department of Agriculture, Bugwood.org, CC BY 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Conium_maculatum_5435831.jpg')),
      Doppelgaenger('Hundspetersilie', 'Aethusa cynapium',
          'Unter ihren weißen Döldchen hängen lange, schmale Hüllblätter nach unten, und sie riecht unangenehm statt süß.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_aethusa_cynapium.webp',
              breite: 712,
              hoehe: 950,
              text: 'Hundspetersilie, Aethusa cynapium, giftig',
              herkunft: 'H. Zell, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Aethusa_cynapium_001.JPG'))
    ],
    nutzen:
        'Im alten Rom reichte man nach großen Festessen gern ein Gebäck mit Anis, damit der volle Bauch zur Ruhe kam. Später stand Anis auf der Liste der Pflanzen, die Karl der Große in seinen Gütern haben wollte. Traditionell trinkt man den Tee bei Völlegefühl und Blähungen. Bei Erkältungshusten soll er helfen, festsitzenden Schleim zu lösen. In Plätzchen, Brot und Bonbons begegnet er uns bis heute.',
    zubereitung:
        'Zerstoße einen knappen Teelöffel Früchte frisch im Mörser und gieße 150 Milliliter heißes Wasser darauf. Lass den Tee zugedeckt 10 bis 15 Minuten ziehen und seihe ihn ab. Gut schmeckt die Mischung aus gleichen Teilen Anis, Fenchel und Kümmel.',
    achtung:
        'Menschen mit einer Allergie gegen Anis, Sellerie, Kümmel oder Fenchel meiden ihn. Als Arznei ist er ab zwölf Jahren und für höchstens zwei Wochen gedacht. In Schwangerschaft und Stillzeit trinkst du ihn nicht ohne Rücksprache. Verwechsle ihn nicht mit Sternanis, der eine ganz andere Pflanze ist.',
    fachleute:
        'Anisfrüchte sind von der Europäischen Arzneimittel-Agentur als traditionelles pflanzliches Arzneimittel bei leichten Verdauungsbeschwerden mit Blähungen und als Schleimlöser bei Erkältungshusten eingestuft.',
    hilft: ['verdauung', 'magen', 'husten', 'erkaeltung'],
    jahr:
        'Ab April säst du Anis an einen warmen Platz, erntest im August oder September und würzt damit im Advent deine Plätzchen.',
    bild: AktenBild(
        datei: 'heilkunde/anis.webp',
        breite: 960,
        hoehe: 640,
        text: 'Anis, Pimpinella anisum',
        herkunft: 'Metin GÜLEŞCİ, CC BY 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Anason_%C3%87i%C3%A7e%C4%9Fi.jpg'),
  ),
  HeilPflanze(
    id: 'arnika',
    name: 'Arnika',
    lat: 'Arnica montana',
    weitere: ['Bergwohlverleih', 'Wolfsblume', 'Fallkraut', 'Wundkraut'],
    familie: 'Korbblütler',
    erkennen:
        'Aus einer flachen Rosette mit ganzrandigen, behaarten Blättern steigt ein Stängel von 20 bis 50 Zentimetern. Daran sitzen höchstens ein bis drei Paar kleine, gegenüberstehende Blätter. Oben leuchtet meist eine einzelne, dottergelbe bis orange Blüte, deren Zungen oft etwas zerzaust wirken. Sie duftet würzig.',
    ort: 'Sie wächst auf mageren, sauren Bergwiesen und Heiden ohne Dünger.',
    monate: [],
    teile: 'Blüten, nur aus Anbau oder Apotheke',
    schutz:
        'Arnika ist in Deutschland besonders geschützt, lass sie unbedingt stehen und kaufe fertige Zubereitungen in der Apotheke.',
    doppel: [
      Doppelgaenger('Jakobs-Greiskraut', 'Jacobaea vulgaris',
          'Es trägt viele kleine, gelbe Köpfchen an einem verzweigten Stängel, und die zerschlitzten Blätter stehen versetzt. Es schädigt die Leber. Arnika hat nur wenige große Blüten und gegenüberstehende Blätter.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_jacobaea_vulgaris.webp',
              breite: 798,
              hoehe: 1200,
              text: 'Jakobs-Greiskraut, Jacobaea vulgaris, giftig',
              herkunft: 'Christian Fischer, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:SenecioJacobaeaJacobaea.jpg')),
      Doppelgaenger('Weidenblättriges Ochsenauge', 'Buphthalmum salicifolium',
          'Seine schmalen Blätter stehen versetzt am ganzen Stängel, und eine Rosette am Boden fehlt zur Blüte. Es wächst gern auf kalkreichen Hängen, die Arnika meidet.'),
      Doppelgaenger('Gämswurz', 'Doronicum grandiflorum',
          'Sie hat breite, gezähnte Blätter, die versetzt stehen, und wächst im Geröll des Hochgebirges.')
    ],
    nutzen:
        'Bergbauern und Hirten griffen nach einem Sturz gern zur Arnika, darum heißt sie auch Fallkraut. Im 18. Jahrhundert wurde sie in ganz Deutschland berühmt. Traditionell nutzt man Salben, Gele und verdünnte Tinkturen aus den Blüten bei blauen Flecken, Verstauchungen und Muskelkater. Immer geschieht das nur von außen, denn eingenommen ist die Pflanze giftig. Weil Bergwiesen verschwinden, ist sie selten geworden und braucht unseren Schutz.',
    zubereitung:
        'Trage eine fertige Salbe oder ein Gel aus der Apotheke dünn auf die unverletzte Haut auf und massiere sie sanft ein. Für einen kühlen Umschlag verdünnst du gekaufte Arnikatinktur mit Wasser, genau wie es in der Packungsbeilage steht.',
    achtung:
        'Arnika nie einnehmen und nie auf offene Wunden, Schleimhäute oder in die Augen bringen. Innerlich drohen Vergiftungen mit Herzbeschwerden. Bei einer Allergie gegen Korbblütler ist sie tabu, und längere Anwendung kann Ausschlag mit Bläschen auslösen. Nicht für Kinder unter zwölf Jahren, in Schwangerschaft und Stillzeit nur nach Rücksprache. Nach drei bis vier Tagen ohne Besserung zum Arzt.',
    fachleute:
        'Arnikablüten sind von der Europäischen Arzneimittel-Agentur als traditionelles pflanzliches Arzneimittel zur äußerlichen Anwendung bei blauen Flecken, Verstauchungen und örtlichen Muskelschmerzen eingestuft.',
    hilft: ['gelenke'],
    jahr:
        'Im Juni und Juli kannst du blühende Arnikawiesen im Mittelgebirge besuchen, fotografieren und stehen lassen.',
    bild: AktenBild(
        datei: 'heilkunde/arnika.webp',
        breite: 900,
        hoehe: 1200,
        text: 'Arnika, Arnica montana',
        herkunft: 'Hans Hillewaert, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Arnica_montana_(flower).jpg'),
  ),
  HeilPflanze(
    id: 'baldrian',
    name: 'Baldrian',
    lat: 'Valeriana officinalis',
    weitere: ['Echter Baldrian', 'Katzenkraut', 'Augenwurzel'],
    familie: 'Geißblattgewächse',
    erkennen:
        'Auf einem hohlen, gefurchten Stängel von bis zu anderthalb Metern Höhe stehen viele kleine, weißrosa Blüten in schirmartigen Ständen. Die Blätter sind gefiedert und sitzen sich paarweise gegenüber. Die Blüten duften süßlich. Erst beim Trocknen entwickelt die Wurzel ihren strengen Geruch, der Katzen anzieht.',
    ort:
        'Du findest ihn auf feuchten Wiesen, an Bachufern und in lichten Auwäldern.',
    monate: [9, 10],
    teile: 'Wurzel',
    schutz:
        'Beim Graben stirbt die Pflanze, deshalb nimm lieber Baldrian aus dem Garten oder der Apotheke.',
    doppel: [
      Doppelgaenger('Wasserschierling', 'Cicuta virosa',
          'Er steht ebenfalls am Wasser, hat aber wechselständige Blätter, rein weiße Dolden und einen knolligen, innen in Kammern geteilten Wurzelstock. Er ist tödlich giftig, grabe am Ufer also nie eine Wurzel aus, die du nicht sicher kennst.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_cicuta_virosa.webp',
              breite: 960,
              hoehe: 640,
              text: 'Wasserschierling, Cicuta virosa, giftig',
              herkunft:
                  'Krzysztof Ziarnek, Kenraiz, CC BY-SA 4.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Cicuta_virosa_kz08.jpg')),
      Doppelgaenger('Wasserdost', 'Eupatorium cannabinum',
          'Seine Blätter sind handförmig geteilt wie beim Hanf, und die rosa Blüten stehen in dichten, flauschigen Köpfchen.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_eupatorium_cannabinum.webp',
              breite: 883,
              hoehe: 1200,
              text: 'Wasserdost, Eupatorium cannabinum, giftig',
              herkunft: 'Svdmolen, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Eupatorium_cannabinum_(xndr).jpg'))
    ],
    nutzen:
        'Sein lateinischer Name hängt vermutlich mit „valere“ zusammen, was gesund und kräftig sein heißt. Schon griechische und römische Ärzte kannten Baldrian, damals allerdings für ganz andere Zwecke. Als Mittel zur Beruhigung wurde er erst ab dem 18. Jahrhundert richtig bekannt. Traditionell nutzt man die Wurzel heute bei nervöser Anspannung und wenn das Einschlafen schwerfällt. Oft kommt sie zusammen mit Hopfen und Melisse in eine Mischung. Bis du etwas spürst, können zwei Wochen vergehen.',
    zubereitung:
        'Übergieße einen Teelöffel zerkleinerte, getrocknete Wurzel mit 150 Millilitern heißem Wasser und lass sie zugedeckt 10 bis 15 Minuten ziehen. Trinke eine Tasse eine halbe bis eine Stunde vor dem Schlafengehen. Wem der Geschmack zu streng ist, der greift zu Dragees aus der Apotheke.',
    achtung:
        'Baldrian kann müde machen, fahre danach nicht Auto und bediene keine Maschinen. Kombiniere ihn nicht mit Schlafmitteln, Beruhigungsmitteln oder Alkohol. Für Kinder unter zwölf Jahren sowie in Schwangerschaft und Stillzeit wird er nicht empfohlen. Dauern Schlafprobleme länger als vier Wochen, lass die Ursache ärztlich klären.',
    fachleute:
        'Bestimmte Extrakte aus Baldrianwurzel sind bei der Europäischen Arzneimittel-Agentur bei leichter nervöser Anspannung und Schlafstörungen medizinisch anerkannt. Andere Zubereitungen wie Tee gelten als traditionelle Anwendung.',
    hilft: ['schlaf', 'unruhe'],
    jahr:
        'Im Frühsommer erfreust du dich am Duft der Blüten, und im Herbst erntest du die Wurzel zweijähriger Gartenpflanzen.',
    bild: AktenBild(
        datei: 'heilkunde/baldrian.webp',
        breite: 857,
        hoehe: 1200,
        text: 'Baldrian, Valeriana officinalis',
        herkunft: 'Ivar Leidus, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Valeriana_officinalis_-_Niitv%C3%A4lja.jpg'),
  ),
  HeilPflanze(
    id: 'baerlauch',
    name: 'Bärlauch',
    lat: 'Allium ursinum',
    weitere: ['Waldknoblauch', 'Hexenzwiebel', 'Wilder Knoblauch', 'Ramsen'],
    familie: 'Amaryllisgewächse',
    erkennen:
        'Jedes Blatt wächst einzeln an einem eigenen, dünnen Stiel aus dem Boden. Es ist weich, oben glänzend und auf der Unterseite matt. Im April und Mai stehen weiße, sternförmige Blüten in einer lockeren Kugel. Die Pflanze bildet im Wald große Teppiche und riecht deutlich nach Knoblauch.',
    ort:
        'Er wächst in feuchten Laubwäldern und Auen, vor allem auf kalkreichem Boden.',
    monate: [3, 4, 5],
    teile: 'Blätter vor der Blüte, Blüten, Knospen',
    schutz:
        'Pflücke nur eine kleine Menge für dich selbst, nie in Naturschutzgebieten, und lass die Zwiebeln im Boden.',
    doppel: [
      Doppelgaenger('Maiglöckchen', 'Convallaria majalis',
          'Zwei Blätter sitzen gemeinsam an einem Stängel und umfassen sich, die Unterseite glänzt, und sie riechen nicht nach Knoblauch. Das Gift wirkt auf das Herz und kann tödlich sein.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_convallaria_majalis.webp',
              breite: 854,
              hoehe: 1200,
              text: 'Maiglöckchen, Convallaria majalis, giftig',
              herkunft: 'Agnes Monkelbaan, CC BY-SA 4.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Lelietje-van-dalen_of_meiklokje_(Convallaria_majalis)._14-05-2021_(actm.)_01.jpg')),
      Doppelgaenger('Herbstzeitlose', 'Colchicum autumnale',
          'Ihre steifen, glänzenden Blätter kommen ohne Stiel zu mehreren aus einer Stelle, oft mit einer grünen Samenkapsel in der Mitte. Sie riecht nicht nach Knoblauch. Schon wenige Blätter können tödlich sein, und die ersten Beschwerden kommen erst nach Stunden.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_colchicum_autumnale.webp',
              breite: 960,
              hoehe: 771,
              text: 'Herbstzeitlose, Colchicum autumnale, giftig',
              herkunft: 'Wolfgang Moroder, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Colchicum_autumnale_Pilat.jpg')),
      Doppelgaenger('Gefleckter Aronstab', 'Arum maculatum',
          'Seine jungen Blätter wachsen oft mitten im Bärlauch. Sie werden pfeilförmig, haben netzartig verzweigte Adern statt gerader Längsadern und brennen stark im Mund.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_arum_maculatum.webp',
              breite: 960,
              hoehe: 720,
              text: 'Gefleckter Aronstab, Arum maculatum, giftig',
              herkunft:
                  'Hans-Martin Scheibner, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Aronstab_(Arum_maculatum),_Bl%C3%BCte_-_Photo_29.04.2012_-_hms(1).jpg'))
    ],
    nutzen:
        'Nach dem Winterschlaf sollen Bären sich am Bärlauch satt gefressen haben, so erklärt man sich seinen Namen. Für die Menschen war er nach langen Wintern ebenfalls das erste frische Grün. Traditionell nutzt man ihn ähnlich wie Knoblauch, um die Verdauung anzuregen und etwas für Herz und Gefäße zu tun. Beliebt ist er auch in Kuren im Frühling. Getrocknet verliert er fast seinen ganzen Geschmack, frisch ist er am besten.',
    zubereitung:
        'Pflücke jedes Blatt einzeln und schau es dir genau an, nie ganze Büschel auf einmal. Wasche die Blätter gründlich, schneide sie fein und gib sie roh über Quark, Nudeln oder Suppe. Mit Öl, Nüssen und Salz wird daraus ein Pesto, das im Kühlschrank einige Tage hält.',
    achtung:
        'Der Geruch allein schützt nicht, denn nach dem ersten Blatt riechen auch deine Finger nach Knoblauch. Im Zweifel stehen lassen. Große Mengen können Magen und Darm reizen, bei Blutverdünnern fragst du nach, ebenso zu größeren Mengen in Schwangerschaft und Stillzeit und bei Kindern. Nach einer möglichen Verwechslung rufe sofort 112 oder den Giftnotruf an, auch ohne Beschwerden.',
    fachleute: '',
    hilft: ['verdauung', 'kreislauf'],
    jahr:
        'Im März und April pflückst du die jungen Blätter, im Mai legst du Knospen in Essig ein, und im Juni zieht sich die Pflanze in den Boden zurück.',
    bild: AktenBild(
        datei: 'heilkunde/baerlauch.webp',
        breite: 960,
        hoehe: 643,
        text: 'Bärlauch, Allium ursinum',
        herkunft: 'Natalie-S, CC BY-SA 4.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Wild_Garlic.jpg'),
  ),
  HeilPflanze(
    id: 'basilikum',
    name: 'Basilikum',
    lat: 'Ocimum basilicum',
    weitere: ['Königskraut', 'Basilienkraut', 'Suppenbasil'],
    familie: 'Lippenblütler',
    erkennen:
        'Basilikum ist ein einjähriges, weiches Kraut von zwanzig bis fünfzig Zentimetern Höhe. Die Blätter sind eiförmig, glatt, glänzend und leicht nach oben gewölbt. An den Triebspitzen stehen weiße bis zartrosa Lippenblüten in kleinen Stockwerken übereinander. Der süße, pfeffrige Duft mit einer Spur Nelke ist kaum zu verwechseln.',
    ort:
        'Ursprünglich kommt es aus den warmen Teilen Asiens und Afrikas, hier wächst es auf der hellen Fensterbank oder im Gewächshaus.',
    monate: [],
    teile: 'Frische Blätter',
    schutz: '',
    doppel: [],
    nutzen:
        'Sein Name stammt vom griechischen Wort für König, und so wurde es vielerorts auch behandelt. In Indien ist eine nahe Verwandte, das Tulsi, eine heilige Pflanze, die vor vielen Häusern steht. Die europäische Volksheilkunde nutzt Basilikum traditionell bei Völlegefühl und Blähungen und um den Appetit zu wecken. Am meisten hast du davon, wenn du es frisch isst, etwa auf Tomaten oder als grüne Soße mit Öl und Nüssen.',
    zubereitung:
        'Gib einen Teelöffel frische, zerzupfte Blätter in eine Tasse, gieße heißes Wasser darüber und lass alles fünf bis zehn Minuten ziehen. Trink den Tee nach dem Essen. In warmen Gerichten kommen die Blätter erst ganz am Schluss dazu, sonst geht ihr Aroma verloren.',
    achtung:
        'Als Gewürz ist Basilikum gut verträglich. Tee in größeren Mengen oder über lange Zeit ist nicht ratsam, weil die Pflanze Estragol enthält. Das gilt besonders für Schwangere, Stillende und kleine Kinder. Das ätherische Öl gehört nicht zur Selbstbehandlung. Vorsicht bei Allergie gegen Lippenblütler.',
    fachleute: '',
    hilft: ['verdauung', 'magen'],
    jahr:
        'Säe im April auf der Fensterbank, stelle die Pflanze ab Ende Mai nach draußen und friere im Spätsommer Blätter mit etwas Öl ein.',
    bild: AktenBild(
        datei: 'heilkunde/basilikum.webp',
        breite: 960,
        hoehe: 640,
        text: 'Basilikum, Ocimum basilicum',
        herkunft: 'David J. Stang, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Ocimum_basilicum_8zz.jpg'),
  ),
  HeilPflanze(
    id: 'beifuss',
    name: 'Beifuß',
    lat: 'Artemisia vulgaris',
    weitere: [
      'Gewöhnlicher Beifuß',
      'Gänsekraut',
      'Machtwurz',
      'Sonnwendgürtel'
    ],
    familie: 'Korbblütler',
    erkennen:
        'Beifuß schießt mit festen, oft rötlichen Stängeln bis über anderthalb Meter in die Höhe. Seine Blätter sind fiederteilig mit spitzen Zipfeln, oben dunkelgrün und fast kahl, unten weißfilzig. In langen Rispen stehen ab Juli winzige, graugelbe Blütenköpfchen. Der Geruch ist herb und würzig.',
    ort:
        'An Wegrändern, Bahndämmen, Ufern und auf Schuttplätzen gehört er zu den häufigsten Wildpflanzen.',
    monate: [7, 8],
    teile: 'Triebspitzen mit geschlossenen Knospen',
    schutz:
        'Sammle nicht an viel befahrenen Straßen, weil sich dort Schadstoffe auf den Pflanzen ablagern.',
    doppel: [
      Doppelgaenger('Blauer Eisenhut', 'Aconitum napellus',
          'Vor der Blüte sehen sich die geteilten Blätter ähnlich. Beim Eisenhut sind sie unten grün und glatt statt weißfilzig, sie duften nicht, und schon Berühren kann gefährlich sein.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_aconitum_napellus.webp',
              breite: 877,
              hoehe: 1200,
              text: 'Blauer Eisenhut, Aconitum napellus, giftig',
              herkunft: 'Axel Tschentscher, CC BY-SA 4.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Aconitum_napellus_2019-08-31_14-48.jpg')),
      Doppelgaenger('Beifuß-Ambrosie', 'Ambrosia artemisiifolia',
          'Ihre Blätter sind auf beiden Seiten grün, und der Stängel ist rundum behaart. Die Pollen lösen sehr starke Allergien aus.')
    ],
    nutzen:
        'Ein angelsächsischer Kräutersegen aus dem frühen Mittelalter nennt den Beifuß als erstes von neun heiligen Kräutern. Zur Sommersonnenwende trugen die Menschen Gürtel aus Beifuß und warfen sie ins Feuer, um Krankheit loszuwerden. Die Volksheilkunde nutzt ihn bei schwerer Verdauung und in der Frauenheilkunde. Bis heute würzt er Gans und Ente, denn seine Bitterstoffe sollen fettes Essen bekömmlicher machen. In China wird mit verwandtem Beifußkraut die Haut erwärmt.',
    zubereitung:
        'Reibe für einen Braten einen Teelöffel getrocknete Knospen in die Soße oder koche einen Zweig mit. Für Tee übergießt du einen knappen Teelöffel mit einer Tasse heißem Wasser, lässt ihn fünf Minuten ziehen und trinkst ihn nach dem Essen.',
    achtung:
        'In der Schwangerschaft ist Beifuß tabu, weil er Wehen fördern könnte. Auch in der Stillzeit und für Kinder ist der Tee nicht geeignet. Wer auf Beifußpollen, Sellerie, Kamille oder andere Korbblütler allergisch ist, meidet ihn ganz. Trink den Tee nur kurze Zeit und in kleinen Mengen.',
    fachleute: '',
    hilft: ['verdauung', 'frauen'],
    jahr:
        'Schneide im Juli und August Triebspitzen mit geschlossenen Knospen und hebe sie getrocknet für den Festbraten im Dezember auf.',
    bild: AktenBild(
        datei: 'heilkunde/beifuss.webp',
        breite: 770,
        hoehe: 1200,
        text: 'Beifuß, Artemisia vulgaris',
        herkunft: 'Christian Fischer, CC BY-SA 3.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:ArtemisiaVulgaris.jpg'),
  ),
  HeilPflanze(
    id: 'beinwell',
    name: 'Beinwell',
    lat: 'Symphytum officinale',
    weitere: ['Comfrey', 'Wallwurz', 'Schwarzwurz', 'Schmerzwurz'],
    familie: 'Raublattgewächse',
    erkennen:
        'Rau und borstig fühlen sich alle Teile dieser kräftigen, 50 bis 120 Zentimeter hohen Staude an. Die großen, länglichen Blätter laufen mit ihrem Rand am Stängel herab. Von Mai bis August hängen violette oder cremeweiße Glöckchen in eingerollten Büscheln. Die Wurzel ist außen schwarz, innen weiß und schleimig.',
    ort: 'Er steht auf feuchten Wiesen, an Gräben, Bächen und Wegrändern.',
    monate: [],
    teile: 'Wurzel, nur für äußerliche Mittel',
    schutz:
        'Nimm lieber fertige Salben aus der Apotheke, denn sie enthalten kaum noch leberschädliche Stoffe und es gibt keine Verwechslung.',
    doppel: [
      Doppelgaenger('Roter Fingerhut', 'Digitalis purpurea',
          'Vor der Blüte sehen sich die Blattrosetten sehr ähnlich. Fingerhutblätter sind weich und samtig, am Rand fein gekerbt und unten graufilzig, Beinwellblätter sind borstig rau mit glattem Rand. Eine Verwechslung kann tödlich enden, deshalb Blätter nie für Salat oder Saft sammeln.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_digitalis_purpurea.webp',
              breite: 800,
              hoehe: 1200,
              text: 'Roter Fingerhut, Digitalis purpurea, giftig',
              herkunft:
                  'Kuebi = Armin Kübelbeck, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Digitalis_purpurea_01.jpg'))
    ],
    nutzen:
        'In seinem Namen stecken die Gebeine und das alte Wort „wallen“, das für das Zusammenwachsen von Knochen stand. Schon in der Antike legte man die zerriebene Wurzel auf Verletzungen, und im Mittelalter hieß sie consolida, die Festigende. Traditionell nutzt man Salben aus der Wurzel bei Prellungen, Verstauchungen und schmerzenden Muskeln. Früher aß man auch die Blätter. Davon rät man heute ab, weil sie Stoffe enthalten, die der Leber schaden.',
    zubereitung:
        'Trage eine fertige Beinwellsalbe aus der Apotheke mehrmals täglich dünn auf die unverletzte Haut auf und massiere sie leicht ein. Über Nacht kannst du einen Salbenverband anlegen. Richte dich immer nach der Packungsbeilage und wasche dir danach die Hände.',
    achtung:
        'Beinwell nie essen und nie als Tee trinken, er enthält Pyrrolizidinalkaloide, die der Leber schwer schaden können. Nur auf heile Haut, nicht auf Wunden oder Schleimhäute. Wende ihn höchstens zehn Tage am Stück an und nur wenige Wochen im Jahr. Nicht in Schwangerschaft und Stillzeit, bei Kindern nur laut Packung und Rücksprache. Starke Schwellung lässt du röntgen.',
    fachleute:
        'Beinwellwurzel führt die Europäische Arzneimittel-Agentur als traditionelles pflanzliches Arzneimittel zur äußerlichen Anwendung bei leichten Verstauchungen und Prellungen.',
    hilft: ['gelenke'],
    jahr:
        'Ab Mai kannst du Hummeln an den Blüten beobachten, und im Sommer gibt ein Brei aus den Blättern guten Dünger für Tomaten.',
    bild: AktenBild(
        datei: 'heilkunde/beinwell.webp',
        breite: 900,
        hoehe: 1200,
        text: 'Beinwell, Symphytum officinale',
        herkunft: 'Agnieszka Kwiecień (Nova), CC BY 2.5, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Symphytum_officinale_01.jpg'),
  ),
  HeilPflanze(
    id: 'birke',
    name: 'Birke',
    lat: 'Betula pendula',
    weitere: ['Hängebirke', 'Sandbirke', 'Weißbirke', 'Maibaum'],
    familie: 'Birkengewächse',
    erkennen:
        'Schon von weitem siehst du die weiße Rinde mit den schwarzen Rissen. Der schlanke Baum wird bis 25 Meter hoch, seine dünnen Zweige hängen herab. Die Blätter sind fast dreieckig, spitz und doppelt gesägt. Junge Blätter fühlen sich leicht klebrig an und riechen mild würzig. Im Frühling hängen gelbliche Kätzchen.',
    ort: 'Sie wächst in lichten Wäldern, auf Heiden, Brachen und in Parks.',
    monate: [5, 6],
    teile: 'Junge Blätter',
    schutz:
        'Zapfe keinen Saft aus fremden Bäumen und reiße keine Rinde ab, das verletzt den Baum.',
    doppel: [
      Doppelgaenger('Moorbirke', 'Betula pubescens',
          'Ihre jungen Zweige sind weich behaart und hängen nicht, die Blätter sind eher eiförmig. Sie wird genauso verwendet.')
    ],
    nutzen:
        'Als einer der ersten Bäume wird die Birke im Frühling grün, darum holt man sie seit Jahrhunderten als Maibaum ins Dorf. Aus ihrer Rinde stellten Menschen schon in der Steinzeit Gefäße und Klebstoff her. Auch der Mann aus dem Eis trug Behälter aus Birkenrinde bei sich. Traditionell trinkt man Tee aus jungen Blättern zur Durchspülung der Harnwege. In vielen Familien gehört er zur Teekur im Frühling.',
    zubereitung:
        'Übergieße einen Esslöffel getrocknete, junge Blätter mit 150 Millilitern heißem Wasser und lass sie 10 bis 15 Minuten ziehen. Trinke drei bis vier Tassen am Tag und zusätzlich viel Wasser. Für den Vorrat trocknest du die Blätter dünn ausgebreitet im Schatten.',
    achtung:
        'Wer auf Birkenpollen allergisch ist, verzichtet lieber darauf. Nicht anwenden bei Wassereinlagerungen durch ein schwaches Herz oder schwache Nieren. Für Kinder unter zwölf Jahren sowie in Schwangerschaft und Stillzeit nur nach Rücksprache. Bei Fieber, Krämpfen oder Blut im Urin gehst du gleich zum Arzt.',
    fachleute:
        'Birkenblätter führt die Europäische Arzneimittel-Agentur als traditionelles pflanzliches Arzneimittel zur Durchspülung bei leichten Harnwegsbeschwerden.',
    hilft: ['blase'],
    jahr:
        'Im Mai zupfst du die zarten, hellgrünen Blätter für den Tee oder streust ein paar davon über den Salat.',
    bild: AktenBild(
        datei: 'heilkunde/birke.webp',
        breite: 900,
        hoehe: 1200,
        text: 'Birke, Betula pendula',
        herkunft: 'Rudolphous, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Noordwijk_-_Ruwe_berk_(Betula_pendula).jpg'),
  ),
  HeilPflanze(
    id: 'breitwegerich',
    name: 'Breitwegerich',
    lat: 'Plantago major',
    weitere: ['Großer Wegerich', 'Wegtritt', 'Saurüssel'],
    familie: 'Wegerichgewächse',
    erkennen:
        'Flach am Boden liegt seine Rosette aus breiten, eiförmigen Blättern mit langem Stiel. Fünf bis neun kräftige Adern laufen in weitem Bogen zur Spitze und bleiben beim Zerreißen als Fäden hängen. Die grünliche, lange und schmale Blütenähre ragt 10 bis 30 Zentimeter hoch. Er riecht kaum.',
    ort:
        'Er liebt festgetretenen Boden auf Wegen, in Pflasterfugen und auf Höfen.',
    monate: [5, 6, 7, 8, 9],
    teile: 'Blätter, Samen',
    schutz: '',
    doppel: [
      Doppelgaenger('Fingerhut (Blattrosette)', 'Digitalis purpurea',
          'Die Blätter des Fingerhuts sind weich behaart und haben ein Netz aus Seitenadern. Beim Wegerich laufen die Adern im Bogen nebeneinander und ziehen beim Abreißen Fäden.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_digitalis_purpurea.webp',
              breite: 800,
              hoehe: 1200,
              text: 'Roter Fingerhut, Digitalis purpurea, giftig',
              herkunft:
                  'Kuebi = Armin Kübelbeck, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Digitalis_purpurea_01.jpg')),
      Doppelgaenger('Mittlerer Wegerich', 'Plantago media',
          'Er hat behaarte Blätter fast ohne Stiel und zartlila, duftende Blüten.')
    ],
    nutzen:
        'Seine klebrigen Samen reisten an Schuhen, Hufen und Wagenrädern um die Welt. In Nordamerika erzählte man sich, die Pflanze wachse überall dort, wo die Siedler hingetreten seien, und nannte sie Fußabdruck des weißen Mannes. In einem alten angelsächsischen Kräutersegen gehört sie zu den neun Kräutern. Traditionell legt man zerdrückte Blätter auf Insektenstiche, müde Füße und kleine Blasen vom Wandern. Als Tee nutzt man ihn ähnlich wie Spitzwegerich bei Husten.',
    zubereitung:
        'Wasche ein frisches Blatt gründlich, walze es mit einem Glas weich und lege es 20 bis 30 Minuten auf den Stich oder die gereizte Stelle mit heiler Haut. Für Tee nimmst du zwei Teelöffel Blätter auf eine Tasse heißes Wasser, zehn Minuten Ziehzeit.',
    achtung:
        'Pflücke ihn nicht auf viel begangenen Wegen, an Straßen oder Hundestrecken. Rohe Blätter gehören nicht auf offene oder tiefe Wunden. Wer auf Wegerichpollen allergisch ist, sollte ihn meiden. In Schwangerschaft, Stillzeit und bei kleinen Kindern fragst du vorher nach.',
    fachleute: '',
    hilft: ['haut', 'wunden', 'husten'],
    jahr:
        'Vom Frühsommer bis in den September findest du frische Blätter als erste Hilfe unterwegs, im Herbst kannst du die Samen über Brot streuen.',
    bild: AktenBild(
        datei: 'heilkunde/breitwegerich.webp',
        breite: 960,
        hoehe: 938,
        text: 'Breitwegerich, Plantago major',
        herkunft: 'Robert Flogaus-Faust, CC BY 4.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Plantago_major_RF.jpg'),
  ),
  HeilPflanze(
    id: 'brennnessel',
    name: 'Brennnessel',
    lat: 'Urtica dioica',
    weitere: ['Große Brennnessel', 'Donnernessel', 'Saunessel'],
    familie: 'Brennnesselgewächse',
    erkennen:
        'Meist spürst du sie, bevor du sie genau anschaust. Feine Brennhaare sitzen auf dem vierkantigen Stängel und den Blättern. Die Blätter stehen sich gegenüber, sind herzförmig zugespitzt und grob gesägt. Im Sommer hängen grünliche Blütenrispen herab. Die Staude wird 60 bis 150 Zentimeter hoch und wächst in dichten Gruppen.',
    ort:
        'Sie steht auf nährstoffreichem Boden an Zäunen, Waldrändern, Bächen und Komposthaufen.',
    monate: [3, 4, 5, 6, 9],
    teile: 'Junge Triebspitzen, Blätter, Samen',
    schutz: '',
    doppel: [
      Doppelgaenger('Weiße Taubnessel', 'Lamium album',
          'Sie brennt nicht und trägt große, weiße Lippenblüten rund um den Stängel. Man kann sie essen.')
    ],
    nutzen:
        'Aus ihren langen Fasern webte man jahrhundertelang feinen Stoff, das Nesseltuch. In Notzeiten kochte man aus den jungen Trieben ein grünes Gemüse, das an Spinat erinnert. Traditionell trinkt man Brennnesseltee, um die Harnwege gut durchzuspülen, und nutzt ihn begleitend bei leichten Gelenkschmerzen. Im Frühling gehört er für viele zu einer Teekur. Die Blätter liefern außerdem Eisen, Kalzium und Vitamin C für die Küche.',
    zubereitung:
        'Pflücke mit Handschuhen nur die obersten Blätter. Für Tee übergießt du zwei Teelöffel getrocknete Blätter mit 150 Millilitern heißem Wasser, zehn Minuten ziehen lassen. Trinke dazu über den Tag reichlich Wasser. Als Gemüse werden die Triebe kurz blanchiert, dann brennen sie nicht mehr.',
    achtung:
        'Bei Wassereinlagerungen durch ein schwaches Herz oder schwache Nieren ist eine Spülkur nicht geeignet. Frage nach, wenn du Entwässerungsmittel, Blutdruckmittel oder Blutverdünner nimmst. Für Kinder unter zwölf Jahren und in Schwangerschaft und Stillzeit nur nach Rücksprache. Fieber, Blut im Urin oder Schmerzen beim Wasserlassen gehören zum Arzt.',
    fachleute:
        'Brennnesselblätter und Brennnesselkraut führt die Europäische Arzneimittel-Agentur als traditionelle pflanzliche Arzneimittel bei leichten Gliederschmerzen und zur Durchspülung bei leichten Harnwegsbeschwerden.',
    hilft: ['blase', 'gelenke'],
    jahr:
        'Ab März gibt es grüne Suppe aus den ersten Trieben, im Mai trocknest du Blätter und im Spätsommer sammelst du die nussigen Samen.',
    bild: AktenBild(
        datei: 'heilkunde/brennnessel.webp',
        breite: 960,
        hoehe: 755,
        text: 'Brennnessel, Urtica dioica',
        herkunft: 'Dominicus Johannes Bergsma, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Brandnetel,_Urtica_dioica,_Locatie,_Famberhorst.jpg'),
  ),
  HeilPflanze(
    id: 'brombeere',
    name: 'Brombeere',
    lat: 'Rubus fruticosus',
    weitere: ['Brombeerstrauch', 'Kratzbeere', 'Brommelbeere'],
    familie: 'Rosengewächse',
    erkennen:
        'Lange, bogige Ranken mit kräftigen, hakigen Stacheln bilden undurchdringliche Hecken. Die Blätter haben drei bis fünf gesägte Teile und bleiben oft bis in den Winter grün. Weiße oder zartrosa Blüten locken viele Insekten an. Reife Früchte sind schwarz, glänzend und lösen sich zusammen mit ihrem Zapfen vom Strauch.',
    ort:
        'Sie überwuchert Waldränder, Lichtungen, Böschungen und verlassene Grundstücke.',
    monate: [5, 6, 7, 8, 9],
    teile: 'Junge Blätter und reife Früchte',
    schutz: '',
    doppel: [],
    nutzen:
        'Schon der griechische Arzt Dioskurides empfahl Brombeeren für Mund und Zahnfleisch. Die Blätter enthalten viele Gerbstoffe und werden traditionell bei leichtem Durchfall und zum Spülen bei gereiztem Mund genutzt. In Notzeiten rollte und fermentierte man sie und trank sie statt schwarzem Tee. Die Früchte landen lieber in Marmelade, Saft und Kuchen. Für Vögel, Igel und Insekten ist die stachelige Hecke ein wichtiges Zuhause.',
    zubereitung:
        'Nimm zwei Teelöffel getrocknete junge Blätter auf eine Tasse heißes Wasser und lass sie zehn Minuten ziehen. Als Tee trinkst du ihn zwischen den Mahlzeiten, zum Spülen lässt du ihn abkühlen. Für Haustee kannst du ihn gut mit Himbeerblättern und Minze mischen.',
    achtung:
        'Der Tee ist meist gut verträglich, kann aber durch seine Gerbstoffe einen empfindlichen Magen reizen. Trink ihn nicht gleichzeitig mit Medikamenten oder Eisentabletten. In Schwangerschaft und Stillzeit und bei kleinen Kindern vorher nachfragen. Durchfall, der länger als drei Tage dauert, blutig ist oder mit Fieber kommt, gehört zum Arzt. Früchte gut waschen.',
    fachleute:
        'Die Kommission E bewertete Brombeerblätter positiv bei akutem unspezifischem Durchfall und leichten Entzündungen im Mund und Rachen.',
    hilft: ['verdauung', 'mund', 'hals'],
    jahr:
        'Pflücke im Mai zarte Blätter für Tee, ernte im August und September die Früchte und koche daraus Gelee.',
    bild: AktenBild(
        datei: 'heilkunde/brombeere.webp',
        breite: 960,
        hoehe: 640,
        text: 'Brombeere, Rubus fruticosus',
        herkunft: 'Ivar Leidus, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Blackberry_(Rubus_fruticosus).jpg'),
  ),
  HeilPflanze(
    id: 'goldrute',
    name: 'Echte Goldrute',
    lat: 'Solidago virgaurea',
    weitere: ['Gewöhnliche Goldrute', 'Goldwundkraut', 'Heidnisch Wundkraut'],
    familie: 'Korbblütler',
    erkennen:
        'Schlank und aufrecht wächst der Stängel 20 bis 100 Zentimeter hoch, unten ist er oft rötlich. Die Blätter sind länglich, leicht gesägt und stehen versetzt. Ab Juli öffnen sich goldgelbe Köpfchen mit etwa sechs bis zwölf Zungenblüten in einer schmalen, aufrechten Traube. Der Duft ist schwach würzig.',
    ort:
        'Sie wächst in lichten Wäldern, an Waldrändern, auf Heiden und trockenen Hängen.',
    monate: [7, 8, 9],
    teile: 'Blühendes oberes Kraut',
    schutz:
        'Sie ist viel seltener als ihre eingewanderten Verwandten, schneide also nur wenige Triebe oder nimm Ware aus der Apotheke.',
    doppel: [
      Doppelgaenger('Fuchs-Greiskraut', 'Senecio ovatus',
          'Es wächst ebenfalls im Wald, wird meist höher, und seine Köpfchen haben nur etwa fünf gelbe Zungen. Der Blütenstand ist breit wie ein Schirm statt schmal. Es enthält Stoffe, die der Leber schaden.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_senecio_ovatus.webp',
              breite: 960,
              hoehe: 736,
              text: 'Fuchs-Greiskraut, Senecio ovatus, giftig',
              herkunft: 'Krzysztof Golik, CC BY-SA 4.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Senecio_fuchsii_at_Lac_de_Morgins_(1).jpg')),
      Doppelgaenger('Kanadische Goldrute', 'Solidago canadensis',
          'Sie wird bis zwei Meter hoch, steht in großen Beständen auf Brachen und trägt sehr kleine Köpfchen an gebogenen Zweigen.')
    ],
    nutzen:
        'Ihr lateinischer Name kommt von „solidare“, was festmachen oder zusammenfügen bedeutet, denn früher galt sie vor allem als Wundkraut. Auch Martin Luther soll sie geschätzt haben. Heute denkt man bei ihr zuerst an Blase und Nieren. Traditionell trinkt man den Tee, um die Harnwege kräftig durchzuspülen, zum Beispiel wenn man häufig leichte Reizungen der Blase spürt. Dazu gehört immer, reichlich Wasser zu trinken.',
    zubereitung:
        'Übergieße zwei Teelöffel getrocknetes Kraut mit 150 Millilitern kochendem Wasser, lass es 10 bis 15 Minuten ziehen und seihe ab. Trinke zwei bis vier Tassen über den Tag verteilt und dazu viel Wasser, am besten nicht mehr spät am Abend.',
    achtung:
        'Nicht geeignet bei Wassereinlagerungen durch ein schwaches Herz oder schwache Nieren. Wer auf Korbblütler allergisch ist, meidet sie. Für Kinder unter zwölf Jahren und in Schwangerschaft und Stillzeit nur nach Rücksprache. Bei Fieber, Blut im Urin, Schmerzen in der Seite oder Beschwerden über wenige Tage gehst du zum Arzt.',
    fachleute:
        'Echtes Goldrutenkraut gilt bei der Europäischen Arzneimittel-Agentur als traditionelles pflanzliches Arzneimittel zur Durchspülung bei leichten Harnwegsbeschwerden.',
    hilft: ['blase'],
    jahr:
        'Im August schneidest du einige frisch aufgeblühte Spitzen, trocknest sie luftig und hast in der kalten Jahreszeit Blasentee im Haus.',
    bild: AktenBild(
        datei: 'heilkunde/goldrute.webp',
        breite: 888,
        hoehe: 1200,
        text: 'Echte Goldrute, Solidago virgaurea',
        herkunft: 'Krzysztof Ziarnek, Kenraiz, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Solidago_virgaurea_kz12.jpg'),
  ),
  HeilPflanze(
    id: 'dost',
    name: 'Echter Dost (Oregano)',
    lat: 'Origanum vulgare',
    weitere: ['Wilder Majoran', 'Oregano', 'Wohlgemut', 'Dorst'],
    familie: 'Lippenblütler',
    erkennen:
        'Auf kantigen, oft rötlichen Stängeln wird der Dost zwanzig bis achtzig Zentimeter hoch. Die eiförmigen Blätter sitzen sich paarweise gegenüber. Von Juli bis September öffnen sich rosa bis purpurne Blüten in dichten, flachen Büscheln, dazwischen stehen dunkelrote Hochblätter. Alles duftet würzig, sobald du ein Blatt zerreibst.',
    ort:
        'Dost liebt trockene, warme Böschungen, Magerwiesen und sonnige Waldränder auf Kalkboden.',
    monate: [7, 8, 9],
    teile: 'Blühendes Kraut ohne dicke Stängel',
    schutz: '',
    doppel: [
      Doppelgaenger('Wasserdost', 'Eupatorium cannabinum',
          'Wasserdost wird über einen Meter hoch, wächst an nassen Stellen und hat dreiteilige Blätter, die an Hanf erinnern. Er riecht nicht nach Oregano und enthält Stoffe, die der Leber schaden.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_eupatorium_cannabinum.webp',
              breite: 883,
              hoehe: 1200,
              text: 'Wasserdost, Eupatorium cannabinum, giftig',
              herkunft: 'Svdmolen, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Eupatorium_cannabinum_(xndr).jpg'))
    ],
    nutzen:
        'Unsere Vorfahren hängten Dost über die Tür, weil er böse Geister vertreiben sollte. Der schöne Name Wohlgemut erzählt davon, dass man ihm auch gute Laune zutraute. In der Volksheilkunde wird er bei Husten, verstimmtem Magen und Blähungen genutzt, außerdem zum Gurgeln. Berühmt wurde er aber als Gewürz auf der Pizza. Wilder Dost von einer sonnigen Wiese schmeckt milder als südliche Sorten.',
    zubereitung:
        'Übergieße einen Teelöffel getrocknetes Kraut mit einer Tasse heißem Wasser und lass es zugedeckt zehn Minuten ziehen. Du kannst den Tee trinken oder lauwarm damit gurgeln. Getrocknet passt Dost in Tomatensoße, auf Ofengemüse und in Kräutersalz.',
    achtung:
        'Schwangere und Stillende nehmen Dost nur in Küchenmengen. Wer auf Thymian, Basilikum oder andere Lippenblütler allergisch ist, meidet ihn. Das reine ätherische Öl reizt Haut und Schleimhäute stark und gehört nicht in den Mund, erst recht nicht bei Kindern. Husten, der länger als eine Woche bleibt, gehört ärztlich abgeklärt.',
    fachleute: '',
    hilft: ['husten', 'verdauung', 'hals'],
    jahr:
        'Schneide im Juli und August blühende Stängel, hänge sie kopfüber auf und lass immer genug für Bienen und Schmetterlinge stehen.',
    bild: AktenBild(
        datei: 'heilkunde/dost.webp',
        breite: 960,
        hoehe: 720,
        text: 'Echter Dost (Oregano), Origanum vulgare',
        herkunft: 'Isidre blanc, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:ORIGANUM_VULGARE_-_SANT_JUST_-_IB-230_(Orenga).JPG'),
  ),
  HeilPflanze(
    id: 'johanniskraut',
    name: 'Echtes Johanniskraut',
    lat: 'Hypericum perforatum',
    weitere: [
      'Tüpfel-Johanniskraut',
      'Hartheu',
      'Herrgottsblut',
      'Sonnwendkraut'
    ],
    familie: 'Johanniskrautgewächse',
    erkennen:
        'Der Stängel hat zwei feine Längskanten, ist innen mit Mark gefüllt und wird 30 bis 90 Zentimeter hoch. Hältst du ein Blatt gegen das Licht, siehst du viele helle Punkte wie Nadelstiche. Die goldgelben Blüten haben fünf Blätter und viele Staubfäden. Zerdrückst du eine Knospe, färbt sie deine Finger rot.',
    ort:
        'Es wächst auf trockenen Wiesen, an Böschungen, Waldrändern und Bahndämmen.',
    monate: [6, 7, 8],
    teile: 'Blühende Triebspitzen',
    schutz: '',
    doppel: [
      Doppelgaenger('Jakobs-Greiskraut', 'Jacobaea vulgaris',
          'Seine gelben Blüten sind kleine Körbchen wie bei einer Margerite, die Blätter sind zerschlitzt, und keine Knospe färbt rot. Es enthält Stoffe, die die Leber schädigen.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_jacobaea_vulgaris.webp',
              breite: 798,
              hoehe: 1200,
              text: 'Jakobs-Greiskraut, Jacobaea vulgaris, giftig',
              herkunft: 'Christian Fischer, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:SenecioJacobaeaJacobaea.jpg')),
      Doppelgaenger('Geflecktes Johanniskraut', 'Hypericum maculatum',
          'Es hat einen deutlich vierkantigen Stängel, und die Blätter zeigen kaum helle Punkte.')
    ],
    nutzen:
        'Um den Johannistag am 24. Juni steht das Kraut in voller Blüte, daher sein Name. Früher hängte man Sträuße davon an Tür und Fenster, um Haus und Vieh zu schützen. Traditionell nutzt man das rote Öl zum Einreiben bei verspannten Muskeln und leicht gereizter Haut. Innerlich wird es bei gedrückter Stimmung und innerer Unruhe verwendet. Arzneien mit hoch dosiertem Extrakt gehören immer in ärztliche Begleitung.',
    zubereitung:
        'Für Rotöl füllst du ein Schraubglas locker mit frischen, trockenen Blüten und bedeckst sie ganz mit Olivenöl. Stelle das Glas etwa sechs Wochen hell und warm, schüttle es öfter und siebe es dann ab. Das Öl reibst du dünn auf die Haut.',
    achtung:
        'Eingenommen schwächt Johanniskraut viele Medikamente ab, zum Beispiel die Pille, Blutverdünner, Mittel nach Organverpflanzungen, HIV-Mittel und manche Krebs- und Herzmittel. Zusammen mit anderen Mitteln gegen Depression kann es gefährlich werden. Frage immer zuerst in Praxis oder Apotheke nach. Meide danach starke Sonne. Nichts für Schwangerschaft, Stillzeit und Kinder. Bei anhaltender Niedergeschlagenheit hole dir bitte Hilfe.',
    fachleute:
        'Für bestimmte Trockenextrakte erkennt die Europäische Arzneimittel-Agentur die Anwendung bei leichten bis mittelschweren depressiven Episoden als medizinisch anerkannt an. Ölige Auszüge für die Haut gelten als traditionelle Anwendung.',
    hilft: ['unruhe', 'haut', 'wunden', 'gelenke'],
    jahr:
        'Ende Juni sammelst du die Blüten bei Sonnenschein, setzt dein Rotöl an und hast es ab August fertig im dunklen Fläschchen.',
    bild: AktenBild(
        datei: 'heilkunde/johanniskraut.webp',
        breite: 900,
        hoehe: 1200,
        text: 'Echtes Johanniskraut, Hypericum perforatum',
        herkunft: 'Agnieszka Kwiecień, Nova, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Hypericum_perforatum_Dziurawiec_zwyczajny_2020-07-12_02.jpg'),
  ),
  HeilPflanze(
    id: 'efeu',
    name: 'Efeu',
    lat: 'Hedera helix',
    weitere: ['Gemeiner Efeu', 'Wintergrün', 'Mauerranke', 'Eppich'],
    familie: 'Araliengewächse',
    erkennen:
        'Mit kleinen Haftwurzeln klettert Efeu bis zu 20 Meter an Bäumen und Mauern hinauf. Seine ledrigen, immergrünen Blätter glänzen dunkel und haben helle Adern. Junge Triebe tragen drei bis fünf Lappen, blühende Zweige glatte, eiförmige Blätter. Erst im Herbst öffnen sich gelbgrüne Blütenkugeln, später reifen schwarze Beeren.',
    ort: 'Er wächst in Wäldern, an Mauern, Felsen und alten Bäumen.',
    monate: [],
    teile: 'Blätter, nur als fertige Arznei',
    schutz:
        'Efeu ist roh giftig, verwende ihn für den Husten nur als fertiges Mittel aus der Apotheke.',
    doppel: [
      Doppelgaenger('Giftefeu', 'Toxicodendron radicans',
          'Er stammt aus Nordamerika und wächst bei uns kaum. Seine Blätter bestehen aus drei einzelnen Teilblättern und fallen im Herbst ab, schon Berühren kann starke Blasen auf der Haut auslösen.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_toxicodendron_radicans.webp',
              breite: 900,
              hoehe: 1200,
              text: 'Giftefeu, Toxicodendron radicans, giftig',
              herkunft: 'H. Zell, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Toxicodendron_radicans_001.JPG'))
    ],
    nutzen:
        'Bei den Griechen trug der Weingott Dionysos einen Kranz aus Efeu. Weil er immer grün bleibt und sich fest anschmiegt, wurde er zum Zeichen für Treue und Freundschaft. In der Volksheilkunde war er schon früh bekannt, doch richtig genutzt wird er erst seit dem 20. Jahrhundert als Hustensaft. Extrakte aus den Blättern sollen zähen Schleim lösen und das Abhusten erleichtern. Im Jahr 2010 wurde er Arzneipflanze des Jahres.',
    zubereitung:
        'Verwende nur fertige Säfte, Tropfen oder Tabletten aus der Apotheke, denn der Extrakt ist genau eingestellt. Nimm sie so ein, wie es in der Packungsbeilage steht, und trinke dazu viel Wasser oder Tee. Einen Tee aus selbst gepflückten Blättern solltest du nicht trinken.',
    achtung:
        'Rohe Blätter und vor allem die Beeren sind giftig und führen zu Erbrechen und Durchfall, halte Kinder davon fern. Der Pflanzensaft kann Hautausschlag auslösen. Hustensaft mit Efeu ist nichts für Kinder unter zwei Jahren, bis vier Jahre nur nach ärztlichem Rat. In Schwangerschaft und Stillzeit fragst du nach. Bei Atemnot sofort Hilfe holen.',
    fachleute:
        'Bestimmte Extrakte aus Efeublättern sind bei der Europäischen Arzneimittel-Agentur als Schleimlöser bei Husten mit Auswurf medizinisch anerkannt.',
    hilft: ['husten', 'erkaeltung'],
    jahr:
        'Im September und Oktober summen Bienen um seine späten Blüten, und im Winter kannst du aus den Ranken Kränze binden.',
    bild: AktenBild(
        datei: 'heilkunde/efeu.webp',
        breite: 900,
        hoehe: 1200,
        text: 'Efeu, Hedera helix',
        herkunft: 'H. Zell, CC BY-SA 3.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Hedera_helix_002.JPG'),
  ),
  HeilPflanze(
    id: 'eibisch',
    name: 'Eibisch',
    lat: 'Althaea officinalis',
    weitere: ['Echter Eibisch', 'Samtpappel', 'Weiße Malve', 'Sumpfmalve'],
    familie: 'Malvengewächse',
    erkennen:
        'Samtweich wie ein Hasenohr fühlen sich Stängel und Blätter an, denn sie sind dicht und hell behaart. Die Staude wird 60 bis 150 Zentimeter hoch. Ihre Blätter haben drei bis fünf flache Lappen. Von Juli bis September erscheinen weiße bis blassrosa Blüten mit violetten Staubbeuteln. Die Wurzel ist hell und schleimig.',
    ort:
        'Wild wächst er selten auf salzigen, feuchten Wiesen und an der Küste, sonst in Gärten.',
    monate: [],
    teile: 'Wurzel, Blätter',
    schutz:
        'Eibisch ist in Deutschland besonders geschützt, deshalb nimmst du ihn nur aus dem eigenen Garten oder der Apotheke.',
    doppel: [
      Doppelgaenger('Stockrose', 'Alcea rosea',
          'Sie wird bis zweieinhalb Meter hoch, ihre Blätter sind rau, und die Blüten sind viel größer und oft kräftig gefärbt.')
    ],
    nutzen:
        '„Althaea“ geht auf ein griechisches Wort für gesund machen zurück, und schon in der Antike war die Pflanze hoch geschätzt. Aus dem Schleim ihrer Wurzel rührte man in Frankreich einst mit Eiweiß und Zucker ein weiches Konfekt. Daraus wurden die heutigen Marshmallows, in denen allerdings kein Eibisch mehr steckt. Traditionell nutzt man Wurzel und Sirup bei Reizungen im Hals, trockenem Husten und leicht gereiztem Magen.',
    zubereitung:
        'Setze einen Teelöffel geschnittene Wurzel mit 150 Millilitern kaltem Wasser an und rühre öfter um. Nach etwa 30 Minuten siebst du ab, erwärmst den Auszug nur leicht und trinkst ihn sofort in kleinen Schlucken. Eibischsirup aus der Apotheke ist eine bequeme Alternative.',
    achtung:
        'Der Schleim kann die Aufnahme von Medikamenten verzögern, halte deshalb mindestens eine Stunde Abstand. Sirup enthält viel Zucker, das ist bei Diabetes wichtig. Für Husten bei Kindern unter drei Jahren gehst du in die Kinderarztpraxis. In Schwangerschaft und Stillzeit fragst du nach. Nach einer Woche Husten zum Arzt.',
    fachleute:
        'Eibischwurzel gilt bei der Europäischen Arzneimittel-Agentur als traditionelles pflanzliches Arzneimittel bei Reizungen in Mund und Rachen mit trockenem Husten und bei leichten Beschwerden in Magen und Darm.',
    hilft: ['husten', 'hals', 'magen', 'mund', 'erkaeltung'],
    jahr:
        'Im Sommer blüht er als zarte Staude im Beet, und im späten Herbst erntest du die Wurzel von Gartenpflanzen ab dem zweiten Jahr.',
    bild: AktenBild(
        datei: 'heilkunde/eibisch.webp',
        breite: 960,
        hoehe: 960,
        text: 'Eibisch, Althaea officinalis',
        herkunft: 'Krzysztof Golik, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Althaea_officinalis_in_Jardin_des_5_sens_(1).jpg'),
  ),
  HeilPflanze(
    id: 'eiche',
    name: 'Eiche',
    lat: 'Quercus robur',
    weitere: ['Stieleiche', 'Deutsche Eiche', 'Sommereiche'],
    familie: 'Buchengewächse',
    erkennen:
        'Eichen werden sehr alt und mächtig, mit knorrigen Ästen und tief gefurchter, graubrauner Rinde. Die Blätter haben runde Buchten und bei der Stieleiche am Grund zwei kleine Öhrchen. Im Herbst hängen die Eicheln an langen Stielen in ihren Näpfchen. Junge Zweige haben eine glatte, silbrig glänzende Rinde.',
    ort:
        'Sie wächst in Laubwäldern, Parks und als einzelner Baum in der Feldflur.',
    monate: [3, 4],
    teile: 'Glatte Rinde junger Zweige',
    schutz:
        'Schäle nie einen lebenden Stamm, nimm nur frisch geschnittene oder gefallene Zweige mit Erlaubnis oder kauf die Rinde in der Apotheke.',
    doppel: [],
    nutzen:
        'Den Germanen war die Eiche heilig, sie gehörte zu Donar, dem Gott des Donners. Gerber nutzten ihre Rinde, um aus Häuten Leder zu machen. Die gleichen Gerbstoffe ziehen auch gereizte Haut zusammen. Deshalb wird die Rinde traditionell für Bäder und Umschläge bei nässenden, juckenden Hautstellen genutzt, außerdem zum Spülen bei gereiztem Zahnfleisch und kurz als Tee bei leichtem Durchfall. In Notzeiten machte man aus Eicheln sogar Kaffee.',
    zubereitung:
        'Koche zwei Esslöffel zerkleinerte Rinde mit einem halben Liter Wasser eine Viertelstunde leise und seihe ab. Abgekühlt taugt der Sud für Umschläge und zum Gurgeln. Für ein Sitzbad oder Fußbad verdünnst du ihn mit lauwarmem Wasser und badest etwa fünfzehn Minuten.',
    achtung:
        'Als Bad nicht bei offenen Wunden, großen Hautschäden oder Hautinfektionen. Heiße Bäder meidest du bei Fieber, Herzschwäche und hohem Blutdruck. Innerlich höchstens drei Tage, äußerlich höchstens eine Woche. Nicht für Kinder und Jugendliche, nicht in Schwangerschaft und Stillzeit. Medikamente mit zeitlichem Abstand einnehmen. Der Sud macht Flecken.',
    fachleute:
        'Das HMPC führt Eichenrinde als traditionelles Mittel bei leichtem Durchfall, leichten Entzündungen von Haut und Mund und bei Jucken und Brennen durch Hämorrhoiden.',
    hilft: ['haut', 'mund', 'verdauung'],
    jahr:
        'Im März und April ist Erntezeit für junge Rinde, im Sommer bietet der Baum Schatten und im Herbst freust du dich mit den Eichhörnchen über Eicheln.',
    bild: AktenBild(
        datei: 'heilkunde/eiche.webp',
        breite: 800,
        hoehe: 600,
        text: 'Eiche, Quercus robur',
        herkunft: 'Emőke Dénes, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Quercus_robur_13_-_Putney_Heath_Common_2011.08.02.jpg'),
  ),
  HeilPflanze(
    id: 'engelwurz',
    name: 'Engelwurz',
    lat: 'Angelica archangelica',
    weitere: ['Arznei-Engelwurz', 'Angelika', 'Brustwurz', 'Heiligenwurzel'],
    familie: 'Doldenblütler',
    erkennen:
        'Engelwurz wird zwei Meter hoch und höher. Der dicke, hohle Stängel ist rund, fein gerillt und unten oft rötlich. Große, doppelt bis dreifach gefiederte Blätter sitzen mit aufgeblasenen Scheiden am Stängel. Die grünlichen Blüten bilden fast kugelige Dolden. Alle Teile duften angenehm würzig und süßlich.',
    ort:
        'Sie wächst an Flussufern, auf feuchten Wiesen und an nordischen Küsten, oft auch in Kräutergärten.',
    monate: [],
    teile: 'Wurzel, seltener Stängel und Früchte',
    schutz:
        'Sammle Engelwurz nicht wild, weil tödlich giftige Doldenblütler ihr ähnlich sehen, sondern nimm Pflanzen aus dem eigenen Garten oder Wurzel aus der Apotheke.',
    doppel: [
      Doppelgaenger('Gefleckter Schierling', 'Conium maculatum',
          'Sein kahler Stängel ist bläulich bereift und rot gefleckt, die Blüten sind weiß. Er stinkt nach Mäuseharn, während Engelwurz würzig duftet, und ist tödlich giftig.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_conium_maculatum.webp',
              breite: 800,
              hoehe: 1200,
              text: 'Gefleckter Schierling, Conium maculatum, giftig',
              herkunft:
                  'Eric Coombs, Oregon Department of Agriculture, Bugwood.org, CC BY 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Conium_maculatum_5435831.jpg')),
      Doppelgaenger('Wasserschierling', 'Cicuta virosa',
          'Er steht am selben Ufer und hat schmale, spitz gesägte Blattfiedern und weiße Blüten. Seine Wurzelknolle ist innen in Kammern geteilt und schon in kleinen Mengen tödlich.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_cicuta_virosa.webp',
              breite: 960,
              hoehe: 640,
              text: 'Wasserschierling, Cicuta virosa, giftig',
              herkunft:
                  'Krzysztof Ziarnek, Kenraiz, CC BY-SA 4.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Cicuta_virosa_kz08.jpg')),
      Doppelgaenger('Riesen-Bärenklau', 'Heracleum mantegazzianum',
          'Er hat riesige, scharf gezackte Blätter, einen borstigen, rot gefleckten Stängel und flache weiße Dolden. Sein Saft führt mit Sonnenlicht zu schweren Verbrennungen.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_heracleum_mantegazzianum.webp',
              breite: 960,
              hoehe: 641,
              text: 'Riesen-Bärenklau, Heracleum mantegazzianum, giftig',
              herkunft: 'Lucas Kendall, CC BY-SA 4.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Giant_hogweed_in_Dunnyduff_Woods,_Keith.jpg')),
      Doppelgaenger('Wald-Engelwurz', 'Angelica sylvestris',
          'Sie ist zarter, blüht weiß bis rosa, und ihre Blattstiele haben oben eine Rinne. Sie ist schwächer im Duft.')
    ],
    nutzen:
        'Eine Legende erzählt, ein Engel habe einem Mönch die Pflanze in Zeiten der Pest gezeigt. Im hohen Norden galt sie als wertvolles Gemüse, und die Wikinger handelten mit ihr. Klöster nahmen die Wurzel in viele Kräuterliköre auf. Traditionell wird sie bei Völlegefühl, Blähungen, leichten Bauchkrämpfen und fehlendem Appetit genutzt. Die jungen Stängel kennt man kandiert als grüne Verzierung auf Kuchen.',
    zubereitung:
        'Übergieße einen Teelöffel geschnittene Wurzel aus der Apotheke mit einer Tasse heißem Wasser und lass sie zugedeckt zehn Minuten ziehen. Trink den Tee vor dem Essen für mehr Appetit oder danach bei Völlegefühl. Zwei Tassen am Tag genügen.',
    achtung:
        'Engelwurz macht die Haut lichtempfindlich, meide deshalb starke Sonne und Solarium. Trage beim Schneiden im Garten Handschuhe. Nicht in Schwangerschaft und Stillzeit, nicht für Kinder, nicht bei Magengeschwüren. Wer Blutverdünner nimmt, fragt vorher ärztlich nach. Bei Allergie gegen Sellerie oder andere Doldenblütler besser verzichten.',
    fachleute:
        'Die Kommission E des früheren Bundesgesundheitsamtes bewertete die Wurzel positiv bei Appetitlosigkeit, Völlegefühl, Blähungen und leichten Krämpfen im Bauch.',
    hilft: ['verdauung', 'magen'],
    jahr:
        'Säe frische Samen im Spätsommer, freue dich im übernächsten Sommer an den großen Blütenkugeln und ernte die Gartenwurzel im Herbst nach dem ersten Jahr.',
    bild: AktenBild(
        datei: 'heilkunde/engelwurz.webp',
        breite: 741,
        hoehe: 1200,
        text: 'Engelwurz, Angelica archangelica',
        herkunft: 'Christian Fischer, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:AngelicaArchangelica1.jpg'),
  ),
  HeilPflanze(
    id: 'fenchel',
    name: 'Fenchel',
    lat: 'Foeniculum vulgare',
    weitere: ['Gewürzfenchel', 'Brotsamen', 'Frauenfenchel'],
    familie: 'Doldenblütler',
    erkennen:
        'Bis zu zwei Meter hoch ragen die glatten, blaugrünen Stängel dieser Staude. Ihre Blätter sind in haarfeine, weiche Fäden geteilt. Im Hochsommer stehen gelbe Blüten in großen, flachen Dolden. Die Früchte sind länglich, gerippt und graugrün. Alle Teile riechen süß und würzig nach Anis.',
    ort:
        'Er braucht warme, sonnige Gärten und kommt wild vor allem am Mittelmeer vor.',
    monate: [],
    teile: 'Reife Früchte',
    schutz:
        'Nimm Fenchel nur aus dem Garten, dem Laden oder der Apotheke, denn viele wilde Doldenblütler sind giftig.',
    doppel: [
      Doppelgaenger('Gefleckter Schierling', 'Conium maculatum',
          'Er blüht weiß, hat rote Flecken am kahlen Stängel und riecht nach Mäuseharn statt nach Anis. Er ist tödlich giftig.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_conium_maculatum.webp',
              breite: 800,
              hoehe: 1200,
              text: 'Gefleckter Schierling, Conium maculatum, giftig',
              herkunft:
                  'Eric Coombs, Oregon Department of Agriculture, Bugwood.org, CC BY 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Conium_maculatum_5435831.jpg'))
    ],
    nutzen:
        'Auf Griechisch heißt Fenchel „marathon“, und die berühmte Ebene von Marathon soll nach ihm benannt sein. Über die Klostergärten kam er weit nach Norden, und Hildegard von Bingen lobte ihn sehr. Traditionell trinkt man Fencheltee bei Blähungen, Völlegefühl und leichten Krämpfen im Bauch. Auch bei krampfartigen Schmerzen während der Regel und bei Erkältungshusten mit Schleim wird er genutzt. Fenchelhonig kennen viele noch aus der Kindheit.',
    zubereitung:
        'Zerdrücke einen Teelöffel Früchte kurz vorher im Mörser. Übergieße sie mit einem Viertelliter heißem Wasser, decke zu und gieße nach etwa 15 Minuten ab. Trinke den Tee warm, bis zu dreimal am Tag.',
    achtung:
        'Fenchel enthält Estragol, trinke ihn deshalb nicht wochenlang jeden Tag. Als Arznei ist er ab vier Jahren gedacht, für Babys und kleine Kinder fragst du vorher in der Kinderarztpraxis. Auch in Schwangerschaft und Stillzeit ist er ohne Rücksprache nicht zu empfehlen. Wer auf Sellerie, Anis oder Kümmel allergisch ist, lässt ihn weg.',
    fachleute:
        'Bitterer und Süßer Fenchel gelten bei der Europäischen Arzneimittel-Agentur als traditionelle pflanzliche Arzneimittel bei leichten krampfartigen Bauchbeschwerden, leichten Regelkrämpfen und als Schleimlöser bei Husten.',
    hilft: ['verdauung', 'magen', 'husten', 'frauen'],
    jahr:
        'Im Frühling zupfst du das zarte Grün für Salate, und im September schneidest du die Dolden, sobald die Früchte graubraun werden.',
    bild: AktenBild(
        datei: 'heilkunde/fenchel.webp',
        breite: 960,
        hoehe: 1149,
        text: 'Fenchel, Foeniculum vulgare',
        herkunft: 'Alvesgaspar, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Foeniculum_July_2011-1a.jpg'),
  ),
  HeilPflanze(
    id: 'fichte',
    name: 'Fichte',
    lat: 'Picea abies',
    weitere: ['Rottanne', 'Rotfichte', 'Gräne', 'Pechtanne'],
    familie: 'Kieferngewächse',
    erkennen:
        'Fichten wachsen kerzengerade bis über vierzig Meter hoch und haben eine rötlich braune, schuppige Rinde. Ihre vierkantigen Nadeln sind spitz, stechen und sitzen rundum auf kleinen Stielchen am Zweig. Reife Zapfen hängen nach unten und fallen im Ganzen ab. Im Mai leuchten die weichen Triebspitzen hellgrün und schmecken nach Zitrone.',
    ort:
        'Sie ist in den Bergen heimisch und wurde in ganz Deutschland in großen Forsten angepflanzt.',
    monate: [4, 5],
    teile: 'Junge, weiche Triebspitzen',
    schutz:
        'Frag den Waldbesitzer, pflücke nur von den Seitenzweigen und niemals den Spitzentrieb, sonst wächst der Baum krumm.',
    doppel: [
      Doppelgaenger('Europäische Eibe', 'Taxus baccata',
          'Eibennadeln sind flach, weich, oben dunkelgrün glänzend, stechen nicht und haben unten keine weißen Streifen. Die Eibe riecht nicht nach Harz, trägt rote Samenhüllen statt Zapfen, und schon kleine Mengen Nadeln sind lebensgefährlich.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_taxus_baccata.webp',
              breite: 960,
              hoehe: 720,
              text: 'Europäische Eibe, Taxus baccata, giftig',
              herkunft: '4028mdk09, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Eibe_Samen_mit_Samenmantel.JPG')),
      Doppelgaenger('Weißtanne', 'Abies alba',
          'Tannennadeln sind flach, stumpf und haben unten zwei weiße Streifen. Ihre Triebe sind ebenfalls essbar, die Zapfen stehen aufrecht.')
    ],
    nutzen:
        'Aus Fichtenharz rührten Bergbauern früher Pechsalbe, die auf Schrunden und kleine Wunden kam. Die jungen Triebe heißen in Bayern und Österreich Maiwipferl. Mit Zucker oder Honig angesetzt werden sie traditionell bei Husten und Erkältung gelöffelt. Ein Bad mit Fichtennadeln soll nach einem kalten Tag wohltun und müde Muskeln lockern. Im Frühling war das frische Grün für viele Menschen eine der ersten Vitaminquellen.',
    zubereitung:
        'Schichte Triebspitzen und Zucker im Wechsel in ein sauberes Glas, verschließe es und stelle es zwei bis drei Wochen hell und warm, bis Sirup entstanden ist. Abseihen, kurz aufkochen und kühl lagern. Bei Husten nimmst du ein bis zwei Teelöffel.',
    achtung:
        'Sammle nur, wenn du die Eibe sicher erkennst. Öl und Bäder sind nichts bei Asthma, Keuchhusten und anderen Atemwegsleiden mit Krämpfen, auch nicht für Babys und Kleinkinder. Warme Vollbäder meidest du bei Fieber, Herzschwäche und Hautschäden. In Schwangerschaft und Stillzeit vorher nachfragen. Der Sirup enthält viel Zucker. Harz kann Allergien auslösen.',
    fachleute:
        'Die Kommission E bewertete Fichtenspitzen und Fichtennadelöl positiv bei Katarrhen der Atemwege und äußerlich bei leichten Muskel- und Nervenschmerzen.',
    hilft: ['husten', 'erkaeltung', 'gelenke'],
    jahr:
        'Pflücke Ende April und im Mai die weichen Spitzen, setze Sirup an und hebe ihn für die Hustenzeit im Winter auf.',
    bild: AktenBild(
        datei: 'heilkunde/fichte.webp',
        breite: 960,
        hoehe: 709,
        text: 'Fichte, Picea abies',
        herkunft: 'JLPC, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Epic%C3%A9a_C%C3%B4nes%26branches_FR.jpg'),
  ),
  HeilPflanze(
    id: 'flohsamen',
    name: 'Flohsamen',
    lat: 'Plantago ovata',
    weitere: ['Indischer Flohsamen', 'Flohsamen-Wegerich', 'Isphagula'],
    familie: 'Wegerichgewächse',
    erkennen:
        'Die Pflanze ist ein kleiner, einjähriger Wegerich mit schmalen, behaarten Blättern und kurzen, hellen Blütenähren. Ihre winzigen, glatten Samen sind hellrosa bis braun und wie kleine Boote geformt. Legst du sie ins Wasser, bildet sich rasch eine dicke Schicht aus Schleim. Sie riechen kaum und schmecken fast nach nichts.',
    ort:
        'Angebaut wird er vor allem in Indien und Pakistan, eine verwandte dunkle Art wächst rund ums Mittelmeer.',
    monate: [],
    teile: 'Samen und Samenschalen',
    schutz: '',
    doppel: [],
    nutzen:
        'Weil die Samen an Flöhe erinnern, trugen schon die Wegericharten der Antike diesen Namen. In Indien und Persien haben sie in der Heilkunde eine lange Tradition. Ihre Schalen können ein Vielfaches ihres Gewichts an Wasser aufnehmen. Dadurch wird der Stuhl weicher und der Darm in Bewegung gebracht. Man nutzt sie bei Verstopfung und wenn weicher Stuhl schonend ist, etwa bei Hämorrhoiden.',
    zubereitung:
        'Rühre einen Teelöffel Flohsamenschalen in ein großes Glas Wasser, trink es sofort aus und trink gleich noch ein Glas hinterher. Mach das im Sitzen oder Stehen, nie im Liegen und nicht direkt vor dem Schlafengehen. Nach ein bis drei Tagen zeigt sich meist etwas.',
    achtung:
        'Ohne genug Wasser droht Erstickung oder Darmverschluss. Nicht bei Schluckstörungen, Engstellen in Speiseröhre oder Darm, Blut im Stuhl oder plötzlich verändertem Stuhlgang. Medikamente eine Stunde versetzt nehmen. Nicht mit Mitteln gegen Durchfall wie Loperamid kombinieren. Diabetiker prüfen den Blutzucker. Nicht unter sechs Jahren, Schwangere und Stillende fragen nach. Nach drei Tagen ohne Wirkung zum Arzt.',
    fachleute:
        'Das HMPC erkennt Flohsamenschalen bei gewohnheitsmäßiger Verstopfung an und wenn weicher Stuhl erwünscht ist. Außerdem nennt es sie als Ergänzung zur Ernährung bei erhöhtem Cholesterin.',
    hilft: ['verdauung'],
    jahr:
        'Flohsamen kannst du das ganze Jahr nutzen, besonders auf Reisen und im Winter, wenn du dich weniger bewegst und weniger Gemüse isst.',
    bild: AktenBild(
        datei: 'heilkunde/flohsamen.webp',
        breite: 810,
        hoehe: 1200,
        text: 'Flohsamen, Plantago ovata',
        herkunft: 'Stan Shebs, CC BY-SA 3.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Plantago_ovata_form.jpg'),
  ),
  HeilPflanze(
    id: 'frauenmantel',
    name: 'Frauenmantel',
    lat: 'Alchemilla vulgaris',
    weitere: ['Marienmantel', 'Taumantel', 'Alchemistenkraut', 'Frauenhilf'],
    familie: 'Rosengewächse',
    erkennen:
        'Wie ein gefalteter Umhang sehen die rundlichen Blätter mit ihren sieben bis elf flachen, gezähnten Lappen aus. Morgens glänzen am Rand und in der Mitte oft klare Tropfen. Die Staude wird 10 bis 50 Zentimeter hoch. Von Mai bis August trägt sie viele winzige, gelbgrüne Blüten in lockeren Büscheln. Sie duftet kaum.',
    ort:
        'Er wächst auf feuchten Wiesen, Weiden, an Bächen und in vielen Gärten.',
    monate: [5, 6, 7, 8],
    teile: 'Blühendes Kraut, Blätter',
    schutz: '',
    doppel: [
      Doppelgaenger('Scharfer Hahnenfuß', 'Ranunculus acris',
          'Seine Blätter sind bis fast zum Grund in schmale Zipfel zerteilt und nicht gefaltet. Er blüht glänzend gelb und enthält frisch einen scharfen Saft, der Haut und Schleimhaut reizt.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_ranunculus_acris.webp',
              breite: 960,
              hoehe: 1200,
              text: 'Scharfer Hahnenfuß, Ranunculus acris, giftig',
              herkunft:
                  'Dominicus Johannes Bergsma, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Scherpe_boterbloem_(Ranunculus_acris)_01.JPG'))
    ],
    nutzen:
        'Die Tropfen auf seinen Blättern faszinierten die Alchemisten, die daraus angeblich den Stein der Weisen gewinnen wollten. Daher kommt der Name Alchemilla. Die gefalteten Blätter erinnerten die Menschen an den Schutzmantel Marias. Traditionell ist er ein Kraut für Frauen und wird als Tee bei krampfartigen Beschwerden während der Regel und in den Wechseljahren getrunken. Wegen seiner Gerbstoffe nutzt man ihn auch bei leichtem Durchfall.',
    zubereitung:
        'Übergieße zwei Teelöffel getrocknetes Kraut mit 150 Millilitern heißem Wasser, lass es zehn Minuten ziehen und seihe ab. Trinke bis zu drei Tassen am Tag, am besten zwischen den Mahlzeiten. Der abgekühlte Tee eignet sich auch zum Spülen bei gereiztem Zahnfleisch.',
    achtung:
        'In Schwangerschaft und Stillzeit trinkst du ihn nur nach Rücksprache mit Hebamme oder Arztpraxis. Für Kinder unter zwölf Jahren wird er nicht empfohlen. Durchfall über drei bis vier Tage, mit Blut oder Fieber gehört zum Arzt, ebenso starke oder ungewohnte Blutungen. Gerbstoffe können die Aufnahme von Medikamenten bremsen, halte etwas Abstand.',
    fachleute:
        'Die deutsche Kommission E nannte Frauenmantelkraut 1986 bei leichten, unspezifischen Durchfallerkrankungen.',
    hilft: ['frauen', 'verdauung', 'mund'],
    jahr:
        'Im Mai kommen zarte Blätter in den Salat, und zur Blüte im Juni schneidest du das Kraut für den Teevorrat.',
    bild: AktenBild(
        datei: 'heilkunde/frauenmantel.webp',
        breite: 960,
        hoehe: 782,
        text: 'Frauenmantel, Alchemilla vulgaris',
        herkunft: 'Krzysztof Golik, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Alchemilla_vulgaris_in_Cardaillac_(1).jpg'),
  ),
  HeilPflanze(
    id: 'gaensebluemchen',
    name: 'Gänseblümchen',
    lat: 'Bellis perennis',
    weitere: ['Maßliebchen', 'Tausendschön', 'Augenblümchen', 'Marienblümchen'],
    familie: 'Korbblütler',
    erkennen:
        'Das kleine Pflänzchen wird selten höher als 15 Zentimeter. Seine spatelförmigen, leicht gekerbten Blätter liegen als Rosette am Boden. Auf jedem blattlosen Stiel sitzt ein Köpfchen mit gelber Mitte und vielen weißen, oft rosa überhauchten Zungen. Nachts und bei Regen schließt es sich. Es schmeckt mild und etwas nussig.',
    ort: 'Es wächst fast das ganze Jahr auf Rasen, Wiesen und Weiden.',
    monate: [3, 4, 5, 6, 7, 8, 9, 10],
    teile: 'Blüten, junge Blätter',
    schutz: '',
    doppel: [
      Doppelgaenger('Alpenmaßliebchen', 'Bellidiastrum michelii',
          'Es wächst in den Bergen, wird höher und hat größere Blüten auf längeren, behaarten Stielen.')
    ],
    nutzen:
        '„Er liebt mich, er liebt mich nicht“, dieses Spiel mit den weißen Blütenblättern kennt fast jeder. Der lateinische Name „Bellis perennis“ heißt so viel wie die ausdauernde Schöne. Im Jahr 2017 wurde das Gänseblümchen zur Heilpflanze des Jahres gewählt. Traditionell legt man zerdrückte Blüten und Blätter auf kleine Prellungen und Insektenstiche. Als milden Tee nutzt man es bei Husten und in Kuren im Frühling.',
    zubereitung:
        'Übergieße zwei Teelöffel frische oder getrocknete Blüten mit 150 Millilitern heißem Wasser und lass sie zehn Minuten ziehen. Der abgekühlte Tee eignet sich auch für Umschläge. In der Küche streust du frische, gewaschene Blüten über Butterbrot, Suppe oder Salat.',
    achtung:
        'Bei einer Allergie gegen Korbblütler lässt du es besser weg. Sammle nicht auf Hundewiesen und gespritztem Rasen. Größere Mengen als Tee sind in Schwangerschaft und Stillzeit und bei kleinen Kindern nicht geprüft, frage also vorher. Leg nichts Rohes auf offene Wunden.',
    fachleute: '',
    hilft: ['haut', 'husten'],
    jahr:
        'Vom ersten warmen Märztag bis in den Spätherbst findest du frische Blüten, und geschlossene Knospen kannst du wie Kapern einlegen.',
    bild: AktenBild(
        datei: 'heilkunde/gaensebluemchen.webp',
        breite: 960,
        hoehe: 720,
        text: 'Gänseblümchen, Bellis perennis',
        herkunft: 'Stefan.lefnaer, CC BY-SA 4.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Bellis_perennis_sl1.jpg'),
  ),
  HeilPflanze(
    id: 'enzian',
    name: 'Gelber Enzian',
    lat: 'Gentiana lutea',
    weitere: ['Bitterwurz', 'Fieberwurz', 'Hochwurz', 'Großer Enzian'],
    familie: 'Enziangewächse',
    erkennen:
        'Stattlich steht der Gelbe Enzian auf der Bergwiese, oft über einen Meter hoch. Seine großen, bläulich grünen Blätter sind kahl, haben kräftige Bogennerven und sitzen sich immer genau zu zweit gegenüber. Goldgelbe Blüten stehen in dichten Ringen übereinander. Bis zur ersten Blüte können viele Jahre vergehen. Die dicke Wurzel schmeckt extrem bitter.',
    ort:
        'Er wächst auf kalkreichen Bergwiesen und Weiden in den Alpen, im Jura, im Schwarzwald und auf der Schwäbischen Alb.',
    monate: [],
    teile: 'Wurzel, nur aus Anbau und Apotheke',
    schutz:
        'Gelber Enzian ist besonders geschützt und darf wild weder gepflückt noch ausgegraben werden, nimm nur Wurzel aus der Apotheke.',
    doppel: [
      Doppelgaenger('Weißer Germer', 'Veratrum album',
          'Beim Germer stehen die Blätter einzeln und versetzt rund um den Stängel und sind unten fein behaart, beim Enzian stehen sie kahl in Paaren gegenüber. Germer hat weißliche bis grünliche Blüten und ist lebensgefährlich giftig, schon kleine Mengen der Wurzel können töten.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_veratrum_album.webp',
              breite: 900,
              hoehe: 1200,
              text: 'Weißer Germer, Veratrum album, giftig',
              herkunft: 'Tigerente, CC BY 2.5, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Veratrum_album_Dachstein.jpg'))
    ],
    nutzen:
        'Benannt ist die Gattung nach Gentius, einem König der Illyrer aus der Antike. Schon Dioskurides beschrieb die Wurzel. Sie gehört zu den bittersten Pflanzenteilen überhaupt und wird traditionell bei fehlendem Appetit, Völlegefühl und Blähungen genutzt. Der Enzianschnaps der Alpen wird aus dieser gelben Art gebrannt, obwohl auf vielen Flaschen ein blauer Enzian zu sehen ist.',
    zubereitung:
        'Übergieße einen halben Teelöffel geschnittene Wurzel aus der Apotheke mit einer Tasse heißem Wasser und seihe nach fünf bis zehn Minuten ab. Trink ihn lauwarm und ungesüßt eine halbe Stunde vor dem Essen. Wem das zu bitter ist, der nimmt weniger Wurzel.',
    achtung:
        'Grabe nie selbst, denn Verwechslungen mit Germer enden immer wieder im Krankenhaus. Nicht bei Geschwüren in Magen oder Darm, nicht in Schwangerschaft und Stillzeit, nicht für Kinder und Jugendliche. Empfindliche Menschen bekommen Kopfschmerzen davon. Nach zwei Wochen ohne Besserung zum Arzt. Bei Verdacht auf Vergiftung sofort 112 rufen.',
    fachleute:
        'Das HMPC führt Enzianwurzel als traditionelles Mittel bei leichten Verdauungsbeschwerden und vorübergehender Appetitlosigkeit.',
    hilft: ['magen', 'verdauung'],
    jahr:
        'Im Juli und August lohnt sich eine Bergwanderung zur Blüte, und ein Bittertee aus der Apotheke passt nach den schweren Wintermahlzeiten.',
    bild: AktenBild(
        datei: 'heilkunde/enzian.webp',
        breite: 712,
        hoehe: 950,
        text: 'Gelber Enzian, Gentiana lutea',
        herkunft: 'Bernd Haynold, CC BY-SA 2.5, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Gentiana_lutea_090705.jpg'),
  ),
  HeilPflanze(
    id: 'giersch',
    name: 'Giersch',
    lat: 'Aegopodium podagraria',
    weitere: ['Geißfuß', 'Dreiblatt', 'Zipperleinskraut', 'Gichtkraut'],
    familie: 'Doldenblütler',
    erkennen:
        'Merke dir die Drei. Der Blattstiel ist im Querschnitt dreikantig und hat eine Rinne, das Blatt teilt sich in drei Teile mit meist je drei Teilblättern. Sie sind eiförmig und gesägt. Im Sommer stehen weiße Dolden ohne Hüllblätter auf kantig gefurchten Stängeln. Zerrieben riecht er nach Möhre und Petersilie.',
    ort:
        'Er wächst im Schatten von Hecken, Waldrändern, Parks und fast jedem Garten.',
    monate: [3, 4, 5, 6],
    teile: 'Junge Blätter',
    schutz:
        'Sammle ihn am sichersten im eigenen Garten, wo du die Pflanze das ganze Jahr beobachten kannst.',
    doppel: [
      Doppelgaenger('Hundspetersilie', 'Aethusa cynapium',
          'Ihre Blätter sind fein zerteilt wie Petersilie, unten glänzend, und riechen unangenehm. An den weißen Döldchen hängen außen lange, schmale Hüllblätter herab, die dem Giersch fehlen.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_aethusa_cynapium.webp',
              breite: 712,
              hoehe: 950,
              text: 'Hundspetersilie, Aethusa cynapium, giftig',
              herkunft: 'H. Zell, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Aethusa_cynapium_001.JPG')),
      Doppelgaenger('Gefleckter Schierling', 'Conium maculatum',
          'Er hat fein gefiederte Blätter, einen runden, hohlen Stängel mit roten Flecken und riecht nach Mäuseharn. Schon kleine Mengen können durch Lähmung der Atmung töten.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_conium_maculatum.webp',
              breite: 800,
              hoehe: 1200,
              text: 'Gefleckter Schierling, Conium maculatum, giftig',
              herkunft:
                  'Eric Coombs, Oregon Department of Agriculture, Bugwood.org, CC BY 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Conium_maculatum_5435831.jpg')),
      Doppelgaenger('Wasserschierling', 'Cicuta virosa',
          'Er steht im und am Wasser, hat schmale, scharf gesägte Teilblätter, runde, hohle Blattstiele und eine gekammerte Wurzel. Er ist tödlich giftig, sammle deshalb nie Doldenblütler an Ufern und Gräben.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_cicuta_virosa.webp',
              breite: 960,
              hoehe: 640,
              text: 'Wasserschierling, Cicuta virosa, giftig',
              herkunft:
                  'Krzysztof Ziarnek, Kenraiz, CC BY-SA 4.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Cicuta_virosa_kz08.jpg'))
    ],
    nutzen:
        'Gärtner stöhnen über den Giersch, dabei ist er ein altes Gemüse. Mönche bauten ihn im Mittelalter in ihren Gärten an. Sein lateinischer Artname „podagraria“ erinnert an Podagra, die Gicht im großen Zeh, gegen die man ihn einsetzte. Traditionell legte man zerquetschte Blätter auf schmerzende Gelenke und auf Mückenstiche. Heute schätzt man ihn vor allem in der Küche, denn die jungen Blätter enthalten viel Vitamin C.',
    zubereitung:
        'Pflücke nur junge, noch glänzende Blätter, prüfe bei jedem Stiel die drei Kanten und wasche sie gut. Roh schmecken sie im Salat oder als Pesto, gedünstet wie Spinat. Für einen Umschlag zerstößt du frische Blätter und legst sie kurz auf die heile Haut.',
    achtung:
        'Iss niemals Doldenblütler, die du nicht ganz sicher bestimmen kannst. Schon ein Zweifel reicht, um die Pflanze stehen zu lassen. Bei einer Allergie gegen Sellerie oder Möhre sei vorsichtig. In Schwangerschaft und Stillzeit bleibt es bei kleinen Mengen im Essen. Nach einer Verwechslung rufe sofort 112 oder den Giftnotruf an.',
    fachleute: '',
    hilft: ['gelenke', 'haut'],
    jahr:
        'Vom März bis in den Mai erntest du die zarten Blätter, und wo du regelmäßig schneidest, wachsen auch im Sommer junge nach.',
    bild: AktenBild(
        datei: 'heilkunde/giersch.webp',
        breite: 712,
        hoehe: 950,
        text: 'Giersch, Aegopodium podagraria',
        herkunft: 'Avjoska, CC BY 3.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Naat.IMG_4264.JPG'),
  ),
  HeilPflanze(
    id: 'ginkgo',
    name: 'Ginkgo',
    lat: 'Ginkgo biloba',
    weitere: [
      'Fächerblattbaum',
      'Mädchenhaarbaum',
      'Silberaprikose',
      'Tempelbaum'
    ],
    familie: 'Ginkgogewächse',
    erkennen:
        'Kein anderer Baum hat solche Blätter: Sie sehen aus wie kleine Fächer, oft mit einem Einschnitt in der Mitte, und färben sich im Herbst goldgelb. Der Baum wird über dreißig Meter hoch. Weibliche Bäume tragen gelbliche, pflaumengroße Samen, deren weiche Hülle nach ranziger Butter stinkt.',
    ort:
        'Er kommt aus China und steht bei uns in Parks und an Straßen, weil er Abgase und Hitze gut verträgt.',
    monate: [],
    teile: 'Blätter, nur als geprüftes Mittel',
    schutz:
        'Nutze nur fertige Mittel aus der Apotheke, denn in selbst gesammelten Blättern stecken Ginkgolsäuren, die Allergien auslösen und schaden können.',
    doppel: [],
    nutzen:
        'Ginkgos gab es schon zur Zeit der Dinosaurier, deshalb nennt man sie lebende Fossilien. In Hiroshima trieben Bäume nach der Atombombe wieder aus und wurden zum Zeichen der Hoffnung. Goethe widmete dem geteilten Blatt ein Gedicht. Spezielle Auszüge aus den Blättern werden bei nachlassendem Gedächtnis im Alter genutzt. Pulver aus den Blättern hat eine Tradition bei schweren Beinen und kalten Händen und Füßen.',
    zubereitung:
        'Aus Ginkgo machst du bitte keinen eigenen Tee. Gereinigte Auszüge gibt es als Tabletten oder Tropfen in der Apotheke. Nimm sie nach Packungsbeilage und besprich sie vorher in der Arztpraxis. Meist dauert es mindestens acht Wochen, bis man etwas beurteilen kann.',
    achtung:
        'Ginkgo kann Blutungen fördern. Mit Blutverdünnern wie Phenprocoumon, Dabigatran oder Aspirin nur nach ärztlichem Rat, drei bis vier Tage vor einer Operation absetzen. Nicht mit dem HIV-Mittel Efavirenz. Bei Epilepsie drohen Anfälle. Verboten in der Schwangerschaft, nicht für Stillende und Kinder. Rohe Samen sind giftig. Gedächtnisprobleme immer ärztlich abklären.',
    fachleute:
        'Das HMPC erkennt einen bestimmten gereinigten Trockenauszug bei altersbedingt nachlassender geistiger Leistung und leichter Demenz an. Blattpulver führt es als traditionelles Mittel bei schweren Beinen und kalten Händen und Füßen durch leichte Durchblutungsstörungen.',
    hilft: ['kopf', 'kreislauf'],
    jahr:
        'Such dir einen Ginkgo in deiner Nähe und besuche ihn im Frühling, wenn die Fächer aufgehen, und im November, wenn er golden leuchtet.',
    bild: AktenBild(
        datei: 'heilkunde/ginkgo.webp',
        breite: 960,
        hoehe: 720,
        text: 'Ginkgo, Ginkgo biloba',
        herkunft: 'Fernando Losada Rodríguez, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Ginkgo_biloba.004_-_Ponferrada.jpg'),
  ),
  HeilPflanze(
    id: 'gundermann',
    name: 'Gundermann',
    lat: 'Glechoma hederacea',
    weitere: ['Gundelrebe', 'Erdefeu', 'Soldatenpetersilie', 'Donnerrebe'],
    familie: 'Lippenblütler',
    erkennen:
        'Lange Ausläufer kriechen über den Boden und wurzeln immer wieder an. Die nierenförmigen Blätter sind rundlich gekerbt, oft purpurn angehaucht und sitzen sich paarweise gegenüber. Von März bis Juni stehen blauviolette Lippenblüten auf aufrechten, vierkantigen Trieben. Zerrieben riecht er herb und kräftig, ein wenig nach Minze und Harz.',
    ort: 'Er wächst an Hecken, Waldrändern, Mauern und in schattigen Gärten.',
    monate: [3, 4, 5, 6],
    teile: 'Blühendes Kraut, Blätter',
    schutz: '',
    doppel: [
      Doppelgaenger('Kriechender Günsel', 'Ajuga reptans',
          'Seine Blätter sind länglich und glattrandig statt rund und gekerbt. Der Blüte fehlt die Oberlippe, und er duftet kaum.'),
      Doppelgaenger('Rote Taubnessel', 'Lamium purpureum',
          'Sie wächst aufrecht ohne Ausläufer, und ihre Blüten sind purpurrot.')
    ],
    nutzen:
        'Bevor der Hopfen sich durchsetzte, würzte man vielerorts das Bier mit Gundermann. In der Walpurgisnacht sollte ein Kranz daraus helfen, Hexen zu erkennen. Im Frühling gehörte er mit anderen Wildkräutern in die Suppe am Gründonnerstag. Traditionell nutzt man ihn äußerlich bei schlecht abheilender, gereizter Haut und als Tee bei Husten mit Schleim. Seine Bitterstoffe sollen nach fettem Essen angenehm sein.',
    zubereitung:
        'In der Küche genügen wenige, fein geschnittene Blätter als Gewürz für Quark, Kartoffeln oder Suppe. Für Tee übergießt du einen Teelöffel getrocknetes Kraut mit 150 Millilitern heißem Wasser und lässt es fünf bis zehn Minuten ziehen. Mehr als ein bis zwei Tassen am Tag sollten es nicht sein.',
    achtung:
        'Für Pferde und einige andere Tiere ist Gundermann giftig, verfüttere ihn nicht. Auch du solltest ihn nur in kleinen Mengen essen und nicht als Dauertee trinken. In Schwangerschaft und Stillzeit, bei Kindern sowie bei Leber- oder Nierenleiden verzichtest du darauf. Lege ihn nicht auf offene Wunden.',
    fachleute: '',
    hilft: ['husten', 'haut', 'verdauung'],
    jahr:
        'Ab März pflückst du die ersten würzigen Blätter für die grüne Suppe, und im April freuen sich Hummeln an den Blüten.',
    bild: AktenBild(
        datei: 'heilkunde/gundermann.webp',
        breite: 960,
        hoehe: 1080,
        text: 'Gundermann, Glechoma hederacea',
        herkunft: 'Ivar Leidus, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Glechoma_hederacea_-_Keila.jpg'),
  ),
  HeilPflanze(
    id: 'hagebutte',
    name: 'Hagebutte (Hundsrose)',
    lat: 'Rosa canina',
    weitere: ['Heckenrose', 'Wildrose', 'Hiefe', 'Hetscherl'],
    familie: 'Rosengewächse',
    erkennen:
        'Lange, überhängende Zweige mit hakenförmig gebogenen Stacheln bilden einen Strauch von bis zu drei Metern. Die Blätter bestehen aus fünf bis sieben gesägten Teilblättern. Im Juni öffnen sich zartrosa Blüten mit fünf Blütenblättern und leichtem Duft. Im Herbst leuchten die ovalen, glatten, orangeroten Hagebutten.',
    ort: 'Sie wächst in Hecken, an Waldrändern, Böschungen und auf Weiden.',
    monate: [9, 10, 11],
    teile: 'Reife Früchte',
    schutz: '',
    doppel: [
      Doppelgaenger('Kartoffelrose', 'Rosa rugosa',
          'Sie hat runzelige Blätter, sehr dicht bestachelte Zweige und große, flachrunde Früchte. Auch sie ist essbar.')
    ],
    nutzen:
        'Ein Männlein steht im Walde, so heißt es im Kinderlied, und viele denken dabei an die Hagebutte. Sie ist reich an Vitamin C. Während des Zweiten Weltkriegs sammelten deshalb Familien in England Hagebutten für Sirup, als Südfrüchte fehlten. Traditionell trinkt man den säuerlichen Tee in der Erkältungszeit. Gemahlene Hagebutten werden außerdem gern bei steifen Gelenken genutzt. In Franken füllt man mit dem Mus, dem Hiffenmark, die Faschingskrapfen.',
    zubereitung:
        'Übergieße zwei Teelöffel getrocknete, zerkleinerte Schalen mit 150 Millilitern kochendem Wasser und lass sie 10 bis 15 Minuten ziehen. Für Mus kochst du entkernte Früchte weich und streichst sie durch ein Sieb. Entferne dabei die feinen Härchen im Inneren gründlich.',
    achtung:
        'Die Härchen um die Kerne jucken und reizen Haut und Hals, trage beim Putzen Handschuhe. Sehr große Mengen können abführend wirken. Wer Nierensteine hatte, Blutverdünner nimmt, schwanger ist oder stillt, bespricht Pulver und hohe Mengen vorher. Im Alltag gelten Tee und Mus als gut verträglich, auch für Kinder.',
    fachleute: '',
    hilft: ['erkaeltung', 'gelenke'],
    jahr:
        'Im Juni pflückst du ein paar Blütenblätter für Zucker oder Essig, im Oktober die festen Früchte, und nach dem ersten Frost sind sie weich für Mus.',
    bild: AktenBild(
        datei: 'heilkunde/hagebutte.webp',
        breite: 900,
        hoehe: 1200,
        text: 'Hagebutte (Hundsrose), Rosa canina',
        herkunft: 'Roberta F, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Divlja_ruza_cvijet_270508.jpg'),
  ),
  HeilPflanze(
    id: 'heidelbeere',
    name: 'Heidelbeere',
    lat: 'Vaccinium myrtillus',
    weitere: ['Blaubeere', 'Schwarzbeere', 'Bickbeere', 'Waldbeere'],
    familie: 'Heidekrautgewächse',
    erkennen:
        'Der kleine Strauch wird meist zwanzig bis fünfzig Zentimeter hoch und hat kantige, grüne Zweige. Seine hellgrünen, eiförmigen Blätter sind fein gesägt und fallen im Herbst ab. Aus grünlich rosa Kugelblüten reifen einzelne, blauschwarze Beeren mit hellem Reif. Ihr Saft ist dunkelrot und färbt Zunge und Finger.',
    ort:
        'Sie bedeckt den Boden in lichten Nadelwäldern, Heiden und Bergwäldern mit saurem Boden.',
    monate: [7, 8],
    teile: 'Reife Beeren',
    schutz:
        'Pflücke nur von Hand und für den eigenen Bedarf, in Schutzgebieten ist das Sammeln oft verboten.',
    doppel: [
      Doppelgaenger('Tollkirsche', 'Atropa belladonna',
          'Sie ist eine über einen Meter hohe Staude mit großen, weichen Blättern. Ihre glänzend schwarzen, kirschgroßen Beeren sitzen einzeln in einem grünen Stern aus Kelchblättern, und schon wenige sind für Kinder tödlich.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_atropa_belladonna.webp',
              breite: 960,
              hoehe: 720,
              text: 'Tollkirsche, Atropa belladonna, giftig',
              herkunft:
                  'Joan Simon from Barcelona, España, CC BY-SA 2.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Atropa_belladonna_(16627871072).jpg')),
      Doppelgaenger('Rauschbeere', 'Vaccinium uliginosum',
          'Ihre Zweige sind rund und braun, die Blätter bläulich grün und glattrandig, der Saft ist hell und färbt nicht. Größere Mengen können Übelkeit, Schwindel und Rausch auslösen.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_vaccinium_uliginosum.webp',
              breite: 960,
              hoehe: 720,
              text: 'Rauschbeere, Vaccinium uliginosum, giftig',
              herkunft: 'David Gaya, CC BY-SA 2.5, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Vaccinium_uliginosum_fruit.jpg')),
      Doppelgaenger('Vierblättrige Einbeere', 'Paris quadrifolia',
          'Eine einzige schwarze Beere sitzt über einem Kreuz aus meist vier großen Blättern. Die Pflanze ist krautig und hat keinen holzigen Zweig.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_paris_quadrifolia.webp',
              breite: 960,
              hoehe: 777,
              text: 'Vierblättrige Einbeere, Paris quadrifolia, giftig',
              herkunft: 'George Chernilevsky, gemeinfrei, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Paris_quadrifolia_2011_G1.jpg'))
    ],
    nutzen:
        'Wer als Kind Durchfall hatte, bekam früher oft getrocknete Heidelbeeren zum Kauen. Sie enthalten Gerbstoffe, die zusammenziehen und den Darm beruhigen sollen. Frische Beeren wirken dagegen eher abführend, wenn man viele davon isst. Traditionell spült man mit einem Sud aus getrockneten Beeren auch bei leichten Entzündungen im Mund. Ihr blauer Farbstoff wurde in den Kräuterbüchern der frühen Neuzeit sogar zum Färben empfohlen.',
    zubereitung:
        'Koche einen bis zwei Esslöffel getrocknete Beeren mit einem Viertelliter Wasser auf und lass sie zehn Minuten leise köcheln. Abseihen und lauwarm in kleinen Schlucken trinken oder damit den Mund spülen. Du kannst getrocknete Beeren auch langsam kauen.',
    achtung:
        'Bei Durchfall viel trinken. Für Kinder unter zwölf Jahren ist die Anwendung als Arznei nicht geprüft, frag die Kinderarztpraxis. Hält Durchfall länger als drei Tage an oder kommt Blut oder Fieber dazu, geh zum Arzt. Waldbeeren gründlich waschen, am sichersten ist Erhitzen. In Schwangerschaft und Stillzeit gelten die Beeren als unbedenklich, Tee aus den Blättern ist dagegen nicht zu empfehlen.',
    fachleute:
        'Das HMPC führt getrocknete Heidelbeeren als traditionelles Mittel bei leichtem Durchfall und leichten Entzündungen der Mundschleimhaut.',
    hilft: ['verdauung', 'mund'],
    jahr:
        'Sammle im Juli und August, trockne eine Schale bei niedriger Wärme im Ofen und bewahre sie für den Winter in einem dunklen Glas auf.',
    bild: AktenBild(
        datei: 'heilkunde/heidelbeere.webp',
        breite: 960,
        hoehe: 666,
        text: 'Heidelbeere, Vaccinium myrtillus',
        herkunft: 'Zeynel Cebeci, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Vaccinium_myrtillus_-_Bilberry_03.jpg'),
  ),
  HeilPflanze(
    id: 'himbeere',
    name: 'Himbeere (Blätter)',
    lat: 'Rubus idaeus',
    weitere: ['Hindelbeere', 'Hohlbeere', 'Waldhimbeere', 'Imbeere'],
    familie: 'Rosengewächse',
    erkennen:
        'Himbeeren wachsen als aufrechte Ruten von ein bis zwei Metern mit feinen, weichen Stacheln. Die Blätter bestehen aus drei bis sieben gesägten Fiedern und sind auf der Unterseite auffallend weißfilzig. Kleine weiße Blüten hängen im Frühsommer. Die roten Früchte lösen sich leicht vom Zapfen und sind innen hohl.',
    ort:
        'Wilde Himbeeren stehen auf Waldlichtungen, an Waldwegen und in Gebüschen, vor allem im Bergland.',
    monate: [5, 6, 7],
    teile: 'Junge Blätter, später die Früchte',
    schutz: '',
    doppel: [],
    nutzen:
        'Der Artname erinnert an das Gebirge Ida, wo die Himbeere der Sage nach zuerst gefunden wurde. Während die Früchte jeder kennt, gelten die Blätter in der Volksheilkunde als Kraut für Frauen. Man nutzt sie traditionell bei leichten Krämpfen während der Regel. Wegen ihrer Gerbstoffe dienen sie auch als Spülung für Mund und Hals und als Tee bei leichtem Durchfall. In vielen Haustees geben sie einen milden Geschmack.',
    zubereitung:
        'Übergieße ein bis zwei Teelöffel getrocknete Blätter mit einer Tasse heißem Wasser und lass sie zehn Minuten ziehen. Bei Regelschmerzen trinkst du den Tee warm, bei gereiztem Hals gurgelst du mit dem lauwarmen Aufguss. Trockne die Blätter vorher vollständig, halbwelke sind ungeeignet.',
    achtung:
        'In der Schwangerschaft nur nach Rücksprache mit Hebamme oder Arzt, auch wenn der Tee oft zur Geburtsvorbereitung empfohlen wird. Für Stillzeit, Kinder und Jugendliche fehlen sichere Angaben. Trink ihn mit Abstand zu Eisentabletten, weil Gerbstoffe die Aufnahme bremsen können. Durchfall über drei Tage oder sehr starke Regelschmerzen ärztlich abklären lassen.',
    fachleute:
        'Das HMPC führt Himbeerblätter als traditionelles Mittel bei leichten Regelkrämpfen, leichten Entzündungen in Mund und Rachen und leichtem Durchfall.',
    hilft: ['frauen', 'mund', 'hals', 'verdauung'],
    jahr:
        'Zupfe im Mai und Juni junge Blätter zum Trocknen und nasche im Juli und August die Früchte.',
    bild: AktenBild(
        datei: 'heilkunde/himbeere.webp',
        breite: 960,
        hoehe: 685,
        text: 'Himbeere (Blätter), Rubus idaeus',
        herkunft: 'Kollányi Gábor, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Fert%C5%91di_k%C3%A1rmin_m%C3%A1lna.JPG'),
  ),
  HeilPflanze(
    id: 'holunder',
    name: 'Holunder',
    lat: 'Sambucus nigra',
    weitere: ['Schwarzer Holunder', 'Holler', 'Fliederbeere', 'Holderbusch'],
    familie: 'Moschuskrautgewächse',
    erkennen:
        'Der Strauch oder kleine Baum wird drei bis sieben Meter hoch und hat warzige, graubraune Rinde. In jungen Zweigen steckt weißes Mark. Seine Blätter bestehen meist aus fünf bis sieben gesägten Teilblättern. Im Juni duften große, flache, cremeweiße Blütenschirme. Ab August hängen glänzend schwarze Beeren an roten Stielen herab.',
    ort: 'Er steht an Hecken, Waldrändern, Scheunen und in vielen Gärten.',
    monate: [5, 6, 8, 9],
    teile: 'Blüten, vollreife Beeren (nur gekocht)',
    schutz: '',
    doppel: [
      Doppelgaenger('Zwerg-Holunder (Attich)', 'Sambucus ebulus',
          'Er ist eine krautige Staude ohne Holz und wird selten über anderthalb Meter hoch. Seine Beeren stehen aufrecht, und die Pflanze riecht unangenehm.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_sambucus_ebulus.webp',
              breite: 960,
              hoehe: 640,
              text: 'Zwerg-Holunder (Attich), Sambucus ebulus, giftig',
              herkunft: 'George Chernilevsky, CC BY 4.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Sambucus_ebulus_2026_G1.jpg')),
      Doppelgaenger('Roter Holunder', 'Sambucus racemosa',
          'Er hat gelbliche, kegelförmige Blütenstände, rote Beeren und braunes Mark. Seine Früchte und besonders die Kerne sind roh giftig, lass ihn deshalb stehen.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_sambucus_racemosa.webp',
              breite: 960,
              hoehe: 641,
              text: 'Roter Holunder, Sambucus racemosa, giftig',
              herkunft: 'Flocci Nivis, CC BY 4.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:20220621_Sambucus_racemosa_01.jpg'))
    ],
    nutzen:
        'Neben vielen alten Höfen steht ein Holunder, denn er galt als Schutzbaum des Hauses. Manche bringen seinen Namen mit Frau Holle in Verbindung, und vor dem Busch soll man früher den Hut gezogen haben. Traditionell trinkt man heißen Blütentee, wenn eine Erkältung beginnt und man ins Schwitzen kommen möchte. Aus den Beeren kocht man einen dunklen Saft, der im Winter gern heiß getrunken wird.',
    zubereitung:
        'Übergieße zwei Teelöffel getrocknete Blüten mit 150 Millilitern heißem Wasser, lass sie zehn Minuten ziehen und trinke den Tee möglichst heiß. Danach legst du dich warm zugedeckt ins Bett. Beeren streifst du von den Stielen und kochst sie immer gründlich, bevor du sie genießt.',
    achtung:
        'Rohe Beeren, Blätter, Rinde und unreife Früchte führen zu Erbrechen und Durchfall, auch Stiele gehören nicht in den Topf. Der Blütentee ist als Arznei ab zwölf Jahren gedacht. In Schwangerschaft und Stillzeit fragst du vorher nach. Wird die Erkältung nach einer Woche nicht besser, geh zum Arzt.',
    fachleute:
        'Holunderblüten führt die Europäische Arzneimittel-Agentur als traditionelles pflanzliches Arzneimittel bei ersten Anzeichen einer Erkältung.',
    hilft: ['erkaeltung'],
    jahr:
        'Ende Mai und im Juni sammelst du Blüten für Tee und Sirup, im September kochst du die schwarzen Beeren zu Saft ein.',
    bild: AktenBild(
        datei: 'heilkunde/holunder.webp',
        breite: 960,
        hoehe: 720,
        text: 'Holunder, Sambucus nigra',
        herkunft: 'Wilhelm Zimmerling PAR, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Ruhland,_Ortrander_Str._Abzweig_am_Sch%C3%BCtzenhaus,_Holunder_gegen%C3%BCber_Hausnr._3,_Bl%C3%BCtendolde,_Sp%C3%A4tfr%C3%BChling,_0.jpg'),
  ),
  HeilPflanze(
    id: 'hopfen',
    name: 'Hopfen',
    lat: 'Humulus lupulus',
    weitere: ['Hopfenzapfen', 'Wilder Hopfen', 'Zaunhopfen'],
    familie: 'Hanfgewächse',
    erkennen:
        'Hopfen windet sich im Uhrzeigersinn mehrere Meter hoch an Bäumen und Zäunen empor. Seine Stängel fühlen sich rau an und tragen kleine Kletterhaare. Die Blätter sind handförmig in drei bis fünf Lappen geteilt und am Rand gesägt. An weiblichen Pflanzen hängen im Spätsommer hellgrüne, schuppige Zapfen, die würzig und etwas bitter riechen.',
    ort:
        'Wilder Hopfen wächst in feuchten Auwäldern, Hecken und an Bachufern, angebaut wird er in Gegenden wie der Hallertau.',
    monate: [8, 9],
    teile: 'Reife weibliche Zapfen',
    schutz: '',
    doppel: [
      Doppelgaenger('Rotfrüchtige Zaunrübe', 'Bryonia dioica',
          'Sie klettert mit spiralig gedrehten Ranken, Hopfen hat keine Ranken und windet den ganzen Stängel. Außerdem trägt sie rote Beeren statt grüner Zapfen.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_bryonia_dioica.webp',
              breite: 960,
              hoehe: 720,
              text: 'Rotfrüchtige Zaunrübe, Bryonia dioica, giftig',
              herkunft: 'AnRo0002, CC0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:20170512Bryonia_dioica3.jpg'))
    ],
    nutzen:
        'Schon Hildegard von Bingen schrieb über den Hopfen, und das Reinheitsgebot von 1516 machte ihn zum festen Bestandteil des Bieres. In der Volksheilkunde gilt er als Pflanze für den Abend. Man nutzt die Zapfen traditionell bei innerer Unruhe und wenn das Einschlafen schwerfällt, oft zusammen mit Baldrian oder Melisse. Auch Kissen, die mit Hopfenzapfen gefüllt sind, haben eine lange Tradition. Seine Bitterstoffe sollen außerdem den Appetit anregen.',
    zubereitung:
        'Übergieße einen gehäuften Teelöffel getrocknete Zapfen mit einer Tasse heißem Wasser. Lass den Tee zugedeckt etwa zehn Minuten ziehen und trink ihn eine halbe Stunde vor dem Schlafengehen. Für ein Duftkissen füllst du getrocknete Zapfen in einen kleinen Stoffbeutel.',
    achtung:
        'Nicht in Schwangerschaft und Stillzeit und nicht für Kinder unter zwölf Jahren. Hopfen kann müde machen, also danach nicht Auto fahren. Mit Schlafmitteln, Beruhigungsmitteln oder Alkohol nur nach ärztlichem Rat verbinden. Frische Zapfen können die Haut reizen. Halten die Beschwerden länger als zwei Wochen an, geh zum Arzt.',
    fachleute:
        'Der Ausschuss für pflanzliche Arzneimittel der Europäischen Arzneimittelagentur (HMPC) führt Hopfenzapfen als traditionelles Mittel bei leichten Zeichen von Stress und zur Unterstützung des Schlafs.',
    hilft: ['schlaf', 'unruhe'],
    jahr:
        'Im April schmecken die jungen Triebe wie Spargel, im September trocknest du die Zapfen und im Winter nähst du daraus ein Schlafkissen.',
    bild: AktenBild(
        datei: 'heilkunde/hopfen.webp',
        breite: 800,
        hoehe: 1200,
        text: 'Hopfen, Humulus lupulus',
        herkunft: 'JackyM59, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Inflorescences_femelles_de_houblon_(Humulus_lupulus)_01.jpg'),
  ),
  HeilPflanze(
    id: 'huflattich',
    name: 'Huflattich',
    lat: 'Tussilago farfara',
    weitere: ['Brustlattich', 'Sommertürchen', 'Hustenblume', 'Eselsfuß'],
    familie: 'Korbblütler',
    erkennen:
        'Noch vor den Blättern erscheinen ab Februar gelbe Blüten auf schuppigen, rötlichen Stielen. Erst danach wachsen die rundlichen Blätter, die wie ein Hufabdruck geformt sind. Sie werden etwa so groß wie eine Hand, tragen schwärzliche Zähnchen am Rand und unten einen weißen Filz. Die Blüten duften leicht nach Honig.',
    ort:
        'Er besiedelt als einer der Ersten kahle, lehmige Böschungen, Kiesgruben und Wegränder.',
    monate: [],
    teile: 'Früher Blätter und Blüten, heute nicht mehr selbst sammeln',
    schutz:
        'Sammle ihn nicht für Tee, denn die Wildpflanze enthält leberschädliche Stoffe, deren Menge du nicht erkennen kannst.',
    doppel: [
      Doppelgaenger('Weiße Pestwurz', 'Petasites albus',
          'Ihre Blätter werden größer, haben keine schwärzlichen Randzähne, und sie blüht weißlich in dichten Trauben. Sie enthält leberschädliche Pyrrolizidinalkaloide.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_petasites_albus.webp',
              breite: 960,
              hoehe: 717,
              text: 'Weiße Pestwurz, Petasites albus, giftig',
              herkunft: 'Opioła Jerzy, CC BY 2.5, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Petasites_albus_a1.jpg')),
      Doppelgaenger('Gewöhnliche Pestwurz', 'Petasites hybridus',
          'Ihre Blätter können breiter als ein halber Meter werden, der Stiel hat oben eine Rinne, und die rötlichen Blüten stehen zu vielen an einem Stängel. Huflattich hat je Stiel nur eine gelbe Blüte.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_petasites_hybridus.webp',
              breite: 900,
              hoehe: 1200,
              text: 'Gewöhnliche Pestwurz, Petasites hybridus, giftig',
              herkunft: 'TeunSpaans, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Petasites_hybridus_spike.jpg'))
    ],
    nutzen:
        '„Tussis“ heißt auf Lateinisch Husten, und genau dafür war der Huflattich über viele Jahrhunderte berühmt. Schon in der Antike atmete man den Rauch der Blätter ein. Traditionell trank man ihn als Tee bei Reizhusten und Heiserkeit, weil seine Schleimstoffe angenehm sind. Heute weiß man, dass er Pyrrolizidinalkaloide enthält, die Leber und Erbgut schädigen können. Deshalb ist er aus der Hausapotheke fast verschwunden. Für Bienen bleibt er eine wichtige erste Nahrung.',
    zubereitung:
        'Bereite aus selbst gesammeltem Huflattich keinen Tee zu. Bei trockenem Husten sind Eibisch, Malve oder Spitzwegerich die bessere Wahl. Wer nicht auf ihn verzichten möchte, fragt in der Apotheke nach geprüfter Ware aus Anbau, die von diesen Stoffen weitgehend frei ist.',
    achtung:
        'Nicht in Schwangerschaft und Stillzeit, nicht für Kinder und Jugendliche unter 18 Jahren und nicht bei Leberleiden. Auch bei einer Allergie gegen Korbblütler ist er tabu. Selbst geprüfte Ware darfst du nur kurz verwenden, höchstens 14 Tage. Frage vorher nach, wenn du Medikamente nimmst.',
    fachleute:
        'Die deutsche Kommission E nannte Huflattichblätter 1990 bei Husten und Heiserkeit und warnte zugleich vor den Pyrrolizidinalkaloiden. Arzneien müssen heute einen sehr strengen Grenzwert einhalten.',
    hilft: ['husten'],
    jahr:
        'Ab Ende Februar kannst du nach seinen gelben Blüten Ausschau halten, sie zeigen dir, dass der Frühling beginnt.',
    bild: AktenBild(
        datei: 'heilkunde/huflattich.webp',
        breite: 960,
        hoehe: 727,
        text: 'Huflattich, Tussilago farfara',
        herkunft: 'Andreas Trepte, CC BY-SA 2.5, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Coltsfoot.jpg'),
  ),
  HeilPflanze(
    id: 'ingwer',
    name: 'Ingwer',
    lat: 'Zingiber officinale',
    weitere: ['Ingwerwurzel', 'Ingber'],
    familie: 'Ingwergewächse',
    erkennen:
        'Über der Erde sieht Ingwer aus wie Schilf, mit langen, schmalen Blättern an Scheinstängeln von etwa einem Meter Höhe. Bekannt ist der knollige, verzweigte Wurzelstock mit dünner, hellbrauner Haut. Innen ist er gelb, saftig und faserig. Er duftet frisch nach Zitrone und schmeckt scharf.',
    ort:
        'Ingwer wird in den Tropen angebaut, vor allem in Indien, China, Nigeria und Peru, bei uns wächst er nur warm im Topf.',
    monate: [],
    teile: 'Wurzelstock',
    schutz: '',
    doppel: [],
    nutzen:
        'In Indien und China gehört Ingwer seit Jahrtausenden in Küche und Heilkunde. Chinesische Seeleute sollen ihn auf Reisen gekaut haben, und im Mittelalter war er in Europa ein kostbares Gewürz. Traditionell nutzt man ihn bei Übelkeit auf Reisen, bei Blähungen und Völlegefühl. Viele trinken ihn im Winter, weil er von innen wärmt. Auch bei leichten Gelenkschmerzen und Erkältung hat er eine lange Geschichte.',
    zubereitung:
        'Schneide vier bis fünf dünne Scheiben frischen Ingwer ab, übergieße sie mit einer großen Tasse heißem Wasser und lass sie zehn Minuten ziehen. Etwas Zitrone und Honig runden den Geschmack ab. Vor einer Reise trinkst du den Tee etwa eine Stunde vor der Abfahrt.',
    achtung:
        'Wer Blutverdünner wie Phenprocoumon nimmt oder vor einer Operation steht, spricht größere Mengen und Kapseln vorher ärztlich ab. Bei Gallensteinen und empfindlichem Magen ist Vorsicht nötig, Sodbrennen ist möglich. In Schwangerschaft und Stillzeit nur als Gewürz oder nach ärztlichem Rat. Als Arznei nicht für Kinder und Jugendliche. Honig nie für Babys.',
    fachleute:
        'Das HMPC erkennt Ingwerpulver zur Vorbeugung von Übelkeit und Erbrechen bei Reisekrankheit an. Traditionell geführt wird Ingwer bei leichten Bauchkrämpfen, Blähungen, Appetitmangel, leichten Gelenkschmerzen und Erkältung.',
    hilft: ['magen', 'verdauung', 'erkaeltung', 'gelenke'],
    jahr:
        'Lege im Februar ein Stück mit hellen Knospen in einen Topf, halte es warm und feucht und ernte im Oktober deinen eigenen Ingwer.',
    bild: AktenBild(
        datei: 'heilkunde/ingwer.webp',
        breite: 900,
        hoehe: 1200,
        text: 'Ingwer, Zingiber officinale',
        herkunft: 'Khlshnuramalina, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Ginger_(Zingiber_officinale).jpg'),
  ),
  HeilPflanze(
    id: 'islaendisch_moos',
    name: 'Isländisch Moos',
    lat: 'Cetraria islandica',
    weitere: ['Isländische Flechte'],
    familie: 'Schüsselflechtengewächse',
    erkennen:
        'Obwohl es so heißt, ist es kein Moos, sondern eine Flechte, also eine Gemeinschaft aus Pilz und Alge. Es bildet steife, strauchige Polster von vier bis zwölf Zentimetern Höhe. Die rinnenartigen Lappen sind oben olivgrün bis braun, unten heller mit weißen Flecken. Am Rand sitzen kurze Wimpern.',
    ort:
        'Es wächst auf mageren Böden in Heiden, Kiefernwäldern, im Gebirge und im hohen Norden.',
    monate: [],
    teile: 'Ganze, getrocknete Flechte',
    schutz:
        'In Deutschland sind alle heimischen Moosflechten besonders geschützt, darum bekommst du es nur in Apotheke oder Drogerie.',
    doppel: [
      Doppelgaenger('Echte Rentierflechte', 'Cladonia rangiferina',
          'Sie ist graugrün bis silbrig und fein verzweigt wie ein kleines Bäumchen, ohne flache Lappen. Auch sie ist geschützt.')
    ],
    nutzen:
        'In Island und Skandinavien mahlte man die getrocknete Flechte in Hungerjahren und streckte damit das Mehl für Brot und Brei. Vorher musste man sie lange wässern, damit sie nicht so bitter schmeckt. Traditionell nutzt man Isländisch Moos bei trockenem Reizhusten, Heiserkeit und rauem Hals. Wer viel spricht oder singt, kennt es als Lutschpastille. Wegen seiner Bitterstoffe trinkt man es auch bei vorübergehend fehlendem Appetit.',
    zubereitung:
        'Übergieße ein bis zwei Teelöffel zerkleinerte Flechte mit 150 Millilitern kochendem Wasser und lass sie zehn Minuten ziehen. Der Tee wird leicht schleimig und schmeckt bitter. Unterwegs sind Pastillen aus der Apotheke praktisch, die du langsam im Mund zergehen lässt.',
    achtung:
        'Pastillen und Tee sind ab sechs Jahren gedacht, gegen Appetitlosigkeit nur für Erwachsene. In Schwangerschaft und Stillzeit fragst du vorher nach. Halte zu anderen Medikamenten etwas Abstand, weil Schleimstoffe ihre Aufnahme verzögern können. Bei Atemnot, Fieber oder Beschwerden über eine Woche gehst du zum Arzt.',
    fachleute:
        'Die Europäische Arzneimittel-Agentur führt Isländisch Moos als traditionelles pflanzliches Arzneimittel bei Reizungen in Mund und Rachen mit trockenem Husten und bei vorübergehender Appetitlosigkeit.',
    hilft: ['husten', 'hals', 'mund', 'magen'],
    jahr:
        'Auf einer Wanderung im Gebirge kannst du die Flechte das ganze Jahr über entdecken, anschauen und stehen lassen.',
    bild: AktenBild(
        datei: 'heilkunde/islaendisch_moos.webp',
        breite: 760,
        hoehe: 704,
        text: 'Isländisch Moos, Cetraria islandica',
        herkunft: 'Vesa Oikonen, CC0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Cetraria_islandica_islandica_307458197.jpg'),
  ),
  HeilPflanze(
    id: 'kamille',
    name: 'Kamille',
    lat: 'Matricaria chamomilla',
    weitere: ['Echte Kamille', 'Feldkamille', 'Hermel'],
    familie: 'Korbblütler',
    erkennen:
        'Die Pflanze wird 15 bis 50 Zentimeter hoch und ist fein verzweigt. Ihre Blätter sind in fadendünne Zipfel geteilt. Um die gelbe, gewölbte Mitte stehen weiße Blütenblätter, die sich später nach unten legen. Schneidest du den Blütenkopf längs auf, ist er innen hohl. Zerrieben duftet er süß und würzig.',
    ort:
        'Sie wächst auf Äckern, an Feldrändern, auf Brachen und an sonnigen Wegen.',
    monate: [5, 6, 7],
    teile: 'Blütenköpfe',
    schutz: '',
    doppel: [
      Doppelgaenger('Stinkende Hundskamille', 'Anthemis cotula',
          'Ihr Blütenboden ist innen mit Mark gefüllt, und sie riecht unangenehm. Sie kann Haut und Schleimhäute stark reizen.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_anthemis_cotula.webp',
              breite: 960,
              hoehe: 720,
              text: 'Stinkende Hundskamille, Anthemis cotula, giftig',
              herkunft:
                  'NY State IPM Program at Cornell University from New York, USA, CC BY 2.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Anthemis_cotula_-_flowers_(18716233086).jpg')),
      Doppelgaenger('Geruchlose Kamille', 'Tripleurospermum inodorum',
          'Sie duftet kaum, und ihr Blütenboden ist gefüllt statt hohl. Für Tee bringt sie nichts.')
    ],
    nutzen:
        'Kaum eine Pflanze steht in so vielen Küchenschränken wie die Kamille. Ihr Name geht auf ein griechisches Wort zurück, das „Erdapfel“ bedeutet, weil die Blüten ein wenig nach Apfel duften. Schon in der Antike war sie bekannt. Traditionell nutzt man sie bei Blähungen und leichten Krämpfen im Bauch, zum Einatmen bei Schnupfen, zum Spülen bei gereiztem Zahnfleisch und für Bäder bei leicht entzündeter Haut.',
    zubereitung:
        'Für eine Tasse Tee übergießt du einen Esslöffel getrocknete Blüten mit 150 Millilitern heißem Wasser. Lass den Tee zugedeckt etwa zehn Minuten ziehen, dann gieße ihn ab. Lauwarm eignet er sich auch zum Spülen und Gurgeln oder für einen Umschlag auf gereizter Haut.',
    achtung:
        'Wer auf Korbblütler wie Beifuß oder Arnika allergisch ist, sollte Kamille meiden. Bring den Tee nie in die Augen, er kann sie reizen. Sprich in Schwangerschaft und Stillzeit, bei kleinen Kindern und bei Blutverdünnern vorher mit Arztpraxis oder Apotheke. Kinder dürfen nur unter Aufsicht inhalieren, denn heißes Wasser verbrüht schnell.',
    fachleute:
        'Der Pflanzenausschuss der Europäischen Arzneimittel-Agentur führt Kamillenblüten als traditionelles pflanzliches Arzneimittel, unter anderem bei leichten Bauchbeschwerden, Erkältung und kleinen Entzündungen in Mund und Haut.',
    hilft: ['magen', 'verdauung', 'erkaeltung', 'haut', 'mund'],
    jahr:
        'Im Frühsommer pflückst du die frisch geöffneten Köpfchen an einem trockenen Vormittag, und im Winter hast du daraus Tee und Dampfbad.',
    bild: AktenBild(
        datei: 'heilkunde/kamille.webp',
        breite: 886,
        hoehe: 1200,
        text: 'Kamille, Matricaria chamomilla',
        herkunft: 'Alvesgaspar, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Matricaria_February_2008-1.jpg'),
  ),
  HeilPflanze(
    id: 'kapuzinerkresse',
    name: 'Kapuzinerkresse',
    lat: 'Tropaeolum majus',
    weitere: ['Große Kapuzinerkresse', 'Blutblume', 'Salatblume'],
    familie: 'Kapuzinerkressengewächse',
    erkennen:
        'Kapuzinerkresse kriecht oder klettert mit saftigen Stängeln bis zu drei Meter weit. Ihre Blätter sind rund wie kleine Schirme, der Stiel sitzt fast in der Mitte, und Wasser perlt von ihnen ab. Die Blüten leuchten gelb, orange oder rot und haben hinten einen langen Sporn. Alles schmeckt scharf wie Kresse.',
    ort:
        'Ihre Vorfahren stammen aus den Anden, bei uns wächst sie in Gärten und Balkonkästen und erfriert beim ersten Frost.',
    monate: [],
    teile: 'Blätter, Blüten und grüne Früchte',
    schutz: '',
    doppel: [
      Doppelgaenger('Kreuzblättrige Wolfsmilch', 'Euphorbia lathyris',
          'Ihre grünen Früchte sehen Kapern ähnlich und werden mit den Früchten der Kapuzinerkresse verwechselt. Beim Anritzen tritt weißer, ätzender Milchsaft aus, bei Kapuzinerkresse nie.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_euphorbia_lathyris.webp',
              breite: 960,
              hoehe: 790,
              text: 'Kreuzblättrige Wolfsmilch, Euphorbia lathyris, giftig',
              herkunft:
                  'Dominicus Johannes Bergsma, CC BY-SA 4.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Kruisbladige_wolfsmelk_(Euphorbia_lathyris)_(d.j.b.).jpg'))
    ],
    nutzen:
        'Im 17. Jahrhundert brachten Seefahrer die Pflanze aus Südamerika nach Europa. Die Form der Blüte erinnerte an die Kapuze der Mönche, so kam sie zu ihrem Namen. In den Anden nutzte man sie zur Pflege von Wunden. Bei uns wird sie traditionell bei Erkältungen und leichten Beschwerden der Harnwege geschätzt. Verantwortlich für die Schärfe sind Senföle, die im Labor manche Keime hemmen.',
    zubereitung:
        'Mische täglich ein paar junge Blätter und zwei bis drei Blüten unter Salat, Quark oder Butterbrot. Grüne Früchte kannst du in Essig einlegen und wie Kapern essen. Iss sie am besten frisch, denn beim Kochen geht die Schärfe verloren.',
    achtung:
        'Bei Geschwüren in Magen oder Darm und bei Nierenkrankheiten nicht geeignet. Säuglinge und kleine Kinder sollten sie nicht als Mittel bekommen. In Schwangerschaft und Stillzeit nur in kleinen Küchenmengen. Zu viel reizt Magen und Haut. Brennen beim Wasserlassen mit Fieber, Blut im Urin oder Flankenschmerz klärt der Arzt ab.',
    fachleute:
        'Die Kommission E bewertete Kapuzinerkresse positiv zur Unterstützung bei Infekten der Harnwege und bei Katarrhen der Atemwege.',
    hilft: ['blase', 'erkaeltung'],
    jahr:
        'Lege die Samen Mitte Mai in die Erde, ernte von Juni bis zum Frost und hebe im Herbst eigene Samen für das nächste Jahr auf.',
    bild: AktenBild(
        datei: 'heilkunde/kapuzinerkresse.webp',
        breite: 960,
        hoehe: 878,
        text: 'Kapuzinerkresse, Tropaeolum majus',
        herkunft: 'George Chernilevsky, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Tropaeolum_majus_2005_G1.jpg'),
  ),
  HeilPflanze(
    id: 'kiefer',
    name: 'Kiefer',
    lat: 'Pinus sylvestris',
    weitere: ['Föhre', 'Waldkiefer', 'Forche', 'Kienbaum'],
    familie: 'Kieferngewächse',
    erkennen:
        'An der leuchtend orangeroten, dünnen Rinde im oberen Teil des Stammes erkennst du die Waldkiefer schon von weitem. Ihre blaugrünen Nadeln sind vier bis sieben Zentimeter lang, leicht gedreht und stehen immer zu zweit zusammen. Die kleinen, eiförmigen Zapfen hängen an kurzen Stielen. Es duftet nach Harz.',
    ort:
        'Auf sandigen, trockenen Böden bildet sie große Wälder, vor allem in Brandenburg und der Lausitz.',
    monate: [4, 5],
    teile: 'Junge Triebe und Nadeln',
    schutz:
        'Sammle nur mit Erlaubnis und wenige Seitentriebe, der Mitteltrieb bleibt immer am Baum.',
    doppel: [
      Doppelgaenger('Europäische Eibe', 'Taxus baccata',
          'Ihre kurzen, flachen, weichen Nadeln sitzen einzeln in zwei Reihen am Zweig, nie zu zweit in einer Hülle. Sie riecht nicht nach Harz und ist tödlich giftig.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_taxus_baccata.webp',
              breite: 960,
              hoehe: 720,
              text: 'Europäische Eibe, Taxus baccata, giftig',
              herkunft: '4028mdk09, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Eibe_Samen_mit_Samenmantel.JPG'))
    ],
    nutzen:
        'Kiefernholz mit viel Harz spendete als Kienspan jahrhundertelang Licht in den Stuben. Im 19. Jahrhundert kamen Bäder mit Kiefernnadeln in vielen Kurorten in Mode. Traditionell nutzt man die jungen Triebe als Tee oder Sirup bei Husten und Schnupfen. Salben und Bäder mit Kiefernöl sollen verspannte Muskeln lockern. Ein Spaziergang im Kiefernwald tut vielen Menschen schon durch den Duft gut.',
    zubereitung:
        'Übergieße einen Teelöffel zerkleinerte Triebe mit einer Tasse heißem Wasser, lass sie zugedeckt zehn Minuten ziehen und süße mit Honig. Für ein Fußbad kochst du eine Handvoll Nadeln in einem Liter Wasser auf und gibst den Sud dazu.',
    achtung:
        'Bei Asthma und Keuchhusten können Dämpfe und Öl die Atemwege verkrampfen. Kiefernöl nie im Gesicht von Babys und Kleinkindern anwenden und nie einnehmen. Auf gereizte Haut und in die Augen darf es nicht. Vollbäder nicht bei Fieber oder Herzschwäche. In Schwangerschaft und Stillzeit vorher ärztlich fragen. Harz kann Allergien auslösen.',
    fachleute:
        'Die Kommission E bewertete Kiefernsprossen und Kiefernnadelöl positiv bei Katarrhen der Atemwege und äußerlich bei leichten Muskel- und Nervenschmerzen.',
    hilft: ['husten', 'erkaeltung', 'gelenke'],
    jahr:
        'Im Mai erntest du junge Triebe, im Sommer atmest du den Duft im warmen Wald und im Winter gönnst du dir ein Fußbad mit Nadeln.',
    bild: AktenBild(
        datei: 'heilkunde/kiefer.webp',
        breite: 960,
        hoehe: 720,
        text: 'Kiefer, Pinus sylvestris',
        herkunft: 'AnRo0002, CC0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:20160118Pinus_sylvestris2.jpg'),
  ),
  HeilPflanze(
    id: 'knoblauch',
    name: 'Knoblauch',
    lat: 'Allium sativum',
    weitere: ['Knofel', 'Knobloch', 'Bauerntheriak', 'Stinkzwiebel'],
    familie: 'Amaryllisgewächse',
    erkennen:
        'Knoblauch bildet eine Zwiebel aus mehreren Zehen, die von papierartiger, weißer bis rötlicher Haut umhüllt sind. Darüber stehen flache, graugrüne Blätter und ein runder Stiel. Manche Pflanzen tragen oben eine Dolde mit kleinen Brutzwiebeln. Verletzt man eine Zehe, riecht es sofort scharf und unverkennbar.',
    ort:
        'Er stammt aus Mittelasien und wächst bei uns in sonnigen Gartenbeeten.',
    monate: [],
    teile: 'Zehen der Zwiebel',
    schutz: '',
    doppel: [
      Doppelgaenger('Herbstzeitlose', 'Colchicum autumnale',
          'Ihre Knolle in Wiesen wurde schon mit wildem Knoblauch verwechselt. Sie hat keine Zehen und riecht nicht nach Knoblauch, schon kleine Mengen sind tödlich.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_colchicum_autumnale.webp',
              breite: 960,
              hoehe: 771,
              text: 'Herbstzeitlose, Colchicum autumnale, giftig',
              herkunft: 'Wolfgang Moroder, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Colchicum_autumnale_Pilat.jpg'))
    ],
    nutzen:
        'Der Grieche Herodot berichtet, dass die Arbeiter beim Bau der Pyramiden Knoblauch, Zwiebeln und Rettich bekamen. Im Grab des Tutanchamun fand man ebenfalls Knoblauch. In Europa hieß er „Bauerntheriak“, also das Allheilmittel der kleinen Leute. Traditionell nutzt man ihn bei Erkältungen und für gesunde Gefäße, immer zusammen mit guter Ernährung und Bewegung. Nebenbei macht er fast jedes Essen besser.',
    zubereitung:
        'Zerdrücke eine Zehe, lass sie zehn Minuten liegen und gib sie erst am Ende in Suppe, Quark oder Salat. So bleiben mehr Schwefelstoffe erhalten. Lege Knoblauch nie längere Zeit ungekühlt in Öl ein, darin können sich gefährliche Keime bilden.',
    achtung:
        'Größere Mengen und Kapseln können Blutungen verstärken. Nimmst du Blutverdünner oder Mittel wie Aspirin, sprich vorher mit deiner Ärztin. Sieben Tage vor einer Operation keinen Knoblauch essen. Mit dem HIV-Mittel Saquinavir darf er nicht kombiniert werden. In Schwangerschaft, Stillzeit und für Kinder nur in Küchenmengen. Nie roh auf die Haut binden, das verätzt.',
    fachleute:
        'Das HMPC führt Knoblauch als traditionelles Mittel, das die Vorbeugung gegen Arterienverkalkung unterstützt und Beschwerden bei Erkältung lindert.',
    hilft: ['kreislauf', 'erkaeltung'],
    jahr:
        'Stecke die Zehen im Oktober in die Erde, ernte die Knollen im Juli, wenn das Laub gelb wird, und flechte sie zu einem Zopf.',
    bild: AktenBild(
        datei: 'heilkunde/knoblauch.webp',
        breite: 960,
        hoehe: 640,
        text: 'Knoblauch, Allium sativum',
        herkunft: 'Ivar Leidus, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Garlic_bulbs_and_cloves.jpg'),
  ),
  HeilPflanze(
    id: 'koenigskerze',
    name: 'Königskerze',
    lat: 'Verbascum densiflorum',
    weitere: [
      'Großblütige Königskerze',
      'Wollblume',
      'Himmelbrand',
      'Wetterkerze'
    ],
    familie: 'Braunwurzgewächse',
    erkennen:
        'Im ersten Jahr siehst du nur eine große Rosette aus dicken, wolligen Blättern. Im zweiten Jahr wächst daraus ein kerzengerader Stängel von ein bis zwei Metern Höhe. Dicht an dicht sitzen daran hellgelbe, flache Blüten mit fünf Blütenblättern. Sie duften zart nach Honig und öffnen sich nach und nach.',
    ort:
        'Sie mag sonnige, trockene Böschungen, Schuttplätze, Kiesflächen und Gärten.',
    monate: [7, 8],
    teile: 'Gelbe Blüten ohne Kelch',
    schutz: '',
    doppel: [
      Doppelgaenger('Roter Fingerhut (Blattrosette)', 'Digitalis purpurea',
          'Im ersten Jahr ähneln sich die Rosetten. Fingerhutblätter sind dünner, nur samtig und am Rand gekerbt, die der Königskerze sind dick und filzig wie eine Wolldecke. Sammle nur Blüten von blühenden Pflanzen, dann gibt es keine Verwechslung.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_digitalis_purpurea.webp',
              breite: 800,
              hoehe: 1200,
              text: 'Roter Fingerhut, Digitalis purpurea, giftig',
              herkunft:
                  'Kuebi = Armin Kübelbeck, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Digitalis_purpurea_01.jpg'))
    ],
    nutzen:
        'Die trockenen Stängel tauchte man einst in Pech oder Wachs und zündete sie als Fackel an. In katholischen Gegenden steckt die Königskerze bis heute in der Mitte des Kräuterstraußes, der zu Mariä Himmelfahrt geweiht wird. Traditionell nutzt man die Blüten als milden Tee bei rauem Hals, trockenem Husten und Erkältung. Ihre Schleimstoffe sollen den gereizten Rachen beruhigen. Oft mischt man sie mit Malve und Eibisch.',
    zubereitung:
        'Zupfe an einem trockenen Vormittag frisch geöffnete Blüten und trockne sie rasch, damit sie gelb bleiben. Nimm einen Esslöffel auf 150 Milliliter heißes Wasser, 10 bis 15 Minuten Ziehzeit. Gieße den Tee durch ein feines Tuch, weil kleine Härchen im Hals kratzen können.',
    achtung:
        'Nutze nur die Blüten, die Samen sind giftig. Als Arznei ist der Tee ab zwölf Jahren gedacht. In Schwangerschaft und Stillzeit fragst du vorher nach. Wer empfindliche Haut hat, kann auf die feinen Blatthaare mit Juckreiz reagieren. Nach einer Woche ohne Besserung oder bei Fieber gehst du zum Arzt.',
    fachleute:
        'Die Europäische Arzneimittel-Agentur führt Königskerzenblüten als traditionelles pflanzliches Arzneimittel bei Halsschmerzen, die mit trockenem Husten und Erkältung verbunden sind.',
    hilft: ['hals', 'husten', 'erkaeltung'],
    jahr:
        'Vom Juli bis in den August pflückst du jeden Tag ein paar frische Blüten und lässt die Kerze danach für Bienen und Vögel stehen.',
    bild: AktenBild(
        datei: 'heilkunde/koenigskerze.webp',
        breite: 752,
        hoehe: 1200,
        text: 'Königskerze, Verbascum densiflorum',
        herkunft: 'Christian Fischer, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:VerbascumDensiflorum.jpg'),
  ),
  HeilPflanze(
    id: 'kuemmel',
    name: 'Kümmel',
    lat: 'Carum carvi',
    weitere: ['Echter Kümmel', 'Wiesenkümmel', 'Feldkümmel'],
    familie: 'Doldenblütler',
    erkennen:
        'Im ersten Jahr bildet Kümmel nur eine Blattrosette, im zweiten einen kantigen Stängel von 30 bis 80 Zentimetern. Die Blätter sind fein gefiedert, ähnlich wie bei Möhren. Weiße bis rosa Blüten stehen in lockeren Dolden. Seine braunen Früchte sind sichelförmig gebogen, haben helle Rippen und riechen kräftig nach Kümmel.',
    ort:
        'Er kommt auf frischen Wiesen und Weiden vor, besonders im Bergland, und wächst gut im Garten.',
    monate: [],
    teile: 'Reife Früchte',
    schutz:
        'Wegen tödlich giftiger Doppelgänger nimmst du Kümmel besser aus Garten, Laden oder Apotheke.',
    doppel: [
      Doppelgaenger('Gefleckter Schierling', 'Conium maculatum',
          'Er wird bis zwei Meter hoch, hat rote Flecken am kahlen, bereiften Stängel und riecht nach Mäuseharn. Schon kleine Mengen können tödlich sein.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_conium_maculatum.webp',
              breite: 800,
              hoehe: 1200,
              text: 'Gefleckter Schierling, Conium maculatum, giftig',
              herkunft:
                  'Eric Coombs, Oregon Department of Agriculture, Bugwood.org, CC BY 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Conium_maculatum_5435831.jpg')),
      Doppelgaenger('Hundspetersilie', 'Aethusa cynapium',
          'An ihren Döldchen hängen außen lange, schmale Hüllblätter wie ein Bärtchen nach unten. Beim Kümmel fehlen sie meist ganz.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_aethusa_cynapium.webp',
              breite: 712,
              hoehe: 950,
              text: 'Hundspetersilie, Aethusa cynapium, giftig',
              herkunft: 'H. Zell, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Aethusa_cynapium_001.JPG'))
    ],
    nutzen:
        'Kümmel gehört zu den ältesten Gewürzen Europas, und man fand seine Früchte sogar in sehr alten Siedlungen am Wasser. In der deutschen Küche kommt er zu Kohl, Kartoffeln und Brot, und das hat seinen Grund. Traditionell nutzt man ihn, weil schweres und blähendes Essen damit leichter bekommen soll. Als Tee trinkt man ihn bei Blähungen und Völlegefühl. Für den Bauch gibt es außerdem milde Einreibungen mit verdünntem Kümmelöl.',
    zubereitung:
        'Zerdrücke einen Teelöffel Früchte kurz im Mörser, gieße 150 Milliliter heißes Wasser auf und lass alles zugedeckt 10 bis 15 Minuten ziehen. Trinke eine Tasse nach dem Essen. Du kannst die Früchte auch einfach mit dem Kohl kochen.',
    achtung:
        'Verzichte auf Kümmel bei einer Allergie gegen Doldenblütler wie Sellerie, Fenchel, Anis oder Koriander. Kümmeltee als Arznei ist ab zwölf Jahren gedacht. Das reine Öl nimmst du bei Leber- und Gallenleiden nicht ein. In Schwangerschaft und Stillzeit sowie für kleine Kinder holst du vorher Rat. Dauern Beschwerden über zwei Wochen, geh zum Arzt.',
    fachleute:
        'Die Europäische Arzneimittel-Agentur führt Kümmelfrüchte als traditionelles pflanzliches Arzneimittel bei Verdauungsbeschwerden wie Blähungen.',
    hilft: ['verdauung', 'magen'],
    jahr:
        'Im Frühjahr säst du ihn aus, im zweiten Sommer schneidest du die braunen Dolden, und zur Kohlzeit im Winter kommt er in den Topf.',
    bild: AktenBild(
        datei: 'heilkunde/kuemmel.webp',
        breite: 900,
        hoehe: 1200,
        text: 'Kümmel, Carum carvi',
        herkunft: 'H. Zell, CC BY-SA 3.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Carum_carvi_001.JPG'),
  ),
  HeilPflanze(
    id: 'kurkuma',
    name: 'Kurkuma',
    lat: 'Curcuma longa',
    weitere: ['Gelbwurz', 'Gelber Ingwer', 'Safranwurz'],
    familie: 'Ingwergewächse',
    erkennen:
        'Kurkuma wird etwa einen Meter hoch und hat große, breite, hellgrüne Blätter. Die Blüten sitzen in einer dicken Ähre mit weißen und rosa Hochblättern. Der Wurzelstock ähnelt kleinen Ingwerfingern, leuchtet innen aber kräftig orange. Er färbt Finger und Schneidebrett sofort gelb und schmeckt erdig und leicht bitter.',
    ort:
        'Angebaut wird die wärmeliebende Pflanze in Südasien, vor allem in Indien.',
    monate: [],
    teile: 'Wurzelstock, frisch oder als Pulver',
    schutz: '',
    doppel: [],
    nutzen:
        'Seit sehr langer Zeit färbt man in Indien Stoffe und Speisen mit Kurkuma, und bei Hochzeiten wird die Haut des Paares damit bestrichen. Im Ayurveda hat die Wurzel einen festen Platz. Traditionell wird sie bei Völlegefühl, träger Verdauung und Blähungen genutzt. In jedem Currypulver sorgt sie für die gelbe Farbe. Beliebt ist auch die „Goldene Milch“, ein warmes Getränk mit Gewürzen.',
    zubereitung:
        'Für Goldene Milch erwärmst du eine Tasse Milch oder Haferdrink mit einem halben Teelöffel Kurkumapulver, etwas Zimt und einem kleinen Stück Ingwer. Ein paar Minuten leise ziehen lassen und nach Wunsch süßen. Beim Kochen genügt ein halber Teelöffel für ein ganzes Gericht.',
    achtung:
        'Als Gewürz ist Kurkuma gut verträglich. Hoch dosierte Kapseln, vor allem mit schwarzem Pfeffer, wurden mit Leberschäden in Verbindung gebracht. Nicht bei Gallensteinen, verschlossenen Gallenwegen oder Leberkrankheiten als Mittel nehmen. Wer Blutverdünner oder andere Medikamente braucht, fragt vorher nach. In Schwangerschaft, Stillzeit und bei Kindern nur als Gewürz.',
    fachleute:
        'Das HMPC führt Kurkuma für Erwachsene als traditionelles Mittel bei leichten Verdauungsbeschwerden wie Völlegefühl, träger Verdauung und Blähungen.',
    hilft: ['verdauung'],
    jahr:
        'Setze im März einen frischen Wurzelfinger in einen warmen Topf, pflege ihn über den Sommer und würze im Winter damit Suppen und Reis.',
    bild: AktenBild(
        datei: 'heilkunde/kurkuma.webp',
        breite: 960,
        hoehe: 395,
        text: 'Kurkuma, Curcuma longa',
        herkunft: 'Simon A. Eugster, CC BY-SA 3.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Curcuma_longa_roots.jpg'),
  ),
  HeilPflanze(
    id: 'lavendel',
    name: 'Lavendel',
    lat: 'Lavandula angustifolia',
    weitere: ['Echter Lavendel', 'Schmalblättriger Lavendel'],
    familie: 'Lippenblütler',
    erkennen:
        'Ein graugrüner, buschiger Halbstrauch von 30 bis 60 Zentimetern Höhe, der unten verholzt. Seine Blätter sind schmal wie Nadeln, aber weich. Im Juni und Juli erheben sich lange, dünne Stiele mit blauvioletten Blütenähren. Der Duft ist blumig, frisch und lässt sich kaum verwechseln.',
    ort:
        'Ursprünglich wächst er an trockenen Hängen rund um das Mittelmeer, bei uns in sonnigen Gärten.',
    monate: [],
    teile: 'Blüten',
    schutz:
        'Er kommt bei uns aus Garten oder Apotheke, wild wächst er hier kaum.',
    doppel: [
      Doppelgaenger('Schopflavendel', 'Lavandula stoechas',
          'Oben auf der Ähre stehen auffällige violette Schopfblätter. Er riecht stärker nach Kampfer und ist für Tee nicht geeignet.')
    ],
    nutzen:
        'Sein Name wird gern vom lateinischen „lavare“, also waschen, abgeleitet, denn schon früh kam Lavendel ins Badewasser. Großmütter legten Säckchen mit den Blüten zwischen die Wäsche, weil der Duft Motten fernhalten soll. Traditionell nutzt man Lavendel, wenn man angespannt, erschöpft oder unruhig ist und schlecht in den Schlaf findet. Das geschieht als Tee, als Badezusatz oder einfach als duftendes Kissen neben dem Kopf.',
    zubereitung:
        'Für Tee genügen ein bis zwei Teelöffel Blüten auf eine Tasse heißes Wasser, zugedeckt zehn Minuten. Für ein Kissen füllst du getrocknete Blüten in ein Stoffsäckchen und nähst es zu. Ins Bad gibst du einen Aufguss aus zwei Handvoll Blüten auf einen Liter Wasser.',
    achtung:
        'Das ätherische Öl kann Haut und Atemwege reizen und sollte nie unverdünnt benutzt werden. Halte es von kleinen Kindern und Haustieren fern. Als Arznei ist Lavendel erst ab zwölf Jahren gedacht. Frage in Schwangerschaft und Stillzeit nach, ebenso bei Beruhigungsmitteln, weil du müder werden kannst.',
    fachleute:
        'Lavendelblüten und Lavendelöl sind von der Europäischen Arzneimittel-Agentur als traditionelle pflanzliche Arzneimittel bei leichtem Stress, Erschöpfung und zur Unterstützung des Schlafs eingestuft.',
    hilft: ['schlaf', 'unruhe', 'kopf'],
    jahr:
        'Im Juli schneidest du die Ähren, wenn die ersten Blüten offen sind, und im Frühjahr kürzt du den Strauch, ohne ins alte Holz zu gehen.',
    bild: AktenBild(
        datei: 'heilkunde/lavendel.webp',
        breite: 960,
        hoehe: 640,
        text: 'Lavendel, Lavandula angustifolia',
        herkunft: 'Laslovarga, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Lavandula_angustifolia_(11).jpg'),
  ),
  HeilPflanze(
    id: 'leinsamen',
    name: 'Leinsamen',
    lat: 'Linum usitatissimum',
    weitere: ['Flachs', 'Lein', 'Flachssamen'],
    familie: 'Leingewächse',
    erkennen:
        'Lein steht schlank und aufrecht, dreißig bis hundert Zentimeter hoch, mit schmalen, graugrünen Blättern. Seine himmelblauen Blüten mit fünf zarten Blütenblättern öffnen sich nur am Vormittag. In runden Kapseln liegen flache, glänzende Samen, braun oder goldgelb. Sie schmecken mild und nussig und werden im Wasser schleimig.',
    ort: 'Er wächst nur als Kulturpflanze auf Feldern und in Gärten.',
    monate: [],
    teile: 'Reife Samen',
    schutz: '',
    doppel: [
      Doppelgaenger('Purgier-Lein', 'Linum catharticum',
          'Dieser kleine Wildlein hat winzige weiße Blüten und wird nur fingerlang bis handhoch. Er führt stark ab und ist nicht zum Essen geeignet.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_linum_catharticum.webp',
              breite: 960,
              hoehe: 638,
              text: 'Purgier-Lein, Linum catharticum, giftig',
              herkunft: 'Mike Pennington, CC BY-SA 2.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Fairy_Flax_(Linum_catharticum),_Baltasound_-_geograph.org.uk_-_4041375.jpg'))
    ],
    nutzen:
        'Aus den Fasern webten die alten Ägypter das Leinen, in das sie ihre Toten wickelten. Auch in Europa gehörte Flachs jahrhundertelang zu jedem Hof. Die Samen nutzt man traditionell bei Verstopfung, weil sie im Darm aufquellen. Als Schleim werden sie bei gereiztem Magen und Darm geschätzt, als warmer Breiumschlag auf der Haut. Das Öl liefert viel Alpha-Linolensäure, eine pflanzliche Omega-3-Fettsäure.',
    zubereitung:
        'Iss einen Esslöffel ganze oder frisch geschrotete Samen in Müsli oder Joghurt und trink dazu mindestens ein großes Glas Wasser. Für Schleim weichst du einen Esslöffel Samen einige Stunden in einer Tasse Wasser ein und trinkst die Flüssigkeit durch ein Sieb.',
    achtung:
        'Immer viel trinken, sonst droht Darmverschluss. Nicht bei Engstellen in Speiseröhre oder Darm, Schluckstörungen, Blut im Stuhl oder plötzlich verändertem Stuhlgang. Medikamente eine Stunde versetzt nehmen. Nicht für Kinder unter zwölf Jahren, Schwangere und Stillende fragen nach, ebenso Frauen mit hormonabhängigen Tumoren. Geschrotet nur in kleinen Mengen, weil Blausäure frei wird.',
    fachleute:
        'Das HMPC erkennt Leinsamen bei gewohnheitsmäßiger Verstopfung an. Als Schleim führt es sie als traditionelles Mittel bei leichten Beschwerden in Magen und Darm.',
    hilft: ['verdauung', 'magen', 'haut'],
    jahr:
        'Säe im April eine kleine Reihe, genieße im Juni die blauen Blüten am Morgen und reibe im August die trockenen Kapseln aus.',
    bild: AktenBild(
        datei: 'heilkunde/leinsamen.webp',
        breite: 890,
        hoehe: 1200,
        text: 'Leinsamen, Linum usitatissimum',
        herkunft: 'Peer Schilperoord, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Linum_usitatissimum_Lein_Flachs_flax.jpg'),
  ),
  HeilPflanze(
    id: 'linde',
    name: 'Linde',
    lat: 'Tilia cordata',
    weitere: ['Winterlinde', 'Steinlinde', 'Bastbaum'],
    familie: 'Malvengewächse',
    erkennen:
        'Dieser stattliche Baum kann über 25 Meter hoch werden. Seine Blätter sind herzförmig, etwas schief und fein gesägt, auf der Unterseite sitzen rostbraune Haarbüschel in den Winkeln der Adern. Im Juni und Juli hängen gelblich weiße Blüten an einem hellen, länglichen Hochblatt. Ihr Duft nach Honig ist weithin zu riechen.',
    ort:
        'Linden stehen in Laubwäldern, an Alleen, auf Dorfplätzen und in Parks.',
    monate: [6, 7],
    teile: 'Blüten mit Hochblatt',
    schutz: '',
    doppel: [
      Doppelgaenger('Sommerlinde', 'Tilia platyphyllos',
          'Sie blüht etwas früher, hat größere, weich behaarte Blätter und weiße Haarbüschel. Ihre Blüten werden genauso verwendet.'),
      Doppelgaenger('Silberlinde', 'Tilia tomentosa',
          'Ihre Blätter sind auf der Unterseite silbrig weiß und filzig. Für Arzneitee nimmt man ihre Blüten nicht.')
    ],
    nutzen:
        'Unter der Dorflinde wurde getanzt, geheiratet und Gericht gehalten. Aus dem Bast unter der Rinde drehte man Seile und flocht Schuhe. Traditionell trinkt man Lindenblütentee heiß bei einer beginnenden Erkältung, weil er zum Schwitzen bringen soll. Seine Schleimstoffe sind bei Reizhusten angenehm für den Hals. Viele trinken ihn auch am Abend, wenn sie nach einem anstrengenden Tag zur Ruhe kommen wollen.',
    zubereitung:
        'Gib einen Esslöffel Blüten in eine Tasse, gieße 150 Milliliter heißes Wasser auf und decke sie ab. Nach fünf bis zehn Minuten ist der Tee fertig. Trinke ihn so warm, wie es angenehm ist, gern mit einem Löffel Honig, aber nicht für Kinder unter einem Jahr.',
    achtung:
        'Lindenblüten gelten als gut verträglich, selten kommt es zu Allergien. Wer ein schwaches Herz hat oder hohes Fieber, sollte keine Schwitzkur machen. Für kleine Kinder sowie in Schwangerschaft und Stillzeit holst du vorher Rat ein. Sammle nicht an stark befahrenen Straßen.',
    fachleute:
        'Lindenblüten sind von der Europäischen Arzneimittel-Agentur als traditionelles pflanzliches Arzneimittel bei Erkältungsbeschwerden und bei leichten Anzeichen von Stress eingestuft.',
    hilft: ['erkaeltung', 'husten', 'hals', 'unruhe'],
    jahr:
        'Im Frühling schmecken die jungen Blätter im Salat, und Ende Juni pflückst du die frisch geöffneten Blüten für den Winter.',
    bild: AktenBild(
        datei: 'heilkunde/linde.webp',
        breite: 960,
        hoehe: 720,
        text: 'Linde, Tilia cordata',
        herkunft: 'Ivar Leidus, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Bombus_hypnorum_-_Tilia_cordata_-_Keila.jpg'),
  ),
  HeilPflanze(
    id: 'loewenzahn',
    name: 'Löwenzahn',
    lat: 'Taraxacum officinale',
    weitere: ['Pusteblume', 'Kuhblume', 'Butterblume', 'Maiblume'],
    familie: 'Korbblütler',
    erkennen:
        'Jeder Stiel trägt nur eine einzige leuchtend gelbe Blüte, ist hohl, blattlos und voller Milchsaft. Die Blätter stehen in einer Rosette am Boden und sind grob gezähnt wie ein Sägeblatt. Nach der Blüte entsteht die bekannte Pusteblume. Die Wurzel ist lang und kräftig, alles schmeckt bitter.',
    ort:
        'Er wächst auf Wiesen, in Gärten, an Wegen und in jeder Pflasterritze.',
    monate: [3, 4, 5, 9, 10],
    teile: 'Blätter, Blüten, Wurzel',
    schutz: '',
    doppel: [
      Doppelgaenger('Jakobs-Greiskraut (junge Rosette)', 'Jacobaea vulgaris',
          'Seine Rosettenblätter sind tief zerteilt mit einem großen, runden Endlappen und haben keinen Milchsaft. Es kann die Leber schwer schädigen.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_jacobaea_vulgaris.webp',
              breite: 798,
              hoehe: 1200,
              text: 'Jakobs-Greiskraut, Jacobaea vulgaris, giftig',
              herkunft: 'Christian Fischer, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:SenecioJacobaeaJacobaea.jpg')),
      Doppelgaenger('Gewöhnliches Ferkelkraut', 'Hypochaeris radicata',
          'Seine Blätter sind rau behaart, und der feste Stiel ist oft verzweigt.')
    ],
    nutzen:
        'In Frankreich heißt der Löwenzahn „pissenlit“, also etwa Bettnässer, und das verrät gleich eine seiner bekannten Eigenschaften. Er soll die Harnmenge erhöhen. Seine Bitterstoffe nutzt man traditionell bei Völlegefühl, Blähungen und wenig Appetit. Viele Familien machten früher im Frühling eine Kur mit jungen Blättern, nach einem Winter ohne frisches Grün. In mageren Jahren röstete man die Wurzeln als Ersatz für Kaffee.',
    zubereitung:
        'Für Tee setzt du ein bis zwei Teelöffel getrocknete Wurzel mit Kraut in einer Tasse kaltem Wasser an, kochst kurz auf und lässt alles zehn Minuten ziehen. Junge Blätter schmecken im Kartoffelsalat. Wer sie milder mag, legt sie vorher in lauwarmes Wasser.',
    achtung:
        'Bei verschlossenen Gallenwegen, Gallensteinen, Leberleiden, Magengeschwür oder Darmverschluss ist Löwenzahn nicht geeignet oder nur nach ärztlichem Rat. Wer auf Korbblütler allergisch ist, meidet ihn. Vorsicht bei Entwässerungsmitteln und bei schwachem Herzen oder schwachen Nieren. Für Kinder unter zwölf Jahren sowie in Schwangerschaft und Stillzeit fragst du vorher nach.',
    fachleute:
        'Löwenzahnkraut mit Wurzel gilt bei der Europäischen Arzneimittel-Agentur als traditionelles pflanzliches Arzneimittel bei leichten Verdauungsbeschwerden und Appetitlosigkeit sowie zur Durchspülung der Harnwege.',
    hilft: ['verdauung', 'magen', 'blase'],
    jahr:
        'Im März kommen die Blätter in den Salat, im April kochst du aus den Blüten Gelee, und im Herbst gräbst du die kräftigen Wurzeln aus.',
    bild: AktenBild(
        datei: 'heilkunde/loewenzahn.webp',
        breite: 960,
        hoehe: 588,
        text: 'Löwenzahn, Taraxacum officinale',
        herkunft: 'Alvesgaspar, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Taraxacum_Porto_Covo_January_2022-1.jpg'),
  ),
  HeilPflanze(
    id: 'maedesuess',
    name: 'Mädesüß',
    lat: 'Filipendula ulmaria',
    weitere: ['Wiesenkönigin', 'Spierstaude', 'Wiesengeißbart', 'Metkraut'],
    familie: 'Rosengewächse',
    erkennen:
        'Aufrecht und bis zu anderthalb Meter hoch steht Mädesüß in feuchten Wiesen. Die Blätter sind gefiedert, zwischen großen Fiedern sitzen kleine, und die Unterseite schimmert oft weißlich. Oben wiegen sich lockere, cremeweiße Blütenwolken aus vielen winzigen Blüten. Sie duften schwer nach Honig und Mandel, zerriebene Blätter riechen etwas nach Arznei.',
    ort:
        'Du findest es auf nassen Wiesen, an Gräben und Bachufern in fast ganz Europa.',
    monate: [6, 7, 8],
    teile: 'Blüten und blühendes Kraut',
    schutz: '',
    doppel: [
      Doppelgaenger('Gefleckter Schierling', 'Conium maculatum',
          'Seine weißen Blüten stehen in flachen Dolden mit Strahlen wie ein Schirm. Der Stängel ist kahl und rot gefleckt, und die ganze Pflanze riecht nach Mäuseharn.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_conium_maculatum.webp',
              breite: 800,
              hoehe: 1200,
              text: 'Gefleckter Schierling, Conium maculatum, giftig',
              herkunft:
                  'Eric Coombs, Oregon Department of Agriculture, Bugwood.org, CC BY 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Conium_maculatum_5435831.jpg')),
      Doppelgaenger('Wasserschierling', 'Cicuta virosa',
          'Auch er wächst am Wasser, trägt aber halbkugelige Dolden und schmale, spitz gesägte Blattfiedern ohne weiße Unterseite. Er ist lebensgefährlich giftig.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_cicuta_virosa.webp',
              breite: 960,
              hoehe: 640,
              text: 'Wasserschierling, Cicuta virosa, giftig',
              herkunft:
                  'Krzysztof Ziarnek, Kenraiz, CC BY-SA 4.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Cicuta_virosa_kz08.jpg'))
    ],
    nutzen:
        'Früher würzte man Met mit den Blüten, daher kommt vermutlich der Name. Im 19. Jahrhundert fanden Forscher in der Pflanze Stoffe, die mit der Salicylsäure verwandt sind. Ihr alter Gattungsname Spiraea steckt bis heute im Wort Aspirin. Traditionell nutzt man Mädesüß bei Erkältungen, wenn man schwitzen möchte, und bei leichten Gelenkschmerzen. In der Küche verfeinern die Blüten Sahne, Sirup und Süßspeisen.',
    zubereitung:
        'Übergieße ein bis zwei Teelöffel getrocknete Blüten mit einer Tasse heißem, nicht mehr sprudelndem Wasser. Zugedeckt zehn Minuten ziehen lassen und abseihen. Bei einer beginnenden Erkältung trinkst du den Tee möglichst warm und legst dich danach ins Bett.',
    achtung:
        'Nicht bei Überempfindlichkeit gegen Salicylate oder Aspirin, nicht in Schwangerschaft und Stillzeit, nicht für Kinder und Jugendliche. Mit Schmerzmitteln oder Blutverdünnern nur nach ärztlichem Rat. Vorsicht auch bei Asthma. Bei Fieber über 39 Grad oder starken Kopfschmerzen gehst du zum Arzt. Höchstens vier Wochen anwenden.',
    fachleute:
        'Das HMPC führt Mädesüß als traditionelles Mittel zur Unterstützung bei Erkältungen und bei leichten Gelenkschmerzen.',
    hilft: ['erkaeltung', 'gelenke'],
    jahr:
        'Sammle im Juni und Juli die Blüten, setze einen Teil als Sirup an und trockne den Rest für die kalte Jahreszeit.',
    bild: AktenBild(
        datei: 'heilkunde/maedesuess.webp',
        breite: 960,
        hoehe: 720,
        text: 'Mädesüß, Filipendula ulmaria',
        herkunft: 'AnRo0002, CC0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:20140715Filipendula_ulmaria.jpg'),
  ),
  HeilPflanze(
    id: 'majoran',
    name: 'Majoran',
    lat: 'Origanum majorana',
    weitere: ['Wurstkraut', 'Mairan', 'Gartenmajoran'],
    familie: 'Lippenblütler',
    erkennen:
        'Majoran bleibt mit zwanzig bis fünfzig Zentimetern niedrig und wächst buschig. Die kleinen, rundlichen Blätter sind graugrün und samtig behaart. An den Stängelspitzen sitzen kugelige grüne Knospen, aus denen winzige weiße oder blassrosa Blüten schauen. Der Duft ist süßlich, warm und würzig, viel weicher als der von Oregano.',
    ort:
        'Er stammt aus dem östlichen Mittelmeerraum und wächst bei uns einjährig in sonnigen Gartenbeeten.',
    monate: [],
    teile: 'Blühendes Kraut und Blätter',
    schutz: '',
    doppel: [
      Doppelgaenger('Echter Dost (Oregano)', 'Origanum vulgare',
          'Dost ist größer, hat grünere Blätter und rosa Blütenbüschel. Er schmeckt herber und schärfer, ist aber essbar.')
    ],
    nutzen:
        'Im alten Griechenland war Majoran der Liebesgöttin Aphrodite geweiht, und man flocht ihn in Hochzeitskränze. Später zog er in unsere Küchen ein, wo er fettes Essen bekömmlicher machen soll. Daher rührt auch der Name Wurstkraut. Traditionell nutzt man ihn bei Blähungen und leichten Bauchkrämpfen. Bekannt ist außerdem die Majoransalbe, die Eltern und Großeltern bei wund geschnupfter Nase auf die Haut darunter strichen.',
    zubereitung:
        'Einen Teelöffel getrockneten Majoran mit einer Tasse heißem Wasser übergießen, nach fünf bis zehn Minuten abseihen und nach dem Essen trinken. Majoransalbe bekommst du in der Apotheke. Trage sie dünn auf die gereizte Haut unter der Nase auf, aber nicht tief ins Nasenloch.',
    achtung:
        'In Schwangerschaft und Stillzeit nur als Gewürz verwenden. Der Tee ist für Kinder und Jugendliche nicht geprüft, die Salbe nicht für Babys unter einem Jahr. Wer auf Lippenblütler wie Thymian oder Salbei allergisch reagiert, lässt ihn weg. Wasch dir nach dem Eincremen die Hände, damit nichts in die Augen kommt.',
    fachleute:
        'Das HMPC führt Majorankraut als traditionelles Mittel bei leichten krampfartigen Beschwerden im Bauch und bei gereizter Haut rund um die Nasenlöcher.',
    hilft: ['verdauung', 'erkaeltung', 'haut'],
    jahr:
        'Säe ihn im Mai ins warme Beet, ernte kurz vor der Blüte im Juli und würze damit im Winter Eintöpfe und Kartoffeln.',
    bild: AktenBild(
        datei: 'heilkunde/majoran.webp',
        breite: 901,
        hoehe: 1200,
        text: 'Majoran, Origanum majorana',
        herkunft: 'H. Zell, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Origanum_majorana_002.JPG'),
  ),
  HeilPflanze(
    id: 'mariendistel',
    name: 'Mariendistel',
    lat: 'Silybum marianum',
    weitere: ['Milchdistel', 'Frauendistel', 'Fieberdistel'],
    familie: 'Korbblütler',
    erkennen:
        'Große, glänzend grüne Blätter mit weißer Marmorierung verraten sie sofort. Ihr Rand ist wellig und mit gelblichen Dornen besetzt. Im zweiten Sommer wird die Pflanze bis anderthalb Meter hoch. Purpurne Blütenköpfe sitzen einzeln über kräftigen, abstehenden Stacheln. Die reifen Früchte sind hart, glänzend braun und tragen einen weißen Schirm.',
    ort:
        'Ihre Heimat ist der Mittelmeerraum, bei uns wächst sie in Gärten, auf Feldern und manchmal verwildert auf Schutt.',
    monate: [],
    teile: 'Reife Früchte',
    schutz: 'Baue sie im Garten an oder nimm geprüfte Mittel aus der Apotheke.',
    doppel: [
      Doppelgaenger('Gewöhnliche Kratzdistel', 'Cirsium vulgare',
          'Ihre Blätter sind rein grün und haben keine weißen Flecken. Auch die langen Stacheln unter der Blüte fehlen.')
    ],
    nutzen:
        'Einer Legende nach fielen Tropfen aus Marias Milch auf die Blätter, und seitdem tragen sie ihre weißen Flecken. Schon in der Antike war die Pflanze bekannt. Traditionell nutzt man die Früchte bei Völlegefühl und Verdauungsbeschwerden und um die Arbeit der Leber zu unterstützen. In den 1960er Jahren fanden Forscher in den Schalen den Stoffkomplex Silymarin. Ein Bestandteil davon wird in Kliniken als Infusion bei Vergiftungen mit Knollenblätterpilzen eingesetzt.',
    zubereitung:
        'Für Tee zerstößt du einen Teelöffel Früchte, übergießt sie mit 150 Millilitern heißem Wasser und lässt sie 10 bis 15 Minuten ziehen. In Wasser löst sich allerdings nur wenig Silymarin. Wer gezielt etwas für die Verdauung sucht, fragt deshalb in der Apotheke nach fertigen Kapseln.',
    achtung:
        'Nicht bei einer Allergie gegen Korbblütler. Die Mittel sind nur für Erwachsene gedacht und in Schwangerschaft und Stillzeit nicht geprüft. Sie können leicht abführen und andere Medikamente beeinflussen, frage daher nach. Gelbe Haut oder Augen, dunkler Urin oder Schmerzen rechts im Bauch gehören sofort zum Arzt. Pilzvergiftungen sind ein Fall für 112.',
    fachleute:
        'Mariendistelfrüchte führt die Europäische Arzneimittel-Agentur als traditionelles pflanzliches Arzneimittel bei Verdauungsbeschwerden und Völlegefühl sowie zur Unterstützung der Leber, nachdem ernste Erkrankungen ärztlich ausgeschlossen sind.',
    hilft: ['verdauung', 'magen'],
    jahr:
        'Im April säst du sie an einen sonnigen Platz, und im August oder September sammelst du mit dicken Handschuhen die reifen Früchte.',
    bild: AktenBild(
        datei: 'heilkunde/mariendistel.webp',
        breite: 960,
        hoehe: 850,
        text: 'Mariendistel, Silybum marianum',
        herkunft: 'Curtis Clark, CC BY-SA 2.5, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Silybum_marianum_2003-04-07.jpg'),
  ),
  HeilPflanze(
    id: 'meerrettich',
    name: 'Meerrettich',
    lat: 'Armoracia rusticana',
    weitere: ['Kren', 'Pfefferwurzel', 'Bauernsenf'],
    familie: 'Kreuzblütler',
    erkennen:
        'Aus der Erde ragen große, längliche Blätter, die oft über einen halben Meter lang sind und einen gekerbten Rand haben. Im Frühsommer erscheinen viele kleine, weiße Blüten mit vier Blütenblättern. Die lange, gelbbraune Wurzel ist innen weiß. Unverletzt riecht sie kaum, beim Reiben steigt beißende Schärfe in die Nase.',
    ort:
        'Er stammt aus Osteuropa, steht oft verwildert an Gräben, Ufern und Wegen und wird in Franken und im Spreewald angebaut.',
    monate: [1, 2, 3, 10, 11, 12],
    teile: 'Wurzel',
    schutz:
        'Grabe Wurzeln am besten im eigenen Garten, denn fürs Ausgraben auf fremdem Boden brauchst du eine Erlaubnis.',
    doppel: [
      Doppelgaenger('Blauer Eisenhut', 'Aconitum napellus',
          'Im Winter ohne Blätter wurden seine Wurzeln schon mit Meerrettich verwechselt. Sie sind klein, dunkel und rübenförmig, riechen beim Schaben nicht scharf und sind tödlich giftig.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_aconitum_napellus.webp',
              breite: 877,
              hoehe: 1200,
              text: 'Blauer Eisenhut, Aconitum napellus, giftig',
              herkunft: 'Axel Tschentscher, CC BY-SA 4.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Aconitum_napellus_2019-08-31_14-48.jpg')),
      Doppelgaenger('Stumpfblättriger Ampfer', 'Rumex obtusifolius',
          'Seine Blätter sind am Rand glatt oder leicht gewellt, nicht gekerbt. Zerrieben riechen sie nicht nach Senf.')
    ],
    nutzen:
        'Früher war scharfer Meerrettich im Winter eine wichtige Quelle für Vitamin C, und Fuhrleute sollen ihn gegen Skorbut mitgenommen haben. Seine Senföle entstehen erst, wenn die Wurzel gerieben wird. Im Labor hemmen sie das Wachstum mancher Bakterien. Traditionell wird er bei Husten, Schnupfen und leichten Beschwerden der Harnwege genutzt. In Bayern und Österreich heißt er Kren und gehört zu Brotzeit, Fisch und Tafelspitz.',
    zubereitung:
        'Reibe ein kleines Stück frische Wurzel fein und mische einen Teelöffel davon mit Quark, Apfel oder Sahne. Für Meerrettichhonig legst du dünne Scheiben über Nacht in Honig ein und nimmst davon löffelchenweise. Reibe am offenen Fenster, deine Augen danken es dir.',
    achtung:
        'Nicht bei Geschwüren in Magen oder Darm und nicht bei Nierenentzündung. Kinder unter vier Jahren vertragen die Schärfe nicht. Auf der Haut kann frischer Meerrettich in wenigen Minuten Blasen ziehen, Breiauflagen lässt du deshalb besser. In Schwangerschaft und Stillzeit nur als Gewürz. Brennen mit Fieber oder Flankenschmerz gehört zum Arzt.',
    fachleute:
        'Die Kommission E bewertete Meerrettichwurzel positiv bei Katarrhen der Atemwege und zur Unterstützung bei Infekten der ableitenden Harnwege.',
    hilft: ['erkaeltung', 'blase', 'husten'],
    jahr:
        'Ernte die Wurzeln in den Monaten mit „r“ von Oktober bis März und setze im Frühjahr fingerdicke Seitenwurzeln neu ein.',
    bild: AktenBild(
        datei: 'heilkunde/meerrettich.webp',
        breite: 900,
        hoehe: 1200,
        text: 'Meerrettich, Armoracia rusticana',
        herkunft: 'Pethan, CC BY-SA 3.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Armoracia_rusticana.jpg'),
  ),
  HeilPflanze(
    id: 'melisse',
    name: 'Melisse',
    lat: 'Melissa officinalis',
    weitere: ['Zitronenmelisse', 'Herztrost', 'Bienenkraut'],
    familie: 'Lippenblütler',
    erkennen:
        'Die buschige Staude wird 40 bis 90 Zentimeter hoch und hat vierkantige Stängel. Ihre eiförmigen Blätter sind hellgrün, leicht runzelig und am Rand grob gekerbt. Im Sommer sitzen kleine, weißliche Lippenblüten in den Blattachseln. Streichst du über ein Blatt, steigt sofort ein frischer Duft nach Zitrone auf.',
    ort:
        'Sie gedeiht in Gärten an sonnigen bis halbschattigen Plätzen und verwildert gern in der Nähe.',
    monate: [],
    teile: 'Blätter',
    schutz: 'Ernte sie aus dem eigenen Beet oder Topf.',
    doppel: [
      Doppelgaenger('Echte Katzenminze', 'Nepeta cataria',
          'Ihre Blätter sind graugrün und filzig behaart, und sie riecht eher nach Minze als nach klarer Zitrone.')
    ],
    nutzen:
        '„Melissa“ ist das griechische Wort für Biene, und tatsächlich umschwärmen Bienen die kleinen Blüten gern. Arabische Ärzte schätzten die Pflanze als Freude für das Herz. Später füllten Ordensleute in Paris ihren berühmten Karmelitergeist ab, in dem Melisse steckt. Traditionell trinkt man Melissentee am Abend, wenn Anspannung oder viele Gedanken vom Schlafen abhalten. Auch bei Blähungen und nervösem Bauch wird er genutzt.',
    zubereitung:
        'Nimm zwei Teelöffel getrocknete oder eine kleine Handvoll frische Blätter und übergieße sie mit 150 Millilitern heißem Wasser. Lass alles zugedeckt zehn Minuten ziehen. Frische Blätter schmecken auch in kaltem Wasser, im Obstsalat oder fein geschnitten über Quark.',
    achtung:
        'Als Arznei ist Melisse für Menschen ab zwölf Jahren gedacht. Frage in Schwangerschaft und Stillzeit vorher nach, ebenso bei einer Erkrankung der Schilddrüse. Sie kann leicht müde machen und die Wirkung von Beruhigungsmitteln verstärken. Halten die Beschwerden länger als zwei Wochen an, suche ärztlichen Rat.',
    fachleute:
        'Melissenblätter führt die Europäische Arzneimittel-Agentur als traditionelles pflanzliches Arzneimittel bei leichten Stressbeschwerden, zur Unterstützung des Schlafs und bei leichten Verdauungsbeschwerden mit Blähungen.',
    hilft: ['schlaf', 'unruhe', 'magen', 'verdauung'],
    jahr:
        'Schneide die Triebe im Juni vor der Blüte, dann treiben sie neu aus und du kannst bis in den September frische Blätter zupfen.',
    bild: AktenBild(
        datei: 'heilkunde/melisse.webp',
        breite: 760,
        hoehe: 904,
        text: 'Melisse, Melissa officinalis',
        herkunft: 'Amitchell125, CC BY-SA 4.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Lemon_balm_plant.jpg'),
  ),
  HeilPflanze(
    id: 'nachtkerze',
    name: 'Nachtkerze',
    lat: 'Oenothera biennis',
    weitere: ['Gemeine Nachtkerze', 'Schinkenwurz', 'Rapontika', 'Nachtstern'],
    familie: 'Nachtkerzengewächse',
    erkennen:
        'Im ersten Jahr liegt nur eine flache Rosette länglicher Blätter mit hellem oder rötlichem Mittelnerv am Boden. Im zweiten Jahr wächst ein kräftiger Stängel bis über einen Meter hoch. Seine großen, hellgelben Blüten mit vier Blütenblättern öffnen sich in der Dämmerung innerhalb weniger Minuten und duften süß.',
    ort:
        'Sie besiedelt Bahndämme, Kiesgruben, Wegränder und sandige Brachflächen.',
    monate: [6, 7, 8, 9, 10],
    teile: 'Blüten im Sommer, Samen und Wurzeln im Herbst',
    schutz: '',
    doppel: [
      Doppelgaenger('Roter Fingerhut', 'Digitalis purpurea',
          'Auch er bildet im ersten Jahr nur eine Rosette. Seine Blätter sind runzelig, unten graufilzig mit einem dichten Netz aus Adern, und schon wenige Blätter können das Herz zum Stillstand bringen.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_digitalis_purpurea.webp',
              breite: 800,
              hoehe: 1200,
              text: 'Roter Fingerhut, Digitalis purpurea, giftig',
              herkunft:
                  'Kuebi = Armin Kübelbeck, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Digitalis_purpurea_01.jpg')),
      Doppelgaenger('Königskerze', 'Verbascum densiflorum',
          'Ihre Blätter sind dick und wollig behaart, die gelben Blüten haben fünf Zipfel. Sie blüht am Tag.')
    ],
    nutzen:
        'Nordamerikanische Völker nutzten Wurzeln und Blätter als Nahrung und für Umschläge. Im 17. Jahrhundert kam die Pflanze nach Europa und wurde hier bald als Wurzelgemüse angebaut. Beim Kochen färbt sich die Wurzel rötlich, daher der Name Schinkenwurz. Das Öl aus den Samen enthält viel Gamma-Linolensäure und wird traditionell bei trockener, juckender Haut genutzt. Abends locken die Blüten Nachtfalter an.',
    zubereitung:
        'Nachtkerzenöl kaufst du fertig, denn aus eigenen Samen lässt es sich kaum pressen. Massiere wenige Tropfen auf trockene Stellen ein oder mische sie in deine Creme. Frische Blüten schmecken im Salat, junge Wurzeln aus dem eigenen Garten kochst du wie Möhren.',
    achtung:
        'Das Öl ist nicht für Kinder unter zwölf Jahren geprüft und nicht für Schwangerschaft und Stillzeit. Bei Epilepsie oder wenn du Blutverdünner oder Mittel gegen Psychosen nimmst, frag vor Kapseln ärztlich nach. Bauchweh, Kopfschmerzen und Hautausschlag sind möglich. Juckt die Haut nach acht Wochen noch, lass sie untersuchen. Wurzeln nur sicher bestimmt ernten.',
    fachleute:
        'Das HMPC führt Nachtkerzenöl als traditionelles Mittel gegen Juckreiz bei trockener Haut.',
    hilft: ['haut'],
    jahr:
        'Setz dich im Juli abends dazu und sieh zu, wie die Blüten aufspringen, im Herbst sammelst du Samen und streust sie auf ein sonniges Beet.',
    bild: AktenBild(
        datei: 'heilkunde/nachtkerze.webp',
        breite: 960,
        hoehe: 641,
        text: 'Nachtkerze, Oenothera biennis',
        herkunft: 'Christian Ferrer, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Oenothera_biennis,_Vic-la-Gardiole_01.jpg'),
  ),
  HeilPflanze(
    id: 'passionsblume',
    name: 'Passionsblume',
    lat: 'Passiflora incarnata',
    weitere: ['Fleischfarbene Passionsblume', 'Winterharte Passionsblume'],
    familie: 'Passionsblumengewächse',
    erkennen:
        'Mit langen Ranken klettert diese Pflanze mehrere Meter weit. Ihre Blätter sind tief in drei Lappen geteilt und fein gesägt. Die großen Blüten wirken wie kleine Kunstwerke: helle Blütenblätter, darüber ein Kranz aus gewellten, weiß und violett gestreiften Fäden. Später reifen eiförmige, gelbgrüne Früchte heran.',
    ort:
        'Ihre Heimat ist der Südosten Nordamerikas, bei uns wächst sie an warmen, geschützten Plätzen im Garten oder im Topf.',
    monate: [],
    teile: 'Blühendes Kraut aus der Apotheke',
    schutz:
        'Nimm für Tee nur geprüfte Ware aus der Apotheke, denn viele Zierarten sind dafür nicht geeignet.',
    doppel: [
      Doppelgaenger('Blaue Passionsblume', 'Passiflora caerulea',
          'Diese häufige Zierpflanze hat fünf bis sieben schmale Blattfinger und blau gebänderte Blüten. Ihre Blätter enthalten Stoffe, die Blausäure freisetzen können, und gehören nicht in den Tee.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_passiflora_caerulea.webp',
              breite: 960,
              hoehe: 873,
              text: 'Blaue Passionsblume, Passiflora caerulea, giftig',
              herkunft: 'Franz van Duns, CC BY-SA 4.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Passiflora_caerulea_(2019-06-24)_frontal-view.jpg'))
    ],
    nutzen:
        'Völker im Südosten Nordamerikas kannten die Pflanze lange, bevor Europäer kamen. Spanische Missionare sahen in der Blüte Zeichen der Leidensgeschichte Jesu, etwa die Dornenkrone und die Nägel. Daher stammt ihr Name, mit Leidenschaft hat er nichts zu tun. Heute wird das Kraut traditionell bei nervöser Unruhe, Anspannung und Schlafproblemen genutzt. Häufig steckt es in Mischungen mit Baldrian, Hopfen oder Melisse.',
    zubereitung:
        'Gib einen Teelöffel getrocknetes Kraut aus der Apotheke in eine Tasse und gieße heißes Wasser darüber. Nach zehn Minuten abseihen. Eine Tasse am Nachmittag und eine am Abend sind üblich. Der Tee schmeckt mild und verträgt sich gut mit Melisse.',
    achtung:
        'Verzichte in Schwangerschaft und Stillzeit darauf, auch Kinder unter zwölf Jahren sollten ihn nicht bekommen. Passionsblume kann schläfrig machen, fahre danach nicht Auto. Wenn du Schlafmittel, Beruhigungsmittel oder Mittel gegen Depressionen nimmst, frag vorher in der Arztpraxis oder Apotheke nach.',
    fachleute:
        'Das HMPC führt Passionsblumenkraut als traditionelles Mittel bei leichten Zeichen von Stress und zur Unterstützung des Schlafs.',
    hilft: ['unruhe', 'schlaf'],
    jahr:
        'Pflanze sie nach den Eisheiligen an eine warme Wand, genieße im Sommer die Blüten und decke die Wurzel im Herbst mit Laub ab.',
    bild: AktenBild(
        datei: 'heilkunde/passionsblume.webp',
        breite: 960,
        hoehe: 741,
        text: 'Passionsblume, Passiflora incarnata',
        herkunft: 'Ввласенко, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Passiflora_incarnata_in_Stegna._Rhodes,_Greece.jpg'),
  ),
  HeilPflanze(
    id: 'pfefferminze',
    name: 'Pfefferminze',
    lat: 'Mentha × piperita',
    weitere: ['Edelminze', 'Englische Minze', 'Teeminze'],
    familie: 'Lippenblütler',
    erkennen:
        'Ein vierkantiger, oft rötlicher Stängel trägt gegenständige, gesägte Blätter mit kurzem Stiel. Die Staude wird 30 bis 90 Zentimeter hoch und breitet sich über Ausläufer aus. Im Sommer erscheinen kleine, blasslila Blüten in dichten Ähren an den Triebspitzen. Beim Zerreiben riecht sie kräftig nach Menthol und schmeckt erst scharf, dann kühl.',
    ort:
        'Sie ist eine Gartenpflanze für halbschattige, feuchte Beete und verwildert manchmal an Gräben.',
    monate: [],
    teile: 'Blätter',
    schutz:
        'Am besten erntest du sie aus dem eigenen Garten oder vom Balkon, denn wilde Minzen sind schwer zu unterscheiden.',
    doppel: [
      Doppelgaenger('Poleiminze', 'Mentha pulegium',
          'Sie kriecht meist am Boden, hat kleine, kaum gezähnte Blätter und Blüten in runden Quirlen entlang des Stängels. Ihr Öl kann die Leber schwer schädigen.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_mentha_pulegium.webp',
              breite: 960,
              hoehe: 720,
              text: 'Poleiminze, Mentha pulegium, giftig',
              herkunft: 'Raffi Kojian, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Gardenology.org-IMG_2751_rbgs11jan.jpg'))
    ],
    nutzen:
        'In England fiel gegen Ende des 17. Jahrhunderts eine besonders scharfe Minze auf. Es war eine zufällige Kreuzung aus Wasserminze und Grüner Minze, und so kam die Pfefferminze in die Gärten Europas. Traditionell trinkt man ihren Tee nach schwerem Essen, bei Völlegefühl, Blähungen und leichten Bauchkrämpfen. Das gewonnene Öl wird verdünnt auf Stirn und Schläfen getupft, wenn der Kopf drückt. Viele schätzen den Duft auch bei verstopfter Nase.',
    zubereitung:
        'Übergieße einen Esslöffel getrocknete oder eine kleine Handvoll frische Blätter mit 150 bis 200 Millilitern heißem Wasser. Decke die Tasse ab, damit das Öl nicht verfliegt, und warte fünf bis zehn Minuten. Trinke den Tee in kleinen Schlucken nach dem Essen.',
    achtung:
        'Bei Sodbrennen kann Pfefferminze die Beschwerden verstärken. Wer Gallensteine oder eine Gallenerkrankung hat, fragt vorher ärztlich nach. Pfefferminzöl darf nie in die Nähe des Gesichts von Säuglingen und kleinen Kindern, weil es Atemnot auslösen kann. Der Tee ist als Arznei ab vier Jahren gedacht. Kläre die Anwendung in Schwangerschaft und Stillzeit ab.',
    fachleute:
        'Pfefferminzblätter sind von der Europäischen Arzneimittel-Agentur als traditionelles pflanzliches Arzneimittel bei Verdauungsbeschwerden wie Blähungen eingestuft.',
    hilft: ['magen', 'verdauung', 'kopf', 'erkaeltung'],
    jahr:
        'Kurz vor der Blüte im Juni oder Juli schneidest du die Triebe, trocknest sie im Schatten und freust dich im Herbst über eine zweite Ernte.',
    bild: AktenBild(
        datei: 'heilkunde/pfefferminze.webp',
        breite: 960,
        hoehe: 720,
        text: 'Pfefferminze, Mentha × piperita',
        herkunft: 'unbekannt (Konto umbenannt), CC BY 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Pfefferminze_natur_peppermint.jpg'),
  ),
  HeilPflanze(
    id: 'preiselbeere',
    name: 'Preiselbeere und Cranberry',
    lat: 'Vaccinium vitis-idaea',
    weitere: [
      'Kronsbeere',
      'Grante',
      'Großfrüchtige Moosbeere (Cranberry)',
      'Riffelbeere'
    ],
    familie: 'Heidekrautgewächse',
    erkennen:
        'Die Preiselbeere ist ein niedriger, immergrüner Zwergstrauch von zehn bis dreißig Zentimetern. Ihre ledrigen, glänzenden Blätter rollen sich am Rand leicht ein und haben unten dunkle Punkte. Weiße bis rosa Glöckchen hängen in kleinen Trauben, daraus werden kräftig rote Beeren. Die verwandte Cranberry kriecht am Boden und trägt größere Früchte.',
    ort:
        'Preiselbeeren wachsen in lichten Kiefernwäldern, Heiden und Mooren, Cranberrys kommen aus Nordamerika und werden dort angebaut.',
    monate: [8, 9, 10],
    teile: 'Reife Beeren',
    schutz:
        'In Naturschutzgebieten und vielen Mooren ist das Sammeln verboten, sonst pflückst du nur kleine Mengen für dich selbst.',
    doppel: [
      Doppelgaenger('Maiglöckchen', 'Convallaria majalis',
          'Seine roten Beeren sitzen an einem einzelnen, kahlen Stiel zwischen zwei oder drei großen, weichen Blättern. Alle Teile sind stark giftig für das Herz.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_convallaria_majalis.webp',
              breite: 854,
              hoehe: 1200,
              text: 'Maiglöckchen, Convallaria majalis, giftig',
              herkunft: 'Agnes Monkelbaan, CC BY-SA 4.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Lelietje-van-dalen_of_meiklokje_(Convallaria_majalis)._14-05-2021_(actm.)_01.jpg')),
      Doppelgaenger('Echte Bärentraube', 'Arctostaphylos uva-ursi',
          'Ihre Blätter haben unten ein Netz aus Adern statt dunkler Punkte, der Rand ist flach. Die Beeren schmecken mehlig und fade, und die Pflanze ist geschützt.')
    ],
    nutzen:
        'Nordamerikanische Völker aßen Cranberrys frisch und mischten sie mit getrocknetem Fleisch und Fett zu haltbarer Wegzehrung. In Skandinavien und den Alpen kocht man seit Generationen Preiselbeeren ein und isst sie zu Wild. Die Volksheilkunde nutzt beide, um Blasenentzündungen vorzubeugen. Ihre Gerbstoffe sollen es Bakterien schwerer machen, sich festzusetzen. Eine bestehende Entzündung ersetzt der Saft nicht den Weg in die Praxis.',
    zubereitung:
        'Trink ein Glas ungesüßten Saft, mit Wasser verdünnt, über den Tag verteilt. Für Kompott kochst du Beeren mit wenig Zucker etwa zehn Minuten und füllst sie heiß in saubere Gläser. Sie halten sich gut, weil sie von Natur aus Benzoesäure enthalten.',
    achtung:
        'Mit dem Blutverdünner Warfarin oder dem Mittel Tacrolimus solltest du Cranberry nicht kombinieren, bei Phenprocoumon frag ärztlich nach. Wer zu Nierensteinen neigt, ist mit Konzentraten vorsichtig. Männer, Schwangere, Stillende und Kinder mit Blasenbeschwerden gehen direkt zum Arzt. Das gilt für alle bei Fieber, Blut im Urin oder Beschwerden über vier Tage.',
    fachleute:
        'Für die Cranberry (Vaccinium macrocarpon) führt das HMPC eine traditionelle Anwendung bei Frauen, um wiederkehrenden einfachen Blasenentzündungen vorzubeugen und leichte Beschwerden zu lindern. Vorher soll ein Arzt ernste Ursachen ausschließen.',
    hilft: ['blase'],
    jahr:
        'Im Mai und Juni siehst du die Glöckchen blühen, im September pflückst du reife Beeren und im Winter passt das Kompott zu herzhaften Gerichten.',
    bild: AktenBild(
        datei: 'heilkunde/preiselbeere.webp',
        breite: 960,
        hoehe: 720,
        text: 'Preiselbeere und Cranberry, Vaccinium vitis-idaea',
        herkunft: 'Jonas Bergsten, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Vaccinium_vitis-idaea_20060824_003.jpg'),
  ),
  HeilPflanze(
    id: 'sonnenhut',
    name: 'Purpur-Sonnenhut (Echinacea)',
    lat: 'Echinacea purpurea',
    weitere: ['Roter Sonnenhut', 'Igelkopf', 'Purpurrote Kegelblume'],
    familie: 'Korbblütler',
    erkennen:
        'Der Purpur-Sonnenhut wird als Staude sechzig bis hundertzwanzig Zentimeter hoch. Seine rauen, eiförmigen Blätter sind am Rand gesägt. Auf festen Stielen sitzen große Blüten mit rosa bis purpurnen Zungen, die oft etwas herabhängen. In der Mitte wölbt sich ein stacheliger, orangebrauner Kegel wie ein kleiner Igel.',
    ort:
        'Ursprünglich lebt er in den Prärien und lichten Wäldern Nordamerikas, bei uns blüht er in vielen Gärten.',
    monate: [],
    teile: 'Blühendes Kraut, Wurzel',
    schutz: '',
    doppel: [
      Doppelgaenger('Gewöhnlicher Sonnenhut', 'Rudbeckia fulgida',
          'Er blüht gelb mit schwarzbrauner, glatter Mitte, die nicht sticht. Er wird nicht als Heilpflanze genutzt und kann Allergien auslösen.')
    ],
    nutzen:
        'Völker der nordamerikanischen Prärie nutzten verschiedene Arten des Sonnenhuts bei Wunden, Zahnschmerzen und Bissen. In den 1930er Jahren brachte der Arzneihersteller Gerhard Madaus Samen nach Deutschland, seitdem wird die Pflanze hier angebaut. Der Saft aus dem frischen, blühenden Kraut wird zur kurzen Unterstützung bei beginnender Erkältung genutzt. Äußerlich kennt man ihn als Salbe für kleine, oberflächliche Wunden.',
    zubereitung:
        'Verwende am besten fertige Tropfen, Saft oder Salbe aus der Apotheke und halte dich an die Packung. Beginne gleich bei den ersten Zeichen einer Erkältung. Salbe trägst du dünn auf die gereinigte kleine Wunde auf, aber nicht länger als eine Woche.',
    achtung:
        'Höchstens zehn Tage am Stück. Nicht bei Allergie gegen Korbblütler, Autoimmunkrankheiten, Krebs des Blutes, Tuberkulose, Immunschwäche oder Mitteln, die das Immunsystem dämpfen. Menschen mit Asthma oder Neurodermitis fragen vorher, schwere Allergien sind möglich. Nicht für Kinder unter zwölf Jahren, in Schwangerschaft und Stillzeit nur nach ärztlichem Rat.',
    fachleute:
        'Das HMPC erkennt Presssaft aus frischem Kraut zur kurzen Vorbeugung und Behandlung von Erkältungen an. Äußerlich führt es ihn als traditionelles Mittel bei kleinen, oberflächlichen Wunden.',
    hilft: ['erkaeltung', 'wunden'],
    jahr:
        'Pflanze ihn im Frühjahr in die Sonne, erfreue dich ab Juli an Blüten und Schmetterlingen und lass die Samenstände im Winter für die Vögel stehen.',
    bild: AktenBild(
        datei: 'heilkunde/sonnenhut.webp',
        breite: 960,
        hoehe: 640,
        text: 'Purpur-Sonnenhut (Echinacea), Echinacea purpurea',
        herkunft: 'Diego Delso, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Echinacea_purpurea,_Jard%C3%ADn_Bot%C3%A1nico,_M%C3%BAnich,_Alemania,_2013-09-08,_DD_01.jpg'),
  ),
  HeilPflanze(
    id: 'ringelblume',
    name: 'Ringelblume',
    lat: 'Calendula officinalis',
    weitere: ['Calendula', 'Gartenringelblume', 'Totenblume', 'Sonnenwende'],
    familie: 'Korbblütler',
    erkennen:
        'Leuchtend gelbe bis orange Blütenköpfe mit vier bis sieben Zentimetern Durchmesser sind ihr Kennzeichen. Die einjährige Pflanze wird 30 bis 60 Zentimeter hoch. Ihre länglichen, weichen Blätter und die Stängel sind fein behaart und etwas klebrig. Sie riecht herb und leicht harzig. Die reifen Samen sind eingerollt wie kleine Ringe.',
    ort:
        'Man sät sie in sonnige Gärten, von wo sie gelegentlich auf Schuttplätze verwildert.',
    monate: [],
    teile: 'Blütenköpfe und Zungenblüten',
    schutz:
        'Sie wächst im Garten so leicht, dass du sie nicht wild suchen musst.',
    doppel: [],
    nutzen:
        'Ihren Namen verdankt die Ringelblume den geringelten Samen. Hildegard von Bingen kannte sie bereits im 12. Jahrhundert, und in Bauerngärten gehörte sie lange fest dazu. Traditionell nutzt man die Blüten als Salbe oder Umschlag bei rauer, leicht entzündeter Haut, bei kleinen Schürfwunden und bei leichtem Sonnenbrand. Auch als Spülung im Mund ist sie bekannt. Früher färbte man mit den Blüten sogar Butter und Käse, und im Salat sehen sie noch heute schön aus.',
    zubereitung:
        'Für einen Umschlag übergießt du zwei Teelöffel Blüten mit 150 Millilitern heißem Wasser, wartest zehn Minuten und gießt ab. Tränke ein sauberes Tuch mit dem abgekühlten Aufguss und lege es 30 bis 60 Minuten auf. Eine fertige Salbe aus der Apotheke geht genauso gut.',
    achtung:
        'Bei einer Allergie gegen Korbblütler verzichte auf die Ringelblume. Für die Haut ist sie ab sechs Jahren, für Mund und Rachen ab zwölf Jahren gedacht. In Schwangerschaft und Stillzeit fragst du vorher nach. Tiefe, stark verschmutzte oder eitrige Wunden gehören in ärztliche Hände.',
    fachleute:
        'Ringelblumenblüten sind von der Europäischen Arzneimittel-Agentur als traditionelles pflanzliches Arzneimittel bei leichten Hautentzündungen, kleinen Wunden und leichten Entzündungen in Mund und Rachen eingestuft.',
    hilft: ['haut', 'wunden', 'mund'],
    jahr:
        'Von April an säst du sie aus, pflückst den ganzen Sommer über Blüten und hebst im Herbst die geringelten Samen für das nächste Jahr auf.',
    bild: AktenBild(
        datei: 'heilkunde/ringelblume.webp',
        breite: 960,
        hoehe: 720,
        text: 'Ringelblume, Calendula officinalis',
        herkunft: 'Betty Cai, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Calendula_officinalis,_pot_marigold.JPG'),
  ),
  HeilPflanze(
    id: 'rosmarin',
    name: 'Rosmarin',
    lat: 'Salvia rosmarinus',
    weitere: ['Meertau', 'Kranzenkraut', 'Brautkraut'],
    familie: 'Lippenblütler',
    erkennen:
        'Rosmarin ist ein immergrüner, buschiger Strauch, der über einen Meter hoch werden kann. Seine schmalen Blätter sehen aus wie Nadeln, sind oben dunkelgrün und glänzend, unten weißfilzig, und ihr Rand rollt sich ein. Die kleinen Blüten leuchten hellblau. Beim Zerreiben duften die Blätter kräftig nach Harz und Kampfer.',
    ort:
        'Wild wächst er an sonnigen Küsten und Hängen rund um das Mittelmeer, bei uns gedeiht er im Topf oder an einem geschützten Gartenplatz.',
    monate: [],
    teile: 'Blätter und junge Triebspitzen',
    schutz: '',
    doppel: [
      Doppelgaenger('Rosmarinheide', 'Andromeda polifolia',
          'Der kleine, geschützte Zwergstrauch wächst nur im Hochmoor. Seine Blätter duften nicht, und er trägt rosa Blütenglöckchen.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_andromeda_polifolia.webp',
              breite: 960,
              hoehe: 720,
              text: 'Rosmarinheide, Andromeda polifolia, giftig',
              herkunft: 'Hajotthu, CC BY 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Rosmarinheide_(Andromeda_polifolia)_03.JPG'))
    ],
    nutzen:
        'Karl der Große ließ Rosmarin in seinen Gärten anbauen, und im Mittelalter trugen ihn Brautleute als Zeichen der Treue. Als „Ungarisches Wasser“ war ein Auszug mit Weingeist an vielen Höfen beliebt. Traditionell nutzt man die Blätter bei Völlegefühl und leichten Krämpfen im Bauch. Äußerlich, vor allem als Bad, wird Rosmarin bei müden Muskeln, leichten Gelenkschmerzen und kalten Händen und Füßen geschätzt.',
    zubereitung:
        'Für Tee übergießt du einen Teelöffel Blätter mit einer Tasse heißem Wasser und lässt sie zehn Minuten ziehen. Für ein Bad kochst du eine Handvoll Blätter in einem Liter Wasser auf, lässt sie eine halbe Stunde ziehen und gießt den Sud ins Badewasser.',
    achtung:
        'In Schwangerschaft und Stillzeit nur als Küchengewürz. Tee und Bad sind nichts für Kinder unter zwölf Jahren. Bei Gallensteinen, Leberkrankheiten oder Anfallsleiden vorher ärztlich fragen. Nicht auf verletzte Haut geben. Bei hohem Blutdruck, Herzschwäche oder Venenleiden ist ein heißes Vollbad nicht geeignet. Abends kann Rosmarin wach halten.',
    fachleute:
        'Das HMPC führt Rosmarinblätter als traditionelles Mittel bei Verdauungsbeschwerden sowie als Badezusatz bei leichten Schmerzen in Muskeln und Gelenken und leichten Durchblutungsstörungen.',
    hilft: ['verdauung', 'gelenke', 'kreislauf'],
    jahr:
        'Ernte vom Frühjahr bis zum Herbst einzelne Zweige, trockne im Sommer einen Vorrat und hole den Topf vor strengem Frost ins Helle.',
    bild: AktenBild(
        datei: 'heilkunde/rosmarin.webp',
        breite: 960,
        hoehe: 720,
        text: 'Rosmarin, Salvia rosmarinus',
        herkunft: 'Margalob, CC BY-SA 4.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Rosemary_in_bloom.JPG'),
  ),
  HeilPflanze(
    id: 'salbei',
    name: 'Salbei',
    lat: 'Salvia officinalis',
    weitere: ['Echter Salbei', 'Gartensalbei', 'Küchensalbei'],
    familie: 'Lippenblütler',
    erkennen:
        'Der kleine Halbstrauch wird bis 70 Zentimeter hoch und verholzt unten. Seine länglichen Blätter sind graugrün, samtig und leicht runzelig. Im Frühsommer trägt er blauviolette Lippenblüten in lockeren Quirlen. Reibst du ein Blatt, riecht es kräftig würzig und etwas harzig. Im Mund schmeckt es bitter und zieht zusammen.',
    ort:
        'Er stammt aus dem Mittelmeerraum und wächst bei uns in sonnigen Gärten und Töpfen.',
    monate: [],
    teile: 'Blätter',
    schutz: 'Ernte ihn im eigenen Garten oder kaufe ihn in der Apotheke.',
    doppel: [
      Doppelgaenger('Roter Fingerhut', 'Digitalis purpurea',
          'Seine Blattrosette vor der Blüte sieht ähnlich weich und runzelig aus, duftet aber nicht nach Salbei. Schon kleine Mengen können lebensgefährlich auf das Herz wirken, pflücke also nie ein Blatt ohne klaren Salbeiduft.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_digitalis_purpurea.webp',
              breite: 800,
              hoehe: 1200,
              text: 'Roter Fingerhut, Digitalis purpurea, giftig',
              herkunft:
                  'Kuebi = Armin Kübelbeck, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Digitalis_purpurea_01.jpg')),
      Doppelgaenger('Wiesensalbei', 'Salvia pratensis',
          'Er wächst auf Wiesen, hat grüne, grob gekerbte Blätter in einer Rosette und duftet nur schwach.')
    ],
    nutzen:
        'Im lateinischen Namen steckt das Wort „salvare“, also retten oder bewahren. Schon Karl der Große ließ Salbei in seinen Gütern anbauen, und auch in den Klostergärten durfte er nicht fehlen. Traditionell gurgelt man mit dem Tee bei rauem Hals und gereiztem Zahnfleisch. Getrunken wird er kurze Zeit bei Völlegefühl und bei starkem Schwitzen. Viele Frauen kennen ihn deshalb auch aus den Wechseljahren.',
    zubereitung:
        'Zum Gurgeln übergießt du zwei Teelöffel Blätter mit 150 Millilitern heißem Wasser und lässt sie zehn Minuten ziehen. Spüle oder gurgle mehrmals am Tag mit dem warmen Aufguss und spucke ihn aus. Zum Trinken genügt ein Teelöffel auf eine Tasse.',
    achtung:
        'Salbei enthält Thujon, das in großen Mengen Krämpfe auslösen kann. Trinke den Tee deshalb nur kurz, höchstens ein bis zwei Wochen. Das reine Öl gehört nicht in den Mund. Verzichte in der Schwangerschaft auf Salbeitee, in der Stillzeit kann er die Milch verringern. Bei Epilepsie, Diabetesmitteln und für Kinder frage vorher ärztlich nach.',
    fachleute:
        'Salbeiblätter gelten bei der Europäischen Arzneimittel-Agentur als traditionelles pflanzliches Arzneimittel, unter anderem bei leichten Verdauungsbeschwerden, vermehrtem Schwitzen und Entzündungen in Mund und Rachen.',
    hilft: ['hals', 'mund', 'verdauung', 'frauen', 'erkaeltung'],
    jahr:
        'Vor der Blüte im Mai und Juni sind die Blätter am kräftigsten, und im Winter kannst du in milden Lagen noch einzelne frische pflücken.',
    bild: AktenBild(
        datei: 'heilkunde/salbei.webp',
        breite: 960,
        hoehe: 640,
        text: 'Salbei, Salvia officinalis',
        herkunft: 'Flocci Nivis, CC BY 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:20260614_Salvia_officinalis_01.jpg'),
  ),
  HeilPflanze(
    id: 'sanddorn',
    name: 'Sanddorn',
    lat: 'Hippophae rhamnoides',
    weitere: ['Seedorn', 'Weidendorn', 'Sandbeere', 'Fasanbeere'],
    familie: 'Ölweidengewächse',
    erkennen:
        'Sanddorn ist ein sperriger, dorniger Strauch von ein bis sechs Metern. Seine schmalen Blätter glänzen unten silbrig wie bei einer Weide. Im Spätsommer sitzen leuchtend orange, längliche Beeren dicht gedrängt direkt an den Zweigen. Sie schmecken sehr sauer und platzen beim Pflücken leicht auf. Beeren tragen nur weibliche Sträucher.',
    ort:
        'Wild wächst er auf Dünen an Nord- und Ostsee und auf Kiesbänken der Alpenflüsse, häufig ist er auch angepflanzt.',
    monate: [8, 9, 10],
    teile: 'Reife Beeren',
    schutz:
        'Dünen stehen unter Schutz und dürfen nicht betreten werden, sammle deshalb nur an erlaubten Stellen oder im Garten.',
    doppel: [
      Doppelgaenger('Feuerdorn', 'Pyracantha coccinea',
          'Feuerdorn hat breitere, glänzend grüne Blätter ohne Silberschimmer und runde Früchte in Büscheln an kleinen Stielen. Sie sind mehlig und können Bauchweh und Übelkeit auslösen.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_pyracantha_coccinea.webp',
              breite: 960,
              hoehe: 720,
              text: 'Feuerdorn, Pyracantha coccinea, giftig',
              herkunft: 'Sten, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Pyracantha-coccinea-berries.JPG'))
    ],
    nutzen:
        'In der tibetischen und mongolischen Heilkunde hat Sanddorn eine lange Geschichte. Im Norden Deutschlands schätzte man ihn vor allem als Vitaminquelle für den Winter, denn die Beeren enthalten sehr viel Vitamin C. Das orange Öl aus Fruchtfleisch und Kernen wird traditionell für trockene, gereizte Haut und zur Pflege der Schleimhäute genutzt. Saft und Mus schmecken in Joghurt, Tee und Süßspeisen.',
    zubereitung:
        'Erwärme die Beeren mit etwas Wasser, streiche sie durch ein Sieb und mische das Mus mit Honig. Ein bis zwei Esslöffel davon rührst du in Joghurt oder warmen Tee. Öl trägst du tropfenweise auf trockene Haut auf, es färbt allerdings stark orange.',
    achtung:
        'Die Säure kann bei empfindlichem Magen, Sodbrennen und wundem Mund brennen. Wer Blutverdünner nimmt, spricht Sanddornöl als Kapsel vorher ärztlich ab. In Schwangerschaft und Stillzeit sind übliche Speisemengen unbedenklich, für Kapseln fehlen sichere Angaben, auch bei Kindern. Mit Honig gesüßtes Mus ist nichts für Babys unter einem Jahr. Auf offene Wunden kein Öl geben.',
    fachleute: '',
    hilft: ['erkaeltung', 'haut'],
    jahr:
        'Ernte im September ganze Beerenzweige im Garten, friere sie ein und klopfe die Früchte gefroren ab, das schont die Finger.',
    bild: AktenBild(
        datei: 'heilkunde/sanddorn.webp',
        breite: 950,
        hoehe: 1200,
        text: 'Sanddorn, Hippophae rhamnoides',
        herkunft: 'Svdmolen, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Hippophae_rhamnoides-01_(xndr).JPG'),
  ),
  HeilPflanze(
    id: 'schafgarbe',
    name: 'Schafgarbe',
    lat: 'Achillea millefolium',
    weitere: [
      'Achilleskraut',
      'Bauchwehkraut',
      'Tausendblatt',
      'Soldatenkraut'
    ],
    familie: 'Korbblütler',
    erkennen:
        'Wie kleine grüne Federn sehen die Blätter aus, so fein sind sie zerteilt. Ein zäher, fester Stängel wird 20 bis 80 Zentimeter hoch. Oben stehen viele winzige, weiße oder zartrosa Blütenköpfe in einem flachen Schirm. Zerrieben duftet die Pflanze würzig und etwas herb, der Geschmack ist bitter.',
    ort:
        'Sie wächst auf trockenen Wiesen, Weiden, an Wegrändern und Böschungen.',
    monate: [6, 7, 8, 9],
    teile: 'Blühendes Kraut',
    schutz: '',
    doppel: [
      Doppelgaenger('Gefleckter Schierling', 'Conium maculatum',
          'Er trägt echte Dolden, deren Stiele alle aus einem Punkt kommen, hat einen hohlen Stängel mit roten Flecken und riecht nach Mäuseharn. Schafgarbe hat einen zähen, markigen Stängel und würzigen Duft.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_conium_maculatum.webp',
              breite: 800,
              hoehe: 1200,
              text: 'Gefleckter Schierling, Conium maculatum, giftig',
              herkunft:
                  'Eric Coombs, Oregon Department of Agriculture, Bugwood.org, CC BY 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Conium_maculatum_5435831.jpg'))
    ],
    nutzen:
        'Der griechische Held Achilles soll mit ihr die Wunden seiner Krieger versorgt haben, daher kommt ihr lateinischer Name. Auch später trug man sie als Soldatenkraut im Gepäck. Traditionell trinkt man den bitteren Tee bei fehlendem Appetit, Völlegefühl und Blähungen. Frauen nutzen ihn seit langer Zeit bei leichten Krämpfen während der Regel. Äußerlich legt man Umschläge auf kleine, oberflächliche Wunden oder nimmt ein warmes Sitzbad.',
    zubereitung:
        'Gieße 150 Milliliter heißes Wasser über einen Teelöffel getrocknetes Kraut und lass es zugedeckt zehn Minuten ziehen. Trinke den Tee eine halbe Stunde vor dem Essen. Für ein Sitzbad bereitest du einen kräftigen Aufguss aus etwa 100 Gramm Kraut zu und gibst ihn ins warme Wasser.',
    achtung:
        'Wer auf Korbblütler allergisch ist, lässt die Schafgarbe stehen, sie kann juckende Hautausschläge auslösen. Frischer Pflanzensaft auf der Haut verträgt sich schlecht mit Sonne. In der Schwangerschaft verzichtest du, in der Stillzeit und bei Blutverdünnern fragst du nach. Innerlich ist sie ab zwölf Jahren gedacht.',
    fachleute:
        'Schafgarbenkraut ist von der Europäischen Arzneimittel-Agentur als traditionelles pflanzliches Arzneimittel eingestuft, und zwar bei Appetitlosigkeit, leichten Verdauungsbeschwerden, leichten Regelkrämpfen und kleinen oberflächlichen Wunden.',
    hilft: ['verdauung', 'magen', 'frauen', 'wunden'],
    jahr:
        'Zarte Blättchen würzen im April den Kräuterquark, und im Juli bindest du die blühenden Stängel zu Sträußen zum Trocknen.',
    bild: AktenBild(
        datei: 'heilkunde/schafgarbe.webp',
        breite: 800,
        hoehe: 1200,
        text: 'Schafgarbe, Achillea millefolium',
        herkunft: 'SAplants, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Achillea_millefolium_(bright).jpg'),
  ),
  HeilPflanze(
    id: 'schlehe',
    name: 'Schlehe',
    lat: 'Prunus spinosa',
    weitere: ['Schwarzdorn', 'Schlehdorn', 'Heckendorn', 'Sauerpflaume'],
    familie: 'Rosengewächse',
    erkennen:
        'Schlehen bilden dichte, dornige Hecken mit fast schwarzer Rinde. Im zeitigen Frühjahr sind sie schneeweiß überzogen, noch bevor ein einziges Blatt da ist. Die Blüten duften leicht nach Mandel. Im Herbst hängen runde, blau bereifte Früchte mit einem einzigen Stein daran, die den Mund zusammenziehen.',
    ort:
        'An sonnigen Waldrändern, Feldwegen und in Hecken ist sie in ganz Mitteleuropa zu Hause.',
    monate: [3, 4, 10, 11],
    teile: 'Blüten und Früchte nach dem ersten Frost',
    schutz:
        'Die frühe Blüte ist wichtig für Wildbienen, pflücke deshalb immer nur wenige Blüten je Strauch.',
    doppel: [
      Doppelgaenger('Purgier-Kreuzdorn', 'Rhamnus cathartica',
          'Seine Früchte sind glänzend schwarz ohne blauen Reif und enthalten mehrere kleine Steine. Die Blätter stehen meist paarweise, und die Beeren führen stark ab.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_rhamnus_cathartica.webp',
              breite: 960,
              hoehe: 720,
              text: 'Purgier-Kreuzdorn, Rhamnus cathartica, giftig',
              herkunft:
                  'Matt Lavin from Bozeman, Montana, USA, CC BY-SA 2.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Rhamnus_cathartica_(8023755233).jpg')),
      Doppelgaenger('Gewöhnlicher Liguster', 'Ligustrum vulgare',
          'Er trägt kleine, schwarz glänzende Beeren in aufrechten Rispen und hat keine Dornen. Die Beeren lösen Erbrechen und Durchfall aus.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_ligustrum_vulgare.webp',
              breite: 960,
              hoehe: 960,
              text: 'Gewöhnlicher Liguster, Ligustrum vulgare, giftig',
              herkunft: 'Hladac, CC BY-SA 4.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:(ms)_Ligustrum_vulgare_10.jpg'))
    ],
    nutzen:
        'Bei der Gletschermumie Ötzi fand man eine Schlehe, die Früchte begleiten uns also seit der Steinzeit. Bauern lasen an der Blüte das Wetter ab und sprachen von der Schlehenkälte. Die herben Früchte werden traditionell zum Spülen und Gurgeln bei gereiztem Mund genutzt. Blütentee kennt die Volksheilkunde als sanften Begleiter bei Erkältung. Bekannt sind auch Schlehenlikör und Schlehenmus.',
    zubereitung:
        'Übergieße ein bis zwei Teelöffel getrocknete Blüten mit einer Tasse heißem Wasser und lass sie zehn Minuten ziehen. Für Saft übergießt du reife Früchte mit kochendem Wasser, lässt sie über Nacht stehen und kochst den abgeseihten Saft kurz auf.',
    achtung:
        'Die Steine enthalten Stoffe, aus denen Blausäure entsteht, also nie zerbeißen, mahlen oder mitkochen, bis sie aufbrechen. Blüten nur kurze Zeit und in üblicher Teemenge nutzen. Schwangere, Stillende und Kinder verzichten auf den Blütentee. Stiche der Dornen entzünden sich leicht, entferne Reste gleich und geh bei Schwellung zum Arzt.',
    fachleute:
        'Die Kommission E bewertete die Früchte positiv bei leichten Entzündungen im Mund und Rachen. Für die Blüten gab sie keine Empfehlung.',
    hilft: ['mund', 'hals', 'erkaeltung'],
    jahr:
        'Im März und April sammelst du wenige Blüten, nach dem ersten Frost im Oktober oder November die milder gewordenen Früchte.',
    bild: AktenBild(
        datei: 'heilkunde/schlehe.webp',
        breite: 960,
        hoehe: 640,
        text: 'Schlehe, Prunus spinosa',
        herkunft: 'Manfred Werner - Tsui, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Schlehdorn_(Prunus_spinosa)_Nationalpark_Donau-Auen_Orth_an_der_Donau_2012_c.jpg'),
  ),
  HeilPflanze(
    id: 'schluesselblume',
    name: 'Schlüsselblume',
    lat: 'Primula veris',
    weitere: [
      'Echte Schlüsselblume',
      'Himmelsschlüssel',
      'Wiesenprimel',
      'Petersschlüssel'
    ],
    familie: 'Primelgewächse',
    erkennen:
        'Aus einer Rosette runzeliger, weich behaarter Blätter wächst ein blattloser Stiel von 10 bis 25 Zentimetern. Oben neigen sich mehrere dottergelbe Blüten zu einer Seite. Jede trägt im Schlund fünf orange Flecken und steckt in einem weiten, aufgeblasenen Kelch. Sie duftet süß und fruchtig.',
    ort:
        'Sie wächst auf trockenen, kalkreichen Wiesen, an Hängen und in lichten Wäldern.',
    monate: [],
    teile: 'Blüten, Wurzel, nur aus Garten oder Apotheke',
    schutz:
        'Schlüsselblumen sind besonders geschützt, du darfst sie in der Natur nicht pflücken oder ausgraben.',
    doppel: [
      Doppelgaenger('Hohe Schlüsselblume', 'Primula elatior',
          'Sie blüht blassgelb, duftet kaum und hat einen engen Kelch. Sie mag feuchte Wälder und ist ebenfalls geschützt.')
    ],
    nutzen:
        'Wie ein kleiner Schlüsselbund sehen die Blüten aus. Eine Sage erzählt, dass Petrus seinen Himmelsschlüssel fallen ließ und an dieser Stelle die erste Schlüsselblume wuchs. Traditionell nutzt man Blüten und Wurzel bei Erkältungshusten, weil sie festsitzenden Schleim lösen sollen. Früher mischte man die Blüten auch in Tees für unruhige Nerven. Viele Hustensäfte enthalten heute Primelwurzel, oft zusammen mit Thymian.',
    zubereitung:
        'Nimm nur Ware aus der Apotheke oder aus dem eigenen Garten. Übergieße zwei Teelöffel getrocknete Blüten mit 150 Millilitern heißem Wasser, zehn Minuten Ziehzeit. Zubereitungen aus der Wurzel nimmst du am besten als fertigen Saft und richtest dich nach der Packungsbeilage.',
    achtung:
        'Wer auf Primeln allergisch reagiert, meidet sie ganz. Bei empfindlichem Magen, Magenschleimhautentzündung oder Geschwür ist die Wurzel nicht geeignet, sie kann Übelkeit auslösen. Blütentee ist ab zwölf Jahren gedacht, bei Wurzelsaft beachte das Alter auf der Packung. In Schwangerschaft und Stillzeit fragst du vorher nach. Nach einer Woche zum Arzt.',
    fachleute:
        'Schlüsselblumenblüten und Primelwurzel gelten bei der Europäischen Arzneimittel-Agentur als traditionelle pflanzliche Arzneimittel, die bei Erkältungshusten den Schleim lösen sollen.',
    hilft: ['husten', 'erkaeltung'],
    jahr:
        'Im April und Mai bewunderst du sie auf der Wiese, und im Herbst kannst du gekaufte Samen im Garten aussäen.',
    bild: AktenBild(
        datei: 'heilkunde/schluesselblume.webp',
        breite: 900,
        hoehe: 1200,
        text: 'Schlüsselblume, Primula veris',
        herkunft: 'Alvals, CC BY-SA 3.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Primula_veris_0x.JPG'),
  ),
  HeilPflanze(
    id: 'spitzwegerich',
    name: 'Spitzwegerich',
    lat: 'Plantago lanceolata',
    weitere: ['Wundwegerich', 'Spießkraut', 'Lungenblattl', 'Heilwegerich'],
    familie: 'Wegerichgewächse',
    erkennen:
        'Aus einer Rosette am Boden wachsen lange, schmale Blätter mit drei bis sieben Adern, die längs nebeneinander laufen. Ziehst du ein Blatt auseinander, hängen die Adern wie Fäden heraus. Der Blütenstiel ist gefurcht und blattlos. Oben sitzt eine kurze, bräunliche Ähre mit einem Kranz aus hellen Staubbeuteln.',
    ort: 'Man trifft ihn fast überall auf Wiesen, Weiden und an Wegen.',
    monate: [5, 6, 7, 8],
    teile: 'Blätter',
    schutz: '',
    doppel: [
      Doppelgaenger('Wolliger Fingerhut', 'Digitalis lanata',
          'Seine schmalen Rosettenblätter haben eine kräftige Mittelader mit Seitenadern und nicht mehrere gleich starke Längsadern. Er wächst selten wild, aber auch in Gärten, und wirkt lebensgefährlich auf das Herz.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_digitalis_lanata.webp',
              breite: 800,
              hoehe: 1200,
              text: 'Wolliger Fingerhut, Digitalis lanata, giftig',
              herkunft: 'Haplochromis, CC BY 2.5, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Digitalis_lanata_1.JPG')),
      Doppelgaenger('Breitwegerich', 'Plantago major',
          'Er hat breite, eiförmige Blätter mit deutlichem Stiel und eine lange, dünne Ähre.')
    ],
    nutzen:
        'Für Wanderer war der Spitzwegerich schon immer ein Pflaster am Wegesrand. Man zerrieb ein Blatt und legte es auf einen Mückenstich oder eine kleine Schramme. Im Jahr 2014 wurde er zur Arzneipflanze des Jahres gewählt. Traditionell nutzt man ihn als Tee oder Sirup bei trockenem Reizhusten und kratzigem Hals. Seine Schleimstoffe sollen sich wie ein feiner Film über die gereizte Schleimhaut legen.',
    zubereitung:
        'Für Tee übergießt du zwei Teelöffel getrocknete Blätter mit 150 Millilitern heißem Wasser und wartest zehn Minuten. Unterwegs wäschst du ein junges Blatt, zerreibst es zwischen sauberen Fingern und tupfst den Saft auf den Mückenstich.',
    achtung:
        'Sammle nicht an Straßen oder auf Hundewiesen. Offene, tiefe Wunden gehören nicht unter rohe Blätter, denn Erde kann Keime wie Tetanus enthalten. Bei einer Allergie gegen Wegerich verzichtest du. In Schwangerschaft und Stillzeit und bei Kindern unter drei Jahren fragst du vorher. Husten über eine Woche lässt du abklären.',
    fachleute:
        'Spitzwegerichblätter gelten bei der Europäischen Arzneimittel-Agentur als traditionelles pflanzliches Arzneimittel bei Reizungen in Mund und Rachen und damit verbundenem trockenem Husten.',
    hilft: ['husten', 'hals', 'haut', 'wunden', 'erkaeltung'],
    jahr:
        'Junge Blätter kommen im Frühling in den Salat, im Frühsommer trocknest du Vorrat für die Hustenzeit.',
    bild: AktenBild(
        datei: 'heilkunde/spitzwegerich.webp',
        breite: 901,
        hoehe: 1200,
        text: 'Spitzwegerich, Plantago lanceolata',
        herkunft: 'Hans Hillewaert, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Plantago_lanceolata_(inflorescense).jpg'),
  ),
  HeilPflanze(
    id: 'suessholz',
    name: 'Süßholz',
    lat: 'Glycyrrhiza glabra',
    weitere: ['Lakritzwurzel', 'Lakritzenholz', 'Süßwurzel'],
    familie: 'Hülsenfrüchtler',
    erkennen:
        'Süßholz ist eine Staude, die gut einen Meter hoch wird. Ihre Blätter sind gefiedert und fühlen sich durch feine Drüsen etwas klebrig an. Blassviolette Schmetterlingsblüten stehen in aufrechten Trauben. Wertvoll ist die lange, außen braune und innen gelbe Wurzel. Sie schmeckt beim Kauen intensiv süß.',
    ort:
        'Wild wächst es vom Mittelmeer bis Mittelasien, in Deutschland wurde es über Jahrhunderte rund um Bamberg angebaut.',
    monate: [],
    teile: 'Wurzel aus der Apotheke',
    schutz: '',
    doppel: [],
    nutzen:
        'Im Grab des Tutanchamun lag Süßholz, und griechische Ärzte gaben es gegen Durst und Husten. In Bamberg war der Anbau so bedeutend, dass die Gärtner als Meisterstück eine besonders lange Wurzel ausgraben mussten. Aus dem eingedickten Saft entsteht Lakritz. Traditionell nutzt man die Wurzel bei Husten mit festem Schleim sowie bei Brennen im Magen und Völlegefühl. In der chinesischen Medizin steckt sie in sehr vielen Mischungen.',
    zubereitung:
        'Koche einen knappen Teelöffel geschnittene Wurzel mit einer Tasse Wasser kurz auf, lass sie zehn Minuten ziehen und seihe ab. Trink den Tee nach dem Essen und nur für kurze Zeit. Zucker brauchst du nicht, die Wurzel ist süß genug.',
    achtung:
        'Zu viel Süßholz erhöht den Blutdruck, senkt das Kalium und kann Herzrhythmusstörungen auslösen. Nicht bei Bluthochdruck, Herz-, Leber- oder Nierenkrankheiten. Nicht zusammen mit Entwässerungstabletten, Digitalis, Kortison, Abführmitteln oder Blutdrucksenkern. Verboten in Schwangerschaft und Stillzeit, nichts für Kinder und Jugendliche. Höchstens vier Wochen und dabei keine Lakritze essen.',
    fachleute:
        'Das HMPC führt Süßholzwurzel als traditionelles Mittel bei Verdauungsbeschwerden mit Brennen und Völlegefühl und als schleimlösendes Mittel bei Husten durch Erkältung. Die Anwendung bei Magenbeschwerden ist auf vier Wochen begrenzt.',
    hilft: ['husten', 'magen'],
    jahr:
        'Pflanze im Frühjahr ein Wurzelstück in lockeren Sandboden und hab Geduld, denn ernten kannst du erst nach drei bis vier Jahren im Herbst.',
    bild: AktenBild(
        datei: 'heilkunde/suessholz.webp',
        breite: 900,
        hoehe: 1200,
        text: 'Süßholz, Glycyrrhiza glabra',
        herkunft: 'NPS Photo, gemeinfrei, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:File-Glycyrrhiza_lepidota_-_Alternate_name_American_licorice_(59d5bb46-5244-49c1-a58e-0ccfe8b463d8).jpg'),
  ),
  HeilPflanze(
    id: 'tausendgueldenkraut',
    name: 'Tausendgüldenkraut',
    lat: 'Centaurium erythraea',
    weitere: [
      'Echtes Tausendgüldenkraut',
      'Fieberkraut',
      'Bitterkraut',
      'Gallkraut'
    ],
    familie: 'Enziangewächse',
    erkennen:
        'Zart und aufrecht wächst dieses Kraut zehn bis vierzig Zentimeter hoch. Am Boden liegt eine Rosette aus eiförmigen, glatten Blättern, am kantigen Stängel sitzen kleinere Blätter in Paaren. Oben öffnen sich bei Sonne viele rosa Blütensterne mit fünf Zipfeln. Sie riechen kaum, aber alles schmeckt sehr bitter.',
    ort:
        'Man entdeckt es auf sonnigen Waldlichtungen, Magerwiesen und an trockenen Wegen.',
    monate: [],
    teile: 'Blühendes Kraut aus der Apotheke',
    schutz:
        'Alle heimischen Tausendgüldenkräuter sind besonders geschützt und dürfen nicht gepflückt werden, hol das Kraut also aus der Apotheke.',
    doppel: [
      Doppelgaenger('Kleines Tausendgüldenkraut', 'Centaurium pulchellum',
          'Es bleibt viel kleiner und hat keine Blattrosette am Boden. Auch diese Art ist geschützt.')
    ],
    nutzen:
        'Der lateinische Name erinnert an den Kentauren Chiron aus der griechischen Sage, der sich damit eine Wunde behandelt haben soll. Später verstand man das Wort falsch als „hundert Goldstücke“, und im Deutschen wurden daraus sogar tausend Gulden. Traditionell gilt das Kraut als Bittermittel. Man nutzt es, wenn der Appetit fehlt oder der Magen nach dem Essen drückt. In Kräuterschnäpsen und Magentees ist es bis heute zu finden.',
    zubereitung:
        'Übergieße einen knappen Teelöffel Kraut aus der Apotheke mit einer Tasse heißem Wasser und lass es zehn Minuten ziehen. Für mehr Appetit trinkst du kleine Schlucke eine halbe Stunde vor dem Essen. Du kannst es auch kalt ansetzen und einige Stunden stehen lassen.',
    achtung:
        'Bitterstoffe regen die Magensäure an, deshalb nicht bei Geschwüren in Magen oder Darm trinken. In Schwangerschaft und Stillzeit sowie für Kinder und Jugendliche fehlen sichere Angaben, also besser weglassen. Bei Gallensteinen vorher ärztlich fragen. Wenn die Beschwerden nach zwei Wochen noch da sind, geh zum Arzt.',
    fachleute:
        'Das HMPC führt Tausendgüldenkraut als traditionelles Mittel bei leichten Verdauungsbeschwerden und vorübergehender Appetitlosigkeit.',
    hilft: ['magen', 'verdauung'],
    jahr:
        'Von Juli bis September kannst du die rosa Sterne auf Wiesen suchen und fotografieren, den Tee holst du das ganze Jahr aus der Apotheke.',
    bild: AktenBild(
        datei: 'heilkunde/tausendgueldenkraut.webp',
        breite: 900,
        hoehe: 1200,
        text: 'Tausendgüldenkraut, Centaurium erythraea',
        herkunft: 'Hans Hillewaert, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Centaurium_erythraea_(plant).jpg'),
  ),
  HeilPflanze(
    id: 'teufelskralle',
    name: 'Teufelskralle',
    lat: 'Harpagophytum procumbens',
    weitere: [
      'Afrikanische Teufelskralle',
      'Trampelklette',
      'Ankerpflanze',
      'Südafrikanische Teufelskralle'
    ],
    familie: 'Sesamgewächse',
    erkennen:
        'Flach am Boden breitet sie ihre bis zu anderthalb Meter langen Triebe aus. Die graugrünen, gelappten Blätter wirken fleischig. Trompetenförmige Blüten leuchten rosa bis purpurrot mit gelbem Schlund. Ihren Namen hat sie von den verholzten Früchten mit langen, hakigen Armen, die sich an Tierhufen festkrallen. Genutzt werden die bitteren Speicherwurzeln.',
    ort:
        'Ihre Heimat sind die Sandböden der Kalahari in Namibia, Botswana und Südafrika.',
    monate: [],
    teile: 'Geschnittene Speicherwurzel',
    schutz:
        'Achte auf Ware aus Anbau oder nachhaltiger Wildsammlung, denn die Bestände in Afrika leiden unter zu viel Ernte.',
    doppel: [
      Doppelgaenger('Ährige Teufelskralle', 'Phyteuma spicatum',
          'Diese heimische Waldpflanze trägt nur denselben Namen. Sie hat weiße, walzenförmige Blütenähren und keine Wirkung, die der afrikanischen Pflanze entspricht.')
    ],
    nutzen:
        'Die San und Nama im Süden Afrikas nutzen die bittere Wurzel seit Generationen, etwa bei Schmerzen und Verdauungsproblemen. Anfang des 20. Jahrhunderts erfuhr der deutsche Farmer Gottreich Hubertus Mehnert davon und machte sie in Europa bekannt. Heute wird sie traditionell bei leichten Gelenkschmerzen genutzt, außerdem als Bittermittel bei Blähungen und fehlendem Appetit. Viele Familien in Namibia leben vom Sammeln, deshalb ist faire Ware wichtig.',
    zubereitung:
        'Übergieße einen Teelöffel fein geschnittene Wurzel mit zwei Tassen kochendem Wasser, lass sie mehrere Stunden bei Zimmertemperatur stehen und seihe ab. Über den Tag verteilt trinken. Weil der Tee sehr bitter ist, greifen viele lieber zu Tabletten aus der Apotheke.',
    achtung:
        'Nicht bei Geschwüren in Magen oder Darm, nicht in Schwangerschaft und Stillzeit, nicht für Kinder und Jugendliche. Bei Gallensteinen, Herzkrankheiten oder wenn du Blutverdünner nimmst, vorher ärztlich fragen. Durchfall und Bauchweh kommen vor. Geschwollene, rote oder heiße Gelenke und Schmerzen über vier Wochen gehören in die Arztpraxis.',
    fachleute:
        'Das HMPC führt Teufelskrallenwurzel als traditionelles Mittel bei leichten Gelenkschmerzen und bei leichten Verdauungsbeschwerden mit Blähungen und Appetitmangel.',
    hilft: ['gelenke', 'verdauung'],
    jahr:
        'Wenn im nasskalten Herbst die Gelenke zwicken, besprich eine Anwendung von einigen Wochen mit deiner Apotheke und bleib dabei in Bewegung.',
    bild: AktenBild(
        datei: 'heilkunde/teufelskralle.webp',
        breite: 960,
        hoehe: 640,
        text: 'Teufelskralle, Harpagophytum procumbens',
        herkunft: 'SAplants, CC BY-SA 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Harpagophytum_procumbens_1DS-II_2-2169.jpg'),
  ),
  HeilPflanze(
    id: 'thymian',
    name: 'Thymian',
    lat: 'Thymus vulgaris',
    weitere: ['Echter Thymian', 'Gartenthymian', 'Römischer Quendel'],
    familie: 'Lippenblütler',
    erkennen:
        'Dieser niedrige, buschige Halbstrauch wird 10 bis 40 Zentimeter hoch. An dünnen, holzigen Zweigen sitzen winzige, schmale Blätter, deren Ränder nach unten eingerollt sind. Die Unterseite wirkt graufilzig. Von Mai bis in den Herbst zeigen sich kleine, rosa bis weißliche Blüten. Der Duft ist warm, würzig und sehr kräftig.',
    ort:
        'Er liebt volle Sonne und trockenen, mageren Boden im Garten oder Topf.',
    monate: [],
    teile: 'Blühendes Kraut, Blätter',
    schutz:
        'Echter Thymian ist bei uns eine Gartenpflanze, wild findest du meist seinen Verwandten, den Feldthymian.',
    doppel: [
      Doppelgaenger('Feldthymian (Quendel)', 'Thymus pulegioides',
          'Er kriecht flach am Boden und hat breitere, grüne Blätter ohne eingerollten Rand. Er ist essbar, aber milder.')
    ],
    nutzen:
        'Römische Köche würzten mit Thymian, und in den Klöstern wuchs er neben Salbei und Ysop. Sein kräftiger Geruch kommt vor allem vom Thymol, das ein Berliner Apotheker schon im 18. Jahrhundert aus dem Öl gewann. Traditionell trinkt man Thymiantee bei Husten mit zähem Schleim, der sich bei einer Erkältung festsetzt. Auch als Gurgelwasser und in fettem Essen ist er beliebt, weil er das Verdauen angenehmer machen soll.',
    zubereitung:
        'Gib einen Teelöffel getrocknetes Kraut in eine Tasse, gieße 150 Milliliter heißes Wasser darüber und decke sie ab. Nach zehn Minuten abgießen und schluckweise trinken, bis zu dreimal am Tag. Wer mag, süßt mit Honig, allerdings nie für Kinder unter einem Jahr.',
    achtung:
        'Das reine ätherische Öl reizt stark und gehört nicht unverdünnt auf die Haut oder in den Mund. Bei einer Allergie gegen Lippenblütler lass Thymian weg. In Schwangerschaft und Stillzeit sowie bei Kindern unter zwölf Jahren besprichst du arzneiliche Mengen vorher. Bei Atemnot, Fieber oder eitrigem Auswurf gehst du zum Arzt.',
    fachleute:
        'Die Europäische Arzneimittel-Agentur führt Thymiankraut als traditionelles pflanzliches Arzneimittel bei Husten mit Schleim im Rahmen einer Erkältung.',
    hilft: ['husten', 'erkaeltung', 'hals', 'verdauung'],
    jahr:
        'Zur Blütezeit im Juni schneidest du das Kraut für den Wintertee, und im Frühling stutzt du den Strauch leicht, damit er dicht bleibt.',
    bild: AktenBild(
        datei: 'heilkunde/thymian.webp',
        breite: 960,
        hoehe: 720,
        text: 'Thymian, Thymus vulgaris',
        herkunft: 'Cesdeva, CC0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:CommonThyme.jpg'),
  ),
  HeilPflanze(
    id: 'vogelmiere',
    name: 'Vogelmiere',
    lat: 'Stellaria media',
    weitere: ['Hühnerdarm', 'Sternenkraut', 'Mäusedarm'],
    familie: 'Nelkengewächse',
    erkennen:
        'Saftig grüne, dünne Stängel liegen wie ein Teppich am Boden. An ihnen läuft eine einzelne Reihe feiner Haare entlang, die von Blattpaar zu Blattpaar die Seite wechselt. Die kleinen Blätter sind eiförmig und spitz. Ihre winzigen, weißen Sternblüten haben fünf tief geteilte Blütenblätter. Sie schmeckt nach jungem Mais.',
    ort:
        'Sie wächst in Gärten, auf Äckern, in Weinbergen und sogar in Blumentöpfen.',
    monate: [2, 3, 4, 5, 9, 10, 11],
    teile: 'Frisches Kraut',
    schutz: '',
    doppel: [
      Doppelgaenger('Acker-Gauchheil', 'Lysimachia arvensis',
          'Er hat einen vierkantigen Stängel ohne Haarreihe, dunkle Punkte auf der Unterseite der Blätter und rote, selten blaue Blüten. Sammle darum möglichst blühende Vogelmiere.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_lysimachia_arvensis.webp',
              breite: 960,
              hoehe: 716,
              text: 'Acker-Gauchheil, Lysimachia arvensis, giftig',
              herkunft: 'Alvesgaspar, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Flowers_March_2008-19.jpg')),
      Doppelgaenger('Garten-Wolfsmilch', 'Euphorbia peplus',
          'Bricht man sie ab, tritt weißer, ätzender Milchsaft aus, der Haut und Augen reizt. Vogelmiere hat keinen Milchsaft.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_euphorbia_peplus.webp',
              breite: 735,
              hoehe: 1200,
              text: 'Garten-Wolfsmilch, Euphorbia peplus, giftig',
              herkunft: 'Rasbak, CC BY-SA 3.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Tuinwolfsmelk_Euphorbia_peplus.jpg'))
    ],
    nutzen:
        'Vögel lieben sie, besonders Hühner und Kanarienvögel, und so kam sie zu ihrem Namen. Sogar unter dem Schnee bleibt sie grün und blüht in milden Wintern weiter. Deshalb war sie früher in der kalten Zeit ein willkommenes frisches Gemüse. Traditionell legt man das zerdrückte, kühlende Kraut auf juckende, trockene Haut. In der Volksheilkunde trank man sie auch bei Husten. Sie enthält Vitamin C und Mineralstoffe.',
    zubereitung:
        'Schneide die oberen Triebe mit der Schere ab, wasche sie und iss sie bald, denn sie welken schnell. Roh schmecken sie im Salat, auf Brot oder im Kräuterquark. Für die Haut legst du frisches, zerdrücktes Kraut in einem sauberen Tuch etwa 15 Minuten auf.',
    achtung:
        'Vogelmiere enthält Saponine, iss sie deshalb in üblichen Salatmengen und nicht schüsselweise. Auch in Schwangerschaft und Stillzeit und bei kleinen Kindern bleibt es bei kleinen Mengen. Sammle nicht auf gespritzten Äckern oder Hundewegen. Lege sie nicht auf offene Wunden, und lass einen Ausschlag, der bleibt, ärztlich ansehen.',
    fachleute: '',
    hilft: ['haut'],
    jahr:
        'Besonders im Vorfrühling und im Spätherbst ist sie zart und frisch, wenn im Beet sonst kaum noch etwas wächst.',
    bild: AktenBild(
        datei: 'heilkunde/vogelmiere.webp',
        breite: 960,
        hoehe: 720,
        text: 'Vogelmiere, Stellaria media',
        herkunft: 'Kaldari, CC0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Kaldari_Stellaria_media_01.jpg'),
  ),
  HeilPflanze(
    id: 'wacholder',
    name: 'Wacholder',
    lat: 'Juniperus communis',
    weitere: ['Machandel', 'Kranewitt', 'Reckholder', 'Krammetsbaum'],
    familie: 'Zypressengewächse',
    erkennen:
        'Wacholder wächst als Säule oder breiter Strauch, oft mehrere Meter hoch. Alle Blätter sind spitze, stechende Nadeln, die immer zu dritt in einem Kreis stehen und oben einen weißen Streifen haben. Die „Beeren“ sind kleine Zapfen. Sie sind erst grün, später blauschwarz mit hellem Reif und riechen harzig.',
    ort:
        'Typisch ist er für Heiden und beweidete Magerwiesen, etwa in der Lüneburger Heide und auf der Schwäbischen Alb.',
    monate: [9, 10, 11],
    teile: 'Reife, blauschwarze Beerenzapfen',
    schutz:
        'Viele Wacholderheiden sind Schutzgebiete, in denen du nichts mitnehmen darfst, deshalb sind Beeren aus Laden oder Apotheke die einfachste Wahl.',
    doppel: [
      Doppelgaenger('Sadebaum', 'Juniperus sabina',
          'Seine Zweige tragen an älteren Trieben kleine, anliegende Schuppen statt stechender Nadeln zu dritt und riechen zerrieben unangenehm. Er ist stark giftig, auch die Beeren, und kann tödlich wirken.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_juniperus_sabina.webp',
              breite: 760,
              hoehe: 570,
              text: 'Sadebaum, Juniperus sabina, giftig',
              herkunft: 'MPF, CC BY 2.5, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Juniperus_sabina_cult1.jpg')),
      Doppelgaenger(
          'Chinesischer Wacholder und Zierformen',
          'Juniperus chinensis',
          'Gartensträucher tragen oft Schuppen und Nadeln am selben Zweig. Nimm nie Beeren von Zierwacholder, denn er lässt sich schwer sicher vom Sadebaum unterscheiden.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_juniperus_chinensis.webp',
              breite: 960,
              hoehe: 640,
              text:
                  'Chinesischer Wacholder und Zierformen, Juniperus chinensis, giftig',
              herkunft: 'Юрий Д.К, CC BY 4.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Moscow_-_7-2026_-_Juniperus_chinensis_-_Square_of_the_Cathedral_of_Christ_the_Saviour.jpg'))
    ],
    nutzen:
        'Mit Wacholderrauch reinigte man in Pestzeiten Häuser und Ställe, und in manchen Alpentälern räuchert man noch heute in den Raunächten damit. Das Märchen vom Machandelboom trägt seinen alten Namen. Traditionell werden die Beeren bei Völlegefühl und Blähungen genutzt, außerdem zur Durchspülung bei leichten Beschwerden der Harnwege. Als Gewürz gehören sie zu Sauerkraut und Wild, und dem Gin geben sie seinen Geschmack.',
    zubereitung:
        'Zerdrücke fünf bis acht getrocknete Beeren, übergieße sie mit einer Tasse heißem Wasser und seihe nach zehn Minuten ab. Trink dazu reichlich Wasser. Für Sauerkraut oder Braten genügen einige angedrückte Beeren, die du mitkochst und vor dem Essen herausnimmst.',
    achtung:
        'Verboten in Schwangerschaft und Stillzeit, ungeeignet bei Nierenkrankheiten und wenn du wegen Herz oder Niere wenig trinken sollst. Nicht für Kinder und Jugendliche. Mit Entwässerungstabletten oder Diabetesmitteln vorher ärztlich fragen. Höchstens zwei Wochen nutzen, denn zu viel reizt die Nieren. Bei Fieber, Krämpfen oder Blut im Urin sofort zum Arzt.',
    fachleute:
        'Das HMPC führt Wacholderbeeren als traditionelles Mittel zur Durchspülung bei leichten Beschwerden der Harnwege und bei Verdauungsbeschwerden mit Völlegefühl und Blähungen.',
    hilft: ['verdauung', 'blase'],
    jahr:
        'Im Herbst sind die blauschwarzen Beeren reif, im Dezember kannst du mit einigen davon räuchern und sie in den Festtagsrotkohl geben.',
    bild: AktenBild(
        datei: 'heilkunde/wacholder.webp',
        breite: 712,
        hoehe: 950,
        text: 'Wacholder, Juniperus communis',
        herkunft: 'Nikanos, CC BY-SA 2.5, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:L%C3%BCneburger_Heide_006.jpg'),
  ),
  HeilPflanze(
    id: 'walnuss',
    name: 'Walnuss',
    lat: 'Juglans regia',
    weitere: ['Welschnuss', 'Nussbaum', 'Baumnuss'],
    familie: 'Walnussgewächse',
    erkennen:
        'Der Walnussbaum wird bis zu fünfundzwanzig Meter hoch und hat eine breite, runde Krone. Seine Blätter bestehen aus fünf bis neun glattrandigen Fiedern, die beim Zerreiben herb und würzig riechen. Im Frühjahr hängen grüne Kätzchen. Die Nüsse stecken in einer dicken, grünen Schale, die Hände braun färbt.',
    ort: 'Man findet ihn in Gärten, an Höfen und in warmen Weinbaugegenden.',
    monate: [6, 7, 9, 10],
    teile: 'Blätter im Frühsommer, Nüsse im Herbst',
    schutz:
        'Die meisten Bäume gehören jemandem, frag deshalb, bevor du Blätter oder Nüsse mitnimmst.',
    doppel: [
      Doppelgaenger('Götterbaum', 'Ailanthus altissima',
          'Seine Fiederblätter sind viel länger und haben am Grund der Fiedern kleine, stumpfe Zähne mit Drüsen. Zerrieben riechen sie unangenehm, und der Saft kann die Haut reizen.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_ailanthus_altissima.webp',
              breite: 888,
              hoehe: 1200,
              text: 'Götterbaum, Ailanthus altissima, giftig',
              herkunft: 'Darkone, CC BY-SA 2.5, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:G%C3%B6tterbaum_(Ailanthus_altissima).jpg'))
    ],
    nutzen:
        'Die Römer weihten die Walnuss dem Göttervater Jupiter und brachten sie über die Alpen. Weil der Kern wie ein kleines Gehirn aussieht, hielten Gelehrte ihn früher für gut für den Kopf. Traditionell nutzt man die Blätter nur äußerlich, als Umschlag bei leichten Entzündungen der Haut und als Bad bei schwitzenden Händen und Füßen. Die Nüsse selbst liefern wertvolle Fette und sind ein guter Vorrat für den Winter.',
    zubereitung:
        'Koche zwei Esslöffel getrocknete Blätter mit einem halben Liter Wasser auf, lass sie eine Viertelstunde ziehen und seihe ab. Im lauwarmen Sud badest du Hände oder Füße zehn Minuten, oder du tränkst ein sauberes Tuch und legst es auf.',
    achtung:
        'Nur äußerlich und nicht länger als eine Woche. Nicht auf offene Wunden oder große verletzte Stellen. Der Sud färbt Haut und Stoff vorübergehend braun. In Schwangerschaft, Stillzeit und bei Kindern fehlen sichere Angaben. Wer eine Nussallergie hat, meidet Nüsse streng, denn sie kann lebensgefährlich sein, und verzichtet auch auf den Sud.',
    fachleute:
        'Das HMPC führt Walnussblätter als traditionelles äußerliches Mittel bei leichten Hautentzündungen und bei starkem Schwitzen an Händen und Füßen.',
    hilft: ['haut'],
    jahr:
        'Trockne im Juni gesunde Blätter, sammle ab Ende September die Nüsse und lass sie einige Wochen luftig trocknen.',
    bild: AktenBild(
        datei: 'heilkunde/walnuss.webp',
        breite: 960,
        hoehe: 720,
        text: 'Walnuss, Juglans regia',
        herkunft: 'H. Zell, CC BY-SA 3.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Juglans_regia_007.jpg'),
  ),
  HeilPflanze(
    id: 'weide',
    name: 'Weide',
    lat: 'Salix alba',
    weitere: ['Silberweide', 'Weißweide', 'Kopfweide', 'Felber'],
    familie: 'Weidengewächse',
    erkennen:
        'Die Silberweide ist ein großer Baum mit tief gefurchter, grauer Rinde und biegsamen, gelblichen Zweigen. Ihre schmalen, lanzettlichen Blätter sind beidseitig fein behaart und glänzen im Wind silbrig. Mit den Blättern erscheinen im Frühjahr gelbliche oder grüne Kätzchen. Innen ist die frische Rinde hell und schmeckt sehr bitter.',
    ort:
        'Weiden stehen gern an Flüssen, Bächen und Teichen, denn sie brauchen viel Wasser.',
    monate: [3, 4],
    teile: 'Rinde zwei- bis dreijähriger Zweige',
    schutz:
        'Die Kätzchen sind die erste Nahrung der Bienen, deshalb bleiben blühende Zweige am Baum, und für Tee ist Rinde aus der Apotheke die bessere Wahl.',
    doppel: [],
    nutzen:
        'Weidenrinde begleitet die Menschen seit der Antike, schon die griechischen Ärzte kannten sie. Im Jahr 1763 berichtete der englische Pfarrer Edward Stone, dass er Fieberkranken getrocknete Rinde gegeben hatte. 1828 gewann man in München daraus den Stoff Salicin, einen Verwandten der späteren Wirkstoffe in Schmerztabletten. Traditionell wird die Rinde bei Rückenschmerzen, leichten Gelenkschmerzen, Kopfschmerzen und Fieber bei Erkältung genutzt.',
    zubereitung:
        'Setze einen Teelöffel fein geschnittene Rinde aus der Apotheke mit einer Tasse kaltem Wasser an. Langsam erhitzen, kurz köcheln lassen und nach fünf bis zehn Minuten abseihen. Trink den Tee nach dem Essen, dann verträgt ihn der Magen besser.',
    achtung:
        'Nicht für Kinder und Jugendliche, nicht in Schwangerschaft und Stillzeit. Ungeeignet bei Allergie gegen Aspirin, bei Asthma, Magengeschwüren, Blutungsneigung und schweren Leberschäden oder Nierenschäden. Nicht mit Blutverdünnern oder Schmerzmitteln wie Aspirin und Ibuprofen verbinden. Ohne Besserung nach einer Woche zum Arzt, höchstens vier Wochen anwenden.',
    fachleute:
        'Das HMPC erkennt bestimmte Auszüge aus Weidenrinde zur kurzen Behandlung von Kreuzschmerzen an. Bei leichten Gelenkschmerzen, Fieber durch Erkältung und Kopfschmerzen führt es sie als traditionelles Mittel.',
    hilft: ['gelenke', 'kopf', 'erkaeltung'],
    jahr:
        'Im März bestaunst du die Kätzchen, im Sommer ruhst du im Schatten und im Winter kannst du geschnittene Ruten zu Körben flechten.',
    bild: AktenBild(
        datei: 'heilkunde/weide.webp',
        breite: 960,
        hoehe: 720,
        text: 'Weide, Salix alba',
        herkunft: 'MPF, CC BY-SA 3.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Salix_alba_leaves.jpg'),
  ),
  HeilPflanze(
    id: 'weissdorn',
    name: 'Weißdorn',
    lat: 'Crataegus monogyna',
    weitere: ['Eingriffeliger Weißdorn', 'Hagedorn', 'Mehlbeere'],
    familie: 'Rosengewächse',
    erkennen:
        'An den Zweigen dieses dichten Strauchs sitzen spitze Dornen. Er wird zwei bis sechs Meter hoch. Seine kleinen Blätter sind in drei bis sieben Lappen geteilt. Im Mai bedecken ihn weiße Blüten mit rosa Staubbeuteln, die etwas streng riechen. Im Herbst trägt er rote, mehlige Früchte, meist mit einem Kern.',
    ort: 'Er wächst in Hecken, an Waldrändern und auf sonnigen Hängen.',
    monate: [5, 6],
    teile: 'Blätter mit Blüten',
    schutz: '',
    doppel: [
      Doppelgaenger('Schlehe', 'Prunus spinosa',
          'Sie blüht schon im März und April, bevor die Blätter kommen, und hat ungeteilte Blätter. Ihre Früchte sind blauschwarz, die Kerne darf man nicht zerbeißen.'),
      Doppelgaenger('Zweigriffeliger Weißdorn', 'Crataegus laevigata',
          'Seine Blätter sind nur schwach gelappt, und die Früchte haben meist zwei oder drei Kerne. Er wird genauso genutzt.')
    ],
    nutzen:
        'Als undurchdringliche Hecke schützte der Weißdorn Felder und Höfe, und in vielen Sagen bewachten ihn Feen. Für das Herz wurde er erst im 19. Jahrhundert richtig bekannt, nachdem ein irischer Arzt damit gearbeitet haben soll. Traditionell nutzt man Blätter und Blüten, wenn das Herz vor Aufregung klopft und der Arzt nichts Ernstes gefunden hat. Auch bei innerer Anspannung und unruhigem Schlaf trinkt man den Tee.',
    zubereitung:
        'Nimm einen Teelöffel getrocknete Blätter mit Blüten auf eine Tasse mit 150 Millilitern heißem Wasser. Lass den Tee 10 bis 15 Minuten ziehen und trinke ihn über mehrere Wochen hinweg regelmäßig, zum Beispiel morgens und abends. Lass die Herzbeschwerden aber vorher untersuchen.',
    achtung:
        'Druck oder Schmerz in der Brust, Atemnot oder Schmerzen in Arm, Bauch oder Kiefer sind ein Notfall, rufe dann sofort 112. Auch geschwollene Beine müssen untersucht werden. Nimmst du Herz- oder Blutdruckmittel, frage vorher nach. Nicht geeignet ohne Rücksprache in Schwangerschaft und Stillzeit und für Kinder unter zwölf Jahren.',
    fachleute:
        'Weißdornblätter mit Blüten führt die Europäische Arzneimittel-Agentur als traditionelles pflanzliches Arzneimittel bei nervösen Herzbeschwerden nach ärztlicher Abklärung sowie bei leichtem Stress und zur Unterstützung des Schlafs.',
    hilft: ['kreislauf', 'unruhe', 'schlaf'],
    jahr:
        'Im Mai schneidest du blühende Zweigspitzen zum Trocknen, im Oktober kochst du aus den roten Früchten Mus oder lässt sie den Vögeln.',
    bild: AktenBild(
        datei: 'heilkunde/weissdorn.webp',
        breite: 960,
        hoehe: 720,
        text: 'Weißdorn, Crataegus monogyna',
        herkunft: 'Elstro, CC BY 3.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Hawthorn_fruit.JPG'),
  ),
  HeilPflanze(
    id: 'wermut',
    name: 'Wermut',
    lat: 'Artemisia absinthium',
    weitere: ['Bitterer Beifuß', 'Wurmkraut', 'Absinth', 'Wermutkraut'],
    familie: 'Korbblütler',
    erkennen:
        'Silbergrau schimmert der ganze Halbstrauch, der bis zu einem Meter hoch wird. Seine Blätter sind mehrfach geteilt, weich und auf beiden Seiten seidig behaart. Von Juli bis September hängen viele kleine, gelbe Blütenkugeln an den Zweigen. Wermut duftet stark würzig und schmeckt so bitter wie kaum eine andere heimische Pflanze.',
    ort:
        'Er wächst an trockenen, sonnigen Wegrändern, Mauern und Schuttplätzen und oft in Kräutergärten.',
    monate: [7, 8],
    teile: 'Blätter und blühende Triebspitzen',
    schutz: '',
    doppel: [
      Doppelgaenger('Gewöhnlicher Beifuß', 'Artemisia vulgaris',
          'Beifußblätter sind oben dunkelgrün und fast kahl, nur unten weißfilzig. Er schmeckt viel weniger bitter.')
    ],
    nutzen:
        'Der Abt Walahfrid Strabo lobte den Wermut schon im 9. Jahrhundert in seinem Gedicht über den Klostergarten auf der Reichenau. Wegen seiner Bitterkeit wurde er sprichwörtlich, man spricht noch heute vom Wermutstropfen. Traditionell nutzt man ihn, wenn der Appetit fehlt oder das Essen schwer im Magen liegt. Im 19. Jahrhundert wurde er als Grundlage des Absinths bekannt, der zeitweise in vielen Ländern verboten war.',
    zubereitung:
        'Übergieße einen halben bis ganzen Teelöffel Kraut mit einer Tasse heißem Wasser und seihe nach spätestens fünf Minuten ab. Für mehr Appetit trinkst du ihn eine halbe Stunde vor dem Essen, bei Völlegefühl danach. Süße ihn nicht, denn die Bitterkeit gehört dazu.',
    achtung:
        'Nicht in Schwangerschaft und Stillzeit, nicht für Kinder und Jugendliche. Ungeeignet bei Magengeschwüren, Lebererkrankungen, verschlossenen Gallenwegen, Anfallsleiden und Allergie gegen Korbblütler. Bei Gallensteinen vorher ärztlich fragen. Wermut enthält Thujon, das in großen Mengen die Nerven schädigt. Nie das reine Öl einnehmen und höchstens zwei Wochen am Stück trinken.',
    fachleute:
        'Das HMPC führt Wermutkraut als traditionelles Mittel bei vorübergehender Appetitlosigkeit und leichten Verdauungsbeschwerden.',
    hilft: ['magen', 'verdauung'],
    jahr:
        'Ernte die Triebspitzen im Juli und August, trockne sie luftig und lege ein Säckchen davon gegen Motten in den Schrank.',
    bild: AktenBild(
        datei: 'heilkunde/wermut.webp',
        breite: 712,
        hoehe: 950,
        text: 'Wermut, Artemisia absinthium',
        herkunft: 'David Monniaux, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Artemisia_absinthium_P1210748.jpg'),
  ),
  HeilPflanze(
    id: 'malve',
    name: 'Wilde Malve',
    lat: 'Malva sylvestris',
    weitere: ['Große Käsepappel', 'Rossmalve', 'Hanfpappel'],
    familie: 'Malvengewächse',
    erkennen:
        'Fünf rosaviolette Blütenblätter mit dunklen Streifen und einer Kerbe am Ende machen sie leicht erkennbar. Die buschige Pflanze wird 30 bis 120 Zentimeter hoch. Ihre rundlichen Blätter haben fünf bis sieben stumpfe Lappen und sind locker behaart. Die flachen, runden Früchte sehen aus wie winzige Käselaibe.',
    ort:
        'Sie wächst an sonnigen Wegrändern, Mauern, Zäunen und auf Schuttplätzen.',
    monate: [6, 7, 8],
    teile: 'Blüten, Blätter',
    schutz: '',
    doppel: [
      Doppelgaenger('Moschusmalve', 'Malva moschata',
          'Ihre oberen Blätter sind tief in schmale Zipfel zerteilt, und die hellrosa Blüten duften leicht nach Moschus. Sie ist essbar.')
    ],
    nutzen:
        'Schon Griechen und Römer kochten Malvenblätter als Gemüse, und in vielen Ländern am Mittelmeer tut man das heute noch. Kinder knabberten die kleinen, runden Früchte, daher der Name Käsepappel. Mit „Papp“ war ein Brei gemeint. Traditionell nutzt man Blüten und Blätter als milden, schleimigen Tee bei kratzigem Hals und trockenem Reizhusten. Auch bei leicht gereiztem Magen trinkt man ihn. Die Blüten färben das Wasser wunderschön blau.',
    zubereitung:
        'Für einen kalten Auszug gibst du zwei Teelöffel Blüten in 150 Milliliter Wasser, lässt sie einige Stunden stehen und erwärmst das Ganze kurz zum Trinken. Schneller geht es mit heißem Wasser und zehn Minuten Ziehzeit. Lauwarm eignet sich der Tee auch zum Gurgeln.',
    achtung:
        'Die Malve gilt als sehr gut verträglich. Als Arznei ist sie ab zwölf Jahren gedacht, bei Husten von Kindern unter sechs Jahren gehst du in die Praxis. Halte zu Medikamenten eine Stunde Abstand, weil der Schleim ihre Aufnahme bremsen kann. In Schwangerschaft und Stillzeit fragst du vorher nach.',
    fachleute:
        'Malvenblüten und Malvenblätter sind von der Europäischen Arzneimittel-Agentur als traditionelle pflanzliche Arzneimittel bei Reizungen in Mund und Rachen mit trockenem Husten und bei leichten Magen- und Darmbeschwerden eingestuft.',
    hilft: ['hals', 'husten', 'magen', 'mund'],
    jahr:
        'Im Frühling kochst du junge Blätter mit anderem Gemüse, und vom Juni an streust du Blüten über den Salat oder trocknest sie.',
    bild: AktenBild(
        datei: 'heilkunde/malve.webp',
        breite: 960,
        hoehe: 720,
        text: 'Wilde Malve, Malva sylvestris',
        herkunft: 'Alvesgaspar, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Mallow_January_2008-1.jpg'),
  ),
  HeilPflanze(
    id: 'ysop',
    name: 'Ysop',
    lat: 'Hyssopus officinalis',
    weitere: ['Bienenkraut', 'Eisop', 'Ispenkraut', 'Josefskraut'],
    familie: 'Lippenblütler',
    erkennen:
        'Ysop bildet einen kleinen, dicht verzweigten Halbstrauch von etwa einem halben Meter Höhe. Die schmalen, dunkelgrünen Blätter sitzen eng an den unten verholzten Stängeln. Im Sommer zeigen sich tiefblaue, seltener rosa oder weiße Lippenblüten, die alle zu einer Seite schauen. Er riecht herb, würzig und ein wenig nach Kampfer.',
    ort:
        'Aus Südeuropa und Westasien kam er in unsere Gärten und wächst dort gern in voller Sonne auf trockenem Boden.',
    monate: [],
    teile: 'Blühendes Kraut aus dem Garten',
    schutz: '',
    doppel: [],
    nutzen:
        'In der Bibel wird eine Pflanze namens Ysop zur Reinigung genutzt, vermutlich war damit aber ein anderes Kraut gemeint. Unser Ysop wuchs im Mittelalter in vielen Klostergärten. Die Volksheilkunde nutzt den Tee traditionell bei Husten, Heiserkeit und Halsweh sowie bei Völlegefühl. Köche mögen die feine Bitternote zu Bohnen, Kartoffeln und Braten. Hummeln und Bienen besuchen die blauen Blüten den ganzen Sommer.',
    zubereitung:
        'Einen Teelöffel getrocknetes Kraut mit einer Tasse heißem Wasser übergießen, zugedeckt fünf bis zehn Minuten ziehen lassen und abseihen. Eine Tasse am Tag reicht für ein paar Tage. Lauwarm kannst du den Tee auch zum Gurgeln nehmen. Als Gewürz genügen wenige Blätter.',
    achtung:
        'Das ätherische Öl kann Krampfanfälle auslösen und darf nicht eingenommen werden. Menschen mit Epilepsie, Schwangere, Stillende und Kinder verzichten ganz auf Ysop als Heilmittel. Trink auch den Tee nur kurze Zeit. Bei Allergie gegen Lippenblütler ist er nicht geeignet. Hält der Husten länger als eine Woche an, lass ihn abklären.',
    fachleute: '',
    hilft: ['husten', 'hals', 'verdauung'],
    jahr:
        'Pflanze ihn im Mai, schneide zur Blüte im Juli einige Triebe zum Trocknen und kürze den Strauch im Frühjahr kräftig ein.',
    bild: AktenBild(
        datei: 'heilkunde/ysop.webp',
        breite: 826,
        hoehe: 1200,
        text: 'Ysop, Hyssopus officinalis',
        herkunft: 'Robert Flogaus-Faust, CC BY 4.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Hyssopus_officinalis_2_RF.jpg'),
  ),
  HeilPflanze(
    id: 'hamamelis',
    name: 'Zaubernuss',
    lat: 'Hamamelis virginiana',
    weitere: [
      'Hamamelis',
      'Virginische Zaubernuss',
      'Hexenhasel',
      'Zauberhasel'
    ],
    familie: 'Zaubernussgewächse',
    erkennen:
        'Der Strauch wird zwei bis fünf Meter hoch und sieht im Laub einer Hasel ähnlich. Seine breiten Blätter sind am Grund schief und am Rand wellig gekerbt. Erstaunlich ist die Blüte: Mitten im Herbst, wenn das Laub fällt, erscheinen gelbe Fäden wie Papierschnipsel. Sie duften zart.',
    ort:
        'Zu Hause ist sie in den Wäldern im Osten Nordamerikas, bei uns steht sie als Zierstrauch in Gärten und Parks.',
    monate: [],
    teile: 'Blätter und Rinde, als fertiges Mittel',
    schutz:
        'Nimm Salbe oder Hamameliswasser aus der Apotheke, denn die Ziersträucher im Garten sind meist andere Arten.',
    doppel: [
      Doppelgaenger('Gemeine Hasel', 'Corylus avellana',
          'Haselblätter sind weich behaart, doppelt gesägt und haben eine kleine Spitze. Im Spätwinter hängen gelbe Kätzchen daran.')
    ],
    nutzen:
        'Viele Völker im Osten Nordamerikas nutzten Rinde und Zweige für Umschläge auf gereizte Haut und Schwellungen. Siedler übernahmen dieses Wissen und suchten mit den gegabelten Zweigen auch nach Wasser. Im 19. Jahrhundert wurde destilliertes Hamameliswasser in Apotheken beliebt. Traditionell nutzt man die Pflanze bei trockener, leicht entzündeter Haut, bei kleinen Hautverletzungen und bei juckenden Hämorrhoiden. Auch Gesichtswasser enthalten sie häufig.',
    zubereitung:
        'Tränke ein sauberes Tuch mit Hamameliswasser aus der Apotheke und lege es zehn bis fünfzehn Minuten auf die gereizte Stelle. Salbe trägst du mehrmals täglich dünn auf. Mit einem lauwarmen Aufguss aus einem Teelöffel Blättern kannst du auch den Mund spülen.',
    achtung:
        'Für kleine Kinder unter sechs Jahren ist die Anwendung auf der Haut nicht ausreichend geprüft. In Schwangerschaft und Stillzeit vorher nachfragen. Blut am Stuhl gehört immer ärztlich abgeklärt, auch wenn du Hämorrhoiden vermutest. Wird die Haut nach einer Woche nicht besser, eitert sie oder brennt das Mittel, hör auf und geh zum Arzt.',
    fachleute:
        'Das HMPC führt Hamamelis als traditionelles Mittel bei leichten Hautentzündungen und trockener Haut, bei Jucken und Brennen durch Hämorrhoiden und zum Spülen bei leichten Entzündungen im Mund.',
    hilft: ['haut', 'wunden', 'mund'],
    jahr:
        'Im Sommer kühlt Hamameliswasser gereizte Haut, und im Spätherbst kannst du in Parks nach den gelben Fadenblüten schauen.',
    bild: AktenBild(
        datei: 'heilkunde/hamamelis.webp',
        breite: 900,
        hoehe: 1200,
        text: 'Zaubernuss, Hamamelis virginiana',
        herkunft: 'BotBln, CC BY-SA 3.0, Wikimedia Commons',
        url:
            'https://commons.wikimedia.org/wiki/File:Hamamelis_virginiana_FlowersLeaves_BotGardBln0906.JPG'),
  ),
  HeilPflanze(
    id: 'zwiebel',
    name: 'Zwiebel',
    lat: 'Allium cepa',
    weitere: ['Küchenzwiebel', 'Zipolle', 'Bolle', 'Zwiebellauch'],
    familie: 'Amaryllisgewächse',
    erkennen:
        'Aus der runden, geschichteten Zwiebel wachsen blaugrüne, hohle Blätter wie Röhren. Im zweiten Jahr erscheint auf einem bauchigen Stiel eine Kugel aus vielen weißlichen Sternblüten. Die trockene Außenhaut ist braun, rot oder weiß. Beim Schneiden treibt ihr scharfer Dampf Tränen in die Augen.',
    ort:
        'Sie ist eine uralte Kulturpflanze aus Asien und wächst heute in Gärten und auf Feldern in aller Welt.',
    monate: [],
    teile: 'Frische Zwiebel',
    schutz: '',
    doppel: [
      Doppelgaenger('Narzisse', 'Narcissus pseudonarcissus',
          'Narzissenzwiebeln aus dem Keller oder Beet sehen Küchenzwiebeln ähnlich, riechen aber nicht nach Zwiebel. Bewahre Blumenzwiebeln immer getrennt auf, denn sie lösen heftiges Erbrechen aus.',
          giftig: true,
          bild: AktenBild(
              datei: 'heilkunde/g_narcissus_pseudonarcissus.webp',
              breite: 900,
              hoehe: 1200,
              text: 'Narzisse, Narcissus pseudonarcissus, giftig',
              herkunft: 'Pierre Poschadel, CC BY-SA 4.0, Wikimedia Commons',
              url:
                  'https://commons.wikimedia.org/wiki/File:Avilly-Saint-L%C3%A9onard_(60),_fleurissement_des_jonquilles_dans_la_for%C3%AAt_de_Chantilly_2.JPG'))
    ],
    nutzen:
        'Für die alten Ägypter war die Zwiebel so wichtig, dass sie sie ihren Toten mit ins Grab gaben. In unseren Breiten gehörte sie in jede Hausapotheke. Zwiebelsaft mit Honig oder Zucker wird traditionell bei Husten genutzt, das warme Zwiebelsäckchen bei Ohrenschmerzen. Eine frische Scheibe legt man gern auf einen Insektenstich. Auch für Appetit und Gefäße wurde sie in der Volksheilkunde geschätzt.',
    zubereitung:
        'Hacke eine Zwiebel klein, mische sie in einem Glas mit zwei Esslöffeln Honig oder Zucker und lass sie einige Stunden ziehen. Den Saft abgießen, kalt stellen und in ein bis zwei Tagen verbrauchen. Davon nimmst du mehrmals täglich einen Teelöffel.',
    achtung:
        'Honig ist für Kinder unter einem Jahr gefährlich. Rohe Zwiebeln können Blähungen und Sodbrennen machen. Zwiebelsäckchen nur handwarm auflegen und nichts in den Gehörgang träufeln. Ohrenschmerzen bei kleinen Kindern, mit Fieber oder Ausfluss gehören noch am selben Tag in die Arztpraxis. In Schwangerschaft und Stillzeit bleibst du bei Küchenmengen.',
    fachleute:
        'Die Kommission E bewertete Zwiebeln positiv bei Appetitlosigkeit und zur Vorbeugung altersbedingter Veränderungen der Gefäße.',
    hilft: ['husten', 'erkaeltung', 'haut'],
    jahr:
        'Stecke im April kleine Steckzwiebeln, ernte im August bei gelbem Laub und lagere sie luftig für die Hustenzeit im Winter.',
    bild: AktenBild(
        datei: 'heilkunde/zwiebel.webp',
        breite: 960,
        hoehe: 960,
        text: 'Zwiebel, Allium cepa',
        herkunft: 'Colin, CC BY-SA 3.0, Wikimedia Commons',
        url: 'https://commons.wikimedia.org/wiki/File:Mixed_onions.jpg'),
  ),
];
