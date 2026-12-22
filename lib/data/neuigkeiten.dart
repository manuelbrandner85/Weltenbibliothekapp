// What is new, written for readers: one entry per update, newest first.
//
// The newest entry is shown once after the update has been installed, and
// the patch workflow sends it along with the "Update bereit" note
// (tools/updates/news_line.py reads the JSON below). Write it plainly:
// what it is, where to find it. No technical words.

import 'dart:convert';

const neuigkeitenJson = r'''
{
  "updates": [
    {
      "id": "2026-12-23-02",
      "titel": "Telegram-Kanäle durchsuchen",
      "items": [
        {
          "titel": "Alle Kanäle durchsuchen",
          "was": "Du kannst jetzt alle Beiträge unserer Telegram-Kanäle durchsuchen, mit einem Wort oder einem Thema wie #Hochkulturen. Ein Tipp öffnet den Beitrag in Telegram.",
          "wo": "Startseite, Unsere Telegram-Kanäle",
          "foto": "intro_neu"
        },
        {
          "titel": "Alle Kanäle mit einem Tipp",
          "was": "Ein Knopf legt alle Kanäle der Weltenbibliothek als eigenen Ordner in deinem Telegram an. Neu in der Liste: Podcast, Info und Verzeichnis.",
          "wo": "Startseite, Unsere Telegram-Kanäle",
          "foto": "intro_neu"
        }
      ]
    },
    {
      "id": "2026-12-23-01",
      "titel": "Version 5.84.0",
      "items": [
        {
          "titel": "Zwanzig Mantras mit Stimme",
          "was": "Die zwanzig Mantras, die bisher nur die Handystimme las, spricht jetzt eine echte Stimme vor, von Om Dum bis Namu Myoho Renge Kyo.",
          "wo": "Energie, Spirit, Mantra-Praxis",
          "foto": "intro_neu"
        }
      ]
    },
    {
      "id": "2026-12-22-03",
      "titel": "Spirit persönlicher",
      "items": [
        {
          "titel": "Mein Spirit-Tag",
          "was": "Oben in Spirit steht jetzt dein Tag auf einen Blick: Mond, Planetenstunde, dein stärkster Transit, Biorhythmus, Tageskarte und Tageszahl, dazu ein Satz, was das für dich heißt.",
          "wo": "Energie, Spirit, ganz oben",
          "foto": "intro_neu"
        },
        {
          "titel": "Deine Praxis und Erinnerungen",
          "was": "Die App zählt deine Übungen, zeigt Minuten je Woche und was dir guttut. Erinnerungen an Neumond, Vollmond, gute Tage und mehr schaltest du einzeln ein.",
          "wo": "Energie, Spirit, Deine Praxis und Erinnerungen",
          "foto": "intro_halle"
        },
        {
          "titel": "Klarer und ohne Doppeltes",
          "was": "Werkzeuge, die dasselbe taten, sind zusammengelegt. Ein Tagebuch sammelt alle Ergebnisse, Fachwörter werden beim Antippen erklärt, und viele Rechner sagen jetzt in Worten statt Prozent, was sie meinen.",
          "wo": "Energie, Spirit",
          "foto": "intro_neu"
        }
      ]
    },
    {
      "id": "2026-12-22-02",
      "titel": "Version 5.83.0",
      "items": [
        {
          "titel": "Freunde an einem Ort",
          "was": "Chats, Anrufe, Freunde und Anfragen findest du jetzt in einem Bereich mit vier Reitern. Die Zahlen zeigen, wo etwas Neues wartet.",
          "wo": "Startseite, Kachel Freunde",
          "foto": "intro_neu"
        },
        {
          "titel": "Code direkt scannen",
          "was": "Den Freunde-Code einer anderen Person scannst du jetzt in der App. Halte die Kamera darauf, und ihr Profil öffnet sich.",
          "wo": "Freunde, Freunde finden, Code scannen",
          "foto": "intro_halle"
        },
        {
          "titel": "Dein Klingelton",
          "was": "Wähle, wie es bei Anrufen klingelt: Glocke, Harfe, Kristall, Sanft, der vertraute Ton der Weltenbibliothek oder der Ton deines Handys. Jeden kannst du vorher anhören.",
          "wo": "Freunde, Zahnrad oben, Klingelton",
          "foto": "materie_telefon"
        }
      ]
    },
    {
      "id": "2026-12-22-01",
      "titel": "Alles am richtigen Platz",
      "items": [
        {
          "titel": "Vier Welten, vier Fragen",
          "was": "Materie: Was ist wirklich geschehen? Vorhang: Wer lenkt im Verborgenen? Ursprung: Woher kommt alles? Energie: Was übst du selbst? Akten, Artikel, Karten und Videos sind danach neu sortiert.",
          "wo": "In allen vier Welten",
          "foto": "intro_halle"
        },
        {
          "titel": "Alte Kulturen und Bewusstsein",
          "was": "Zeitleiste, alte Texte, vergessenes Wissen und versunkene Welten liegen jetzt an einem Ort. Daneben die Versuche mit dem Geist.",
          "wo": "Ursprung, Start",
          "foto": "ursprung_zeitleiste"
        },
        {
          "titel": "Spirit mit klaren Gruppen",
          "was": "Heilung, Rituale, Orte und Reisen: So findest du dein Werkzeug schneller. Atemübungen und Schattenarbeit gehören jetzt auch zur Energie. Was du gespeichert hast, bleibt.",
          "wo": "Energie, Start",
          "foto": "ursprung_atem"
        }
      ]
    },
    {
      "id": "2026-12-21-04",
      "titel": "Neue Akten",
      "items": [
        {
          "titel": "Erst geleugnet, dann bestätigt",
          "was": "21 Fälle, die Regierungen und Firmen abstritten und später selbst zugaben. Mit Datum, Papieren und Bildern.",
          "wo": "Materie, Akten",
          "foto": "materie_faelle"
        },
        {
          "titel": "Schattenregierung und Eliten-Treffen",
          "was": "Gladio, Bilderberg, Bohemian Grove und die Netze im Hintergrund. Dazu die Gedankenkontrolle.",
          "wo": "Vorhang, Akten",
          "foto": "vorhang_lobby"
        },
        {
          "titel": "Mondlandung, UFO-Bergungen, Geheimtechnik",
          "was": "Was Zeugen erzählen, was in den Akten steht und welche Fragen offen sind. Verbotene Archäologie findest du im Ursprung.",
          "wo": "Materie, Akten",
          "foto": "materie_fluege"
        }
      ]
    },
    {
      "id": "2026-12-21-03",
      "titel": "24 neue Werkzeuge in der Welt Energie",
      "items": [
        {
          "titel": "Sternenhimmel, Pilgerwege, Lichtkreis",
          "was": "Halte dein Handy zum Himmel und sieh, was dort steht. Geh von zu Hause aus den Jakobsweg. Zünde ein Licht an, das alle auf der Erde leuchten sehen.",
          "wo": "Energie, Spirit",
          "foto": "ursprung_sterne"
        },
        {
          "titel": "Für Körper und Ruhe",
          "was": "Qigong, Reiki, Druckpunkte, Atem mit Pulsmessung, Ayurveda, Klartraum-Schule und lange Geschichten zum Einschlafen.",
          "wo": "Energie, Spirit",
          "foto": "ursprung_atem"
        },
        {
          "titel": "Verborgenes Wissen und Rituale",
          "was": "14 Mystiker, dein Altar, Räuchern, Sigillen und Lenormand-Karten.",
          "wo": "Energie, Spirit",
          "foto": "ursprung_gateway"
        }
      ]
    },
    {
      "id": "2026-12-21-02",
      "titel": "Freunde und Direktnachrichten",
      "items": [
        {
          "titel": "Freunden direkt schreiben",
          "was": "Füge Freunde hinzu und schreib ihnen allein oder in einer eigenen Gruppe. Mit Sprachnachrichten, Bildern, Häkchen und Anruf aus dem Gespräch.",
          "wo": "Startseite, Freunde",
          "foto": "materie_telefon"
        },
        {
          "titel": "Du bestimmst, wer dich erreicht",
          "was": "Lege fest, wer dir schreiben und dich anrufen darf: alle, nur Freunde oder niemand. Die Online-Anzeige lässt sich abschalten.",
          "wo": "Startseite, Freunde",
          "foto": "intro_halle"
        },
        {
          "titel": "Repariert",
          "was": "Tippgeräusche, Bildanalyse und die Prüfung von Krypto-Adressen gehen wieder. Tote Links führen jetzt zu Seiten, die es gibt.",
          "wo": "In der ganzen App",
          "foto": "materie_recherche"
        }
      ]
    },
    {
      "id": "2026-12-21-01",
      "titel": "Tiefer graben",
      "items": [
        {
          "titel": "Zeichen im Original",
          "was": "Verbotene Zeichen jetzt auch als klare Zeichnung, neu dazu Hamas und PKK. Immer mit Herkunft, Bedeutung und Verbot.",
          "wo": "Vorhang, Symbole, Politische und verbotene Zeichen",
          "foto": "vorhang_symbole"
        },
        {
          "titel": "Pflanzen der Visionen",
          "was": "Ayahuasca, Peyote, Iboga und sechs weitere: Geschichte, Rituale, Wirkung, Gefahren und was in Deutschland erlaubt ist.",
          "wo": "Ursprung, Heilkunde, Pflanzen der Visionen",
          "foto": "ursprung_heilkunde"
        },
        {
          "titel": "28 Türen ins Darknet",
          "was": "Dreizehn neue geprüfte Seiten, darunter sichere Briefkästen für Hinweise an Spiegel, SZ, Guardian und New York Times.",
          "wo": "Materie, Start, Darknet und Deep Web",
          "foto": "materie_seekabel"
        },
        {
          "titel": "Gesperrte Bücher ausleihen",
          "was": "Geschützte Bücher wie Bernays' Propaganda leihst du direkt beim Internet Archive aus. Gelöschte Videos öffnen als Archiv-Kopie, dazu Suche auf Odysee, Rumble und BitChute.",
          "wo": "Materie, Bibliothek und Mediathek",
          "foto": "materie_lesezeichen"
        }
      ]
    },
    {
      "id": "2026-12-20-12",
      "titel": "Version 5.82.0",
      "items": [
        {
          "titel": "Darknet direkt in der App",
          "was": "Die geprüften Darknet-Adressen öffnen sich jetzt in einem eigenen Fenster der App. Du brauchst kein zweites Programm mehr.",
          "wo": "Materie, Start, Darknet und Deep Web",
          "foto": "materie_seekabel"
        },
        {
          "titel": "Anrufe in Ruhe",
          "was": "Anrufe klingeln mit dem eigenen Ton der Weltenbibliothek und blockieren Telefon, WhatsApp und Lautstärke nicht mehr.",
          "wo": "Überall, sobald dich jemand anruft",
          "foto": "materie_telefon"
        }
      ]
    },
    {
      "id": "2026-12-20-11",
      "titel": "Energie und Ursprung: verborgen und vergessen",
      "items": [
        {
          "titel": "Verborgene Lehren",
          "was": "Alte Geheimschriften Zeile für Zeile, der Gang durch Eleusis, dein Traum in vier alten Traumbüchern und ein echter Blindtest zur Fernwahrnehmung.",
          "wo": "Energie, Start, Verborgene Lehren",
          "foto": "ursprung_gateway"
        },
        {
          "titel": "Vergessenes Wissen",
          "was": "Lies verbotene Bücher, entziffere 4000 Jahre alte Keilschrift, dreh das Getriebe von Antikythera und höre Stimmen fast verschwundener Sprachen.",
          "wo": "Ursprung, Start, Vergessenes Wissen",
          "foto": "ursprung_entdecken"
        },
        {
          "titel": "Versunkene Zeiten",
          "was": "Schieb die Küste durch 20.000 Jahre und sieh den Sternenhimmel über Gizeh oder Stonehenge, wie er damals war.",
          "wo": "Ursprung, Start, Versunkene Zeiten",
          "foto": "ursprung_sterne"
        }
      ]
    },
    {
      "id": "2026-12-20-10",
      "titel": "Vorhang: geheime Schriften",
      "items": [
        {
          "titel": "Geheime Schriften",
          "was": "Blättere im Voynich-Manuskript, knacke Kryptos und schicke Freunden Nachrichten in Geheimschrift, zum Beispiel mit der Freimaurer-Chiffre.",
          "wo": "Vorhang, Start, Geheime Schriften",
          "foto": "vorhang_symbole"
        },
        {
          "titel": "Selbst durchschauen",
          "was": "Finde Verstecktes in elf berühmten Gemälden, probiere fünf App-Tricks gefahrlos aus und teste, ob unterschwellige Bilder bei dir wirken.",
          "wo": "Vorhang, Start, Selbst durchschauen",
          "foto": "vorhang_detektor"
        },
        {
          "titel": "Originale der Geheimbünde",
          "was": "Lies die beschlagnahmten Papiere der Illuminaten und die Schriften der Rosenkreuzer. Dazu Protokolle aus Spukhäusern und Séancen.",
          "wo": "Vorhang, Akten und Übernatürliches",
          "foto": "vorhang_leaks"
        }
      ]
    },
    {
      "id": "2026-12-20-9",
      "titel": "Verborgene Akten und Darknet",
      "items": [
        {
          "titel": "Verborgene Akten",
          "was": "Sieh, was unter der Schwärzung stand, hör die Nixon-Bänder und vergleiche geheime Orte früher und heute. Die Originale öffnen sich direkt in der App.",
          "wo": "Materie, Start, Verborgene Akten",
          "foto": "intro_halle"
        },
        {
          "titel": "Darknet und Deep Web",
          "was": "Originale aus den Ermittlungen zu Silk Road und AlphaBay, die Rätsel von Cicada 3301 und fünfzehn geprüfte Türen ins Tor-Netz.",
          "wo": "Materie, Start, Darknet und Deep Web",
          "foto": "intro_halle"
        },
        {
          "titel": "Die versiegelte Akte",
          "was": "Jede Woche ein echter, wenig bekannter Fall. Löse das Rätsel, dann bricht das Siegel und du bekommst 30 Punkte.",
          "wo": "Heute, in jeder Welt",
          "foto": "intro_halle"
        },
        {
          "titel": "Eine Ebene tiefer",
          "was": "Unter Artikeln und Akten führt ein Knopf Stufe für Stufe bis zum Original. Die KI erklärt dir die Seite, die du gerade liest.",
          "wo": "Unter Wissens-Artikeln und Akten",
          "foto": "intro_halle"
        }
      ]
    },
    {
      "id": "2026-12-20-8",
      "titel": "Ton und Chat repariert",
      "items": [
        {
          "titel": "Ihr hört euch wieder",
          "was": "Sprachnachrichten von anderen lassen sich abspielen. Im Livestream holt die App den Ton von selbst zurück, wenn dein Handy ihn verliert.",
          "wo": "Chat und Livestream in jeder Welt",
          "foto": "intro_halle"
        },
        {
          "titel": "Nachrichten behalten ihren Platz",
          "was": "Auf kleinen Handys und mit großer Schrift verdecken die Felder oben keine Nachrichten mehr. Antworten und Erwähnungen kommen zuverlässig an.",
          "wo": "Chat in jeder Welt",
          "foto": "intro_halle"
        }
      ]
    },
    {
      "id": "2026-12-20-7",
      "titel": "Live: alles auf einen Blick",
      "items": [
        {
          "titel": "Nur noch fünf Knöpfe",
          "was": "Unten stehen Mikrofon, Kamera, Chat, Mehr und Auflegen. Alles andere liegt sortiert unter „Mehr“, und was du zuletzt benutzt hast, steht dort oben.",
          "wo": "In jedem Live",
          "foto": "intro_halle"
        },
        {
          "titel": "Live starten bleibt sichtbar",
          "was": "Auch während du schreibst, kannst du ein Live starten oder beitreten.",
          "wo": "Im Chat jeder Welt",
          "foto": "intro_halle"
        },
        {
          "titel": "Bilder im Symbol-Lexikon",
          "was": "Politische und verbotene Zeichen haben jetzt historische Fotos mit Erklärung.",
          "wo": "Vorhang, Symbol-Lexikon",
          "foto": "intro_halle"
        }
      ]
    },
    {
      "id": "2026-12-20-6",
      "titel": "Ein Konto, ein Profil",
      "items": [
        {
          "titel": "Anrufe landen beim richtigen Profil",
          "was": "Wer sein Konto auf einem neuen Handy weiter nutzt, steht nur noch einmal in der Liste und kann Anrufe wieder annehmen.",
          "wo": "Anrufe und dein Profil",
          "foto": "intro_halle"
        }
      ]
    },
    {
      "id": "2026-12-20-5",
      "titel": "Anrufe annehmen klappt wieder",
      "items": [
        {
          "titel": "Annehmen verbindet",
          "was": "Auch wenn die App lange zu war oder erst starten muss, kommst du nach dem Annehmen ins Gespräch. Klappt es einmal nicht, steht der Grund länger da.",
          "wo": "Überall, sobald dich jemand anruft",
          "foto": "intro_halle"
        }
      ]
    },
    {
      "id": "2026-12-20-4",
      "titel": "Chat: Nachrichten sind sofort da",
      "items": [
        {
          "titel": "Gesendet heißt gleich zu sehen",
          "was": "Deine Nachricht steht sofort im Chat, auch bei offener Tastatur. Nachrichten von anderen kommen an, ohne dass du den Raum verlassen musst.",
          "wo": "Chat in jeder Welt und private Räume",
          "foto": "intro_halle"
        }
      ]
    },
    {
      "id": "2026-12-20-3",
      "titel": "Anrufen klingt jetzt nach Weltenbibliothek",
      "items": [
        {
          "titel": "Eigener Warteton",
          "was": "Wenn du jemanden anrufst, hörst du eine ruhige Melodie, bis die Person rangeht.",
          "wo": "Profil einer Person › Anrufen",
          "foto": "intro_halle"
        },
        {
          "titel": "Nach dem Anruf ist dein Handy wieder frei",
          "was": "Sprachnachrichten in anderen Apps, normale Telefonate und die Lautstärketasten gehen nach einem Anruf wieder sofort.",
          "wo": "Bei jedem Anruf, von allein",
          "foto": "intro_halle"
        }
      ]
    },
    {
      "id": "2026-12-20-2",
      "titel": "Blockieren, Gilden und fünf neue Spirit-Seiten",
      "items": [
        {
          "titel": "Du entscheidest, wen du siehst",
          "was": "Blockierte Personen verschwinden überall: im Chat, bei Beiträgen, Kommentaren, Anrufen und Einladungen. Eigene Kommentare kannst du löschen, fremde melden. Du erfährst, was aus deiner Meldung wurde.",
          "wo": "Community in jeder Welt, Menü mit den drei Punkten",
          "foto": "intro_halle"
        },
        {
          "titel": "Gilden und private Räume",
          "was": "Gründe eine Gilde oder tritt einer bei und schafft Aufgaben zusammen. Private Räume haben jetzt einen eigenen Reiter.",
          "wo": "Community › Privat und Gilden",
          "foto": "ursprung_entdecken"
        },
        {
          "titel": "Fünf neue Spirit-Seiten",
          "was": "Dein Jahresherrscher, deine Tarot-Geburtskarte, das Buchorakel, Neumond-Wünsche und Meine Menschen: Geburtsdaten nur noch einmal eintragen.",
          "wo": "Energie › Spirit",
          "foto": "intro_halle"
        },
        {
          "titel": "Werkzeuge nach deiner Frage",
          "was": "Zum Beispiel „Ist dieses Bild echt?“. Dazu Aussichten aus echten Erdbeben- und Sonnendaten und ein Macht-Netz mit Quellen.",
          "wo": "Materie › Werkzeuge",
          "foto": "materie_spurensuche"
        },
        {
          "titel": "Alles Gespeicherte zieht mit um",
          "was": "Merkliste, Tresor und Lernkarten kommen mit auf ein neues Handy. Alles Gespeicherte steht an einem Ort, und du siehst, was noch auf Internet wartet.",
          "wo": "Profil und Gespeichert",
          "foto": "materie_lesezeichen"
        }
      ]
    },
    {
      "id": "2026-12-20",
      "titel": "Sechzehn neue Berechnungen und viele Verbesserungen",
      "items": [
        {
          "titel": "Sechzehn neue Berechnungen",
          "was": "Dein chinesisches Tierzeichen, dein Maya-Tag, dein Mondhaus, dein Jahreshoroskop, deine Feng-Shui-Richtungen, gute Tage für dein Vorhaben und mehr. Immer mit einer Sache, die du heute tun kannst.",
          "wo": "Energie › Spirit › Geburtshoroskop, Numerologie, Planeten und Mondkalender",
          "foto": "intro_halle"
        },
        {
          "titel": "Nichts geht mehr verloren",
          "was": "Notizen, Prüfungen und angefangene Texte bleiben erhalten, auch ohne Internet. Dein Tagebuch zeigt jetzt die Einträge aus allen Spirit-Werkzeugen.",
          "wo": "In allen Welten",
          "foto": "materie_lesezeichen"
        },
        {
          "titel": "Leichter zurück",
          "was": "„Zurück“ führt jetzt erst zur Startseite der Welt, statt sie gleich zu verlassen.",
          "wo": "In allen Welten",
          "foto": "ursprung_entdecken"
        }
      ]
    },
    {
      "id": "2026-12-19",
      "titel": "Neue Karten, Wissensräume und ein neuer Chat",
      "items": [
        {
          "titel": "Weltkarten mit über 400 Orten",
          "was": "Jeder Ort hat ein Foto, viele ein Video, eine Zeitleiste und Verbindungen. Dazu ein Zeitregler, Touren zum Anhören und „In meiner Nähe“.",
          "wo": "Karte in jeder Welt",
          "foto": "ursprung_entdecken"
        },
        {
          "titel": "Mein Wissen",
          "was": "Dein Weg durch die vier Welten, Vorschläge mit Begründung, Zeitreise, Forschungsräume und ein Wissenstresor. Was du liest, bleibt auf deinem Handy.",
          "wo": "Startseite › Mein Wissen",
          "foto": "materie_lesezeichen"
        },
        {
          "titel": "Wissensräume",
          "was": "Ein Thema durch alle vier Welten, das Geschichtsbuch, Symbol-DNA und das Wahrheitslabor zum Prüfen von Behauptungen.",
          "wo": "Wissen › Wissensräume",
          "foto": "materie_recherche"
        },
        {
          "titel": "Neuer Chat und neues Live",
          "was": "Jede Welt hat ihren eigenen Chat-Look, dazu private Räume nur mit Einladung. Im Live gibt es die Kreisbühne, Talkshow mit Gästen und eine gemeinsame Tafel.",
          "wo": "Chat und Live in jeder Welt",
          "foto": "intro_halle"
        },
        {
          "titel": "Freie Werkzeuge",
          "was": "Bücher und Artikel frei lesen, Bilder bearbeiten, Rechner, Mockups und 45 kostenlose Programme.",
          "wo": "Materie › Werkzeuge",
          "foto": "materie_spurensuche"
        }
      ]
    },
    {
      "id": "2026-12-16",
      "titel": "Elf Götter sprechen, Mantras zum Anhören",
      "items": [
        {
          "titel": "Elf Götter mit eigener Stimme",
          "was": "Inanna, Schamasch, Marduk, Tiamat, Anubis, Horus, Loki, Vishnu, Krishna, Mithras und Tezcatlipoca sprechen jetzt zu dir. Die Stimmen sind erfunden und mit KI erzeugt.",
          "wo": "Energie › Spirit › Götter-Dialog",
          "foto": "intro_halle"
        },
        {
          "titel": "Mantras anhören",
          "was": "Bei zwölf Mantras hörst du, wie man sie ausspricht, von Om bis Gayatri.",
          "wo": "Energie › Spirit › Mantra-Guide",
          "foto": "ursprung_gateway"
        }
      ]
    },
    {
      "id": "2026-12-15",
      "titel": "Heilkunde, Mudras und neue Meditationen",
      "items": [
        {
          "titel": "Heilkunde",
          "was": "80 Heilpflanzen mit Foto und ihren giftigen Doppelgängern, Hausmittel für 22 Beschwerden und die Heilkunst der Völker. Dazu ein Tagesplan, deine Hausapotheke und neue Studien.",
          "wo": "Ursprung › Start › Heilkunde",
          "foto": "ursprung_heilkunde",
          "ziel": "heilkunde"
        },
        {
          "titel": "Mudras",
          "was": "Handhaltungen mit Fotos echter Hände und alter Figuren. Du liest, woher jede kommt und wie du sie machst.",
          "wo": "Energie › Spirit › Mudras",
          "foto": "ursprung_uebungen",
          "ziel": "mudras"
        },
        {
          "titel": "Zwölf neue Meditationen",
          "was": "Jetzt gibt es 17 gesprochene Meditationen, jede mit eigenem Foto.",
          "wo": "Energie › Spirit",
          "foto": "ursprung_gateway"
        },
        {
          "titel": "Lernreihen neu geschrieben",
          "was": "308 Lektionen in 17 Reihen, jede mit einer kleinen Übung für den Tag.",
          "wo": "Energie › Spirit › Lernreihen",
          "foto": "ursprung_lernen"
        },
        {
          "titel": "Bücher ohne Lesefehler",
          "was": "Viele alte Bücher waren beim Einlesen voller Fehler. 30 davon sind jetzt sauber und in heutiger Schreibung, auch beim gemeinsamen Lesen im Livestream.",
          "wo": "Reiter Wissen in jeder Welt",
          "foto": "materie_lesezeichen"
        },
        {
          "titel": "Alte Tafeln im Original",
          "was": "Kabbala, Hermetik, Klang und Geometrie zeigen jetzt die echten alten Bilder. Die Suche findet außerdem auch Versuche, Gespräche und Zeichen der Körpersprache.",
          "wo": "Energie › Spirit und Lupe oben in jeder Welt",
          "foto": "intro_halle"
        }
      ]
    },
    {
      "id": "2026-12-14",
      "titel": "Neue Karten, alte Originale und Versuche zum Mitmachen",
      "items": [
        {
          "titel": "Vier neue Weltkarten",
          "was": "Jeder Ort hat einen verständlichen Text, Quellen und fast immer ein echtes Bild. Passende Akten und derselbe Ort auf den anderen Karten sind nur einen Tipp entfernt.",
          "wo": "Reiter Karte in jeder Welt",
          "foto": "ursprung_sterne"
        },
        {
          "titel": "Tarot, I-Ging und Runen im Original",
          "was": "Die 78 alten Tarotkarten, Richard Wilhelms ganzer I-Ging-Text und echte Runensteine. Dazu 42 Götter mit Sage und Stammbaum, Enneagramm, Ikigai und Handlinien.",
          "wo": "Energie › Spirit",
          "foto": "intro_halle"
        },
        {
          "titel": "Berühmte Versuche zum Mitmachen",
          "was": "Wie weit wärst du gegangen? Milgram, Asch und andere Versuche zum Durchspielen, mit den echten Zahlen und der späteren Kritik. Dazu Fotos, in denen du die Fälschung suchst.",
          "wo": "Vorhang › Recherche",
          "foto": "vorhang_detektor"
        },
        {
          "titel": "Verstehen",
          "was": "Geld, Weltpolitik, Wissenschaft und Netzwerke in einfachen Worten, mit kleinen Rechnern und berühmten Reden. Dazu eine Zeitleiste der Enthüllungen mit dem Dokument zu jedem Fall.",
          "wo": "Materie › Verstehen",
          "foto": "materie_recherche"
        },
        {
          "titel": "Große Fragen und alte Texte",
          "was": "Was ist Bewusstsein? Zehn Fragen, die mit jeder Ebene tiefer gehen. Dazu 18 alte Texte auf Deutsch, die Edda als ganzes Buch und 66 Stationen der Menschheit.",
          "wo": "Ursprung › Große Fragen und Reiter Wissen",
          "foto": "ursprung_entdecken"
        },
        {
          "titel": "Zehn neue Akten",
          "was": "Zum Beispiel die Finanzen des Vatikans, der Jesuitenorden, die Spanische Grippe, die neue Weltordnung und der Polsprung.",
          "wo": "Akten auf der Startseite von Materie und Vorhang",
          "foto": "vorhang_leaks"
        }
      ]
    },
    {
      "id": "2026-12-13",
      "titel": "Raunächte, Akten, eine Suche für alles und ganze Bücher",
      "items": [
        {
          "titel": "Raunächte und Jahresfeste",
          "was": "Für jede der zwölf Nächte: was man früher tat, ein Gedanke, eine Übung und dein Traumtagebuch, das nur auf deinem Handy liegt. Auf Wunsch erinnert dich die App jeden Abend.",
          "wo": "Energie › Start › Raunächte und Jahresfeste",
          "foto": "ursprung_sterne",
          "ziel": "raunaechte"
        },
        {
          "titel": "Akten",
          "was": "Über hundert Themen mit echten Fotos und Dokumenten, von Geheimbünden über Tesla bis zu versunkenen Welten. Es steht dabei, was erzählt wird und was in den Unterlagen steht.",
          "wo": "Akten auf der Startseite von Materie, Vorhang und Ursprung",
          "foto": "vorhang_leaks"
        },
        {
          "titel": "Eine Suche für die ganze App",
          "was": "Ein Suchfeld findet jetzt alles in allen vier Welten: Bücher, Lehren, Akten, Symbole, versteckte Botschaften, Orte, Videos und Werkzeuge. Wenn ein Teil gerade nicht erreichbar ist, sagt dir die Suche das.",
          "wo": "Lupe oben in jeder Welt und „Suche“ auf der Startseite",
          "foto": "materie_recherche",
          "ziel": "suche"
        },
        {
          "titel": "Bücherregal",
          "was": "In jeder Welt steht ein Regal mit ganzen Büchern, die du in der App wie ein echtes Buch durchblätterst. Deine letzte Seite bleibt gemerkt.",
          "wo": "Reiter Wissen in jeder Welt",
          "foto": "materie_lesezeichen"
        },
        {
          "titel": "Symbol-Lexikon",
          "was": "Schlag nach, woher ein Zeichen kommt, was es früher bedeutete und wofür es heute steht.",
          "wo": "Vorhang › Symbol-Lexikon",
          "foto": "vorhang_symbole",
          "ziel": "symbole"
        },
        {
          "titel": "Eine Liste für alle Nachrichten",
          "was": "Nachrichten aus allen vier Welten stehen jetzt in einer Liste. Ein Tipp führt dich genau dorthin, worum es geht. Auch neue Bücher, Akten, Orte und Videos meldet dir die App dort.",
          "wo": "Glocke oben in jeder Welt und „Nachrichten“ auf der Startseite",
          "foto": "intro_neu",
          "ziel": "nachrichten"
        }
      ]
    },
    {
      "id": "2026-12-12",
      "titel": "Spurensuche, Detektor und eine neue Begrüßung",
      "items": [
        {
          "titel": "Spurensuche-Zeitleiste",
          "was": "Gib eine Person oder Firma ein und sieh alles mit Datum auf einer Zeitleiste: Ämter, Firmen, Geld, Abstimmungen und Artikel. Jeder Punkt hat einen Knopf zu seinem Beleg.",
          "wo": "Materie › Start › Spurensuche",
          "foto": "materie_spurensuche",
          "ziel": "spurensuche"
        },
        {
          "titel": "Manipulations-Detektor",
          "was": "Füge eine Werbung, eine Rede oder eine Nachricht ein. Die App markiert Druckmittel wie Zeitdruck oder Schmeichelei und zeigt, wie du dich schützt.",
          "wo": "Vorhang › Start › Manipulations-Detektor",
          "foto": "vorhang_detektor",
          "ziel": "detektor"
        },
        {
          "titel": "Neue Begrüßung",
          "was": "Neue Mitglieder werden mit Fotos durch die Bibliothek geführt, und jede Welt stellt sich beim ersten Besuch einmal kurz vor.",
          "wo": "Beim ersten Start und beim ersten Besuch einer Welt",
          "foto": "intro_halle"
        },
        {
          "titel": "Neuigkeiten wie diese",
          "was": "Nach jedem Update steht hier in einfachen Worten, was dazugekommen ist und wo du es findest.",
          "wo": "Nach jedem Update und unter Einstellungen › Neuigkeiten",
          "foto": "intro_neu"
        }
      ]
    }
  ]
}
''';

class NewsItem {
  const NewsItem({
    required this.title,
    required this.what,
    required this.where,
    required this.photo,
    required this.target,
  });

  factory NewsItem.fromJson(Map<String, dynamic> j) => NewsItem(
        title: '${j['titel'] ?? ''}',
        what: '${j['was'] ?? ''}',
        where: '${j['wo'] ?? ''}',
        photo:
            j['foto'] == null ? null : 'assets/images/tools/${j['foto']}.webp',
        target: j['ziel'] as String?,
      );

  final String title;
  final String what;
  final String where;
  final String? photo;

  /// Screen the "Ausprobieren" button opens, see whats_new_screen.dart.
  final String? target;
}

class NewsUpdate {
  const NewsUpdate(
      {required this.id, required this.title, required this.items});

  factory NewsUpdate.fromJson(Map<String, dynamic> j) => NewsUpdate(
        id: '${j['id'] ?? ''}',
        title: '${j['titel'] ?? ''}',
        items: (j['items'] is List ? j['items'] as List : const [])
            .whereType<Map<String, dynamic>>()
            .map(NewsItem.fromJson)
            .where((i) => i.title.isNotEmpty)
            .toList(),
      );

  final String id;
  final String title;
  final List<NewsItem> items;
}

/// The newest entry of this build.
NewsUpdate get currentNews => NewsUpdate.fromJson(
    ((jsonDecode(neuigkeitenJson) as Map<String, dynamic>)['updates'] as List)
        .first as Map<String, dynamic>);

/// Marker of the news line in a patch changelog: '@@' and the entry as hex
/// encoded UTF-8 JSON, so older app versions skip the line.
const newsLinePrefix = '@@';

/// The news sent with a changelog, or null when there is none or it is broken.
NewsUpdate? newsFromChangelog(String? raw) {
  if (raw == null) return null;
  for (final line in raw.split('\n')) {
    final l = line.trim();
    if (!l.startsWith(newsLinePrefix)) continue;
    final hex = l.substring(newsLinePrefix.length);
    if (hex.isEmpty ||
        hex.length.isOdd ||
        !RegExp(r'^[0-9a-f]+$').hasMatch(hex)) {
      return null;
    }
    try {
      final bytes = [
        for (var i = 0; i < hex.length; i += 2)
          int.parse(hex.substring(i, i + 2), radix: 16),
      ];
      final u = NewsUpdate.fromJson(
          jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>);
      return u.items.isEmpty ? null : u;
    } catch (_) {
      return null;
    }
  }
  return null;
}

/// The changelog without the news line, for the older plain list.
String withoutNewsLine(String raw) => raw
    .split('\n')
    .where((l) => !l.trim().startsWith(newsLinePrefix))
    .join('\n');
