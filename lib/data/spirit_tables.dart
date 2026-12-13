// Aus den Seed-Dateien in supabase/migrations/20260418_v19 bis v26 erzeugt,
// die Traumsymbole aus 20261213_v164.
// Gleicher Inhalt wie die Supabase-Tabellen, damit die Spirit-Werkzeuge auch
// ohne Internet gefüllt sind. Texte zuerst dort ändern, dann hier.

/// Zeilen einer Inhaltstabelle: aus Supabase, sonst die eingebauten Texte.
Future<List<Map<String, dynamic>>> loadSpiritTable(
  String table,
  Future<List<dynamic>> Function() query, {
  String? category,
}) async {
  try {
    final rows = await query().timeout(const Duration(seconds: 12));
    if (rows.isNotEmpty) {
      return [for (final r in rows) Map<String, dynamic>.from(r as Map)];
    }
  } catch (_) {
    // Offline oder Server gestört: eingebaute Texte unten.
  }
  return spiritTableFallback(table, category: category);
}

/// Eingebaute Zeilen einer Tabelle in der Reihenfolge von `sort_order`.
List<Map<String, dynamic>> spiritTableFallback(String table,
    {String? category}) {
  final rows = [
    for (final r in _tables[table] ?? const <Map<String, dynamic>>[])
      if (category == null || r['category'] == category)
        Map<String, dynamic>.from(r),
  ];
  return rows
    ..sort(
        (a, b) => (a['sort_order'] as int).compareTo(b['sort_order'] as int));
}

const Map<String, List<Map<String, dynamic>>> _tables = {
  'soul_number_meanings': [
    {
      'number': 1,
      'category': 'life_path',
      'title': 'Der Pionier',
      'keywords': <String>['Führung', 'Unabhängigkeit', 'Mut', 'Neubeginn'],
      'short_text':
          'Du bist hier, um zu führen und neue Wege zu bahnen. Dein Seelenvertrag trägt die Signatur des Ersten.',
      'deep_text':
          'Als Lebensweg 1 bist du die schöpferische Urkraft. Deine Seele hat gewählt zu pionieren, Entscheidungen zu treffen wo andere zögern, und Wahrheit sichtbar zu machen durch dein eigenes Vorangehen. Der Schatten: Einsamkeit, Selbstzweifel, Arroganz. Die Gabe: eine Vision zu halten wenn sonst niemand sie sieht.',
      'practice_text':
          'Fühle täglich: Was will DURCH DICH entstehen, das ohne dich nicht entstehen würde? Handle einmal pro Tag ohne Rückversicherung.',
      'sort_order': 1,
    },
    {
      'number': 2,
      'category': 'life_path',
      'title': 'Die Brücke',
      'keywords': <String>['Diplomatie', 'Empathie', 'Harmonie', 'Kooperation'],
      'short_text':
          'Du bist hier, um zu verbinden und zu vermitteln. Dein Vertrag ist der eines Friedensstifters.',
      'deep_text':
          'Als Lebensweg 2 verbindet deine Seele, was getrennt scheint. Du spürst feinste Nuancen, siehst beide Seiten, webst Harmonie. Der Schatten: Selbstaufgabe, Konfliktvermeidung, Co-Abhängigkeit. Die Gabe: in einem Raum die Schwingung zu heben, einfach durch deine Anwesenheit.',
      'practice_text':
          'Übe jede Woche eine bewusste Grenze. Frag dich: Wessen Gefühle trage ich gerade, die nicht meine sind?',
      'sort_order': 2,
    },
    {
      'number': 3,
      'category': 'life_path',
      'title': 'Der Ausdruck',
      'keywords': <String>[
        'Kreativität',
        'Freude',
        'Kommunikation',
        'Inspiration'
      ],
      'short_text':
          'Du bist hier, um auszudrücken und zu inspirieren. Deine Seele wählte die Stimme.',
      'deep_text':
          'Als Lebensweg 3 ist Ausdruck dein Atem. Worte, Bilder, Musik, Geschichten, Lachen – durch dich fließt die schöpferische Lebensfreude. Der Schatten: Oberflächlichkeit, Selbstzweifel, Zerstreuung. Die Gabe: eine schwere Wahrheit leicht machen zu können.',
      'practice_text':
          'Schreibe täglich drei Sätze, die niemand sonst sehen wird. Sprich einmal pro Tag eine unbequeme Wahrheit aus.',
      'sort_order': 3,
    },
    {
      'number': 4,
      'category': 'life_path',
      'title': 'Der Baumeister',
      'keywords': <String>[
        'Ordnung',
        'Disziplin',
        'Verlässlichkeit',
        'Fundament'
      ],
      'short_text':
          'Du bist hier, um Strukturen zu bauen, die tragen. Dein Vertrag ist das Fundament.',
      'deep_text':
          'Als Lebensweg 4 baust du Säulen – in Familie, Arbeit, Gemeinschaft. Deine Seele wählte Geduld, Wiederholung, das Jahrzehnte-Projekt. Der Schatten: Rigidität, Kontrolle, "Arbeit als Identität". Die Gabe: Dinge wirklich fertigzustellen in einer Welt der Anfänge.',
      'practice_text':
          'Plane dein Lebens-Bauwerk in 10-Jahres-Schritten. Frag dich monatlich: Welcher Stein, den ich legte, trägt andere?',
      'sort_order': 4,
    },
    {
      'number': 5,
      'category': 'life_path',
      'title': 'Der Freiheitssucher',
      'keywords': <String>['Freiheit', 'Wandel', 'Erfahrung', 'Abenteuer'],
      'short_text':
          'Du bist hier, um Erfahrungen zu sammeln und Grenzen zu überschreiten.',
      'deep_text':
          'Als Lebensweg 5 ist Bewegung dein Gebet. Reisen, Lernen, Wechseln, Neues kosten – deine Seele ist auf dieser Erde, um möglichst viele Facetten zu erleben. Der Schatten: Flucht, Süchte, Unbeständigkeit. Die Gabe: anderen zu zeigen, dass Veränderung möglich ist.',
      'practice_text':
          'Prüfe monatlich: Welche Freiheit lebe ich wirklich? Welche Abhängigkeit tarnt sich als Freiheit?',
      'sort_order': 5,
    },
    {
      'number': 6,
      'category': 'life_path',
      'title': 'Der Hüter',
      'keywords': <String>[
        'Verantwortung',
        'Liebe',
        'Fürsorge',
        'Gerechtigkeit'
      ],
      'short_text':
          'Du bist hier, um zu sorgen und zu heilen. Dein Seelenvertrag trägt das Herz.',
      'deep_text':
          'Als Lebensweg 6 bist du die Matriarchin/der Patriarch der Welt, auch wenn du allein lebst. Familie, Gemeinschaft, Tiere, Pflanzen – alles spürt deine Obhut. Der Schatten: Märtyrer-Rolle, Kontrolle durch Fürsorge, Erschöpfung. Die Gabe: heilenden Raum halten zu können, einfach durch Liebe.',
      'practice_text':
          'Frage wöchentlich: Helfe ich aus Liebe oder aus Schuld? Nimm einen Tag pro Woche, an dem du nur für dich sorgst.',
      'sort_order': 6,
    },
    {
      'number': 7,
      'category': 'life_path',
      'title': 'Der Suchende',
      'keywords': <String>['Weisheit', 'Innenschau', 'Mystik', 'Forschung'],
      'short_text':
          'Du bist hier, um die Tiefe zu erkunden. Deine Seele wählte das Wissen unter der Oberfläche.',
      'deep_text':
          'Als Lebensweg 7 gehst du nach innen, wo andere nach außen gehen. Philosophie, Spiritualität, Wissenschaft, Mystik – du suchst die Wahrheit hinter dem Schein. Der Schatten: Isolation, Zynismus, Überkopflastigkeit. Die Gabe: eine Wahrheit zu erkennen, die andere nicht sehen können.',
      'practice_text':
          'Schütze täglich 30 Minuten Stille. Halte einmal pro Woche eine Frage, ohne sie beantworten zu wollen.',
      'sort_order': 7,
    },
    {
      'number': 8,
      'category': 'life_path',
      'title': 'Der Manifestierer',
      'keywords': <String>['Macht', 'Fülle', 'Autorität', 'Manifestation'],
      'short_text':
          'Du bist hier, um Materie und Geist zu verbinden. Dein Vertrag trägt die Zahl der Kraft.',
      'deep_text':
          'Als Lebensweg 8 bist du berufen, großen Einfluss zu manifestieren – Geld, Strukturen, Unternehmen, gerechte Autorität. Deine Seele hat sich Material und Macht gewählt, um dort Bewusstsein zu bringen. Der Schatten: Gier, Härte, Machtmissbrauch, Burnout. Die Gabe: Visionen in Wirklichkeit zu verwandeln.',
      'practice_text':
          'Frage monatlich: Dient meine Macht dem Leben oder dem Ego? Gib regelmäßig einen Teil deiner Fülle weiter.',
      'sort_order': 8,
    },
    {
      'number': 9,
      'category': 'life_path',
      'title': 'Der Weise',
      'keywords': <String>[
        'Mitgefühl',
        'Vollendung',
        'Loslassen',
        'Universelles'
      ],
      'short_text':
          'Du bist hier, um zu vollenden und bedingungslos zu lieben. Deine Seele ist eine alte.',
      'deep_text':
          'Als Lebensweg 9 trägst du die Essenz aller Zahlen. Deine Seele hat sich dieses Leben gewählt, um zu heilen, was gebrochen ist, und loszulassen, was nicht mehr dient. Der Schatten: Opferhaltung, emotionale Überwältigung, Festhalten. Die Gabe: universelles Mitgefühl, das Herzen öffnet.',
      'practice_text':
          'Übe täglich eine bewusste Loslass-Praxis. Frage dich: Wen will meine Seele heute segnen, ohne zu belehren?',
      'sort_order': 9,
    },
    {
      'number': 11,
      'category': 'life_path',
      'title': 'Der Visionär (Meisterzahl)',
      'keywords': <String>[
        'Intuition',
        'Vision',
        'Erleuchtung',
        'Brücke zum Höheren'
      ],
      'short_text':
          'Du bist hier, um die Brücke zwischen Himmel und Erde zu sein. Eine Meisterzahl mit Doppelkraft.',
      'deep_text':
          'Als Lebensweg 11 (Meisterzahl) ist dein Seelenvertrag besonders anspruchsvoll. Du bist Kanal für höhere Einsichten, spirituelle Lehrer-Energie, visionäre Ideen. Der Preis: erhöhte Sensitivität, Nervensystem-Überlastung, Selbstzweifel. Die Gabe: Dinge zu sehen, die andere erst Jahrzehnte später sehen.',
      'practice_text':
          'Schütze dein Nervensystem wie ein heiliges Instrument. Meditiere täglich. Lerne zwischen Intuition und Angst zu unterscheiden.',
      'sort_order': 11,
    },
    {
      'number': 22,
      'category': 'life_path',
      'title': 'Der Meister-Baumeister',
      'keywords': <String>[
        'Manifestation',
        'Vision',
        'Großes Werk',
        'Erdung des Himmels'
      ],
      'short_text':
          'Du bist hier, um Himmel auf die Erde zu bauen – sichtbar, materiell, im Großen.',
      'deep_text':
          'Als Lebensweg 22 (Meisterzahl) hat deine Seele einen der größten Verträge gewählt: Vision und Materie zu vereinen. Du bist der Meister-Baumeister, fähig, Institutionen, Bewegungen, Werke zu schaffen, die Generationen überdauern. Der Preis: hoher Druck, Perfektionismus, Einsamkeit an der Spitze. Die Gabe: aus reinem Geist tatsächliche Strukturen zu erschaffen.',
      'practice_text':
          'Denke und baue in 100-Jahres-Horizonten. Arbeite mit Team – du kannst es nicht allein. Pflege deinen Körper als Werkzeug.',
      'sort_order': 22,
    },
    {
      'number': 33,
      'category': 'life_path',
      'title': 'Der Meister-Lehrer',
      'keywords': <String>[
        'Bedingungslose Liebe',
        'Heiler',
        'Christus-Frequenz',
        'Hingabe'
      ],
      'short_text':
          'Du bist hier, um durch reine Liebe zu heilen. Die höchste Meisterzahl.',
      'deep_text':
          'Als Lebensweg 33 (Meisterzahl) trägt deine Seele die seltenste Signatur: reine, bedingungslose Liebe in Form. Du bist Meister-Heiler, Meister-Lehrer, manchmal unsichtbar in deiner Wirkung. Der Preis: totale Hingabe, Verzicht auf eigenes Ego. Die Gabe: Räume so zu halten, dass Menschen in deiner Präsenz sich erinnern, wer sie wirklich sind.',
      'practice_text':
          'Diene, ohne Lohn zu erwarten. Erlaube dir, auch selbst bedingungslos geliebt zu werden. Schütze deine Energie wie ein Priester seinen Altar.',
      'sort_order': 33,
    },
    {
      'number': 1,
      'category': 'destiny',
      'title': 'Ausdruck: Der Anführer',
      'keywords': <String>['Originalität', 'Mut', 'Autonomie'],
      'short_text':
          'Dein natürliches Talent: Neues anfangen und andere mit deinem Beispiel führen.',
      'deep_text':
          'Die Ausdruckszahl 1 gibt dir Werkzeuge des Pioniers: ursprüngliche Ideen, Entschlossenheit, die Bereitschaft, der Erste zu sein. Du wirkst am stärksten, wenn du aus eigener Initiative handelst und dich nicht an fremden Wegen orientierst.',
      'practice_text':
          'Frage dich bei jedem Projekt: Was ist MEIN origineller Zugang, nicht die Kopie?',
      'sort_order': 101,
    },
    {
      'number': 2,
      'category': 'destiny',
      'title': 'Ausdruck: Der Vermittler',
      'keywords': <String>['Takt', 'Intuition', 'Zusammenarbeit'],
      'short_text':
          'Dein Talent: Feinfühligkeit, Diplomatie, die Gabe der harmonischen Verbindung.',
      'deep_text':
          'Mit Ausdruck 2 bist du mit der Fähigkeit ausgestattet, zwischen Menschen, Ideen und Energien zu vermitteln. Partnerschaft und Team sind deine natürliche Bühne – nicht das Rampenlicht.',
      'practice_text':
          'Übe, deine Intuition auszusprechen statt sie zu schlucken.',
      'sort_order': 102,
    },
    {
      'number': 3,
      'category': 'destiny',
      'title': 'Ausdruck: Der Kommunikator',
      'keywords': <String>['Kreativität', 'Charme', 'Optimismus'],
      'short_text':
          'Dein Talent: Ausdruck durch Wort, Bild, Ton, Bühne oder Freude.',
      'deep_text':
          'Ausdruck 3 bedeutet: Du bist ein Geschenk, wo auch immer du erscheinst. Deine Werkzeuge sind Wortgewandtheit, Charisma, Lebensfreude, oft künstlerische Begabung. Deine Aufgabe: das Licht nicht unter den Scheffel stellen.',
      'practice_text':
          'Mach jeden Monat ein Stück kreative Arbeit öffentlich – auch wenn es klein ist.',
      'sort_order': 103,
    },
    {
      'number': 4,
      'category': 'destiny',
      'title': 'Ausdruck: Der Handwerker',
      'keywords': <String>['Präzision', 'Verlässlichkeit', 'Ausdauer'],
      'short_text':
          'Dein Talent: Systematisches Arbeiten, solide Strukturen, langer Atem.',
      'deep_text':
          'Mit Ausdruck 4 hast du Hände, die wirklich bauen. Du zerlegst Komplexes in machbare Schritte, hältst durch, wo andere aufgeben, und hinterlässt Werke, die Bestand haben. Im Schatten: zu viel Arbeit, zu wenig Spiel.',
      'practice_text':
          'Wähle EIN Lebens-Bauwerk (Buch, Haus, Projekt, Kind) und arbeite fünf Jahre dran.',
      'sort_order': 104,
    },
    {
      'number': 5,
      'category': 'destiny',
      'title': 'Ausdruck: Der Verwandler',
      'keywords': <String>['Flexibilität', 'Vielfalt', 'Redegewandtheit'],
      'short_text':
          'Dein Talent: Sprachen, Reisen, Menschen, schnelle Anpassung.',
      'deep_text':
          'Ausdruck 5 gibt dir ein Schweizer Taschenmesser an Fähigkeiten. Du lernst schnell, kommunizierst leicht, bewegst dich in vielen Welten. Gefahr: alles ein bisschen, nichts ganz. Deine Aufgabe: deine Vielfalt zu einem kohärenten Beitrag zu weben.',
      'practice_text':
          'Wähle jedes Jahr ein Gebiet, in dem du dieses Mal wirklich in die Tiefe gehst.',
      'sort_order': 105,
    },
    {
      'number': 6,
      'category': 'destiny',
      'title': 'Ausdruck: Der Heiler',
      'keywords': <String>['Fürsorge', 'Verantwortung', 'Ästhetik'],
      'short_text':
          'Dein Talent: Menschen, Räume und Beziehungen zu heilen und zu verschönern.',
      'deep_text':
          'Ausdruck 6 bedeutet: Du hast Heilerhände, ein Heilerherz, einen Heilerblick – auch wenn du nicht im medizinischen Beruf arbeitest. Überall, wo du bist, ordnen sich Dinge, werden Menschen gesehen, fühlt sich etwas nach "Zuhause" an.',
      'practice_text':
          'Frage wöchentlich: Wen habe ich diese Woche wirklich gesehen? Wen habe ich mir zu viel aufgebürdet?',
      'sort_order': 106,
    },
    {
      'number': 7,
      'category': 'destiny',
      'title': 'Ausdruck: Der Forscher',
      'keywords': <String>['Analyse', 'Tiefe', 'Spiritualität'],
      'short_text':
          'Dein Talent: Systeme durchschauen, Muster erkennen, das Wahre hinter dem Schein sehen.',
      'deep_text':
          'Ausdruck 7 gibt dir den Geist eines Mystikers und eines Wissenschaftlers in einem. Du analysierst, fragst, gräbst, bis du den Kern siehst. In der Welt oft als "zu viel nachdenkend" missverstanden – deine Gabe ist gerade dieses Durchdringen.',
      'practice_text':
          'Schreibe wöchentlich eine große Frage auf, die du gerade lebst – und kein Jahr lang zu schnell beantwortest.',
      'sort_order': 107,
    },
    {
      'number': 8,
      'category': 'destiny',
      'title': 'Ausdruck: Der Gestalter',
      'keywords': <String>['Strategie', 'Führung', 'Manifestation'],
      'short_text':
          'Dein Talent: Große Dinge organisieren, Fülle erzeugen, mit Macht umgehen.',
      'deep_text':
          'Ausdruck 8 rüstet dich mit strategischem Denken, Geschäftssinn, Autorität, Ausdauer im Großen. Du bist berufen, mit Ressourcen umzugehen – Geld, Menschen, Institutionen. Wichtig: lerne, Macht als Dienerschaft zu verstehen.',
      'practice_text':
          'Prüfe jährlich: Was habe ich aufgebaut, was dient über mich hinaus?',
      'sort_order': 108,
    },
    {
      'number': 9,
      'category': 'destiny',
      'title': 'Ausdruck: Der Menschenfreund',
      'keywords': <String>['Mitgefühl', 'Weite', 'Universalismus'],
      'short_text':
          'Dein Talent: Über persönliche Grenzen hinauszudenken und -zu-fühlen.',
      'deep_text':
          'Ausdruck 9 bedeutet: Du bist gebaut für das Ganze. Deine Talente entfalten sich am vollsten, wenn du dich in einen Dienst stellst, der größer ist als dein eigenes Leben – Kunst, Heilung, humanitäres Werk, Lehre.',
      'practice_text':
          'Frage dich monatlich: In welchem größeren Strom stehe ich gerade? Und: Was darf ich diesen Monat loslassen?',
      'sort_order': 109,
    },
    {
      'number': 11,
      'category': 'destiny',
      'title': 'Ausdruck: Der Inspirierer (Meisterzahl)',
      'keywords': <String>['Intuition', 'Inspiration', 'Kanal'],
      'short_text':
          'Du hast das Werkzeug eines Kanals: Eingebungen, die andere verändern.',
      'deep_text':
          'Ausdruck 11 bedeutet: deine Worte, deine Präsenz, deine Kunst kommen oft nicht nur "von dir" – sie kommen DURCH dich. Du inspirierst, auch wenn du selbst unsicher bist. Schütze deine Sensitivität wie ein feines Instrument.',
      'practice_text':
          'Erkenne, wann eine Eingebung kommt, und schreibe sie sofort auf – sie ist für die Welt gedacht, nicht nur für dich.',
      'sort_order': 111,
    },
    {
      'number': 22,
      'category': 'destiny',
      'title': 'Ausdruck: Der Meister-Baumeister',
      'keywords': <String>['Manifestation', 'Organisation', 'Visionär'],
      'short_text': 'Du hast das Werkzeug, Großes materiell zu verwirklichen.',
      'deep_text':
          'Ausdruck 22 gibt dir die seltene Verbindung: visionärer Geist UND praktische Hände. Du kannst Organisationen, Bewegungen, Werke aus dem Nichts bauen, die lange über dich hinaus wirken. Gefahr: zu früh "realistisch" werden und die Vision verkleinern.',
      'practice_text':
          'Denke im 50-Jahres-Horizont. Verbünde dich früh mit Menschen, die dein Bauwerk weiterführen können.',
      'sort_order': 122,
    },
    {
      'number': 33,
      'category': 'destiny',
      'title': 'Ausdruck: Der Meister-Heiler',
      'keywords': <String>['Bedingungslose Liebe', 'Heilung', 'Lehrer'],
      'short_text': 'Du hast das Werkzeug, durch pure Präsenz zu heilen.',
      'deep_text':
          'Ausdruck 33 ist selten. Du bist mit einem Werkzeug ausgestattet, das fast ohne Worte wirkt: deine Präsenz selbst heilt, unterrichtet, erinnert. Dieser Ausdruck fordert höchste ethische Reinheit, denn die Kraft ist groß.',
      'practice_text':
          'Schütze deine Frequenz wie ein heiliger Ort. Wähle deine Umgebung weise. Gib den größten Teil deiner Kraft dem Dienen.',
      'sort_order': 133,
    },
    {
      'number': 1,
      'category': 'soul_urge',
      'title': 'Antrieb: Eigenständig sein',
      'keywords': <String>['Autonomie', 'Freiheit', 'Selbstverwirklichung'],
      'short_text':
          'Deine Seele sehnt sich danach, ihr eigenes Leben zu führen – ungefiltert, unverkleinert.',
      'deep_text':
          'Tief in dir pulsiert der Wunsch nach Unabhängigkeit. Du willst deinen Weg gehen, deine eigenen Entscheidungen treffen, niemandem gehören außer dir selbst. Wenn du das unterdrückst, wirst du unruhig, reizbar. Wenn du ihm folgst, wirst du ein Leuchtturm.',
      'practice_text':
          'Frage dich monatlich: Welche Entscheidung habe ich für jemand anderen getroffen, die ich für mich hätte treffen sollen?',
      'sort_order': 201,
    },
    {
      'number': 2,
      'category': 'soul_urge',
      'title': 'Antrieb: Verbunden sein',
      'keywords': <String>['Liebe', 'Partnerschaft', 'Harmonie'],
      'short_text':
          'Deine Seele sehnt sich nach tiefer Verbundenheit – zu einem Menschen, einer Gruppe, dem Göttlichen.',
      'deep_text':
          'Tief in dir wohnt der Wunsch, nicht allein zu sein. Nicht aus Bedürftigkeit, sondern aus Essenz: du bist auf der Erde, um zu verbinden. Liebe, Freundschaft, Partnerschaft sind für dich keine Nebensache, sondern das Zentrum.',
      'practice_text':
          'Pflege eine Beziehung pro Woche bewusst: ein Anruf, ein Brief, eine Umarmung, ein echtes Gespräch.',
      'sort_order': 202,
    },
    {
      'number': 3,
      'category': 'soul_urge',
      'title': 'Antrieb: Sich ausdrücken',
      'keywords': <String>['Kreativität', 'Freude', 'Stimme'],
      'short_text':
          'Deine Seele sehnt sich danach, gesehen, gehört, erlebt zu werden – durch ihren Ausdruck.',
      'deep_text':
          'Tief in dir will etwas raus: Worte, Bilder, Lieder, Lachen, Leben. Wenn du dich zurückhältst (aus Angst vor Urteil, aus "Bescheidenheit"), wirst du depressiv. Wenn du dich zeigst, selbst unvollkommen, lebst du auf.',
      'practice_text':
          'Zeige jeden Monat EIN kreatives Werk öffentlich. Unvollkommen. Unangepasst.',
      'sort_order': 203,
    },
    {
      'number': 4,
      'category': 'soul_urge',
      'title': 'Antrieb: Etwas Festes bauen',
      'keywords': <String>['Sicherheit', 'Ordnung', 'Beitrag'],
      'short_text':
          'Deine Seele sehnt sich nach etwas, das sie bleiben lässt – Struktur, Haus, Werk, Familie.',
      'deep_text':
          'Tief in dir wohnt der Wunsch, nicht nur zu leben, sondern etwas zu hinterlassen. Du brauchst Ordnung um dich, Verlässlichkeit, Menschen, denen dein Wort gilt. Das Chaos der Welt macht dich krank – deine Heilung liegt im geduldigen Bauen.',
      'practice_text':
          'Wähle EIN Lebens-Projekt, das mindestens 10 Jahre braucht, und beginne.',
      'sort_order': 204,
    },
    {
      'number': 5,
      'category': 'soul_urge',
      'title': 'Antrieb: Frei sein',
      'keywords': <String>['Freiheit', 'Erfahrung', 'Sinnesfreude'],
      'short_text':
          'Deine Seele sehnt sich nach Weite, Wechsel, Welt, Sinneserfahrung – in jeder Form.',
      'deep_text':
          'Tief in dir ist eine Bewegung. Stillstand fühlt sich wie Tod an. Du willst reisen, kosten, lernen, dich verlieben, wieder gehen. Das ist nicht Unreife – das ist deine Essenz. Deine Aufgabe: echte innere Freiheit zu finden, nicht nur äußere.',
      'practice_text':
          'Frage wöchentlich: Was habe ich diese Woche NEU erlebt? Und: Wovor fliehe ich gerade unter dem Vorwand der Freiheit?',
      'sort_order': 205,
    },
    {
      'number': 6,
      'category': 'soul_urge',
      'title': 'Antrieb: Lieben und sorgen',
      'keywords': <String>['Herz', 'Dienst', 'Schönheit'],
      'short_text':
          'Deine Seele sehnt sich danach, Liebe zu geben und Schönheit zu schaffen – für andere.',
      'deep_text':
          'Tief in dir pulsiert eine Quelle der Fürsorge. Du willst heilen, wo es weh tut, schön machen, wo es karg ist, ein Zuhause sein für jemanden. Gefahr: alle anderen zu bedienen und dich selbst zu vergessen.',
      'practice_text':
          'Frage täglich: Was brauche ICH heute, um geliebt zu sein – von mir selbst?',
      'sort_order': 206,
    },
    {
      'number': 7,
      'category': 'soul_urge',
      'title': 'Antrieb: Wahrheit finden',
      'keywords': <String>['Weisheit', 'Mystik', 'Stille'],
      'short_text':
          'Deine Seele sehnt sich nach tiefer Erkenntnis – nicht nach der Oberfläche des Lebens.',
      'deep_text':
          'Tief in dir ist ein Sucher. Du willst wissen, was WIRKLICH ist, hinter Religionen, Systemen, Meinungen. Stille, Natur, Meditation, Bücher sind deine heiligen Räume. Small Talk ist Folter. Deine Einsamkeit ist oft heilig, nicht krank.',
      'practice_text':
          'Schenke dir täglich 30 Minuten "Wahrheitssuche": eine Frage, die dich wirklich interessiert, und Stille.',
      'sort_order': 207,
    },
    {
      'number': 8,
      'category': 'soul_urge',
      'title': 'Antrieb: Wirkmächtig sein',
      'keywords': <String>['Kraft', 'Einfluss', 'Manifestation'],
      'short_text':
          'Deine Seele sehnt sich danach, in der Welt sichtbar Wirkung zu erzeugen – durch Kraft und Struktur.',
      'deep_text':
          'Tief in dir wohnt der Wunsch, die Welt zu bewegen. Nicht im Stillen – sichtbar. Geld, Einfluss, Erfolg sind für dich keine "weltlichen Ablenkungen", sondern Werkzeuge, mit denen deine Seele wirken will. Deine Aufgabe: diesen Wunsch ohne Scham und ohne Gier zu leben.',
      'practice_text':
          'Frage vierteljährlich: Wo habe ich meine Kraft kleingeredet? Wo habe ich Macht ohne Dienst ausgeübt?',
      'sort_order': 208,
    },
    {
      'number': 9,
      'category': 'soul_urge',
      'title': 'Antrieb: Dem Ganzen dienen',
      'keywords': <String>['Universal', 'Mitgefühl', 'Hingabe'],
      'short_text':
          'Deine Seele sehnt sich nach etwas, das größer ist als sie selbst – einer Sache, einer Menschheit, Gott.',
      'deep_text':
          'Tief in dir ist ein Wissen: Mein kleines Ich reicht mir nicht. Du willst deinem Leben eine Bedeutung geben, die über dich hinausreicht. Künstler, Aktivistin, Heiler, Weise – du bist glücklich nur dort, wo du dienst.',
      'practice_text':
          'Wähle jährlich eine "größere Sache", der du dich ernsthaft widmest (mit Zeit, Geld, Herzensarbeit).',
      'sort_order': 209,
    },
    {
      'number': 11,
      'category': 'soul_urge',
      'title': 'Antrieb: Kanal sein (Meisterzahl)',
      'keywords': <String>[
        'Inspiration',
        'Erleuchtung',
        'Verbindung zum Höheren'
      ],
      'short_text':
          'Deine Seele sehnt sich danach, durchlässig zu sein für höhere Weisheit – und diese in die Welt zu bringen.',
      'deep_text':
          'Tief in dir ist der Wunsch, mehr zu sein als nur dein Alltags-Ich. Du willst Durchgang sein. Das macht dich hochsensibel und manchmal überwältigt. Wenn du dein Nervensystem pflegst und täglich meditierst, wirst du zur Brücke.',
      'practice_text':
          'Meditiere täglich mindestens 20 Minuten. Schreibe Visionen sofort auf, auch halb-verstandene.',
      'sort_order': 211,
    },
    {
      'number': 22,
      'category': 'soul_urge',
      'title': 'Antrieb: Bauen, was bleibt (Meisterzahl)',
      'keywords': <String>['Großes Werk', 'Manifestation', 'Erbe'],
      'short_text':
          'Deine Seele sehnt sich danach, ein Werk zu hinterlassen, das Generationen überdauert.',
      'deep_text':
          'Tief in dir wohnt nicht der Wunsch, nur ein gutes Leben zu haben – sondern etwas zu bauen, das lange nach deinem Tod noch wirkt. Institutionen, Bewegungen, Werke. Der Preis: Jahrzehnte der Disziplin. Der Lohn: ein Erbe, das Tausenden dient.',
      'practice_text':
          'Arbeite immer an EINEM Jahrhundert-Projekt, nebenbei oder hauptsächlich. Gib es nie ganz auf.',
      'sort_order': 222,
    },
    {
      'number': 33,
      'category': 'soul_urge',
      'title': 'Antrieb: Bedingungslos lieben (Meisterzahl)',
      'keywords': <String>['Reine Liebe', 'Heilung', 'Hingabe'],
      'short_text':
          'Deine Seele sehnt sich danach, Liebe zu sein – ohne Bedingung, ohne Erwartung, ohne Ich.',
      'deep_text':
          'Tief in dir ist eine seltene Sehnsucht: nicht zu LIEBEN, sondern LIEBE ZU SEIN. Das ist der anspruchsvollste Antrieb der Numerologie, weil er das Ego vollständig transformieren will. Wenn du ihm folgst, wirst du heilend ohne Worte.',
      'practice_text':
          'Übe täglich bedingungslose Liebe gegenüber einem schwierigen Menschen (auch dir selbst).',
      'sort_order': 233,
    },
    {
      'number': 1,
      'category': 'personality',
      'title': 'Außenwirkung: Der Selbstbewusste',
      'keywords': <String>['Präsenz', 'Initiative', 'Stärke'],
      'short_text':
          'Andere sehen dich als entschlossen, eigenständig, oft als Führungspersönlichkeit.',
      'deep_text':
          'Deine äußere Erscheinung vermittelt Autonomie. Man traut dir zu, allein klarzukommen – und kommt vielleicht selten auf die Idee, dich zu unterstützen. Lerne zu zeigen, wenn du Hilfe brauchst.',
      'practice_text':
          'Bitte diese Woche bewusst um Hilfe, wo du sonst allein gestemmt hättest.',
      'sort_order': 301,
    },
    {
      'number': 2,
      'category': 'personality',
      'title': 'Außenwirkung: Die sanfte Präsenz',
      'keywords': <String>['Warm', 'Diplomatisch', 'Einfühlsam'],
      'short_text':
          'Andere sehen dich als warmherzig, zugänglich, harmonisierend.',
      'deep_text':
          'Deine äußere Erscheinung zieht Menschen an, die Trost oder Vermittlung suchen. Gefahr: du wirkst so sanft, dass deine Autorität übersehen wird. Übe, auch die harte Seite zu zeigen.',
      'practice_text':
          'Sprich diese Woche einen Konflikt direkt an, ohne zu beschwichtigen.',
      'sort_order': 302,
    },
    {
      'number': 3,
      'category': 'personality',
      'title': 'Außenwirkung: Der Strahlende',
      'keywords': <String>['Charismatisch', 'Lebenslustig', 'Gesellig'],
      'short_text': 'Andere sehen dich als charmant, unterhaltsam, lebendig.',
      'deep_text':
          'Deine äußere Erscheinung ist Licht. Menschen lachen mit dir, folgen deinem Ton. Gefahr: nur die strahlende Fassade wird gesehen, die Tiefe dahinter nicht.',
      'practice_text':
          'Zeige einem engen Menschen diese Woche deine Traurigkeit unverkleidet.',
      'sort_order': 303,
    },
    {
      'number': 4,
      'category': 'personality',
      'title': 'Außenwirkung: Der Solide',
      'keywords': <String>['Verlässlich', 'Geerdet', 'Beständig'],
      'short_text':
          'Andere sehen dich als zuverlässig, bodenständig, als Fels in der Brandung.',
      'deep_text':
          'Deine äußere Erscheinung strahlt Stabilität aus. Man vertraut dir große Verantwortungen an. Gefahr: du wirkst so erwachsen, dass deine verspielte Seite keinen Raum findet.',
      'practice_text':
          'Tu diese Woche etwas bewusst "Unverantwortliches" – etwas, das dir Freude macht, ohne "produktiv" zu sein.',
      'sort_order': 304,
    },
    {
      'number': 5,
      'category': 'personality',
      'title': 'Außenwirkung: Der Dynamische',
      'keywords': <String>['Lebendig', 'Neugierig', 'Magnetisch'],
      'short_text':
          'Andere sehen dich als abenteuerlich, spannend, schwer festzunageln.',
      'deep_text':
          'Deine äußere Erscheinung ist Bewegung. Menschen fühlen sich lebendig in deiner Nähe, wissen aber nicht immer, wo sie dich einordnen sollen.',
      'practice_text':
          'Verpflichte dich diese Woche zu EINER klaren Sache, die du nicht mehr änderst.',
      'sort_order': 305,
    },
    {
      'number': 6,
      'category': 'personality',
      'title': 'Außenwirkung: Der Warmherzige',
      'keywords': <String>['Nährend', 'Vertrauenswürdig', 'Ästhetisch'],
      'short_text':
          'Andere sehen dich als fürsorglich, verantwortungsvoll, oft "elternhaft".',
      'deep_text':
          'Deine äußere Erscheinung lädt andere ein, sich fallen zu lassen. Du wirst oft zum "Kümmerer" gemacht, auch wenn du selbst müde bist.',
      'practice_text':
          'Lerne höflich "Nein" zu sagen, ohne Rechtfertigung. Übe es diese Woche dreimal.',
      'sort_order': 306,
    },
    {
      'number': 7,
      'category': 'personality',
      'title': 'Außenwirkung: Der Rätselhafte',
      'keywords': <String>['Geheimnisvoll', 'Tief', 'Zurückgezogen'],
      'short_text':
          'Andere sehen dich als geheimnisvoll, oft unnahbar – aber mit einer Tiefe, die fasziniert.',
      'deep_text':
          'Deine äußere Erscheinung zieht sich leicht zurück. Menschen spüren eine unsichtbare Welt hinter dir. Gefahr: Missverständnisse, weil du nicht zeigst, was in dir vorgeht.',
      'practice_text':
          'Teile diese Woche EINE deiner inneren Fragen mit einem Menschen, dem du vertraust.',
      'sort_order': 307,
    },
    {
      'number': 8,
      'category': 'personality',
      'title': 'Außenwirkung: Die Autorität',
      'keywords': <String>['Stark', 'Erfolgreich', 'Kompetent'],
      'short_text':
          'Andere sehen dich als mächtig, kompetent, geschäftstüchtig.',
      'deep_text':
          'Deine äußere Erscheinung kommandiert Respekt. Du wirkst wie jemand, der entscheidet. Gefahr: die weiche, verletzliche Seite kommt selten zum Vorschein.',
      'practice_text':
          'Zeige diese Woche einem nahen Menschen deine Verletzlichkeit – nicht als Schwäche, sondern als Wahrheit.',
      'sort_order': 308,
    },
    {
      'number': 9,
      'category': 'personality',
      'title': 'Außenwirkung: Der Alte',
      'keywords': <String>['Weise', 'Universal', 'Großzügig'],
      'short_text':
          'Andere sehen dich als weise, großherzig, oft "über den Dingen stehend".',
      'deep_text':
          'Deine äußere Erscheinung wirkt gealtert im guten Sinne: man spürt, dass du vieles gesehen hast. Menschen kommen zu dir mit ihren tiefen Fragen. Gefahr: du wirkst fast zu abgeklärt, lädst niemanden ein, sich um dich zu sorgen.',
      'practice_text':
          'Erlaube dir diese Woche, jung, spielerisch, ungeschickt zu sein – ohne zu moderieren.',
      'sort_order': 309,
    },
    {
      'number': 13,
      'category': 'karmic_debt',
      'title': 'Karmische Schuld 13 – Faulheit & Unausdauer',
      'keywords': <String>['Disziplin', 'Transformation', 'Beharrlichkeit'],
      'short_text':
          'Du trägst eine Seelenschuld aus mangelnder Anstrengung in früheren Zyklen. Jetzt: Disziplin ist dein Heiler.',
      'deep_text':
          'Die 13 ist die Energie der Transformation durch ehrliche Arbeit. Wenn diese Zahl in deinem Chart auftaucht, hat deine Seele gewählt, eine alte Neigung zu Vermeidung und Abkürzungen aufzulösen. Es wird sich oft anfühlen, als wärst du "mehr anstrengen müssen" als andere – das ist deine Heilung, nicht dein Unglück.',
      'practice_text':
          'Wähle EINE Sache, die du aufschiebst, und arbeite 30 Tage täglich eine Stunde daran – ohne Ausnahme.',
      'sort_order': 413,
    },
    {
      'number': 14,
      'category': 'karmic_debt',
      'title': 'Karmische Schuld 14 – Exzess & Freiheitsmissbrauch',
      'keywords': <String>['Mäßigung', 'Bewusste Freiheit', 'Verantwortung'],
      'short_text':
          'Du trägst eine Seelenschuld aus übermäßigem Genuss in früheren Zyklen. Jetzt: maßvolle Freiheit ist dein Heiler.',
      'deep_text':
          'Die 14 erzählt von einer Seele, die in früheren Zyklen ihre Freiheit auf Kosten anderer genutzt hat – Sucht, Exzess, Untreue. In diesem Leben kommt sie in Situationen, die sie lehren, Freiheit mit Verantwortung zu verbinden.',
      'practice_text':
          'Wähle einen "Exzess", dem du dich oft hingibst, und praktiziere 40 Tage bewusste Mäßigung.',
      'sort_order': 414,
    },
    {
      'number': 16,
      'category': 'karmic_debt',
      'title': 'Karmische Schuld 16 – Ego & Liebesmissbrauch',
      'keywords': <String>['Demut', 'Neubau', 'Bedingungslose Liebe'],
      'short_text':
          'Du trägst eine Seelenschuld aus Egoismus oder Liebesmissbrauch. Jetzt: Demut und Neubau sind deine Heilung.',
      'deep_text':
          'Die 16 ist die Energie des Ego-Zusammenbruchs im Dienst der Seele. Menschen mit dieser Zahl erleben oft einen Sturz, eine Krise, eine Demütigung im ersten Lebensdrittel – nicht als Strafe, sondern als Reinigung. Der Turm muss fallen, damit das wahre Zuhause gebaut werden kann.',
      'practice_text':
          'Wenn der Sturz kommt: widerstehe nicht. Lerne durch ihn. Baue danach mit mehr Demut neu.',
      'sort_order': 416,
    },
    {
      'number': 19,
      'category': 'karmic_debt',
      'title': 'Karmische Schuld 19 – Machtmissbrauch',
      'keywords': <String>['Dienende Macht', 'Verantwortung', 'Unabhängigkeit'],
      'short_text':
          'Du trägst eine Seelenschuld aus Machtmissbrauch oder Kontrolle über andere. Jetzt: dienende Macht ist dein Heiler.',
      'deep_text':
          'Die 19 erzählt von einer Seele, die in früheren Zyklen Macht für sich missbraucht hat. In diesem Leben kommt sie in Situationen, die sie zwingen, alleine zu stehen, nicht von anderen abhängig zu sein, aber auch andere nicht mehr zu kontrollieren.',
      'practice_text':
          'Frage dich monatlich: Wo versuche ich gerade, Kontrolle über das Leben eines anderen auszuüben – aus gut gemeinter Absicht? Lass los.',
      'sort_order': 419,
    },
  ],
  'moon_rituals': [
    {
      'moon_phase': 'new_moon',
      'title': 'Neumond-Ritual: Intentionen setzen',
      'description':
          'Der Neumond ist der Beginn eines neuen Mondzyklus. In dieser Dunkelheit liegt die Kraft des Anfangs — ein unbeschriebenes Blatt für das, was du in den kommenden 28 Tagen in dein Leben rufen möchtest.',
      'steps':
          '1. Reinige deinen Raum (Fenster öffnen, Räuchern mit Salbei oder Palo Santo, Klangschale).\n2. Schaffe einen Altar: Kerze (schwarz oder weiß), ein Glas Wasser, dein Journal, einen Stift.\n3. Zünde die Kerze an und atme sieben Atemzüge tief in den Bauch.\n4. Schreibe am oberen Blattrand: "In diesem Mondzyklus rufe ich in mein Leben:"\n5. Formuliere 3–5 Intentionen in der Gegenwartsform ("Ich bin…", "Ich habe…", nicht "Ich will…").\n6. Lies die Intentionen laut vor, in die Kerzenflamme hinein.\n7. Falte den Zettel und lege ihn unter das Wasserglas. Lass ihn dort bis zum nächsten Vollmond.\n8. Danke dem Mond und lösche die Kerze (nicht pusten — mit den Fingern oder einem Löffel).',
      'sort_order': 1,
    },
    {
      'moon_phase': 'waxing_crescent',
      'title': 'Zunehmende Sichel: Nähre deine Saat',
      'description':
          'Die ersten zarten Mondtage. Deine Intentionen sind gesetzt, jetzt geht es ums bewusste Tun — kleine, kraftvolle Schritte in Richtung der Vision.',
      'steps':
          '1. Lies morgens deine Neumond-Intention erneut.\n2. Wähle EINE Handlung für heute, die diese Intention nährt.\n3. Visualisierung (5 min): Stell dir vor, wie deine Intention bereits Wirklichkeit ist. Fühle es im Körper.\n4. Sprich eine Affirmation laut aus: "Ich wachse im Einklang mit dem zunehmenden Licht."',
      'sort_order': 2,
    },
    {
      'moon_phase': 'first_quarter',
      'title': 'Erstes Viertel: Durch den Widerstand',
      'description':
          'Das Halbmond-Licht steht quer zur Sonne — Spannung und Entscheidung. Wo stößt du an Grenzen? Wo fordert dich das Leben zum Wachsen?',
      'steps':
          '1. Mach eine Liste: Welche Hindernisse sind zwischen mir und meiner Neumond-Intention aufgetaucht?\n2. Wähle EINES davon aus. Schreibe einen konkreten Umgang auf — nicht Vermeidung, sondern Begegnung.\n3. Dehn- oder Bewegungsübung (10 min), um körperliche Spannung zu lösen.\n4. Erinnere dich: "Widerstand ist der Weg." (nach Ryan Holiday)',
      'sort_order': 3,
    },
    {
      'moon_phase': 'waxing_gibbous',
      'title': 'Zunehmender Mond: Verfeinere und vertraue',
      'description':
          'Kurz vor Vollmond. Die Energie ist stark, aber noch nicht am Peak. Zeit, letzte Anpassungen vorzunehmen und Vertrauen zu üben.',
      'steps':
          '1. Überprüfe deine Neumond-Intention: Was brauchst du noch, um sie voll zu leben?\n2. Mache eine kleine Verbesserung (ein Gespräch, eine E-Mail, eine Entscheidung).\n3. Abendmeditation (10 min) mit Fokus auf Dankbarkeit für das, was bereits da ist.',
      'sort_order': 4,
    },
    {
      'moon_phase': 'full_moon',
      'title': 'Vollmond-Ritual: Loslassen und feiern',
      'description':
          'Der Höhepunkt des Mondzyklus. Volles Licht, volle Sicht, volle Kraft. Zeit, das zu feiern, was manifestiert wurde — und das loszulassen, was nicht mehr dient.',
      'steps':
          '1. Finde einen Platz draußen im Mondlicht (oder am Fenster).\n2. Hole deinen Neumond-Zettel hervor. Lies ihn laut. Was hat sich manifestiert? Was nicht — und warum?\n3. Nimm ein zweites Blatt. Schreibe: "Ich lasse los:" — und alles, was dich blockiert (Ängste, Groll, alte Muster).\n4. Verbrenne diesen Zettel sicher (Feuerschale, Kerze, Herd). Sprich: "Ich gebe dich dem Mond und dem Feuer zurück."\n5. Trinke das Wasser vom Neumond-Altar als Mondwasser.\n6. Schreibe drei Dinge in dein Journal, für die du dankbar bist.\n7. Mondbad: Stell einen Kristall (Bergkristall, Mondstein) übers Nacht ins Mondlicht zum Aufladen.',
      'sort_order': 5,
    },
    {
      'moon_phase': 'waning_gibbous',
      'title': 'Abnehmender Mond: Teile deine Weisheit',
      'description':
          'Die Fülle des Vollmonds wirkt noch nach. Zeit, zu geben — Wissen, Zuhören, Liebe — ohne etwas zurück zu erwarten.',
      'steps':
          '1. Schreibe einer Person eine ehrliche Wertschätzung (Nachricht, Brief, Gespräch).\n2. Teile etwas, das du gelernt hast — mit jemandem, der davon profitiert.\n3. Abendreflexion: "Was habe ich in diesem Zyklus gelernt, das ich weitergeben kann?"',
      'sort_order': 6,
    },
    {
      'moon_phase': 'last_quarter',
      'title': 'Letztes Viertel: Reinigen und entrümpeln',
      'description':
          'Das zweite Halbmond-Licht. Die Zeit der Entrümpelung — innerlich und äußerlich. Was trägst du noch mit dir, das du am Ende des Zyklus zurücklassen kannst?',
      'steps':
          '1. Wähle einen Bereich (Schublade, Inbox, Kalender, Beziehung) und entrümple 20 Minuten bewusst.\n2. Vergebe dir oder einer anderen Person innerlich (schriftlich oder still): "Ich entlasse dich aus meiner Erwartung."\n3. Reinigungsbad: Salzwasser-Fußbad oder Dusche mit der Intention, alles abzuwaschen, was nicht mehr zu dir gehört.',
      'sort_order': 7,
    },
    {
      'moon_phase': 'waning_crescent',
      'title': 'Abnehmende Sichel: Ruhen und lauschen',
      'description':
          'Die dunkelste Zeit vor dem neuen Anfang. Keine Kraft, die drückt — Einladung, zu ruhen, zu träumen, zu lauschen. Deine Intuition ist jetzt besonders klar.',
      'steps':
          '1. Gönn dir heute mindestens 60 Minuten ganz ohne Bildschirm und Input.\n2. Ein Bad, ein Spaziergang, ein Tee in Stille.\n3. Offene Frage an dich selbst, vor dem Einschlafen: "Was möchte beim nächsten Neumond durch mich entstehen?"\n4. Traum-Journal bereitlegen — heute könnten besonders klare Träume kommen.',
      'sort_order': 8,
    },
  ],
  'dream_symbols': [
    {
      'symbol_key': 'wasser',
      'symbol_name': 'Wasser',
      'category': 'element',
      'emoji': '💧',
      'keywords': <String>[
        'wasser',
        'h2o',
        'nass',
        'flüssig',
        'flut',
        'strömung',
      ],
      'meanings': <String, dynamic>{
        'jungian': 'Für Jung ist Wasser das häufigste Bild für das Unbewusste. '
            'Trübes Wasser kann zeigen, dass du etwas noch nicht siehst, '
            'klares, dass du näher dran bist.',
        'freudian':
            'Freud verband Wasser mit der Geburt. Wer im Traum ins Wasser '
                'geht, steigt für ihn oft aus ihm heraus.',
        'spiritual':
            'Viele deuten Wasser als Gefühle, die fließen oder sich stauen.',
        'shamanic':
            'Bei den Maori gehört zu jeder Familie ein Fluss, ein See oder '
                'eine Küste, von der man sagt: Das bin ich.',
        'germanic':
            'An der Wurzel des Weltenbaums liegt der Urdbrunnen. Dort sitzen '
                'die Nornen und bestimmen das Schicksal.',
      },
      'sort_order': 10,
    },
    {
      'symbol_key': 'meer',
      'symbol_name': 'Meer / Ozean',
      'category': 'element',
      'emoji': '🌊',
      'keywords': <String>[
        'meer',
        'ozean',
        'see-groß',
        'salzwasser',
        'küste',
        'brandung',
        'wellen',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Jung sah im Meer das Bild für alles, was Menschen seit jeher '
                'gemeinsam in sich tragen.',
        'freudian':
            'Freud führt einen Traum vom Meeresufer an und liest ihn als '
                'Traum von einer Geburt.',
        'spiritual':
            'Das Meer steht oft für Weite und für Gefühle, die größer sind '
                'als man selbst.',
        'shamanic': 'Bei den Inuit wohnt am Meeresgrund Sedna, die Mutter der '
            'Seetiere. Schamanen reisten zu ihr, wenn die Jagd ausblieb.',
        'germanic': 'Das Meer gehört dem Riesen Ägir und seiner Frau Ran, die '
            'Ertrunkene mit einem Netz zu sich holt.',
      },
      'sort_order': 11,
    },
    {
      'symbol_key': 'fluss',
      'symbol_name': 'Fluss',
      'category': 'element',
      'emoji': '🏞️',
      'keywords': <String>[
        'fluss',
        'bach',
        'strom',
        'strömung',
        'fließen',
        'flussbett',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Ein Fluss kann deinen Lebensweg zeigen. Gegen die Strömung zu '
                'schwimmen ist dann ein Bild für inneren Widerstand.',
        'freudian':
            'Freud sah in fließendem Wasser ein Bild für Geburt und für '
                'körperliche Bedürfnisse.',
        'spiritual':
            'Im alten China rät das Tao Te King, sich am Wasser ein Beispiel '
                'zu nehmen. Es gibt nach und kommt trotzdem ans Ziel.',
        'shamanic':
            'Bei den Ewenken in Sibirien verbindet ein großer Fluss die '
                'obere, die mittlere und die untere Welt.',
        'germanic':
            'Auf dem Weg ins Totenreich muss man in der Edda über den Fluss '
                'Gjöll.',
      },
      'sort_order': 12,
    },
    {
      'symbol_key': 'regen',
      'symbol_name': 'Regen',
      'category': 'element',
      'emoji': '🌧️',
      'keywords': <String>[
        'regen',
        'niederschlag',
        'schauer',
        'gewitter',
        'tropfen',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Regen nach langer Trockenheit kann heißen, dass sich etwas löst '
                'und wieder wächst.',
        'spiritual':
            'Viele verbinden Regen mit Weinen und mit dem Aufatmen danach.',
        'shamanic': 'Die Hopi tanzen mit den Kachinas für Regen, denn ohne ihn '
            'wächst in der Wüste kein Mais.',
        'germanic': 'Der Donnergott Thor bringt auch den Regen für die Felder.',
      },
      'sort_order': 13,
    },
    {
      'symbol_key': 'feuer',
      'symbol_name': 'Feuer',
      'category': 'element',
      'emoji': '🔥',
      'keywords': <String>[
        'feuer',
        'flammen',
        'brand',
        'verbrennen',
        'glut',
        'lagerfeuer',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Feuer verwandelt alles, was es berührt. Jung las es als Bild '
                'für starke Gefühle und für Wandel.',
        'freudian':
            'Freud verweist auf das Verbot, mit Feuer zu spielen, und auf '
                'das nächtliche Bettnässen der Kindheit.',
        'spiritual':
            'Feuer kann wärmen oder verbrennen. Frag dich, was davon dein '
                'Traum gezeigt hat.',
        'shamanic':
            'Bei vielen Völkern Sibiriens gibt man dem Feuer vom Essen ab, '
                'weil darin eine Schutzgeistin wohnt.',
        'germanic':
            'In der Edda beginnt die Welt aus Eis und aus dem Feuer von '
                'Muspelheim.',
      },
      'sort_order': 20,
    },
    {
      'symbol_key': 'kerze',
      'symbol_name': 'Kerze / Flamme',
      'category': 'element',
      'emoji': '🕯️',
      'keywords': <String>[
        'kerze',
        'flamme',
        'docht',
        'wachs',
        'licht-klein',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Ein kleines Licht im Dunkeln kann für deine eigene Einsicht '
                'stehen, auch wenn ringsum vieles unklar ist.',
        'spiritual':
            'Eine ruhige Flamme steht oft für Frieden, eine flackernde für '
                'Unruhe.',
        'germanic':
            'In vielen Gegenden stellte man an Allerseelen Lichter für die '
                'Verstorbenen auf.',
      },
      'sort_order': 21,
    },
    {
      'symbol_key': 'erde',
      'symbol_name': 'Erde / Boden',
      'category': 'element',
      'emoji': '🌍',
      'keywords': <String>[
        'erde',
        'boden',
        'acker',
        'erdboden',
        'humus',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Fester Boden kann zeigen, dass du in dir selbst Halt findest. '
                'Jung verband die Erde mit der Mutter.',
        'freudian':
            'Die Erde als Mutter kennt auch Freud, dazu das Grab, in das '
                'alles zurückkehrt.',
        'spiritual': 'Erde steht für Ruhe und für das Nahe und Wirkliche.',
        'shamanic':
            'In den Anden heißt die Erde Pachamama. Vor dem Trinken gießt '
                'man ihr den ersten Schluck hin.',
        'germanic':
            'Tacitus berichtet von der Göttin Nerthus, der Mutter Erde. Ihr '
                'Wagen fuhr durch das Land, und solange ruhten die Waffen.',
      },
      'sort_order': 30,
    },
    {
      'symbol_key': 'berg',
      'symbol_name': 'Berg',
      'category': 'element',
      'emoji': '⛰️',
      'keywords': <String>[
        'berg',
        'gipfel',
        'felsen-groß',
        'alpen',
        'höhe',
        'hügel',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Ein Aufstieg ist ein Bild für den Weg zu dir selbst. Er kostet '
                'Kraft, aber oben siehst du weiter.',
        'freudian':
            'Freud deutete Landschaften mit bewaldeten Bergen als Bilder des '
                'Körpers.',
        'spiritual':
            'Auf Bergen suchten Menschen in fast allen Religionen die Nähe '
                'zu Gott.',
        'shamanic':
            'In den Anden sind die Berge selbst lebendig. Sie heißen Apus '
                'und beschützen die Täler.',
        'germanic':
            'In den Bergen wohnen die Riesen. Der Dichtermet lag bei dem '
                'Riesen Suttung im Berg verborgen.',
      },
      'sort_order': 31,
    },
    {
      'symbol_key': 'stein',
      'symbol_name': 'Stein / Fels',
      'category': 'element',
      'emoji': '🪨',
      'keywords': <String>[
        'stein',
        'fels',
        'gestein',
        'brocken',
        'kiesel',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Stein verändert sich kaum. Jung baute selbst mit Steinen, um '
                'zur Ruhe zu kommen, und sah darin das Bleibende im Menschen.',
        'spiritual': 'Ein Stein kann Last sein oder Halt. Beides ist möglich.',
        'shamanic':
            'Für die Samen in Nordeuropa sind besondere Felsen heilig. Sie '
                'heißen Sieidi, und man brachte ihnen Gaben.',
        'germanic':
            'In Steine ritzte man Runen für die Toten, damit ihr Name bleibt.',
      },
      'sort_order': 32,
    },
    {
      'symbol_key': 'luft',
      'symbol_name': 'Luft',
      'category': 'element',
      'emoji': '🌬️',
      'keywords': <String>[
        'luft',
        'atem',
        'atmung',
        'atemluft',
        'sauerstoff',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Luft steht für Gedanken und für Freiheit. Schwere Luft im Traum '
                'kann heißen, dass dir etwas zu eng wird.',
        'spiritual':
            'In Indien heißt der Atem Prana, in China Qi. Beides meint '
                'zugleich Lebenskraft.',
        'shamanic':
            'Im Navajo heißt der Wind Nilchi. Er bewegt sich in allem, was '
                'atmet.',
        'germanic': 'Odin gab den ersten Menschen Ask und Embla den Atem.',
      },
      'sort_order': 40,
    },
    {
      'symbol_key': 'wind',
      'symbol_name': 'Wind / Sturm',
      'category': 'element',
      'emoji': '💨',
      'keywords': <String>[
        'wind',
        'sturm',
        'brise',
        'böe',
        'orkan',
        'tornado',
        'wehen',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Ein Sturm kann zeigen, dass in dir zwei Dinge gegeneinander '
                'ziehen.',
        'freudian':
            'Freud kam zu einem Traum der Untergang der spanischen Flotte in '
                'den Sinn. Auf einer alten Medaille steht, ein Wind habe sie '
                'zerstreut.',
        'spiritual':
            'Im Hebräischen bedeutet ein und dasselbe Wort Wind, Atem und '
                'Geist.',
        'shamanic':
            'Bei den Lakota kommt aus jeder der vier Himmelsrichtungen ein '
                'eigener Wind.',
        'germanic':
            'In stürmischen Winternächten zieht die Wilde Jagd durch die '
                'Luft, in manchen Gegenden führt Wodan sie an.',
      },
      'sort_order': 41,
    },
    {
      'symbol_key': 'wolke',
      'symbol_name': 'Wolken',
      'category': 'element',
      'emoji': '☁️',
      'keywords': <String>[
        'wolke',
        'wolken',
        'kumulus',
        'nebel',
        'dunst',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Wolken verdecken die Sonne, aber sie ziehen weiter. Vielleicht '
                'ist gerade etwas unklar.',
        'spiritual':
            'Wer Wolken betrachtet, sieht oft genau das, was ihn beschäftigt.',
        'germanic':
            'Die Edda erzählt, dass die Götter die Wolken aus dem Gehirn des '
                'Riesen Ymir machten.',
      },
      'sort_order': 42,
    },
    {
      'symbol_key': 'blitz',
      'symbol_name': 'Blitz / Donner',
      'category': 'element',
      'emoji': '⚡',
      'keywords': <String>[
        'blitz',
        'donner',
        'gewitter',
        'einschlag',
        'wetterleuchten',
      ],
      'meanings': <String, dynamic>{
        'jungian': 'Ein Blitz macht für einen Augenblick alles hell. So kommt '
            'manchmal auch eine Einsicht.',
        'spiritual': 'Blitze stehen oft für Überraschung und Schreck.',
        'shamanic':
            'Viele Völker Nordamerikas erzählen vom Donnervogel. Seine Augen '
                'blitzen, und seine Flügel donnern.',
        'germanic':
            'Wenn Thor mit seinem Wagen über den Himmel fährt und den Hammer '
                'wirft, blitzt und donnert es.',
      },
      'sort_order': 43,
    },
    {
      'symbol_key': 'schlange',
      'symbol_name': 'Schlange',
      'category': 'tier',
      'emoji': '🐍',
      'keywords': <String>[
        'schlange',
        'natter',
        'kobra',
        'python',
        'viper',
        'otter-wasser',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Die Schlange wirft ihre Haut ab und bleibt doch dieselbe. Für '
                'Jung ist sie ein Bild für Wandel und für etwas Fremdes in uns.',
        'freudian': 'Freud hielt sie für ein Bild der männlichen Sexualität.',
        'spiritual': 'Im Yoga schläft die Kraft Kundalini wie eine Schlange am '
            'unteren Ende der Wirbelsäule.',
        'shamanic':
            'In Australien erzählen viele Völker von der Regenbogenschlange, '
                'die Flüsse und Täler geformt hat.',
        'germanic':
            'Die Midgardschlange liegt im Meer rund um die ganze Erde und '
                'beißt sich in den Schwanz.',
      },
      'sort_order': 100,
    },
    {
      'symbol_key': 'wolf',
      'symbol_name': 'Wolf',
      'category': 'tier',
      'emoji': '🐺',
      'keywords': <String>[
        'wolf',
        'wölfe',
        'rudel',
        'wolfsrudel',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Der Wolf kann für eine wilde Kraft in dir stehen, die du lange '
                'gezähmt hast.',
        'freudian':
            'Ein Patient Freuds träumte als Kind von weißen Wölfen im Baum. '
                'Freud las darin die Angst vor dem Vater.',
        'spiritual':
            'Viele verbinden ihn mit Freiheit und mit der Treue zum Rudel.',
        'shamanic':
            'In Geschichten der Pawnee und anderer Völker der Prärie ist der '
                'Wolf ein Lehrer der Jagd.',
        'germanic':
            'Der Wolf Fenrir verschlingt am Ende der Zeit Odin. Zwei andere '
                'Wölfe, Geri und Freki, sitzen an seinem Tisch.',
      },
      'sort_order': 101,
    },
    {
      'symbol_key': 'adler',
      'symbol_name': 'Adler',
      'category': 'tier',
      'emoji': '🦅',
      'keywords': <String>[
        'adler',
        'greifvogel',
        'steinadler',
        'seeadler',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Der Adler sieht von oben das Ganze. Vielleicht tut dir gerade '
                'Abstand gut.',
        'spiritual': 'Er steht oft für Mut und für einen weiten Blick.',
        'shamanic':
            'Bei vielen Völkern Nordamerikas sind Adlerfedern heilig. Man '
                'bekommt sie als Ehre geschenkt.',
        'germanic':
            'In der Krone des Weltenbaums sitzt ein Adler, und zwischen '
                'seinen Augen ein Habicht.',
      },
      'sort_order': 102,
    },
    {
      'symbol_key': 'loewe',
      'symbol_name': 'Löwe',
      'category': 'tier',
      'emoji': '🦁',
      'keywords': <String>[
        'löwe',
        'loewe',
        'löwen',
        'loewen',
        'leu',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Ein Löwe kann deine eigene Stärke zeigen, auch die, vor der du '
                'dich fürchtest.',
        'freudian':
            'Freud erzählt von einem Mann, dem ein gelber Löwe im Traum '
                'erschien. Es war eine Porzellanfigur aus seiner Kindheit.',
        'spiritual': 'Er steht für Mut und für ein großes Herz.',
        'germanic': 'Löwen kannte man im Norden nur vom Hörensagen. Auf den '
            'Runenstein von Jelling ließ König Harald ein großes Tier mit '
            'Mähne setzen.',
      },
      'sort_order': 103,
    },
    {
      'symbol_key': 'pferd',
      'symbol_name': 'Pferd',
      'category': 'tier',
      'emoji': '🐴',
      'keywords': <String>[
        'pferd',
        'ross',
        'hengst',
        'stute',
        'fohlen',
        'pferde',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Das Pferd trägt dich, aber es hat einen eigenen Willen. Jung '
                'sah darin die Kraft des Körpers.',
        'freudian':
            'Wilde Pferde, vor denen man im Traum flieht, deutete Freud als '
                'eigene Triebe.',
        'spiritual': 'Es steht für Kraft und für den Wunsch nach Freiheit.',
        'shamanic': 'Bei den Burjaten und Jakuten nennt man die Trommel des '
            'Schamanen sein Pferd. Auf ihr reist er in andere Welten.',
        'germanic':
            'Odins Pferd Sleipnir hat acht Beine. Tacitus erzählt, dass man '
                'aus dem Wiehern weißer Pferde die Zukunft las.',
      },
      'sort_order': 104,
    },
    {
      'symbol_key': 'fisch',
      'symbol_name': 'Fisch',
      'category': 'tier',
      'emoji': '🐟',
      'keywords': <String>[
        'fisch',
        'fische',
        'karpfen',
        'forelle',
        'hecht',
        'schule',
      ],
      'meanings': <String, dynamic>{
        'jungian': 'Ein Fisch kommt aus der Tiefe an die Oberfläche. So taucht '
            'manchmal etwas auf, das lange verborgen war.',
        'spiritual':
            'Für die ersten Christen war der Fisch ein Erkennungszeichen.',
        'shamanic':
            'An der Nordwestküste Amerikas begrüßt man den ersten Lachs des '
                'Jahres mit einem Fest und gibt seine Gräten dem Fluss zurück.',
        'germanic':
            'Auf der Flucht vor den Göttern verwandelte sich Loki in einen '
                'Lachs.',
      },
      'sort_order': 105,
    },
    {
      'symbol_key': 'eule',
      'symbol_name': 'Eule',
      'category': 'tier',
      'emoji': '🦉',
      'keywords': <String>[
        'eule',
        'eulen',
        'uhu',
        'kauz',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Die Eule sieht im Dunkeln. Sie kann für ein Wissen stehen, das '
                'du noch nicht ausgesprochen hast.',
        'spiritual':
            'In Griechenland gehörte sie zu Athene, der Göttin der Klugheit.',
        'shamanic':
            'Bei den Navajo und manchen anderen Völkern gilt ihr Ruf als '
                'Warnung vor einem Tod.',
        'germanic':
            'Im deutschen Volksglauben rief der Steinkauz am Krankenzimmer '
                'angeblich: Komm mit.',
      },
      'sort_order': 106,
    },
    {
      'symbol_key': 'rabe',
      'symbol_name': 'Rabe / Krähe',
      'category': 'tier',
      'emoji': '🐦‍⬛',
      'keywords': <String>[
        'rabe',
        'raben',
        'krähe',
        'krähen',
        'corvus',
        'kolkrabe',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Der Rabe bringt manchmal eine unbequeme Nachricht. Vielleicht '
                'weißt du sie schon.',
        'spiritual':
            'Er steht für Klugheit und für das, was im Schatten liegt.',
        'shamanic':
            'Bei den Haida und Tlingit stahl der Rabe das Licht und schenkte '
                'es den Menschen.',
        'germanic': 'Hugin und Munin fliegen jeden Tag um die Welt und erzählen '
            'Odin, was geschieht. Ihre Namen bedeuten Gedanke und Erinnerung.',
      },
      'sort_order': 107,
    },
    {
      'symbol_key': 'hund',
      'symbol_name': 'Hund',
      'category': 'tier',
      'emoji': '🐕',
      'keywords': <String>[
        'hund',
        'hunde',
        'welpe',
        'köter',
        'hündin',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Der Hund steht für einen Instinkt, dem du vertrauen kannst.',
        'spiritual': 'Er steht für Treue und Freundschaft.',
        'shamanic':
            'Im alten Mexiko führte ein Hund die Toten über einen Fluss in '
                'die Unterwelt.',
        'germanic': 'Vor dem Totenreich bellt der Hund Garm.',
      },
      'sort_order': 108,
    },
    {
      'symbol_key': 'katze',
      'symbol_name': 'Katze',
      'category': 'tier',
      'emoji': '🐈',
      'keywords': <String>[
        'katze',
        'katzen',
        'kater',
        'katzenvieh',
        'mieze',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Eine Katze kommt und geht, wie sie will. Vielleicht braucht '
                'auch ein Teil von dir mehr Eigensinn.',
        'spiritual': 'Sie steht für Unabhängigkeit und feine Wahrnehmung.',
        'shamanic': 'In Ägypten war die Katze das Tier der Göttin Bastet. '
            'Verstorbene Katzen wurden einbalsamiert.',
        'germanic': 'Zwei Katzen ziehen den Wagen der Göttin Freya.',
      },
      'sort_order': 109,
    },
    {
      'symbol_key': 'spinne',
      'symbol_name': 'Spinne',
      'category': 'tier',
      'emoji': '🕷️',
      'keywords': <String>[
        'spinne',
        'spinnen',
        'kreuzspinne',
        'spinnennetz',
        'spinne-netz',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Die Spinne webt geduldig. Ihr Netz kann ein Werk sein, auf das '
                'du stolz bist, oder etwas, in dem du festhängst.',
        'freudian':
            'Freud deutete sie später als Bild einer Mutter, vor der man '
                'Angst hat.',
        'spiritual':
            'Sie steht für Geduld und dafür, dass alles zusammenhängt.',
        'shamanic':
            'Bei den Navajo lehrte die Spinnenfrau die Menschen das Weben. '
                'In Westafrika ist Anansi, die Spinne, der Held vieler '
                'Geschichten.',
      },
      'sort_order': 110,
    },
    {
      'symbol_key': 'schmetterling',
      'symbol_name': 'Schmetterling',
      'category': 'tier',
      'emoji': '🦋',
      'keywords': <String>[
        'schmetterling',
        'schmetterlinge',
        'falter',
        'nachtfalter',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Aus der Raupe wird etwas ganz anderes. Der Schmetterling ist '
                'das bekannteste Bild für Wandlung.',
        'freudian': 'In einem Kindertraum wachsen Geschwistern Flügel. Freud '
            'erinnert daran, dass die alten Griechen sich die Seele mit '
            'Schmetterlingsflügeln dachten.',
        'spiritual': 'Er steht für Leichtigkeit und einen neuen Abschnitt.',
        'shamanic': 'Im alten Mexiko glaubte man, dass gefallene Krieger als '
            'Schmetterlinge und Kolibris wiederkehren.',
      },
      'sort_order': 111,
    },
    {
      'symbol_key': 'mutter',
      'symbol_name': 'Mutter',
      'category': 'mensch',
      'emoji': '👩',
      'keywords': <String>[
        'mutter',
        'mama',
        'mami',
        'mutti',
        'mom',
        'muttersymbol',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Die Mutter im Traum ist nicht nur deine Mutter. Jung sah in ihr '
                'auch das Nährende und das Festhaltende.',
        'freudian':
            'Für Freud geht es um die frühe Nähe zu ihr, auch um Ärger, den '
                'man sich nicht eingesteht.',
        'spiritual':
            'Sie steht für Schutz und für die Frage, wie gut du für dich '
                'selbst sorgst.',
        'shamanic':
            'Die Irokesen zählen ihre Familie über die Mutter. Die ältesten '
                'Frauen bestimmen, wer sprechen darf.',
        'germanic':
            'In der Edda weckt der junge Svipdag seine tote Mutter Groa, und '
                'sie singt ihm neun Schutzlieder.',
      },
      'sort_order': 200,
    },
    {
      'symbol_key': 'vater',
      'symbol_name': 'Vater',
      'category': 'mensch',
      'emoji': '👨',
      'keywords': <String>[
        'vater',
        'papa',
        'papi',
        'dad',
        'vati',
        'vatersymbol',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Der Vater steht oft für Regeln und für den eigenen Platz in der '
                'Welt.',
        'freudian':
            'Freud sah in solchen Träumen den alten Wettstreit zwischen Sohn '
                'und Vater.',
        'spiritual': 'Er kann für Halt stehen oder für eine Erwartung, die du '
            'erfüllen möchtest.',
        'germanic':
            'Odin heißt Allvater. Er gibt viel für sein Wissen her und lässt '
                'seine Kinder oft allein.',
      },
      'sort_order': 201,
    },
    {
      'symbol_key': 'kind',
      'symbol_name': 'Kind',
      'category': 'mensch',
      'emoji': '🧒',
      'keywords': <String>[
        'kind',
        'kinder',
        'junge',
        'mädchen',
        'klein-kind',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Jung schrieb über das göttliche Kind. Es zeigt etwas Neues in '
                'dir, das noch wachsen will.',
        'freudian':
            'Freud fand in Träumen viele Wünsche aus der eigenen Kindheit '
                'wieder.',
        'spiritual':
            'Ein fröhliches Kind erinnert an Leichtigkeit, ein weinendes an '
                'etwas, das Trost braucht.',
      },
      'sort_order': 202,
    },
    {
      'symbol_key': 'baby',
      'symbol_name': 'Baby / Säugling',
      'category': 'mensch',
      'emoji': '👶',
      'keywords': <String>[
        'baby',
        'säugling',
        'neugeborenes',
        'bebi',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Ein Säugling kann für einen Anfang stehen, zum Beispiel für '
                'eine Idee oder eine neue Aufgabe.',
        'freudian':
            'Freud las manche dieser Träume als Wunsch nach einem Kind oder '
                'als Erinnerung an eine Geburt.',
        'spiritual': 'Etwas ist noch zart und braucht deinen Schutz.',
        'germanic':
            'Im Norden wurde ein Kind mit Wasser übergossen und bekam einen '
                'Namen. Erst dann gehörte es zur Familie.',
      },
      'sort_order': 203,
    },
    {
      'symbol_key': 'verstorbener',
      'symbol_name': 'Verstorbene Person',
      'category': 'mensch',
      'emoji': '👻',
      'keywords': <String>[
        'verstorbene',
        'toter',
        'tote',
        'geist',
        'ahne',
        'ahnen',
        'opa-tot',
        'oma-tot',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Die Person im Traum ist das Bild, das du von ihr in dir trägst. '
                'Ein Gespräch mit ihr kann trotzdem guttun.',
        'freudian':
            'Freud unterschied, ob man im Traum trauert oder nicht. Trauer '
                'im Traum deutete er als alten, verborgenen Wunsch.',
        'spiritual':
            'Viele Menschen erleben solche Träume als Besuch. Niemand kann '
                'dir sagen, was es war, aber der Trost ist echt.',
        'shamanic':
            'In Mexiko stellt man am Tag der Toten Blumen und Essen auf, '
                'damit die Verstorbenen den Weg finden.',
        'germanic':
            'In den isländischen Sagas kommen Tote oft im Traum und warnen '
                'ihre Verwandten.',
      },
      'sort_order': 204,
    },
    {
      'symbol_key': 'fremder',
      'symbol_name': 'Fremder / Unbekannter',
      'category': 'mensch',
      'emoji': '🕵️',
      'keywords': <String>[
        'fremder',
        'fremde',
        'unbekannter',
        'schatten-person',
        'fremdling',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Der Fremde zeigt oft eine Seite, die du an dir nicht magst oder '
                'noch nicht kennst.',
        'freudian': 'Freud bemerkte, dass in manchen Träumen fremde Leute dort '
            'stehen, wo eine vertraute Person gemeint ist.',
        'spiritual':
            'Im Hebräerbrief steht, dass mancher ohne es zu wissen einen '
                'Engel beherbergt hat.',
        'germanic':
            'Odin zieht als einäugiger Wanderer durch das Land und klopft an '
                'fremde Türen.',
      },
      'sort_order': 205,
    },
    {
      'symbol_key': 'geliebter',
      'symbol_name': 'Geliebte(r) / Partner(in)',
      'category': 'mensch',
      'emoji': '💑',
      'keywords': <String>[
        'geliebter',
        'geliebte',
        'partner',
        'partnerin',
        'freund-liebe',
        'freundin-liebe',
        'lover',
      ],
      'meanings': <String, dynamic>{
        'jungian': 'Für Jung trägt jeder Mensch ein inneres Bild vom anderen '
            'Geschlecht in sich. Im Traum bekommt es ein Gesicht.',
        'freudian':
            'Freud fragte, an wen aus früheren Jahren die Person erinnert.',
        'spiritual': 'Solche Träume sprechen von Nähe, die da ist oder fehlt.',
        'germanic':
            'Freya suchte ihren verschwundenen Mann in vielen Ländern und '
                'weinte goldene Tränen.',
      },
      'sort_order': 206,
    },
    {
      'symbol_key': 'ex_partner',
      'symbol_name': 'Ex-Partner / frühere Liebe',
      'category': 'mensch',
      'emoji': '💔',
      'keywords': <String>[
        'ex',
        'ex-partner',
        'ex-freund',
        'ex-freundin',
        'alte-liebe',
        'verflossene',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Vielleicht geht es weniger um die Person als um das, was du mit '
                'ihr gelebt hast.',
        'spiritual':
            'Das heißt nicht, dass ihr wieder zusammenkommen sollt. Oft '
                'verabschiedet sich der Traum nur noch einmal.',
      },
      'sort_order': 207,
    },
    {
      'symbol_key': 'freund',
      'symbol_name': 'Freund / Freundin',
      'category': 'mensch',
      'emoji': '👥',
      'keywords': <String>[
        'freund',
        'freundin',
        'kumpel',
        'kamerad',
        'buddy',
        'freunde',
      ],
      'meanings': <String, dynamic>{
        'jungian': 'Was du an ihm schätzt, hast du oft auch in dir.',
        'freudian':
            'In Freuds eigenen Träumen treten seine Freunde oft für jemand '
                'anderen auf.',
        'spiritual': 'Vielleicht wartet jemand darauf, dass du dich meldest.',
        'germanic':
            'Das alte Lied der Edda sagt: Geh oft zum Freund, denn auf dem '
                'Weg, den keiner geht, wächst Gestrüpp.',
      },
      'sort_order': 208,
    },
    {
      'symbol_key': 'lehrer',
      'symbol_name': 'Lehrer / Weise Figur',
      'category': 'mensch',
      'emoji': '🧙',
      'keywords': <String>[
        'lehrer',
        'lehrerin',
        'meister',
        'weiser',
        'weise',
        'guru',
        'mentor',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Jung nannte diese Gestalt den alten Weisen. Sie sagt oft etwas, '
                'das du tief in dir schon weißt.',
        'freudian': 'Hinter einem Lehrer sah Freud häufig den eigenen Vater.',
        'spiritual': 'Frag dich, welchen Rat du gern bekommen würdest.',
        'germanic': 'Odin holte sich Rat bei Mimir und gab dafür ein Auge.',
      },
      'sort_order': 209,
    },
    {
      'symbol_key': 'doppelgaenger',
      'symbol_name': 'Doppelgänger / Alter Ego',
      'category': 'mensch',
      'emoji': '👥',
      'keywords': <String>[
        'doppelgänger',
        'doppelgaenger',
        'alter-ego',
        'ich-selbst',
        'mein-doppel',
      ],
      'meanings': <String, dynamic>{
        'jungian': 'Du begegnest dir selbst. Vielleicht tut die andere Person '
            'etwas, das du dir nicht erlaubst.',
        'freudian':
            'Für Freud kehrt darin zurück, was man von sich abgespalten hat.',
        'spiritual':
            'Es kann um eine Entscheidung gehen, bei der du beide Wege in '
                'dir hast.',
        'germanic':
            'Im Norden hatte jeder Mensch eine Folgegeistin, die Fylgja. Man '
                'sah sie im Traum, oft als Tier.',
      },
      'sort_order': 210,
    },
    {
      'symbol_key': 'schatten_person',
      'symbol_name': 'Schatten-Figur (dunkle Gestalt)',
      'category': 'mensch',
      'emoji': '🕴️',
      'keywords': <String>[
        'schatten',
        'schattengestalt',
        'dunkle-figur',
        'schwarze-gestalt',
        'silhouette',
      ],
      'meanings': <String, dynamic>{
        'jungian': 'Jung nannte die ungeliebte Seite eines Menschen seinen '
            'Schatten. Er rät, sie kennenzulernen, statt vor ihr wegzulaufen.',
        'freudian': 'Freud sah darin eigene Wünsche, die man nicht haben will.',
        'spiritual':
            'Viele Menschen sehen dunkle Gestalten kurz vor dem Einschlafen '
                'oder beim Aufwachen. Das ist häufig und ungefährlich.',
        'germanic':
            'Im deutschen Volksglauben setzt sich nachts der Alb auf die '
                'Brust. Davon kommt das Wort Albtraum.',
      },
      'sort_order': 211,
    },
    {
      'symbol_key': 'fliegen',
      'symbol_name': 'Fliegen',
      'category': 'aktion',
      'emoji': '🕊️',
      'keywords': <String>[
        'fliegen',
        'schweben',
        'abheben',
        'flug',
        'flugtraum',
      ],
      'meanings': <String, dynamic>{
        'jungian': 'Wer fliegt, löst sich für einen Moment von allem Schweren.',
        'freudian':
            'Freud erinnerte an das Kind, das von Erwachsenen durch das '
                'Zimmer getragen wird. Jeder Mensch meint damit aber etwas '
                'anderes.',
        'spiritual':
            'Viele nutzen Flugträume, um zu merken, dass sie träumen. Das '
                'nennt man luzides Träumen.',
        'shamanic':
            'Schamanen der Tungusen und anderer Völker Sibiriens berichten '
                'von Reisen durch die Luft in eine obere Welt.',
        'germanic':
            'Freya besitzt ein Kleid aus Falkenfedern. Wer es trägt, kann '
                'fliegen.',
      },
      'sort_order': 300,
    },
    {
      'symbol_key': 'fallen',
      'symbol_name': 'Fallen / Sturz',
      'category': 'aktion',
      'emoji': '🕳️',
      'keywords': <String>[
        'fallen',
        'fallen-lassen',
        'sturz',
        'runterfallen',
        'abstürzen',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Im Fallen verlierst du den Halt. Vielleicht war etwas zu hoch '
                'angesetzt.',
        'freudian':
            'Freud hielt diese Träume für Angstträume und dachte bei Frauen '
                'an die Versuchung.',
        'spiritual':
            'Kurz nach dem Einschlafen zucken oft die Muskeln. Auch daraus '
                'entsteht ein Fallen im Traum.',
      },
      'sort_order': 301,
    },
    {
      'symbol_key': 'verfolgtwerden',
      'symbol_name': 'Verfolgt werden / Jagd',
      'category': 'aktion',
      'emoji': '🏃',
      'keywords': <String>[
        'verfolgt',
        'verfolgung',
        'jagd',
        'jemand-jagt',
        'fliehen',
        'hinterher',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Was dich jagt, gehört oft zu dir. Jung rät, stehen zu bleiben '
                'und zu fragen, was es will.',
        'freudian':
            'Auch Freud sah im Verfolger einen eigenen Trieb, vor dem man '
                'Angst hat.',
        'spiritual': 'Vielleicht schiebst du gerade etwas vor dir her.',
        'germanic':
            'Die Wilde Jagd zieht in den Raunächten über das Land. Wer ihr '
                'begegnet, soll sich flach auf den Boden legen.',
      },
      'sort_order': 302,
    },
    {
      'symbol_key': 'nackt',
      'symbol_name': 'Nacktheit in Öffentlichkeit',
      'category': 'aktion',
      'emoji': '🙈',
      'keywords': <String>[
        'nackt',
        'entblößt',
        'scham',
        'bloß',
        'unbekleidet',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Ohne Kleidung fehlt der Schutz vor den Blicken der anderen. Es '
                'geht darum, wie viel du von dir zeigst.',
        'freudian': 'Freud fiel auf, dass die anderen im Traum meist gar nicht '
            'hinschauen. Er sah darin eine Erinnerung an die Kindheit ohne '
            'Scham.',
        'spiritual':
            'Der Traum kann auch heißen, dass du dich nicht mehr verstellen '
                'magst.',
      },
      'sort_order': 303,
    },
    {
      'symbol_key': 'zaehne_verlieren',
      'symbol_name': 'Zähne verlieren',
      'category': 'aktion',
      'emoji': '🦷',
      'keywords': <String>[
        'zähne',
        'zahn',
        'zähne-verlieren',
        'zahnausfall',
        'zahnverlust',
        'zaehne',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Als Kind verliert man Zähne, wenn man größer wird. Der Traum '
                'kann einen solchen Übergang zeigen.',
        'freudian':
            'Freud brachte ihn mit Sexualität und mit Angst vor Verlust in '
                'Verbindung.',
        'spiritual':
            'Manche Menschen pressen nachts die Zähne zusammen. Dann träumt '
                'der Körper mit.',
        'germanic':
            'Im Volksglauben vieler Länder kündigte ein ausfallender Zahn '
                'einen Todesfall an. Das hat sich nie bestätigt.',
      },
      'sort_order': 304,
    },
    {
      'symbol_key': 'auto_unkontrollierbar',
      'symbol_name': 'Auto außer Kontrolle',
      'category': 'aktion',
      'emoji': '🚗',
      'keywords': <String>[
        'auto-kontrolle',
        'bremsen-versagen',
        'auto-fährt-alleine',
        'keine-bremse',
        'lenkrad',
      ],
      'meanings': <String, dynamic>{
        'jungian': 'Die Frage ist, wer gerade am Steuer deines Lebens sitzt.',
        'spiritual':
            'Vielleicht läuft etwas zu schnell. Dann hilft eine Pause.',
      },
      'sort_order': 305,
    },
    {
      'symbol_key': 'pruefung',
      'symbol_name': 'Prüfung / Examen',
      'category': 'aktion',
      'emoji': '📝',
      'keywords': <String>[
        'prüfung',
        'pruefung',
        'test',
        'examen',
        'klausur',
        'abschlussprüfung',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Der Traum fragt, ob du dich einer Aufgabe gewachsen fühlst.',
        'freudian':
            'Freud bemerkte, dass man fast immer von Prüfungen träumt, die '
                'man längst bestanden hat. Er las darin einen Trost.',
        'spiritual': 'Solche Träume kommen oft vor einem wichtigen Tag.',
        'germanic':
            'Odin prüft sich im Rätselstreit mit dem Riesen Wafthrudnir. Wer '
                'verliert, verliert seinen Kopf.',
      },
      'sort_order': 306,
    },
    {
      'symbol_key': 'zu_spaet',
      'symbol_name': 'Zu spät kommen',
      'category': 'aktion',
      'emoji': '⏰',
      'keywords': <String>[
        'zu-spät',
        'zu-spaet',
        'verspätung',
        'rennen',
        'verpassen',
        'zug-weg',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Dein eigenes Tempo passt vielleicht nicht zu dem, was andere '
                'erwarten.',
        'freudian':
            'Freud nannte Träume vom verpassten Zug Trostträume. Abreisen '
                'steht für ihn für den Tod, und du bist eben nicht abgereist.',
        'spiritual': 'Frag dich, ob die Eile von dir kommt oder von anderen.',
      },
      'sort_order': 307,
    },
    {
      'symbol_key': 'schwanger',
      'symbol_name': 'Schwanger sein',
      'category': 'aktion',
      'emoji': '🤰',
      'keywords': <String>[
        'schwanger',
        'schwangerschaft',
        'bauch-rund',
        'ungeboren',
        'baby-bauch',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Etwas wächst in dir heran. Das kann ein Plan sein oder eine '
                'neue Seite.',
        'freudian':
            'Freud dachte an einen Kinderwunsch oder an die Angst davor.',
        'spiritual':
            'Auch Männer und ältere Menschen träumen davon. Fast immer geht '
                'es um etwas Neues.',
      },
      'sort_order': 308,
    },
    {
      'symbol_key': 'verirren',
      'symbol_name': 'Sich verirren / den Weg verlieren',
      'category': 'aktion',
      'emoji': '🗺️',
      'keywords': <String>[
        'verirren',
        'verlaufen',
        'weg-nicht-finden',
        'orientierungslos',
        'labyrinth-irren',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Der alte Weg passt nicht mehr, und der neue ist noch nicht zu '
                'sehen.',
        'spiritual':
            'Bleib im Traum ruhig stehen und schau dich um. Das hilft auch '
                'am Tag.',
        'germanic': 'Im Märchen beginnt vieles damit, dass sich jemand im Wald '
            'verirrt.',
      },
      'sort_order': 309,
    },
    {
      'symbol_key': 'haus',
      'symbol_name': 'Haus',
      'category': 'ort',
      'emoji': '🏠',
      'keywords': <String>[
        'haus',
        'wohnung',
        'heim',
        'zuhause',
        'eigenes-haus',
      ],
      'meanings': <String, dynamic>{
        'jungian': 'Jung träumte selbst von einem Haus mit immer älteren '
            'Stockwerken. Er sah darin ein Bild der Seele.',
        'freudian':
            'Für Freud steht das Haus für den Körper und das Zimmer oft für '
                'eine Frau.',
        'spiritual':
            'Wie es im Haus aussieht, sagt oft etwas darüber, wie es dir '
                'geht.',
        'germanic':
            'In vielen Häusern wohnte nach altem Glauben ein Kobold oder '
                'Hausgeist. Man stellte ihm ein Schälchen Milch hin.',
      },
      'sort_order': 310,
    },
    {
      'symbol_key': 'tuer',
      'symbol_name': 'Tür',
      'category': 'objekt',
      'emoji': '🚪',
      'keywords': <String>[
        'tür',
        'tor',
        'eingang',
        'tuer',
        'türschwelle',
        'schwelle',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Eine offene Tür lädt ein, eine verschlossene bittet um Geduld.',
        'freudian': 'Freud hielt verschlossene Türen für ein sexuelles Bild.',
        'spiritual':
            'Eine Tür steht für einen Übergang. Du entscheidest, ob du gehst.',
        'germanic':
            'Das alte Lied der Edda rät, vor jedem Eintritt die Türen genau '
                'anzuschauen, weil man nie weiß, wer drinnen sitzt.',
      },
      'sort_order': 311,
    },
    {
      'symbol_key': 'treppe',
      'symbol_name': 'Treppe',
      'category': 'objekt',
      'emoji': '🪜',
      'keywords': <String>[
        'treppe',
        'stufen',
        'stiege',
        'stufe',
        'aufstieg-treppe',
        'abstieg-treppe',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Hinauf geht es zu neuen Einsichten, hinab zu alten Erinnerungen.',
        'freudian':
            'Freud las das Treppensteigen fast immer als sexuelles Bild, '
                'wegen des Rhythmus.',
        'spiritual':
            'Jakob sah im Traum eine Leiter bis in den Himmel, auf der Engel '
                'auf und ab gingen.',
        'shamanic':
            'Schamanen der Altaier steigen im Ritual auf eine Birke mit '
                'eingeschnittenen Stufen.',
        'germanic':
            'Am Stamm des Weltenbaums läuft das Eichhörnchen Ratatöskr auf '
                'und ab.',
      },
      'sort_order': 312,
    },
    {
      'symbol_key': 'tod',
      'symbol_name': 'Tod',
      'category': 'aktion',
      'emoji': '💀',
      'keywords': <String>[
        'tod',
        'sterben',
        'tot',
        'beerdigung',
        'sarg',
        'begräbnis',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Der Tod im Traum meint selten einen wirklichen Tod. Meist endet '
                'etwas, damit etwas anderes beginnen kann.',
        'freudian': 'Freud fiel auf, dass Kinder unter Totsein nur Fortsein '
            'verstehen. Daraus erklärte er manche Träume vom Tod naher '
            'Menschen.',
        'spiritual': 'Solche Träume erschrecken, aber sie sagen nichts voraus.',
        'germanic':
            'Im Norden zogen die Toten zu Hel, zu Ran ins Meer, zu Freya '
                'oder nach Walhall.',
      },
      'sort_order': 400,
    },
    {
      'symbol_key': 'blut',
      'symbol_name': 'Blut',
      'category': 'objekt',
      'emoji': '🫀',
      'keywords': <String>[
        'blut',
        'bluten',
        'blutung',
        'blutig',
      ],
      'meanings': <String, dynamic>{
        'jungian': 'Blut ist Lebenskraft. Wer im Traum blutet, gibt vielleicht '
            'mehr, als ihm guttut.',
        'spiritual': 'Es kann auch für Familie stehen, denn wir sprechen von '
            'Blutsverwandten.',
        'germanic':
            'Siegfried badet im Blut des Drachen und wird unverwundbar, bis '
                'auf eine Stelle an der Schulter.',
      },
      'sort_order': 401,
    },
    {
      'symbol_key': 'geld',
      'symbol_name': 'Geld',
      'category': 'objekt',
      'emoji': '💰',
      'keywords': <String>[
        'geld',
        'münze',
        'münzen',
        'geldbeutel',
        'reichtum',
        'lottogewinn',
        'schulden',
      ],
      'meanings': <String, dynamic>{
        'jungian': 'Geld steht für Wert. Vielleicht geht es darum, was du dir '
            'selbst wert bist.',
        'freudian': 'Freud verband Geld später mit Festhalten und Hergeben.',
        'spiritual':
            'Wer Geld findet, entdeckt vielleicht etwas Wertvolles an sich. '
                'Wer es verliert, hat oft Sorge um Sicherheit.',
        'germanic': 'Die erste Rune heißt Fehu. Das bedeutet Vieh und zugleich '
            'Besitz.',
      },
      'sort_order': 402,
    },
    {
      'symbol_key': 'mond',
      'symbol_name': 'Mond',
      'category': 'element',
      'emoji': '🌙',
      'keywords': <String>[
        'mond',
        'vollmond',
        'neumond',
        'mondlicht',
        'halbmond',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Der Mond leuchtet in der Nacht und verändert sich ständig. Er '
                'steht für Gefühle, die kommen und gehen.',
        'freudian':
            'In einem von Freud erzählten Traum spiegelt sich der Mond im '
                'Wasser. Er deutete ihn mit einem französischen Wortspiel.',
        'spiritual':
            'Viele verbinden ihn mit Intuition und mit dem Weiblichen.',
        'shamanic':
            'Im Inuit-Mythos jagt der Mond seine Schwester, die Sonne, über '
                'den Himmel.',
        'germanic':
            'Im Deutschen und Nordischen ist der Mond ein Mann. Er heißt '
                'Mani und flieht vor einem Wolf.',
      },
      'sort_order': 403,
    },
    {
      'symbol_key': 'sonne',
      'symbol_name': 'Sonne',
      'category': 'element',
      'emoji': '☀',
      'keywords': <String>[
        'sonne',
        'sonnenaufgang',
        'sonnenuntergang',
        'sonnenschein',
        'sonnenlicht',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Die Sonne steht für Bewusstsein. Im Licht siehst du, was vorher '
                'dunkel war.',
        'spiritual': 'Sie steht für Wärme und Zuversicht.',
        'shamanic':
            'Bei vielen Völkern der Prärie ist der Sonnentanz das wichtigste '
                'Fest des Jahres.',
        'germanic':
            'Die Sonne heißt Sol und ist eine Frau. Zwei Pferde ziehen ihren '
                'Wagen.',
      },
      'sort_order': 404,
    },
    {
      'symbol_key': 'bruecke',
      'symbol_name': 'Brücke',
      'category': 'ort',
      'emoji': '🔗',
      'keywords': <String>[
        'brücke',
        'brücken',
        'steg',
        'hängebrücke',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Eine Brücke verbindet zwei Seiten. Vielleicht bringst du gerade '
                'etwas zusammen.',
        'freudian': 'Freud zählte Landschaften mit Brücken zu den Bildern des '
            'Körpers.',
        'spiritual':
            'Sie steht für einen Übergang, bei dem du noch beide Ufer sehen '
                'kannst.',
        'germanic':
            'Der Regenbogen Bifröst ist die Brücke zwischen der Welt der '
                'Menschen und der Götter.',
      },
      'sort_order': 405,
    },
    {
      'symbol_key': 'zug',
      'symbol_name': 'Zug',
      'category': 'objekt',
      'emoji': '🧭',
      'keywords': <String>[
        'zug',
        'züge',
        'eisenbahn',
        'bahnhof',
        'bahnsteig',
        'lokomotive',
        'straßenbahn',
      ],
      'meanings': <String, dynamic>{
        'jungian': 'Ein Zug fährt auf festen Schienen, mit vielen anderen. Du '
            'bestimmst das Ziel, aber nicht den Weg.',
        'freudian':
            'Für Freud ist das Abreisen eines der sichersten Bilder für den '
                'Tod. Den Zug zu verpassen ist dann ein Trost.',
        'spiritual':
            'Frag dich, ob du in deinem Zug sitzt oder in dem der anderen.',
      },
      'sort_order': 406,
    },
    {
      'symbol_key': 'flugzeug',
      'symbol_name': 'Flugzeug',
      'category': 'objekt',
      'emoji': '🚀',
      'keywords': <String>[
        'flugzeug',
        'flughafen',
        'pilot',
        'flugzeugabsturz',
        'hubschrauber',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Du kommst schnell voran und hast doch keinen Boden unter den '
                'Füßen.',
        'freudian':
            'Zu Freuds Zeit war es das Luftschiff. Er nannte es ein ganz '
                'neues Traumsymbol für das Männliche.',
        'spiritual':
            'Ein Start zeigt oft Vorfreude, ein Absturz die Sorge, dass ein '
                'großer Plan scheitert.',
      },
      'sort_order': 407,
    },
    {
      'symbol_key': 'schluessel',
      'symbol_name': 'Schlüssel',
      'category': 'objekt',
      'emoji': '🗝️',
      'keywords': <String>[
        'schlüssel',
        'schlüsselbund',
        'schloss aufschließen',
        'aufschließen',
        'verschlossen',
      ],
      'meanings': <String, dynamic>{
        'jungian': 'Ein Schlüssel heißt, dass es eine Lösung gibt. Vielleicht '
            'hältst du sie schon in der Hand.',
        'freudian':
            'Schlüssel und Schloss waren für Freud ein Bild für Mann und '
                'Frau.',
        'spiritual':
            'Wer einen Schlüssel verliert, sucht oft den Zugang zu sich '
                'selbst.',
        'germanic': 'Im Norden trug die Hausherrin die Schlüssel am Gürtel. In '
            'Frauengräbern der Wikingerzeit fand man sie oft.',
      },
      'sort_order': 408,
    },
    {
      'symbol_key': 'hochzeit',
      'symbol_name': 'Hochzeit',
      'category': 'aktion',
      'emoji': '💍',
      'keywords': <String>[
        'hochzeit',
        'heirat',
        'heiraten',
        'trauung',
        'braut',
        'bräutigam',
        'brautkleid',
        'ehering',
      ],
      'meanings': <String, dynamic>{
        'jungian': 'Zwei Seiten kommen zusammen. Jung sah darin auch eine '
            'Verbindung in dir selbst.',
        'freudian':
            'Freud erzählt solche Träume als Wunsch, manchmal auch als Angst '
                'vor der Bindung.',
        'spiritual':
            'Es kann um ein Versprechen gehen, auch um eines, das du dir '
                'selbst gibst.',
        'germanic':
            'Um seinen Hammer zurückzuholen, zog Thor ein Brautkleid an und '
                'ließ sich als Freya verheiraten.',
      },
      'sort_order': 409,
    },
    {
      'symbol_key': 'baer',
      'symbol_name': 'Bär',
      'category': 'tier',
      'emoji': '🐻',
      'keywords': <String>[
        'bär',
        'bären',
        'braunbär',
        'eisbär',
        'bärin',
      ],
      'meanings': <String, dynamic>{
        'jungian': 'Der Bär ist stark und zieht sich doch monatelang zurück. '
            'Vielleicht brauchst du beides.',
        'spiritual': 'Er steht für Kraft, Ruhe und Schutz.',
        'shamanic':
            'Die Ainu in Japan und die Chanten in Sibirien feierten für ihn '
                'große Feste. Sie sahen in ihm einen Gast aus der Welt der '
                'Götter.',
        'germanic': 'Berserker heißt wahrscheinlich Bärenhemd. So nannte man '
            'Krieger, die wie im Rausch kämpften.',
      },
      'sort_order': 410,
    },
    {
      'symbol_key': 'maus',
      'symbol_name': 'Maus',
      'category': 'tier',
      'emoji': '🐾',
      'keywords': <String>[
        'maus',
        'mäuse',
        'ratte',
        'ratten',
        'mäuschen',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Eine kleine Sorge kann überall hinkommen. Schau hin, bevor es '
                'viele werden.',
        'spiritual': 'Mäuse stehen für das Kleine, das man leicht übersieht.',
        'germanic':
            'In deutschen Sagen schlüpft die Seele eines Schlafenden als '
                'Maus aus dem Mund.',
      },
      'sort_order': 411,
    },
    {
      'symbol_key': 'toilette',
      'symbol_name': 'Toilette',
      'category': 'ort',
      'emoji': '🔒',
      'keywords': <String>[
        'toilette',
        'klo',
        'wc',
        'abort',
        'badezimmer',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Auch die Seele muss etwas loswerden. Fehlt die Tür, fehlt dir '
                'vielleicht ein geschützter Raum.',
        'freudian':
            'Freud hielt diese Träume meist für einen Weckreiz. Der Körper '
                'meldet sich, und der Traum will weiterschlafen.',
        'spiritual': 'Oft musst du nur wirklich auf die Toilette.',
      },
      'sort_order': 412,
    },
    {
      'symbol_key': 'schule',
      'symbol_name': 'Schule',
      'category': 'ort',
      'emoji': '🎓',
      'keywords': <String>[
        'schulhof',
        'klassenzimmer',
        'schulzeit',
        'unterricht',
        'in der schule',
        'zur schule',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Du lernst noch etwas. Vielleicht meldet sich auch eine alte '
                'Regel, an die du dich noch hältst.',
        'freudian':
            'Freud verband Schulträume mit der Angst vor Strafe, die man als '
                'Kind hatte.',
        'spiritual': 'Oft kommt der Traum, wenn man bewertet wird.',
      },
      'sort_order': 413,
    },
    {
      'symbol_key': 'telefon',
      'symbol_name': 'Telefon',
      'category': 'objekt',
      'emoji': '💬',
      'keywords': <String>[
        'telefon',
        'handy',
        'smartphone',
        'anruf',
        'telefonieren',
        'angerufen',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Jemand will dich erreichen, oder du ihn. Es kann auch ein Teil '
                'von dir selbst sein.',
        'spiritual':
            'Geht das Telefon nicht, fehlt vielleicht gerade das richtige '
                'Wort.',
      },
      'sort_order': 414,
    },
    {
      'symbol_key': 'spiegel',
      'symbol_name': 'Spiegel',
      'category': 'objekt',
      'emoji': '🪞',
      'keywords': <String>[
        'spiegel',
        'spiegelbild',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Im Spiegel siehst du dich, wie du dir selbst vorkommst. Das '
                'Bild im Traum ist oft strenger als die Wirklichkeit.',
        'spiritual':
            'Viele nutzen Spiegel als Zeichen, dass sie träumen, denn im '
                'Traum stimmt das Spiegelbild oft nicht.',
        'shamanic': 'Bei den Mongolen und Mandschu trugen Schamanen runde '
            'Metallspiegel auf dem Gewand, um böse Kräfte abzuwehren.',
        'germanic': 'Nach einem Todesfall verhängte man in vielen Häusern die '
            'Spiegel.',
      },
      'sort_order': 415,
    },
    {
      'symbol_key': 'krieg',
      'symbol_name': 'Krieg',
      'category': 'aktion',
      'emoji': '⚔️',
      'keywords': <String>[
        'krieg',
        'schlacht',
        'bomben',
        'soldaten',
        'schießerei',
        'bombe',
        'soldat',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Zwei Seiten in dir kämpfen. Oft hilft es schon, beide anzuhören.',
        'spiritual':
            'Auch Nachrichten und Filme wandern in Träume. Wer selbst Krieg '
                'erlebt hat, träumt oft noch lange davon. Dann kann eine '
                'Beratung guttun.',
        'germanic':
            'Auf dem Feld von Vigrid kämpfen am Ende der Zeit Götter und '
                'Riesen. Danach steigt eine neue, grüne Erde auf.',
      },
      'sort_order': 416,
    },
    {
      'symbol_key': 'haare',
      'symbol_name': 'Haare',
      'category': 'objekt',
      'emoji': '👑',
      'keywords': <String>[
        'haare',
        'haar',
        'haarausfall',
        'frisur',
        'glatze',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Haare zeigen, wie du gesehen werden willst. Ein neuer Schnitt '
                'steht oft für einen neuen Abschnitt.',
        'freudian': 'Das Abschneiden der Haare las Freud als Bild für Verlust.',
        'spiritual': 'In der Bibel verliert Simson mit den Haaren seine Kraft.',
        'shamanic':
            'Bei vielen Völkern Nordamerikas ist langes Haar ein Zeichen der '
                'Verbundenheit. Man schneidet es in der Trauer ab.',
        'germanic':
            'Loki schor der Göttin Sif das Haar. Zur Strafe musste er ihr '
                'neues aus Gold besorgen.',
      },
      'sort_order': 417,
    },
    {
      'symbol_key': 'kirche',
      'symbol_name': 'Kirche',
      'category': 'ort',
      'emoji': '⛪',
      'keywords': <String>[
        'kirche',
        'dom',
        'kapelle',
        'tempel',
        'moschee',
        'synagoge',
        'altar',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Ein heiliger Raum kann für das stehen, was dir wirklich wichtig '
                'ist.',
        'freudian':
            'In einem Traum, den Freud abdruckt, steht die Kirche für den '
                'Körper einer Frau.',
        'spiritual':
            'Der Traum fragt, woran du glaubst und wo du Stille findest.',
      },
      'sort_order': 418,
    },
    {
      'symbol_key': 'friedhof',
      'symbol_name': 'Friedhof',
      'category': 'ort',
      'emoji': '⚱',
      'keywords': <String>[
        'friedhof',
        'grab',
        'gräber',
        'grabstein',
        'gruft',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Hier liegt etwas, das vorbei ist. Vielleicht möchtest du es '
                'noch einmal besuchen.',
        'spiritual': 'Der Traum kann Trauer zeigen, aber auch Frieden.',
        'germanic':
            'Auf den Gräbern der Vorfahren saßen Menschen im Norden manchmal '
                'die ganze Nacht und hofften auf Rat.',
      },
      'sort_order': 419,
    },
    {
      'symbol_key': 'insel',
      'symbol_name': 'Insel',
      'category': 'ort',
      'emoji': '🌴',
      'keywords': <String>[
        'insel',
        'inseln',
        'eiland',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Auf einer Insel bist du für dich. Das kann Erholung sein oder '
                'Einsamkeit.',
        'spiritual':
            'Viele Kulturen erzählen von glücklichen Inseln im Westen, auf '
                'denen niemand alt wird.',
      },
      'sort_order': 420,
    },
    {
      'symbol_key': 'keller',
      'symbol_name': 'Keller',
      'category': 'ort',
      'emoji': '🕯',
      'keywords': <String>[
        'keller',
        'kellertreppe',
        'gewölbe',
        'untergeschoss',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Im Keller liegt, was man weggeräumt hat. In Jungs berühmtem '
                'Haustraum lagen ganz unten uralte Schädel.',
        'spiritual':
            'Nimm im Traum ein Licht mit. Oft ist dort weniger Schlimmes, '
                'als man denkt.',
      },
      'sort_order': 421,
    },
    {
      'symbol_key': 'schiff',
      'symbol_name': 'Schiff',
      'category': 'objekt',
      'emoji': '⚓',
      'keywords': <String>[
        'schiff',
        'boot',
        'segelboot',
        'kahn',
        'dampfer',
        'fähre',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Ein Schiff trägt dich über etwas Tiefes. Es zeigt, wie sicher '
                'du dich dabei fühlst.',
        'freudian':
            'Freud erwähnt Schiffe in Wunschträumen von Polarforschern, die '
                'auf Nachricht warteten.',
        'spiritual': 'Es steht für eine Reise, die Zeit braucht.',
        'germanic':
            'In Oseberg in Norwegen fand man zwei Frauen, die man mit ihrem '
                'Schiff begraben hatte.',
      },
      'sort_order': 422,
    },
    {
      'symbol_key': 'garten',
      'symbol_name': 'Garten',
      'category': 'ort',
      'emoji': '🌻',
      'keywords': <String>[
        'garten',
        'gärten',
        'beet',
        'blumenbeet',
        'gemüsegarten',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Ein Garten zeigt, was du pflegst. Auch das Unkraut gehört dazu.',
        'spiritual':
            'Das Wort Paradies bedeutete im alten Persischen einen umzäunten '
                'Garten.',
        'germanic':
            'Die Göttin Idun hütet die Äpfel, die die Götter jung halten.',
      },
      'sort_order': 423,
    },
    {
      'symbol_key': 'uhr',
      'symbol_name': 'Uhr',
      'category': 'objekt',
      'emoji': '⏰',
      'keywords': <String>[
        'uhr',
        'uhren',
        'wecker',
        'armbanduhr',
        'standuhr',
        'kirchturmuhr',
      ],
      'meanings': <String, dynamic>{
        'jungian': 'Die Uhr fragt, wie du mit deiner Zeit umgehst.',
        'spiritual':
            'In Träumen springt die Zeit oft hin und her. Schau zweimal hin, '
                'dann merkst du vielleicht, dass du träumst.',
      },
      'sort_order': 424,
    },
    {
      'symbol_key': 'brief',
      'symbol_name': 'Brief',
      'category': 'objekt',
      'emoji': '📜',
      'keywords': <String>[
        'brief',
        'briefe',
        'postbote',
        'briefumschlag',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Eine Nachricht ist unterwegs, vielleicht von dir an dich selbst.',
        'freudian':
            'Freud nennt den Brief als Beispiel dafür, wie alte Traumbücher '
                'jedes Bild mit einer festen Bedeutung versehen. Er hielt das '
                'für falsch.',
        'spiritual':
            'Ein ungeöffneter Brief zeigt oft etwas, das du lieber nicht '
                'wissen möchtest.',
      },
      'sort_order': 425,
    },
    {
      'symbol_key': 'maske',
      'symbol_name': 'Maske',
      'category': 'objekt',
      'emoji': '🎭',
      'keywords': <String>[
        'maske',
        'masken',
        'maskiert',
        'verkleidet',
        'verkleidung',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Jung nannte das Gesicht, das wir anderen zeigen, Persona. Das '
                'Wort kommt von der Maske im Theater.',
        'spiritual':
            'Es kann angenehm sein, eine Rolle zu spielen. Anstrengend wird '
                'es, wenn man sie nie ablegt.',
        'shamanic':
            'Bei den Yupik in Alaska stellten Holzmasken die Geister der '
                'Tiere dar, die man im Tanz einlud.',
        'germanic':
            'Im Alpenraum laufen im Winter die Perchten mit geschnitzten '
                'Masken.',
      },
      'sort_order': 426,
    },
    {
      'symbol_key': 'wald',
      'symbol_name': 'Wald',
      'category': 'ort',
      'emoji': '🌲',
      'keywords': <String>[
        'wald',
        'wälder',
        'dickicht',
        'lichtung',
        'urwald',
        'dschungel',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Im Wald sieht man nicht weit. Er steht für das, was in dir noch '
                'unerforscht ist.',
        'freudian':
            'In einem Traum bei Freud steht ein dichter Wald für den Körper.',
        'spiritual':
            'Für viele ist er ein Ort der Erholung. Achte darauf, wie er '
                'sich angefühlt hat.',
        'shamanic':
            'Die Mbuti im Kongo nennen den Wald Vater und Mutter, weil er '
                'ihnen alles gibt.',
        'germanic': 'Tacitus schreibt, dass die Germanen keine Tempel bauten, '
            'sondern Haine für heilig hielten.',
      },
      'sort_order': 427,
    },
    {
      'symbol_key': 'schnee',
      'symbol_name': 'Schnee',
      'category': 'element',
      'emoji': '❄️',
      'keywords': <String>[
        'schnee',
        'verschneit',
        'schneesturm',
        'gletscher',
        'frost',
        'schneit',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Schnee macht alles still. Vielleicht ruht etwas, vielleicht ist '
                'ein Gefühl eingefroren.',
        'freudian':
            'Freud berichtet von einem Forscher, der von zwei Eidechsen im '
                'Schnee träumte und sich später an die Vorlage erinnerte.',
        'spiritual':
            'Er steht für einen neuen Anfang, weil noch keine Spur zu sehen '
                'ist.',
        'germanic':
            'Die Riesin Skadi jagt auf Skiern durch die verschneiten Berge.',
      },
      'sort_order': 428,
    },
    {
      'symbol_key': 'aufzug',
      'symbol_name': 'Aufzug',
      'category': 'objekt',
      'emoji': '⛓',
      'keywords': <String>[
        'aufzug',
        'fahrstuhl',
        'lift',
        'rolltreppe',
      ],
      'meanings': <String, dynamic>{
        'jungian':
            'Es geht schnell hinauf oder hinab, ohne dass du etwas tust. '
                'Bleibt er stecken, geht es vielleicht gerade nicht weiter.',
        'spiritual':
            'Enge und Höhe machen vielen Menschen Angst. Dann träumt die '
                'Angst mit.',
      },
      'sort_order': 429,
    },
  ],
  'chakra_symptoms': [
    {
      'chakra_number': 1,
      'chakra_name': 'Wurzelchakra',
      'chakra_color': '#F44336',
      'chakra_emoji': '🔴',
      'symptom_category': 'körperlich',
      'symptom_text': 'Rückenschmerzen im unteren Bereich oder Ischias',
      'weight': 3,
      'sort_order': 10,
      'id': '00000000-0000-4000-8000-000000000001',
    },
    {
      'chakra_number': 1,
      'chakra_name': 'Wurzelchakra',
      'chakra_color': '#F44336',
      'chakra_emoji': '🔴',
      'symptom_category': 'körperlich',
      'symptom_text': 'Probleme mit Beinen, Knien oder Füßen',
      'weight': 2,
      'sort_order': 11,
      'id': '00000000-0000-4000-8000-000000000002',
    },
    {
      'chakra_number': 1,
      'chakra_name': 'Wurzelchakra',
      'chakra_color': '#F44336',
      'chakra_emoji': '🔴',
      'symptom_category': 'emotional',
      'symptom_text': 'Ständige Existenzangst oder Angst vor dem Morgen',
      'weight': 3,
      'sort_order': 12,
      'id': '00000000-0000-4000-8000-000000000003',
    },
    {
      'chakra_number': 1,
      'chakra_name': 'Wurzelchakra',
      'chakra_color': '#F44336',
      'chakra_emoji': '🔴',
      'symptom_category': 'emotional',
      'symptom_text': 'Gefühl von Unsicherheit und fehlendem Fundament',
      'weight': 3,
      'sort_order': 13,
      'id': '00000000-0000-4000-8000-000000000004',
    },
    {
      'chakra_number': 1,
      'chakra_name': 'Wurzelchakra',
      'chakra_color': '#F44336',
      'chakra_emoji': '🔴',
      'symptom_category': 'mental',
      'symptom_text': 'Gedankenkarussell um Geld, Wohnen, Überleben',
      'weight': 2,
      'sort_order': 14,
      'id': '00000000-0000-4000-8000-000000000005',
    },
    {
      'chakra_number': 1,
      'chakra_name': 'Wurzelchakra',
      'chakra_color': '#F44336',
      'chakra_emoji': '🔴',
      'symptom_category': 'mental',
      'symptom_text': 'Schwierigkeiten, im Hier und Jetzt präsent zu sein',
      'weight': 2,
      'sort_order': 15,
      'id': '00000000-0000-4000-8000-000000000006',
    },
    {
      'chakra_number': 1,
      'chakra_name': 'Wurzelchakra',
      'chakra_color': '#F44336',
      'chakra_emoji': '🔴',
      'symptom_category': 'spirituell',
      'symptom_text': 'Gefühl, nicht zur Erde zu gehören oder fehl am Platz',
      'weight': 2,
      'sort_order': 16,
      'id': '00000000-0000-4000-8000-000000000007',
    },
    {
      'chakra_number': 1,
      'chakra_name': 'Wurzelchakra',
      'chakra_color': '#F44336',
      'chakra_emoji': '🔴',
      'symptom_category': 'spirituell',
      'symptom_text': 'Unfähigkeit, sich zu erden oder zu zentrieren',
      'weight': 2,
      'sort_order': 17,
      'id': '00000000-0000-4000-8000-000000000008',
    },
    {
      'chakra_number': 2,
      'chakra_name': 'Sakralchakra',
      'chakra_color': '#FF9800',
      'chakra_emoji': '🟠',
      'symptom_category': 'körperlich',
      'symptom_text': 'Probleme im Unterleib, Blase oder Nieren',
      'weight': 3,
      'sort_order': 20,
      'id': '00000000-0000-4000-8000-000000000009',
    },
    {
      'chakra_number': 2,
      'chakra_name': 'Sakralchakra',
      'chakra_color': '#FF9800',
      'chakra_emoji': '🟠',
      'symptom_category': 'körperlich',
      'symptom_text': 'Sexuelle Dysfunktion oder Schmerzen',
      'weight': 2,
      'sort_order': 21,
      'id': '00000000-0000-4000-8000-000000000010',
    },
    {
      'chakra_number': 2,
      'chakra_name': 'Sakralchakra',
      'chakra_color': '#FF9800',
      'chakra_emoji': '🟠',
      'symptom_category': 'emotional',
      'symptom_text': 'Gefühlstaubheit oder emotionale Überwältigung',
      'weight': 3,
      'sort_order': 22,
      'id': '00000000-0000-4000-8000-000000000011',
    },
    {
      'chakra_number': 2,
      'chakra_name': 'Sakralchakra',
      'chakra_color': '#FF9800',
      'chakra_emoji': '🟠',
      'symptom_category': 'emotional',
      'symptom_text': 'Schuldgefühle rund um Genuss, Sexualität oder Körper',
      'weight': 3,
      'sort_order': 23,
      'id': '00000000-0000-4000-8000-000000000012',
    },
    {
      'chakra_number': 2,
      'chakra_name': 'Sakralchakra',
      'chakra_color': '#FF9800',
      'chakra_emoji': '🟠',
      'symptom_category': 'mental',
      'symptom_text': 'Kreativitätsblockade – Ideen fließen nicht',
      'weight': 2,
      'sort_order': 24,
      'id': '00000000-0000-4000-8000-000000000013',
    },
    {
      'chakra_number': 2,
      'chakra_name': 'Sakralchakra',
      'chakra_color': '#FF9800',
      'chakra_emoji': '🟠',
      'symptom_category': 'mental',
      'symptom_text': 'Zwanghaftes Kontrollbedürfnis in Beziehungen',
      'weight': 2,
      'sort_order': 25,
      'id': '00000000-0000-4000-8000-000000000014',
    },
    {
      'chakra_number': 2,
      'chakra_name': 'Sakralchakra',
      'chakra_color': '#FF9800',
      'chakra_emoji': '🟠',
      'symptom_category': 'spirituell',
      'symptom_text': 'Schwierigkeiten, dem Leben und dem Fluss zu vertrauen',
      'weight': 2,
      'sort_order': 26,
      'id': '00000000-0000-4000-8000-000000000015',
    },
    {
      'chakra_number': 2,
      'chakra_name': 'Sakralchakra',
      'chakra_color': '#FF9800',
      'chakra_emoji': '🟠',
      'symptom_category': 'spirituell',
      'symptom_text':
          'Abgetrenntheit von Freude und spielerischer Leichtigkeit',
      'weight': 2,
      'sort_order': 27,
      'id': '00000000-0000-4000-8000-000000000016',
    },
    {
      'chakra_number': 3,
      'chakra_name': 'Solarplexuschakra',
      'chakra_color': '#FFEB3B',
      'chakra_emoji': '🟡',
      'symptom_category': 'körperlich',
      'symptom_text': 'Verdauungsprobleme, Magenprobleme oder Sodbrennen',
      'weight': 3,
      'sort_order': 30,
      'id': '00000000-0000-4000-8000-000000000017',
    },
    {
      'chakra_number': 3,
      'chakra_name': 'Solarplexuschakra',
      'chakra_color': '#FFEB3B',
      'chakra_emoji': '🟡',
      'symptom_category': 'körperlich',
      'symptom_text':
          'Chronische Müdigkeit oder Erschöpfung ohne klare Ursache',
      'weight': 2,
      'sort_order': 31,
      'id': '00000000-0000-4000-8000-000000000018',
    },
    {
      'chakra_number': 3,
      'chakra_name': 'Solarplexuschakra',
      'chakra_color': '#FFEB3B',
      'chakra_emoji': '🟡',
      'symptom_category': 'emotional',
      'symptom_text': 'Geringes Selbstwertgefühl oder ständige Selbstkritik',
      'weight': 3,
      'sort_order': 32,
      'id': '00000000-0000-4000-8000-000000000019',
    },
    {
      'chakra_number': 3,
      'chakra_name': 'Solarplexuschakra',
      'chakra_color': '#FFEB3B',
      'chakra_emoji': '🟡',
      'symptom_category': 'emotional',
      'symptom_text': 'Machtlosigkeit oder Opferhaltung im Alltag',
      'weight': 3,
      'sort_order': 33,
      'id': '00000000-0000-4000-8000-000000000020',
    },
    {
      'chakra_number': 3,
      'chakra_name': 'Solarplexuschakra',
      'chakra_color': '#FFEB3B',
      'chakra_emoji': '🟡',
      'symptom_category': 'mental',
      'symptom_text':
          'Entscheidungsunfähigkeit oder anhaltende Unentschlossenheit',
      'weight': 2,
      'sort_order': 34,
      'id': '00000000-0000-4000-8000-000000000021',
    },
    {
      'chakra_number': 3,
      'chakra_name': 'Solarplexuschakra',
      'chakra_color': '#FFEB3B',
      'chakra_emoji': '🟡',
      'symptom_category': 'mental',
      'symptom_text': 'Perfektionismus und Angst vor Fehlern',
      'weight': 2,
      'sort_order': 35,
      'id': '00000000-0000-4000-8000-000000000022',
    },
    {
      'chakra_number': 3,
      'chakra_name': 'Solarplexuschakra',
      'chakra_color': '#FFEB3B',
      'chakra_emoji': '🟡',
      'symptom_category': 'spirituell',
      'symptom_text': 'Schwierigkeiten, die eigene Kraft und Mitte zu spüren',
      'weight': 2,
      'sort_order': 36,
      'id': '00000000-0000-4000-8000-000000000023',
    },
    {
      'chakra_number': 3,
      'chakra_name': 'Solarplexuschakra',
      'chakra_color': '#FFEB3B',
      'chakra_emoji': '🟡',
      'symptom_category': 'spirituell',
      'symptom_text': 'Gefühl, dass andere über das eigene Leben bestimmen',
      'weight': 2,
      'sort_order': 37,
      'id': '00000000-0000-4000-8000-000000000024',
    },
    {
      'chakra_number': 4,
      'chakra_name': 'Herzchakra',
      'chakra_color': '#4CAF50',
      'chakra_emoji': '💚',
      'symptom_category': 'körperlich',
      'symptom_text': 'Herz-Kreislauf-Beschwerden, Herzrasen oder Brustenge',
      'weight': 3,
      'sort_order': 40,
      'id': '00000000-0000-4000-8000-000000000025',
    },
    {
      'chakra_number': 4,
      'chakra_name': 'Herzchakra',
      'chakra_color': '#4CAF50',
      'chakra_emoji': '💚',
      'symptom_category': 'körperlich',
      'symptom_text': 'Probleme mit Lunge, Bronchien oder häufige Erkältungen',
      'weight': 2,
      'sort_order': 41,
      'id': '00000000-0000-4000-8000-000000000026',
    },
    {
      'chakra_number': 4,
      'chakra_name': 'Herzchakra',
      'chakra_color': '#4CAF50',
      'chakra_emoji': '💚',
      'symptom_category': 'emotional',
      'symptom_text': 'Schwierigkeiten zu lieben oder Liebe anzunehmen',
      'weight': 3,
      'sort_order': 42,
      'id': '00000000-0000-4000-8000-000000000027',
    },
    {
      'chakra_number': 4,
      'chakra_name': 'Herzchakra',
      'chakra_color': '#4CAF50',
      'chakra_emoji': '💚',
      'symptom_category': 'emotional',
      'symptom_text':
          'Bitterkeit, Groll oder alte Verletzungen, die nicht heilen',
      'weight': 3,
      'sort_order': 43,
      'id': '00000000-0000-4000-8000-000000000028',
    },
    {
      'chakra_number': 4,
      'chakra_name': 'Herzchakra',
      'chakra_color': '#4CAF50',
      'chakra_emoji': '💚',
      'symptom_category': 'mental',
      'symptom_text':
          'Ständige Selbst-Verurteilung oder Unfähigkeit zur Vergebung',
      'weight': 2,
      'sort_order': 44,
      'id': '00000000-0000-4000-8000-000000000029',
    },
    {
      'chakra_number': 4,
      'chakra_name': 'Herzchakra',
      'chakra_color': '#4CAF50',
      'chakra_emoji': '💚',
      'symptom_category': 'mental',
      'symptom_text': 'Isolation – das Gefühl, von anderen getrennt zu sein',
      'weight': 2,
      'sort_order': 45,
      'id': '00000000-0000-4000-8000-000000000030',
    },
    {
      'chakra_number': 4,
      'chakra_name': 'Herzchakra',
      'chakra_color': '#4CAF50',
      'chakra_emoji': '💚',
      'symptom_category': 'spirituell',
      'symptom_text':
          'Verschlossenes Herz – Mitgefühl fühlt sich weit entfernt an',
      'weight': 2,
      'sort_order': 46,
      'id': '00000000-0000-4000-8000-000000000031',
    },
    {
      'chakra_number': 4,
      'chakra_name': 'Herzchakra',
      'chakra_color': '#4CAF50',
      'chakra_emoji': '💚',
      'symptom_category': 'spirituell',
      'symptom_text':
          'Unfähigkeit, bedingungslose Liebe (auch zu sich selbst) zu empfinden',
      'weight': 2,
      'sort_order': 47,
      'id': '00000000-0000-4000-8000-000000000032',
    },
    {
      'chakra_number': 5,
      'chakra_name': 'Kehlchakra',
      'chakra_color': '#2196F3',
      'chakra_emoji': '🔵',
      'symptom_category': 'körperlich',
      'symptom_text':
          'Häufige Halsschmerzen, Heiserkeit oder Schilddrüsenprobleme',
      'weight': 3,
      'sort_order': 50,
      'id': '00000000-0000-4000-8000-000000000033',
    },
    {
      'chakra_number': 5,
      'chakra_name': 'Kehlchakra',
      'chakra_color': '#2196F3',
      'chakra_emoji': '🔵',
      'symptom_category': 'körperlich',
      'symptom_text': 'Probleme mit Kiefer, Nacken oder Schultern',
      'weight': 2,
      'sort_order': 51,
      'id': '00000000-0000-4000-8000-000000000034',
    },
    {
      'chakra_number': 5,
      'chakra_name': 'Kehlchakra',
      'chakra_color': '#2196F3',
      'chakra_emoji': '🔵',
      'symptom_category': 'emotional',
      'symptom_text': 'Angst, die eigene Wahrheit auszusprechen',
      'weight': 3,
      'sort_order': 52,
      'id': '00000000-0000-4000-8000-000000000035',
    },
    {
      'chakra_number': 5,
      'chakra_name': 'Kehlchakra',
      'chakra_color': '#2196F3',
      'chakra_emoji': '🔵',
      'symptom_category': 'emotional',
      'symptom_text':
          'Das Gefühl, nicht gehört oder nicht verstanden zu werden',
      'weight': 3,
      'sort_order': 53,
      'id': '00000000-0000-4000-8000-000000000036',
    },
    {
      'chakra_number': 5,
      'chakra_name': 'Kehlchakra',
      'chakra_color': '#2196F3',
      'chakra_emoji': '🔵',
      'symptom_category': 'mental',
      'symptom_text': 'Schwierigkeiten, Grenzen zu setzen oder Nein zu sagen',
      'weight': 2,
      'sort_order': 54,
      'id': '00000000-0000-4000-8000-000000000037',
    },
    {
      'chakra_number': 5,
      'chakra_name': 'Kehlchakra',
      'chakra_color': '#2196F3',
      'chakra_emoji': '🔵',
      'symptom_category': 'mental',
      'symptom_text':
          'Überreden oder Schweigen, anstatt authentisch zu sprechen',
      'weight': 2,
      'sort_order': 55,
      'id': '00000000-0000-4000-8000-000000000038',
    },
    {
      'chakra_number': 5,
      'chakra_name': 'Kehlchakra',
      'chakra_color': '#2196F3',
      'chakra_emoji': '🔵',
      'symptom_category': 'spirituell',
      'symptom_text':
          'Blockierter kreativer Ausdruck (Schreiben, Sprechen, Singen)',
      'weight': 2,
      'sort_order': 56,
      'id': '00000000-0000-4000-8000-000000000039',
    },
    {
      'chakra_number': 5,
      'chakra_name': 'Kehlchakra',
      'chakra_color': '#2196F3',
      'chakra_emoji': '🔵',
      'symptom_category': 'spirituell',
      'symptom_text':
          'Unwahrheit oder Lügen im Alltag, die sich wie eine Last anfühlen',
      'weight': 2,
      'sort_order': 57,
      'id': '00000000-0000-4000-8000-000000000040',
    },
    {
      'chakra_number': 6,
      'chakra_name': 'Drittes Auge',
      'chakra_color': '#9C27B0',
      'chakra_emoji': '🟣',
      'symptom_category': 'körperlich',
      'symptom_text': 'Häufige Kopfschmerzen, Migräne oder Augenbeschwerden',
      'weight': 3,
      'sort_order': 60,
      'id': '00000000-0000-4000-8000-000000000041',
    },
    {
      'chakra_number': 6,
      'chakra_name': 'Drittes Auge',
      'chakra_color': '#9C27B0',
      'chakra_emoji': '🟣',
      'symptom_category': 'körperlich',
      'symptom_text': 'Schlafstörungen oder lebhafte, störende Träume',
      'weight': 2,
      'sort_order': 61,
      'id': '00000000-0000-4000-8000-000000000042',
    },
    {
      'chakra_number': 6,
      'chakra_name': 'Drittes Auge',
      'chakra_color': '#9C27B0',
      'chakra_emoji': '🟣',
      'symptom_category': 'emotional',
      'symptom_text': 'Überwältigende Fantasien oder Realitätsverlust',
      'weight': 2,
      'sort_order': 62,
      'id': '00000000-0000-4000-8000-000000000043',
    },
    {
      'chakra_number': 6,
      'chakra_name': 'Drittes Auge',
      'chakra_color': '#9C27B0',
      'chakra_emoji': '🟣',
      'symptom_category': 'emotional',
      'symptom_text': 'Angst vor dem Unbekannten oder vor Intuition',
      'weight': 3,
      'sort_order': 63,
      'id': '00000000-0000-4000-8000-000000000044',
    },
    {
      'chakra_number': 6,
      'chakra_name': 'Drittes Auge',
      'chakra_color': '#9C27B0',
      'chakra_emoji': '🟣',
      'symptom_category': 'mental',
      'symptom_text':
          'Überanalyse und Unfähigkeit, dem inneren Wissen zu vertrauen',
      'weight': 3,
      'sort_order': 64,
      'id': '00000000-0000-4000-8000-000000000045',
    },
    {
      'chakra_number': 6,
      'chakra_name': 'Drittes Auge',
      'chakra_color': '#9C27B0',
      'chakra_emoji': '🟣',
      'symptom_category': 'mental',
      'symptom_text':
          'Dogmatisches Denken – Unfähigkeit, neue Perspektiven zu sehen',
      'weight': 2,
      'sort_order': 65,
      'id': '00000000-0000-4000-8000-000000000046',
    },
    {
      'chakra_number': 6,
      'chakra_name': 'Drittes Auge',
      'chakra_color': '#9C27B0',
      'chakra_emoji': '🟣',
      'symptom_category': 'spirituell',
      'symptom_text': 'Blockierte Intuition oder abgetrennte Wahrnehmung',
      'weight': 2,
      'sort_order': 66,
      'id': '00000000-0000-4000-8000-000000000047',
    },
    {
      'chakra_number': 6,
      'chakra_name': 'Drittes Auge',
      'chakra_color': '#9C27B0',
      'chakra_emoji': '🟣',
      'symptom_category': 'spirituell',
      'symptom_text': 'Kein Zugang zu inneren Bildern, Visionen oder Träumen',
      'weight': 2,
      'sort_order': 67,
      'id': '00000000-0000-4000-8000-000000000048',
    },
    {
      'chakra_number': 7,
      'chakra_name': 'Kronenchakra',
      'chakra_color': '#E1BEE7',
      'chakra_emoji': '⚪',
      'symptom_category': 'körperlich',
      'symptom_text': 'Chronische Erschöpfung ohne körperliche Ursache',
      'weight': 2,
      'sort_order': 70,
      'id': '00000000-0000-4000-8000-000000000049',
    },
    {
      'chakra_number': 7,
      'chakra_name': 'Kronenchakra',
      'chakra_color': '#E1BEE7',
      'chakra_emoji': '⚪',
      'symptom_category': 'körperlich',
      'symptom_text': 'Überempfindlichkeit gegenüber Licht oder Lärm',
      'weight': 2,
      'sort_order': 71,
      'id': '00000000-0000-4000-8000-000000000050',
    },
    {
      'chakra_number': 7,
      'chakra_name': 'Kronenchakra',
      'chakra_color': '#E1BEE7',
      'chakra_emoji': '⚪',
      'symptom_category': 'emotional',
      'symptom_text': 'Tiefer Sinnverlust oder existenzielle Leere',
      'weight': 3,
      'sort_order': 72,
      'id': '00000000-0000-4000-8000-000000000051',
    },
    {
      'chakra_number': 7,
      'chakra_name': 'Kronenchakra',
      'chakra_color': '#E1BEE7',
      'chakra_emoji': '⚪',
      'symptom_category': 'emotional',
      'symptom_text':
          'Gefühl der Abgeschnittenheit vom Göttlichen oder dem Größeren',
      'weight': 3,
      'sort_order': 73,
      'id': '00000000-0000-4000-8000-000000000052',
    },
    {
      'chakra_number': 7,
      'chakra_name': 'Kronenchakra',
      'chakra_color': '#E1BEE7',
      'chakra_emoji': '⚪',
      'symptom_category': 'mental',
      'symptom_text': 'Nihilismus oder der Glaube, dass nichts wirklich zählt',
      'weight': 2,
      'sort_order': 74,
      'id': '00000000-0000-4000-8000-000000000053',
    },
    {
      'chakra_number': 7,
      'chakra_name': 'Kronenchakra',
      'chakra_color': '#E1BEE7',
      'chakra_emoji': '⚪',
      'symptom_category': 'mental',
      'symptom_text': 'Unfähigkeit, Still zu sitzen oder sich zu konzentrieren',
      'weight': 2,
      'sort_order': 75,
      'id': '00000000-0000-4000-8000-000000000054',
    },
    {
      'chakra_number': 7,
      'chakra_name': 'Kronenchakra',
      'chakra_color': '#E1BEE7',
      'chakra_emoji': '⚪',
      'symptom_category': 'spirituell',
      'symptom_text': 'Kein Zugang zu Stille, Gebet oder meditativer Tiefe',
      'weight': 2,
      'sort_order': 76,
      'id': '00000000-0000-4000-8000-000000000055',
    },
    {
      'chakra_number': 7,
      'chakra_name': 'Kronenchakra',
      'chakra_color': '#E1BEE7',
      'chakra_emoji': '⚪',
      'symptom_category': 'spirituell',
      'symptom_text':
          'Spiritueller Hochmut oder totale Ablehnung des Spirituellen',
      'weight': 2,
      'sort_order': 77,
      'id': '00000000-0000-4000-8000-000000000056',
    },
  ],
  'ancestral_rituals': [
    {
      'slug': 'ahnen-altar-einrichten',
      'title': 'Ahnen-Altar einrichten',
      'tradition': 'allgemein',
      'emoji': '🕯️',
      'description':
          'Ein physischer Ort der Verbindung zu deinen Ahnen. Ein Altar ist weder Religion noch Esoterik – er ist ein Akt der Erinnerung, der Anwesenheit und der Dankbarkeit.',
      'steps': <String>[
        'Wähle einen ruhigen Platz in deiner Wohnung – ein Regal, eine Kommode, eine Ecke.',
        'Reinige den Platz physisch (wischen) und energetisch (z. B. mit Salbei, Weihrauch, Klang, Gebet).',
        'Stelle Fotos deiner verstorbenen Ahnen auf (nur verstorbene – keine lebenden Personen).',
        'Füge Gegenstände hinzu, die sie erinnern: ein Schmuckstück, ein Brief, ein Werkzeug, ihre Lieblings-Blume.',
        'Eine Kerze darf nicht fehlen – sie ist das Licht der Erinnerung.',
        'Frisches Wasser in einem Glas gibt den Ahnen etwas zu trinken. Erneuere es regelmäßig.',
        'Sprich beim Einrichten laut oder leise: "Liebe Ahnen, ihr seid willkommen."'
      ],
      'materials': <String>[
        'Kerze',
        'Foto der Ahnen',
        'Glas mit Wasser',
        'Optional: Salbei/Weihrauch',
        'Optional: Blumen'
      ],
      'duration_minutes': 45,
      'best_time': 'bei Neumond oder zu Allerheiligen',
      'sort_order': 10,
    },
    {
      'slug': 'totentor-november',
      'title': 'Totentor-Öffnung im November',
      'tradition': 'keltisch',
      'emoji': '🍂',
      'description':
          'Im alten keltischen Jahreskreis (Samhain) öffnen sich Ende Oktober/Anfang November die Tore zur Anderswelt. Diese Nächte sind besonders gut geeignet, um Kontakt zu den Ahnen aufzunehmen.',
      'steps': <String>[
        'Plane einen stillen Abend zwischen 31.10. und 2.11.',
        'Kleide dich in Dunkles oder Erdtöne.',
        'Iss ein einfaches Mahl, das deine Ahnen gekannt hätten (z. B. Brot, Suppe).',
        'Lasse beim Mahl einen leeren Teller für die Ahnen stehen.',
        'Entzünde nach dem Mahl Kerzen für jede/n Ahnin/Ahn, den/die du ehren willst.',
        'Sprich laut ihre Namen. Erzähle eine Geschichte über sie.',
        'Sitze in Stille. Höre zu, was (innerlich) kommen mag.',
        'Zum Abschluss: bedanke dich. Lösche die Kerzen nicht aus – lass sie sicher herunterbrennen.'
      ],
      'materials': <String>[
        'Kerzen (pro Ahne eine)',
        'Einfaches Mahl',
        'Leerer Teller',
        'Optional: Foto, Erinnerungsstück'
      ],
      'duration_minutes': 90,
      'best_time': '31. Oktober – 2. November (Samhain)',
      'sort_order': 20,
    },
    {
      'slug': 'ahnenreise-trommel',
      'title': 'Schamanische Ahnenreise mit Trommel',
      'tradition': 'schamanisch',
      'emoji': '🥁',
      'description':
          'Eine geführte innere Reise zu einer Ahnin/einem Ahn über einen Trommelrhythmus. Nicht für Anfänger ohne Vorbereitung – besser mit erfahrenem Raumhalter.',
      'steps': <String>[
        'Suche dir einen sicheren Ort. Niemand sollte dich stören.',
        'Lege dich hin, schließe die Augen.',
        'Setze die Intention: "Ich möchte die/den Ahn_in treffen, die/der Heilung für mich hat."',
        'Starte eine monotone Trommel-Aufnahme (4–7 Schläge/Sekunde, 20–30 Minuten).',
        'Stelle dir einen Eingang zur Unterwelt vor (Höhle, Wurzel, Baumstamm).',
        'Bitte darum, dass die/der passende Ahn_in dich trifft. Vertraue, was kommt.',
        'Höre, sieh, frage. Bleibe offen für Bilder, Worte, Gefühle.',
        'Wenn der Rückruf-Rhythmus ertönt, bedanke dich und kehre denselben Weg zurück.',
        'Schreibe direkt nach der Reise auf, was du erlebt hast.'
      ],
      'materials': <String>[
        'Decke/Matte',
        'Kopfhörer',
        'Trommel-Aufnahme (z. B. Michael Harner, Sandra Ingerman)',
        'Journal',
        'Optional: Rassel, geweihte Feder'
      ],
      'duration_minutes': 35,
      'best_time': 'abends oder bei Vollmond',
      'sort_order': 30,
    },
    {
      'slug': 'familienaufstellung-stellvertreter',
      'title': 'Familien-Aufstellung im kleinen Rahmen',
      'tradition': 'familienaufstellung',
      'emoji': '👥',
      'description':
          'Eine vereinfachte Form der Aufstellungsarbeit nach Hellinger, die du zu zweit oder zu dritt machen kannst. Achtsam, nicht als Therapie-Ersatz.',
      'steps': <String>[
        'Wähle ein Thema: ein Muster, eine Beziehung, eine ungelöste Frage zu einem Ahnen.',
        'Nutze Bodenanker (z. B. Kissen, Blätter) für Mutter, Vater, Großeltern und dich.',
        'Stelle sie im Raum so auf, wie es sich für dich gerade stimmig anfühlt.',
        'Schau, wie die Positionen zueinander stehen. Wer ist wo? Wer fehlt?',
        'Stehe auf die Position jedes Elternteils/Großelternteils. Spüre kurz hinein.',
        'Führe innere Dialoge: "Ich sehe dich. Ich ehre dich. Ich gebe dir zurück, was dir gehört."',
        'Schließe mit einer heilenden Position (z. B. stehst du hinter den Eltern, nicht dazwischen).',
        'Räume bewusst auf. Danke dem Raum.'
      ],
      'materials': <String>[
        '4–7 Bodenanker',
        'Ruhiger Raum',
        'Journal',
        'Optional: Kerze'
      ],
      'duration_minutes': 60,
      'best_time': 'wenn ein familiäres Thema drängt',
      'sort_order': 40,
    },
    {
      'slug': 'wasserritus-versoehnung',
      'title': 'Wasserritual der Versöhnung',
      'tradition': 'allgemein',
      'emoji': '💧',
      'description':
          'Wasser trägt das Unausgesprochene. Dieses Ritual hilft, einer/einem Ahn_in zu vergeben oder um Vergebung zu bitten.',
      'steps': <String>[
        'Fülle eine Schale mit frischem Wasser.',
        'Setze dich ruhig davor, atme 10 Atemzüge tief.',
        'Sprich (innerlich oder laut) den Namen der/des Ahn_in.',
        'Erzähle, was zwischen euch stand. Kein Filter, keine Schönfärberei.',
        'Bitte um Vergebung oder biete sie an.',
        'Halte die Hand über das Wasser und spüre, was fließt.',
        'Gieße das Wasser anschließend bewusst in die Erde (Pflanze, Garten, Park).',
        'Sprich: "Fließe zurück zum Ursprung. Wir sind frei."'
      ],
      'materials': <String>[
        'Glas-Schale mit Wasser',
        'Pflanze oder Erde',
        'Optional: Kerze'
      ],
      'duration_minutes': 25,
      'best_time': 'bei abnehmendem Mond',
      'sort_order': 50,
    },
    {
      'slug': 'matriarchenlinie',
      'title': 'Matriarchinnen-Linie aktivieren',
      'tradition': 'germanisch',
      'emoji': '🌺',
      'description':
          'Ehre die Frauenreihe, aus der du kommst: Mutter, Großmutter, Urgroßmutter, Ururgroßmutter. Besonders kraftvoll für Frauen, aber offen für alle.',
      'steps': <String>[
        'Lege 4–7 Blumen in einer Reihe vor dir aus (eine pro Generation).',
        'Lege eine zusätzliche Blume für dich selbst an den Anfang.',
        'Sprich die Namen, wenn du sie kennst. Wenn nicht: "die Mutter meiner Mutter…", "ihre Mutter…".',
        'Lege bei jedem Namen deine Hand auf die entsprechende Blume.',
        'Sage laut: "Ich danke dir. Ich nehme das Gute, das du mir gegeben hast. Das andere gebe ich zurück."',
        'Schließe, indem du die Blumen aneinanderlegst, sodass sie sich berühren.',
        'Bewahre eine Blume eine Woche lang in einem Glas auf deinem Ahnenaltar.'
      ],
      'materials': <String>[
        '4–7 Blumen',
        'Eine besondere Blume für dich selbst',
        'Glas Wasser',
        'Optional: Fotos'
      ],
      'duration_minutes': 30,
      'best_time': 'am 21. Dezember (Wintersonnenwende) oder am 1. Mai',
      'sort_order': 60,
    },
    {
      'slug': 'brief-an-einen-ahnen',
      'title': 'Brief an eine Ahnin / einen Ahnen',
      'tradition': 'allgemein',
      'emoji': '✉️',
      'description':
          'Ein persönlicher, handgeschriebener Brief ist einer der tiefsten Zugänge zur Ahnenarbeit. Nicht zum Abschicken – für die Verbindung.',
      'steps': <String>[
        'Wähle eine/n verstorbene/n Ahn_in, mit der/dem etwas offen ist.',
        'Nimm dir Papier und Stift. Kein Computer.',
        'Beginne: "Liebe/r [Name],"',
        'Schreibe alles. Fragen. Wut. Dankbarkeit. Unausgesprochenes.',
        'Erzähle auch, was aus deinem Leben gut läuft.',
        'Schließe mit: "Ich lasse dich ruhen. Ich gehe meinen Weg."',
        'Entscheide: Verbrennen (Loslassen), Vergraben (zurückgeben an die Erde), oder bewahren.'
      ],
      'materials': <String>[
        'Papier',
        'Stift',
        'Optional: Umschlag',
        'Optional: feuerfeste Schale'
      ],
      'duration_minutes': 40,
      'best_time': 'wann immer ein Thema hochkommt',
      'sort_order': 70,
    },
    {
      'slug': 'ahnenessen',
      'title': 'Das Ahnen-Essen',
      'tradition': 'ostasiatisch',
      'emoji': '🍚',
      'description':
          'In vielen asiatischen Traditionen wird den Ahnen regelmäßig ein kleines Mahl serviert – als Geste der Dankbarkeit und Verbundenheit.',
      'steps': <String>[
        'Koche ein einfaches, ehrliches Gericht (Reis, Suppe, Brot – je nach Kultur deiner Ahnen).',
        'Stelle einen kleinen Teller mit einer Portion auf deinen Altar oder auf den Esstisch.',
        'Stelle auch eine kleine Tasse Tee oder Wasser dazu.',
        'Verbeuge dich leicht oder senke den Kopf.',
        'Sprich: "Ich danke euch für alles, was durch euch zu mir kam. Nehmt an diesem Mahl teil."',
        'Iss deine Portion langsam und bewusst.',
        'Nach 1 Stunde: kippe die Ahnen-Portion in die Erde (draußen) oder kompostiere sie respektvoll.'
      ],
      'materials': <String>[
        'Einfaches Mahl',
        'Kleiner Teller',
        'Tasse Tee oder Wasser'
      ],
      'duration_minutes': 20,
      'best_time': 'zu Jahrestagen, Neumond, Vollmond',
      'sort_order': 80,
    },
  ],
  'shamanic_journey_guides': [
    {
      'slug': 'krafttier-finden',
      'title': 'Krafttier finden (Unterwelt)',
      'world': 'lower',
      'emoji': '🐾',
      'description':
          'Die klassische Reise zum Finden deines Krafttieres. In der Unterwelt, die kein dunkler Ort ist, sondern die Ebene der Natur und der Urinstinkte, begegnen wir Tier-Geistführern.',
      'steps': <String>[
        'Lege dich an einem ungestörten Ort hin, decke dich zu.',
        'Starte eine monotone Trommel-Aufnahme (4–7 Schläge/Sek, 20 Min).',
        'Stelle dir einen natürlichen Eingang zur Unterwelt vor: Höhle, Wurzelloch, See.',
        'Gehe hindurch, immer tiefer. Vertraue deinen inneren Bildern.',
        'Bitte darum: "Zeige dich, mein Krafttier."',
        'Das erste Tier, das sich dir dreimal zeigt, ist dein Krafttier.',
        'Frage: "Was möchtest du mir sagen? Was ist deine Gabe für mich?"',
        'Wenn der Rückruf kommt: bedanke dich, kehre denselben Weg zurück.',
        'Schreibe sofort auf, was du erlebt hast.'
      ],
      'sample_intentions': <String>[
        'Wer ist mein Krafttier?',
        'Welche Kraft brauche ich jetzt?'
      ],
      'duration_minutes': 25,
      'preparation':
          'Trommel-Aufnahme vorbereiten, Raum abdunkeln, Journal bereit legen.',
      'safety_notes':
          'Nur in einem nüchternen Zustand. Wenn starke Angst aufkommt, öffne die Augen und kehre sofort zurück.',
      'sort_order': 10,
    },
    {
      'slug': 'antwort-auf-frage',
      'title': 'Reise zur Antwort auf eine Frage',
      'world': 'lower',
      'emoji': '❓',
      'description':
          'Eine gezielte Reise, um Klarheit zu einer konkreten Lebensfrage zu erhalten. Funktioniert am besten mit offenen Fragen (Was? Wie? Warum?).',
      'steps': <String>[
        'Formuliere deine Frage präzise und aufschreiben.',
        'Lies sie dreimal langsam laut vor.',
        'Starte die Trommel, beginne die Reise in die Unterwelt.',
        'Gehe zu deinem Krafttier oder einem vertrauten Ort.',
        'Stelle deine Frage und warte, was kommt. Bilder, Symbole, Worte.',
        'Hinterfrage nicht – nimm an.',
        'Prüfe durch eine Gegenfrage: "Ist das die Antwort, die ich hören soll?"',
        'Bedanke dich. Kehre zurück beim Rückruf.',
        'Notiere: die Antwort UND wie sie kam.'
      ],
      'sample_intentions': <String>[
        'Soll ich diesen Schritt gehen?',
        'Was brauche ich gerade?',
        'Wie gehe ich mit X um?'
      ],
      'duration_minutes': 20,
      'preparation': 'Frage schriftlich formulieren, Journal + Stift bereit.',
      'safety_notes':
          'Nutze das Erhaltene nicht für Entscheidungen, die andere betreffen, ohne sie einzubeziehen.',
      'sort_order': 20,
    },
    {
      'slug': 'oberwelt-lehrer',
      'title': 'Reise zum Geistführer (Oberwelt)',
      'world': 'upper',
      'emoji': '☁️',
      'description':
          'Die Oberwelt ist die Ebene der Engel, Weisen, Ahnen-Guides und Lehrer. Hier begegnen wir Wesen, die uns auf dem Weg begleiten.',
      'steps': <String>[
        'Lege dich hin, starte die Trommel.',
        'Stelle dir einen Aufstieg vor: Berg, Baum, Leiter, Regenbogen, Spirale.',
        'Steige immer höher, durch Wolken oder Sternenhimmel.',
        'Trittst du durch eine Schicht (Membran, Licht, Nebel), bist du in der Oberwelt.',
        'Bitte: "Mein Lehrer, mein Geistführer – zeige dich."',
        'Begegne, was kommt. Frage nach Name, Aufgabe, Botschaft.',
        'Lausche. Dauere den Moment aus.',
        'Bedanke dich. Kehre zurück auf demselben Weg.',
        'Schreibe sofort auf.'
      ],
      'sample_intentions': <String>[
        'Wer ist mein Geistführer?',
        'Was ist mein nächster Lernschritt?'
      ],
      'duration_minutes': 25,
      'preparation': 'Aufstiegs-Bild vorbereiten. Kopfhörer empfohlen.',
      'safety_notes':
          'Wenn die Begegnung zu intensiv wird, öffne die Augen. Kein Wesen hat das Recht, dich zu ängstigen.',
      'sort_order': 30,
    },
    {
      'slug': 'ahnen-reise',
      'title': 'Reise zu einer Ahnin / einem Ahnen',
      'world': 'any',
      'emoji': '🕯️',
      'description':
          'Diese Reise verbindet dich mit einer bestimmten Ahnin oder einem Ahnen, deren Unterstützung oder Vergebung du suchst. Kombiniert schamanische Reise mit Ahnenarbeit.',
      'steps': <String>[
        'Stelle ein Foto oder Erinnerungsstück der/des Ahn_in neben dich.',
        'Setze klare Intention: "Ich möchte [Name] treffen, um…"',
        'Starte die Trommel. Reise in die mittlere oder obere Welt.',
        'Rufe innerlich den Namen. Nicht alle Ahnen kommen – das ist okay.',
        'Wenn sie/er kommt: spüre die Präsenz, ohne zu bewerten.',
        'Sprich aus, was gesagt werden will: Dank, Bitte, Vergebung.',
        'Höre, was zurückkommt.',
        'Verabschiede dich liebevoll.',
        'Kehre zurück. Ehre die Begegnung durch eine Handlung im Alltag.'
      ],
      'sample_intentions': <String>[
        'Ich möchte meine Großmutter verstehen.',
        'Ich möchte meinem Vater vergeben.'
      ],
      'duration_minutes': 30,
      'preparation': 'Foto/Gegenstand bereitlegen. Ruhigen Raum schaffen.',
      'safety_notes':
          'Wenn du unverarbeitetes Trauma mit dieser Person hast, mache die Reise nicht alleine. Suche einen Raumhalter.',
      'sort_order': 40,
    },
    {
      'slug': 'heilung-fuer-koerperteil',
      'title': 'Heil-Reise für einen Körperteil',
      'world': 'middle',
      'emoji': '💚',
      'description':
          'Eine Reise in die mittlere Welt – die Welt unseres Körpers und der Erde – zur Heilung einer körperlichen Beschwerde. Komplementär zur medizinischen Behandlung, kein Ersatz.',
      'steps': <String>[
        'Identifiziere die Körperstelle, die Heilung braucht.',
        'Lege die Hand darauf, während die Trommel startet.',
        'Reise in deinen Körper – als würdest du hinein-schrumpfen.',
        'Komme an der betroffenen Stelle an. Wie sieht es aus? Farbe? Form?',
        'Bitte dein Krafttier oder einen inneren Helfer um Unterstützung.',
        'Lasse heilende Energie fließen. Visualisiere die Wunde schließend, die Zelle leuchtend.',
        'Sprich mit dem Körperteil: "Was brauchst du von mir?"',
        'Danke ihm für die Botschaft.',
        'Kehre zurück, behalte die Intention über den Tag.'
      ],
      'sample_intentions': <String>[
        'Rücken-Heilung',
        'Kopfschmerz verstehen',
        'Bauch beruhigen'
      ],
      'duration_minutes': 20,
      'preparation':
          'Vorher den Körperteil konkret lokalisieren. Warm eingepackt sein.',
      'safety_notes':
          'Schamanische Reise ersetzt keine Medizin. Bei akuten Symptomen immer Arzt konsultieren.',
      'sort_order': 50,
    },
    {
      'slug': 'stille-reise-atem',
      'title': 'Stille Reise mit dem Atem',
      'world': 'any',
      'emoji': '🌬️',
      'description':
          'Eine Reise ohne Trommel, nur mit dem eigenen Atem als Transportmittel. Sanft, kraftvoll, jederzeit überall machbar.',
      'steps': <String>[
        'Setze dich bequem, Rücken gerade. Augen geschlossen.',
        'Atme 10 tiefe Atemzüge: 4 Sek ein, 6 Sek aus.',
        'Stell dir vor, mit jedem Ausatmen sinkst du tiefer hinein – in dich.',
        'Frage: "Was zeigt sich heute?" Bleibe offen.',
        'Folge den Bildern, den Empfindungen.',
        'Wenn du möchtest, stelle eine konkrete Frage.',
        'Nach 15 Minuten: atme wieder aktiver, spüre die Hände.',
        'Öffne sanft die Augen.',
        'Notiere 3 Sätze zu dem, was kam.'
      ],
      'sample_intentions': <String>[
        'Was braucht meine Seele heute?',
        'Was darf ich loslassen?'
      ],
      'duration_minutes': 15,
      'preparation': 'Timer stellen. Ruhiger Ort ohne Störungen.',
      'safety_notes':
          'Für alle geeignet, auch ohne Vorerfahrung. Wenn Schwindel auftritt: kürzere Atemzüge.',
      'sort_order': 60,
    },
  ],
  'astrology_meanings': [
    {
      'category': 'sign',
      'key': '0',
      'title': 'Widder',
      'emoji': '♈',
      'keywords': <String>['Initiative', 'Mut', 'Anfang', 'Impuls'],
      'short_text':
          'Der Pionier. Feuer, kardinal. Du gehst voraus – der erste Funke im Rad des Jahres.',
      'deep_text':
          'Als Widder bist du die Urkraft des Anfangs. Mars-Energie pulsiert in dir. Du brauchst Bewegung, Herausforderung, neue Horizonte. Deine Gabe: den ersten Schritt tun, wenn andere zögern. Deine Frage: Wofür entzünde ich mein Feuer?',
      'shadow_text':
          'Schatten: Ungeduld, Wut-Impulse, Alleingänge ohne Rücksicht. Übung: Pause zwischen Reiz und Tat.',
      'sort_order': 1,
    },
    {
      'category': 'sign',
      'key': '1',
      'title': 'Stier',
      'emoji': '♉',
      'keywords': <String>['Beständigkeit', 'Sinnlichkeit', 'Erde', 'Wert'],
      'short_text':
          'Der Hüter. Erde, fix. Du erdest das, was andere flüchtig denken – in Körper, Werk und Wert.',
      'deep_text':
          'Als Stier ist Venus deine Herrin. Du schmeckst das Leben: Essen, Berührung, Schönheit, Natur. Deine Gabe: Dauerhaftes schaffen. Deine Frage: Was hat für mich wirklich Wert?',
      'shadow_text':
          'Schatten: Besitzen statt sein, Starrsinn, Trägheit. Übung: bewusst loslassen, was du festhältst.',
      'sort_order': 2,
    },
    {
      'category': 'sign',
      'key': '2',
      'title': 'Zwillinge',
      'emoji': '♊',
      'keywords': <String>['Neugier', 'Sprache', 'Verbindung', 'Wandel'],
      'short_text':
          'Der Bote. Luft, veränderlich. Du webst Brücken zwischen Ideen, Menschen, Welten.',
      'deep_text':
          'Als Zwilling ist Merkur dein Flügelschuh. Du sprichst, lernst, fragst – unersättlich. Deine Gabe: Vielfalt denken. Deine Frage: Wo hinter den Worten ruht meine Mitte?',
      'shadow_text':
          'Schatten: Zerstreuung, Oberflächlichkeit, Doppelbödigkeit. Übung: ein Thema vertiefen, bevor du das nächste angehst.',
      'sort_order': 3,
    },
    {
      'category': 'sign',
      'key': '3',
      'title': 'Krebs',
      'emoji': '♋',
      'keywords': <String>['Nähe', 'Fürsorge', 'Heimat', 'Gefühl'],
      'short_text':
          'Die Heilerin. Wasser, kardinal. Du trägst Zuhause in dir – für dich und die, die du liebst.',
      'deep_text':
          'Als Krebs reagierst du wie der Mond auf Gezeiten. Du spürst, was andere nicht sagen. Deine Gabe: halten, nähren, erinnern. Deine Frage: Wessen Gefühl trage ich und wessen sind wirklich meine?',
      'shadow_text':
          'Schatten: Klammern, Launen, alte Kränkungen. Übung: Grenzen setzen, Panzer ablegen.',
      'sort_order': 4,
    },
    {
      'category': 'sign',
      'key': '4',
      'title': 'Löwe',
      'emoji': '♌',
      'keywords': <String>['Herz', 'Ausstrahlung', 'Schöpfung', 'Würde'],
      'short_text':
          'Der König / die Königin. Feuer, fix. Du scheinst – und darfst gesehen werden.',
      'deep_text':
          'Als Löwe ist die Sonne dein Zentrum. Du schaffst wie ein Kind, das malt, ohne zu fragen. Deine Gabe: Wärme, Kreativität, echte Herzensregie. Deine Frage: Strahle ich aus Fülle oder aus Mangel an Anerkennung?',
      'shadow_text':
          'Schatten: Ego, Drama, Stolz. Übung: dienen, ohne dich zu verlieren.',
      'sort_order': 5,
    },
    {
      'category': 'sign',
      'key': '5',
      'title': 'Jungfrau',
      'emoji': '♍',
      'keywords': <String>['Klarheit', 'Handwerk', 'Dienst', 'Reinheit'],
      'short_text':
          'Die Handwerkerin. Erde, veränderlich. Du ordnest das Chaos – mit Hingabe, nicht Härte.',
      'deep_text':
          'Als Jungfrau verfeinerst du. Du siehst, was fehlt, und schenkst es. Merkur führt dich zum konkreten Tun. Deine Gabe: heilsame Präzision. Deine Frage: Für wen arbeite ich, und wessen Anspruch lebe ich?',
      'shadow_text':
          'Schatten: Selbstkritik, Perfektionismus, Nörgeln. Übung: unvollkommen handeln, lernen, liebend.',
      'sort_order': 6,
    },
    {
      'category': 'sign',
      'key': '6',
      'title': 'Waage',
      'emoji': '♎',
      'keywords': <String>[
        'Schönheit',
        'Beziehung',
        'Balance',
        'Gerechtigkeit'
      ],
      'short_text':
          'Die Brückenbauerin. Luft, kardinal. Du suchst das Wir – und das Gleichgewicht.',
      'deep_text':
          'Als Waage regiert Venus den Raum dazwischen. Du bist Diplomat, Ästhet, Partner-Instinkt. Deine Gabe: Perspektiven verbinden. Deine Frage: Welches Ja ist meins, nicht bloß gefällig?',
      'shadow_text':
          'Schatten: Unentschlossenheit, Harmonie-Sucht, Rückzug vor Konflikt. Übung: klar Position nehmen.',
      'sort_order': 7,
    },
    {
      'category': 'sign',
      'key': '7',
      'title': 'Skorpion',
      'emoji': '♏',
      'keywords': <String>['Tiefe', 'Wandlung', 'Wahrheit', 'Leidenschaft'],
      'short_text':
          'Der Alchemist / die Alchemistin. Wasser, fix. Du tauchst unter die Oberfläche – bis zum Grund.',
      'deep_text':
          'Als Skorpion bewohnst du die Schattenschichten. Pluto ist dein Lehrer: Sterben und Werden. Deine Gabe: radikale Wahrheit, echte Intimität. Deine Frage: Welche alte Haut darf gehen?',
      'shadow_text':
          'Schatten: Eifersucht, Machtspiele, Rache-Reflex. Übung: Kontrolle loslassen, vertrauen.',
      'sort_order': 8,
    },
    {
      'category': 'sign',
      'key': '8',
      'title': 'Schütze',
      'emoji': '♐',
      'keywords': <String>['Sinn', 'Weite', 'Philosophie', 'Reise'],
      'short_text':
          'Der Pfeilbogen. Feuer, veränderlich. Du zielst über den Horizont – und vertraust dem Weg.',
      'deep_text':
          'Als Schütze sucht Jupiter in dir nach Sinn und Wahrheit, die trägt. Du reist – im Körper wie im Geist. Deine Gabe: Überblick, Humor, Glaubenskraft. Deine Frage: Wofür lebe ich, jenseits des Alltags?',
      'shadow_text':
          'Schatten: Dogma, Überheblichkeit, Unruhe. Übung: da sein, wo du bist.',
      'sort_order': 9,
    },
    {
      'category': 'sign',
      'key': '9',
      'title': 'Steinbock',
      'emoji': '♑',
      'keywords': <String>[
        'Struktur',
        'Verantwortung',
        'Meisterschaft',
        'Zeit'
      ],
      'short_text':
          'Der Bergsteiger / die Bergsteigerin. Erde, kardinal. Du baust Schritt für Schritt, was Bestand hat.',
      'deep_text':
          'Als Steinbock gehört dir Saturn: Zeit, Disziplin, Würde. Du nimmst Verantwortung, auch die schwere. Deine Gabe: tragfähige Strukturen. Deine Frage: Welcher Gipfel ist wirklich meiner?',
      'shadow_text':
          'Schatten: Härte, Kälte, Erfolgs-Zwang. Übung: spielen, Tränen zulassen.',
      'sort_order': 10,
    },
    {
      'category': 'sign',
      'key': '10',
      'title': 'Wassermann',
      'emoji': '♒',
      'keywords': <String>[
        'Freiheit',
        'Vision',
        'Gemeinschaft',
        'Originalität'
      ],
      'short_text':
          'Der Visionär / die Visionärin. Luft, fix. Du denkst weiter – und hebst ab, wenn nötig.',
      'deep_text':
          'Als Wassermann vereinst du Saturn und Uranus: Verantwortung und Revolution. Du siehst Muster, wo andere Zufall sehen. Deine Gabe: Zukunft imaginieren, Gemeinschaft neu denken. Deine Frage: Für welches Wir kämpfe ich?',
      'shadow_text':
          'Schatten: Distanz, Kühle, Rebellion um der Rebellion willen. Übung: im Herzen ankommen, nicht nur im Kopf.',
      'sort_order': 11,
    },
    {
      'category': 'sign',
      'key': '11',
      'title': 'Fische',
      'emoji': '♓',
      'keywords': <String>['Hingabe', 'Mitgefühl', 'Traum', 'Einheit'],
      'short_text':
          'Der Mystiker / die Mystikerin. Wasser, veränderlich. Du löst Grenzen – und erinnerst das Ganze.',
      'deep_text':
          'Als Fisch bist du Neptun und Jupiter zugleich: Gnade und Weite. Du fühlst, was nicht gesagt wird, schwimmst im Unterstrom. Deine Gabe: Heilung, Kunst, Mitfühlen. Deine Frage: Wo beginne ich, wo endet das Andere?',
      'shadow_text':
          'Schatten: Flucht, Opfer-Haltung, Sucht. Übung: deinen Körper als Anker lieben.',
      'sort_order': 12,
    },
    {
      'category': 'planet',
      'key': 'sun',
      'title': 'Sonne',
      'emoji': '☉',
      'keywords': <String>['Selbst', 'Wille', 'Vitalität', 'Identität'],
      'short_text': 'Dein Zentrum. Wer du bist, wenn du strahlst.',
      'deep_text':
          'Die Sonne zeigt, wofür du leuchten sollst. Dein Zeichen der Sonne verrät den Weg deines Herzens – nicht wer du oberflächlich bist, sondern wem du dich im Leben annäherst. Hier zündet dein Feuer.',
      'shadow_text':
          'Schatten: Ego-Blockade, Fremd-Identität, Strahlen aus Eitelkeit. Übung: bewusst ausatmen, dir Raum nehmen.',
      'sort_order': 1,
    },
    {
      'category': 'planet',
      'key': 'moon',
      'title': 'Mond',
      'emoji': '☽',
      'keywords': <String>['Gefühl', 'Nahrung', 'Heimat', 'Gedächtnis'],
      'short_text': 'Deine innere Welt. Was dich berührt, nährt, prägt.',
      'deep_text':
          'Der Mond spricht, was du fühlst, oft unbewusst. Sein Zeichen verrät, wie du Nähe empfängst und gibst, was deine Seele nährt, welche Kindheits-Muster in dir weiterwirken.',
      'shadow_text':
          'Schatten: Launen, Rückzug, emotionale Abhängigkeit. Übung: Gefühle benennen, bevor sie dich ergreifen.',
      'sort_order': 2,
    },
    {
      'category': 'planet',
      'key': 'mercury',
      'title': 'Merkur',
      'emoji': '☿',
      'keywords': <String>['Denken', 'Sprache', 'Lernen', 'Austausch'],
      'short_text': 'Dein Geist in Bewegung. Wie du denkst, sprichst, fragst.',
      'deep_text':
          'Merkur regiert das Wie deines Kommunizierens und Lernens. Sein Zeichen zeigt, ob du schnell/langsam, visuell/verbal, konkret/abstrakt denkst. Hier liegt dein Werkzeug zur Welt.',
      'shadow_text':
          'Schatten: Zynismus, Wort-Flucht, Besserwisserei. Übung: zuerst zuhören, dann antworten.',
      'sort_order': 3,
    },
    {
      'category': 'planet',
      'key': 'venus',
      'title': 'Venus',
      'emoji': '♀',
      'keywords': <String>['Liebe', 'Schönheit', 'Wert', 'Anziehung'],
      'short_text': 'Was du liebst, wertschätzt, anziehst.',
      'deep_text':
          'Venus zeigt, was dir Freude macht und wer/was dich anzieht. Ihr Zeichen offenbart deine Beziehungs-Sprache – ob romantisch, praktisch, frei, treu. Auch: wie du Geld und Schönheit begegnest.',
      'shadow_text':
          'Schatten: Selbst-Verkauf, Eifersucht, Genuss-Sucht. Übung: alleine genießen lernen.',
      'sort_order': 4,
    },
    {
      'category': 'planet',
      'key': 'mars',
      'title': 'Mars',
      'emoji': '♂',
      'keywords': <String>['Wille', 'Aktion', 'Begehren', 'Konflikt'],
      'short_text': 'Deine Kraft, zu handeln. Dein Kampfgeist, dein Eros.',
      'deep_text':
          'Mars ist der Motor. Sein Zeichen verrät, wie du handelst, wie du Wut ausdrückst, was dich sexuell aufweckt. Er ist die Kraft, die Ideen in die Welt setzt.',
      'shadow_text':
          'Schatten: Aggression, Rastlosigkeit, sexueller Missbrauch von Energie. Übung: bewegen statt explodieren.',
      'sort_order': 5,
    },
    {
      'category': 'planet',
      'key': 'jupiter',
      'title': 'Jupiter',
      'emoji': '♃',
      'keywords': <String>['Weite', 'Sinn', 'Wachstum', 'Glaube'],
      'short_text': 'Dein Horizont. Wo du wächst und vertraust.',
      'deep_text':
          'Jupiter erweitert. Sein Zeichen zeigt, wo du Glück ziehst, was du studieren willst, welche Philosophie dich trägt. Er bringt Überfluss – wenn du Raum lässt.',
      'shadow_text':
          'Schatten: Übertreibung, Dogma, Maßlosigkeit. Übung: "genug" als Mantra.',
      'sort_order': 6,
    },
    {
      'category': 'planet',
      'key': 'saturn',
      'title': 'Saturn',
      'emoji': '♄',
      'keywords': <String>['Struktur', 'Grenze', 'Verantwortung', 'Zeit'],
      'short_text': 'Deine Schule. Was dich reift, bis du Meister wirst.',
      'deep_text':
          'Saturn ist der Lehrer. Sein Zeichen offenbart, wo du dich zusammenreißt, wo du Struktur brauchst, wo Früchte erst nach Disziplin reifen. Sein Transit nach 28/29 Jahren (Saturn-Return) krönt dein Erwachsenwerden.',
      'shadow_text':
          'Schatten: Angst, Härte, Depression. Übung: Grenze heilig halten, aber nicht erstarren.',
      'sort_order': 7,
    },
    {
      'category': 'planet',
      'key': 'uranus',
      'title': 'Uranus',
      'emoji': '♅',
      'keywords': <String>['Freiheit', 'Revolution', 'Blitz', 'Anders'],
      'short_text': 'Dein Durchbruch. Wo du anders bist, wo du erschütterst.',
      'deep_text':
          'Uranus bringt das Unerwartete. Sein Zeichen zeigt, wo du originell, rebellisch, genial bist. Er befreit dich aus eingefahrenen Spurrillen – oft schmerzhaft.',
      'shadow_text':
          'Schatten: Chaos, Abbrüche, Entfremdung. Übung: Wandel gestalten, statt ihm zu unterliegen.',
      'sort_order': 8,
    },
    {
      'category': 'planet',
      'key': 'neptune',
      'title': 'Neptun',
      'emoji': '♆',
      'keywords': <String>['Traum', 'Auflösung', 'Mitgefühl', 'Mystik'],
      'short_text': 'Dein Nebel. Wo du dich auflöst, träumst, heilst.',
      'deep_text':
          'Neptun ist der Ozean. Sein Zeichen zeigt, wo du Grenzen auflösen kannst, wo Kunst/Spiritualität/Hingabe wirken. Hier kommt das Unsagbare ins Sein.',
      'shadow_text':
          'Schatten: Selbsttäuschung, Flucht, Sucht. Übung: realen Schritt machen, bevor du dich verlierst.',
      'sort_order': 9,
    },
    {
      'category': 'planet',
      'key': 'pluto',
      'title': 'Pluto',
      'emoji': '♇',
      'keywords': <String>['Wandlung', 'Macht', 'Tiefe', 'Geburt'],
      'short_text':
          'Deine Unterwelt. Wo alles Alte stirbt, damit Neues werden kann.',
      'deep_text':
          'Pluto regiert das radikal Unabänderliche: Tod, Macht, Sexualität, Wiedergeburt. Sein Zeichen zeigt, wo in dir ein Vulkan schlummert – und wo du ihn nicht länger verleugnen sollst.',
      'shadow_text':
          'Schatten: Manipulation, Rache, Selbst-Zerstörung. Übung: zulassen, dass etwas stirbt.',
      'sort_order': 10,
    },
  ],
  'hd_meanings': [
    {
      'category': 'type',
      'key': 'manifestor',
      'title': 'Manifestor',
      'emoji': '🔥',
      'keywords': <String>['Initiator', 'Impuls', 'Autonomie', 'Freiheit'],
      'short_text': 'Ca. 9 % der Menschheit. Du startest, ohne zu fragen.',
      'deep_text':
          'Manifestoren sind die einzigen, die aus eigener Kraft initiieren können. Ihre Aura stößt an, schockt manchmal. Strategie: informieren, bevor du handelst. Dann fließt, was sonst Widerstand weckt.',
      'shadow_text':
          'Schatten: Wut, wenn andere dich stoppen. Übung: vorab kurz informieren, nicht um Erlaubnis zu fragen, sondern um Raum zu schaffen.',
      'sort_order': 1,
    },
    {
      'category': 'type',
      'key': 'generator',
      'title': 'Generator',
      'emoji': '⚙️',
      'keywords': <String>[
        'Sakral',
        'Antwort',
        'Lebensenergie',
        'Meisterschaft'
      ],
      'short_text': 'Ca. 37 % der Menschheit. Du bist die motorische Kraft.',
      'deep_text':
          'Generatoren haben ein definiertes Sakral-Zentrum – die Quelle nachhaltiger Energie. Sie sind nicht zum Initiieren gemacht, sondern zum Antworten. Dein "Uh-huh / Un-uh" zeigt den Weg.',
      'shadow_text':
          'Schatten: Frust, wenn du auf Dinge einsteigst, die nicht "anklopfen". Übung: abwarten, bis etwas dich ruft.',
      'sort_order': 2,
    },
    {
      'category': 'type',
      'key': 'manifesting_generator',
      'title': 'Manifesting Generator',
      'emoji': '🌀',
      'keywords': <String>[
        'Multi-passionate',
        'Schnell',
        'Antwort & Initiieren',
        'Sprungkraft'
      ],
      'short_text': 'Ca. 33 %. Hybrid aus Generator + Manifestor.',
      'deep_text':
          'Du hast die Lebensenergie des Generators und die initiierende Kraft des Manifestors. Du springst zwischen Themen, findest Abkürzungen. Strategie: antworten + informieren.',
      'shadow_text':
          'Schatten: Frust + Wut zugleich, wenn du überspringst oder ignorierst, was klopft. Übung: Sprünge bewusst ankündigen.',
      'sort_order': 3,
    },
    {
      'category': 'type',
      'key': 'projector',
      'title': 'Projector',
      'emoji': '👁️',
      'keywords': <String>['Weisheit', 'Einladung', 'Anerkennung', 'System'],
      'short_text': 'Ca. 20 %. Du führst durch Einsicht, nicht durch Tun.',
      'deep_text':
          'Projektoren haben kein definiertes Sakral. Ihre Aura durchdringt das System des anderen. Sie sind die Berater des neuen Zeitalters. Strategie: auf Einladung warten – nicht für alles, aber für die großen Dinge.',
      'shadow_text':
          'Schatten: Bitterkeit, wenn du nicht anerkannt wirst. Übung: Selbst-Anerkennung & Ruhe zulassen.',
      'sort_order': 4,
    },
    {
      'category': 'type',
      'key': 'reflector',
      'title': 'Reflector',
      'emoji': '🌕',
      'keywords': <String>['Spiegel', 'Mond', 'Gemeinschaft', 'Zeit'],
      'short_text': 'Ca. 1 %. Du bist der Spiegel der Gesellschaft.',
      'deep_text':
          'Reflektoren haben kein definiertes Zentrum. Ihre Aura ist offen, nimmt alles wahr. Sie brauchen einen vollen Mondzyklus (28 Tage), bevor wichtige Entscheidungen klar werden. Strategie: warten, atmen, Umgebung wählen.',
      'shadow_text':
          'Schatten: Enttäuschung, wenn du die Gemeinschaft spiegelst, in der du nicht gesund bist. Übung: Umgebung bewusst wählen.',
      'sort_order': 5,
    },
    {
      'category': 'authority',
      'key': 'emotional',
      'title': 'Emotionale Autorität',
      'emoji': '🌊',
      'keywords': <String>['Welle', 'Klarheit', 'Warten', 'Stimmung'],
      'short_text':
          'Warte die emotionale Welle ab. Keine Wahrheit in der Höhe oder Tiefe.',
      'deep_text':
          'Mit definiertem Solarplexus brauchst du Zeit. Deine Klarheit kommt nicht im Moment, sondern über Stunden oder Tage – wenn du Freude, Zweifel, Ruhe gleichermaßen durchlaufen hast.',
      'shadow_text':
          'Schatten: Impulsive Zusagen, die du später bereust. Übung: "Schlaf eine Nacht drüber."',
      'sort_order': 1,
    },
    {
      'category': 'authority',
      'key': 'sacral',
      'title': 'Sakrale Autorität',
      'emoji': '🔊',
      'keywords': <String>['Bauch', 'Ja-Nein', 'Sofort', 'Körperlich'],
      'short_text': 'Dein Bauch weiß: "Uh-huh" (ja) oder "Un-uh" (nein).',
      'deep_text':
          'Generatoren ohne definierten Solarplexus entscheiden aus dem Sakral. Die Antwort kommt als Geräusch oder Körpergefühl im Moment der Frage. Vertraue, es braucht keine Analyse.',
      'shadow_text':
          'Schatten: Kopf-Stimme übertönt das Bauch-Gefühl. Übung: Fragen so stellen, dass "Ja/Nein" reicht.',
      'sort_order': 2,
    },
    {
      'category': 'authority',
      'key': 'splenic',
      'title': 'Splenische Autorität',
      'emoji': '🦴',
      'keywords': <String>['Intuition', 'Jetzt', 'Flüsternd', 'Überleben'],
      'short_text': 'Eine leise, blitzartige Stimme im Moment. Einmal.',
      'deep_text':
          'Die Milz spricht spontan und leise. Sie wiederholt sich nicht. Wer diese Autorität hat, muss lernen, ihrem ersten Impuls zu vertrauen – sie ist das älteste Überlebens-Organ im Körper.',
      'shadow_text':
          'Schatten: Die Stimme ignorieren, dann zu spät bemerken. Übung: den ersten Impuls notieren.',
      'sort_order': 3,
    },
    {
      'category': 'authority',
      'key': 'ego',
      'title': 'Ego-/Herz-Autorität',
      'emoji': '❤️‍🔥',
      'keywords': <String>['Willen', 'Versprechen', 'Ich-will', 'Ressource'],
      'short_text': 'Was du willst. Was du versprichst, das hältst du.',
      'deep_text':
          'Sehr selten. Der Wille des Herzens entscheidet. Diese Autorität folgt dem "Ich will" – authentisch, wenn es zu den eigenen Ressourcen passt. Das Versprechen ist heilig.',
      'shadow_text':
          'Schatten: Überversprechen aus Ego. Übung: erst fühlen: habe ich wirklich Kraft dafür?',
      'sort_order': 4,
    },
    {
      'category': 'authority',
      'key': 'self_projected',
      'title': 'Selbst-projizierte Autorität',
      'emoji': '🎙️',
      'keywords': <String>['Sprache', 'Laut denken', 'Kehle', 'Identität'],
      'short_text': 'Sprich es aus – und höre, was du sagst.',
      'deep_text':
          'Projektoren mit definierter Kehle + G-Zentrum. Deine Wahrheit wird hörbar, wenn du sie aussprichst. Du brauchst Zuhörer – nicht für Rat, sondern als Resonanzraum.',
      'shadow_text':
          'Schatten: Schweigen im entscheidenden Moment. Übung: vertrauenswürdigen Kreis finden.',
      'sort_order': 5,
    },
    {
      'category': 'authority',
      'key': 'lunar',
      'title': 'Mond-Autorität',
      'emoji': '🌙',
      'keywords': <String>['28 Tage', 'Transit', 'Klarheit', 'Zyklus'],
      'short_text': 'Eine volle Mond-Runde – dann weißt du.',
      'deep_text':
          'Nur Reflektoren. Eine Entscheidung braucht 28 Tage, in denen sich der Mond durch alle 64 Tore bewegt. Erst dann hast du jede Facette gespürt.',
      'shadow_text':
          'Schatten: Unter Druck zu schnell "ja" sagen. Übung: Zeit als Geschenk einfordern.',
      'sort_order': 6,
    },
    {
      'category': 'authority',
      'key': 'mental',
      'title': 'Mentale Autorität',
      'emoji': '🧠',
      'keywords': <String>[
        'Projektoren',
        'Umgebung',
        'Austausch',
        'Klarheit durch Gespräch'
      ],
      'short_text':
          'Kein Bauch-Kompass. Klarheit kommt durch Umgebung und Gespräch.',
      'deep_text':
          'Projektoren ohne definierte Motoren. Die Umgebung spiegelt, was stimmig ist. Du triffst Entscheidungen im Austausch mit vertrauten Menschen an stimmigen Orten.',
      'shadow_text':
          'Schatten: Allein in Enge kreisen. Übung: ins Freie, ins Gespräch.',
      'sort_order': 7,
    },
    {
      'category': 'strategy',
      'key': 'inform',
      'title': 'Informieren',
      'emoji': '📣',
      'keywords': <String>['Manifestor', 'Frieden', 'Vorankündigung'],
      'short_text': 'Sag es, bevor du handelst.',
      'deep_text':
          'Die Strategie des Manifestors. Informieren heißt nicht um Erlaubnis bitten – sondern die anderen aus dem Weg der eigenen Kraft nehmen.',
      'shadow_text':
          'Ohne Informieren entsteht Wut und Widerstand. Übung: „Ich werde jetzt X tun." ohne Rechtfertigung.',
      'sort_order': 1,
    },
    {
      'category': 'strategy',
      'key': 'respond',
      'title': 'Antworten',
      'emoji': '👂',
      'keywords': <String>['Generator', 'Sakral', 'Warten auf Anklopfen'],
      'short_text': 'Warte, bis das Leben anklopft.',
      'deep_text':
          'Generatoren und MGs. Die Welt fragt dich – dein Sakral antwortet. Initiieren ohne Frage führt zu Frust.',
      'shadow_text':
          'Schatten: immer selbst anfangen, dann wundern, wieso niemand mitmacht. Übung: sichtbar werden, aber warten.',
      'sort_order': 2,
    },
    {
      'category': 'strategy',
      'key': 'wait_invitation',
      'title': 'Auf Einladung warten',
      'emoji': '✉️',
      'keywords': <String>['Projector', 'Erkannt werden', 'Große Dinge'],
      'short_text': 'Für die großen Themen: Karriere, Liebe, Heimat.',
      'deep_text':
          'Projektoren werden eingeladen, wenn sie gesehen und erkannt sind. Nicht für Alltagsdinge, sondern für das, was dein Leben prägt.',
      'shadow_text':
          'Schatten: sich aufdrängen. Übung: sichtbar sein, aber nicht drängen.',
      'sort_order': 3,
    },
    {
      'category': 'strategy',
      'key': 'wait_lunar',
      'title': 'Einen Mondzyklus warten',
      'emoji': '🌕',
      'keywords': <String>['Reflector', '28 Tage', 'Gemeinschaft'],
      'short_text': 'Gib jeder großen Entscheidung 28 Tage.',
      'deep_text':
          'Nur Reflektoren. Der Mond ist der beständige innere Impulsgeber. Deine Wahrheit zeigt sich über den Zyklus hinweg.',
      'shadow_text':
          'Schatten: Druck, jetzt zu entscheiden. Übung: Zeit einfordern.',
      'sort_order': 4,
    },
    {
      'category': 'center',
      'key': 'head',
      'title': 'Kopf-Zentrum',
      'emoji': '💡',
      'keywords': <String>['Inspiration', 'Frage', 'Druck'],
      'short_text': 'Inspirations-Druck. Woher kommen deine Fragen?',
      'deep_text':
          'Das Kopf-Zentrum ist Druck: es will wissen. Definiert = dein Denken hat einen konstanten Impuls. Offen = du nimmst Fragen anderer auf und verstärkst sie – gefährlich, wenn sie nicht deine sind.',
      'shadow_text':
          'Schatten offen: Gedanken-Karussell. Übung: "Ist diese Frage wirklich meine?"',
      'sort_order': 1,
    },
    {
      'category': 'center',
      'key': 'ajna',
      'title': 'Ajna-Zentrum',
      'emoji': '🔍',
      'keywords': <String>['Analyse', 'Konzept', 'Denken'],
      'short_text': 'Wie du verarbeitest, was du denkst.',
      'deep_text':
          'Die Ajna verarbeitet. Definiert = feste Art zu denken. Offen = Flexibilität, kann aber zu „Ich muss sicher sein" werden.',
      'shadow_text':
          'Schatten offen: Scheinsicherheit. Übung: nicht jedes Konzept gleich festnageln.',
      'sort_order': 2,
    },
    {
      'category': 'center',
      'key': 'throat',
      'title': 'Kehl-Zentrum',
      'emoji': '🗣️',
      'keywords': <String>['Manifestation', 'Sprache', 'Handeln'],
      'short_text': 'Das Tor zur Welt. Wie du manifestierst.',
      'deep_text':
          'Die Kehle ist der Ort der Manifestation. Nur wenn ein Motor zur Kehle verbunden ist, kann jemand mit konstanter Kraft initiieren. Offen = Stimme klingt je nach Gegenüber anders.',
      'shadow_text':
          'Schatten offen: Sprechen, um aufzufallen. Übung: sprechen, wenn du angesprochen wirst.',
      'sort_order': 3,
    },
    {
      'category': 'center',
      'key': 'g',
      'title': 'G-Zentrum',
      'emoji': '🧭',
      'keywords': <String>['Identität', 'Liebe', 'Richtung'],
      'short_text': 'Magnetmonopol. Wer du bist, wohin du gehörst.',
      'deep_text':
          'Das G-Zentrum zieht magnetisch an, was zu deinem Leben gehört. Definiert = feste Identität und Richtung. Offen = Identität wechselt, geführt vom Ort und den Menschen.',
      'shadow_text':
          'Schatten offen: Identitätssuche. Übung: Orte wählen, statt sich selbst zu "finden".',
      'sort_order': 4,
    },
    {
      'category': 'center',
      'key': 'heart',
      'title': 'Herz-/Ego-Zentrum',
      'emoji': '❤️',
      'keywords': <String>['Willen', 'Ressource', 'Versprechen'],
      'short_text': 'Wille, Ego, Materie, Versprechen.',
      'deep_text':
          'Das Herz ist ein Motor des Willens. Definiert = konstante Willenskraft, kann sich selbst etwas beweisen. Offen (die Mehrheit) = kein konstantes "Ich will", sich beweisen müssen ist Schatten.',
      'shadow_text':
          'Schatten offen: zu viel versprechen, um dazuzugehören. Übung: nichts beweisen müssen.',
      'sort_order': 5,
    },
    {
      'category': 'center',
      'key': 'sacral',
      'title': 'Sakral-Zentrum',
      'emoji': '⚙️',
      'keywords': <String>['Energie', 'Antwort', 'Sexualität', 'Lebenskraft'],
      'short_text': 'Motor des Lebens. Nur Generatoren haben ihn definiert.',
      'deep_text':
          'Das Sakral ist der stärkste Motor. Definiert = nachhaltige Lebensenergie, die durch Ja/Nein antwortet. Offen = kennt seine eigene Energie nicht; nimmt sie von anderen auf.',
      'shadow_text':
          'Schatten offen: bis zum Burnout arbeiten, weil man den eigenen Rhythmus nicht spürt. Übung: Körper als Lehrer.',
      'sort_order': 6,
    },
    {
      'category': 'center',
      'key': 'solar_plexus',
      'title': 'Solarplexus',
      'emoji': '🌊',
      'keywords': <String>['Emotion', 'Welle', 'Intimität'],
      'short_text': 'Gefühls-Motor. Welle von Hoch zu Tief.',
      'deep_text':
          'Der Solarplexus arbeitet in Wellen. Definiert = Klarheit braucht Zeit (emotionale Autorität). Offen = nimmt die Wellen anderer auf, verstärkt sie – gefährlich in Konflikten.',
      'shadow_text':
          'Schatten offen: Drama meiden um jeden Preis. Übung: Wahrheit sprechen, wenn die Welle der anderen nicht deine ist.',
      'sort_order': 7,
    },
    {
      'category': 'center',
      'key': 'spleen',
      'title': 'Milz-Zentrum',
      'emoji': '🦴',
      'keywords': <String>['Intuition', 'Angst', 'Immunsystem', 'Jetzt'],
      'short_text': 'Leise Intuition. Immunsystem des Körpers und Geistes.',
      'deep_text':
          'Die Milz spricht flüsternd im Jetzt. Definiert = konstante Intuition, Wohlbefinden. Offen = chronische Angst, aber auch: die Gabe, Angst als Kompass zu lesen, was nicht stimmt.',
      'shadow_text':
          'Schatten offen: an Ungesundem festhalten, weil Loslassen Angst macht. Übung: das Flüstern ernst nehmen.',
      'sort_order': 8,
    },
    {
      'category': 'center',
      'key': 'root',
      'title': 'Wurzel-Zentrum',
      'emoji': '🔥',
      'keywords': <String>['Adrenalin', 'Druck', 'Stress'],
      'short_text': 'Druck-Zentrum. Deadlines, Adrenalin, Antrieb.',
      'deep_text':
          'Die Wurzel ist Druck für Aktion. Definiert = konstanter Antrieb. Offen = ständig unter Druck, etwas schnell fertig zu bekommen – dabei gibt es nichts zu beenden.',
      'shadow_text':
          'Schatten offen: alles sofort, keine Ruhe. Übung: Druck fühlen, aber nicht ihm glauben.',
      'sort_order': 9,
    },
    {
      'category': 'gate',
      'key': '1',
      'title': 'Selbst-Ausdruck',
      'emoji': '1️⃣',
      'keywords': <String>['Kreativität', 'Inspiration', 'Rolle'],
      'short_text': 'Das kreative Selbst: dein einzigartiger Ausdruck.',
      'sort_order': 1,
    },
    {
      'category': 'gate',
      'key': '2',
      'title': 'Richtung des Selbst',
      'emoji': '2️⃣',
      'keywords': <String>['Empfang', 'Richtung', 'Führung'],
      'short_text': 'Die Empfängerin. Du kennst, wohin es geht.',
      'sort_order': 2,
    },
    {
      'category': 'gate',
      'key': '3',
      'title': 'Ordnung',
      'emoji': '3️⃣',
      'keywords': <String>['Anfang', 'Chaos', 'Mutation'],
      'short_text': 'Schwierigkeiten am Anfang. Ordnung aus Chaos.',
      'sort_order': 3,
    },
    {
      'category': 'gate',
      'key': '4',
      'title': 'Formulierung',
      'emoji': '4️⃣',
      'keywords': <String>['Antwort', 'Jugendliche Torheit', 'Logik'],
      'short_text': 'Antworten – wartet auf Fragen.',
      'sort_order': 4,
    },
    {
      'category': 'gate',
      'key': '5',
      'title': 'Rhythmus',
      'emoji': '5️⃣',
      'keywords': <String>['Muster', 'Routine', 'Warten'],
      'short_text': 'Feste Muster. Geduld, bis der Moment reif ist.',
      'sort_order': 5,
    },
    {
      'category': 'gate',
      'key': '6',
      'title': 'Reibung',
      'emoji': '6️⃣',
      'keywords': <String>['Konflikt', 'Intimität', 'Grenze'],
      'short_text': 'Der Grenz-Hüter emotionaler Intimität.',
      'sort_order': 6,
    },
    {
      'category': 'gate',
      'key': '7',
      'title': 'Rolle des Selbst',
      'emoji': '7️⃣',
      'keywords': <String>['Führung', 'Einfluss', 'Anerkennung'],
      'short_text': 'Die Rolle: wie du logisch führst.',
      'sort_order': 7,
    },
    {
      'category': 'gate',
      'key': '8',
      'title': 'Beitrag',
      'emoji': '8️⃣',
      'keywords': <String>['Individualität', 'Beispiel', 'Ausstrahlung'],
      'short_text': 'Das Individuum, das durch Beispiel beiträgt.',
      'sort_order': 8,
    },
    {
      'category': 'gate',
      'key': '9',
      'title': 'Fokus',
      'emoji': '9️⃣',
      'keywords': <String>['Details', 'Konzentration', 'Kleinigkeiten'],
      'short_text': 'Das Kleine. Fokus auf das, was zählt.',
      'sort_order': 9,
    },
    {
      'category': 'gate',
      'key': '10',
      'title': 'Verhalten',
      'emoji': '🔟',
      'keywords': <String>['Selbstliebe', 'Authentizität', 'Würde'],
      'short_text': 'Verhalten des Selbst. Liebe dich selbst.',
      'sort_order': 10,
    },
    {
      'category': 'gate',
      'key': '11',
      'title': 'Ideen',
      'emoji': '1️⃣1️⃣',
      'keywords': <String>['Konzepte', 'Frieden', 'Lehren'],
      'short_text': 'Ideen kommen und gehen. Harmoniebringer.',
      'sort_order': 11,
    },
    {
      'category': 'gate',
      'key': '12',
      'title': 'Vorsicht',
      'emoji': '1️⃣2️⃣',
      'keywords': <String>['Stille', 'Künstler', 'Timing'],
      'short_text': 'Die Stille als Ausdruckskraft.',
      'sort_order': 12,
    },
    {
      'category': 'gate',
      'key': '13',
      'title': 'Zuhörer',
      'emoji': '1️⃣3️⃣',
      'keywords': <String>['Erinnerung', 'Chronist', 'Zuhörer'],
      'short_text': 'Der Chronist des Lebens.',
      'sort_order': 13,
    },
    {
      'category': 'gate',
      'key': '14',
      'title': 'Macht',
      'emoji': '1️⃣4️⃣',
      'keywords': <String>['Reichtum', 'Durchhaltevermögen', 'Fülle'],
      'short_text': 'Macht durch Geduld und Fülle.',
      'sort_order': 14,
    },
    {
      'category': 'gate',
      'key': '15',
      'title': 'Extreme',
      'emoji': '1️⃣5️⃣',
      'keywords': <String>['Rhythmus', 'Vielfalt', 'Menschheit'],
      'short_text': 'Die Liebe zur Menschheit in ihren Extremen.',
      'sort_order': 15,
    },
    {
      'category': 'gate',
      'key': '16',
      'title': 'Fähigkeiten',
      'emoji': '1️⃣6️⃣',
      'keywords': <String>['Talent', 'Übung', 'Begeisterung'],
      'short_text': 'Enthusiasmus, der Fähigkeiten formt.',
      'sort_order': 16,
    },
    {
      'category': 'gate',
      'key': '17',
      'title': 'Meinungen',
      'emoji': '1️⃣7️⃣',
      'keywords': <String>['Logik', 'Führung', 'Zukunft'],
      'short_text': 'Meinungen, die sich als Muster herausstellen.',
      'sort_order': 17,
    },
    {
      'category': 'gate',
      'key': '18',
      'title': 'Korrektur',
      'emoji': '1️⃣8️⃣',
      'keywords': <String>['Kritik', 'Muster', 'Heilung'],
      'short_text': 'Was am Muster verbessert werden will.',
      'sort_order': 18,
    },
    {
      'category': 'gate',
      'key': '19',
      'title': 'Wünsche',
      'emoji': '1️⃣9️⃣',
      'keywords': <String>['Bedürfnis', 'Stamm', 'Berührung'],
      'short_text': 'Der Ruf nach Nähe und Ressourcen.',
      'sort_order': 19,
    },
    {
      'category': 'gate',
      'key': '20',
      'title': 'Jetzt',
      'emoji': '2️⃣0️⃣',
      'keywords': <String>['Gegenwart', 'Metamorphose', 'Handlung'],
      'short_text': 'Jetzt. Das unmittelbar Jetzt.',
      'sort_order': 20,
    },
    {
      'category': 'gate',
      'key': '21',
      'title': 'Kontrolle',
      'emoji': '2️⃣1️⃣',
      'keywords': <String>['Autonomie', 'Führung', 'Material'],
      'short_text': 'Kontrolle über die eigene Domäne.',
      'sort_order': 21,
    },
    {
      'category': 'gate',
      'key': '22',
      'title': 'Offenheit',
      'emoji': '2️⃣2️⃣',
      'keywords': <String>['Anmut', 'Kunst', 'Hingabe'],
      'short_text': 'Anmut. Offenheit für den emotionalen Moment.',
      'sort_order': 22,
    },
    {
      'category': 'gate',
      'key': '23',
      'title': 'Assimilation',
      'emoji': '2️⃣3️⃣',
      'keywords': <String>['Individualität', 'Erklären', 'Timing'],
      'short_text': 'Die Erkenntnis zur rechten Zeit teilen.',
      'sort_order': 23,
    },
    {
      'category': 'gate',
      'key': '24',
      'title': 'Rationalisierung',
      'emoji': '2️⃣4️⃣',
      'keywords': <String>['Rückblick', 'Wiederkehr', 'Verarbeitung'],
      'short_text': 'Das immer wieder Zurückkommen zu einem Thema.',
      'sort_order': 24,
    },
    {
      'category': 'gate',
      'key': '25',
      'title': 'Geist des Selbst',
      'emoji': '2️⃣5️⃣',
      'keywords': <String>['Unschuld', 'Liebe', 'Universum'],
      'short_text': 'Der Geist. Unschuldige universelle Liebe.',
      'sort_order': 25,
    },
    {
      'category': 'gate',
      'key': '26',
      'title': 'Egoist',
      'emoji': '2️⃣6️⃣',
      'keywords': <String>['Händler', 'Erinnerung', 'Übertragung'],
      'short_text': 'Das Ego-Gedächtnis. Der geschickte Übermittler.',
      'sort_order': 26,
    },
    {
      'category': 'gate',
      'key': '27',
      'title': 'Fürsorge',
      'emoji': '2️⃣7️⃣',
      'keywords': <String>['Nähren', 'Verantwortung', 'Stamm'],
      'short_text': 'Fürsorge für die, die dir anvertraut sind.',
      'sort_order': 27,
    },
    {
      'category': 'gate',
      'key': '28',
      'title': 'Spieler',
      'emoji': '2️⃣8️⃣',
      'keywords': <String>['Risiko', 'Sinn', 'Kampf'],
      'short_text': 'Das Spiel um den Sinn. Der Kämpfer.',
      'sort_order': 28,
    },
    {
      'category': 'gate',
      'key': '29',
      'title': 'Hingabe',
      'emoji': '2️⃣9️⃣',
      'keywords': <String>['Ja sagen', 'Engagement', 'Ausdauer'],
      'short_text': 'Die Kraft des Ja – sorgfältig gewählt.',
      'sort_order': 29,
    },
    {
      'category': 'gate',
      'key': '30',
      'title': 'Gefühle',
      'emoji': '3️⃣0️⃣',
      'keywords': <String>['Wünsche', 'Sehnsucht', 'Schicksal'],
      'short_text': 'Die feurigen Wünsche und Sehnsüchte.',
      'sort_order': 30,
    },
    {
      'category': 'gate',
      'key': '31',
      'title': 'Einfluss',
      'emoji': '3️⃣1️⃣',
      'keywords': <String>['Demokratie', 'Führung', 'Stimme'],
      'short_text': 'Einfluss durch demokratische Führung.',
      'sort_order': 31,
    },
    {
      'category': 'gate',
      'key': '32',
      'title': 'Beständigkeit',
      'emoji': '3️⃣2️⃣',
      'keywords': <String>['Dauer', 'Transformation', 'Klugheit'],
      'short_text': 'Was bleibt, wenn alles andere vergeht.',
      'sort_order': 32,
    },
    {
      'category': 'gate',
      'key': '33',
      'title': 'Privatheit',
      'emoji': '3️⃣3️⃣',
      'keywords': <String>['Rückzug', 'Erzählen', 'Reflexion'],
      'short_text': 'Rückzug, um das Geschehene zu erinnern.',
      'sort_order': 33,
    },
    {
      'category': 'gate',
      'key': '34',
      'title': 'Kraft',
      'emoji': '3️⃣4️⃣',
      'keywords': <String>['Macht', 'Beschäftigung', 'Selbstvertrauen'],
      'short_text': 'Pure Kraft. Aktivität aus Selbstvertrauen.',
      'sort_order': 34,
    },
    {
      'category': 'gate',
      'key': '35',
      'title': 'Wandel',
      'emoji': '3️⃣5️⃣',
      'keywords': <String>['Fortschritt', 'Erfahrung', 'Reise'],
      'short_text': 'Fortschritt durch Erfahrung. Sehnsucht nach Neuem.',
      'sort_order': 35,
    },
    {
      'category': 'gate',
      'key': '36',
      'title': 'Krise',
      'emoji': '3️⃣6️⃣',
      'keywords': <String>['Tiefe', 'Gefühl', 'Emotion'],
      'short_text': 'Die Dunkelheit des Gefühls – der Durchgang.',
      'sort_order': 36,
    },
    {
      'category': 'gate',
      'key': '37',
      'title': 'Freundschaft',
      'emoji': '3️⃣7️⃣',
      'keywords': <String>['Familie', 'Vereinbarung', 'Frieden'],
      'short_text': 'Der Handschlag. Familie durch Vereinbarung.',
      'sort_order': 37,
    },
    {
      'category': 'gate',
      'key': '38',
      'title': 'Kämpfer',
      'emoji': '3️⃣8️⃣',
      'keywords': <String>['Opposition', 'Sinn', 'Vision'],
      'short_text': 'Der Kampf für das, was Bedeutung hat.',
      'sort_order': 38,
    },
    {
      'category': 'gate',
      'key': '39',
      'title': 'Provokation',
      'emoji': '3️⃣9️⃣',
      'keywords': <String>['Hindernis', 'Geist', 'Auslöser'],
      'short_text': 'Der, der stört, um Geist freizusetzen.',
      'sort_order': 39,
    },
    {
      'category': 'gate',
      'key': '40',
      'title': 'Alleinsein',
      'emoji': '4️⃣0️⃣',
      'keywords': <String>['Befreiung', 'Wille', 'Grenze'],
      'short_text': 'Alleine. Die Befreiung der eigenen Willenskraft.',
      'sort_order': 40,
    },
    {
      'category': 'gate',
      'key': '41',
      'title': 'Vorfreude',
      'emoji': '4️⃣1️⃣',
      'keywords': <String>['Kontraktion', 'Fantasie', 'Beginn'],
      'short_text': 'Die Schwelle. Fantasie vor dem Beginn.',
      'sort_order': 41,
    },
    {
      'category': 'gate',
      'key': '42',
      'title': 'Wachstum',
      'emoji': '4️⃣2️⃣',
      'keywords': <String>['Zunahme', 'Abschluss', 'Zyklus'],
      'short_text': 'Zyklen abschließen, damit Neues wächst.',
      'sort_order': 42,
    },
    {
      'category': 'gate',
      'key': '43',
      'title': 'Einsicht',
      'emoji': '4️⃣3️⃣',
      'keywords': <String>['Durchbruch', 'Einzigartigkeit', 'Wissen'],
      'short_text': 'Der innere Durchbruch. Einsicht.',
      'sort_order': 43,
    },
    {
      'category': 'gate',
      'key': '44',
      'title': 'Wachsamkeit',
      'emoji': '4️⃣4️⃣',
      'keywords': <String>['Begegnung', 'Instinkt', 'Sinn'],
      'short_text': 'Der Instinkt für Menschen und Muster.',
      'sort_order': 44,
    },
    {
      'category': 'gate',
      'key': '45',
      'title': 'König',
      'emoji': '4️⃣5️⃣',
      'keywords': <String>['Sammler', 'Stamm', 'Führung'],
      'short_text': 'Der Sammler/die Königin des Stammes.',
      'sort_order': 45,
    },
    {
      'category': 'gate',
      'key': '46',
      'title': 'Glück im Körper',
      'emoji': '4️⃣6️⃣',
      'keywords': <String>['Liebe', 'Inkarnation', 'Glück'],
      'short_text': 'Die Liebe zum Körper – das große Geschenk.',
      'sort_order': 46,
    },
    {
      'category': 'gate',
      'key': '47',
      'title': 'Erkenntnis',
      'emoji': '4️⃣7️⃣',
      'keywords': <String>['Verwirklichung', 'Einsicht', 'Nachher'],
      'short_text': 'Das „Aha!" nach dem Durchdenken.',
      'sort_order': 47,
    },
    {
      'category': 'gate',
      'key': '48',
      'title': 'Tiefe',
      'emoji': '4️⃣8️⃣',
      'keywords': <String>['Brunnen', 'Weisheit', 'Unzulänglichkeit'],
      'short_text': 'Der Brunnen. Tiefe, die Weisheit gibt.',
      'sort_order': 48,
    },
    {
      'category': 'gate',
      'key': '49',
      'title': 'Revolution',
      'emoji': '4️⃣9️⃣',
      'keywords': <String>['Prinzipien', 'Rebellion', 'Reform'],
      'short_text': 'Umsturz, wenn Prinzipien verraten werden.',
      'sort_order': 49,
    },
    {
      'category': 'gate',
      'key': '50',
      'title': 'Werte',
      'emoji': '5️⃣0️⃣',
      'keywords': <String>['Gesetz', 'Verantwortung', 'Stamm'],
      'short_text': 'Die Wächterin der Stammes-Werte.',
      'sort_order': 50,
    },
    {
      'category': 'gate',
      'key': '51',
      'title': 'Schock',
      'emoji': '5️⃣1️⃣',
      'keywords': <String>['Wecken', 'Konkurrenz', 'Geist'],
      'short_text': 'Der Schock, der aufweckt.',
      'sort_order': 51,
    },
    {
      'category': 'gate',
      'key': '52',
      'title': 'Stille',
      'emoji': '5️⃣2️⃣',
      'keywords': <String>['Berg', 'Konzentration', 'Bewegungslosigkeit'],
      'short_text': 'Der Berg. Stille, die Kraft sammelt.',
      'sort_order': 52,
    },
    {
      'category': 'gate',
      'key': '53',
      'title': 'Anfänge',
      'emoji': '5️⃣3️⃣',
      'keywords': <String>['Entwicklung', 'Schritt', 'Druck'],
      'short_text': 'Druck zum Beginnen – Schritt für Schritt.',
      'sort_order': 53,
    },
    {
      'category': 'gate',
      'key': '54',
      'title': 'Ambition',
      'emoji': '5️⃣4️⃣',
      'keywords': <String>['Aufstieg', 'Ehrgeiz', 'Transformation'],
      'short_text': 'Der Aufstieg. Ehrgeiz mit Bodenhaftung.',
      'sort_order': 54,
    },
    {
      'category': 'gate',
      'key': '55',
      'title': 'Überfluss',
      'emoji': '5️⃣5️⃣',
      'keywords': <String>['Geist', 'Stimmung', 'Fülle'],
      'short_text': 'Überfluss des Geistes. Stimmungen als Tor.',
      'sort_order': 55,
    },
    {
      'category': 'gate',
      'key': '56',
      'title': 'Erzähler',
      'emoji': '5️⃣6️⃣',
      'keywords': <String>['Stimulation', 'Geschichten', 'Erfahrung'],
      'short_text': 'Der Geschichten-Erzähler des Lebens.',
      'sort_order': 56,
    },
    {
      'category': 'gate',
      'key': '57',
      'title': 'Intuition',
      'emoji': '5️⃣7️⃣',
      'keywords': <String>['Intuitive Klarheit', 'Sanftheit', 'Ohr'],
      'short_text': 'Die intuitive Klarheit im Ohr.',
      'sort_order': 57,
    },
    {
      'category': 'gate',
      'key': '58',
      'title': 'Freude',
      'emoji': '5️⃣8️⃣',
      'keywords': <String>['Vitalität', 'Kritik', 'Lebenslust'],
      'short_text': 'Die Freude, die korrigieren will.',
      'sort_order': 58,
    },
    {
      'category': 'gate',
      'key': '59',
      'title': 'Sexualität',
      'emoji': '5️⃣9️⃣',
      'keywords': <String>['Intimität', 'Zerstreuung', 'Fruchtbarkeit'],
      'short_text': 'Die Kraft der intimen Verbindung.',
      'sort_order': 59,
    },
    {
      'category': 'gate',
      'key': '60',
      'title': 'Akzeptanz',
      'emoji': '6️⃣0️⃣',
      'keywords': <String>['Begrenzung', 'Struktur', 'Evolution'],
      'short_text': 'Akzeptanz der Grenze, die Wandel ermöglicht.',
      'sort_order': 60,
    },
    {
      'category': 'gate',
      'key': '61',
      'title': 'Geheimnis',
      'emoji': '6️⃣1️⃣',
      'keywords': <String>['Innere Wahrheit', 'Mystik', 'Inspiration'],
      'short_text': 'Das Geheimnis, das inspiriert.',
      'sort_order': 61,
    },
    {
      'category': 'gate',
      'key': '62',
      'title': 'Details',
      'emoji': '6️⃣2️⃣',
      'keywords': <String>['Kleines', 'Expressionen', 'Fakten'],
      'short_text': 'Die Präzision der Details.',
      'sort_order': 62,
    },
    {
      'category': 'gate',
      'key': '63',
      'title': 'Zweifel',
      'emoji': '6️⃣3️⃣',
      'keywords': <String>['Vollendung', 'Frage', 'Logik'],
      'short_text': 'Der Zweifel, der nach Wahrheit fragt.',
      'sort_order': 63,
    },
    {
      'category': 'gate',
      'key': '64',
      'title': 'Verwirrung',
      'emoji': '6️⃣4️⃣',
      'keywords': <String>['Vor-Vollendung', 'Vergangenheit', 'Sinnsuche'],
      'short_text': 'Die reichhaltige Verwirrung vor der Klarheit.',
      'sort_order': 64,
    },
  ],
};
