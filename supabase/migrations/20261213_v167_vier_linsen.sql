-- v167 (Auftrag materie2, Vorschlag 15): zehn neue Themen fuer die Vier Linsen
-- und ganze Saetze mit Umlauten fuer die sechs alten. Ein Thema, das ueber die
-- Verwaltung geaendert wurde, bleibt wie es ist: ersetzt wird nur der Text aus
-- v122. Wiederholbar, loescht nichts.

-- The worker reads and writes with this role.
GRANT SELECT, INSERT, UPDATE ON TABLE public.cross_world_topics TO service_role;

UPDATE public.cross_world_topics SET
  title = 'Der Mond',
  subtitle = 'Ein Himmelskörper und vier Blicke darauf',
  materie_ref = 'Zwölf Menschen standen zwischen 1969 und 1972 auf dem Mond. Sie brachten 382 Kilogramm Gestein mit. Der Mond entfernt sich jedes Jahr um knapp vier Zentimeter von uns. Das misst man mit Spiegeln, die dort aufgestellt wurden.',
  energie_ref = 'Viele richten sich nach seinen Phasen: Neumond für einen Anfang, Vollmond zum Loslassen. Als Takt für ruhige Abende ist das schön, auch wenn Studien kaum einen Einfluss auf den Körper finden.',
  vorhang_ref = 'Der Mond steht auf Fahnen, Wappen und in alten Zauberbüchern. Oft ist er das Zeichen für das, was sich wandelt oder im Dunkeln liegt.',
  ursprung_ref = 'Für die Sumerer war der Mond der Gott Nanna, für die Ägypter gehörte er zu Thoth, dem Herrn der Zeit. Unser Wort Monat kommt vom Mond.',
  updated_at = NOW()
WHERE slug = 'mond'
  AND materie_ref = 'Apollo-Missionen und offene Fragen zur Mondlandung.';

UPDATE public.cross_world_topics SET
  title = 'Die Pyramide',
  subtitle = 'Bauwerk, Zeichen und Rätsel',
  materie_ref = 'Die Cheops-Pyramide war über 3.800 Jahre lang das höchste Bauwerk der Welt. Ihre Seiten zeigen fast genau nach Norden, Süden, Osten und Westen. Wie man die Steine hob, wird noch immer erforscht.',
  energie_ref = 'Manche setzen sich in kleine Pyramiden aus Holz oder Kupfer, um ruhiger zu werden. Messen ließ sich eine besondere Kraft der Form bisher nicht. Die klare Gestalt hilft aber vielen beim Sammeln.',
  vorhang_ref = 'Auf der Dollarnote schwebt ein Auge über einer Pyramide ohne Spitze. Das Bild stammt vom Großen Siegel der USA aus dem Jahr 1782. Viele sehen darin ein Zeichen geheimer Macht.',
  ursprung_ref = 'Auch die Maya und andere Völker bauten gestufte Berge aus Stein. In vielen Schöpfungsgeschichten taucht zuerst ein Hügel aus dem Wasser auf. Ein Weg von der Erde zum Himmel ist die Pyramide fast überall.',
  updated_at = NOW()
WHERE slug = 'pyramide'
  AND materie_ref = 'Ingenieurskunst, Vermessung und Bautechnik der Pyramiden.';

UPDATE public.cross_world_topics SET
  title = 'Die Schlange',
  subtitle = 'Vom Tier zum Zeichen',
  materie_ref = 'Schlangen riechen mit der Zunge und spüren jede Erschütterung des Bodens. Nur ein kleiner Teil ist für Menschen gefährlich. Trotzdem sterben weltweit jedes Jahr Zehntausende an Bissen, meist weil das Gegengift fehlt.',
  energie_ref = 'Im Yoga ruht am Ende der Wirbelsäule eine eingerollte Schlange, die Kundalini. Durch Übung soll sie erwachen und aufsteigen.',
  vorhang_ref = 'Sie verführt im Paradies, sie schützt den Pharao, und sie windet sich um den Stab des Arztes. Kaum ein Tier steht zugleich so sehr für Gefahr und für Wissen.',
  ursprung_ref = 'Bei den Germanen liegt sie rund um die Welt und beißt sich in den Schwanz. Im Gilgamesch-Epos frisst sie das Kraut des ewigen Lebens. Weil sie ihre Haut abstreift, galt sie als unsterblich.',
  updated_at = NOW()
WHERE slug = 'schlange'
  AND materie_ref = 'Biologie, Gift und reale Gefahr -- und ihre Mythologisierung.';

UPDATE public.cross_world_topics SET
  title = 'Das Wasser',
  subtitle = 'Woher das Leben kommt',
  materie_ref = 'Nur knapp drei Prozent des Wassers auf der Erde sind süß, und das meiste davon ist Eis. Über zwei Milliarden Menschen haben zu Hause kein sicheres Trinkwasser. Um Flüsse wie Nil und Jordan streiten Staaten seit Langem.',
  energie_ref = 'Wasser reinigt, nicht nur den Körper. Darum gibt es Taufe, Waschung und Bad in fast jeder Religion. Wer bewusst ein Glas trinkt oder am Bach sitzt, kommt oft schneller zur Ruhe.',
  vorhang_ref = 'Wer das Wasser hat, hat die Macht. Schon alte Reiche herrschten über Kanäle. Heute geht es um Staudämme, Quellen und die Frage, ob Wasser eine Ware sein darf.',
  ursprung_ref = 'Am Anfang war das Wasser, so erzählen es Babylonier, Ägypter und die Bibel. Und fast überall gibt es eine Sage von der großen Flut.',
  updated_at = NOW()
WHERE slug = 'wasser'
  AND materie_ref = 'Hydrologie, Trinkwasser und geopolitische Wasserkonflikte.';

UPDATE public.cross_world_topics SET
  title = 'Die Sonne',
  subtitle = 'Licht, Macht und Verehrung',
  materie_ref = 'Ihr Licht braucht gut acht Minuten bis zu uns. In ihrem Innern verschmilzt Wasserstoff zu Helium, seit rund 4,6 Milliarden Jahren. Starke Ausbrüche können Satelliten und Stromnetze stören.',
  energie_ref = 'Viele begrüßen sie am Morgen mit Bewegung und Atem. Tageslicht am Vormittag hilft tatsächlich beim Einschlafen am Abend. Schau dabei nie direkt in die Sonne.',
  vorhang_ref = 'Ludwig XIV. ließ sich als Sonnenkönig feiern, und römische Kaiser trugen eine Strahlenkrone. Wer herrschen wollte, stellte sich gern ins Licht.',
  ursprung_ref = 'Re fuhr in Ägypten täglich mit der Barke über den Himmel, bei den Griechen lenkte Helios einen Wagen. In Stonehenge und Newgrange fingen Menschen ihr Licht mit Steinen ein.',
  updated_at = NOW()
WHERE slug = 'sonne'
  AND materie_ref = 'Astrophysik der Sonne und ihr Einfluss aufs Klima.';

UPDATE public.cross_world_topics SET
  title = 'Tod und Wiedergeburt',
  subtitle = 'Die Frage, die alle teilen',
  materie_ref = 'Ärzte stellen den Tod heute am Gehirn fest, nicht mehr allein am Herzen. Nach einer Wiederbelebung erzählt etwa jeder Zehnte von Licht, einem Tunnel oder großer Ruhe. Was dabei geschieht, wird erforscht.',
  energie_ref = 'Hinduismus und Buddhismus lehren, dass nach dem Tod ein neues Leben folgt. Wie es aussieht, hängt davon ab, was man getan hat. Andere sprechen von einer Reise der Seele.',
  vorhang_ref = 'In den Mysterien von Eleusis erlebten Griechen nachts etwas, das ihnen die Angst vor dem Tod nahm. Wer es verriet, musste selbst mit dem Tod rechnen. Das Geheimnis hielt fast zweitausend Jahre.',
  ursprung_ref = 'In Ägypten wird das Herz gegen eine Feder gewogen. Osiris stirbt und lebt wieder auf, so wie das Korn im Frühjahr. Schon vor sehr langer Zeit gab man Toten Schmuck und Essen mit.',
  updated_at = NOW()
WHERE slug = 'tod-wiedergeburt'
  AND materie_ref = 'Biologischer Tod, Nahtod-Forschung und ihre Deutung.';

INSERT INTO public.cross_world_topics
  (slug, title, subtitle, emoji, sort_order, materie_ref, energie_ref, vorhang_ref, ursprung_ref)
VALUES
  ('mond', 'Der Mond', 'Ein Himmelskörper und vier Blicke darauf', '🌙', 10,
   'Zwölf Menschen standen zwischen 1969 und 1972 auf dem Mond. Sie brachten 382 Kilogramm Gestein mit. Der Mond entfernt sich jedes Jahr um knapp vier Zentimeter von uns. Das misst man mit Spiegeln, die dort aufgestellt wurden.',
   'Viele richten sich nach seinen Phasen: Neumond für einen Anfang, Vollmond zum Loslassen. Als Takt für ruhige Abende ist das schön, auch wenn Studien kaum einen Einfluss auf den Körper finden.',
   'Der Mond steht auf Fahnen, Wappen und in alten Zauberbüchern. Oft ist er das Zeichen für das, was sich wandelt oder im Dunkeln liegt.',
   'Für die Sumerer war der Mond der Gott Nanna, für die Ägypter gehörte er zu Thoth, dem Herrn der Zeit. Unser Wort Monat kommt vom Mond.'),
  ('pyramide', 'Die Pyramide', 'Bauwerk, Zeichen und Rätsel', '🔺', 20,
   'Die Cheops-Pyramide war über 3.800 Jahre lang das höchste Bauwerk der Welt. Ihre Seiten zeigen fast genau nach Norden, Süden, Osten und Westen. Wie man die Steine hob, wird noch immer erforscht.',
   'Manche setzen sich in kleine Pyramiden aus Holz oder Kupfer, um ruhiger zu werden. Messen ließ sich eine besondere Kraft der Form bisher nicht. Die klare Gestalt hilft aber vielen beim Sammeln.',
   'Auf der Dollarnote schwebt ein Auge über einer Pyramide ohne Spitze. Das Bild stammt vom Großen Siegel der USA aus dem Jahr 1782. Viele sehen darin ein Zeichen geheimer Macht.',
   'Auch die Maya und andere Völker bauten gestufte Berge aus Stein. In vielen Schöpfungsgeschichten taucht zuerst ein Hügel aus dem Wasser auf. Ein Weg von der Erde zum Himmel ist die Pyramide fast überall.'),
  ('schlange', 'Die Schlange', 'Vom Tier zum Zeichen', '🐍', 30,
   'Schlangen riechen mit der Zunge und spüren jede Erschütterung des Bodens. Nur ein kleiner Teil ist für Menschen gefährlich. Trotzdem sterben weltweit jedes Jahr Zehntausende an Bissen, meist weil das Gegengift fehlt.',
   'Im Yoga ruht am Ende der Wirbelsäule eine eingerollte Schlange, die Kundalini. Durch Übung soll sie erwachen und aufsteigen.',
   'Sie verführt im Paradies, sie schützt den Pharao, und sie windet sich um den Stab des Arztes. Kaum ein Tier steht zugleich so sehr für Gefahr und für Wissen.',
   'Bei den Germanen liegt sie rund um die Welt und beißt sich in den Schwanz. Im Gilgamesch-Epos frisst sie das Kraut des ewigen Lebens. Weil sie ihre Haut abstreift, galt sie als unsterblich.'),
  ('wasser', 'Das Wasser', 'Woher das Leben kommt', '💧', 40,
   'Nur knapp drei Prozent des Wassers auf der Erde sind süß, und das meiste davon ist Eis. Über zwei Milliarden Menschen haben zu Hause kein sicheres Trinkwasser. Um Flüsse wie Nil und Jordan streiten Staaten seit Langem.',
   'Wasser reinigt, nicht nur den Körper. Darum gibt es Taufe, Waschung und Bad in fast jeder Religion. Wer bewusst ein Glas trinkt oder am Bach sitzt, kommt oft schneller zur Ruhe.',
   'Wer das Wasser hat, hat die Macht. Schon alte Reiche herrschten über Kanäle. Heute geht es um Staudämme, Quellen und die Frage, ob Wasser eine Ware sein darf.',
   'Am Anfang war das Wasser, so erzählen es Babylonier, Ägypter und die Bibel. Und fast überall gibt es eine Sage von der großen Flut.'),
  ('sonne', 'Die Sonne', 'Licht, Macht und Verehrung', '☀️', 50,
   'Ihr Licht braucht gut acht Minuten bis zu uns. In ihrem Innern verschmilzt Wasserstoff zu Helium, seit rund 4,6 Milliarden Jahren. Starke Ausbrüche können Satelliten und Stromnetze stören.',
   'Viele begrüßen sie am Morgen mit Bewegung und Atem. Tageslicht am Vormittag hilft tatsächlich beim Einschlafen am Abend. Schau dabei nie direkt in die Sonne.',
   'Ludwig XIV. ließ sich als Sonnenkönig feiern, und römische Kaiser trugen eine Strahlenkrone. Wer herrschen wollte, stellte sich gern ins Licht.',
   'Re fuhr in Ägypten täglich mit der Barke über den Himmel, bei den Griechen lenkte Helios einen Wagen. In Stonehenge und Newgrange fingen Menschen ihr Licht mit Steinen ein.'),
  ('tod-wiedergeburt', 'Tod und Wiedergeburt', 'Die Frage, die alle teilen', '♾️', 60,
   'Ärzte stellen den Tod heute am Gehirn fest, nicht mehr allein am Herzen. Nach einer Wiederbelebung erzählt etwa jeder Zehnte von Licht, einem Tunnel oder großer Ruhe. Was dabei geschieht, wird erforscht.',
   'Hinduismus und Buddhismus lehren, dass nach dem Tod ein neues Leben folgt. Wie es aussieht, hängt davon ab, was man getan hat. Andere sprechen von einer Reise der Seele.',
   'In den Mysterien von Eleusis erlebten Griechen nachts etwas, das ihnen die Angst vor dem Tod nahm. Wer es verriet, musste selbst mit dem Tod rechnen. Das Geheimnis hielt fast zweitausend Jahre.',
   'In Ägypten wird das Herz gegen eine Feder gewogen. Osiris stirbt und lebt wieder auf, so wie das Korn im Frühjahr. Schon vor sehr langer Zeit gab man Toten Schmuck und Essen mit.'),
  ('zeit', 'Die Zeit', 'Alle haben sie, niemand kann sie anfassen', '⏳', 70,
   'Schnelle Uhren gehen langsamer, und oben auf dem Berg vergeht die Zeit ein wenig schneller als im Tal. Das hat Einstein vorhergesagt. Ohne diese Korrektur wäre dein Navi schon nach einem Tag um Kilometer daneben.',
   'Beim Meditieren verliert man oft das Gefühl für Stunden. Viele Lehrer sagen, es gebe nur diesen einen Augenblick. Gestern ist Erinnerung, morgen ist Vorstellung.',
   'Wer den Kalender macht, hat Macht. 1582 strich Papst Gregor zehn Tage. Manche behaupten sogar, ein Teil des Mittelalters sei erfunden. Baumringe und Finsternisse sprechen deutlich dagegen.',
   'Für viele Völker läuft die Zeit nicht geradeaus, sondern im Kreis, wie Tag und Jahr. Die Maya rechneten in Zyklen, die länger dauerten als jedes Reich.'),
  ('geld', 'Das Geld', 'Es wirkt, weil alle daran glauben', '💰', 80,
   'Das meiste Geld entsteht heute, wenn Banken Kredite vergeben. Scheine und Münzen sind nur ein kleiner Teil. Seit 1971 ist der Dollar nicht mehr an Gold gebunden.',
   'Geld ist auch ein Gefühl: Sicherheit, Angst, Scham oder Stolz. Es lohnt sich zu fragen, was zu Hause über Geld gesagt wurde und ob das heute noch stimmt.',
   'Auf Scheinen stehen Pyramiden, Brücken, die es nie gab, und winzige gelbe Kreise, an denen Kopierer sie erkennen. Über Geld wird viel gezeigt und wenig erklärt.',
   'Am Anfang standen Schulden, auf Tontafeln notiert. Bezahlt wurde mit Gerste, Silber, Muscheln oder Salz. Geprägte Münzen kamen erst im siebten Jahrhundert vor Christus in Lydien auf.'),
  ('blut', 'Das Blut', 'Saft des Lebens und Streit der Völker', '🩸', 90,
   'Fünf bis sechs Liter kreisen in einem Erwachsenen, das Herz schafft die ganze Menge ungefähr einmal in der Minute. 1901 beschrieb Karl Landsteiner die Blutgruppen. Erst seitdem ist das Übertragen sicher.',
   'In vielen Lehren trägt das Blut die Lebenskraft. Wer den eigenen Puls fühlt und dazu ruhig atmet, spürt schnell, wie beides zusammenhängt.',
   'Mit Blut schwor man Treue und unterschrieb in der Sage den Pakt mit dem Teufel. Auch schlimme Lügen hingen daran: Wegen erfundener Ritualmorde wurden im Mittelalter jüdische Gemeinden verfolgt und ermordet.',
   'Blut galt als Opfer an die Götter, bei den Azteken ebenso wie in alten Texten des Nahen Ostens. Die rote Farbe Ocker streute man schon in der Steinzeit in Gräber.'),
  ('feuer', 'Das Feuer', 'Wärme, Werkzeug und Gefahr', '🔥', 100,
   'Vor rund 400.000 Jahren nutzten Menschen in Europa regelmäßig Feuer, vielleicht schon viel früher. Gekochtes Essen gibt mehr Kraft. Eine Flamme ist heißes Gas, in dem winzige Rußteilchen glühen.',
   'Der Blick in eine Kerze ist eine alte Übung im Yoga. In vielen Bräuchen schreibt man auf, was man loslassen will, und verbrennt den Zettel.',
   'Feuer kann auch Wissen auslöschen. Bücher wurden in China, in Spanien und 1933 in Deutschland verbrannt. Wer Schriften fürchtet, hat meist einen Grund.',
   'Bei den Griechen stiehlt Prometheus das Feuer für die Menschen und wird hart bestraft. Bei anderen Völkern bringt es ein Vogel, ein Hase oder ein listiger Kojote.'),
  ('berg', 'Der Berg', 'Näher am Himmel', '⛰️', 110,
   'Der Himalaja wächst noch immer, jedes Jahr um einige Millimeter. Indien schiebt sich dabei unter Asien. Auf dem Gipfel des Everest liegen Steine, die einmal Meeresboden waren.',
   'Auf einen Berg zu steigen ist in vielen Religionen ein Gebet mit den Füßen. Oben wird es still, und die eigenen Sorgen wirken kleiner.',
   'Vom Untersberg erzählt man, in ihm schlafe ein Kaiser, und in seinen Höhlen vergehe die Zeit anders. Berge haben schon immer Sagen von verborgenen Hallen angezogen.',
   'Zeus wohnt auf dem Olymp, Shiva auf dem Kailash, und Mose bekommt die Gebote auf dem Sinai. Wo kein Berg war, baute man einen aus Ziegeln.'),
  ('baum', 'Der Baum', 'Wurzeln unten, Krone oben', '🌳', 120,
   'Über Pilzfäden im Boden sind Bäume verbunden und tauschen Stoffe aus. Wie viel sie einander wirklich helfen, darüber streiten Forscher. Die ältesten einzelnen Bäume sind fast 5.000 Jahre alt.',
   'Eine einfache Übung: Lehne dich an einen Stamm und stell dir vor, dass deine Füße Wurzeln haben. Zeit im Wald senkt bei vielen Menschen nachweislich die Anspannung.',
   'Der Baum der Erkenntnis ist der erste verbotene Ort der Bibel. In der Kabbala zeigt ein Baum mit zehn Stationen, wie das Göttliche in die Welt kommt.',
   'Bei den Germanen trägt die Esche Yggdrasil alle neun Welten. Unter einem Feigenbaum fand Buddha das Erwachen. Viele Dörfer hatten eine Linde, unter der man Recht sprach.'),
  ('zahl', 'Die Zahl', 'Werkzeug und Geheimnis', '🔢', 130,
   'Mit Zahlen berechnet man Brücken, Wetter und Wahlergebnisse. Man kann damit auch täuschen, wenn eine Kurve nicht bei null beginnt. Primzahlen schützen deine Nachrichten im Netz.',
   'In der Numerologie hat jede Zahl einen Charakter, vom Geburtstag bis zum Namen. Nimm es als Anstoß zum Nachdenken über dich, nicht als Urteil.',
   'Die 13 fehlt in manchem Hochhaus, die 666 gilt als Zahl des Tieres. Wer lange genug sucht, findet seine Lieblingszahl überall. Das liegt auch daran, wie unser Gehirn Muster liebt.',
   'Die ältesten Schriftzeichen der Welt waren Zahlen für Gerste und Schafe. Den Kreis mit 360 Grad und die Stunde mit 60 Minuten verdanken wir Mesopotamien.'),
  ('auge', 'Das Auge', 'Sehen und gesehen werden', '👁️', 140,
   'Dein Auge sieht nur in der Mitte scharf, den Rest ergänzt das Gehirn. In jedem Auge gibt es eine Stelle, an der du blind bist, ohne es zu merken. Kameras erkennen heute Gesichter auf der Straße.',
   'Das dritte Auge liegt in indischen Lehren zwischen den Brauen. Es steht für ein Sehen nach innen. Viele richten ihre Aufmerksamkeit beim Meditieren genau dorthin.',
   'Das Auge im Dreieck hing jahrhundertelang in Kirchen und meinte Gott. Heute denken viele zuerst an Überwachung oder an Geheimbünde.',
   'In Ägypten verlor Horus im Kampf ein Auge, und es wurde geheilt. Seitdem trug man es als Schutz. Rund ums Mittelmeer hängt bis heute ein blaues Auge gegen den bösen Blick.'),
  ('klang', 'Der Klang', 'Luft, die etwas mit uns macht', '🎵', 150,
   'Schall ist nichts als Druck, der sich durch Luft, Wasser oder Stein bewegt. In Luft schafft er rund 340 Meter in der Sekunde. Im leeren Weltraum ist es still.',
   'Mit Mantras, Trommeln und Schalen bringen Menschen sich in Ruhe oder in Trance. Dass 432 Hertz heilsamer wären als 440, ist nicht nachgewiesen. Schön klingen darf es trotzdem.',
   'Musik verkauft, treibt an und tröstet. In Läden läuft sie nicht zufällig. Auch Märsche und Parolen wirken, weil viele im selben Takt leichter zusammenhalten.',
   'Im Anfang war das Wort, sagt die Bibel. In Indien beginnt die Welt mit der Silbe Om. Flöten aus Knochen und Elfenbein, gefunden auf der Schwäbischen Alb, sind rund 40.000 Jahre alt.'),
  ('traum', 'Der Traum', 'Jede Nacht eine andere Welt', '💤', 160,
   'Wir träumen jede Nacht, am lebhaftesten im REM-Schlaf, wenn sich die Augen schnell bewegen. Der Körper ist dabei wie gelähmt. Das meiste vergessen wir in den ersten Minuten nach dem Aufwachen.',
   'Wer morgens sofort aufschreibt, was noch da ist, erinnert sich bald an mehr. Manche lernen sogar, im Traum zu merken, dass sie träumen.',
   'Freud sah im Traum den Weg zum Unbewussten. Firmen haben versucht, mit Klängen Werbung in den Schlaf zu bringen. Forscher verlangten danach klare Regeln.',
   'Im Gilgamesch-Epos kündigen Träume an, was kommt. Die Griechen schliefen im Tempel, um von einem Gott geheilt zu werden. Für viele Völker ist die Traumwelt genauso wirklich wie der Tag.')
ON CONFLICT (slug) DO NOTHING;
