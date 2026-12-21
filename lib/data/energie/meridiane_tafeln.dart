// Historical charts of the twelve meridians, one for each. The Chinese name on
// the margin of every chart was compared with the meridian it stands for.

import '../akten/akten_modell.dart';

/// By the short form of the meridian, for example `Lu`.
const meridianTafeln = <String, AktenBild>{
  'Lu': AktenBild(
    datei: 'energie/meridiane/lunge.webp',
    breite: 1181,
    hoehe: 1500,
    text: 'Chinesisches Aquarell aus dem 18. Jahrhundert mit dem Verlauf und '
        'den Punkten. Meridian: Lunge.',
    herkunft: 'Wellcome Collection, gemeinfrei',
    url: 'https://wellcomecollection.org/works/a89grsc6',
  ),
  'Di': AktenBild(
    datei: 'energie/meridiane/dickdarm.webp',
    breite: 978,
    hoehe: 1208,
    text: 'Chinesisches Aquarell aus dem 18. Jahrhundert mit dem Verlauf und '
        'den Punkten. Meridian: Dickdarm.',
    herkunft: 'Wellcome Collection, gemeinfrei',
    url: 'https://wellcomecollection.org/works/awcrbwbj',
  ),
  'Ma': AktenBild(
    datei: 'energie/meridiane/magen.webp',
    breite: 1164,
    hoehe: 1500,
    text: 'Chinesisches Aquarell aus dem 18. Jahrhundert mit dem Verlauf und '
        'den Punkten. Meridian: Magen.',
    herkunft: 'Wellcome Collection, gemeinfrei',
    url: 'https://wellcomecollection.org/works/rq2r6bde',
  ),
  'Mi': AktenBild(
    datei: 'energie/meridiane/milz.webp',
    breite: 923,
    hoehe: 1500,
    text: 'Alte chinesische Tuschezeichnung mit dem Verlauf und '
        'den Punkten. Meridian: Milz.',
    herkunft: 'Wellcome Collection, CC BY 4.0',
    url: 'https://wellcomecollection.org/works/f7u5hcak',
  ),
  'He': AktenBild(
    datei: 'energie/meridiane/herz.webp',
    breite: 1162,
    hoehe: 1501,
    text: 'Chinesisches Aquarell aus dem 18. Jahrhundert mit dem Verlauf und '
        'den Punkten. Meridian: Herz.',
    herkunft: 'Wellcome Collection, gemeinfrei',
    url: 'https://wellcomecollection.org/works/mqu5bkwc',
  ),
  'Dü': AktenBild(
    datei: 'energie/meridiane/duenndarm.webp',
    breite: 1156,
    hoehe: 1501,
    text: 'Chinesisches Aquarell aus dem 18. Jahrhundert mit dem Verlauf und '
        'den Punkten. Meridian: Dünndarm.',
    herkunft: 'Wellcome Collection, gemeinfrei',
    url: 'https://wellcomecollection.org/works/yuk9ujd3',
  ),
  'Bl': AktenBild(
    datei: 'energie/meridiane/blase.webp',
    breite: 934,
    hoehe: 1200,
    text: 'Chinesisches Aquarell aus dem 18. Jahrhundert mit dem Verlauf und '
        'den Punkten. Meridian: Blase.',
    herkunft: 'Wellcome Collection, gemeinfrei',
    url: 'https://wellcomecollection.org/works/hqgrcjma',
  ),
  'Ni': AktenBild(
    datei: 'energie/meridiane/niere.webp',
    breite: 1108,
    hoehe: 1500,
    text: 'Chinesisches Aquarell aus dem 18. Jahrhundert mit dem Verlauf und '
        'den Punkten. Meridian: Niere.',
    herkunft: 'Wellcome Collection, gemeinfrei',
    url: 'https://wellcomecollection.org/works/edw392t9',
  ),
  'Pe': AktenBild(
    datei: 'energie/meridiane/herzbeutel.webp',
    breite: 1139,
    hoehe: 1500,
    text: 'Chinesisches Aquarell aus dem 18. Jahrhundert mit dem Verlauf und '
        'den Punkten. Meridian: Herzbeutel.',
    herkunft: 'Wellcome Collection, gemeinfrei',
    url: 'https://wellcomecollection.org/works/sjmtqngc',
  ),
  '3E': AktenBild(
    datei: 'energie/meridiane/erwaermer.webp',
    breite: 1115,
    hoehe: 1500,
    text: 'Chinesisches Aquarell aus dem 18. Jahrhundert mit dem Verlauf und '
        'den Punkten. Meridian: Dreifacher Erwärmer.',
    herkunft: 'Wellcome Collection, gemeinfrei',
    url: 'https://wellcomecollection.org/works/vp6usuqq',
  ),
  'Gb': AktenBild(
    datei: 'energie/meridiane/gallenblase.webp',
    breite: 940,
    hoehe: 1432,
    text: 'Alter chinesischer Holzschnitt mit dem Verlauf und '
        'den Punkten. Meridian: Gallenblase.',
    herkunft: 'Wellcome Collection, gemeinfrei',
    url: 'https://wellcomecollection.org/works/tjsdphag',
  ),
  'Le': AktenBild(
    datei: 'energie/meridiane/leber.webp',
    breite: 1164,
    hoehe: 1500,
    text: 'Chinesisches Aquarell aus dem 18. Jahrhundert mit dem Verlauf und '
        'den Punkten. Meridian: Leber.',
    herkunft: 'Wellcome Collection, gemeinfrei',
    url: 'https://wellcomecollection.org/works/fd226447',
  ),
};
