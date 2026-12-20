// Symbol-Lexikon: one symbol and its picture. Plain const data, works offline.

import '../../widgets/cinematic/wb_remote_asset.dart';

/// Where a symbol is at home.
enum SymbolKultur {
  aegypten('Ägypten'),
  antike('Griechenland und Rom'),
  kelten('Kelten'),
  nordeuropa('Nordeuropa'),
  christentum('Christentum'),
  judentum('Judentum'),
  islam('Islam'),
  indien('Indien'),
  buddhismus('Buddhismus'),
  china('China'),
  japan('Japan'),
  afrika('Afrika'),
  amerika('Amerika'),
  europa('Europa'),
  orient('Alter Orient'),
  weltweit('Weltweit');

  const SymbolKultur(this.label);
  final String label;
}

/// A free picture on Wikimedia Commons with author and licence.
class Symbolbild {
  const Symbolbild(
    this.datei, {
    required this.klein,
    required this.urheber,
    required this.lizenz,
    this.zeigt = '',
    this.gross = false,
    this.foto = false,
    this.uebersicht = false,
  }) : eigen = false;

  /// Own 3D picture of a sign without a free photo, path below pages_extra.
  const Symbolbild.eigen(this.datei, {this.zeigt = ''})
      : klein = '${WBRemoteAsset.pagesBase}/$datei',
        urheber = 'Eigenes 3D-Bild',
        lizenz = '',
        gross = false,
        foto = true,
        uebersicht = false,
        eigen = true;

  /// File name on Commons.
  final String datei;

  /// Made for this app, not from Commons.
  final bool eigen;

  /// Address of the picture, 500 px wide.
  final String klein;
  final String urheber;
  final String lizenz;

  /// What can be seen, for example which old piece carries the symbol.
  final String zeigt;

  /// A photo of something real, not a drawing.
  final bool foto;

  /// Shows several symbols at once, so it does not stand for one in lists.
  final bool uebersicht;

  /// The file is large enough for a 960 px version.
  final bool gross;

  String get vorschau => klein.replaceFirst('/500px-', '/250px-');
  String get voll => gross ? klein.replaceFirst('/500px-', '/960px-') : klein;

  /// Page with author and licence, empty for an own picture.
  String get seite => eigen
      ? ''
      : 'https://commons.wikimedia.org/wiki/'
          '${Uri.encodeComponent('File:${datei.replaceAll(' ', '_')}')}';
}

class Symbolzeichen {
  const Symbolzeichen({
    required this.id,
    required this.name,
    required this.gruppe,
    required this.kultur,
    required this.herkunft,
    required this.bedeutung,
    this.heute = '',
    this.wo = '',
    this.erzaehlt = '',
    this.bekannt = '',
    this.weitere = const [],
    this.aehnlich = const [],
    this.such = const [],
    this.zeichen = '',
    this.asset = '',
    this.wiki = '',
    this.wikidata = '',
    this.bild,
    this.zeichnung,
    this.ohneBild = false,
    this.rechtshinweis = false,
  });

  final String id;
  final String name;

  /// Other names.
  final List<String> weitere;

  /// Id of the group in [symbolGruppen].
  final String gruppe;
  final SymbolKultur kultur;

  /// Culture and time in words.
  final String herkunft;
  final String bedeutung;
  final String heute;
  final String wo;

  /// What people tell about it.
  final String erzaehlt;

  /// What is known about that.
  final String bekannt;

  /// Ids of similar symbols.
  final List<String> aehnlich;
  final List<String> such;

  /// The sign itself, only if every phone can draw it.
  final String zeichen;

  /// Picture in the app.
  final String asset;

  /// Title of the German Wikipedia article.
  final String wiki;
  final String wikidata;
  final Symbolbild? bild;

  /// The plain sign, next to a photo of an original.
  final Symbolbild? zeichnung;

  /// Deliberately shown without any picture.
  final bool ohneBild;

  /// Showing it in public can be an offence in Germany (§ 86a StGB).
  final bool rechtshinweis;

  String get wikiUrl => wiki.isEmpty
      ? ''
      : 'https://de.wikipedia.org/wiki/'
          '${Uri.encodeComponent(wiki.replaceAll(' ', '_'))}';
  String get wikidataUrl =>
      wikidata.isEmpty ? '' : 'https://www.wikidata.org/wiki/$wikidata';
}

const symbolRechtshinweis =
    'Dieses Zeichen öffentlich zu zeigen, kann in Deutschland nach § 86a StGB '
    'strafbar sein. Ausgenommen sind unter anderem Aufklärung, Kunst und '
    'Wissenschaft. Foto und Zeichnung dienen allein der Aufklärung: Sie '
    'zeigen, wie das Zeichen aussieht und wo es vorkam, und werben nicht '
    'dafür.';

/// For the old religious sign, shown on a piece thousands of years old.
const symbolRechtshinweisAlt =
    'Die abgebildete Schale ist Jahrtausende älter als der '
    'Nationalsozialismus. Das Hakenkreuz der Nationalsozialisten öffentlich '
    'zu zeigen, ist in Deutschland nach § 86a StGB strafbar. Ausgenommen sind '
    'unter anderem Aufklärung, Kunst und Wissenschaft.';

const symbolOhneBild = 'Dieses Zeichen beschreiben wir nur, ohne Bild.';
