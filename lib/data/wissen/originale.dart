// Original works for the articles and dossiers: scans read page by page in the
// app. Every manifest was opened, its pages counted and the start page read.
// Where there is none, the page "Eine Ebene tiefer" shows the named sources.

import '../../services/original_werk.dart';

List<OriginalWerk> originaleFuer(String id) => originale[id] ?? const [];

/// By article id or dossier id.
const originale = <String, List<OriginalWerk>>{
  'mat_001': [
    OriginalWerk(
        titel: 'MKULTRA: die Anhörung im US-Senat, 1977',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/cia-readingroom-document-00163357',
        manifest:
            'https://iiif.archive.org/iiif/3/cia-readingroom-document-00163357/manifest.json',
        start: 0,
        satz:
            'Das Protokoll der Anhörung vom 3. August 1977, aus dem Lesesaal der CIA.'),
  ],
  'mat_002': [
    OriginalWerk(
        titel: 'Operation Northwoods: das Papier der Stabschefs, 1962',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/OperationNorthwoods',
        manifest:
            'https://iiif.archive.org/iiif/3/OperationNorthwoods/manifest.json',
        start: 10,
        satz:
            'Auf dieser Seite stehen die vorgeschlagenen Vorwände für einen Einmarsch in Kuba.'),
  ],
  'mat_003': [
    OriginalWerk(
        titel: 'COINTELPRO: Akten des FBI',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/FBI-COINTELPRO-BLACK',
        manifest:
            'https://iiif.archive.org/iiif/3/FBI-COINTELPRO-BLACK/manifest.json',
        start: 2,
        satz:
            'Das Schreiben vom August 1967, mit dem das FBI sein Programm gegen schwarze Gruppen begann.'),
  ],
  'mat_004': [
    OriginalWerk(
        titel: 'Antwort der Bundesregierung zu Gladio, 2013',
        herkunft: 'archive.org, Deutscher Bundestag',
        url: 'https://archive.org/details/ger-bt-drucksache-17-13615',
        manifest:
            'https://iiif.archive.org/iiif/3/ger-bt-drucksache-17-13615/manifest.json',
        start: 0,
        satz:
            'Bundestagsdrucksache 17/13615: Was die Regierung auf Fragen nach dem BND und nach Bombenanschlägen antwortete.'),
  ],
  'mat_006': [
    OriginalWerk(
        titel: 'Bericht des Kongresses zur Iran-Contra-Affäre, 1987',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/reportofcongress87unit',
        manifest:
            'https://iiif.archive.org/iiif/3/reportofcongress87unit/manifest.json',
        start: 26,
        satz:
            'Über 700 Seiten, herausgegeben von den Untersuchungsausschüssen beider Kammern.'),
  ],
  'mat_007': [
    OriginalWerk(
        titel: 'Teslas Erfindungen und Schriften, 1894',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/inventionsresear00martiala',
        manifest:
            'https://iiif.archive.org/iiif/3/inventionsresear00martiala/manifest.json',
        start: 20,
        satz:
            'Ein früher Sammelband mit Teslas Vorträgen und vielen Zeichnungen seiner Motoren.'),
  ],
  'mat_008': [
    OriginalWerk(
        titel: 'Die Akte „Majestic 12“ des FBI',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/fbi-majestic-12',
        manifest:
            'https://iiif.archive.org/iiif/3/fbi-majestic-12/manifest.json',
        start: 7,
        satz:
            'Ein Fernschreiben an das Büro in Dallas. Das FBI hatte die angebliche Geheimakte erhalten und prüfte sie.'),
  ],
  'mat_009': [
    OriginalWerk(
        titel: 'Das Kybalion, Ausgabe von 1908',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/kybalionstudyofh00init',
        manifest:
            'https://iiif.archive.org/iiif/3/kybalionstudyofh00init/manifest.json',
        start: 28,
        satz: 'Als Verfasser nennt das Buch nur „Drei Eingeweihte“.'),
  ],
  'mat_010': [
    OriginalWerk(
        titel: 'Kabbala Denudata, 1677',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/bub_gb_oDUgg6Xh8LgC',
        manifest:
            'https://iiif.archive.org/iiif/3/bub_gb_oDUgg6Xh8LgC/manifest.json',
        start: 5,
        satz:
            'Christian Knorr von Rosenroth übertrug kabbalistische Schriften ins Lateinische.'),
    OriginalWerk(
        titel: 'Athanasius Kircher: Oedipus Aegyptiacus, 1652',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/A027084',
        manifest: 'https://iiif.archive.org/iiif/3/A027084/manifest.json',
        start: 100,
        satz:
            'Ein Jesuit versucht, die Weisheit der alten Völker zu entschlüsseln.'),
  ],
  'mat_011': [
    OriginalWerk(
        titel: 'Die Antwort der Regierung zur Spiegel-Affäre, Dezember 1962',
        herkunft: 'archive.org, Deutscher Bundestag',
        url: 'https://archive.org/details/ger-bt-drucksache-04-809',
        manifest:
            'https://iiif.archive.org/iiif/3/ger-bt-drucksache-04-809/manifest.json',
        start: 0,
        satz:
            'Der Innenminister antwortet am 5. Dezember 1962 auf Fragen der SPD zum Vorgehen gegen die Redakteure.'),
  ],
  'mat_013': [
    OriginalWerk(
        titel: 'Entwurf des Stasi-Unterlagen-Gesetzes',
        herkunft: 'archive.org, Deutscher Bundestag',
        url: 'https://archive.org/details/ger-bt-drucksache-12-723',
        manifest:
            'https://iiif.archive.org/iiif/3/ger-bt-drucksache-12-723/manifest.json',
        start: 0,
        satz:
            'Bundestagsdrucksache 12/723: So sollte geregelt werden, wer die Akten lesen darf.'),
  ],
  'mat_016': [
    OriginalWerk(
        titel: 'Der Warren-Bericht, 1964',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/warrenreportrepo00unit',
        manifest:
            'https://iiif.archive.org/iiif/3/warrenreportrepo00unit/manifest.json',
        start: 16,
        satz: 'Der amtliche Bericht über den Mord an John F. Kennedy.'),
  ],
  'mat_017': [
    OriginalWerk(
        titel: 'Amtlicher Bericht zu Gebäude 7',
        herkunft: 'archive.org, amtliches Dokument',
        url:
            'https://archive.org/details/NIST_WTC_Investigation_Reports-861610',
        manifest:
            'https://iiif.archive.org/iiif/3/NIST_WTC_Investigation_Reports-861610/manifest.json',
        start: 37,
        satz:
            'Die Untersuchung der US-Behörde NIST zum Einsturz von World Trade Center 7.'),
  ],
  'mat_018': [
    OriginalWerk(
        titel: 'Die Waldspiele des Bohemian Club, 1918',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/groveplaysofbohe02boherich',
        manifest:
            'https://iiif.archive.org/iiif/3/groveplaysofbohe02boherich/manifest.json',
        start: 28,
        satz:
            'Der Club hat die Texte seiner Aufführungen im Wald selbst drucken lassen.'),
  ],
  'mat_019': [
    OriginalWerk(
        titel: 'Akten zur Operation Paperclip',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/operation-paperclip',
        manifest:
            'https://iiif.archive.org/iiif/3/operation-paperclip/manifest.json',
        start: 1,
        satz:
            'Papiere des US-Heeres über die angeworbenen deutschen Fachleute.'),
  ],
  'mat_021': [
    OriginalWerk(
        titel: 'Umweltbericht zu HAARP, 1993',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/DTIC_ADA267521',
        manifest:
            'https://iiif.archive.org/iiif/3/DTIC_ADA267521/manifest.json',
        start: 13,
        satz:
            'Vor dem Bau musste die US-Luftwaffe erklären, was die Antennen tun sollen.'),
  ],
  'mat_022': [
    OriginalWerk(
        titel: 'Die CIA über U-2 und OXCART',
        herkunft: 'archive.org, amtliches Dokument',
        url:
            'https://archive.org/details/CentralIntelligenceAgencyAndOverheadReconnaissanceU2AndOXCARTPrograms19541974',
        manifest:
            'https://iiif.archive.org/iiif/3/CentralIntelligenceAgencyAndOverheadReconnaissanceU2AndOXCARTPrograms19541974/manifest.json',
        start: 84,
        satz:
            'Die hauseigene Geschichte der Spionageflugzeuge und ihres Testgeländes.'),
  ],
  'mat_023': [
    OriginalWerk(
        titel: 'Bericht des Kongresses zu Pearl Harbor, 1946',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/investigationofp00unit',
        manifest:
            'https://iiif.archive.org/iiif/3/investigationofp00unit/manifest.json',
        start: 276,
        satz:
            'Der gemeinsame Ausschuss prüfte, wer was vor dem Angriff wusste.'),
  ],
  'mat_024': [
    OriginalWerk(
        titel: 'Anhörung zum Fluorid im Trinkwasser, 1954',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/fluoridationofwa00unit',
        manifest:
            'https://iiif.archive.org/iiif/3/fluoridationofwa00unit/manifest.json',
        start: 13,
        satz: 'Ein Ausschuss des US-Kongresses hört zum Für und Wider an.'),
  ],
  'mat_025': [
    OriginalWerk(
        titel: 'Kondensstreifen, ein Bericht von 1942',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/NASA_NTRS_Archive_19930093080',
        manifest:
            'https://iiif.archive.org/iiif/3/NASA_NTRS_Archive_19930093080/manifest.json',
        start: 1,
        satz:
            'Schon im Zweiten Weltkrieg untersuchten Forscher, wo Kondensstreifen entstehen.'),
    OriginalWerk(
        titel: 'Die Bundesregierung über Geoengineering',
        herkunft: 'archive.org, Deutscher Bundestag',
        url: 'https://archive.org/details/ger-bt-drucksache-17-10311',
        manifest:
            'https://iiif.archive.org/iiif/3/ger-bt-drucksache-17-10311/manifest.json',
        start: 0,
        satz:
            'Bundestagsdrucksache 17/10311: Antworten auf Fragen nach Eingriffen ins Klima.'),
  ],
  'mat_026': [
    OriginalWerk(
        titel: 'Bericht des ersten Bilderberg-Treffens, 1954',
        herkunft: 'archive.org, Konferenzbericht von 1954',
        url:
            'https://archive.org/details/bilderberg-meetings-conference-report-1954',
        manifest:
            'https://iiif.archive.org/iiif/3/bilderberg-meetings-conference-report-1954/manifest.json',
        start: 0,
        satz: '„Streng vertraulich“ steht auf dem Titelblatt vom Mai 1954.'),
    OriginalWerk(
        titel: 'Die Bundesregierung über das Treffen in Dresden, 2016',
        herkunft: 'archive.org, Deutscher Bundestag',
        url: 'https://archive.org/details/ger-bt-drucksache-18-8383',
        manifest:
            'https://iiif.archive.org/iiif/3/ger-bt-drucksache-18-8383/manifest.json',
        start: 0,
        satz: 'Bundestagsdrucksache 18/8383 zur Bilderberg-Konferenz 2016.'),
  ],
  'mat_027': [
    OriginalWerk(
        titel: 'Die Akte des FBI über den Council',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/CouncilOnForeignRelations',
        manifest:
            'https://iiif.archive.org/iiif/3/CouncilOnForeignRelations/manifest.json',
        start: 1,
        satz:
            'Was das FBI über den Council on Foreign Relations abgelegt hat.'),
  ],
  'mat_028': [
    OriginalWerk(
        titel: '„Four Years at Yale“, 1871',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/fouryearsatyale00baggrich',
        manifest:
            'https://iiif.archive.org/iiif/3/fouryearsatyale00baggrich/manifest.json',
        start: 161,
        satz:
            'Lyman Bagg beschreibt das Leben an der Universität, auch ihre geheimen Gesellschaften.'),
  ],
  'mat_030': [
    OriginalWerk(
        titel: 'Der Bericht der NSA zur USS Liberty, 1981',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/attack_sigint-nsa',
        manifest:
            'https://iiif.archive.org/iiif/3/attack_sigint-nsa/manifest.json',
        start: 2,
        satz:
            'Die eigene Darstellung des Geheimdienstes, einst „streng geheim“.'),
  ],
  'mat_031': [
    OriginalWerk(
        titel: 'Abschlussbericht zum Anschlag in Oklahoma City',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/BombingAfterActionReport',
        manifest:
            'https://iiif.archive.org/iiif/3/BombingAfterActionReport/manifest.json',
        start: 3,
        satz:
            'Der Katastrophenschutz des Bundesstaates beschreibt, was am 19. April 1995 geschah.'),
  ],
  'mat_032': [
    OriginalWerk(
        titel: 'Anhörung zu SV40 im US-Kongress, 2003',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/gov.gpo.fdsys.CHRG-108hhrg92772',
        manifest:
            'https://iiif.archive.org/iiif/3/gov.gpo.fdsys.CHRG-108hhrg92772/manifest.json',
        start: 0,
        satz:
            'Es geht um das Affenvirus im Polio-Impfstoff und um die Regeln von heute.'),
  ],
  'mat_033': [
    OriginalWerk(
        titel: 'Der Flexner-Bericht, 1910',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/bwb_Y0-DVL-336',
        manifest:
            'https://iiif.archive.org/iiif/3/bwb_Y0-DVL-336/manifest.json',
        start: 14,
        satz:
            'Abraham Flexners Untersuchung der Ärzteschulen in den USA und Kanada.'),
  ],
  'mat_034': [
    OriginalWerk(
        titel: 'Das Rife-Mikroskop im Jahresbericht der Smithsonian, 1944',
        herkunft: 'archive.org, amtliches Dokument',
        url:
            'https://archive.org/details/annual-report-board-of-regents-smithsonian_1944',
        manifest:
            'https://iiif.archive.org/iiif/3/annual-report-board-of-regents-smithsonian_1944/manifest.json',
        start: 224,
        satz:
            'Der Aufsatz stellt neue Mikroskope vor, darunter das von Royal Rife.'),
  ],
  'mat_035': [
    OriginalWerk(
        titel: 'Stanley Meyers Patent von 1990, die Zeichnungen',
        herkunft: 'Google Patents, US-Patentamt',
        url: 'https://patents.google.com/patent/US4936961A/en',
        satz:
            'Die drei Blätter aus der Patentschrift 4,936,961: die Zelle, die Schaltung und seine Erklärung.',
        seiten: [
          OriginalSeite(
              'https://patentimages.storage.googleapis.com/0e/b1/20/25cb068af5ea26/US4936961-drawings-page-2.png'),
          OriginalSeite(
              'https://patentimages.storage.googleapis.com/7e/73/28/f1263c3748ae72/US4936961-drawings-page-3.png'),
          OriginalSeite(
              'https://patentimages.storage.googleapis.com/37/83/2c/b6cf8146ffd68a/US4936961-drawings-page-4.png')
        ]),
  ],
  'mat_037': [
    OriginalWerk(
        titel: 'Das Gesetz über die Federal Reserve, 1913',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/federalreserveac00idenrich',
        manifest:
            'https://iiif.archive.org/iiif/3/federalreserveac00idenrich/manifest.json',
        start: 8,
        satz:
            'Geschichte und Inhalt des Gesetzes, gedruckt kurz nach dem Beschluss.'),
  ],
  'mat_038': [
    OriginalWerk(
        titel: 'Der Prozess von Chabarowsk, Druck von 1950',
        herkunft: 'archive.org, gemeinfrei',
        url:
            'https://archive.org/details/MaterialsOnTheTrialOfFormerServicemen',
        manifest:
            'https://iiif.archive.org/iiif/3/MaterialsOnTheTrialOfFormerServicemen/manifest.json',
        start: 10,
        satz:
            'Unterlagen aus dem Verfahren gegen Angehörige des japanischen Heeres. Herausgeber war ein Verlag der Sowjetunion.'),
  ],
  'mat_039': [
    OriginalWerk(
        titel: 'Der britische Untersuchungsbericht zur Titanic, 1912',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/losssteamshipti00titgoog',
        manifest:
            'https://iiif.archive.org/iiif/3/losssteamshipti00titgoog/manifest.json',
        start: 42,
        satz:
            'Das Gericht prüfte auch, wie schnell das Schiff fuhr und wer darauf Einfluss hatte.'),
  ],
  'mat_041': [
    OriginalWerk(
        titel: 'Anhörung zu Drogenversuchen der CIA, 1977',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/human-drug-testing-by-the-cia-1977',
        manifest:
            'https://iiif.archive.org/iiif/3/human-drug-testing-by-the-cia-1977/manifest.json',
        start: 106,
        satz:
            'Im September 1977 befragt Senator Kennedy frühere Mitarbeiter der CIA.'),
  ],
  'mat_043': [
    OriginalWerk(
        titel: 'Georgius Agricola über Bitumen, 1558',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/georgiiagricola00agri',
        manifest:
            'https://iiif.archive.org/iiif/3/georgiiagricola00agri/manifest.json',
        start: 233,
        satz:
            'Auf Latein schreibt er hier über flüssiges und festes Bitumen aus der Erde.'),
  ],
  'mat_045': [
    OriginalWerk(
        titel: 'Die Bundesregierung über PRISM',
        herkunft: 'archive.org, Deutscher Bundestag',
        url: 'https://archive.org/details/ger-bt-drucksache-17-14602',
        manifest:
            'https://iiif.archive.org/iiif/3/ger-bt-drucksache-17-14602/manifest.json',
        start: 0,
        satz:
            'Bundestagsdrucksache 17/14602 zur Ausforschung der Telekommunikation.'),
  ],
  'mat_046': [
    OriginalWerk(
        titel: 'Du Halde: China und die „chinesische Tartarei“, 1736',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/descriptiongog04duha',
        manifest:
            'https://iiif.archive.org/iiif/3/descriptiongog04duha/manifest.json',
        start: 12,
        satz:
            'Band 4 führt durch die Länder, die Europa damals Tartarei nannte.'),
    OriginalWerk(
        titel: 'Ein Buch über Tartaria, London 1580',
        herkunft: 'archive.org, gemeinfrei',
        url:
            'https://archive.org/details/bim_early-english-books-1475-1640_a-discouerie-of-the-coun_frampton-john_1580',
        manifest:
            'https://iiif.archive.org/iiif/3/bim_early-english-books-1475-1640_a-discouerie-of-the-coun_frampton-john_1580/manifest.json',
        start: 2,
        satz:
            'Titelseite eines frühen englischen Buches über Tartaria, Skythien und Cathay.'),
  ],
  'mat_047': [
    OriginalWerk(
        titel: 'Justus Lipsius über Bibliotheken, 1607',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/gri_ivstilipside00alip',
        manifest:
            'https://iiif.archive.org/iiif/3/gri_ivstilipside00alip/manifest.json',
        start: 13,
        satz:
            'Er trug zusammen, was alte Autoren über die Bibliotheken Ägyptens schrieben.'),
  ],
  'mat_048': [
    OriginalWerk(
        titel: 'Das Buch des Fürsten Shang, Ausgabe von 1928',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/in.ernet.dli.2015.283023',
        manifest:
            'https://iiif.archive.org/iiif/3/in.ernet.dli.2015.283023/manifest.json',
        start: 29,
        satz: 'Eine alte chinesische Schrift über Gesetz, Lohn und Strafe.'),
  ],
  'mat_050': [
    OriginalWerk(
        titel: 'Francis Bacon über die Götzen des Denkens',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/physicalmetaphys00bacorich',
        manifest:
            'https://iiif.archive.org/iiif/3/physicalmetaphys00bacorich/manifest.json',
        start: 400,
        satz:
            'Bacon beschrieb vor 400 Jahren, welche Fehler unser Denken beim Prüfen macht.'),
  ],
  'ene_001': [
    OriginalWerk(
        titel: 'Reden des Buddha, Ausgabe von 1910',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/dialoguesofbuddh02davi',
        manifest:
            'https://iiif.archive.org/iiif/3/dialoguesofbuddh02davi/manifest.json',
        start: 338,
        satz:
            'Hier beginnt die Rede über die Grundlagen der Achtsamkeit in englischer Übersetzung.'),
  ],
  'ene_002': [
    OriginalWerk(
        titel: '„The Serpent Power“, 1924',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/in.ernet.dli.2015.283748',
        manifest:
            'https://iiif.archive.org/iiif/3/in.ernet.dli.2015.283748/manifest.json',
        start: 1,
        satz:
            'Arthur Avalon übersetzte Sanskrittexte über Kundalini und die Chakren.'),
  ],
  'ene_003': [
    OriginalWerk(
        titel: '„Phantasms of the Living“, 1886',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/phantasmsoflivin01gurn',
        manifest:
            'https://iiif.archive.org/iiif/3/phantasmsoflivin01gurn/manifest.json',
        start: 6,
        satz:
            'Die Gesellschaft für psychische Forschung sammelte Berichte von Erscheinungen.'),
  ],
  'ene_004': [
    OriginalWerk(
        titel: 'Die Träume und wie man sie lenkt, 1867',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/lesrvesetlesmoye00herv',
        manifest:
            'https://iiif.archive.org/iiif/3/lesrvesetlesmoye00herv/manifest.json',
        start: 10,
        satz:
            'Der Marquis Hervey de Saint-Denys beschreibt seine eigenen Beobachtungen im Schlaf.'),
  ],
  'ene_006': [
    OriginalWerk(
        titel: 'Die Religion der Samurai, 1913',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/religionofsamura00nuka',
        manifest:
            'https://iiif.archive.org/iiif/3/religionofsamura00nuka/manifest.json',
        start: 213,
        satz:
            'Kaiten Nukariya erklärt den Zen auf Englisch. Diese Stelle handelt vom ruhigen Geist.'),
  ],
  'ene_007': [
    OriginalWerk(
        titel: 'Das Metta-Sutta, Ausgabe von 1881',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/mlbd.dhammapadasuttni0000fmax',
        manifest:
            'https://iiif.archive.org/iiif/3/mlbd.dhammapadasuttni0000fmax/manifest.json',
        start: 209,
        satz:
            'Auf dieser Seite beginnt die Rede über das Wohlwollen gegen alle Wesen.'),
  ],
  'ene_009': [
    OriginalWerk(
        titel: '„The Serpent Power“, 1924',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/in.ernet.dli.2015.283748',
        manifest:
            'https://iiif.archive.org/iiif/3/in.ernet.dli.2015.283748/manifest.json',
        start: 1,
        satz:
            'Arthur Avalon übersetzte Sanskrittexte über die Chakren ins Englische.'),
  ],
  'ene_010': [
    OriginalWerk(
        titel: 'Hatha Yoga Pradipika',
        herkunft: 'archive.org, gemeinfrei',
        url:
            'https://archive.org/details/HathaYogaPradipika-SanskritTextWithEnglishTranslatlionAndNotes',
        manifest:
            'https://iiif.archive.org/iiif/3/HathaYogaPradipika-SanskritTextWithEnglishTranslatlionAndNotes/manifest.json',
        start: 65,
        satz:
            'Hier steht Trataka: fest auf einen kleinen Punkt schauen, bis die Augen tränen.'),
  ],
  'ene_012': [
    OriginalWerk(
        titel: '„The Garland of Letters“, 1922',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/in.ernet.dli.2015.274061',
        manifest:
            'https://iiif.archive.org/iiif/3/in.ernet.dli.2015.274061/manifest.json',
        start: 25,
        satz: 'John Woodroffe über die Lehre vom Klang und von den Mantras.'),
  ],
  'ene_015': [
    OriginalWerk(
        titel: 'Kraft durch Ruhe, 1892',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/powerthroughrepo00calliala',
        manifest:
            'https://iiif.archive.org/iiif/3/powerthroughrepo00calliala/manifest.json',
        start: 99,
        satz:
            'Annie Payson Call schrieb über Entspannung, lange bevor es Yoga Nidra auf Kassette gab.'),
  ],
  'ene_016': [
    OriginalWerk(
        titel: 'Astrolabium planum, 1494',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/astrolabiumplanu00ange',
        manifest:
            'https://iiif.archive.org/iiif/3/astrolabiumplanu00ange/manifest.json',
        start: 120,
        satz:
            'Ein gedrucktes Werk der Sterndeutung aus der Zeit von Kolumbus.'),
    OriginalWerk(
        titel: 'Ptolemäus: Tetrabiblos',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/ptolemystetrabib00ptol',
        manifest:
            'https://iiif.archive.org/iiif/3/ptolemystetrabib00ptol/manifest.json',
        start: 51,
        satz:
            'Das Lehrbuch der Sterndeutung aus dem 2. Jahrhundert in englischer Übersetzung.'),
  ],
  'ene_018': [
    OriginalWerk(
        titel: 'Galileo Galilei: Sternenbote, 1610',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/Sidereusnuncius00Gali',
        manifest:
            'https://iiif.archive.org/iiif/3/Sidereusnuncius00Gali/manifest.json',
        start: 18,
        satz: 'Galilei beschreibt, was er im Fernrohr auf dem Mond sah.'),
    OriginalWerk(
        titel: 'Johannes Hevelius: Selenographia, 1647',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/johannisheveliis00heve',
        manifest:
            'https://iiif.archive.org/iiif/3/johannisheveliis00heve/manifest.json',
        start: 10,
        satz: 'Ein Werk nur über den Mond, mit genauen Kupferstichen.'),
  ],
  'ene_019': [
    OriginalWerk(
        titel: 'Johannes Kepler: Astronomia nova, 1609',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/Astronomianovaa00Kepl',
        manifest:
            'https://iiif.archive.org/iiif/3/Astronomianovaa00Kepl/manifest.json',
        start: 4,
        satz:
            'Keplers Arbeit über die Bahn des Mars. Auch Merkurs scheinbarer Rückweg lässt sich so erklären.'),
  ],
  'ene_020': [
    OriginalWerk(
        titel: 'Christiaan Huygens: Das System des Saturn, 1659',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/CristianiHugeni00HuygA',
        manifest:
            'https://iiif.archive.org/iiif/3/CristianiHugeni00HuygA/manifest.json',
        start: 66,
        satz: 'Huygens erklärt, dass ein Ring den Planeten umgibt.'),
  ],
  'ene_021': [
    OriginalWerk(
        titel: 'Ptolemäus über die Ehe in den Sternen',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/ptolemystetrabib00ptol',
        manifest:
            'https://iiif.archive.org/iiif/3/ptolemystetrabib00ptol/manifest.json',
        start: 151,
        satz:
            'Kapitel 5 im vierten Buch der Tetrabiblos: So blickte die alte Sterndeutung auf Paare.'),
  ],
  'ene_022': [
    OriginalWerk(
        titel: 'Brihat Jataka, Ausgabe von 1905',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/brihatjataka00varaiala',
        manifest:
            'https://iiif.archive.org/iiif/3/brihatjataka00varaiala/manifest.json',
        start: 4,
        satz:
            'Varahamihiras Lehrbuch der indischen Sterndeutung auf Englisch.'),
  ],
  'ene_024': [
    OriginalWerk(
        titel: 'Das Alphabet des Ben Sira, Druck von 1858',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/bub_gb_I11xk4C-s6kC',
        manifest:
            'https://iiif.archive.org/iiif/3/bub_gb_I11xk4C-s6kC/manifest.json',
        start: 3,
        satz:
            'In dieser hebräischen Schrift wird von Lilith als erster Frau Adams erzählt.'),
  ],
  'ene_025': [
    OriginalWerk(
        titel: 'Ptolemäus: Tetrabiblos',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/ptolemystetrabib00ptol',
        manifest:
            'https://iiif.archive.org/iiif/3/ptolemystetrabib00ptol/manifest.json',
        start: 51,
        satz:
            'Ein Lehrbuch aus dem 2. Jahrhundert, auf das sich die westliche Sterndeutung stützt.'),
  ],
  'ene_026': [
    OriginalWerk(
        titel: 'Surya Siddhanta, übersetzt 1858',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/jstor-592174',
        manifest: 'https://iiif.archive.org/iiif/3/jstor-592174/manifest.json',
        start: 46,
        satz:
            'Das alte indische Werk der Himmelskunde. Hier geht es um Finsternisse und ihre Berechnung.'),
  ],
  'ene_027': [
    OriginalWerk(
        titel: 'Edmond Halleys Karte der Sonnenfinsternis, 1715',
        herkunft: 'archive.org, gemeinfrei',
        url:
            'https://archive.org/details/bim_eighteenth-century_a-description-of-the-pas_halley-edmund_1715',
        manifest:
            'https://iiif.archive.org/iiif/3/bim_eighteenth-century_a-description-of-the-pas_halley-edmund_1715/manifest.json',
        start: 0,
        satz:
            'Ein einziges großes Blatt: der Weg des Mondschattens über England.'),
  ],
  'ene_028': [
    OriginalWerk(
        titel: 'Alan Leo: The Progressed Horoscope, 1906',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/bub_gb_OY7ZLx4jQmcC',
        manifest:
            'https://iiif.archive.org/iiif/3/bub_gb_OY7ZLx4jQmcC/manifest.json',
        start: 38,
        satz: 'Ein frühes Lehrbuch über Progressionen.'),
  ],
  'ene_029': [
    OriginalWerk(
        titel: 'Raphaels Ephemeriden, 1883',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/raphaelsastrono00raphgoog',
        manifest:
            'https://iiif.archive.org/iiif/3/raphaelsastrono00raphgoog/manifest.json',
        start: 8,
        satz:
            'Tafeln mit den Orten der Planeten. Damit rechnete man Transite von Hand.'),
  ],
  'ene_030': [
    OriginalWerk(
        titel: 'Giuseppe Piazzi: Die Entdeckung der Ceres, 1802',
        herkunft: 'archive.org, gemeinfrei',
        url:
            'https://archive.org/details/DellaScopertaDelNuovoPianetaCerereFerdinandea',
        manifest:
            'https://iiif.archive.org/iiif/3/DellaScopertaDelNuovoPianetaCerereFerdinandea/manifest.json',
        start: 1,
        satz: 'Der Entdecker berichtet selbst.'),
  ],
  'ene_031': [
    OriginalWerk(
        titel: 'Swami Vivekananda: Raja Yoga',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/raajayogabeingle00viveuoft',
        manifest:
            'https://iiif.archive.org/iiif/3/raajayogabeingle00viveuoft/manifest.json',
        start: 50,
        satz:
            'Hier beginnt das Kapitel über Prana. Atemübungen sind für ihn nur ein Weg dahin.'),
  ],
  'ene_032': [
    OriginalWerk(
        titel: 'John Dudgeon: Kung-fu, 1895',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/beveragesofchine00dudgrich',
        manifest:
            'https://iiif.archive.org/iiif/3/beveragesofchine00dudgrich/manifest.json',
        start: 70,
        satz:
            'Der Arzt beschrieb die alten chinesischen Übungen für den Körper.'),
  ],
  'ene_035': [
    OriginalWerk(
        titel: 'Adolf Just: Zurück zur Natur, 1903',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/returntonaturetr00just',
        manifest:
            'https://iiif.archive.org/iiif/3/returntonaturetr00just/manifest.json',
        start: 85,
        satz:
            'Die englische Ausgabe seines Buches. Hier geht es um Licht- und Luftbäder.'),
  ],
  'ene_036': [
    OriginalWerk(
        titel: 'Yogananda: Autobiographie eines Yogi',
        herkunft: 'archive.org, gemeinfrei',
        url:
            'https://archive.org/details/autobiography-of-a-yogi-by-paramahansa-yogananda_202102',
        manifest:
            'https://iiif.archive.org/iiif/3/autobiography-of-a-yogi-by-paramahansa-yogananda_202102/manifest.json',
        start: 183,
        satz: 'Der englische Text von 1946, neu gesetzt.'),
  ],
  'ene_037': [
    OriginalWerk(
        titel: 'Chladni: Entdeckungen über die Theorie des Klanges, 1787',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/10908815bsb',
        manifest: 'https://iiif.archive.org/iiif/3/10908815bsb/manifest.json',
        start: 100,
        satz:
            'Sand auf schwingenden Platten: Diese Tafel zeigt die Klangfiguren.'),
  ],
  'ene_038': [
    OriginalWerk(
        titel: 'William James: Die Vielfalt religiöser Erfahrung, 1902',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/varietiesofrelig00jameuoft',
        manifest:
            'https://iiif.archive.org/iiif/3/varietiesofrelig00jameuoft/manifest.json',
        start: 402,
        satz:
            'Der Psychologe über veränderte Zustände und was sie mit Mystik zu tun haben.'),
  ],
  'ene_039': [
    OriginalWerk(
        titel: 'Specimen medicinae Sinicae, 1682',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/BIUSante_154971',
        manifest:
            'https://iiif.archive.org/iiif/3/BIUSante_154971/manifest.json',
        start: 3,
        satz:
            'Ein frühes europäisches Buch über chinesische Medizin und Pulslehre.'),
  ],
  'ene_040': [
    OriginalWerk(
        titel: 'Walter Kilner: Die menschliche Atmosphäre, 1911',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/humanatmosphereo00kiln',
        manifest:
            'https://iiif.archive.org/iiif/3/humanatmosphereo00kiln/manifest.json',
        start: 6,
        satz:
            'Kilner wollte die Aura mit chemisch gefärbten Schirmen sichtbar machen.'),
    OriginalWerk(
        titel:
            'C. W. Leadbeater: Der sichtbare und der unsichtbare Mensch, 1903',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/manvisibleinvis00lead',
        manifest:
            'https://iiif.archive.org/iiif/3/manvisibleinvis00lead/manifest.json',
        start: 117,
        satz: 'So malte die Theosophie die Farben der Aura.'),
  ],
  'ene_042': [
    OriginalWerk(
        titel: 'Das Gateway-Papier der US-Armee, 1983',
        herkunft: 'archive.org, amtliches Dokument',
        url:
            'https://archive.org/details/cia-readingroom-document-cia-rdp96-00788r001700210016-5',
        manifest:
            'https://iiif.archive.org/iiif/3/cia-readingroom-document-cia-rdp96-00788r001700210016-5/manifest.json',
        start: 2,
        satz: '„Analysis and Assessment of Gateway Process“ im Original.'),
  ],
  'ene_043': [
    OriginalWerk(
        titel: 'Die Bewertung der Fernwahrnehmung, 1995',
        herkunft: 'archive.org, amtliches Dokument',
        url:
            'https://archive.org/details/cia-readingroom-document-cia-rdp96-00791r000200180005-5',
        manifest:
            'https://iiif.archive.org/iiif/3/cia-readingroom-document-cia-rdp96-00791r000200180005-5/manifest.json',
        start: 0,
        satz:
            'Die Prüfung des Programms durch die American Institutes for Research, als Entwurf.'),
  ],
  'ene_044': [
    OriginalWerk(
        titel: 'Frederic Myers: Human Personality, 1903',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/humanpersonality02myeruoft',
        manifest:
            'https://iiif.archive.org/iiif/3/humanpersonality02myeruoft/manifest.json',
        start: 30,
        satz:
            'Band 2 einer frühen Sammlung von Berichten über Grenzerfahrungen.'),
  ],
  'ene_045': [
    OriginalWerk(
        titel: 'Das Wassermann-Evangelium, 1911',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/aquariangospelof00levirich',
        manifest:
            'https://iiif.archive.org/iiif/3/aquariangospelof00levirich/manifest.json',
        start: 18,
        satz:
            'Levi Dowling gab an, es aus der Akasha-Chronik gelesen zu haben.'),
  ],
  'ene_046': [
    OriginalWerk(
        titel: 'Stevenson: Dr. Jekyll und Mr. Hyde, 1886',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/strangecaseofdrj00stevrich',
        manifest:
            'https://iiif.archive.org/iiif/3/strangecaseofdrj00stevrich/manifest.json',
        start: 117,
        satz:
            '„Der Mensch ist nicht wirklich einer“: Dr. Jekyll über die zwei Seiten in sich.'),
  ],
  'ene_047': [
    OriginalWerk(
        titel: 'Luca Pacioli: Divina proportione, 1509',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/divinaproportion00paci',
        manifest:
            'https://iiif.archive.org/iiif/3/divinaproportion00paci/manifest.json',
        start: 200,
        satz:
            'Das Buch über die göttliche Proportion mit Zeichnungen nach Leonardo da Vinci.'),
  ],
  'ene_048': [
    OriginalWerk(
        titel: 'Maria Czaplicka: Die Völker Sibiriens, 1914',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/aboriginalsiberi00czap',
        manifest:
            'https://iiif.archive.org/iiif/3/aboriginalsiberi00czap/manifest.json',
        start: 188,
        satz: 'Hier beginnt das Kapitel über den Schamanen.'),
  ],
  'ene_049': [
    OriginalWerk(
        titel: 'Richard Spruce über Rauschmittel am Amazonas',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/notesofbotanisto21908spru',
        manifest:
            'https://iiif.archive.org/iiif/3/notesofbotanisto21908spru/manifest.json',
        start: 437,
        satz:
            'Der Botaniker beschreibt, was er am Amazonas und am Orinoko selbst sah.'),
  ],
  'ene_050': [
    OriginalWerk(
        titel: 'Johannes vom Kreuz: Die dunkle Nacht der Seele',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/darknightofsoul00sain',
        manifest:
            'https://iiif.archive.org/iiif/3/darknightofsoul00sain/manifest.json',
        start: 22,
        satz: 'Englische Ausgabe von 1908, hier die Einleitung.'),
  ],
  'urs_001': [
    OriginalWerk(
        titel: 'Worsaae: Dänemarks Vorzeit, 1849',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/primevalantiquit00wors',
        manifest:
            'https://iiif.archive.org/iiif/3/primevalantiquit00wors/manifest.json',
        start: 15,
        satz: 'Er teilt die Funde in Steinzeit, Bronzezeit und Eisenzeit.'),
  ],
  'urs_002': [
    OriginalWerk(
        titel: 'Wie die Keilschrift entziffert wurde, 1902',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/discoverydeciphe00boot',
        manifest:
            'https://iiif.archive.org/iiif/3/discoverydeciphe00boot/manifest.json',
        start: 440,
        satz:
            'Arthur Booth erzählt die Geschichte der dreisprachigen Inschriften.'),
  ],
  'urs_003': [
    OriginalWerk(
        titel: 'August Schleicher: Compendium, 1861',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/compendiumderve06schlgoog',
        manifest:
            'https://iiif.archive.org/iiif/3/compendiumderve06schlgoog/manifest.json',
        start: 21,
        satz:
            'Seine vergleichende Grammatik der indogermanischen Sprachen auf Deutsch.'),
  ],
  'urs_004': [
    OriginalWerk(
        titel: 'George Smith: Die chaldäische Genesis, 1876',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/chaldeanaccounto00smit',
        manifest:
            'https://iiif.archive.org/iiif/3/chaldeanaccounto00smit/manifest.json',
        start: 297,
        satz:
            'Hier steht seine Übersetzung der Flutgeschichte von der Tontafel.'),
  ],
  'urs_005': [
    OriginalWerk(
        titel: 'Henry Jenner: Handbuch der kornischen Sprache, 1904',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/handbookofcornis00jennuoft',
        manifest:
            'https://iiif.archive.org/iiif/3/handbookofcornis00jennuoft/manifest.json',
        start: 39,
        satz: 'Ein Lehrbuch für eine Sprache, die schon verstummt war.'),
  ],
  'urs_006': [
    OriginalWerk(
        titel: 'Der Codex Regius der Edda, Bildausgabe von 1891',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/handskriftetnr2300kben',
        manifest:
            'https://iiif.archive.org/iiif/3/handskriftetnr2300kben/manifest.json',
        start: 92,
        satz:
            'Fotos des Pergaments und daneben die Abschrift. Auf dieser Seite beginnen die Sprüche des Hohen.'),
    OriginalWerk(
        titel: 'Die jüngere Edda, englische Ausgabe von 1880',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/youngereddaalsoc00snoruoft',
        manifest:
            'https://iiif.archive.org/iiif/3/youngereddaalsoc00snoruoft/manifest.json',
        start: 12,
        satz: 'Snorris Erzählungen von Odin und Thor.'),
  ],
  'geheimbuende_illuminaten': [
    OriginalWerk(
        titel: 'Einige Originalschriften des Illuminatenordens, 1787',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/einigeoriginalsc01duke_0',
        manifest:
            'https://iiif.archive.org/iiif/3/einigeoriginalsc01duke_0/manifest.json',
        start: 4,
        satz:
            'Diese Papiere fand man bei dem früheren Regierungsrat Zwack. Sie wurden gedruckt, damit jeder sie lesen kann.'),
  ],
  'geheimbuende_templer': [
    OriginalWerk(
        titel: 'Das Protokoll des Templerprozesses',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/procsdestempli01tempuoft',
        manifest:
            'https://iiif.archive.org/iiif/3/procsdestempli01tempuoft/manifest.json',
        start: 8,
        satz:
            'Jules Michelet gab die lateinischen Verhöre im 19. Jahrhundert heraus.'),
  ],
  'geheimbuende_freimaurer': [
    OriginalWerk(
        titel: 'Andersons Konstitutionen der Freimaurer',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/constitutionsoff00anderich',
        manifest:
            'https://iiif.archive.org/iiif/3/constitutionsoff00anderich/manifest.json',
        start: 8,
        satz:
            'Geschichte, Pflichten und Regeln, wie sie 1723 in London gedruckt wurden.'),
  ],
  'geheimbuende_rosenkreuzer': [
    OriginalWerk(
        titel: 'Fama Fraternitatis, 1615',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/famafraternitati00andr',
        manifest:
            'https://iiif.archive.org/iiif/3/famafraternitati00andr/manifest.json',
        start: 6,
        satz: 'Die Schrift, mit der die Rosenkreuzer bekannt wurden.'),
  ],
  'geheimbuende_skull': [
    OriginalWerk(
        titel: '„Four Years at Yale“, 1871',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/fouryearsatyale00baggrich',
        manifest:
            'https://iiif.archive.org/iiif/3/fouryearsatyale00baggrich/manifest.json',
        start: 161,
        satz:
            'Lyman Bagg beschreibt das Leben an der Universität, auch ihre geheimen Gesellschaften.'),
  ],
  'geheimbuende_p2': [
    OriginalWerk(
        titel: 'Der Minderheitsbericht zur Loge P2, 1984',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/909681',
        manifest: 'https://iiif.archive.org/iiif/3/909681/manifest.json',
        start: 0,
        satz:
            'Der Abgeordnete Massimo Teodori schrieb einen eigenen Bericht neben dem der italienischen Kommission.'),
  ],
  'geheimbuende_panik': [
    OriginalWerk(
        titel: 'Endbericht „Sogenannte Sekten und Psychogruppen“, 1998',
        herkunft: 'archive.org, Deutscher Bundestag',
        url: 'https://archive.org/details/ger-bt-drucksache-13-10950',
        manifest:
            'https://iiif.archive.org/iiif/3/ger-bt-drucksache-13-10950/manifest.json',
        start: 0,
        satz:
            'Bundestagsdrucksache 13/10950. Die Enquete-Kommission trug zusammen, was über solche Gruppen belegt ist.'),
  ],
  'geheimbuende_weltordnung': [
    OriginalWerk(
        titel: 'H. G. Wells: The New World Order, 1940',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/h.-g.-wells-the-new-world-order-1940',
        manifest:
            'https://iiif.archive.org/iiif/3/h.-g.-wells-the-new-world-order-1940/manifest.json',
        start: 0,
        satz: 'Der Schriftsteller warb offen für eine neue Ordnung der Welt.'),
  ],
  'geheimbuende_jesuiten': [
    OriginalWerk(
        titel: 'Secreta Monita, Druck von 1835',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/secretamonitasoc00brec',
        manifest:
            'https://iiif.archive.org/iiif/3/secretamonitasoc00brec/manifest.json',
        start: 6,
        satz:
            'Die angeblichen Geheimregeln der Jesuiten, lateinisch und englisch. Der Text gilt als Fälschung.'),
  ],
  'geheime_orte_jonastal': [
    OriginalWerk(
        titel: 'Die CIA über das Lager Ohrdruf',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/CIA-RDP82-00457R006200390002-3',
        manifest:
            'https://iiif.archive.org/iiif/3/CIA-RDP82-00457R006200390002-3/manifest.json',
        start: 0,
        satz: 'Ein einzelnes, später freigegebenes Blatt.'),
  ],
  'geheime_orte_riese': [
    OriginalWerk(
        titel: 'Britisches Handbuch der Organisation Todt, 1945',
        herkunft: 'archive.org, amtliches Dokument',
        url:
            'https://archive.org/details/HandbookOfTheOrganisationTODTOTUK1945',
        manifest:
            'https://iiif.archive.org/iiif/3/HandbookOfTheOrganisationTODTOTUK1945/manifest.json',
        start: 1,
        satz:
            'So viel wussten die Alliierten über den Bautrupp des NS-Staates.'),
  ],
  'geheime_orte_neuschwabenland': [
    OriginalWerk(
        titel: 'Bericht zur Operation Highjump, 1947',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/14020180R.nlm.nih.gov',
        manifest:
            'https://iiif.archive.org/iiif/3/14020180R.nlm.nih.gov/manifest.json',
        start: 6,
        satz:
            'Beobachter des US-Heeres beschreiben die Fahrt in die Antarktis.'),
  ],
  'geheime_orte_wetterwaffe': [
    OriginalWerk(
        titel: 'Projekt Cirrus, 1952',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/historyofproject00have',
        manifest:
            'https://iiif.archive.org/iiif/3/historyofproject00have/manifest.json',
        start: 68,
        satz:
            'In diesem Kapitel geht es um Versuche mit Wirbelstürmen und Waldbränden im Jahr 1947.'),
    OriginalWerk(
        titel: 'Wetterbeeinflussung, Bericht für den US-Senat, 1978',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/weatificat00unit',
        manifest:
            'https://iiif.archive.org/iiif/3/weatificat00unit/manifest.json',
        start: 70,
        satz:
            'Eine Zeittafel: Was bis 1974 geplant, freigegeben und kritisiert wurde.'),
  ],
  'geheime_orte_cheyenne': [
    OriginalWerk(
        titel: 'Cheyenne Mountain: Probleme beim Umbau',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/DTIC_ADA241265',
        manifest:
            'https://iiif.archive.org/iiif/3/DTIC_ADA241265/manifest.json',
        start: 0,
        satz:
            'Ein Oberstleutnant untersucht für die Luftwaffe, was bei der Technik im Berg schiefging.'),
  ],
  'geheime_orte_flugscheiben': [
    OriginalWerk(
        titel: 'Erprobung des Avrocar, 1962',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/DTIC_AD0270921',
        manifest:
            'https://iiif.archive.org/iiif/3/DTIC_AD0270921/manifest.json',
        start: 4,
        satz:
            'Die fliegende Untertasse der US-Streitkräfte und was die Testflüge zeigten.'),
  ],
  'massenlenkung_cpi': [
    OriginalWerk(
        titel: 'Abschlussbericht des Creel-Komitees, 1920',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/completereportof00unit',
        manifest:
            'https://iiif.archive.org/iiif/3/completereportof00unit/manifest.json',
        start: 31,
        satz: 'Das Amt zieht Bilanz: 75.000 Redner und über 755.000 Reden.'),
    OriginalWerk(
        titel: 'George Creel: Wie wir Amerika bewarben, 1920',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/howweadvertameri00creerich',
        manifest:
            'https://iiif.archive.org/iiif/3/howweadvertameri00creerich/manifest.json',
        start: 104,
        satz:
            'Der Leiter des Komitees erzählt, wie sein Amt mit der Presse umging.'),
  ],
  'massenlenkung_guatemala': [
    OriginalWerk(
        titel: 'Operation PBSUCCESS, die Geschichte der CIA, 1994',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/CIA-Guatemala-Coup-Report',
        manifest:
            'https://iiif.archive.org/iiif/3/CIA-Guatemala-Coup-Report/manifest.json',
        start: 0,
        satz:
            'Der Geheimdienst schrieb für sich selbst auf, wie der Putsch ablief.'),
  ],
  'massenlenkung_mkultra': [
    OriginalWerk(
        titel: 'Der Generalinspekteur über MKULTRA, 1963',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/cia-readingroom-document-00146197',
        manifest:
            'https://iiif.archive.org/iiif/3/cia-readingroom-document-00146197/manifest.json',
        start: 0,
        satz: 'Ein einzelnes Blatt: die Zusammenfassung der internen Prüfung.'),
    OriginalWerk(
        titel: 'MKULTRA: die Anhörung im US-Senat, 1977',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/cia-readingroom-document-00163357',
        manifest:
            'https://iiif.archive.org/iiif/3/cia-readingroom-document-00163357/manifest.json',
        start: 0,
        satz: 'Das Protokoll vom 3. August 1977.'),
  ],
  'massenlenkung_presse': [
    OriginalWerk(
        titel: 'Die CIA und die Medien, Anhörungen, 1978',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/cia-and-the-media',
        manifest:
            'https://iiif.archive.org/iiif/3/cia-and-the-media/manifest.json',
        start: 0,
        satz:
            'Über 600 Seiten Aussagen vor einem Ausschuss des US-Kongresses.'),
  ],
  'massenlenkung_hybrid': [
    OriginalWerk(
        titel: 'Handbuch der US-Armee: Psychologische Operationen, 1979',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/FM33-1PsychologicalOperations',
        manifest:
            'https://iiif.archive.org/iiif/3/FM33-1PsychologicalOperations/manifest.json',
        start: 0,
        satz:
            'So beschrieb das Heer, wie man Meinungen im Einsatz beeinflusst.'),
    OriginalWerk(
        titel: 'Die Bundesregierung über hybride Bedrohungen, 2016',
        herkunft: 'archive.org, Deutscher Bundestag',
        url: 'https://archive.org/details/ger-bt-drucksache-18-9388',
        manifest:
            'https://iiif.archive.org/iiif/3/ger-bt-drucksache-18-9388/manifest.json',
        start: 0,
        satz: 'Bundestagsdrucksache 18/9388.'),
  ],
  'pharma_contergan': [
    OriginalWerk(
        titel: 'Bundestagsdrucksache zu den Contergan-Renten',
        herkunft: 'archive.org, Deutscher Bundestag',
        url: 'https://archive.org/details/ger-bt-drucksache-10-1651',
        manifest:
            'https://iiif.archive.org/iiif/3/ger-bt-drucksache-10-1651/manifest.json',
        start: 0,
        satz:
            'Drucksache 10/1651: Die Regierung prüft, ob die Renten der Geschädigten steigen sollen.'),
  ],
  'pharma_vioxx': [
    OriginalWerk(
        titel: 'Anhörung zu Vioxx, 2005',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/gov.gpo.fdsys.CHRG-109hhrg21483',
        manifest:
            'https://iiif.archive.org/iiif/3/gov.gpo.fdsys.CHRG-109hhrg21483/manifest.json',
        start: 4,
        satz:
            'Der US-Kongress fragt nach der Rolle der Behörde und der Hersteller.'),
  ],
  'pharma_opioide': [
    OriginalWerk(
        titel: 'Anhörung zu OxyContin, 2002',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/gov.gpo.fdsys.CHRG-107shrg77770',
        manifest:
            'https://iiif.archive.org/iiif/3/gov.gpo.fdsys.CHRG-107shrg77770/manifest.json',
        start: 0,
        satz:
            'Schon 2002 fragte ein Ausschuss des US-Senats nach Nutzen und Gefahr.'),
  ],
  'pharma_tuskegee': [
    OriginalWerk(
        titel: 'Der Belmont-Bericht, 1978',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/belmontreporteth00unit',
        manifest:
            'https://iiif.archive.org/iiif/3/belmontreporteth00unit/manifest.json',
        start: 27,
        satz:
            'Wer darf für Versuche ausgewählt werden? Diese Seite nennt die Regeln, die nach Tuskegee entstanden.'),
  ],
  'pharma_schweinegrippe': [
    OriginalWerk(
        titel: 'Die Bundesregierung über Tamiflu und Relenza',
        herkunft: 'archive.org, Deutscher Bundestag',
        url: 'https://archive.org/details/ger-bt-drucksache-18-1384',
        manifest:
            'https://iiif.archive.org/iiif/3/ger-bt-drucksache-18-1384/manifest.json',
        start: 0,
        satz: 'Bundestagsdrucksache 18/1384 zu den Zweifeln an der Wirkung.'),
  ],
  'pharma_impfungen': [
    OriginalWerk(
        titel: 'Die Bundesregierung über Pandemrix',
        herkunft: 'archive.org, Deutscher Bundestag',
        url: 'https://archive.org/details/ger-bt-drucksache-18-5819',
        manifest:
            'https://iiif.archive.org/iiif/3/ger-bt-drucksache-18-5819/manifest.json',
        start: 0,
        satz: 'Bundestagsdrucksache 18/5819 zu möglichen Impfschäden.'),
  ],
  'pharma_spanische_grippe': [
    OriginalWerk(
        titel: 'Die Grippe in Chicago im Herbst 1918',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/reportonepidemic00robe',
        manifest:
            'https://iiif.archive.org/iiif/3/reportonepidemic00robe/manifest.json',
        start: 2,
        satz:
            'Ein Bericht aus der Stadt selbst, gedruckt noch im selben Jahr.'),
  ],
  'tesla_nachlass': [
    OriginalWerk(
        titel: 'Die Akte des FBI über Nikola Tesla',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/NickolaTESLAFBIDOcumentsParts13',
        manifest:
            'https://iiif.archive.org/iiif/3/NickolaTESLAFBIDOcumentsParts13/manifest.json',
        start: 6,
        satz:
            'Das Fernschreiben vom 9. Januar 1943, zwei Tage nach seinem Tod.'),
  ],
  'tesla_todesstrahl': [
    OriginalWerk(
        titel: 'Der „Todesstrahl“ in der Akte des FBI',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/NickolaTESLAFBIDOcumentsParts13',
        manifest:
            'https://iiif.archive.org/iiif/3/NickolaTESLAFBIDOcumentsParts13/manifest.json',
        start: 2,
        satz:
            'Das FBI hob diesen Zeitungstext auf: Tesla will der Regierung seine „Teleforce“ verraten.'),
  ],
  'tesla_wardenclyffe': [
    OriginalWerk(
        titel: 'Teslas Patent für den Turm, 1914',
        herkunft: 'Google Patents, US-Patentamt',
        url: 'https://patents.google.com/patent/US1119732A/en',
        satz:
            'Die Zeichnung zur Patentschrift 1,119,732: eine Anlage, die elektrische Energie übertragen soll.',
        seiten: [
          OriginalSeite(
              'https://patentimages.storage.googleapis.com/10/53/45/ab3b65794f97d6/US1119732-drawings-page-1.png')
        ]),
    OriginalWerk(
        titel: 'Tesla im Century Magazine, 1900',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/century-magazine-1900-nikola-tesla',
        manifest:
            'https://iiif.archive.org/iiif/3/century-magazine-1900-nikola-tesla/manifest.json',
        start: 1,
        satz:
            'Ein langer Aufsatz mit Fotos, in dem Tesla seine Pläne vorstellt.'),
  ],
  'tesla_immortality': [
    OriginalWerk(
        titel: 'Tesla im Century Magazine, 1900',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/century-magazine-1900-nikola-tesla',
        manifest:
            'https://iiif.archive.org/iiif/3/century-magazine-1900-nikola-tesla/manifest.json',
        start: 1,
        satz:
            'Zum Vergleich: ein echter, langer Text von Tesla aus dieser Zeit.'),
  ],
  'tesla_geheimpatente': [
    OriginalWerk(
        titel: 'Eine Geheimhaltungsanordnung im Original',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/41715959075526',
        manifest:
            'https://iiif.archive.org/iiif/3/41715959075526/manifest.json',
        start: 0,
        satz:
            'So sah das Papier aus, mit dem das US-Patentamt eine Erfindung sperrte. Hier ging es um ein Gerät zum Verschlüsseln.'),
  ],
  'tesla_meyer': [
    OriginalWerk(
        titel: 'Stanley Meyers Patent von 1990, die Zeichnungen',
        herkunft: 'Google Patents, US-Patentamt',
        url: 'https://patents.google.com/patent/US4936961A/en',
        satz:
            'Die drei Blätter aus der Patentschrift 4,936,961: die Zelle, die Schaltung und seine Erklärung.',
        seiten: [
          OriginalSeite(
              'https://patentimages.storage.googleapis.com/0e/b1/20/25cb068af5ea26/US4936961-drawings-page-2.png'),
          OriginalSeite(
              'https://patentimages.storage.googleapis.com/7e/73/28/f1263c3748ae72/US4936961-drawings-page-3.png'),
          OriginalSeite(
              'https://patentimages.storage.googleapis.com/37/83/2c/b6cf8146ffd68a/US4936961-drawings-page-4.png')
        ]),
  ],
  'tesla_rife': [
    OriginalWerk(
        titel: 'Das Rife-Mikroskop im Jahresbericht der Smithsonian, 1944',
        herkunft: 'archive.org, amtliches Dokument',
        url:
            'https://archive.org/details/annual-report-board-of-regents-smithsonian_1944',
        manifest:
            'https://iiif.archive.org/iiif/3/annual-report-board-of-regents-smithsonian_1944/manifest.json',
        start: 224,
        satz:
            'Der Aufsatz stellt neue Mikroskope vor, darunter das von Royal Rife.'),
  ],
  'tesla_werkstatt': [
    OriginalWerk(
        titel: 'Teslas Erfindungen und Schriften, 1894',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/inventionsresear00martiala',
        manifest:
            'https://iiif.archive.org/iiif/3/inventionsresear00martiala/manifest.json',
        start: 20,
        satz:
            'Ein Sammelband mit Vorträgen und Zeichnungen, gedruckt vor dem Brand im Labor.'),
  ],
  'tesla_hochfrequenz': [
    OriginalWerk(
        titel: 'Hochfrequenzstrom in der Medizin, 1910',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/highfrequencyele00mone',
        manifest:
            'https://iiif.archive.org/iiif/3/highfrequencyele00mone/manifest.json',
        start: 6,
        satz: 'Ein Lehrbuch für Ärzte und Zahnärzte aus dieser Zeit.'),
  ],
  'tesla_369': [
    OriginalWerk(
        titel: 'Nikola Tesla: My Inventions, 1919',
        herkunft: 'archive.org, gemeinfrei',
        url:
            'https://archive.org/details/tesla-egg-of-columbus-and-my-inventions-electrical-experimenter-march-1919',
        manifest:
            'https://iiif.archive.org/iiif/3/tesla-egg-of-columbus-and-my-inventions-electrical-experimenter-march-1919/manifest.json',
        start: 1,
        satz: 'Tesla erzählt in einer Zeitschrift aus seinem Leben.'),
  ],
  'verborgene_religion_gnosis': [
    OriginalWerk(
        titel: 'Pistis Sophia, englische Ausgabe von 1896',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/pistissophia00mead',
        manifest:
            'https://iiif.archive.org/iiif/3/pistissophia00mead/manifest.json',
        start: 36,
        satz:
            'Eine gnostische Schrift, die schon vor dem Fund von Nag Hammadi bekannt war.'),
  ],
  'verborgene_religion_henoch': [
    OriginalWerk(
        titel: 'Das Buch Henoch, deutsche Ausgabe von 1901',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/dasbuchhenoc00flem',
        manifest:
            'https://iiif.archive.org/iiif/3/dasbuchhenoc00flem/manifest.json',
        start: 38,
        satz:
            'Kapitel 7: Die Engel nehmen sich Frauen, und die Riesen werden geboren.'),
  ],
  'verborgene_religion_magdalena': [
    OriginalWerk(
        titel: 'Legenda aurea, lateinische Ausgabe',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/legendaaureavulg00jacouoft',
        manifest:
            'https://iiif.archive.org/iiif/3/legendaaureavulg00jacouoft/manifest.json',
        start: 421,
        satz:
            'Kapitel 96 erzählt das Leben der Maria Magdalena, wie das Mittelalter es kannte.'),
  ],
  'verborgene_religion_mithras': [
    OriginalWerk(
        titel: 'Franz Cumont: Texte und Denkmäler des Mithras',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/textesetmonument02cumouoft',
        manifest:
            'https://iiif.archive.org/iiif/3/textesetmonument02cumouoft/manifest.json',
        start: 300,
        satz:
            'Ein Sammelwerk vom Ende des 19. Jahrhunderts mit Zeichnungen der Kultbilder.'),
  ],
  'verborgene_religion_anunnaki': [
    OriginalWerk(
        titel: 'Die sieben Tafeln der Schöpfung, 1902',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/seventabletsofcr02kinguoft',
        manifest:
            'https://iiif.archive.org/iiif/3/seventabletsofcr02kinguoft/manifest.json',
        start: 20,
        satz:
            'Die Keilschrift des babylonischen Schöpfungsliedes, herausgegeben von Leonard King.'),
  ],
  'verborgene_religion_smaragdtafel': [
    OriginalWerk(
        titel: 'Julius Ruska: Tabula Smaragdina, 1926',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/b30625865',
        manifest: 'https://iiif.archive.org/iiif/3/b30625865/manifest.json',
        start: 7,
        satz:
            'Der Überblick einer Untersuchung, die nach der Herkunft des Textes fragt.'),
  ],
  'verborgene_religion_bibel': [
    OriginalWerk(
        titel: 'Codex Vaticanus, Bildausgabe',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/CodexVaticanusbFacSimile',
        manifest:
            'https://iiif.archive.org/iiif/3/CodexVaticanusbFacSimile/manifest.json',
        start: 100,
        satz:
            'Drei Spalten Griechisch, eine der ältesten fast vollständigen Bibeln. Die Schrift ist sehr blass.'),
  ],
  'versunkene_welten_atlantis': [
    OriginalWerk(
        titel: 'Platon, griechisch und lateinisch, 1578',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/platonisoperaqua03plat',
        manifest:
            'https://iiif.archive.org/iiif/3/platonisoperaqua03plat/manifest.json',
        start: 37,
        satz:
            'In diesem Band erzählt Platon von Atlantis. Hier geht es um das alte Athen.'),
    OriginalWerk(
        titel: 'Ignatius Donnelly: Atlantis, 1882',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/atlantisantedil00donn',
        manifest:
            'https://iiif.archive.org/iiif/3/atlantisantedil00donn/manifest.json',
        start: 22,
        satz:
            'Das Buch, das die Suche nach Atlantis in der Neuzeit neu belebte.'),
  ],
  'versunkene_welten_hyperborea': [
    OriginalWerk(
        titel: 'William Warren: Paradise Found, 1885',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/paradisefound00warruoft',
        manifest:
            'https://iiif.archive.org/iiif/3/paradisefound00warruoft/manifest.json',
        start: 10,
        satz: 'Er suchte die Wiege der Menschheit am Nordpol.'),
  ],
  'versunkene_welten_tartaria': [
    OriginalWerk(
        titel: 'Adam Olearius: Reise nach Moskau, Tartarei und Persien, 1669',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/voyagestravellso00olea',
        manifest:
            'https://iiif.archive.org/iiif/3/voyagestravellso00olea/manifest.json',
        start: 18,
        satz:
            'Der Reisebericht einer Gesandtschaft in englischer Übersetzung.'),
  ],
  'versunkene_welten_hohlerde': [
    OriginalWerk(
        titel: 'Edmond Halley über das Innere der Erde',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/jstor-101938',
        manifest: 'https://iiif.archive.org/iiif/3/jstor-101938/manifest.json',
        start: 1,
        satz:
            'Halley dachte sich Schalen im Erdinneren, um die Kompassnadel zu erklären.'),
  ],
  'versunkene_welten_flache_erde': [
    OriginalWerk(
        titel: 'Samuel Rowbotham: Zetetic Astronomy, 1865',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/zeteticastronom00rowbgoog',
        manifest:
            'https://iiif.archive.org/iiif/3/zeteticastronom00rowbgoog/manifest.json',
        start: 15,
        satz:
            '„Die Erde ist keine Kugel“: das Buch, mit dem die moderne Lehre von der flachen Erde begann.'),
  ],
  'versunkene_welten_visoko': [
    OriginalWerk(
        titel: 'Howard Vyse an den Pyramiden von Gizeh',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/operationscarrie01howa',
        manifest:
            'https://iiif.archive.org/iiif/3/operationscarrie01howa/manifest.json',
        start: 180,
        satz:
            'Der Bericht über die Arbeiten von 1837. So untersuchte man damals eine echte Pyramide.'),
  ],
  'bewusstsein_hoehle': [
    OriginalWerk(
        titel: 'Platon, griechisch und lateinisch, 1578',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/platonisoperaqua02plat',
        manifest:
            'https://iiif.archive.org/iiif/3/platonisoperaqua02plat/manifest.json',
        start: 528,
        satz: 'Das siebte Buch vom Staat mit dem Gleichnis von der Höhle.'),
  ],
  'bewusstsein_samadhi': [
    OriginalWerk(
        titel: 'Das Yoga-System des Patanjali, 1914',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/yogasystemofpata00wooduoft',
        manifest:
            'https://iiif.archive.org/iiif/3/yogasystemofpata00wooduoft/manifest.json',
        start: 10,
        satz: 'Die alten Lehrsätze mit ihren Kommentaren auf Englisch.'),
  ],
  'bewusstsein_qigong': [
    OriginalWerk(
        titel: 'John Dudgeon: Kung-fu, 1895',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/beveragesofchine00dudguoft',
        manifest:
            'https://iiif.archive.org/iiif/3/beveragesofchine00dudguoft/manifest.json',
        start: 74,
        satz:
            'Der Arzt beschrieb die alten chinesischen Übungen für den Körper.'),
  ],
  'bewusstsein_radiaesthesie': [
    OriginalWerk(
        titel: 'Georgius Agricola: De re metallica, Ausgabe von 1912',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/georgiusagricola00agririch',
        manifest:
            'https://iiif.archive.org/iiif/3/georgiusagricola00agririch/manifest.json',
        start: 81,
        satz:
            'Agricola zeigt Männer mit der Wünschelrute und prüft, was davon zu halten ist.'),
  ],
  'bewusstsein_simulation': [
    OriginalWerk(
        titel: 'René Descartes: Meditationen, 1642',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/ned-kbn-all-00003573-001',
        manifest:
            'https://iiif.archive.org/iiif/3/ned-kbn-all-00003573-001/manifest.json',
        start: 20,
        satz:
            'Was, wenn mir jemand die ganze Welt nur vorspielt? Descartes dachte diese Frage zu Ende.'),
  ],
  'deutschland_besatzungsrecht': [
    OriginalWerk(
        titel: 'Amtsblatt der amerikanischen Militärregierung, 1946',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/militarygovernme00germ',
        manifest:
            'https://iiif.archive.org/iiif/3/militarygovernme00germ/manifest.json',
        start: 0,
        satz: 'Gesetze der Besatzungszeit, englisch und deutsch.'),
    OriginalWerk(
        titel: 'Entwurf des ersten Gesetzes zur Aufhebung des Besatzungsrechts',
        herkunft: 'archive.org, Deutscher Bundestag',
        url: 'https://archive.org/details/ger-bt-drucksache-02-1552',
        manifest:
            'https://iiif.archive.org/iiif/3/ger-bt-drucksache-02-1552/manifest.json',
        start: 0,
        satz: 'Bundestagsdrucksache 2/1552.'),
  ],
  'deutschland_zwei_plus_vier': [
    OriginalWerk(
        titel: 'Der Zwei-plus-Vier-Vertrag vor dem US-Senat, 1990',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/micro_IA41152837_0715',
        manifest:
            'https://iiif.archive.org/iiif/3/micro_IA41152837_0715/manifest.json',
        start: 0,
        satz: 'Der Bericht des Auswärtigen Ausschusses vom 5. Oktober 1990.'),
  ],
  'deutschland_versailles': [
    OriginalWerk(
        titel: 'Der Vertrag von Versailles, 1919',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/treatyofpeacewit00alli',
        manifest:
            'https://iiif.archive.org/iiif/3/treatyofpeacewit00alli/manifest.json',
        start: 272,
        satz:
            'Hier beginnt Teil VIII über die Wiedergutmachung mit dem Artikel 231.'),
  ],
  'deutschland_bombenkrieg': [
    OriginalWerk(
        titel: 'Die amerikanische Untersuchung des Bombenkriegs, 1945',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/101634748.nlm.nih.gov',
        manifest:
            'https://iiif.archive.org/iiif/3/101634748.nlm.nih.gov/manifest.json',
        start: 6,
        satz: 'Der Kurzbericht über die Wirkung der Luftangriffe in Europa.'),
  ],
  'deutschland_kulturkampf': [
    OriginalWerk(
        titel: 'Der Syllabus von Papst Pius IX., 1864',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/sanctissimidnpii00cath',
        manifest:
            'https://iiif.archive.org/iiif/3/sanctissimidnpii00cath/manifest.json',
        start: 16,
        satz:
            'Die Liste der verworfenen Sätze. Hier geht es um die Kirche und ihre Rechte.'),
  ],
  'deutschland_treuhand': [
    OriginalWerk(
        titel: 'Bericht des Untersuchungsausschusses „Treuhandanstalt“',
        herkunft: 'archive.org, Deutscher Bundestag',
        url: 'https://archive.org/details/ger-bt-drucksache-12-8404',
        manifest:
            'https://iiif.archive.org/iiif/3/ger-bt-drucksache-12-8404/manifest.json',
        start: 0,
        satz: '848 Seiten: Bundestagsdrucksache 12/8404.'),
  ],
  'deutschland_stasi': [
    OriginalWerk(
        titel: 'Entwurf des Stasi-Unterlagen-Gesetzes',
        herkunft: 'archive.org, Deutscher Bundestag',
        url: 'https://archive.org/details/ger-bt-drucksache-12-723',
        manifest:
            'https://iiif.archive.org/iiif/3/ger-bt-drucksache-12-723/manifest.json',
        start: 0,
        satz:
            'Bundestagsdrucksache 12/723: So sollte geregelt werden, wer die Akten lesen darf.'),
  ],
  'deutschland_nsa_ausschuss': [
    OriginalWerk(
        titel: 'Die Bundesregierung über PRISM',
        herkunft: 'archive.org, Deutscher Bundestag',
        url: 'https://archive.org/details/ger-bt-drucksache-17-14602',
        manifest:
            'https://iiif.archive.org/iiif/3/ger-bt-drucksache-17-14602/manifest.json',
        start: 0,
        satz:
            'Bundestagsdrucksache 17/14602 zur Ausforschung der Telekommunikation.'),
  ],
  'deutschland_grundgesetz': [
    OriginalWerk(
        titel: 'Die Haager Landkriegsordnung von 1899 und 1907',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/hagueconventions00inte_0',
        manifest:
            'https://iiif.archive.org/iiif/3/hagueconventions00inte_0/manifest.json',
        start: 29,
        satz:
            'Beide Fassungen stehen nebeneinander. Aufgeschlagen ist Artikel 43.'),
  ],
  'recht_strohmann': [
    OriginalWerk(
        titel: 'Der Cestui Que Vie Act von 1666',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/cestui-que-vie-act-1666',
        manifest:
            'https://iiif.archive.org/iiif/3/cestui-que-vie-act-1666/manifest.json',
        start: 0,
        satz:
            'Nur vier Seiten. Lies selbst, worum es in diesem oft genannten Gesetz geht.'),
  ],
  'recht_gelber_schein': [
    OriginalWerk(
        titel: 'Die Bundesregierung über den Staatsangehörigkeitsausweis',
        herkunft: 'archive.org, Deutscher Bundestag',
        url: 'https://archive.org/details/ger-bt-drucksache-19-3734',
        manifest:
            'https://iiif.archive.org/iiif/3/ger-bt-drucksache-19-3734/manifest.json',
        start: 0,
        satz: 'Bundestagsdrucksache 19/3734.'),
  ],
  'recht_ausweis': [
    OriginalWerk(
        titel: 'Die Bundesregierung über „Reichsbürger“',
        herkunft: 'archive.org, Deutscher Bundestag',
        url: 'https://archive.org/details/ger-bt-drucksache-18-11246',
        manifest:
            'https://iiif.archive.org/iiif/3/ger-bt-drucksache-18-11246/manifest.json',
        start: 0,
        satz: 'Bundestagsdrucksache 18/11246.'),
  ],
  'recht_firma': [
    OriginalWerk(
        titel: 'Anfrage zur Finanzagentur GmbH des Bundes',
        herkunft: 'archive.org, Deutscher Bundestag',
        url: 'https://archive.org/details/ger-bt-drucksache-16-9664',
        manifest:
            'https://iiif.archive.org/iiif/3/ger-bt-drucksache-16-9664/manifest.json',
        start: 0,
        satz:
            'Bundestagsdrucksache 16/9664. Diese Firma gehört dem Bund, sie ist nicht der Staat.'),
  ],
  'fabelwesen_meerjungfrau': [
    OriginalWerk(
        titel: 'Ortus sanitatis, 1491',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/9413026.nlm.nih.gov',
        manifest:
            'https://iiif.archive.org/iiif/3/9413026.nlm.nih.gov/manifest.json',
        start: 718,
        satz: 'Ein farbig ausgemalter Holzschnitt zeigt die Sirene.'),
  ],
  'fabelwesen_drache': [
    OriginalWerk(
        titel: 'Ulisse Aldrovandi: Schlangen und Drachen, 1640',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/UlyssisAldrovanIAldr',
        manifest:
            'https://iiif.archive.org/iiif/3/UlyssisAldrovanIAldr/manifest.json',
        start: 18,
        satz:
            'Ein Werk der Naturkunde, in dem Schlangen und Drachen zusammenstehen.'),
  ],
  'fabelwesen_basilisk': [
    OriginalWerk(
        titel: 'Der Basilisk bei Aldrovandi, 1640',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/UlyssisAldrovanIAldr',
        manifest:
            'https://iiif.archive.org/iiif/3/UlyssisAldrovanIAldr/manifest.json',
        start: 380,
        satz: 'So zeichnete die Naturkunde des 17. Jahrhunderts das Tier.'),
  ],
  'fabelwesen_einhorn': [
    OriginalWerk(
        titel: 'Thomas Bartholin: De unicornu, 1678',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/gri_thomaebartho00bart',
        manifest:
            'https://iiif.archive.org/iiif/3/gri_thomaebartho00bart/manifest.json',
        start: 6,
        satz: 'Ein ganzes Buch nur über das Einhorn und sein Horn.'),
  ],
  'fabelwesen_riesen': [
    OriginalWerk(
        titel: 'Ulisse Aldrovandi: Geschichte der Ungeheuer, 1642',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/vlyssisaldrouan00aldra',
        manifest:
            'https://iiif.archive.org/iiif/3/vlyssisaldrouan00aldra/manifest.json',
        start: 47,
        satz:
            'Hier sammelt er, was alte Autoren über sehr große Menschen schrieben.'),
  ],
  'fabelwesen_kraken': [
    OriginalWerk(
        titel: 'Erik Pontoppidan über den Kraken, 1755',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/naturalhistoryNc2Pont',
        manifest:
            'https://iiif.archive.org/iiif/3/naturalhistoryNc2Pont/manifest.json',
        start: 511,
        satz: '„Das größte Geschöpf der Welt“ steht am Rand dieser Seite.'),
    OriginalWerk(
        titel: 'Denys de Montfort über Riesenkraken, 1802',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/histoirenaturell21801deny',
        manifest:
            'https://iiif.archive.org/iiif/3/histoirenaturell21801deny/manifest.json',
        start: 302,
        satz: 'Aus seiner Naturgeschichte der Weichtiere, auf Französisch.'),
  ],
  'vorsorge_wasser': [
    OriginalWerk(
        titel: 'Trinkwasser im Notfall entkeimen, 2017',
        herkunft: 'archive.org, amtliches Dokument',
        url:
            'https://archive.org/details/emergency-disinfection-of-drinking-water',
        manifest:
            'https://iiif.archive.org/iiif/3/emergency-disinfection-of-drinking-water/manifest.json',
        start: 0,
        satz:
            'Zwei Seiten der US-Umweltbehörde auf Englisch. Bei uns gelten die Hinweise der deutschen Behörden.'),
  ],
  'vorsorge_vorrat': [
    OriginalWerk(
        titel: 'Obst-Kriegskochbuch, 1915',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/obstkriegskochbu00wars',
        manifest:
            'https://iiif.archive.org/iiif/3/obstkriegskochbu00wars/manifest.json',
        start: 3,
        satz: 'Rezepte aus dem Ersten Weltkrieg, als vieles knapp war.'),
  ],
  'mappe_gruppen': [
    OriginalWerk(
        titel: 'Sigmund Freud: Massenpsychologie und Ich-Analyse, 1921',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/massenpsycholog00freugoog',
        manifest:
            'https://iiif.archive.org/iiif/3/massenpsycholog00freugoog/manifest.json',
        start: 10,
        satz: 'Freud fragt, was einen Einzelnen an eine Menge bindet.'),
  ],
  'raetsel_bluebook': [
    OriginalWerk(
        titel: 'Projekt Blue Book, Sonderbericht 14',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/ProjectBlueBookSpecialReport14',
        manifest:
            'https://iiif.archive.org/iiif/3/ProjectBlueBookSpecialReport14/manifest.json',
        start: 0,
        satz: 'Die große Auswertung der US-Luftwaffe. Der Scan ist blass.'),
  ],
  'raetsel_rendlesham': [
    OriginalWerk(
        titel: 'Rendlesham bei den Fernwahrnehmern, 1986',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/CIA-RDP96-00789R001400560001-5',
        manifest:
            'https://iiif.archive.org/iiif/3/CIA-RDP96-00789R001400560001-5/manifest.json',
        start: 0,
        satz:
            'Ein Protokollblatt aus dem US-Programm. Unten steht als Ziel: Rendlesham Forest Incident.'),
  ],
  'raetsel_woolpit': [
    OriginalWerk(
        titel: 'Die Chronik des Ralph von Coggeshall',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/radulphidecogges0002jose',
        manifest:
            'https://iiif.archive.org/iiif/3/radulphidecogges0002jose/manifest.json',
        start: 157,
        satz:
            'In dieser lateinischen Chronik stehen die grünen Kinder von Woolpit.'),
  ],
  'raetsel_turin': [
    OriginalWerk(
        titel: 'Ulysse Chevalier: Das Grabtuch von Turin, 1899',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/lesaintsuairedet00chev',
        manifest:
            'https://iiif.archive.org/iiif/3/lesaintsuairedet00chev/manifest.json',
        start: 6,
        satz:
            '„Ist es das Original oder eine Kopie?“ Eine Untersuchung auf Französisch.'),
  ],
  'akten_schrank_vatikanarchiv': [
    OriginalWerk(
        titel: 'Der Galilei-Prozess in den Akten des Vatikans, 1907',
        herkunft: 'archive.org, gemeinfrei',
        url: 'https://archive.org/details/galileoelinquisi00galiuoft',
        manifest:
            'https://iiif.archive.org/iiif/3/galileoelinquisi00galiuoft/manifest.json',
        start: 8,
        satz: 'Antonio Favaro gab die Papiere aus dem Archiv heraus.'),
  ],
  'akten_schrank_nssm200': [
    OriginalWerk(
        titel: 'NSSM 200 im Wortlaut, 1974',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/pcaab-500',
        manifest: 'https://iiif.archive.org/iiif/3/pcaab-500/manifest.json',
        start: 0,
        satz: 'Die ganze Studie, 123 Seiten.'),
  ],
  'akten_schrank_kissinger': [
    OriginalWerk(
        titel: 'Ein Telefonat am 6. Oktober 1973, 6:40 Uhr',
        herkunft: 'archive.org, amtliches Dokument',
        url:
            'https://archive.org/details/transcript-of-telephone-conversation-between-secretary-of-state-kissinger-and-th_202310',
        manifest:
            'https://iiif.archive.org/iiif/3/transcript-of-telephone-conversation-between-secretary-of-state-kissinger-and-th_202310/manifest.json',
        start: 0,
        satz:
            'Henry Kissinger weckt den sowjetischen Botschafter: In wenigen Stunden beginne ein Krieg.'),
  ],
  'elitentreffen_bilderberg': [
    OriginalWerk(
        titel: 'Bericht des ersten Bilderberg-Treffens, 1954',
        herkunft: 'archive.org, Konferenzbericht von 1954',
        url:
            'https://archive.org/details/bilderberg-meetings-conference-report-1954',
        manifest:
            'https://iiif.archive.org/iiif/3/bilderberg-meetings-conference-report-1954/manifest.json',
        start: 0,
        satz: '„Streng vertraulich“ steht auf dem Titelblatt vom Mai 1954.'),
  ],
  'akten_schrank_vatikanfinanzen': [
    OriginalWerk(
        titel: 'Das FBI zur Banco Ambrosiano, 2016',
        herkunft: 'archive.org, amtliches Dokument',
        url: 'https://archive.org/details/BancoAmbrosiano',
        manifest:
            'https://iiif.archive.org/iiif/3/BancoAmbrosiano/manifest.json',
        start: 0,
        satz:
            'Nur fünf Seiten. Das Amt antwortet auf eine Anfrage nach seinen Akten.'),
  ],
};
