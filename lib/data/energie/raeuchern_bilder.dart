// Original photos from Wikimedia Commons with author and licence.

import '../akten/akten_modell.dart';

const raeuchernBilder = <String, AktenBild>{
  'weihrauch': AktenBild(
    datei: 'energie/raeuchern/weihrauch.webp',
    breite: 1280,
    hoehe: 1377,
    text:
        'Weihrauch raucht auf einem Stück Kohle.',
    herkunft:
        'Spacebirdy, CC BY-SA 3.0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Weihrauch.jpg',
  ),
  'myrrhe': AktenBild(
    datei: 'energie/raeuchern/myrrhe.webp',
    breite: 1280,
    hoehe: 960,
    text:
        'Körner aus Myrrhe.',
    herkunft:
        'Gaius Cornelius, gemeinfrei, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Myrrh.JPG',
  ),
  'benzoe': AktenBild(
    datei: 'energie/raeuchern/benzoe.webp',
    breite: 1280,
    hoehe: 960,
    text:
        'Stücke aus Benzoeharz.',
    herkunft:
        'Maša Sinreih in Valentina Vivod, CC BY-SA 3.0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Benzo%C3%AB1.JPG',
  ),
  'copal': AktenBild(
    datei: 'energie/raeuchern/copal.webp',
    breite: 1280,
    hoehe: 1127,
    text:
        'Polierte Stücke Kopal aus Madagaskar.',
    herkunft:
        'Didier Descouens, CC BY-SA 4.0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Copal_Madagascar.jpg',
  ),
  'dammar': AktenBild(
    datei: 'energie/raeuchern/dammar.webp',
    breite: 1280,
    hoehe: 960,
    text:
        'Helles Dammarharz.',
    herkunft:
        'Metoc, CC BY-SA 2.5, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Dammar.jpg',
  ),
  'bernstein': AktenBild(
    datei: 'energie/raeuchern/bernstein.webp',
    breite: 1202,
    hoehe: 800,
    text:
        'Viele Stücke Bernstein.',
    herkunft:
        'Lanzi, CC BY-SA 3.0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Amber_Bernstein_many_stones.jpg',
  ),
  'mastix': AktenBild(
    datei: 'energie/raeuchern/mastix.webp',
    breite: 1280,
    hoehe: 960,
    text:
        'Tropfen aus Mastixharz neben einem Streichholz.',
    herkunft:
        'Slashme, CC BY-SA 3.0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Mastic.jpg',
  ),
  'styrax': AktenBild(
    datei: 'energie/raeuchern/styrax.webp',
    breite: 1114,
    hoehe: 1400,
    text:
        'Früchte des Orientalischen Amberbaums, aus dem Styrax kommt.',
    herkunft:
        'Zeynel Cebeci, CC BY-SA 4.0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Liquidambar_orientalis_-_Turkish_sweetgum_03.jpg',
  ),
  'drachenblut': AktenBild(
    datei: 'energie/raeuchern/drachenblut.webp',
    breite: 1280,
    hoehe: 775,
    text:
        'Drachenblut als Pulver und in Stücken.',
    herkunft:
        'Andy Dingley, CC BY-SA 3.0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Dragon%27s_blood_(Daemomorops_draco).jpg',
  ),
  'fichtenharz': AktenBild(
    datei: 'energie/raeuchern/fichtenharz.webp',
    breite: 1100,
    hoehe: 823,
    text:
        'Harz in einem Baumstamm, hier bei einer Waldkiefer.',
    herkunft:
        'Beentree, CC BY-SA 3.0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Resin_pocket_pinus_sylvestris_beentree.jpg',
  ),
  'adlerholz': AktenBild(
    datei: 'energie/raeuchern/adlerholz.webp',
    breite: 950,
    hoehe: 713,
    text:
        'Ein Stück dunkles, harzreiches Adlerholz.',
    herkunft:
        'Prof. sc. gen. Stephan Alexander Peter, CC0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Highend_Agarwood_Kyara.jpg',
  ),
  'palosanto': AktenBild(
    datei: 'energie/raeuchern/palosanto.webp',
    breite: 732,
    hoehe: 1100,
    text:
        'Ein Palo-Santo-Baum.',
    herkunft:
        'Haplochromis, CC BY-SA 3.0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Bursera_graveolens.jpg',
  ),
  'zeder': AktenBild(
    datei: 'energie/raeuchern/zeder.webp',
    breite: 1280,
    hoehe: 652,
    text:
        'Holz der Libanon-Zeder.',
    herkunft:
        'Philipp Zinger, CC BY-SA 4.0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Libanon-Zeder_Holz.JPG',
  ),
  'zimt': AktenBild(
    datei: 'energie/raeuchern/zimt.webp',
    breite: 1280,
    hoehe: 734,
    text:
        'Zimtstangen und gemahlener Zimt.',
    herkunft:
        'Simon A. Eugster, CC BY-SA 3.0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Cinnamomum_verum_spices.jpg',
  ),
  'sternanis': AktenBild(
    datei: 'energie/raeuchern/sternanis.webp',
    breite: 1024,
    hoehe: 722,
    text:
        'Früchte des Echten Sternanis.',
    herkunft:
        'Ies, CC BY-SA 3.0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Illicium_verum_2006-10-17.jpg',
  ),
  'weisser_salbei': AktenBild(
    datei: 'energie/raeuchern/weisser_salbei.webp',
    breite: 1052,
    hoehe: 1100,
    text:
        'Gebundene Bündel aus Weißem Salbei in einem Korb.',
    herkunft:
        'Paloma Cervantes, CC BY-SA 3.0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:White_sage_smudge_sticks.jpg',
  ),
  'lorbeer': AktenBild(
    datei: 'energie/raeuchern/lorbeer.webp',
    breite: 825,
    hoehe: 1100,
    text:
        'Zweige des Echten Lorbeers.',
    herkunft:
        'Je Hyuk Lee, CC BY-SA 3.0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Echter_Lorbeer_-_Bl%C3%A4tter,_Bl%C3%BCtenknospen_und_reife_Fr%C3%BCchte.jpg',
  ),
  'mariengras': AktenBild(
    datei: 'energie/raeuchern/mariengras.webp',
    breite: 1050,
    hoehe: 1400,
    text:
        'Blühendes Mariengras.',
    herkunft:
        'Agnieszka Kwiecień, Nova, CC BY-SA 4.0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Hierochloe_odorata_Tur%C3%B3wka_wonna_2021-04-24_01.jpg',
  ),
  'eisenkraut': AktenBild(
    datei: 'energie/raeuchern/eisenkraut.webp',
    breite: 1280,
    hoehe: 1277,
    text:
        'Blüten des Echten Eisenkrauts.',
    herkunft:
        'Helge Klaus Rieder, CC0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Echtes-eisenkrautH1a.jpg',
  ),
  'alant': AktenBild(
    datei: 'energie/raeuchern/alant.webp',
    breite: 1280,
    hoehe: 1168,
    text:
        'Verblühter Echter Alant.',
    herkunft:
        'gemeinfrei, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Echter_Alant_(Inula_helenium)_02c.jpg',
  ),
  'speik': AktenBild(
    datei: 'energie/raeuchern/speik.webp',
    breite: 1280,
    hoehe: 850,
    text:
        'Blühender Echter Speik.',
    herkunft:
        'HermannSchachner, CC0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Valeriana_celtica_(Echt-Speik)_IMG_2618.jpg',
  ),
  'kirche': AktenBild(
    datei: 'energie/raeuchern/kirche.webp',
    breite: 838,
    hoehe: 580,
    text:
        'Ein Weihrauchfass schwingt in einer katholischen Messe.',
    herkunft:
        'JoeJ10, CC BY-SA 4.0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Incense_at_Roman_Catholic_Mass.jpg',
  ),
  'qustul': AktenBild(
    datei: 'energie/raeuchern/qustul.webp',
    breite: 1280,
    hoehe: 1105,
    text:
        'Räuchergefäß aus Kalkstein aus Qustul in Nubien, rund 5000 Jahre alt.',
    herkunft:
        'Daderot, CC0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Qustul_Incense_Burner,_Qustal,_Nubia,_Cemetery_L,_tomb_24,_A-Group,_3200-3000_BC,_limestone_-_Oriental_Institute_Museum,_University_of_Chicago_-_DSC08007.JPG',
  ),
  'sandelholz': AktenBild(
    datei: 'energie/raeuchern/sandelholz.webp',
    breite: 640,
    hoehe: 480,
    text:
        'Eine Sandelholz-Pflanze auf Hawaii.',
    herkunft:
        'Kowloonese, CC BY-SA 3.0, Wikimedia Commons',
    url:
        'https://commons.wikimedia.org/wiki/File:Sandalwood.jpg',
  ),
};
