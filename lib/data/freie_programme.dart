// Free alternatives to well-known programs and web tools (Weltenbibliothek
// 7.0, item 4, instead of AlternativeTo). A checked list instead of a live
// feed: every entry names free software with an open licence (or, where
// marked, a free tool built into this app). Last checked 19.12.2026.

class FreiesProgramm {
  const FreiesProgramm(
      this.name, this.was, this.lizenz, this.geraete, this.url);
  final String name;

  /// One simple sentence what it does better or differently.
  final String was;

  /// Licence in short, e.g. "GPL" (all are open source).
  final String lizenz;

  /// Where it runs, e.g. "Windows, Mac, Linux".
  final String geraete;
  final String url;
}

class ProgrammEintrag {
  const ProgrammEintrag(this.bekannt, this.bereich, this.frei, {this.inApp});

  /// The well-known program or web page people look for.
  final String bekannt;
  final String bereich;
  final List<FreiesProgramm> frei;

  /// Id of a tool in the Materie tool hub that does the same in this app.
  final String? inApp;

  bool passt(String frage) {
    final f = frage.trim().toLowerCase();
    if (f.isEmpty) return true;
    final text = [
      bekannt,
      bereich,
      for (final p in frei) '${p.name} ${p.was}',
    ].join(' ').toLowerCase();
    return f.split(RegExp(r'\s+')).every(text.contains);
  }
}

const kFreieProgramme = <ProgrammEintrag>[
  // Tools of this app first: they need nothing to install.
  ProgrammEintrag('Bezahlschranke bei Artikeln', 'In dieser App', [],
      inApp: 'frei_artikel'),
  ProgrammEintrag('Schattenbibliotheken für Bücher', 'In dieser App', [],
      inApp: 'frei_buecher'),
  ProgrammEintrag('Schattenbibliotheken für Studien', 'In dieser App', [],
      inApp: 'freie_studien'),
  ProgrammEintrag('PDF-Seiten mit fremden Büchern', 'In dieser App', [],
      inApp: 'frei_pdf'),
  ProgrammEintrag('Internet Archive', 'In dieser App', [], inApp: 'archiv'),
  ProgrammEintrag('Open Culture', 'In dieser App', [], inApp: 'hoerbuecher'),
  ProgrammEintrag('JustWatch', 'In dieser App', [], inApp: 'filme'),
  ProgrammEintrag('WolframAlpha', 'In dieser App', [], inApp: 'rechner'),
  ProgrammEintrag('Photopea', 'In dieser App', [], inApp: 'bild_bearbeiten'),
  ProgrammEintrag('Squoosh', 'In dieser App', [], inApp: 'bild_verkleinern'),
  ProgrammEintrag('remove.bg', 'In dieser App', [], inApp: 'freistellen'),
  ProgrammEintrag('Cleanup.pictures', 'In dieser App', [], inApp: 'wegmalen'),
  ProgrammEintrag('Carbon und Ray.so', 'In dieser App', [], inApp: 'code_bild'),
  ProgrammEintrag('Shots.so und Smartmockups', 'In dieser App', [],
      inApp: 'mockup'),
  ProgrammEintrag('Have I Been Pwned', 'In dieser App', [], inApp: 'passwort'),

  ProgrammEintrag('Microsoft Office', 'Büro', [
    FreiesProgramm(
        'LibreOffice',
        'Texte, Tabellen und Präsentationen, öffnet '
            'auch Word- und Excel-Dateien.',
        'MPL',
        'Windows, Mac, Linux',
        'https://de.libreoffice.org'),
    FreiesProgramm(
        'ONLYOFFICE',
        'Sieht aus wie Office und hält das Format '
            'von Word-Dateien sehr genau.',
        'AGPL',
        'Windows, Mac, Linux, Android',
        'https://www.onlyoffice.com/de'),
  ]),
  ProgrammEintrag(
      'Adobe Photoshop',
      'Bilder',
      [
        FreiesProgramm(
            'GIMP',
            'Bildbearbeitung mit Ebenen, Masken und Filtern.',
            'GPL',
            'Windows, Mac, Linux',
            'https://www.gimp.org'),
        FreiesProgramm(
            'Krita',
            'Zum Malen und Zeichnen, mit vielen Pinseln.',
            'GPL',
            'Windows, Mac, Linux, Android-Tablets',
            'https://krita.org/de/'),
      ],
      inApp: 'bild_bearbeiten'),
  ProgrammEintrag('Adobe Lightroom', 'Bilder', [
    FreiesProgramm(
        'darktable',
        'Entwickelt Fotos aus dem RAW-Format der '
            'Kamera, ohne das Original zu ändern.',
        'GPL',
        'Windows, Mac, Linux',
        'https://www.darktable.org'),
    FreiesProgramm(
        'RawTherapee',
        'Ebenfalls für RAW-Fotos, sehr genaue '
            'Farbsteuerung.',
        'GPL',
        'Windows, Mac, Linux',
        'https://www.rawtherapee.com'),
  ]),
  ProgrammEintrag('Adobe Illustrator', 'Grafik', [
    FreiesProgramm(
        'Inkscape',
        'Zeichnet Logos und Grafiken als Vektoren '
            '(SVG), die beim Vergrößern scharf bleiben.',
        'GPL',
        'Windows, Mac, Linux',
        'https://inkscape.org/de/'),
  ]),
  ProgrammEintrag('Figma und Canva', 'Grafik', [
    FreiesProgramm(
        'Penpot',
        'Gestalten von Webseiten und Apps im Browser, '
            'auch gemeinsam.',
        'MPL',
        'Browser, eigener Server möglich',
        'https://penpot.app'),
  ]),
  ProgrammEintrag('Adobe InDesign', 'Grafik', [
    FreiesProgramm(
        'Scribus',
        'Setzt Zeitungen, Flyer und Bücher für den '
            'Druck.',
        'GPL',
        'Windows, Mac, Linux',
        'https://www.scribus.net'),
  ]),
  ProgrammEintrag('Adobe Premiere', 'Video', [
    FreiesProgramm('Kdenlive', 'Videoschnitt mit vielen Spuren und Effekten.',
        'GPL', 'Windows, Mac, Linux', 'https://kdenlive.org/de/'),
    FreiesProgramm(
        'Shotcut',
        'Einfacher Videoschnitt, kann fast jedes '
            'Format.',
        'GPL',
        'Windows, Mac, Linux',
        'https://shotcut.org'),
  ]),
  ProgrammEintrag('Camtasia', 'Video', [
    FreiesProgramm('OBS Studio', 'Nimmt den Bildschirm auf und sendet live.',
        'GPL', 'Windows, Mac, Linux', 'https://obsproject.com/de'),
  ]),
  ProgrammEintrag('Adobe Audition', 'Ton', [
    FreiesProgramm(
        'Audacity',
        'Nimmt Ton auf, schneidet ihn und entfernt '
            'Rauschen.',
        'GPL',
        'Windows, Mac, Linux',
        'https://www.audacityteam.org'),
    FreiesProgramm('Ardour', 'Ein ganzes Tonstudio mit Mischpult.', 'GPL',
        'Windows, Mac, Linux', 'https://ardour.org'),
  ]),
  ProgrammEintrag('FL Studio und Ableton', 'Ton', [
    FreiesProgramm(
        'LMMS',
        'Musik am Computer bauen, mit Klangerzeugern und '
            'Schlagzeug.',
        'GPL',
        'Windows, Mac, Linux',
        'https://lmms.io'),
  ]),
  ProgrammEintrag('Maya, 3ds Max und Cinema 4D', '3D', [
    FreiesProgramm(
        'Blender',
        'Modellieren, Animieren und fotoechtes '
            'Rendern.',
        'GPL',
        'Windows, Mac, Linux',
        'https://www.blender.org'),
  ]),
  ProgrammEintrag('AutoCAD und SketchUp', '3D', [
    FreiesProgramm('FreeCAD', 'Bauteile und Gebäude genau konstruieren.',
        'LGPL', 'Windows, Mac, Linux', 'https://www.freecad.org'),
    FreiesProgramm('LibreCAD', 'Technische Zeichnungen in 2D.', 'GPL',
        'Windows, Mac, Linux', 'https://librecad.org'),
    FreiesProgramm('Sweet Home 3D', 'Wohnung einrichten und in 3D ansehen.',
        'GPL', 'Windows, Mac, Linux', 'https://www.sweethome3d.com/de/'),
  ]),
  ProgrammEintrag('Google Chrome', 'Internet', [
    FreiesProgramm(
        'Firefox',
        'Browser einer gemeinnützigen Stiftung, '
            'Schutz vor Verfolgung eingebaut.',
        'MPL',
        'Alle Geräte',
        'https://www.mozilla.org/de/firefox/'),
  ]),
  ProgrammEintrag('Microsoft Outlook', 'Internet', [
    FreiesProgramm('Thunderbird', 'E-Mail, Kalender und Adressbuch.', 'MPL',
        'Windows, Mac, Linux, Android', 'https://www.thunderbird.net/de/'),
  ]),
  ProgrammEintrag('WhatsApp', 'Gespräche', [
    FreiesProgramm(
        'Signal',
        'Nachrichten und Anrufe, durchgehend '
            'verschlüsselt, gemeinnützig.',
        'AGPL',
        'Android, iPhone, Computer',
        'https://signal.org/de/'),
    FreiesProgramm(
        'Element',
        'Chat im offenen Matrix-Netz, auch mit '
            'eigenem Server.',
        'AGPL',
        'Alle Geräte',
        'https://element.io'),
  ]),
  ProgrammEintrag('Zoom und Teams', 'Gespräche', [
    FreiesProgramm('Jitsi Meet', 'Videotreffen im Browser, ohne Konto.',
        'Apache', 'Browser, Android, iPhone', 'https://jitsi.org/jitsi-meet/'),
    FreiesProgramm(
        'BigBlueButton',
        'Online-Unterricht mit Tafel und '
            'Gruppenräumen.',
        'LGPL',
        'Browser',
        'https://bigbluebutton.org'),
  ]),
  ProgrammEintrag('Dropbox und Google Drive', 'Daten', [
    FreiesProgramm(
        'Nextcloud',
        'Eigene Cloud für Dateien, Kalender und '
            'Kontakte.',
        'AGPL',
        'Alle Geräte, eigener Server',
        'https://nextcloud.com/de/'),
    FreiesProgramm(
        'Syncthing',
        'Hält Ordner zwischen Geräten gleich, ganz '
            'ohne Cloud.',
        'MPL',
        'Windows, Mac, Linux, Android',
        'https://syncthing.net'),
  ]),
  ProgrammEintrag('Google Fotos', 'Daten', [
    FreiesProgramm(
        'Immich',
        'Fotos vom Handy automatisch auf den eigenen '
            'Server sichern.',
        'AGPL',
        'Android, iPhone, eigener Server',
        'https://immich.app'),
  ]),
  ProgrammEintrag('Google Maps', 'Unterwegs', [
    FreiesProgramm(
        'Organic Maps',
        'Karten ohne Netz, ohne Werbung, ohne '
            'Verfolgung.',
        'Apache',
        'Android, iPhone',
        'https://organicmaps.app'),
    FreiesProgramm('OsmAnd', 'Wander- und Radkarten aus OpenStreetMap.', 'GPL',
        'Android, iPhone', 'https://osmand.net'),
  ]),
  ProgrammEintrag(
      'LastPass und 1Password',
      'Sicherheit',
      [
        FreiesProgramm(
            'Bitwarden',
            'Passwörter sicher speichern und auf allen '
                'Geräten nutzen.',
            'GPL',
            'Alle Geräte',
            'https://bitwarden.com/de-de/'),
        FreiesProgramm(
            'KeePassXC',
            'Passwort-Tresor als Datei auf dem eigenen '
                'Rechner.',
            'GPL',
            'Windows, Mac, Linux',
            'https://keepassxc.org'),
      ],
      inApp: 'passwort'),
  ProgrammEintrag('Google Authenticator', 'Sicherheit', [
    FreiesProgramm(
        'Aegis',
        'Codes für die Anmeldung in zwei Schritten, mit '
            'verschlüsselter Sicherung.',
        'GPL',
        'Android',
        'https://getaegis.app'),
  ]),
  ProgrammEintrag('TeamViewer', 'Hilfe aus der Ferne', [
    FreiesProgramm(
        'RustDesk',
        'Fernsteuerung eines anderen Rechners, auch '
            'mit eigenem Server.',
        'AGPL',
        'Windows, Mac, Linux, Android',
        'https://rustdesk.com/de/'),
  ]),
  ProgrammEintrag('Evernote und Notion', 'Notizen', [
    FreiesProgramm(
        'Joplin',
        'Notizen mit Ordnern und Suche, verschlüsselt '
            'abgleichbar.',
        'AGPL',
        'Alle Geräte',
        'https://joplinapp.org'),
    FreiesProgramm('Logseq', 'Gedanken verknüpfen wie in einem eigenen Wiki.',
        'AGPL', 'Windows, Mac, Linux, Android', 'https://logseq.com'),
  ]),
  ProgrammEintrag('Grammarly', 'Schreiben', [
    FreiesProgramm(
        'LanguageTool',
        'Prüft Rechtschreibung und Grammatik, auch '
            'auf Deutsch.',
        'LGPL',
        'Browser, Office, eigener Server',
        'https://languagetool.org/de'),
  ]),
  ProgrammEintrag('EndNote und Mendeley', 'Schreiben', [
    FreiesProgramm(
        'Zotero',
        'Sammelt Quellen und setzt Literaturangaben '
            'automatisch.',
        'AGPL',
        'Windows, Mac, Linux, Browser',
        'https://www.zotero.org'),
  ]),
  ProgrammEintrag('Adobe Acrobat', 'Dokumente', [
    FreiesProgramm('Okular', 'Liest PDFs und lässt Notizen hineinschreiben.',
        'GPL', 'Windows, Linux, Android', 'https://okular.kde.org/de/'),
    FreiesProgramm(
        'PDF Arranger',
        'Seiten von PDFs sortieren, drehen und '
            'zusammenfügen.',
        'GPL',
        'Windows, Linux',
        'https://github.com/pdfarranger/pdfarranger'),
  ]),
  ProgrammEintrag('WinRAR und WinZip', 'Dokumente', [
    FreiesProgramm('7-Zip', 'Packt und entpackt fast jedes Archiv.', 'LGPL',
        'Windows', 'https://www.7-zip.org'),
    FreiesProgramm('PeaZip', 'Wie 7-Zip, mit einfacher Oberfläche.', 'LGPL',
        'Windows, Linux, Mac', 'https://peazip.github.io'),
  ]),
  ProgrammEintrag(
      'Visual Studio Code',
      'Programmieren',
      [
        FreiesProgramm(
            'VSCodium',
            'Derselbe Editor ohne Datensammlung von '
                'Microsoft.',
            'MIT',
            'Windows, Mac, Linux',
            'https://vscodium.com'),
      ],
      inApp: 'code_bild'),
  ProgrammEintrag('Windows', 'Betriebssystem', [
    FreiesProgramm(
        'Linux Mint',
        'Ähnelt Windows, läuft auch auf älteren '
            'Rechnern flott.',
        'GPL',
        'PC',
        'https://linuxmint.com'),
    FreiesProgramm('Ubuntu', 'Weit verbreitet, mit großer Hilfe-Gemeinschaft.',
        'GPL', 'PC', 'https://ubuntu.com'),
  ]),
];
