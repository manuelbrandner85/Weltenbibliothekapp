// Organisations of the "Macht-Netz" and what connects them. Every link is a
// statement in Wikidata, read on 20 December 2026: statements with an end date
// are left out, shares carry the year of their number. Nothing here is
// estimated. Wikidata is free to use (CC0).

/// Groups for filter and colour.
enum MachtArt {
  geld('Geld'),
  technik('Technik'),
  medien('Medien'),
  medizin('Medizin'),
  ruestung('Rüstung'),
  energie('Energie'),
  staat('Staaten'),
  runden('Stiftungen und Runden'),
  menschen('Menschen');

  const MachtArt(this.label);
  final String label;
}

/// What a link means, always read from [MachtLink.von] to [MachtLink.zu].
enum MachtBezug { anteil, besitz, tochter, mitglied, gruender, gruenderBesitz }

class MachtOrt {
  const MachtOrt(this.id, this.name, this.art, this.was);

  /// Number of the entry in Wikidata, also the way to its source.
  final String id;
  final String name;
  final MachtArt art;
  final String was;

  String get quelle => 'https://www.wikidata.org/wiki/$id';
}

class MachtLink {
  const MachtLink(this.von, this.zu, this.bezug, [this.prozent, this.jahr]);
  final String von;
  final String zu;
  final MachtBezug bezug;

  /// Share in percent and the year of that number.
  final double? prozent;
  final int? jahr;
}

/// What the other end of [link] is, read from the entry [id].
String bezugText(MachtLink link, String id) {
  final p = link.prozent;
  final zahl = p == null
      ? ''
      : '${p.toStringAsFixed(1).replaceFirst('.0', '').replaceFirst('.', ',')} %'
          ' (Stand ${link.jahr})';
  if (link.zu == id) {
    return switch (link.bezug) {
      MachtBezug.anteil => 'hält hier $zahl',
      MachtBezug.besitz => 'hält hier Anteile',
      MachtBezug.tochter => 'steht darüber',
      MachtBezug.mitglied => 'ist hier Mitglied',
      MachtBezug.gruender => 'hat dies gegründet oder mitgegründet',
      MachtBezug.gruenderBesitz =>
        'hat dies gegründet oder mitgegründet, hält Anteile',
    };
  }
  return switch (link.bezug) {
    MachtBezug.anteil => 'Anteil von $zahl',
    MachtBezug.besitz => 'Anteile daran',
    MachtBezug.tochter => 'gehört dazu',
    MachtBezug.mitglied => 'dort Mitglied',
    MachtBezug.gruender => 'gegründet oder mitgegründet',
    MachtBezug.gruenderBesitz => 'gegründet oder mitgegründet, hält Anteile',
  };
}

/// All links of one entry.
List<MachtLink> linksVon(String id) => [
      for (final l in machtLinks)
        if (l.von == id || l.zu == id) l,
    ];

/// Day the links were read.
const machtNetzStand = '20.12.2026';

const machtOrte = <MachtOrt>[
  MachtOrt(
      'Q219635', 'BlackRock', MachtArt.geld, 'Vermögensverwalter aus den USA'),
  MachtOrt('Q849363', 'Vanguard', MachtArt.geld, 'Fondsanbieter aus den USA'),
  MachtOrt(
      'Q2037125', 'State Street', MachtArt.geld, 'Finanzdienstleister aus den USA'),
  MachtOrt('Q192314', 'JPMorgan Chase', MachtArt.geld, 'Bank aus den USA'),
  MachtOrt('Q193326', 'Goldman Sachs', MachtArt.geld, 'Bank aus den USA'),
  MachtOrt('Q334204', 'Morgan Stanley', MachtArt.geld, 'Bank aus den USA'),
  MachtOrt(
      'Q93355369', 'Citadel Securities', MachtArt.geld, 'Wertpapierhändler aus den USA'),
  MachtOrt('Q190464', 'HSBC', MachtArt.geld, 'Großbank aus Großbritannien'),
  MachtOrt('Q66048', 'Deutsche Bank', MachtArt.geld, 'Bank aus Deutschland'),
  MachtOrt('Q1537151', 'Rothschild & Co', MachtArt.geld, 'Bank aus Frankreich'),
  MachtOrt('Q53536', 'Federal Reserve', MachtArt.geld, 'Zentralbank der USA'),
  MachtOrt(
      'Q8901', 'Europäische Zentralbank', MachtArt.geld, 'Zentralbank des Euroraums'),
  MachtOrt(
      'Q309195', 'Bank für Internationalen Zahlungsausgleich', MachtArt.geld, 'Bank der Zentralbanken in Basel'),
  MachtOrt(
      'Q7804', 'Internationaler Währungsfonds', MachtArt.geld, 'Sonderorganisation der Vereinten Nationen'),
  MachtOrt('Q7164', 'Weltbank', MachtArt.geld, 'Entwicklungsbank'),
  MachtOrt(
      'Q320863', 'Weltbankgruppe', MachtArt.geld, 'Dach mehrerer Entwicklungsbanken'),
  MachtOrt(
      'Q20800404', 'Alphabet', MachtArt.technik, 'Dachgesellschaft von Google'),
  MachtOrt('Q95', 'Google', MachtArt.technik, 'Technologiefirma aus den USA'),
  MachtOrt(
      'Q15733006', 'Google DeepMind', MachtArt.technik, 'Forschung an künstlicher Intelligenz'),
  MachtOrt('Q866', 'YouTube', MachtArt.technik, 'Videoportal'),
  MachtOrt(
      'Q380', 'Meta', MachtArt.technik, 'Firma hinter Facebook, Instagram und WhatsApp'),
  MachtOrt(
      'Q209330', 'Instagram', MachtArt.technik, 'Netzwerk für Fotos und Videos'),
  MachtOrt(
      'Q3884', 'Amazon', MachtArt.technik, 'Onlinehandel und Rechenzentren'),
  MachtOrt('Q2283', 'Microsoft', MachtArt.technik, 'Softwarefirma aus den USA'),
  MachtOrt('Q213660', 'LinkedIn', MachtArt.technik, 'Netzwerk für den Beruf'),
  MachtOrt('Q364', 'GitHub', MachtArt.technik, 'Dienst für Softwareprojekte'),
  MachtOrt('Q312', 'Apple', MachtArt.technik, 'Technologiefirma aus den USA'),
  MachtOrt('Q478214', 'Tesla', MachtArt.technik, 'Hersteller von Elektroautos'),
  MachtOrt('Q193701', 'SpaceX', MachtArt.technik, 'Raumfahrtfirma aus den USA'),
  MachtOrt(
      'Q117617480', 'X Corp.', MachtArt.technik, 'Firma hinter dem Netzwerk X'),
  MachtOrt(
      'Q2047336', 'Palantir', MachtArt.technik, 'Software zur Datenauswertung'),
  MachtOrt(
      'Q182477', 'Nvidia', MachtArt.technik, 'Hersteller von Grafikprozessoren'),
  MachtOrt('Q21708200', 'OpenAI', MachtArt.technik, 'Entwickler von ChatGPT'),
  MachtOrt('Q860580', 'Tencent', MachtArt.technik, 'Internetfirma aus China'),
  MachtOrt('Q1359568', 'Alibaba', MachtArt.technik, 'Internethandel aus China'),
  MachtOrt(
      'Q81230', 'Siemens', MachtArt.technik, 'Technologiekonzern aus Deutschland'),
  MachtOrt(
      'Q206921', 'Pfizer', MachtArt.medizin, 'Arzneimittelhersteller aus den USA'),
  MachtOrt(
      'Q17081612', 'Moderna', MachtArt.medizin, 'Biotechnologiefirma aus den USA'),
  MachtOrt(
      'Q333718', 'Johnson & Johnson', MachtArt.medizin, 'Arzneimittel und Medizinprodukte'),
  MachtOrt('Q731938', 'AstraZeneca', MachtArt.medizin, 'Arzneimittelhersteller'),
  MachtOrt(
      'Q152051', 'Bayer', MachtArt.medizin, 'Chemie- und Arzneimittelkonzern'),
  MachtOrt(
      'Q207983', 'Monsanto', MachtArt.medizin, 'Früherer Saatguthersteller'),
  MachtOrt(
      'Q663596', 'Gilead Sciences', MachtArt.medizin, 'Arzneimittelhersteller aus den USA'),
  MachtOrt(
      'Q212322', 'GSK', MachtArt.medizin, 'Arzneimittelhersteller aus Großbritannien'),
  MachtOrt(
      'Q212646', 'Roche', MachtArt.medizin, 'Arzneimittelhersteller aus der Schweiz'),
  MachtOrt(
      'Q899140', 'Genentech', MachtArt.medizin, 'Biotechnologiefirma aus den USA'),
  MachtOrt('Q7414', 'Walt Disney', MachtArt.medien, 'Medienkonzern aus den USA'),
  MachtOrt(
      'Q1113804', 'Comcast', MachtArt.medien, 'Kabel- und Medienkonzern aus den USA'),
  MachtOrt(
      'Q724759', 'NBCUniversal', MachtArt.medien, 'Medienfirma aus den USA'),
  MachtOrt('Q35476', 'AT&T', MachtArt.medien, 'Telefonkonzern aus den USA'),
  MachtOrt(
      'Q107074885', 'Warner Bros. Discovery', MachtArt.medien, 'Medienfirma aus den USA'),
  MachtOrt('Q48340', 'CNN', MachtArt.medien, 'Nachrichtensender aus den USA'),
  MachtOrt(
      'Q135485147', 'Paramount Skydance', MachtArt.medien, 'Medienfirma aus den USA'),
  MachtOrt(
      'Q14289857', 'News Corp', MachtArt.medien, 'Zeitungsverlag aus den USA'),
  MachtOrt(
      'Q60238941', 'Fox Corporation', MachtArt.medien, 'Medienfirma aus den USA'),
  MachtOrt(
      'Q186068', 'Fox News', MachtArt.medien, 'Nachrichtensender aus den USA'),
  MachtOrt(
      'Q1141267', 'Thomson Reuters', MachtArt.medien, 'Medienkonzern aus Kanada'),
  MachtOrt('Q130879', 'Reuters', MachtArt.medien, 'Nachrichtenagentur'),
  MachtOrt('Q40469', 'Associated Press', MachtArt.medien, 'Nachrichtenagentur'),
  MachtOrt(
      'Q9531', 'BBC', MachtArt.medien, 'Öffentlicher Rundfunk in Großbritannien'),
  MachtOrt(
      'Q166400', 'Europäische Rundfunkunion', MachtArt.medien, 'Zusammenschluss von Rundfunkanstalten'),
  MachtOrt(
      'Q2529982', 'The New York Times Company', MachtArt.medien, 'Zeitungsverlag aus den USA'),
  MachtOrt(
      'Q1126244', 'Dow Jones & Company', MachtArt.medien, 'Verlag für Wirtschaftsnachrichten'),
  MachtOrt(
      'Q164746', 'The Wall Street Journal', MachtArt.medien, 'Wirtschaftszeitung aus den USA'),
  MachtOrt(
      'Q166032', 'The Washington Post', MachtArt.medien, 'Tageszeitung aus den USA'),
  MachtOrt(
      'Q156913', 'Bertelsmann', MachtArt.medien, 'Medienkonzern aus Deutschland'),
  MachtOrt('Q921159', 'RTL Group', MachtArt.medien, 'Fernseh- und Medienfirma'),
  MachtOrt(
      'Q163560', 'Axel Springer', MachtArt.medien, 'Medienkonzern aus Deutschland'),
  MachtOrt(
      'Q7240', 'Lockheed Martin', MachtArt.ruestung, 'Rüstungskonzern aus den USA'),
  MachtOrt(
      'Q89368734', 'RTX', MachtArt.ruestung, 'Rüstungs- und Luftfahrtkonzern, früher Raytheon'),
  MachtOrt(
      'Q161544', 'Rheinmetall', MachtArt.ruestung, 'Rüstungskonzern aus Deutschland'),
  MachtOrt('Q154950', 'Shell', MachtArt.energie, 'Öl- und Gaskonzern'),
  MachtOrt('Q156238', 'ExxonMobil', MachtArt.energie, 'Ölkonzern aus den USA'),
  MachtOrt('Q152057', 'BP', MachtArt.energie, 'Ölkonzern aus Großbritannien'),
  MachtOrt('Q319642', 'Chevron', MachtArt.energie, 'Ölkonzern aus den USA'),
  MachtOrt(
      'Q679322', 'Saudi Aramco', MachtArt.energie, 'Ölkonzern aus Saudi-Arabien'),
  MachtOrt(
      'Q7795', 'OPEC', MachtArt.energie, 'Zusammenschluss Öl fördernder Länder'),
  MachtOrt(
      'Q1065', 'Vereinte Nationen', MachtArt.staat, 'Weltweiter Zusammenschluss von Staaten'),
  MachtOrt(
      'Q7817', 'Weltgesundheitsorganisation', MachtArt.staat, 'Sonderorganisation der Vereinten Nationen'),
  MachtOrt(
      'Q458', 'Europäische Union', MachtArt.staat, 'Verbund europäischer Staaten'),
  MachtOrt(
      'Q8880', 'Europäische Kommission', MachtArt.staat, 'Ausführendes Organ der Europäischen Union'),
  MachtOrt(
      'Q7825', 'Welthandelsorganisation', MachtArt.staat, 'Regeln für den Welthandel'),
  MachtOrt('Q7184', 'NATO', MachtArt.staat, 'Militärbündnis'),
  MachtOrt('Q37230', 'CIA', MachtArt.staat, 'Auslandsgeheimdienst der USA'),
  MachtOrt(
      'Q48525', 'Regierung der USA', MachtArt.staat, 'Bundesregierung der Vereinigten Staaten'),
  MachtOrt(
      'Q184560', 'MI6', MachtArt.staat, 'Auslandsgeheimdienst Großbritanniens'),
  MachtOrt(
      'Q170418', 'Weltwirtschaftsforum', MachtArt.runden, 'Stiftung mit dem Jahrestreffen in Davos'),
  MachtOrt(
      'Q594712', 'Council on Foreign Relations', MachtArt.runden, 'Denkfabrik in den USA'),
  MachtOrt(
      'Q218868', 'Trilaterale Kommission', MachtArt.runden, 'Private Gesprächsrunde'),
  MachtOrt(
      'Q184937', 'Bilderberg-Konferenz', MachtArt.runden, 'Jährliches privates Treffen'),
  MachtOrt(
      'Q756504', 'Atlantik-Brücke', MachtArt.runden, 'Verein für deutsch-amerikanische Beziehungen'),
  MachtOrt(
      'Q104872529', 'Netzwerk für grüne Finanzen', MachtArt.runden, 'Zusammenschluss von Zentralbanken und Aufsehern'),
  MachtOrt(
      'Q655286', 'Gates Foundation', MachtArt.runden, 'Stiftung aus den USA'),
  MachtOrt(
      'Q862034', 'Rockefeller Foundation', MachtArt.runden, 'Stiftung aus den USA'),
  MachtOrt(
      'Q326276', 'Wellcome Trust', MachtArt.runden, 'Stiftung aus Großbritannien'),
  MachtOrt(
      'Q688592', 'Gavi', MachtArt.runden, 'Impfallianz mit Sitz in der Schweiz'),
  MachtOrt('Q317521', 'Elon Musk', MachtArt.menschen, 'Unternehmer'),
  MachtOrt('Q312556', 'Jeff Bezos', MachtArt.menschen, 'Gründer von Amazon'),
  MachtOrt(
      'Q36215', 'Mark Zuckerberg', MachtArt.menschen, 'Gründer von Facebook'),
  MachtOrt('Q5284', 'Bill Gates', MachtArt.menschen, 'Gründer von Microsoft'),
  MachtOrt('Q53944', 'Rupert Murdoch', MachtArt.menschen, 'Medienunternehmer'),
  MachtOrt(
      'Q11239', 'David Rockefeller', MachtArt.menschen, 'Bankier, gestorben 2017'),
  MachtOrt(
      'Q76793', 'Klaus Schwab', MachtArt.menschen, 'Gründer des Weltwirtschaftsforums'),
  MachtOrt(
      'Q160278', 'John D. Rockefeller', MachtArt.menschen, 'Unternehmer, gestorben 1937'),
];

const machtLinks = <MachtLink>[
  MachtLink('Q219635', 'Q192314', MachtBezug.anteil, 6.5, 2021),
  MachtLink('Q219635', 'Q193326', MachtBezug.anteil, 7.4, 2025),
  MachtLink('Q219635', 'Q334204', MachtBezug.anteil, 5.9, 2021),
  MachtLink('Q219635', 'Q20800404', MachtBezug.anteil, 6.3, 2019),
  MachtLink('Q219635', 'Q380', MachtBezug.anteil, 2.3, 2021),
  MachtLink('Q219635', 'Q3884', MachtBezug.anteil, 5.2, 2019),
  MachtLink('Q219635', 'Q2283', MachtBezug.anteil, 7.1, 2023),
  MachtLink('Q219635', 'Q2047336', MachtBezug.anteil, 3.5, 2025),
  MachtLink('Q219635', 'Q182477', MachtBezug.anteil, 7.4, 2026),
  MachtLink('Q219635', 'Q81230', MachtBezug.anteil, 5.6, 2017),
  MachtLink('Q219635', 'Q206921', MachtBezug.anteil, 7.7, 2019),
  MachtLink('Q219635', 'Q333718', MachtBezug.anteil, 7.2, 2020),
  MachtLink('Q219635', 'Q7414', MachtBezug.anteil, 6.8, 2025),
  MachtLink('Q219635', 'Q35476', MachtBezug.anteil, 7.5, 2024),
  MachtLink('Q219635', 'Q7240', MachtBezug.anteil, 7.8, 2025),
  MachtLink('Q219635', 'Q89368734', MachtBezug.anteil, 7.8, 2025),
  MachtLink('Q219635', 'Q161544', MachtBezug.anteil, 5.5, 2024),
  MachtLink('Q219635', 'Q154950', MachtBezug.anteil, 8.3, 2024),
  MachtLink('Q219635', 'Q156238', MachtBezug.anteil, 4.2, 2016),
  MachtLink('Q849363', 'Q219635', MachtBezug.anteil, 9.0, 2025),
  MachtLink('Q849363', 'Q192314', MachtBezug.anteil, 8.8, 2021),
  MachtLink('Q849363', 'Q193326', MachtBezug.anteil, 9.2, 2025),
  MachtLink('Q849363', 'Q334204', MachtBezug.anteil, 6.2, 2021),
  MachtLink('Q849363', 'Q20800404', MachtBezug.anteil, 3.0, 2021),
  MachtLink('Q849363', 'Q3884', MachtBezug.anteil, 6.2, 2019),
  MachtLink('Q849363', 'Q2283', MachtBezug.anteil, 8.6, 2023),
  MachtLink('Q849363', 'Q312', MachtBezug.anteil, 7.9, 2023),
  MachtLink('Q849363', 'Q2047336', MachtBezug.anteil, 4.9, 2025),
  MachtLink('Q849363', 'Q182477', MachtBezug.anteil, 7.3, 2026),
  MachtLink('Q849363', 'Q206921', MachtBezug.anteil, 8.1, 2019),
  MachtLink('Q849363', 'Q333718', MachtBezug.anteil, 8.7, 2020),
  MachtLink('Q849363', 'Q7414', MachtBezug.anteil, 8.4, 2025),
  MachtLink('Q849363', 'Q35476', MachtBezug.anteil, 8.7, 2024),
  MachtLink('Q849363', 'Q7240', MachtBezug.anteil, 9.4, 2025),
  MachtLink('Q849363', 'Q89368734', MachtBezug.anteil, 9.3, 2025),
  MachtLink('Q849363', 'Q154950', MachtBezug.anteil, 4.8, 2024),
  MachtLink('Q849363', 'Q156238', MachtBezug.anteil, 8.4, 2019),
  MachtLink('Q2037125', 'Q193326', MachtBezug.anteil, 6.3, 2025),
  MachtLink('Q2037125', 'Q334204', MachtBezug.anteil, 6.5, 2021),
  MachtLink('Q2037125', 'Q2283', MachtBezug.anteil, 4.0, 2015),
  MachtLink('Q2037125', 'Q182477', MachtBezug.anteil, 4.0, 2024),
  MachtLink('Q2037125', 'Q206921', MachtBezug.anteil, 5.3, 2019),
  MachtLink('Q2037125', 'Q333718', MachtBezug.anteil, 5.5, 2020),
  MachtLink('Q2037125', 'Q7240', MachtBezug.anteil, 15.8, 2025),
  MachtLink('Q2037125', 'Q89368734', MachtBezug.anteil, 6.8, 2025),
  MachtLink('Q2037125', 'Q156238', MachtBezug.anteil, 4.5, 2016),
  MachtLink('Q192314', 'Q860580', MachtBezug.anteil, 7.2, 2017),
  MachtLink('Q192314', 'Q89368734', MachtBezug.anteil, 2.4, 2025),
  MachtLink('Q193326', 'Q161544', MachtBezug.anteil, 4.7, 2024),
  MachtLink('Q334204', 'Q89368734', MachtBezug.anteil, 2.2, 2025),
  MachtLink('Q66048', 'Q756504', MachtBezug.mitglied),
  MachtLink('Q8901', 'Q104872529', MachtBezug.mitglied),
  MachtLink('Q309195', 'Q104872529', MachtBezug.mitglied),
  MachtLink('Q7804', 'Q104872529', MachtBezug.mitglied),
  MachtLink('Q320863', 'Q7164', MachtBezug.tochter),
  MachtLink('Q20800404', 'Q95', MachtBezug.tochter),
  MachtLink('Q95', 'Q15733006', MachtBezug.tochter),
  MachtLink('Q95', 'Q866', MachtBezug.tochter),
  MachtLink('Q380', 'Q209330', MachtBezug.tochter),
  MachtLink('Q2283', 'Q213660', MachtBezug.tochter),
  MachtLink('Q2283', 'Q364', MachtBezug.tochter),
  MachtLink('Q312', 'Q756504', MachtBezug.mitglied),
  MachtLink('Q193701', 'Q117617480', MachtBezug.tochter),
  MachtLink('Q81230', 'Q756504', MachtBezug.mitglied),
  MachtLink('Q152051', 'Q207983', MachtBezug.tochter),
  MachtLink('Q152051', 'Q756504', MachtBezug.mitglied),
  MachtLink('Q212646', 'Q899140', MachtBezug.tochter),
  MachtLink('Q1113804', 'Q724759', MachtBezug.tochter),
  MachtLink('Q107074885', 'Q48340', MachtBezug.tochter),
  MachtLink('Q14289857', 'Q1126244', MachtBezug.tochter),
  MachtLink('Q60238941', 'Q186068', MachtBezug.tochter),
  MachtLink('Q1141267', 'Q130879', MachtBezug.tochter),
  MachtLink('Q9531', 'Q166400', MachtBezug.mitglied),
  MachtLink('Q1126244', 'Q164746', MachtBezug.tochter),
  MachtLink('Q156913', 'Q921159', MachtBezug.tochter),
  MachtLink('Q156913', 'Q756504', MachtBezug.mitglied),
  MachtLink('Q163560', 'Q756504', MachtBezug.mitglied),
  MachtLink('Q161544', 'Q756504', MachtBezug.mitglied),
  MachtLink('Q1065', 'Q7804', MachtBezug.tochter),
  MachtLink('Q1065', 'Q7817', MachtBezug.tochter),
  MachtLink('Q458', 'Q8880', MachtBezug.tochter),
  MachtLink('Q458', 'Q7825', MachtBezug.mitglied),
  MachtLink('Q48525', 'Q37230', MachtBezug.tochter),
  MachtLink('Q655286', 'Q756504', MachtBezug.mitglied),
  MachtLink('Q317521', 'Q478214', MachtBezug.besitz),
  MachtLink('Q317521', 'Q193701', MachtBezug.gruenderBesitz),
  MachtLink('Q317521', 'Q117617480', MachtBezug.gruender),
  MachtLink('Q317521', 'Q21708200', MachtBezug.gruender),
  MachtLink('Q312556', 'Q3884', MachtBezug.gruenderBesitz),
  MachtLink('Q312556', 'Q166032', MachtBezug.besitz),
  MachtLink('Q36215', 'Q380', MachtBezug.gruenderBesitz),
  MachtLink('Q5284', 'Q2283', MachtBezug.gruender),
  MachtLink('Q5284', 'Q655286', MachtBezug.gruender),
  MachtLink('Q53944', 'Q14289857', MachtBezug.gruender),
  MachtLink('Q11239', 'Q218868', MachtBezug.gruender),
  MachtLink('Q76793', 'Q170418', MachtBezug.gruender),
  MachtLink('Q160278', 'Q862034', MachtBezug.gruender),
];
