// What the app stores and where, written down from the code.
//
// Change this text together with the code it describes:
// profile_sync_service, points_service, activity_log_service,
// error_reporting_service, analytics_service, push_notification_manager,
// merkliste, workers/src/cron/scheduled.js (chat) and workers/src/lib/ai.js.

/// Headline and text of each paragraph.
const datenschutzAbsaetze = <(String, String)>[
  (
    'Dein Profil',
    'Dein Profil liegt auf deinem Gerät und auf dem Server der '
        'Weltenbibliothek. Auf dem Server stehen dein Benutzername, dein '
        'Anzeigename, dein Bild und dein Text über dich. Wenn du für die '
        'Berechnungen in Energie deinen vollen Namen, dein Geburtsdatum, '
        'deine Geburtszeit und deinen Geburtsort einträgst, werden diese '
        'Angaben dort auch gespeichert, ebenso dein Geschlecht, falls es im '
        'Profil steht.',
  ),
  (
    'Was andere sehen',
    'Benutzername und Bild sehen andere bei deinen Nachrichten, Beiträgen '
        'und im Livestream. Nachrichten im Chat werden alle sechs Stunden '
        'vom Server gelöscht. Beiträge und Kommentare bleiben stehen, bis '
        'sie gelöscht werden. Ein eigenes Bild, das du im Livestream zeigst, '
        'sehen alle im Livestream. Es wird auf unserem Server gespeichert.',
  ),
  (
    'Private Räume',
    'Einen privaten Raum sehen nur die Menschen, die die Einladung '
        'angenommen haben, und der Haupt-Admin der Weltenbibliothek. Er kann '
        'jeden Raum öffnen, dort mitlesen, in den Livestream kommen und den '
        'Raum löschen. Öffnet er einen Raum, in dem er nicht Mitglied ist, '
        'wird das festgehalten. Nachrichten verschwinden nach sechs Stunden. '
        'Livestreams in privaten Räumen werden nicht aufgezeichnet.',
  ),
  (
    'Punkte und Nachrichten',
    'Der Server merkt sich deine Punkte und Erfolge, welche Artikel du '
        'gelesen hast, wann du zuletzt da warst und eine Kennung deines '
        'Geräts, damit Benachrichtigungen ankommen.',
  ),
  (
    'Fragen und Suche',
    'Wenn du die Bibliothek oder einen Mentor etwas fragst, gehen deine '
        'Worte an unseren Server und von dort an einen Dienst für künstliche '
        'Intelligenz. Werkzeuge wie Wetter, Karten oder Recherche fragen '
        'fremde Quellen im Internet ab. Diese Quellen sehen dann die Anfrage '
        'und meist auch die Internetadresse deines Geräts.',
  ),
  (
    'Technische Meldungen',
    'Beim Start schickt die App eine kurze Meldung ohne deinen Namen. '
        'Dazu speichert der Server zu deinem Konto, welche Version und '
        'welches Update der App bei dir läuft. Das sieht nur die Leitung '
        'der App. '
        'Wenn ein Fehler passiert, schickt sie einen Fehlerbericht, damit '
        'wir ihn beheben können.',
  ),
  (
    'Gemerktes mitnehmen',
    'Nur wenn du zustimmst, liegt eine Kopie deiner gemerkten Sachen, deiner '
        'Lesezeichen, deines Wissenstresors mit deinen Notizen und deiner '
        'Lernkarten bei deinem Konto auf dem Server. So sind sie auf einem '
        'neuen Handy wieder da. Andere Menschen in der App sehen davon '
        'nichts. Die Kopie ist nicht mit einem eigenen Schlüssel gesperrt: '
        'Wer den Server betreut, könnte sie technisch lesen. In „Profil und '
        'Einstellungen“ unter „Gemerktes“ kannst du sie herunterladen und '
        'ausschalten. Beim Ausschalten und beim Löschen deines Kontos wird '
        'sie gelöscht. Ohne deine Zustimmung bleibt alles nur auf deinem '
        'Gerät.',
  ),
  (
    'Nur auf deinem Gerät',
    'Deine letzten Suchen, was du zuletzt gelesen hast, die Wahl deiner '
        'Figur im Livestream, die markierten Einträge in „Heilige Symbole“ '
        'und „Weitere Quellen“ und die Lieblinge innerhalb einzelner '
        'Werkzeuge bleiben auf diesem Gerät. Wenn du die App löschst, sind '
        'sie weg.',
  ),
];
