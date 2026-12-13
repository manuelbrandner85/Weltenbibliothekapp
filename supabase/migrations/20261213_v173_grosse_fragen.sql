-- v173: the great questions of Ursprung (same texts as the app).
-- The six seed topics of v97 get corrected texts, the others are added.
-- Repeatable; rows an admin wrote or already changed stay as they are.

-- The table of v97, which was never part of the automatic run.
CREATE TABLE IF NOT EXISTS ursprung_topics (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title             TEXT NOT NULL,
  icon_name         TEXT,
  summary           TEXT NOT NULL,
  detail_markdown   TEXT NOT NULL,
  source_label      TEXT,
  source_url        TEXT,
  sort_order        INTEGER NOT NULL DEFAULT 0,
  is_active         BOOLEAN NOT NULL DEFAULT true,
  created_at        TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_ursprung_topics_sort
  ON ursprung_topics(sort_order, created_at);

ALTER TABLE ursprung_topics ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "ursprung_topics_select_active" ON ursprung_topics;
CREATE POLICY "ursprung_topics_select_active" ON ursprung_topics
  FOR SELECT
  USING (is_active = true);

DROP POLICY IF EXISTS "ursprung_topics_admin_all" ON ursprung_topics;
CREATE POLICY "ursprung_topics_admin_all" ON ursprung_topics
  FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM profiles p
      WHERE p.id = auth.uid()
      AND p.role IN ('admin','root_admin')
    )
  );

ALTER TABLE ursprung_topics ADD COLUMN IF NOT EXISTS slug text;
CREATE UNIQUE INDEX IF NOT EXISTS ursprung_topics_slug_idx
  ON ursprung_topics(slug) WHERE slug IS NOT NULL;

UPDATE ursprung_topics SET
  slug = 'bewusstsein', title = 'Was ist Bewusstsein?', summary = 'Warum fühlt sich dein Leben nach etwas an?',
  detail_markdown = '## Das Rot, das nur du siehst

Schau auf etwas Rotes. Dein Auge schickt ein Signal, dein Gehirn verarbeitet es. Das kann man messen. Aber warum fühlt sich Rot nach etwas an? Eine Kamera erkennt auch Rot, und wir glauben nicht, dass sie dabei etwas erlebt.

Der Philosoph David Chalmers nannte das in den 1990er Jahren das schwierige Problem. Leicht ist für ihn alles, was sich als Vorgang erklären lässt, etwa Schlaf oder Aufmerksamkeit. Schwierig ist die Frage, warum dabei überhaupt jemand zu Hause ist.

## Was, wenn der Geist zuerst da war?

Viele Überlieferungen drehen die Reihenfolge um. Für sie macht nicht das Gehirn das Bewusstsein. Das Bewusstsein war zuerst da, und die Welt erscheint in ihm.

In der indischen Lehre des Advaita sind das innerste Selbst, Atman, und das Ganze, Brahman, ein und dasselbe. Auch heute vertreten manche Philosophen eine verwandte Idee. Sie heißt Panpsychismus und sagt: Ein wenig Erleben steckt in allem, sogar im Stein. Aus vielen kleinen Funken wird dann ein großer.

## Zwei Theorien im Wettkampf

Im Jahr 2025 erschien ein ungewöhnlicher Versuch. Die Anhänger zweier Theorien schrieben vorher auf, was ihre Theorie voraussagt. Dann sahen 256 Menschen Bilder, und neutrale Teams maßen dabei ihr Gehirn.

Die eine Theorie sagt, Bewusstsein entsteht, wenn eine Nachricht im ganzen Gehirn verbreitet wird. Die andere sagt, es steckt in der Art, wie der hintere Teil des Gehirns mit sich selbst verbunden ist. Am Ende passten die Messungen zu keiner von beiden ganz. Beide müssen nachbessern.

## Quanten im Kopf?

Der Physiker Roger Penrose und der Narkosearzt Stuart Hameroff haben eine eigene Idee. In Nervenzellen liegen winzige Röhren aus Eiweiß. Dort sollen Quantenvorgänge ablaufen, und jeder davon wäre ein kleiner Moment des Erlebens.

Der Physiker Max Tegmark rechnete im Jahr 2000 dagegen. Im warmen, feuchten Gehirn zerfallen solche Zustände seiner Rechnung nach viel zu schnell. Hameroff widersprach, seine Gruppe kam auf längere Zeiten. Penrose bekam 2020 den Nobelpreis, allerdings für seine Arbeit über Schwarze Löcher, nicht für diese Theorie.

## Wer schaut gerade?

Niemand kennt die Antwort. Das Nächste, was wir haben, verstehen wir am wenigsten.

Probier etwas aus. Setz dich eine Minute still hin. Bemerke ein Geräusch, dann einen Gedanken, dann das Gefühl deiner Füße auf dem Boden. Alles drei kommt und geht. Frag dich dann: Wer hat es bemerkt, und ist dieser Jemand auch gekommen und gegangen?

Manche finden dabei nichts, andere Stille. Schreib dir auf, was du gefunden hast.',
  source_label = 'Wikipedia: Schwieriges Problem des Bewusstseins', source_url = 'https://de.wikipedia.org/wiki/Schwieriges_Problem_des_Bewusstseins', sort_order = 1
WHERE id = (SELECT id FROM ursprung_topics
            WHERE title = 'Bewusstsein und Wirklichkeit' AND slug IS NULL
            ORDER BY created_at LIMIT 1)
  AND NOT EXISTS (SELECT 1 FROM ursprung_topics WHERE slug = 'bewusstsein');

INSERT INTO ursprung_topics
  (slug, title, icon_name, summary, detail_markdown, source_label, source_url, sort_order, is_active)
SELECT 'bewusstsein', 'Was ist Bewusstsein?', 'explore', 'Warum fühlt sich dein Leben nach etwas an?',
  '## Das Rot, das nur du siehst

Schau auf etwas Rotes. Dein Auge schickt ein Signal, dein Gehirn verarbeitet es. Das kann man messen. Aber warum fühlt sich Rot nach etwas an? Eine Kamera erkennt auch Rot, und wir glauben nicht, dass sie dabei etwas erlebt.

Der Philosoph David Chalmers nannte das in den 1990er Jahren das schwierige Problem. Leicht ist für ihn alles, was sich als Vorgang erklären lässt, etwa Schlaf oder Aufmerksamkeit. Schwierig ist die Frage, warum dabei überhaupt jemand zu Hause ist.

## Was, wenn der Geist zuerst da war?

Viele Überlieferungen drehen die Reihenfolge um. Für sie macht nicht das Gehirn das Bewusstsein. Das Bewusstsein war zuerst da, und die Welt erscheint in ihm.

In der indischen Lehre des Advaita sind das innerste Selbst, Atman, und das Ganze, Brahman, ein und dasselbe. Auch heute vertreten manche Philosophen eine verwandte Idee. Sie heißt Panpsychismus und sagt: Ein wenig Erleben steckt in allem, sogar im Stein. Aus vielen kleinen Funken wird dann ein großer.

## Zwei Theorien im Wettkampf

Im Jahr 2025 erschien ein ungewöhnlicher Versuch. Die Anhänger zweier Theorien schrieben vorher auf, was ihre Theorie voraussagt. Dann sahen 256 Menschen Bilder, und neutrale Teams maßen dabei ihr Gehirn.

Die eine Theorie sagt, Bewusstsein entsteht, wenn eine Nachricht im ganzen Gehirn verbreitet wird. Die andere sagt, es steckt in der Art, wie der hintere Teil des Gehirns mit sich selbst verbunden ist. Am Ende passten die Messungen zu keiner von beiden ganz. Beide müssen nachbessern.

## Quanten im Kopf?

Der Physiker Roger Penrose und der Narkosearzt Stuart Hameroff haben eine eigene Idee. In Nervenzellen liegen winzige Röhren aus Eiweiß. Dort sollen Quantenvorgänge ablaufen, und jeder davon wäre ein kleiner Moment des Erlebens.

Der Physiker Max Tegmark rechnete im Jahr 2000 dagegen. Im warmen, feuchten Gehirn zerfallen solche Zustände seiner Rechnung nach viel zu schnell. Hameroff widersprach, seine Gruppe kam auf längere Zeiten. Penrose bekam 2020 den Nobelpreis, allerdings für seine Arbeit über Schwarze Löcher, nicht für diese Theorie.

## Wer schaut gerade?

Niemand kennt die Antwort. Das Nächste, was wir haben, verstehen wir am wenigsten.

Probier etwas aus. Setz dich eine Minute still hin. Bemerke ein Geräusch, dann einen Gedanken, dann das Gefühl deiner Füße auf dem Boden. Alles drei kommt und geht. Frag dich dann: Wer hat es bemerkt, und ist dieser Jemand auch gekommen und gegangen?

Manche finden dabei nichts, andere Stille. Schreib dir auf, was du gefunden hast.',
  'Wikipedia: Schwieriges Problem des Bewusstseins', 'https://de.wikipedia.org/wiki/Schwieriges_Problem_des_Bewusstseins', 1, true
WHERE NOT EXISTS (SELECT 1 FROM ursprung_topics WHERE slug = 'bewusstsein');

UPDATE ursprung_topics SET
  slug = 'beobachter', title = 'Ist die Welt da, wenn niemand hinsieht?', summary = 'Was ein Beobachter in der Physik wirklich ist',
  detail_markdown = '## Der Mond, wenn keiner schaut

Albert Einstein fragte auf einem Spaziergang einmal, ob sein Begleiter wirklich glaube, der Mond sei nur da, wenn jemand hinschaut. So erzählte es der Physiker Abraham Pais.

Der Grund war die neue Quantenphysik. Sie sagt für ein Elektron nur Wahrscheinlichkeiten voraus. Erst wenn man misst, steht ein Ort fest. War es vorher nirgends? Oder wussten wir es nur nicht?

## Erschafft dein Blick die Wirklichkeit?

Du hast den Satz bestimmt schon gehört: Das Bewusstsein erschafft die Welt, das habe die Quantenphysik gezeigt. Er hat einen echten Ursprung. Der Physiker Eugene Wigner schrieb in den 1960er Jahren, erst der Geist eines Beobachters lege ein Ergebnis fest.

Später gab Wigner diese Idee selbst wieder auf. In Büchern und Filmen lebt sie weiter, oft ohne diesen zweiten Teil der Geschichte.

## Ein Gerät genügt

Im Labor braucht es für eine Beobachtung keinen Menschen. Ein Detektor reicht, sogar ein einzelnes Lichtteilchen, das vorbeikommt und etwas mitnimmt. Forscher in Wien schickten große Moleküle durch feine Gitter. Waren die Moleküle heiß und strahlten Wärme ab, verschwand das Wellenmuster. Das Licht hatte ihren Ort verraten, obwohl niemand es ansah.

Beobachten heißt in der Physik also: Eine Spur bleibt in der Umgebung zurück. Deshalb verhalten sich Tische und Katzen nicht wie Elektronen. Ihre Umgebung schaut immer zu.

## Ein Ergebnis, viele Deutungen

Wie sicher die Rechnungen sind, daran zweifelt kaum jemand. Was sie bedeuten, ist offen. Niels Bohr fand, man solle nur über das reden, was man messen kann. David Bohm baute 1952 eine Theorie, in der die Teilchen immer einen Ort haben und von einer Welle geführt werden. Hugh Everett schlug 1957 vor, dass jedes mögliche Ergebnis eintritt, nur in verschiedenen Zweigen der Welt.

Alle drei sagen dieselben Messwerte voraus. Deshalb hat bisher kein Versuch entschieden, wer recht hat.

## Was dein Blick wirklich verändert

Mit den Augen allein verschiebst du kein Elektron. Trotzdem verändert Aufmerksamkeit viel. Worauf du achtest, das merkst du dir. Wem du zuhörst, der erzählt anders. Wer aufschreibt, wie er schläft oder übt, ändert oft schon dadurch sein Verhalten.

Mach heute einen kleinen Versuch. Such auf einem bekannten Weg zehn Dinge, die du nie bemerkt hast. Sie waren immer da. Für dich entstehen sie erst jetzt.',
  source_label = 'Stanford-Lexikon der Philosophie: Messung in der Quantenphysik, englisch', source_url = 'https://plato.stanford.edu/entries/qt-measurement/', sort_order = 2
WHERE id = (SELECT id FROM ursprung_topics
            WHERE title = 'Quantenmechanik und Realitaet' AND slug IS NULL
            ORDER BY created_at LIMIT 1)
  AND NOT EXISTS (SELECT 1 FROM ursprung_topics WHERE slug = 'beobachter');

INSERT INTO ursprung_topics
  (slug, title, icon_name, summary, detail_markdown, source_label, source_url, sort_order, is_active)
SELECT 'beobachter', 'Ist die Welt da, wenn niemand hinsieht?', 'explore', 'Was ein Beobachter in der Physik wirklich ist',
  '## Der Mond, wenn keiner schaut

Albert Einstein fragte auf einem Spaziergang einmal, ob sein Begleiter wirklich glaube, der Mond sei nur da, wenn jemand hinschaut. So erzählte es der Physiker Abraham Pais.

Der Grund war die neue Quantenphysik. Sie sagt für ein Elektron nur Wahrscheinlichkeiten voraus. Erst wenn man misst, steht ein Ort fest. War es vorher nirgends? Oder wussten wir es nur nicht?

## Erschafft dein Blick die Wirklichkeit?

Du hast den Satz bestimmt schon gehört: Das Bewusstsein erschafft die Welt, das habe die Quantenphysik gezeigt. Er hat einen echten Ursprung. Der Physiker Eugene Wigner schrieb in den 1960er Jahren, erst der Geist eines Beobachters lege ein Ergebnis fest.

Später gab Wigner diese Idee selbst wieder auf. In Büchern und Filmen lebt sie weiter, oft ohne diesen zweiten Teil der Geschichte.

## Ein Gerät genügt

Im Labor braucht es für eine Beobachtung keinen Menschen. Ein Detektor reicht, sogar ein einzelnes Lichtteilchen, das vorbeikommt und etwas mitnimmt. Forscher in Wien schickten große Moleküle durch feine Gitter. Waren die Moleküle heiß und strahlten Wärme ab, verschwand das Wellenmuster. Das Licht hatte ihren Ort verraten, obwohl niemand es ansah.

Beobachten heißt in der Physik also: Eine Spur bleibt in der Umgebung zurück. Deshalb verhalten sich Tische und Katzen nicht wie Elektronen. Ihre Umgebung schaut immer zu.

## Ein Ergebnis, viele Deutungen

Wie sicher die Rechnungen sind, daran zweifelt kaum jemand. Was sie bedeuten, ist offen. Niels Bohr fand, man solle nur über das reden, was man messen kann. David Bohm baute 1952 eine Theorie, in der die Teilchen immer einen Ort haben und von einer Welle geführt werden. Hugh Everett schlug 1957 vor, dass jedes mögliche Ergebnis eintritt, nur in verschiedenen Zweigen der Welt.

Alle drei sagen dieselben Messwerte voraus. Deshalb hat bisher kein Versuch entschieden, wer recht hat.

## Was dein Blick wirklich verändert

Mit den Augen allein verschiebst du kein Elektron. Trotzdem verändert Aufmerksamkeit viel. Worauf du achtest, das merkst du dir. Wem du zuhörst, der erzählt anders. Wer aufschreibt, wie er schläft oder übt, ändert oft schon dadurch sein Verhalten.

Mach heute einen kleinen Versuch. Such auf einem bekannten Weg zehn Dinge, die du nie bemerkt hast. Sie waren immer da. Für dich entstehen sie erst jetzt.',
  'Stanford-Lexikon der Philosophie: Messung in der Quantenphysik, englisch', 'https://plato.stanford.edu/entries/qt-measurement/', 2, true
WHERE NOT EXISTS (SELECT 1 FROM ursprung_topics WHERE slug = 'beobachter');

UPDATE ursprung_topics SET
  slug = 'geometrie', title = 'Folgt die Natur einem Bauplan?', summary = 'Der Goldene Schnitt, Spiralen und die Körper des Platon',
  detail_markdown = '## Die göttliche Proportion

1509 erschien in Venedig ein Buch mit dem Titel „Von der göttlichen Proportion“. Der Mönch Luca Pacioli schrieb es, Leonardo da Vinci zeichnete dafür die Körper. Es geht um eine einzige Teilung: Eine Strecke wird so geteilt, dass der kurze Teil sich zum langen verhält wie der lange zur ganzen Strecke. Die Zahl dazu ist rund 1,618.

Pacioli fand sie göttlich, weil sie sich nie ganz ausschreiben lässt. Seither suchen Menschen sie überall.

## Formen, aus denen die Welt besteht

Platon schrieb vor rund 2.400 Jahren, die Elemente hätten Formen. Feuer sei eine spitze Pyramide, Erde ein Würfel, Luft ein Achtflächner und Wasser ein Zwanzigflächner. Der fünfte Körper stehe für das Ganze.

Aus diesem Gedanken wuchs, was heute Heilige Geometrie heißt. Viele sehen in der Blume des Lebens, in Kirchenfenstern und Mandalas dieselbe Ordnung wie in einer Blüte. Wer so ein Muster zeichnet, kommt oft zur Ruhe, und das allein ist schon etwas wert.

## Was die Sonnenblume zählt

Zähl die Spiralen im Korb einer Sonnenblume. Oft sind es 34 in die eine und 55 in die andere Richtung, oder 21 und 34. Das sind Zahlen aus einer Reihe, in der jede Zahl die Summe der beiden vorigen ist. Teilst du zwei Nachbarn, kommst du nahe an 1,618.

Der Grund ist einfacher, als man denkt. Jeder neue Kern rückt um rund 137,5 Grad weiter. So liegt er fast nie hinter einem anderen, und alle haben Platz. 1992 ließen zwei französische Forscher Tropfen einer magnetischen Flüssigkeit in eine Schale fallen. Die Tropfen stießen sich ab und bildeten von selbst dieselben Spiralen.

## Wo die Zahl nur hineingelesen wird

Nicht jede schöne Spirale ist golden. Das Gehäuse des Nautilus gilt als Paradebeispiel. Misst man nach, wächst es zwar gleichmäßig, aber meist mit einem anderen Wert. Bei Spiralgalaxien ändert sich der Winkel sogar von innen nach außen.

Auch an alten Bauwerken findet man den Goldenen Schnitt oft nur, wenn man sich die passenden Kanten aussucht. Unser Gehirn ist sehr gut darin, Muster zu finden. Manchmal findet es auch welche, die keiner hineingelegt hat.

## Ordnung ohne Baumeister?

Die Natur folgt Regeln, und manche davon lassen sich in einer einzigen Zahl schreiben. Offen bleibt, warum die Welt sich überhaupt in Zahlen schreiben lässt.

Für die einen steht dahinter ein Geist, der plant. Für die anderen genügt, dass sparsame Lösungen sich durchsetzen. Nimm einen Kiefernzapfen und zähl seine Spiralen in beide Richtungen. Welche zwei Zahlen hast du gefunden?',
  source_label = 'Das Buch von 1509 bei archive.org', source_url = 'https://archive.org/details/divinaproportion00paci', sort_order = 3
WHERE id = (SELECT id FROM ursprung_topics
            WHERE title = 'Heilige Geometrie' AND slug IS NULL
            ORDER BY created_at LIMIT 1)
  AND NOT EXISTS (SELECT 1 FROM ursprung_topics WHERE slug = 'geometrie');

INSERT INTO ursprung_topics
  (slug, title, icon_name, summary, detail_markdown, source_label, source_url, sort_order, is_active)
SELECT 'geometrie', 'Folgt die Natur einem Bauplan?', 'explore', 'Der Goldene Schnitt, Spiralen und die Körper des Platon',
  '## Die göttliche Proportion

1509 erschien in Venedig ein Buch mit dem Titel „Von der göttlichen Proportion“. Der Mönch Luca Pacioli schrieb es, Leonardo da Vinci zeichnete dafür die Körper. Es geht um eine einzige Teilung: Eine Strecke wird so geteilt, dass der kurze Teil sich zum langen verhält wie der lange zur ganzen Strecke. Die Zahl dazu ist rund 1,618.

Pacioli fand sie göttlich, weil sie sich nie ganz ausschreiben lässt. Seither suchen Menschen sie überall.

## Formen, aus denen die Welt besteht

Platon schrieb vor rund 2.400 Jahren, die Elemente hätten Formen. Feuer sei eine spitze Pyramide, Erde ein Würfel, Luft ein Achtflächner und Wasser ein Zwanzigflächner. Der fünfte Körper stehe für das Ganze.

Aus diesem Gedanken wuchs, was heute Heilige Geometrie heißt. Viele sehen in der Blume des Lebens, in Kirchenfenstern und Mandalas dieselbe Ordnung wie in einer Blüte. Wer so ein Muster zeichnet, kommt oft zur Ruhe, und das allein ist schon etwas wert.

## Was die Sonnenblume zählt

Zähl die Spiralen im Korb einer Sonnenblume. Oft sind es 34 in die eine und 55 in die andere Richtung, oder 21 und 34. Das sind Zahlen aus einer Reihe, in der jede Zahl die Summe der beiden vorigen ist. Teilst du zwei Nachbarn, kommst du nahe an 1,618.

Der Grund ist einfacher, als man denkt. Jeder neue Kern rückt um rund 137,5 Grad weiter. So liegt er fast nie hinter einem anderen, und alle haben Platz. 1992 ließen zwei französische Forscher Tropfen einer magnetischen Flüssigkeit in eine Schale fallen. Die Tropfen stießen sich ab und bildeten von selbst dieselben Spiralen.

## Wo die Zahl nur hineingelesen wird

Nicht jede schöne Spirale ist golden. Das Gehäuse des Nautilus gilt als Paradebeispiel. Misst man nach, wächst es zwar gleichmäßig, aber meist mit einem anderen Wert. Bei Spiralgalaxien ändert sich der Winkel sogar von innen nach außen.

Auch an alten Bauwerken findet man den Goldenen Schnitt oft nur, wenn man sich die passenden Kanten aussucht. Unser Gehirn ist sehr gut darin, Muster zu finden. Manchmal findet es auch welche, die keiner hineingelegt hat.

## Ordnung ohne Baumeister?

Die Natur folgt Regeln, und manche davon lassen sich in einer einzigen Zahl schreiben. Offen bleibt, warum die Welt sich überhaupt in Zahlen schreiben lässt.

Für die einen steht dahinter ein Geist, der plant. Für die anderen genügt, dass sparsame Lösungen sich durchsetzen. Nimm einen Kiefernzapfen und zähl seine Spiralen in beide Richtungen. Welche zwei Zahlen hast du gefunden?',
  'Das Buch von 1509 bei archive.org', 'https://archive.org/details/divinaproportion00paci', 3, true
WHERE NOT EXISTS (SELECT 1 FROM ursprung_topics WHERE slug = 'geometrie');

UPDATE ursprung_topics SET
  slug = 'tempel', title = 'Wer baute den ersten Tempel?', summary = 'Göbekli Tepe und die Frage, was zuerst kam',
  detail_markdown = '## Ein Hügel voller Pfeiler

Im Südosten der Türkei liegt ein runder Hügel. 1994 sah der Archäologe Klaus Schmidt dort behauene Steine aus dem Boden ragen. Darunter lagen Kreise aus Pfeilern, die höchsten über fünf Meter hoch, mit Füchsen, Schlangen und Geiern im Relief.

Die Anlage wurde ab etwa 9.500 v. Chr. gebaut. Das ist rund 6.000 Jahre vor den ältesten Teilen von Stonehenge. Es gab dort noch keine Töpfe, keine Räder und keine Schrift.

## Zuerst der Tempel, dann die Stadt

So fasste Klaus Schmidt seine Idee zusammen. Lange hieß es: Erst kamen Ackerbau und Dörfer, dann hatten die Menschen Zeit für Religion. In Göbekli Tepe schien es umgekehrt. Jäger und Sammler trafen sich zum Feiern und Bauen, und um alle satt zu bekommen, begannen sie Getreide anzubauen.

Andere gingen weiter. Sie lasen im Pfeiler 43 das Bild eines Kometen, der die Erde traf, oder vermuteten hier den Garten Eden. Die Ausgräber haben beides nie bestätigt.

## Häuser, Zisternen, Reibsteine

Spätere Grabungen zeigten mehr als Kreise. Neben den großen Anlagen standen von Anfang an kleine Häuser. Menschen fingen Regenwasser in Becken auf und mahlten große Mengen wildes Getreide. Darüber erschien 2019 eine Arbeit. Es war also wohl kein einsamer Wallfahrtsort. Hier wurde auch gewohnt, zumindest einen Teil des Jahres.

In der Nähe liegt Karahan Tepe, ein zweiter Hügel mit Pfeilern und Figuren. Viele weitere Fundorte der Gegend sind noch kaum angerührt.

## Wurde der Ort absichtlich begraben?

Lange hieß es, die Erbauer hätten die Kreise am Ende feierlich zugeschüttet. Heute gehen die Ausgräber eher davon aus, dass der Hang rutschte, vielleicht nach einem Erdbeben, und die Anlagen mit Schutt füllte.

Auch das Wort Tempel ist umstritten. Wir wissen nicht, ob die Menschen dort zwischen heilig und alltäglich unterschieden haben. Vielleicht waren die Kreise Versammlungshäuser, in denen man auch betete, stritt und feierte.

## Was trägt, wenn viele zusammen bauen?

Die Pfeiler wiegen viele Tonnen. Kein einzelner Mensch und keine einzelne Familie hätte sie bewegt. Es brauchte eine Geschichte, die viele teilten, und wohl auch ein gutes Essen.

Wir wissen nicht, wie diese Geschichte hieß. Aber sie war stark genug, dass Menschen dafür Steine brachen, lange bevor es einen König gab, der es befahl. Wofür würdest du mit hundert anderen einen Stein tragen?',
  source_label = 'Wikipedia: Göbekli Tepe', source_url = 'https://de.wikipedia.org/wiki/G%C3%B6bekli_Tepe', sort_order = 4
WHERE id = (SELECT id FROM ursprung_topics
            WHERE title = 'Aelteste Hochkulturen' AND slug IS NULL
            ORDER BY created_at LIMIT 1)
  AND NOT EXISTS (SELECT 1 FROM ursprung_topics WHERE slug = 'tempel');

INSERT INTO ursprung_topics
  (slug, title, icon_name, summary, detail_markdown, source_label, source_url, sort_order, is_active)
SELECT 'tempel', 'Wer baute den ersten Tempel?', 'explore', 'Göbekli Tepe und die Frage, was zuerst kam',
  '## Ein Hügel voller Pfeiler

Im Südosten der Türkei liegt ein runder Hügel. 1994 sah der Archäologe Klaus Schmidt dort behauene Steine aus dem Boden ragen. Darunter lagen Kreise aus Pfeilern, die höchsten über fünf Meter hoch, mit Füchsen, Schlangen und Geiern im Relief.

Die Anlage wurde ab etwa 9.500 v. Chr. gebaut. Das ist rund 6.000 Jahre vor den ältesten Teilen von Stonehenge. Es gab dort noch keine Töpfe, keine Räder und keine Schrift.

## Zuerst der Tempel, dann die Stadt

So fasste Klaus Schmidt seine Idee zusammen. Lange hieß es: Erst kamen Ackerbau und Dörfer, dann hatten die Menschen Zeit für Religion. In Göbekli Tepe schien es umgekehrt. Jäger und Sammler trafen sich zum Feiern und Bauen, und um alle satt zu bekommen, begannen sie Getreide anzubauen.

Andere gingen weiter. Sie lasen im Pfeiler 43 das Bild eines Kometen, der die Erde traf, oder vermuteten hier den Garten Eden. Die Ausgräber haben beides nie bestätigt.

## Häuser, Zisternen, Reibsteine

Spätere Grabungen zeigten mehr als Kreise. Neben den großen Anlagen standen von Anfang an kleine Häuser. Menschen fingen Regenwasser in Becken auf und mahlten große Mengen wildes Getreide. Darüber erschien 2019 eine Arbeit. Es war also wohl kein einsamer Wallfahrtsort. Hier wurde auch gewohnt, zumindest einen Teil des Jahres.

In der Nähe liegt Karahan Tepe, ein zweiter Hügel mit Pfeilern und Figuren. Viele weitere Fundorte der Gegend sind noch kaum angerührt.

## Wurde der Ort absichtlich begraben?

Lange hieß es, die Erbauer hätten die Kreise am Ende feierlich zugeschüttet. Heute gehen die Ausgräber eher davon aus, dass der Hang rutschte, vielleicht nach einem Erdbeben, und die Anlagen mit Schutt füllte.

Auch das Wort Tempel ist umstritten. Wir wissen nicht, ob die Menschen dort zwischen heilig und alltäglich unterschieden haben. Vielleicht waren die Kreise Versammlungshäuser, in denen man auch betete, stritt und feierte.

## Was trägt, wenn viele zusammen bauen?

Die Pfeiler wiegen viele Tonnen. Kein einzelner Mensch und keine einzelne Familie hätte sie bewegt. Es brauchte eine Geschichte, die viele teilten, und wohl auch ein gutes Essen.

Wir wissen nicht, wie diese Geschichte hieß. Aber sie war stark genug, dass Menschen dafür Steine brachen, lange bevor es einen König gab, der es befahl. Wofür würdest du mit hundert anderen einen Stein tragen?',
  'Wikipedia: Göbekli Tepe', 'https://de.wikipedia.org/wiki/G%C3%B6bekli_Tepe', 4, true
WHERE NOT EXISTS (SELECT 1 FROM ursprung_topics WHERE slug = 'tempel');

UPDATE ursprung_topics SET
  slug = 'schamanen', title = 'Kann der Geist auf Reisen gehen?', summary = 'Trommeln, Trance und die Welt der Schamanen',
  detail_markdown = '## Ein Wort aus Sibirien

Das Wort Schamane stammt von den Tungusen im Osten Sibiriens. Bei ihnen heißt so ein Mensch, der im Auftrag der Gemeinschaft mit Geistern spricht. Reisende brachten das Wort nach Europa.

Eine Schamanin oder ein Schamane heilt, sucht verlorene Seelen und begleitet Tote. Man wählt das Amt selten selbst. Es wird vererbt, oder Geister der Ahnen berufen jemanden, oft durch eine schwere Krankheit.

## Auf dem Schlag der Trommel

Vom Amazonas bis zur sibirischen Tundra kennen Menschen Wege, den Geist zu verändern. In manchen Erzählungen aus Sibirien ist die Trommel ein Reittier. Auf ihr reist der Schamane in die obere oder die untere Welt. Der Forscher Mircea Eliade machte daraus 1951 ein großes Bild: Überall auf der Erde gebe es dieselbe alte Technik der Ekstase.

Der Amerikaner Michael Harner baute darauf Kurse auf. Teilnehmer legen sich hin, hören schnelle Trommelschläge und stellen sich einen Eingang in die Erde vor. Viele berichten danach von Tieren, die sie begleiten.

## Was im Gehirn geschieht

Forscher legten erfahrene Teilnehmer in den Scanner und spielten ihnen Trommeln vor. Bei gleichmäßigem schnellem Schlag kamen sie in Trance, bei unregelmäßigem nicht. In der Trance arbeiteten Gebiete enger zusammen, die mit inneren Bildern zu tun haben. Die Hörbahn war dagegen stärker abgekoppelt. Der Klang trat in den Hintergrund, die innere Welt nach vorn.

Das erklärt, warum sich eine solche Reise echt anfühlt. Ob es die Orte der Reise auch außerhalb des Kopfes gibt, kann ein Scanner nicht zeigen.

## Ein Name für sehr verschiedene Menschen

Viele Völkerkundler halten das große gemeinsame Bild für eine Erfindung aus Büchern. Heilkundige der Lakota, der Mongolen und am Amazonas tun Verschiedenes und nennen sich auch verschieden. Manche von ihnen ärgern sich, wenn ihr Wissen als Wochenendkurs verkauft wird.

Vorsicht gilt bei Pflanzen wie Ayahuasca. Sie können gefährlich sein, vor allem zusammen mit Medikamenten oder bei einer Neigung zu Psychosen. Der Wirkstoff DMT ist in Deutschland verboten. Für eine Trance reicht auch der Rhythmus.

## Hören, gehen, zurückkommen

In vielen Berichten gibt es drei Teile: Man geht los, man begegnet jemandem, man bringt etwas für die anderen mit. Der dritte Teil wird oft vergessen. Die Reise galt dem Kranken oder dem Dorf, nicht dem eigenen Erlebnis.

Wenn du magst, hör zehn Minuten einer gleichmäßigen Trommel oder dem Regen zu. Schreib danach ein Bild auf, das kam. Wem könnte es nützen?',
  source_label = 'Wikipedia: Schamanismus', source_url = 'https://de.wikipedia.org/wiki/Schamanismus', sort_order = 5
WHERE id = (SELECT id FROM ursprung_topics
            WHERE title = 'Schamanismus und veraenderte Bewusstseinszustaende' AND slug IS NULL
            ORDER BY created_at LIMIT 1)
  AND NOT EXISTS (SELECT 1 FROM ursprung_topics WHERE slug = 'schamanen');

INSERT INTO ursprung_topics
  (slug, title, icon_name, summary, detail_markdown, source_label, source_url, sort_order, is_active)
SELECT 'schamanen', 'Kann der Geist auf Reisen gehen?', 'explore', 'Trommeln, Trance und die Welt der Schamanen',
  '## Ein Wort aus Sibirien

Das Wort Schamane stammt von den Tungusen im Osten Sibiriens. Bei ihnen heißt so ein Mensch, der im Auftrag der Gemeinschaft mit Geistern spricht. Reisende brachten das Wort nach Europa.

Eine Schamanin oder ein Schamane heilt, sucht verlorene Seelen und begleitet Tote. Man wählt das Amt selten selbst. Es wird vererbt, oder Geister der Ahnen berufen jemanden, oft durch eine schwere Krankheit.

## Auf dem Schlag der Trommel

Vom Amazonas bis zur sibirischen Tundra kennen Menschen Wege, den Geist zu verändern. In manchen Erzählungen aus Sibirien ist die Trommel ein Reittier. Auf ihr reist der Schamane in die obere oder die untere Welt. Der Forscher Mircea Eliade machte daraus 1951 ein großes Bild: Überall auf der Erde gebe es dieselbe alte Technik der Ekstase.

Der Amerikaner Michael Harner baute darauf Kurse auf. Teilnehmer legen sich hin, hören schnelle Trommelschläge und stellen sich einen Eingang in die Erde vor. Viele berichten danach von Tieren, die sie begleiten.

## Was im Gehirn geschieht

Forscher legten erfahrene Teilnehmer in den Scanner und spielten ihnen Trommeln vor. Bei gleichmäßigem schnellem Schlag kamen sie in Trance, bei unregelmäßigem nicht. In der Trance arbeiteten Gebiete enger zusammen, die mit inneren Bildern zu tun haben. Die Hörbahn war dagegen stärker abgekoppelt. Der Klang trat in den Hintergrund, die innere Welt nach vorn.

Das erklärt, warum sich eine solche Reise echt anfühlt. Ob es die Orte der Reise auch außerhalb des Kopfes gibt, kann ein Scanner nicht zeigen.

## Ein Name für sehr verschiedene Menschen

Viele Völkerkundler halten das große gemeinsame Bild für eine Erfindung aus Büchern. Heilkundige der Lakota, der Mongolen und am Amazonas tun Verschiedenes und nennen sich auch verschieden. Manche von ihnen ärgern sich, wenn ihr Wissen als Wochenendkurs verkauft wird.

Vorsicht gilt bei Pflanzen wie Ayahuasca. Sie können gefährlich sein, vor allem zusammen mit Medikamenten oder bei einer Neigung zu Psychosen. Der Wirkstoff DMT ist in Deutschland verboten. Für eine Trance reicht auch der Rhythmus.

## Hören, gehen, zurückkommen

In vielen Berichten gibt es drei Teile: Man geht los, man begegnet jemandem, man bringt etwas für die anderen mit. Der dritte Teil wird oft vergessen. Die Reise galt dem Kranken oder dem Dorf, nicht dem eigenen Erlebnis.

Wenn du magst, hör zehn Minuten einer gleichmäßigen Trommel oder dem Regen zu. Schreib danach ein Bild auf, das kam. Wem könnte es nützen?',
  'Wikipedia: Schamanismus', 'https://de.wikipedia.org/wiki/Schamanismus', 5, true
WHERE NOT EXISTS (SELECT 1 FROM ursprung_topics WHERE slug = 'schamanen');

UPDATE ursprung_topics SET
  slug = 'mysterien', title = 'Was geschah in Eleusis?', summary = 'Das bestgehütete Geheimnis der Antike',
  detail_markdown = '## Eine Nacht, über die niemand sprach

Jeden Herbst zogen viele Menschen von Athen nach Eleusis, gut zwanzig Kilometer weit. Sie hatten gefastet. Am Ziel tranken sie einen Trank aus Gerste und Minze, den Kykeon. Dann gingen sie in eine große Halle, und was dort geschah, durfte keiner erzählen. Darauf stand der Tod.

Mitmachen konnten Männer und Frauen, Freie und Sklaven, wenn sie Griechisch verstanden und niemanden getötet hatten. Das Fest gab es weit über tausend Jahre lang.

## Mutter und Tochter

Die Geschichte dahinter kannte jeder. Hades raubt Persephone in die Unterwelt. Ihre Mutter Demeter sucht sie, und solange sie trauert, wächst nichts auf der Erde. Am Ende darf die Tochter für einen Teil des Jahres zurück. Mit ihr kommt das Korn.

Cicero war selbst eingeweiht. Er schrieb, man lerne dort, mit Freude zu leben und mit einer besseren Hoffnung zu sterben. Mehr verriet auch er nicht.

## War etwas im Trank?

1978 schlugen der Pilzforscher Gordon Wasson, der Chemiker Albert Hofmann und der Altphilologe Carl Ruck eine Erklärung vor. Auf Getreide wächst ein Pilz, das Mutterkorn. Er enthält Stoffe, die mit LSD verwandt sind, und Hofmann hatte LSD entdeckt. Vielleicht war der Trank also ein Rauschmittel.

Aus Eleusis selbst kennen wir keinen Fund, der das zeigt. Mutterkorn ist außerdem sehr giftig, im Mittelalter starben daran viele Menschen. Versuche, den Trank nachzubauen, brachten kein klares Ergebnis. Müdigkeit, Fasten, Dunkelheit und plötzliches Licht können auch ohne Pilz überwältigen.

## Wie die Mysterien endeten

Oft heißt es, die Kirche habe alle diese Schulen zerstört. Genauer war es so: Der christliche Kaiser Theodosius verbot im Jahr 392 die Feiern. 395 verwüsteten die Goten unter Alarich das Heiligtum. Auch der Kult des Mithras verschwand in wenigen Generationen, weil sich das Christentum durchsetzte.

Das Alter der Lehren wird ebenfalls gern übertrieben. Die Schriften des Hermes Trismegistos galten als so alt wie Moses. 1614 zeigte der Gelehrte Isaac Casaubon an der Sprache, dass sie erst aus der Zeit nach Christus stammen. „Wie oben, so unten“ geht auf die Smaragdtafel zurück, deren älteste bekannte Fassung arabisch ist.

## Muss ein Geheimnis geheim bleiben?

Vielleicht schwiegen die Eingeweihten nicht nur aus Angst. Vielleicht ließ sich das Erlebte einfach nicht erzählen. Wer nur hört, dass man ihm in der Dunkelheit ein Licht zeigte, weiß noch nicht, wie das war.

Denk an einen Augenblick, der dich verändert hat. Eine Geburt, ein Abschied, eine Nacht im Freien. Könntest du ihn jemandem so beschreiben, dass er ihn auch erlebt?',
  source_label = 'Wikipedia: Mysterien von Eleusis', source_url = 'https://de.wikipedia.org/wiki/Mysterien_von_Eleusis', sort_order = 6
WHERE id = (SELECT id FROM ursprung_topics
            WHERE title = 'Die grossen Mysterienschulen' AND slug IS NULL
            ORDER BY created_at LIMIT 1)
  AND NOT EXISTS (SELECT 1 FROM ursprung_topics WHERE slug = 'mysterien');

INSERT INTO ursprung_topics
  (slug, title, icon_name, summary, detail_markdown, source_label, source_url, sort_order, is_active)
SELECT 'mysterien', 'Was geschah in Eleusis?', 'explore', 'Das bestgehütete Geheimnis der Antike',
  '## Eine Nacht, über die niemand sprach

Jeden Herbst zogen viele Menschen von Athen nach Eleusis, gut zwanzig Kilometer weit. Sie hatten gefastet. Am Ziel tranken sie einen Trank aus Gerste und Minze, den Kykeon. Dann gingen sie in eine große Halle, und was dort geschah, durfte keiner erzählen. Darauf stand der Tod.

Mitmachen konnten Männer und Frauen, Freie und Sklaven, wenn sie Griechisch verstanden und niemanden getötet hatten. Das Fest gab es weit über tausend Jahre lang.

## Mutter und Tochter

Die Geschichte dahinter kannte jeder. Hades raubt Persephone in die Unterwelt. Ihre Mutter Demeter sucht sie, und solange sie trauert, wächst nichts auf der Erde. Am Ende darf die Tochter für einen Teil des Jahres zurück. Mit ihr kommt das Korn.

Cicero war selbst eingeweiht. Er schrieb, man lerne dort, mit Freude zu leben und mit einer besseren Hoffnung zu sterben. Mehr verriet auch er nicht.

## War etwas im Trank?

1978 schlugen der Pilzforscher Gordon Wasson, der Chemiker Albert Hofmann und der Altphilologe Carl Ruck eine Erklärung vor. Auf Getreide wächst ein Pilz, das Mutterkorn. Er enthält Stoffe, die mit LSD verwandt sind, und Hofmann hatte LSD entdeckt. Vielleicht war der Trank also ein Rauschmittel.

Aus Eleusis selbst kennen wir keinen Fund, der das zeigt. Mutterkorn ist außerdem sehr giftig, im Mittelalter starben daran viele Menschen. Versuche, den Trank nachzubauen, brachten kein klares Ergebnis. Müdigkeit, Fasten, Dunkelheit und plötzliches Licht können auch ohne Pilz überwältigen.

## Wie die Mysterien endeten

Oft heißt es, die Kirche habe alle diese Schulen zerstört. Genauer war es so: Der christliche Kaiser Theodosius verbot im Jahr 392 die Feiern. 395 verwüsteten die Goten unter Alarich das Heiligtum. Auch der Kult des Mithras verschwand in wenigen Generationen, weil sich das Christentum durchsetzte.

Das Alter der Lehren wird ebenfalls gern übertrieben. Die Schriften des Hermes Trismegistos galten als so alt wie Moses. 1614 zeigte der Gelehrte Isaac Casaubon an der Sprache, dass sie erst aus der Zeit nach Christus stammen. „Wie oben, so unten“ geht auf die Smaragdtafel zurück, deren älteste bekannte Fassung arabisch ist.

## Muss ein Geheimnis geheim bleiben?

Vielleicht schwiegen die Eingeweihten nicht nur aus Angst. Vielleicht ließ sich das Erlebte einfach nicht erzählen. Wer nur hört, dass man ihm in der Dunkelheit ein Licht zeigte, weiß noch nicht, wie das war.

Denk an einen Augenblick, der dich verändert hat. Eine Geburt, ein Abschied, eine Nacht im Freien. Könntest du ihn jemandem so beschreiben, dass er ihn auch erlebt?',
  'Wikipedia: Mysterien von Eleusis', 'https://de.wikipedia.org/wiki/Mysterien_von_Eleusis', 6, true
WHERE NOT EXISTS (SELECT 1 FROM ursprung_topics WHERE slug = 'mysterien');

INSERT INTO ursprung_topics
  (slug, title, icon_name, summary, detail_markdown, source_label, source_url, sort_order, is_active)
SELECT 'hologramm', 'Ist die Welt ein Hologramm?', 'explore', 'Von Michael Talbot bis zu den Schwarzen Löchern',
  '## Ein Bild, das in jedem Teil ganz ist

Ein Hologramm ist ein flacher Film. Scheint das richtige Licht darauf, siehst du einen Gegenstand im Raum und kannst ein Stück um ihn herumschauen. Schneidest du den Film durch, zeigt jede Hälfte noch das ganze Bild, nur etwas unschärfer.

Das brachte Menschen auf einen Gedanken. Was, wenn auch unsere Welt so gebaut ist? Wenn das Feste und Räumliche nur erscheint, während die eigentliche Auskunft woanders steht?

## Talbots Buch

1991 schrieb Michael Talbot das Buch „Das holographische Universum“. Er verband zwei Forscher. Der Physiker David Bohm sprach von einer eingefalteten Ordnung, in der alles mit allem zusammenhängt. Der Hirnforscher Karl Pribram vermutete, dass Erinnerungen im Gehirn verteilt gespeichert sind wie Licht in einem Hologramm.

Talbot erklärte damit auch Wunderheilungen, Nahtoderlebnisse und Gedankenübertragung. Wenn jeder Teil das Ganze enthält, so sein Gedanke, dann ist nichts wirklich getrennt. Er starb schon 1992, mit 38 Jahren. Sein Buch ist noch geschützt, darum liest du hier nur davon.

## Was Physiker mit dem Wort meinen

In der Physik gibt es wirklich ein holografisches Prinzip. Es entstand bei der Arbeit über Schwarze Löcher. Wie viel Auskunft in ein Schwarzes Loch passt, hängt von seiner Oberfläche ab und nicht von seinem Rauminhalt. Gerard ’t Hooft schlug 1993 vor, dass es überall so sein könnte. Leonard Susskind baute den Gedanken aus.

1997 fand Juan Maldacena ein Rechenmodell, in dem eine Welt mit Schwerkraft genau einer flacheren Welt ohne Schwerkraft entspricht. Es beschreibt allerdings ein anderes Weltall als unseres, eines mit einer Art Rand.

## Nachgemessen in Illinois

Am Fermilab bei Chicago suchten Forscher mit zwei Lasergeräten nach einem feinen Zittern des Raumes. Ein bestimmtes Modell eines holografischen Raumes hatte es vorausgesagt. 2015 meldeten sie: Dieses Zittern gibt es nicht. Damit ist ein Modell vom Tisch, das Prinzip selbst nicht.

Talbots Schluss auf Wunder und Gedankenübertragung folgt aus der Physik aber nicht. Das Prinzip sagt etwas darüber, wie viel Auskunft in den Raum passt. Es sagt nichts darüber, dass ein Teil von dir die ganze Welt enthält.

## Wäre der Tisch dann weniger echt?

Nimm an, die Physiker finden eines Tages heraus, dass der Raum aus etwas Flacherem entsteht. Dein Kaffee wäre immer noch heiß. Auch Wärme entsteht aus etwas anderem, aus dem Gezappel von Teilchen, und niemand nennt sie deshalb Täuschung.

Das Bild vom Teil, der das Ganze spiegelt, ist sehr alt. Vielleicht sagt es weniger über Schwarze Löcher und mehr darüber, wie wir uns fühlen, wenn wir in den Nachthimmel schauen. Wann hast du dich zuletzt als Teil von etwas Ganzem gefühlt?',
  'Wikipedia: Holografie', 'https://de.wikipedia.org/wiki/Holografie', 7, true
WHERE NOT EXISTS (SELECT 1 FROM ursprung_topics WHERE slug = 'hologramm');

INSERT INTO ursprung_topics
  (slug, title, icon_name, summary, detail_markdown, source_label, source_url, sort_order, is_active)
SELECT 'urzeitcode', 'Steckt die Urzeit noch in den Samen?', 'explore', 'Der Urzeit-Code von Ebner und Schürch',
  '## Ein Farn, den es nicht mehr gibt

In den 1980er Jahren arbeiteten Guido Ebner und Heinz Schürch beim Chemiekonzern Ciba-Geigy in Basel. Sie legten Farnsporen einige Tage zwischen zwei Metallplatten, an denen eine hohe Gleichspannung lag. Strom sollte dabei nicht fließen, es ging nur um das ruhende elektrische Feld.

Daraus wuchs nach ihrer Aussage ein Farn, wie man ihn sonst nur aus Versteinerungen kennt. Beim Mais bildeten sich mehrere Kolben. Forellen aus behandelten Eiern wuchsen schneller und kräftiger.

## Die verschwundene Entdeckung

Im Dezember 1988 zeigten die beiden ihre Pflanzen in der Sendung „Supertreffer“. Moderator Kurt Felix sprach von einer Sensation. Vier Jahre später ließ die Firma die Arbeit einstellen. Als Grund nannte sie, das Thema passe zu keinem ihrer Schwerpunkte.

Der Basler Autor Luc Bürgin schrieb 2007 ein Buch darüber. Er vermutet, der Konzern habe um sein Geschäft mit Pflanzenmitteln gefürchtet. Ein Schriftstück der Firma, das diesen Grund nennt, kennen wir nicht.

## Was in der Patentschrift steht

Ein Teil der Arbeit ist bis heute nachzulesen. Ciba-Geigy meldete ein Patent für die Fischzucht an, Erfinder sind Ebner und Schürch. Darin steht, wie Fischeier zwischen zwei Platten liegen, am besten bei 500 bis 3.000 Volt.

Ein Patent ist allerdings kein Nachweis, dass etwas wirkt. Das Amt prüft vor allem, ob die Erfindung neu ist. Es wiederholt die Versuche nicht.

## Wer hat es nachgemacht?

Der Pflanzenforscher Edgar Wagner von der Universität Freiburg war mit Schürch befreundet und versuchte es selbst. Er konnte das Ergebnis nicht wiederholen. Er hielt es trotzdem für möglich, dass etwas dran ist, und meinte, Zeitpunkt, Dauer und Spannung müssten genau stimmen. Ebners Sohn Daniel, auch er Biologe, berichtet von mehr Weizen ohne Dünger und suchte Geld für größere Versuche.

Eine unabhängige Arbeit in einer Fachzeitschrift, die den Urfarn noch einmal zeigt, haben wir nicht gefunden. Solange sie fehlt, weiß niemand sicher, was damals in der Schale geschah.

## Ein Versuch für die Fensterbank

Alte Baupläne schlummern wirklich in Lebewesen. Manchmal kommt ein Wal mit kleinen Hinterbeinen zur Welt oder ein Pferd mit einer zusätzlichen Zehe. Die Frage ist also nicht dumm. Sie wartet auf jemanden, der sauber nachprüft.

Wie das geht, kannst du mit Kresse lernen, ganz ohne Hochspannung. Säe zwei gleiche Schalen, ändere nur eine einzige Sache, zum Beispiel das Licht, und miss jeden Tag. Lass am besten jemand anderen messen, der nicht weiß, welche Schale welche ist. Bastle bitte nicht mit hoher Spannung, sie kann töten.',
  'Beobachter: Mysteriöser Wachstumsschub', 'https://www.beobachter.ch/umwelt/forschung-innovation/mysterioser-wachstumsschub-11316', 8, true
WHERE NOT EXISTS (SELECT 1 FROM ursprung_topics WHERE slug = 'urzeitcode');

INSERT INTO ursprung_topics
  (slug, title, icon_name, summary, detail_markdown, source_label, source_url, sort_order, is_active)
SELECT 'saharasia', 'Waren die Menschen einmal friedlich?', 'explore', 'Die Saharasia-These und die Frage nach der Gewalt',
  '## Als die Sahara grün war

Bis vor etwa 5.000 bis 6.000 Jahren gab es in der Sahara Gras, Bäume und Seen. Dann blieb der Regen weg, und das Land wurde zur Wüste. Viele Menschen zogen an den Nil und in andere Flusstäler. Dort entstanden bald die ersten Staaten.

Ungefähr in dieselbe Zeit fallen Könige, Heere und Mauern. Gehört das zusammen?

## Die Idee von James DeMeo

Der Amerikaner James DeMeo sagt ja. Er nannte den Trockengürtel von der Sahara über Arabien bis nach Zentralasien „Saharasia“. Vor etwa 6.000 Jahren habe dort die Dürre das Zusammenleben zerbrochen. Kinder seien hart behandelt worden, Männer hätten über Frauen geherrscht, und diese Lebensweise habe sich durch Eroberung über die Welt verbreitet. Vorher seien die Menschen liebevoll und friedlich gewesen.

Er stützte sich auf Karten und auf eine Sammlung über mehr als tausend Völker. Sein Institut steht in der Nachfolge des Arztes Wilhelm Reich, der Gewalt auf unterdrückte Gefühle zurückführte.

## Was die Gräber erzählen

Knochen sind hier strenge Zeugen. In Jebel Sahaba im Norden des Sudan liegen Tote, die mehr als 13.000 Jahre alt sind. Bei rund zwei Dritteln fanden Forscher Spuren von Verletzungen, viele davon von Pfeilen und Speeren. In Nataruk in Kenia wurden die Überreste von 27 Menschen gefunden, rund 10.000 Jahre alt, manche mit schweren Wunden. In Talheim bei Heilbronn wurden um 5100 v. Chr. 34 Menschen erschlagen, darunter 16 Kinder und Jugendliche.

All das geschah lange vor der großen Trockenheit, und Talheim lag weit weg von jeder Wüste.

## Was trotzdem übrig bleibt

DeMeo schließt von Völkern der Neuzeit auf Menschen vor 6.000 Jahren. Das ist unsicher, denn Bräuche ändern sich. Auch gibt es Wüstenvölker, bei denen Frauen viel zu sagen haben, etwa die Tuareg. In der Fachwelt hat sich die These nicht durchgesetzt.

Ein Teil der Frage bleibt aber ernst. Trockenheit und Hunger bringen Menschen gegeneinander auf, das sieht man auch heute. Und nicht jede alte Siedlung hatte Mauern. Gewalt ist alt, aber sie war nie überall und nie immer.

## Ist der Mensch gut?

Vielleicht ist die Frage falsch gestellt. Auch für das Gute gibt es sehr alte Spuren: geheilte Brüche, die jemand gepflegt haben muss, und Muscheln, die über weite Strecken getauscht wurden.

Wir können beides. Was davon stärker wird, hängt auch davon ab, wie wir leben und wie wir mit Kindern umgehen. Wo hast du zuletzt erlebt, dass ein Streit gut ausging, und woran lag es?',
  'Wikipedia, englisch: African humid period', 'https://en.wikipedia.org/wiki/African_humid_period', 9, true
WHERE NOT EXISTS (SELECT 1 FROM ursprung_topics WHERE slug = 'saharasia');

INSERT INTO ursprung_topics
  (slug, title, icon_name, summary, detail_markdown, source_label, source_url, sort_order, is_active)
SELECT 'cuvier', 'Wie oft ging die Welt schon unter?', 'explore', 'Cuvier und die großen Katastrophen der Erde',
  '## Tiere, die es nicht mehr gibt

Um 1800 bezweifelten viele, dass eine Tierart je ganz verschwinden kann. Der Naturforscher Georges Cuvier in Paris verglich riesige Knochen mit denen lebender Tiere. Sie passten nicht. Mammut, Mastodon und Riesenfaultier waren für immer fort.

In den Gesteinsschichten bei Paris fand er Lücken und Wechsel. Cuvier schloss, dass große Umwälzungen das Leben immer wieder ausgelöscht hatten.

## Die Flut in vielen Sprachen

Viele lasen Cuvier als Bestätigung der Sintflut. Von einer großen Flut erzählen auch die Sumerer, die Griechen, die Inder und viele Völker Amerikas. Bis heute nehmen manche an, eine hochstehende Kultur sei in einer einzigen Nacht versunken. Andere erwarten die nächste Umwälzung bald, durch die Sonne oder einen Sprung der Erdachse.

In den 1950er Jahren schrieb Immanuel Velikovsky, eine Beinahe-Begegnung mit einem anderen Himmelskörper habe die Plagen Ägyptens ausgelöst. Seine Bücher wurden viel gelesen, die Fachleute lehnten sie ab.

## Fünfmal fast am Ende

Die Forschung des 20. Jahrhunderts gab Cuvier zum Teil recht. Fünfmal starb in kurzer Zeit ein großer Teil aller Arten aus. Vor rund 252 Millionen Jahren war es am schlimmsten, vermutlich durch gewaltige Vulkane in Sibirien. Vor 66 Millionen Jahren schlug bei der Halbinsel Yucatán ein Brocken aus dem All ein. Drei Viertel aller Arten verschwanden, auch die großen Dinosaurier.

1980 fand die Gruppe um Luis und Walter Alvarez die Spur: eine dünne Schicht mit Iridium, einem Metall, das auf der Erde selten und in Meteoriten häufig ist.

## Fluten, die es wirklich gab

Eine Flut über die ganze Erde hat es nach allem, was in den Schichten steht, nicht gegeben. Riesige Fluten schon. Im Nordwesten der USA brachen in der Eiszeit immer wieder gewaltige Wassermassen los und rissen Schluchten in den Fels. Der Geologe Harlen Bretz beschrieb diese Landschaft in den 1920er Jahren. Seine Flut glaubte ihm lange kaum jemand.

In der Nordsee versank nach und nach das Doggerland, auf dem Menschen jagten. Vor etwa 8.200 Jahren überrollten mehrere Tsunamis, was davon noch übrig war. Solche Erinnerungen können in Sagen weiterleben.

## Danach kam immer etwas Neues

Ohne den Einschlag vor 66 Millionen Jahren gäbe es uns vermutlich nicht. Erst danach hatten die Säugetiere Platz, groß und vielfältig zu werden. Katastrophen sind in der Erdgeschichte beides, Ende und Anfang.

Angst hilft dabei wenig, Vorbereitung schon. Ein Vorrat an Wasser und Essen für einige Tage, eine Taschenlampe und ein Radio reichen für die meisten Notlagen, die dir wirklich begegnen können. Welcher Umbruch in deinem Leben hat Platz für etwas Neues gemacht?',
  'Wikipedia: Georges Cuvier', 'https://de.wikipedia.org/wiki/Georges_Cuvier', 10, true
WHERE NOT EXISTS (SELECT 1 FROM ursprung_topics WHERE slug = 'cuvier');

GRANT SELECT ON ursprung_topics TO anon, authenticated;
GRANT ALL ON ursprung_topics TO service_role;
