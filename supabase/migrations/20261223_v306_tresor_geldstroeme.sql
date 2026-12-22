-- v306: the money trail as structured data. For 45 money exhibits whose text
-- names payer, payee and amount, data.fluesse lists the payments as
-- {von, an, betrag, waehrung, jahr, zusatz}. Unclear ones are left out.
-- The exhibit files set data anew on every push, so this runs after them.
UPDATE public.tresor_exhibits AS t
SET data = jsonb_set(t.data, '{fluesse}', v.f)
FROM (VALUES
  ('amerithrax-28', $j$[{"von": "US-Regierung", "an": "Steven Hatfill", "betrag": 5800000.0, "waehrung": "Dollar"}]$j$::jsonb),
  ('seveso-24', $j$[{"von": "Eigentümerfirma", "an": "Staat und Region", "betrag": 103634000000.0, "waehrung": "Lire", "jahr": "1980"}]$j$::jsonb),
  ('zuckerstudie-26', $j$[{"von": "Stiftung der Zuckerindustrie", "an": "Hegsted und McGandy", "betrag": 6500, "waehrung": "Dollar"}]$j$::jsonb),
  ('holmesburg-24', $j$[{"von": "US-Armee", "an": "Universität (Vertrag)", "betrag": 386486, "waehrung": "Dollar", "zusatz": "laut Philadelphia Inquirer"}]$j$::jsonb),
  ('olson-24', $j$[{"von": "US-Kongress", "an": "Familie Olson", "betrag": 750000, "waehrung": "Dollar"}]$j$::jsonb),
  ('lockerbie-20', $j$[{"von": "Libyen", "an": "Familien der Opfer", "betrag": 2700000000.0, "waehrung": "Dollar", "zusatz": "hinterlegt in Basel"}]$j$::jsonb),
  ('bcci-21', $j$[{"von": "BCCI (Gründer Abedi)", "an": "Manuel Noriega", "betrag": 25000, "waehrung": "Dollar", "zusatz": "Teppich als Geschenk"}]$j$::jsonb),
  ('bergier-20', $j$[{"von": "Deutsche Reichsbank", "an": "Schweizerische Nationalbank", "betrag": 1231000000.0, "waehrung": "Franken", "jahr": "1940–1945", "zusatz": "Gold"}]$j$::jsonb),
  ('bergier-21', $j$[{"von": "Schweizer Großbanken", "an": "Kläger in den USA", "betrag": 1250000000.0, "waehrung": "Dollar", "jahr": "1998", "zusatz": "Vergleich"}]$j$::jsonb),
  ('danske-20', $j$[{"von": "Danske Bank", "an": "Behörden der USA und Dänemarks", "betrag": 2060000000.0, "waehrung": "Dollar"}]$j$::jsonb),
  ('hsbc-geldwaesche-22', $j$[{"von": "HSBC", "an": "US-Behörden", "betrag": 1920000000.0, "waehrung": "Dollar", "zusatz": "rund"}]$j$::jsonb),
  ('hsbc-geldwaesche-23', $j$[{"von": "HSBC Mexiko", "an": "US-Tochter von HSBC", "betrag": 9400000000.0, "waehrung": "Dollar", "jahr": "2006–2008", "zusatz": "Bargeld, über"}]$j$::jsonb),
  ('lehman-20', $j$[{"von": "Ernst & Young", "an": "Staat New York", "betrag": 10000000.0, "waehrung": "Dollar"}]$j$::jsonb),
  ('libor-23', $j$[{"von": "Barclays", "an": "US-Aufsicht CFTC", "betrag": 200000000.0, "waehrung": "Dollar"}, {"von": "Barclays", "an": "US-Justizministerium", "betrag": 160000000.0, "waehrung": "Dollar"}, {"von": "Barclays", "an": "Britische Finanzaufsicht", "betrag": 59500000.0, "waehrung": "Pfund"}]$j$::jsonb),
  ('madoff-21', $j$[{"von": "Treuhänder im Fall Madoff", "an": "Geschädigte", "betrag": 14800000000.0, "waehrung": "Dollar", "jahr": "bis 2026", "zusatz": "etwa"}]$j$::jsonb),
  ('onemdb-23', $j$[{"von": "Konto Tanore", "an": "Auktionshäuser in New York", "betrag": 137000000.0, "waehrung": "Dollar", "jahr": "2013"}]$j$::jsonb),
  ('panik1907-19', $j$[{"von": "US-Staat", "an": "New Yorker Banken", "betrag": 25000000.0, "waehrung": "Dollar", "jahr": "1907"}, {"von": "Morgans Kreis", "an": "Börse", "betrag": 25000000.0, "waehrung": "Dollar", "jahr": "1907"}]$j$::jsonb),
  ('ubs-dpa-20', $j$[{"von": "UBS", "an": "US-Regierung", "betrag": 780000000.0, "waehrung": "Dollar"}]$j$::jsonb),
  ('kurras-32', $j$[{"von": "Stasi", "an": "Karl-Heinz Kurras", "betrag": 600, "waehrung": "Mark", "jahr": "1965", "zusatz": "für eine Pistole"}]$j$::jsonb),
  ('neue-heimat-26', $j$[{"von": "Erdgas KG", "an": "Teilhaber (Chefs des Kunden)", "betrag": 417000, "waehrung": "Mark", "jahr": "1978", "zusatz": "ausgeschüttet"}]$j$::jsonb),
  ('uboot-affaere-27', $j$[{"von": "Firma aus Südafrika", "an": "HDW", "betrag": 42600000.0, "waehrung": "Mark"}]$j$::jsonb),
  ('epstein-florida-2006-26', $j$[{"von": "Epsteins Nachlass", "an": "Mehr als 125 Betroffene", "betrag": 155000000.0, "waehrung": "Dollar"}]$j$::jsonb),
  ('epstein-jpmorgan-25', $j$[{"von": "JPMorgan", "an": "Jungferninseln", "betrag": 75000000.0, "waehrung": "Dollar", "zusatz": "Vergleich"}]$j$::jsonb),
  ('epstein-jpmorgan-26', $j$[{"von": "JPMorgan", "an": "Betroffene (Sammelklage)", "betrag": 290000000.0, "waehrung": "Dollar", "jahr": "2023", "zusatz": "Vergleich"}]$j$::jsonb),
  ('epstein-jpmorgan-27', $j$[{"von": "Epsteins Nachlass", "an": "Jungferninseln", "betrag": 100000000.0, "waehrung": "Dollar", "zusatz": "mehr als"}]$j$::jsonb),
  ('epstein-maxwell-prozess-24', $j$[{"von": "Ghislaine Maxwell", "an": "US-Justiz", "betrag": 750000, "waehrung": "Dollar", "zusatz": "Geldstrafe"}]$j$::jsonb),
  ('cumex-files-23', $j$[{"von": "Finanzämter", "an": "Hamburger Bankhaus", "betrag": 166000000.0, "waehrung": "Euro", "zusatz": "erstattete Steuer, über"}, {"von": "Finanzämter", "an": "Eigens gegründete Fonds", "betrag": 226000000.0, "waehrung": "Euro", "zusatz": "erstattete Steuer"}]$j$::jsonb),
  ('schwarz-commandos-27', $j$[{"von": "US-Regierung", "an": "Rat der Exilkubaner", "betrag": 3000000.0, "waehrung": "Dollar", "jahr": "1961–1963"}, {"von": "US-Regierung", "an": "Brigade der Exilkubaner", "betrag": 8300000.0, "waehrung": "Dollar", "jahr": "1961–1963"}]$j$::jsonb),
  ('schwarz-falschgeld-25', $j$[{"von": "US-Regierung", "an": "Rat der Exilkubaner", "betrag": 3000000.0, "waehrung": "Dollar", "jahr": "1961–1963"}, {"von": "US-Regierung", "an": "Brigade der Exilkubaner", "betrag": 8300000.0, "waehrung": "Dollar", "jahr": "1961–1963"}]$j$::jsonb),
  ('schwarz-maheu-27', $j$[{"von": "CIA", "an": "Robert Maheu", "betrag": 500, "waehrung": "Dollar", "jahr": "ab 1954", "zusatz": "im Monat"}]$j$::jsonb),
  ('schwarz-nosenko-26', $j$[{"von": "CIA", "an": "Juri Nosenko", "betrag": 87052, "waehrung": "Dollar", "zusatz": "nachträglich für 1964–1969"}, {"von": "CIA", "an": "Juri Nosenko", "betrag": 50000, "waehrung": "Dollar", "zusatz": "für den Neuanfang"}]$j$::jsonb),
  ('ton-helmsbrief-24', $j$[{"von": "Richard Helms", "an": "US-Justiz", "betrag": 2000, "waehrung": "Dollar", "jahr": "1977", "zusatz": "Geldstrafe"}]$j$::jsonb),
  ('ton-smoking-27', $j$[{"von": "Nixons Wahlkampf", "an": "Konto eines Einbrechers", "betrag": 25000, "waehrung": "Dollar", "zusatz": "Scheck"}]$j$::jsonb),
  ('anom-24', $j$[{"von": "FBI", "an": "Informant", "betrag": 120000, "waehrung": "Dollar", "zusatz": "für seine Dienste"}, {"von": "FBI", "an": "Informant", "betrag": 59508, "waehrung": "Dollar", "zusatz": "für Wohnen und Reisen"}]$j$::jsonb),
  ('cryptoag-27', $j$[{"von": "CIA", "an": "BND", "betrag": 17000000.0, "waehrung": "Dollar", "jahr": "1993", "zusatz": "Kauf des deutschen Anteils"}]$j$::jsonb),
  ('stellarwind-23', $j$[{"von": "Direktor der CIA", "an": "NSA (Stellarwind)", "betrag": 25000000.0, "waehrung": "Dollar", "zusatz": "Startgeld"}]$j$::jsonb),
  ('blue-book-26', $j$[{"von": "US-Luftwaffe", "an": "Universität von Colorado", "betrag": 325000, "waehrung": "Dollar"}]$j$::jsonb),
  ('db-cooper-25', $j$[{"von": "Fluglinie", "an": "Entführer D. B. Cooper", "betrag": 200000, "waehrung": "Dollar", "zusatz": "Lösegeld"}]$j$::jsonb),
  ('calvi-28', $j$[{"von": "Vatikan", "an": "120 Gläubiger der Bank", "betrag": 224000000.0, "waehrung": "Dollar", "jahr": "1984"}]$j$::jsonb),
  ('magdalenen-25', $j$[{"von": "Irland", "an": "814 Überlebende", "betrag": 32800000.0, "waehrung": "Euro", "jahr": "bis 2022"}]$j$::jsonb),
  ('chile-29', $j$[{"von": "40er-Komitee der US-Regierung", "an": "Zeitung El Mercurio", "betrag": 700000, "waehrung": "Dollar", "jahr": "1971", "zusatz": "bewilligt"}]$j$::jsonb),
  ('chile-30', $j$[{"von": "ITT", "an": "Allendes Gegenkandidat", "betrag": 350000, "waehrung": "Dollar", "zusatz": "über einen Mittelsmann"}]$j$::jsonb),
  ('indonesien-28', $j$[{"von": "US-Botschaft in Jakarta", "an": "Aktionsgruppe", "betrag": 50000000.0, "waehrung": "Rupien"}]$j$::jsonb),
  ('rainbow-warrior-27', $j$[{"von": "Frankreich", "an": "Neuseeland", "betrag": 7000000.0, "waehrung": "Dollar", "zusatz": "Schiedsspruch"}]$j$::jsonb),
  ('jonestown-24', $j$[{"von": "Sozialrenten alter Mitglieder", "an": "Peoples Temple", "betrag": 65000, "waehrung": "Dollar", "zusatz": "im Monat, laut Layton"}]$j$::jsonb)
) AS v(id, f)
WHERE t.id = v.id AND t.part = 'geld' AND t.data -> 'fluesse' IS DISTINCT FROM v.f;
