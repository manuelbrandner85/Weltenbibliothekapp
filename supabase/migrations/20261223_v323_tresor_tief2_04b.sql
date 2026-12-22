-- Tresor, deeper files part 04: more chapters, statements word for word, figures,
-- documents, the other side, open questions, recordings with German text and released
-- original documents. Every address was opened before it was written down.
-- Runs again on every push: exhibits are upserted by id, a full text is only set where empty.
UPDATE public.tresor_entries SET full_text = $ft$[RISPERDAL (Risperidon), amtliche US-Fachinformation (Prescribing Information) von Janssen, abgerufen bei DailyMed (US-Nationalbibliothek für Medizin). Auszug: Warnkasten und Abschnitte 5.1 bis 5.4 der Warnhinweise]

WARNING: INCREASED MORTALITY IN ELDERLY PATIENTS WITH DEMENTIA-RELATED PSYCHOSIS
Elderly patients with dementia-related psychosis treated with antipsychotic drugs are at an increased risk of death. RISPERDAL is not approved for the treatment of patients with dementia-related psychosis.
5.1 Increased Mortality in Elderly Patients with Dementia-Related Psychosis
Elderly patients with dementia-related psychosis treated with antipsychotic drugs are at an increased risk of death. Analyses of 17 placebo-controlled trials (modal duration of 10 weeks), largely in patients taking atypical antipsychotic drugs, revealed a risk of death in drug-treated patients of between 1.6 to 1.7 times the risk of death in placebo-treated patients. Over the course of a typical 10-week controlled trial, the rate of death in drug-treated patients was about 4.5%, compared to a rate of about 2.6% in the placebo group. Although the causes of death were varied, most of the deaths appeared to be either cardiovascular (e.g., heart failure, sudden death) or infectious (e.g., pneumonia) in nature. Observational studies suggest that, similar to atypical antipsychotic drugs, treatment with conventional antipsychotic drugs may increase mortality. The extent to which the findings of increased mortality in observational studies may be attributed to the antipsychotic drug as opposed to some characteristic(s) of the patients is not clear.
In two of four placebo-controlled trials in elderly patients with dementia-related psychosis, a higher incidence of mortality was observed in patients treated with furosemide plus RISPERDAL when compared to patients treated with RISPERDAL alone or with placebo plus furosemide. No pathological mechanism has been identified to explain this finding, and no consistent pattern for cause of death was observed.
RISPERDAL (risperidone) is not approved for the treatment of dementia-related psychosis [see Boxed Warning ] .
5.2 Cerebrovascular Adverse Reactions, Including Stroke, in Elderly Patients with Dementia-Related Psychosis
Cerebrovascular adverse reactions (e.g., stroke, transient ischemic attack), including fatalities, were reported in patients (mean age 85 years; range 73–97) in trials of risperidone in elderly patients with dementia-related psychosis. In placebo-controlled trials, there was a significantly higher incidence of cerebrovascular adverse events in patients treated with risperidone compared to patients treated with placebo. RISPERDAL is not approved for the treatment of patients with dementia-related psychosis. [see Boxed Warning and Warnings and Precautions (5.1) ].
5.3 Neuroleptic Malignant Syndrome
Neuroleptic Malignant Syndrome (NMS), a potentially fatal symptom complex, has been reported in association with antipsychotic drugs. Clinical manifestations of NMS are hyperpyrexia, muscle rigidity, altered mental status including delirium, and autonomic instability (irregular pulse or blood pressure, tachycardia, diaphoresis, and cardiac dysrhythmia). Additional signs may include elevated creatine phosphokinase, myoglobinuria (rhabdomyolysis), and acute renal failure.
If NMS is suspected, immediately discontinue RISPERDAL and provide symptomatic treatment and monitoring.
5.4 Tardive Dyskinesia
Tardive dyskinesia, a syndrome consisting of potentially irreversible, involuntary, dyskinetic movements, may develop in patients treated with antipsychotic drugs. Although the prevalence of the syndrome appears to be highest among the elderly, especially elderly women, it is impossible to predict which patients will develop the syndrome. Whether antipsychotic drug products differ in their potential to cause tardive dyskinesia is unknown.
The risk of developing tardive dyskinesia and the likelihood that it will become irreversible increase with the duration of treatment and the cumulative dose. The syndrome can develop after relatively brief treatment periods, even at low doses. It may also occur after discontinuation of treatment.
Tardive dyskinesia may remit, partially or completely, if antipsychotic treatment is discontinued. Antipsychotic treatment, itself, however, may suppress (or partially suppress) the signs and symptoms of the syndrome, possibly masking the underlying process. The effect that symptomatic suppression has upon the long-term course of the syndrome is unknown.
Given these considerations, RISPERDAL should be prescribed in a manner that is most likely to minimize the occurrence of tardive dyskinesia. Chronic antipsychotic treatment should generally be reserved for patients: (1) who suffer from a chronic illness that is known to respond to antipsychotic drugs, and (2) for whom alternative, equally effective, but potentially less harmful treatments are not available or appropriate. In patients who do require chronic treatment, use the lowest dose and the shortest duration of treatment producing a satisfactory clinical response. Periodically reassess the need for continued treatment.
If signs and symptoms of tardive dyskinesia appear in a patient on RISPERDAL, drug discontinuation should be considered. However, some patients may require treatment with RISPERDAL despite the presence of the syndrome.$ft$
WHERE id = 'risperdal' AND full_text = '';
UPDATE public.tresor_entries SET full_text = $ft$[Robert Koch-Institut, Ergebnisprotokoll der Sitzung des COVID-19-Krisenstabs vom 9. Februar 2022. Veröffentlicht vom RKI; VS-Einstufung aufgehoben am 20.06.2024 durch den Präsidenten des RKI. Die Liste der Teilnehmenden ist weggelassen; Namen von Mitarbeitenden sind im Original nicht genannt. Wiedergegeben: Kopf, Tagesordnungspunkt 1 (Anfang, Lage national und Intensivstationen) und die Punkte 2 bis 17 vollständig. Seitenköpfe und Spaltenreste der Vorlage entfernt]

Krisenstabssitzung zu COVID-19
Ergebnisprotokoll
Aktenzeichen: 4.06.02/0024#0014
Anlass: COVID-19
Datum: Mittwoch, 09.02.2022, 11:00 Uhr
Sitzungsort: Webex-Konferenz
Moderation: Lars Schaade

1 Aktuelle Lage
ZIG1
International (nur freitags)
o nicht berichtet
National
Fallzahlen, Todesfälle, Trend FG32
o Folien hier
o SurvNet übermittelt: SurvNet übermittelt: 11.521.678 ( )
(+234.250), davon 119.215 (+272) Todesfälle
o 7-Tage-Inzidenz: 1451/100.000 Einw. (leichter Anstieg, aber
steiler Anstieg der letzten Wochen setzt sich nicht fort)
o Impfmonitoring: Geimpfte mit 1. Dosis 63.191.233 (76,0%),
mit vollständiger Impfung 61.943.072 (74,5%)
o Verlauf der 7-Tage-Inzidenz der Bundesländer:
o Anstieg flacht ab, in HH und BE leichter Rückgang, in
BY und HE weiter Anstieg
o LK mit höchsten 7-Tage-Inzidenz: LK
Fürstenfeldbruck und SK Charlottenburg-
Wilmersdorf über 3500 / 100.000 Einw.
o Inzidenz nach Altersgruppe und Meldewoche: über 600 in
fast allen Altersgruppen in KW5/2022 (etwas niedriger in
den Altersgruppen der 65- bis 89-Jährigen), Gesamtinzidenz
nur etwas erhöht im Vgl. zur Vorwoche, Anstiege bei Kindern
nicht ganz so groß, Anstiege werden aber auch bei älteren
Altersgruppen beobachtet
o COVID-19 Todesfälle nach Altersgruppe und Sterbewoche:
kein Anstieg sichtbar
o Update zu SK Charlottenburg-Wilmersdorf: Diskrepanz
zwischen Anzahl der Meldungen und übermittelter Fälle legt
nahe, dass der Anstieg der Fälle nicht durch erhöhte Anzahl
an Meldungen erklärbar ist. Für Dachau stimmen die erhöhte
Anzahl der Meldungen und der Fälle gut überein. Das
Meldedatum wird in der Regel später nicht mehr manuell
geändert.
ITS-Belegung und Spock (nur mittwochs) MF4
o Folien hier
o Mit Stand 09.02.2022 werden 2.409 COVID-19-Patient*innen (
)
auf Intensivstationen (der ca. 1.300 Akutkrankenhäuser)
behandelt. Wendepunkt in der COVID-ITS-Belegung wird für
Januar sichtbar. ITS-COVID-Neuaufnahmen mit +1.569 in
den letzten 7 Tagen steigend, wahrscheinlich alles Omikron-
Fälle
o Anteil der COVID-19-Patient an der Gesamtzahl betreibbarer
ITS-Betten: Die meisten BL zeigen moderaten Anstieg (5 BL
überschreiten Schwellenwert von 12% COVID-19
Patient*innen an der Gesamtzahl betreibbarer ITS-Betten)
o Behandlungsbelegung COVID-19 nach Schweregrad: invasive
Beatmung steigt an (ebenso nicht-invasive Beatmung und
High-Flow-Oxygen-Therapie), am stärksten steigt
„unbekannte Behandlung“ an (z.B. Nebenbefunde, keine resp.
Unterstützung notwendig)
o High-Care Behandlung: mehr Nichtverfügbarkeit wird
gemeldet, Personalmangel als wichtigster Grund (kleiner
Wendepunkt in der Dynamik zu sehen)
o Entwicklung nach Altersgruppen: Anstieg in den hohen
Altersgruppen, andere in Seitwärtsbewegung, aber auch bei
den 0-bis 17-Jährigen und jungen Erwachsenen Anstieg (aber
auf niedrigem Niveau als andere Altersgruppen)
o SPoCK-Prognose: Fortsetzung der Seitwärtsbewegung, ggf.
leichter Anstieg, differenzierte Betrachtung nach
Kleeblättern notwendig (regionale Muster)
[… Weitere Lageberichte zu Surveillance, Tests und Ausbrüchen hier ausgelassen …]
2 Internationales (nur freitags)
• (nicht berichtet) ZIG
3 Update digitale Projekte (nur freitags) FG21
4 Aktuelle Risikobewertung Abt. 3
• Risikobewertung: Der Zeitpunkt der Veröffentlichung ist
abhängig von der Zustimmung des BMG, voraussichtlich nicht
vor der MPK am 16.02.2022. Eine Herabstufung vorher würde
möglicherweise als Deeskalationssignal interpretiert, daher
politisch nicht gewünscht. Inhaltliche Überarbeitung und
Diskussion werden auf nächste Woche vertagt.
5 Expertenbeirat (mont. Vorbereitung, mittw. Nachbereitung) Schaade/
Wieler
• Nicht besprochen
6 Kommunikation
BZgA BZgA
• Am kommenden Montag soll über die Kultusministerien den
Schulen ein Materialpaket zu Impfungen von Kindern zur
Verfügung gestellt werden (mit Fremdsprachenangeboten und
Angeboten in leichter Sprache). Dies wird von der Pressestelle
begleitet werden.
Presse Presse
P1
• Die RKI-Webseite zu COVID-19 könnte an einigen Stellen gekürzt
werden. Entsprechende Vorschläge werden an den Krisenstab-
Verteiler gesandt.
• Für die morgige Twitterbotschaft ist die Auffrischimpfung als
Schutz vor Krankenhausaufenthalten vorgesehen.
P1
• keine Neuigkeiten
7 RKI-Strategie Fragen
Allgemein Alle
• Deeskalation: Erster Vorschlag eines Deeskalationspapier liegt Abt. 3
vor, darin zunächst einleitende Beschreibung der Lage und der
Voraussetzungen für die Deeskalation, dann Darstellung
allgemeiner Maßnahmen, gefolgt von Maßnahmen zur
Steigerung des Impfschutzes, der Notwendigkeit einer
Begleitkommunikation und der Beibehaltung verschiedener
Maßnahmen zur Stärkung des Gesundheitssystems
Diskussion
o Es wird angeregt, nur konkrete Änderungen zu nennen, nicht
zusätzlich Aufgaben zu stellen, die das RKI ggf. nicht im
gesetzten Zeitrahmen umsetzen kann oder möchte (z. B.
Überarbeitung des Pandemieplans)
o Die Beschränkung der Anzahl Teilnehmender in
Innenräumen wird politisch schwierig.
o Wichtig wäre es sich auf Maßnahmen im Frühjahr zu
beschränken und sich nicht zu weit im Voraus festzulegen.
Der Zeitrahmen sollte klarer kommuniziert werden.
Gleichzeitig sollte die langfristige Perspektive eines
endemischen Zustands klargestellt werden (ggf. nochmals
am Ende des Dokuments aufnehmen).
o Auch sollte aufgenommen werden, warum mögliche
Maßnahmen während eines endemischen Zustands strenger
ausfallen als in Influenza-Wellen (oder ob auch während
einer Influenza-Welle ähnliche Maßnahmen erwartbar
wären). Dies wird schwierig zu vermitteln sein.
o Der Titel erscheint noch nicht eingängig: statt Überwindung
der akuten Phase ggf. eher Übergang? Titel ist an ECDC Paper
angelehnt, andere Vorschläge sind willkommen.
o Die Zielgruppe des Papiers erscheint unklar, einerseits
Bevölkerung, andererseits Politik. Die Maßnahmen könnten
ggf. nach Zielgruppe sortiert werden. Z.T. erscheinen die
Maßnahmen kleinteilig, z.T. zielen sie auf postpandemische
Aspekte ab.
o Grundsätzlich ist das Strategiepapier als fachliche
Stellungnahme an das BMG gerichtet, sollte aber nach
Zustimmung des BMG perspektivisch auch auf Webseite
veröffentlicht werden.
o Die fachliche Deeskalationsreihenfolge weicht von der
öffentlichen Wahrnehmung ab: aus fachlicher Sicht würden
die aktive Fallsuche, die Kontaktpersonennachverfolgung
und breite Teststrategie an Bedeutung verlieren, während
AHA + L sicherlich lange beibehalten werden sollte. Auf
2G/2G+ etc. wird nur im Sinne der Aufhebung von
Zugangsbeschränkungen verwiesen.
To Do: überarbeitet das Dokument heute,
dann Verteilung über Krisenstab-Verteiler zur zeitnahen
Kommentierung
• Beschlüsse Amtschefkonferenz (ACK)
o Da seitens des RKI niemand teilgenommen hat und keine
Beschlüsse vorliegen, wird angeregt, beim BMG
nachzufragen, ob mit den Beschlüssen Arbeitsaufträge auf
das RKI zukommen werden. Es ist bekannt geworden, dass
eine Ausweisung von Antigentests wahrscheinlich nicht
länger geplant ist.
ToDo: fragt im BMG nach.
RKI-intern
• Nicht besprochen FG33
8 Dokumente
• Nicht besprochen
9 Update Impfen (nur freitags)
• (nicht berichtet)
STIKO
• (nicht berichtet)
10 Labordiagnostik
FG17 FG17
o Nicht besprochen ZBS1
ZBS1
11 Klinisches Management/Entlassungsmanagement
ZBS7
• (nicht berichtet)
12 Maßnahmen zum Infektionsschutz
FG14
• nicht berichtet
13 Surveillance FG 32
• nicht berichtet
14 Transport und Grenzübergangsstellen (nur freitags)
FG38
• nicht berichtet
15 Information aus dem Lagezentrum (nur freitags) FG38
• nicht berichtet
16 Wichtige Aufgaben und Termine
Alle
• HSC meeting Mi 09.02.2022
• DCC-EU meeting Do 10.02.22 (für RKI )
17 Andere Themen
• Nächste Sitzung: Freitag, 11.02.202, 11:00 Uhr, via Webex
Ende: 13:00 Uhr$ft$
WHERE id = 'rki-protokolle-voll' AND full_text = '';
UPDATE public.tresor_entries SET full_text = $ft$[Bulletin der Bundesregierung Nr. 35-91 vom 12. April 1991. Ansprache von Bundespräsident Richard von Weizsäcker beim Staatsakt für Dr. Detlev Karsten Rohwedder am 10. April 1991 im Schauspielhaus Berlin. Schreibweise wie in der amtlichen Fassung: klein, ae/oe/ue statt Umlaute. Ein Mittelteil über die Lage der Einheit ist gekürzt und markiert]

bundespraesident richard von weizsaecker hielt bei dem staatsakt fuer den praesidenten der treuhandanstalt, dr. detlev karsten rohwedder, am 10. april 1991 im schauspielhaus in berlin folgende ansprache: wieder sind wir in berlin versammelt, doch detlev rohwedder ist nicht mehr unter uns. unmenschliche und verblendete gewalt hat ihn von uns genommen. wir alle spueren den unermesslichen verlust. wir verneigen uns vor dem opfer dieses lebens. tief in unserem inneren fuehlen wir den schmerz seiner familie, und wir moechten seiner tapferen frau, seinen kindern und geschwistern in ihrer trauer zur seite sein. jedem von uns widerfaehrt ein leid. denn detlev rohwedder hatte eine aufgabe uebernommen, die fuer uns alle von zentraler bedeutung ist, und er hat sich ihr mit dem einsatz seines lebens gewidmet. das leid koennen wir nicht mindern. aber unsere achtung vor diesem verantwortungsbewussten und starken mann gebietet uns, das werk nach dem beispiel fortzufuehren, das er uns gegeben hat. sein auftrag galt der einheit deutschlands. er hatte den weg zu einem wirtschaftlichen aufbau in den neuen bundeslaendern voranzugehen. er wusste, dass von seiner arbeit entscheidendes fuer das soziale und menschliche gelingen der vereinigung unter den deutschen abhaengt. es war eine einzigartige verantwortung fuer das gemeinwohl, die er trug. rohwedder hat in seinem leben grosse herausforderungen nie gescheut. seine akademische qualifikation im in- und ausland lud zu einer wissenschaftlichen taetigkeit ein. aber er suchte eine selbstaendige berufliche erfahrung im felde der wirtschaftspruefung, der unternehmensberatung und des internationalen rechts. in noch jungen jahren folgte er dann einem ruf von karl schiller in das bundeswirtschaftsministerium. nach zehnjaehriger bewaehrung als ranghoechster beamter in der wirtschaftspolitik nahm er es inmitten der stahlkrise auf sich, das angeschlagene unternehmen hoesch zu sanieren. mit offenheit und konsequenz, mit haerte und verstaendnis erreichte er unter den sozialpartnern und kommunalpolitikern den "dortmunder konsens". damit fuehrte er seine gesellschaft ueber den berg. er war ganz und gar unternehmer, geleitet von einem weiten wirtschafts- und sozialpolitischen horizont. damit erwarb er sich in der heimischen politik ebenso hohes ansehen wie im bereich der internationalen beziehungen deutschlands. es war kein zufall, dass der praesident der sowjetunion im jahre 1989 nach dortmund zu hoesch und damit zu rohwedder kam. sein besonderes engagement galt stets der deutschlandpolitik. er, der aus thueringen stammte und im rheinland eine zweite heimat gefunden hatte, dachte und handelte schon als staatssekretaer mit einem gesamtdeutschen verstaendnis. er war sich der geschichtlichen verantwortung der deutschen in ost und west fuer die vergangenheit ebenso tief bewusst wie fuer unseren zentralen anteil an der ueberwindung der teilung europas in der zukunft. er wusste, wie sehr es vor allem von der einsicht und kraft der deutschen zu ihrer einigung abhaengt, dass die menschen in europa wieder zusammenfinden, ihren gemeinsamen wurzeln und werten und zielen gemaess. er war bewegt von seinen reisen nach breslau, nach kreisau, nach auschwitz. er wanderte auf den spuren fontanes in der mark brandenburg. er half den menschen in seiner heimatstadt gotha. wenn er mit den vertretern des anderen deutschen staates zu verhandeln hatte, ging er nicht wie manch anderer von einer endgueltigen teilung aus, sondern er arbeitete mit dem ziel, uns schritt fuer schritt einander naeher zu bringen und schliesslich zu vereinen. und wenn er als staatssekretaer regelmaessig die leipziger messe besuchte, dann war es ihm fast noch mehr um die jungen menschen zu tun, die im thomanerchor die gemeinsame deutsche musikkultur in hoher vollendung pflegen, als um den handel auf den staenden. so war er wie kein anderer innerlich eingestimmt und beruflich qualifiziert, als ihn der bundeskanzler im vergangenen jahr eindringlich bat, die treuhandanstalt zu fuehren. rohwedder war verantwortungsbewusst und auch selbstbewusst genug, um sich diese gigantische aufgabe zuzutrauen. der verzicht auf erworbene sicherheiten und annehmlichkeiten fiel ihm seiner natur nach nicht schwer. sein weg vom duesseldorfer wirtschaftspruefer ueber den bonner staatssekretaer und den sanierer von hoesch zum chef der treuhandanstalt zeigt, dass er abwechselnd hoeheres einkommen oder beamtenrechtliche absicherung, prestige oeffentlicher aemter oder den ruhigeren teil einer erfolgreichen unternehmerrolle hinter sich liess, um neue, groessere herausforderungen auf sich zu nehmen. mit der ihm eigenen verbindung von pflichtgefuehl und souveraener geistiger unabhaengigkeit, von harter pragmatischer tagesarbeit und unbegrenzter hingabe ging er ans werk. kaum einer sah von beginn an die schwierigkeiten so deutlich wie rohwedder. ihm war das gewaltige ausmass der notwendigen umstellungen mit ihrem zeitbedarf und ihren tief einschneidenden sozialen wirkungen vollkommen bewusst. um so kraftvoller bemuehte er sich darum, die menschen materiell und seelisch nicht unter die raeder kommen zu lassen. er war ein ueberzeugter vertreter der marktwirtschaft, aber er fuhr mit vehemenz dazwischen, wenn allzu findige privatisierungsabsprachen gegen seine ueberzeugung von oeffentlichem wohl und sozialbindung einer humanen wirtschaftspolitik verstiessen. stets war es eine gesamtdeutsche sozialbindung, auf die es ihm ankam. wahrheitsliebe und kompetenz, nuechternheit und unbedingtes engagement kennzeichneten sein wesen und wirken. er war unfaehig und unwillig, sprueche zu machen. wohllautende leere formeln haetten ihn vielleicht manchmal vor kritik geschuetzt. aber sie waren ihm zuwider, er war fuer sie zu klug und zu stolz. gleichwohl gab es boese angriffe, unter denen er litt. und es traf ihn, dass mancher, der es besser wusste und dazu berufen war, ihn dann allein liess. dennoch blieb er sich immer treu. wo immer man ihm begegnete: schoenfaerberei gab es bei ihm ebensowenig wie schwarzmalerei. als er einmal die treuhandanstalt in washington vorstellte, war die reaktion der zuhoerer dieselbe: wir vertrauen rohwedder, so sagten sie, denn er hat uns durch seine kompetente zuversicht ohne gesundbeterei ueberzeugt. aber ist es denn ein widerspruch, mut zu machen und doch die dinge beim namen zu nennen? gewiss nichtss man kann nur im angesicht der wahrheit wachsen, nicht auf der flucht vor ihr. wenn die einheit gelingen soll, muessen die menschen in ost und west vertrauen gewinnen. und sie vertrauen dem, der sie wirklich achtet. die menschen achten heisst, an ihre kraft glauben, dass sie die wahrheit vertragen. rohwedder wusste es und handelte danach. er verlangte von sich und den anderen, sich mit einer klaren marschroute taeglich von neuem ein stueck durch den berg der probleme vorzuarbeiten. mit dem mut eines winkelried nahm er es auf sich, harte konsequenzen zu ziehen, wo es nicht anders ging, um den menschen dort zu helfen, wo es ihm moeglich war. er stammte aus ost und west zugleich. er glaubte nicht an strukturelle wesensunterschiede unter den deutschen. aber er kannte die massiven materiellen und menschlichen belastungen, die den landsleuten in der ehemaligen ddr aufgebuerdet worden waren. und er spuerte, wie wenig wir noch voneinander wissen, wie duenn die haut noch ist, wie verletzbar viele menschen in ihren erinnerungen, ihrem selbstbewusstsein und selbstvertrauen sind und wie unbedacht hinueber und herueber geredet wird, zumeist in aller unschuld. von ihm waren keine oestlichen botschaften des jammertals zu hoeren, ebensowenig wie geduldspredigten aus dem wohlbehueteten westen. um so leidenschaftlicher setzte er sich dafuer ein, schritt fuer schritt an der herstellung gleicher lebensbedingungen zwischen ost und west zu arbeiten und alle, wirklich alle deutschen aufzurufen, dies als eine nur von ihnen gemeinsam zu bewaeltigende aufgabe zu erkennen. in seinem wesen vollzog sich die vereinigung. darum war er an seinem platz so glaubwuerdig. deshalb ist auch das opfer so unsaeglich schwer, vor dem wir stehen. die schreckliche gewalttat galt einem menschen gerade um seines ueberzeugenden werkes willen. es ist keinem fuehlenden wesen danach zumute, ueber die tiefe verstoerung und betroffenheit hinwegzugehen, die die untat bei uns allen ausloest. wir sind nicht herren unseres schicksals. wir sind in gottes hand. dankbarkeit bewegt uns fuer das leben von detlev rohwedder, es gilt, sie zu beweisen und zu bewahren. uns ist heute deutlich bewusst, worum es ihm ging. er lebte und arbeitete fuer das, wonach wir streben. sein opfer ernst zu nehmen, heisst unsere ganze kraft zusammenzunehmen, um fester und unbeirrbarer als zuvor den weg weiterzugehen, auf dem wir ihn verloren haben. sein vermaechtnis bedeutet, in dieser stunde herz und verstand ganz und gar fuereinander zu oeffnen.

[… gekürzt: Abschnitt über die innere Unruhe auf dem Weg zur Einheit, den Wettbewerb der Parteien und das Beispiel Leuna-Merseburg-Halle …]

detlev rohwedder hat an unserer grossen aufgabe fuehrend mitgewirkt, frei von illusionen und ohne zu verzagen. er kannte die menschen. er wusste, dass sie nichts geschenkt haben, sondern hand anlegen wollen. um ihnen zu helfen, arbeitete er an der verbindung von marktwirtschaftlicher leistungsfaehigkeit und sozialer verantwortung. in zukunft wird uns bei unseren worten und taten der gedanke an sein leben und wirken nicht mehr loslassen. aus seinem letzten brief an seine mitarbeiter zur oesterlichen besinnung moechte ich zwei saetze zitieren, in denen es heisst: "die treuhandanstalt ist verpflichtet, unternehmerisch zu handeln - aber nicht im eigeninteresse. ihre aufgabe ist dienstleistung fuer das ganze volk." mit diesen einfachen und klaren worten hat er uns zugleich das leitmotiv fuer seine eigene arbeit gegeben. detlev rohwedder hat wahrhaft dem volk gedient. um unser ganzes volk hat er sich verdient gemacht. Beitrag teilen per E-Mail teilen, abschied von detlev karsten rohwedder - ansprache des bundespraesidenten beim staatsakt in berlin per Facebook teilen, abschied von detlev karsten rohwedder - ansprache des bundespraesidenten beim staatsakt in berlin per Threema teilen, abschied von detlev karsten rohwedder - ansprache des bundespraesidenten beim staatsakt in berlin Beitrag teilen E-Mail per E-Mail teilen, abschied von detlev karsten rohwedder - ansprache des bundespraesidenten beim staatsakt in berlin Facebook per Facebook teilen, abschied von detlev karsten rohwedder - ansprache des bundespraesidenten beim staatsakt in berlin Threema per Threema teilen, abschied von detlev karsten rohwedder - ansprache des bundespraesidenten beim staatsakt in berlin WhatsApp per Whatsapp teilen, abschied von detlev karsten rohwedder - ansprache des bundespraesidenten beim staatsakt in berlin X per X teilen, abschied von detlev karsten rohwedder - ansprache des bundespraesidenten beim staatsakt in berlin Link kopieren Bundesregierung | Startseite Service Newsletter und Abos Bulletin abschied von detlev karsten rohwedder - ansprache des bundespraesidenten beim staatsakt in berlin Folgen Sie der Bundesregierung: Zur Facebook-Seite der Bundesregierung Zum Instagram-Account der Bundesregierung Zum WhatsApp-Kanal der Bundesregierung Zum X-Kanal des Regierungssprechers Zum Mastodon-Kanal der Bundesregierung Zum YouTube-Kanal der Bundesregierung Newsletter-Anmeldung der Bundesregierung Kontakt Erklärung zur Barrierefreiheit Barriere melden Gebärdensprache Leichte Sprache Navigations-Hinweise English Français © 2026 Presse- und Informationsamt der Bundesregierung Impressum Übersicht Datenschutzerklärung Datenschutzeinstellungen Nach oben$ft$
WHERE id = 'rohwedder' AND full_text = '';
UPDATE public.tresor_entries SET full_text = $ft$[Deutscher Bundestag, Drucksache 15/1530 vom 11. September 2003: Sechster Tätigkeitsbericht der Bundesbeauftragten für die Stasi-Unterlagen, Anhang C 11 „Die ‚Rosenholz‘-Unterlagen“, vollständig. Seitenköpfe entfernt]

Die „Rosenholz“-Unterlagen Historische Entwicklung Bei den unter dem Begriff „Rosenholz“ bekannt gewordenen Unterlagen handelt es sich um mikroverfilmte Karteien der Hauptverwaltung Aufklärung (HV A). Diese Verfilmungen wurden 1988 durch das MfS im Rahmen der Mobilmachungsbereitschaft angelegt. Sie gelangten 1989/90 auf nicht bekanntem Weg in die USA.
Die amerikanische Administration ermöglichte im Jahr 1993 Mitarbeitern des Bundesamtes für Verfassungsschutz (BfV), Einblick in diese mikroverfilmten Karteikarten der HV A zu nehmen. Auf diesem Weg sollten die deutschen Behörden in die Lage versetzt werden, Spione zu enttarnen und ggf. unter Anklage zu stellen. Diese Aktion des Bundesamtes für Verfassungsschutz lief damals unter dem Codewort „Rosenholz“. Inzwischen wird die Bezeichnung auch als Name für die Unterlagen selbst benutzt.
Im Einzelnen handelt es sich um die Personenkartei F 16 und die Vorgangskartei F 22 der HV A. Außerdem gehören zu den Unterlagen auch mikroverfilmte Statistikbögen, die einen Überblick über die Quellenlage (Inoffizielle Mitarbeiter und Kontaktpersonen) der HV A im Dezember 1988 geben.
Über die Rückführung der Unterlagen verhandelte die Bundesregierung mehrere Jahre lang mit den zuständigen Stellen in den USA. Die Bemühungen waren im I. Quartal 2000 erfolgreich. Eine erste CD-ROM mit etwa 1 800 Datensätzen wurde an das Bundeskanzleramt übergeben. Zu diesem Zeitpunkt waren weder die genaue Art der übergebenen Unterlagen noch die Frage geklärt, in welchem rechtlichen Rahmen ihre Nutzung möglich wäre.
Eine gemeinsame Arbeitsgruppe von Vertretern des Bundesministeriums des Innern (BMI), des Bundesamtes für Verfassungsschutz und der Bundesbeauftragten wurde gebildet. Ihr Ziel war es zum einen, die technischen und personellen Rahmenbedingungen zur Auswertung der CD-ROM zu schaffen. Zum anderen sollte sie die ersten übergebenen Datenträger sichten, bewerten und Wege aufzeigen, wie bei der Erschließung und Nutzung auch die Sicherheitsinteressen der Bundesrepublik Deutschland berücksichtigt werden können. Unabhängig von der rechtlichen Bewertung der Unterlagen entschied das BMI, dass die BStU alleinige Nutzerin der zum Lesen und Auswerten der CD-ROM notwendigen Software-Lizenz sein sollte. So ist gewährleistet, dass die gesetzlichen Regelungen des StUG nicht umgangen werden können.
Im Sommer 2000 wurde die notwendige Software von einer amerikanischen Firma bei der BStU installiert. Damit waren die technischen Voraussetzungen gegeben, die bis dahin vorliegenden drei CD-ROM durch die Arbeitsgruppe zu prüfen. Um auch strafrechtliche Aspekte berücksichtigen zu können, wurde der Generalbundesanwalt einbezogen. Über das Ergebnis der Prüfung informierte das BMI die Öffentlichkeit am 20. September 2000 durch eine Presseerklärung: „Als Ergebnis [der Arbeitsgruppe] wurde einvernehmlich festgestellt, dass es sich bei den Inhalten der Datenträger um sonstige Duplikate von Stasi-Unterlagen handelt, deren weitere Behandlung in die Zuständigkeit des BStU fällt. Der BStU wird dabei im Rahmen seines gesetzlichen Auftrages den Sicherheitsinteressen der Bundesrepublik Deutschland, insbesondere der Aufgabenstellung des BfV und des GBA, Rechnung tragen“ (Auszug).
Die Rückgabe der Unterlagen an die BStU erfolgte zunächst als „geheime Verschlusssache“. Ende Juni 2003 wurde diese Einstufung aufgehoben.
Die Besonderheiten der HVA-Registrierung Es ist wichtig zu wissen, dass sich das Registrierungssystem der HV A von dem der anderen Diensteinheiten des MfS unterschied. Die Identität eines Inoffiziellen Mitarbeiters ist im Normalfall mit zwei Karteikarten, der F 16 und der dazugehörigen F 22, zu entschlüsseln. Bei der HV A wurden dagegen unter einem Decknamen bzw. einer Registriernummer oftmals mehrere Personen erfasst: sowohl der eigentliche IM als auch Personen aus seinem Umfeld, zum Beispiel Freunde, Familienangehörige oder Kollegen. Da der IM bei der Erfassung von mehreren Personen unter der gleichen Registriernummer nicht zu identifizieren ist, werden weitere Angaben benötigt. Diese enthält der so genannte Statistikbogen, aus dem beispielsweise Angaben zum Geburtsjahr des IM, zum Geschlecht, zur Nationalität, zum Beruf und zum Zeitpunkt der Werbung hervorgehen.
Stand der Übergabe Der BStU liegen 381 CD-ROM mit rund 290 000 Datensätzen der Personenkartei F 16 und etwa 57 400 Datensätzen der Vorgangskartei F 22 der HV A sowie 2 000 Datensätzen der Statistikbögen vor. Die Rückführung ist noch nicht abschließend protokolliert.
Die Datensätze teilen sich zum einen in eine Bilddatei, die die eigentliche Karteikarte bzw. den Statistikbogen in rückkopierter Form abbildet und zum anderen in eine für die Recherche in diesen Karteien entwickelte Datenbank mit entsprechender Suchmaske (Recherchedatei).
Beschreibung der Dateien a) Bilddatei Die auf CD-ROM vorliegenden Bilddateien geben die Karteien in der Form wieder, wie sie auch bei einer Rückkopierung des Mikrofilms entstehen würde. Die Bildschirmabbildung bzw. der Computerausdruck der Karteien entspricht damit den in anderen Beständen der BStU vorhandenen und ist mit diesen vergleichbar. Durch die digitalisierte Darstellung können die Abbildungen im Detail technisch verbessert und Mängel der Mikroverfilmung teilweise ausgeglichen werden. Mit dieser bildlichen Darstellung kann die BStU wie mit allen anderen bei ihr vorhandenen Findhilfsmitteln arbeiten.
F 16 In der Kartei F 16 sind alle Personen registriert, die für den Staatssicherheitsdienst – hier also für die HV A – von Interesse waren, sei es als Inoffizieller Mitarbeiter, als Zielperson oder aus anderen Gründen. Sie ist also keine Agentenkartei der HV A. Verzeichnet sind neben den Personalien nur die Registriernummer und die den Vorgang anlegende Diensteinheit sowie der vorgangsführende Mitarbeiter, nicht aber der Grund der Registrierung.
F 22 Die Vorgangskartei F 22 der HV A enthält weitere, detailliertere Daten als im Allgemeinen eine F 22 der Abteilung XII des MfS, indem sie Angaben der F 22 und der sonst verwendeten Decknamenkartei F 77 vereinigt. So weist eine F 22 der HV A auch die Vorgangsarten, Aktenarten und zu den einzelnen Aktenteilen bereitgestellten Bände sowie Teilarchivierungen in der HV A aus.
Soweit sich die Archivierung auf das Archiv der HV A bezieht, sind diese Akten durch die Selbstauflösung der HV A 1990 vernichtet worden. Wurden die archivierten Unterlagen allerdings an andere Diensteinheiten abgegeben, besteht die Chance, sie in den Archiven des MfS aufzufinden.
Statistikbögen Die Identifizierung eines Agenten ist, wie oben beschrieben, am ehesten mit den so genannten Statistikbögen möglich, die eine Art Mobilisierungskartei der HV A darstellen. Die HV A fasste hier die Agentenvorgänge aus der F 22 unter dem Gesichtspunkt zusammen, ob sie in Spannungs- oder Kriegsfällen fortgeführt werden sollten.
b) Recherchedatei Die Recherchedatei wurde von amerikanischer Seite aufgrund der Angaben auf den Karteikarten selbst erstellt. Bereits erste Sichtungen im Herbst 2000 ergaben, dass die in der Recherchedatei erfassten Angaben in vielen Fällen nicht mit den Daten der dazugehörigen Karteikarte aus der Bilddatei übereinstimmen (z. B. falsche Namensschreibweisen, Verwechslungen von Geburtsnamen mit Vornamen, unkorrekte Bezeichnung von Diensteinheiten und keine Eingabe von Umlauten und „ß“ durch die Verwendung von Tastaturen für den englischsprachigen Raum).
Bei entsprechender Nachbearbeitung ermöglicht die Recherchedatei eine schnelle Suche in den Unterlagen und damit auch einen schnellen Zugriff auf einzelne Karteikarten. Gleichzeitig unterstützt sie eine statistische Auswertung.
Erfahrungen beim Umgang mit der Datenbank und Entwicklung der BStU-Datenbank „Rosenholz“ a) Archivische Erschließung Wie oben beschrieben stimmen die von der amerikanischen Seite in der Recherchedatei erfassten Angaben nur bedingt mit den Daten der dazugehörigen Karteikarte aus der Bilddatei überein. Die Eingabe von korrekten Daten in die Recherchedatei wird zusätzlich dadurch erschwert, dass bis zu 30 Prozent der mikroverfilmten Karteikarten schlecht lesbar sind, was offensichtlich auf technische Mängel bei der Verfilmung zurückzuführen ist. Deshalb sind umfangreiche Abgleiche mit anderen bei der BStU vorhandenen Karteien und Dokumenten notwendig.
Daneben ergaben sich im Laufe der Zeit technische Schwierigkeiten, die das Erstellen eines neuen Datenbankverfahrens mit dem INFORMIX-System notwendig machten. In dieses neue Verfahren wurden zusätzlich die bei der BStU üblichen Erfassungskriterien integriert. Damit ist es mit den bei der BStU genutzten anderen Datenbanken kompatibel.
Bis zur Aufhebung des Geheimhaltungsgrades war aufgrund der personellen und organisatorischen Anforderungen zum Umgang mit Verschlusssachen nur eine sehr geringe Anzahl von Mitarbeiterinnen und Mitarbeitern für die Korrekturarbeiten einsetzbar. Seit der Aufhebung des Geheimhaltungsgrades Ende Juni 2003 hat die BStU umfangreiche technische und personelle Voraussetzungen geschaffen, damit der Abgleich der Daten sehr viel schneller erfolgt als bisher.
Dennoch wird die endgültige Korrektur der Daten aufgrund ihrer Menge einige Monate dauern. Obwohl die Nutzung der Daten in Einzelfällen auch schon vor Beendigung dieser Arbeiten möglich sein wird, ist eine regelmäßige und vollständige Nutzung für die Aufarbeitung der HVA-Tätigkeit erst nach Abschluss des Datenabgleichs möglich.
Bei nur punktueller Nutzung der Information kann es aufgrund der geschilderten Besonderheiten der HVA-Erfassungen leicht zu Fehlinterpretationen kommen. Da die BStU nach dem Stasi-Unterlagen-Gesetz den Einzelnen davor zu schützen hat, dass er durch den Umgang mit den vom Staatssicherheitsdienst gespeicherten Informationen in seinem Persönlichkeitsrecht beeinträchtigt wird, können Anträge, die im Wesentlichen auf die Verwendung der „Rosenholz“-Daten zielen, bis zum Abschluss des Datenabgleichs nur teilweise bearbeitet werden.
In Zukunft werden die Karteien der HV A, wie schon die gleichartigen Karteiüberlieferungen der F 16 und F 22, bei jeder Recherche automatisch abgefragt werden. Ob und inwieweit die dabei aufgefundenen Informationen herausgabefähig sind, richtet sich dann nach den Bestimmungen des Stasi-Unterlagen-Gesetzes für die einzelnen Verwendungszwecke.
b) Erste Erkenntnisse zur Westarbeit der HV A Nach ersten Recherchen in den „Rosenholz“-Karteien und Vergleichen mit überlieferten Teilstatistiken und Angaben in den SIRA-Datenbanken (SIRA: „System Information und Recherche der Aufklärung“ – siehe auch Anhang C 9) ist die BStU zu einem vorläufigen Forschungsstand gelangt, der auf die drei am häufigsten gestellten Fragen eine Antwort zulässt:
1. Wie viele West-IM führte das MfS zuletzt in der Bundesrepublik? In der Summe wird von etwa 3 000 bis 3 500 Bundesbürgern und Westberlinern ausgegangen, die zuletzt für das MfS als Inoffizielle Mitarbeiter tätig waren. Davon wurden relativ sicher 1 550 von der Hauptverwaltung Aufklärung geführt und weitere geschätzte 2 000 von Abwehrdiensteinheiten des MfS.
2. Wie viele West-IM führte das MfS von 1950 bis 1989 in der Bundesrepublik? Eine verlässliche Angabe erscheint gegenwärtig nicht möglich. Mit Blick auf Arbeitsdauer und Abbruchquoten der Inoffiziellen Mitarbeiter wird deren Mindestanzahl auf etwa 12 000 Bundesbürger und Westberliner veranschlagt. Diese dürften sich zu etwa gleichen Teilen auf die HV A und auf die Abwehrdiensteinheiten des MfS verteilen.
3. Wie viele DDR-IM führte die HV A? Zuletzt dürften mindestens etwa 10 000 Bürger der DDR inoffiziell für die HV A gearbeitet haben. Davon hatten etwa 900 den Status eines so genannten Gesellschaftlichen Mitarbeiters für Sicherheit (GMS), etwa 5 000 stellten ihre Adresse, ihre Wohnung oder ihr Telefon für konspirative Zwecke zur Verfügung und mindestens 4 000 dienten der HV A als Kuriere, Instrukteure, Werber etc. Eine Gesamtzahl für die DDR-Geschichte ist gegenwärtig nicht annähernd schätzbar.
In zahlreichen Spionageprozessen und Ermittlungsverfahren, die in den 90er-Jahren stattfanden, wurden vom Generalbundesanwalt Erkenntnisse aus den „Rosenholz“-Unterlagen verwendet. Daher ist aktuell mit strafrechtlichen Konsequenzen kaum noch zu rechnen (siehe dazu auch Joachim Lampe: Juristische Aufarbeitung von Westspionage; Herausgeber BStU, Reihe BF informiert, Berlin 1999).
Weitere Erkenntnisse über das Netz der Westarbeit des MfS und ihre Ziele und Methoden sind zu erwarten.$ft$
WHERE id = 'rosenholz' AND full_text = '';
UPDATE public.tresor_entries SET full_text = $ft$[U.S. General Accounting Office (heute Government Accountability Office), Bericht GAO/NSIAD-95-187 an den Abgeordneten Steven H. Schiff, 28. Juli 1995: „Government Records – Results of a Search for Records Concerning the 1947 Crash Near Roswell, New Mexico“. Schreiben ohne den Abschnitt zu Flugunfällen und zu Umfang und Methode, ohne Anhänge]

B-262046

July 28, 1995 The Honorable Steven H. Schiff House of Representatives Dear Mr. Schiff:

On July 8, 1947, the Roswell Army Air Field (RAAF) public information office in Roswell, New Mexico, reported the crash and recovery of a "flying disc." Army Air Forces personnel from the RAAF's 509th Bomb Group were credited with the recovery. The following day, the press reported that the Commanding General of the U.S. Eighth Air Force, Fort Worth, Texas, announced that RAAF personnel had recovered a crashed radar-tracking (weather) balloon, not a "flying disc." After nearly 50 years, speculation continues on what crashed at Roswell. Some observers believe that the object was of extraterrestrial origin. In the July 1994 Report of Air Force Research Regarding the Roswell Incident, the Air Force did not dispute that something happened near Roswell, but reported that the most likely source of the wreckage was from a balloon-launched classified government project designed to determine the state of Soviet nuclear weapons research. The debate on what crashed at Roswell continues.

Concerned that the Department of Defense (DOD) may not have provided you with all available information on the crash, you asked us to determine the requirements for reporting air accidents similar to the crash near Roswell and identify any government records concerning the Roswell crash.

We conducted an extensive search for government records related to the crash near Roswell. We examined a wide range of classified and unclassified documents dating from July 1947 through the 1950s.

These records came from numerous organizations in New Mexico and elsewhere throughout DOD as well as the Federal Bureau of Investigation (FBI), the Central Intelligence Agency (CIA), and the National Security Council. The full scope and methodology of our work are detailed at the end of this report.

RESULTS IN BRIEF

In 1947, Army regulations required that air accident reports be maintained permanently. We identified four air accidents reported by the Army Air Forces in New Mexico during July 1947. All of the accidents involved military aircraft and occurred after July 8, 1947--the date the RAAF public information office first reported the crash and recovery of a "flying disc" near Roswell. The Navy reported no air accidents in New Mexico during July 1947. Air Force officials told us that according to record- keeping requirements in effect during July 1947, there was no requirement to prepare a report on the crash of a weather balloon.

In our search for records concerning the Roswell crash, we learned that some government records covering RAAF activities had been destroyed and others had not. For example, RAAF administrative records (from Mar. 1945 through Dec. 1949) and RAAF outgoing messages (from Oct. 1946 through Dec. 1949) were destroyed. The document disposition form does not indicate what organization or person destroyed the records and when or under what authority the records were destroyed.

Our search for government records concerning the Roswell crash yielded two records originating in 1947--a July 1947 history report by the combined 509th Bomb Group and RAAF and an FBI teletype message dated July 8, 1947. The 509th- RAAF report noted the recovery of a "flying disc" that was later determined by military officials to be a radar- tracking balloon. The FBI message stated that the military had reported that an object resembling a high-altitude weather balloon with a radar reflector had been recovered near Roswell.

The other government records we reviewed, including those previously withheld from the public because of security classification, and the Air Force's analysis of unidentified flying object 1 sightings from 1946 to 1953 (Project Blue Book Special Report No. 14), did not mention the crash or the recovery of an airborne object near Roswell in July 1947. Similarly, executive branch agencies' responses to our letters of inquiry produced no other government records on the Roswell crash.

1 According to Air Force regulation, an unidentified flying object

is an airborne object that by performance, aerodynamic characteristics, or unusual features, does not conform to known aircraft or missiles, or does not correspond to Air Force definitions of familiar or known objects or unidentified aircraft.

[… Abschnitt „Reporting Air Accidents“ (vier Flugunfälle im Juli 1947 in New Mexico, alle nach dem 8. Juli) hier gekürzt …]

SEARCH FOR RECORDS

In searching for government records on the Roswell crash, we were particularly interested in identifying and reviewing records of military units assigned to RAAF in 1947--to include the 509th Bomb Group, the 1st Air Transport Unit, the 427th Army Air Force Base Unit, and the 1395th Military Police Company (Aviation).

Document disposition forms obtained from the National Personnel Records Center in St. Louis, Missouri, indicate that in 1953, the Walker Air Force Base (formerly RAAF) records officer transferred to the Army's Kansas City records depository the histories of units stationed at Walker Air Force Base. These histories included the 509th Bomb Group and RAAF for February 1947 through October 1947; the 1st Air Transport Unit for July 1946 through June 1947; and the 427th Army Air Force Base Unit for January 1946 to February 1947. We could not locate any documentation indicating that records of the 1395th Military Police Company (Aviation) were ever retired to the National Personnel Records Center or its predecessor depositories.

The July 1947 history for the 509th Bomb Group and RAAF stated that the RAAF public information office "was kept quite busy . . .

answering inquiries on the 'flying disc,' which was reported to be in [the] possession of the 509th Bomb Group. The object turned out to be a radar tracking balloon." By his signature, the RAAF's commanding officer certified that the report represented a complete and accurate account of RAAF activities in July 1947. (Excerpts from the report are contained in app. I.)

In addition to unit history reports, we also searched for other government records on the Roswell crash. In this regard, the Chief Archivist for the National Personnel Records Center provided us with documentation indicating that (1) RAAF records such as finance and accounting, supplies, buildings and grounds, and other general administrative matters from March 1945 through December 1949 and (2)

RAAF outgoing messages from October 1946 through December 1949 were destroyed. According to this official, the document disposition form did not properly indicate the authority under which the disposal action was taken. The Center's Chief Archivist stated that from his personal experience, many of the Air Force organizational records covering this time period were destroyed without entering a citation for the governing disposition authority. Our review of records control forms showing the destruction of other records--including outgoing RAAF messages for 1950--supports the Chief Archivist's viewpoint.

During our review of records at FBI headquarters, we found a July 8, 1947, teletype message from the FBI office in Dallas, Texas, to FBI headquarters and the FBI office in Cincinnati, Ohio. An FBI spokesperson confirmed the authenticity of the message.

According to the message, an Eighth Air Force headquarters official had telephonically informed the FBI's Dallas office of the recovery near Roswell of a hexagonal-shaped disc suspended from a large balloon by cable. The message further stated that the disc and balloon were being sent to Wright Field (now Wright-Patterson Air Force Base, Ohio) for examination. According to the Eighth Air Force official, the recovered object resembled a high-altitude weather balloon with a radar reflector. The message stated that no further investigation by the FBI was being conducted. (A copy of the teletype message appears in app. II.)

To follow up on the July 8th message, we reviewed microfilm abstracts of the FBI Dallas and Cincinnati office activities for July 1947. An abstract prepared by the FBI Dallas office on July 12, 1947, summarized the particulars of the July 8th message. There was no mention in the Cincinnati office abstracts of the crash or recovery of an airborne object near Roswell.

Because the FBI message reported that debris from the Roswell crash was being transported to Wright Field for examination, we attempted to determine whether military regulations existed for handling such debris. We were unable to locate any applicable regulation. As a final step, we reviewed Air Materiel Command (Wright Field) records from 1947 to 1950 for evidence of command personnel involvement in this matter. We found no records mentioning the Roswell crash or the examination by Air Materiel Command personnel of any debris recovered from the crash.

QUERIES TO FEDERAL AGENCIES REGARDING RECORDS ON THE CRASH

We sent letters to several federal agencies asking for any government records they might have concerning the Roswell crash. In this regard, we contacted DOD, the National Security Council, the White House Office of Science and Technology Policy, the CIA, the FBI, and the Department of Energy.

The National Security Council, the White House Office of Science and Technology Policy, and the Department of Energy responded that they had no government records relating to the Roswell crash. (Copies of their responses appear in app. III, IV, and V.) The FBI, DOD, and the CIA provided the following information.

FEDERAL BUREAU OF INVESTIGATION

The FBI informed us that all FBI data regarding the crash near Roswell had been processed under Freedom of Information Act (FOIA)

requests previously received by the Bureau. We reviewed the FBI's FOIA material and identified the July 8, 1947, FBI teletype message discussing the recovery near Roswell of a high-altitude weather balloon with a radar reflector.

(A copy of the FBI's response appears in app. VI.)

DEPARTMENT OF DEFENSE

DOD informed us that the U.S. Air Force report of July 1994, entitled Report of Air Force Research Regarding the Roswell Incident, represents the extent of DOD records or information concerning the Roswell crash. The Air Force report concluded that there was no dispute that something happened near Roswell in July 1947 and that all available official materials indicated the most likely source of the wreckage recovered was one of the project MOGUL balloon trains.

At the time of the Roswell crash, project MOGUL was a highly classified U.S. effort to determine the state of Soviet nuclear weapons research using balloons that carried radar reflectors and acoustic sensors. (A copy of DOD's response appears in app. VII.)

CENTRAL INTELLIGENCE AGENCY

In March 1995, the CIA's Executive Director responded to our letter of inquiry by stating that earlier searches by the CIA for records on unidentified flying objects produced no information pertaining to the Roswell crash. The Executive Director added, however, that it was unclear whether the CIA had ever conducted a search for records specifically relating to Roswell. In the absence of such assurance, the Executive Director instructed CIA personnel to conduct a comprehensive records search for information relating to Roswell. On May 30, 1995, the CIA's Executive Director informed us that a search against the term "Roswell, New Mexico," in all CIA databases produced no CIA documents related to the crash. (A copy of CIA's response appears in app. VIII.)

AGENCY COMMENTS

A draft of this report was provided to DOD for comment. DOD offered no comments or suggested changes to the report. The Chief Archivist, National Personnel Records Center offered several comments clarifying matters dealing with records management. These comments have been incorporated into the final report where appropriate.

The CIA, the Department of Energy, the FBI, the National Security Council, and the White House Office of Science and Technology Policy also received excerpts from the report discussing the activities of their respective agencies. They had no substantive comments and made no suggested changes to the report.$ft$
WHERE id = 'roswell' AND full_text = '';
UPDATE public.tresor_entries SET full_text = $ft$[Aus: „Der Prozeß gegen die Attentäter von Sarajevo“, nach dem amtlichen Stenogramm der Gerichtsverhandlung, herausgegeben von Professor Pharos (Pseudonym des Jesuiten Anton Puntigam), Berlin 1918. Auszug 1: das Verhör des Gabriel Princip am 12. Oktober 1914, Anfang bis zum Grenzübertritt; Auszug 2: der Urteilsspruch vom 28. Oktober 1914. Klammerzusätze zum Verhalten stammen vom Herausgeber. Rechtschreibung von 1918, offensichtliche Lesefehler der Digitalisierung berichtigt.]

Präs.: Sie sind Gabriel Princip. Fühlen Sie sich schuldig?

Princ.: Ich bin kein Verbrecher, denn ich habe einen Übeltäter beseitigt. (Bewegung im Saal.)

Präs.: Und die Herzogin?

Princ.: Sie wollte ich nicht treffen.

Präs.: Also halten Sie sich nicht für schuldig?

Princ.: Nein.

Präs.: Welche Schulen haben Sie besucht?

Princ.: Ich besuchte drei Klassen Handelsschule, dann legte ich die Prüfung für die vierte Gymnasialklasse ab und trat aufs Gymnasium in Tuzla über. Von dort kam ich hierher. Hier war ich einen Monat lang krank, und danach ging ich nach Belgrad. Ich wollte in Belgrad als Privatist die Prüfung für die fünfte Klasse machen, was ich auch tat.

Präs.: Warum gingen Sie nach Belgrad?

Princ.: Das ist meine Sache.

Präs.: Hatten Sie Mittel, um in Belgrad zu leben?

Princ.: Ich hatte auch hier keine Mittel. Ich lebte auf Schulden. Ich führte überhaupt ein sehr elendes Dasein. (Er spricht kalt.) In Belgrad vollendete ich die fünfte, sechste, siebente Klasse, dann kam ich hierher und vollbrachte das Attentat. (Bewegung im Saale.) (Er spricht mit rohem Zynismus und erkünstelter Kaltblütigkeit.)

Präs.: Also das Attentat vollbringen und nichts weiter? In welchem Jahr gingen Sie nach Belgrad?

Princ.: Im Jahre 1912, im Mai.

Präs.: Waren Sie bei den Komitatschis?

Princ.: Ja, bei der »Narodna obrana«. Daselbst ließ ich mich durch den nun verstorbenen Sekretär Vasić in die »Narodna obrana« aufnehmen. Ich begab mich an die türkische Grenze und machte da die Übungen mit. Als es jedoch galt, die Grenze zu überschreiten, schickten sie mich fort, da ich zu schwach war.

[… Fragen zu Schulbesuch und Aufenthalten in Belgrad und Hadžići hier gekürzt …]

Präs.: Welcher politischen Gesinnung gehörten Sie an?

Princ.: Ich war Nationalist. Ich trachtete die Südslawen (Jugoslovenen) zu befreien; denn ich bin Südslawe (Jugoslave).

Präs.: Wie wollten Sie das anstellen?

Princ. (kalt): Durch Einschüchterung. Von oben!

Präs.: Im März waren Sie in Belgrad und studierten für die Prüfung. Welche Kaffeeschänken besuchten Sie?

Princ.: Den »Eichelkranz« und die übrigen.

Präs.: Trafen Sie daselbst Bosnier?

Princ.: Ja.

Präs.: Welche politische Gesinnung hatten diese Bosnier?

Princ.: Sie waren Nationalisten.

Präs.: So wie Sie?

Princ.: Nicht wie ich; denn jeder führt seine Ideen nach seiner Manier durch. Was jedoch Serbien anlangt, so ist es seine Pflicht, uns zu befreien, wie Italien die Seinen befreite.

Präs.: Wann haben Sie das erstemal erfahren, daß der Thronfolger nach Bosnien kommen werde?

Princ.: Im Monat März aus irgendeiner deutschen Zeitung.

Präs.: Ist es Ihnen damals schon in den Sinn gekommen, das Attentat zu vollbringen?

Princ.: Ja.

Präs.: Wann sprachen Sie mit Čabrinović vom Attentate? Nach dieser Nachricht?

Princ.: Wir dachten bereits daran, ein Attentat auszuführen, und zwar speziell am Thronfolger. Deshalb wollten wir uns an die »Narodna obrana« wenden; allein wir sahen ein, wir würden dort nicht die Mittel dazu erhalten, weil wir dort nicht bekannt sind. Daraufhin bemühte ich mich, jemanden zu finden, an den ich mich bezüglich der Mittel oder des Geldes wenden könnte. Da machte mich Gjulaga Bukovac auf Ciganović aufmerksam. Er hatte mit ihm gesprochen und im Gespräche erwähnt, er könne mir trauen. Dem Ciganović sagte ich, er solle uns Bomben geben, die Revolver würden wir uns selbst verschaffen. Ich sagte ihm auch, zu welchem Zweck. Er versprach, uns sofort die Bomben zu geben. Ich sagte ihm ausdrücklich, daß wir sie beim Attentat auf den Thronfolger verwenden wollten.

Präs.: Warum wollten Sie dies Attentat ausführen?

Princ.: Nach meiner Ansicht müßte jeder Serbe, Kroate und Slowene auf die Monarchie böse sein.

Präs.: Haben Sie früher jemals mit Ciganović darüber gesprochen, daß Sie das Attentat ausführen wollten, oder daß Sie eine Neigung dazu hätten?

Princ.: Nein, aber ich sprach mit ihm über die Verhältnisse der Monarchie. Mit ihm war ich nicht so vertraut. Ciganović sagte mir nach einiger Zeit, er werde mir Bomben geben. Da aber Bomben eine unsichere Waffe sind, denn sie explodieren erst nach einigen Sekunden, sagte ich ihm, wir brauchten auch Revolver. In Anbetracht unserer Armut bat ich ihn, wenn irgendwie möglich, uns diese zu verschaffen. Wie es dann später weiterging, weiß ich nicht.

Präs.: Was hatte Ciganović mit Tankosić zu tun?

Princ.: Das weiß nicht. Indes gab er uns die Revolver.

Präs.: Wie ging es mit Grabež und Ciganović?

Princ.: Ich weiß es nicht. Grabež sagte mir, er sei bei Tankosić gewesen, derselbe habe auf ihn persönlich einen üblen Eindruck gemacht.

Präs.: Zu welchem Zwecke ging Grabež zu Tankosić?

Princ.: Damit er uns sehe und prüfte, ob wir tauglich seien.

Präs.: Wie dachte Grabež über die ganze Sache?

Princ.: Nachdem er nach Belgrad gekommen, nahm auch er dieselben Grundsätze an.

Präs.: Also ist es genug, nach Belgrad zu kommen, um alsbald von denselben Ideen eingenommen zu werden wie Sie?

Princ. (schweigt).

Präs.: Hatten Sie früher jemals Bomben in der Hand?

Princ.: Ja, in Prokuplje.

Präs.: Haben Sie jemals mit einem Gewehr geschossen?

Princ.: Ja, in Prokuplje und in Topčider.

Präs.: Wer hat Sie nach Topčider geführt?

Princ.: Ciganović.

Präs.: War auch Grabež in Topčider?

Princ.: Ja.

Präs.: Und Ciganović?

Princ.: Nein.

Präs.: Haben Sie Geld bekommen?

Princ.: Ja, 150 Dinar von Ciganović.

Präs.: Wie gingen Sie über die Grenze nach Bosnien?

Princ.: Ciganović sagte uns, er wisse den Weg nicht, aber er werde uns an den Hauptmann Popović weisen. Er gab uns ein kleinen Zettel mit zwei Anfangsbuchstaben, ich glaube N. C.

Präs.: War dieser Zettel in einem Kuvert eingeschlossen oder offen?

Princ.: Offen. Ich steckte ihn in die Tasche.

Präs.: Was geschah nach eurer Ankunft in Šabac?

Princ.: Wir suchten den Major auf. Er sagte uns, wir könnten auch über Klenak gehen. Ich bemerkte jedoch, das sei unsicher. Ich sagte ihm auch die Gründe, warum es unsicher sei. Beim Abschied gab er uns seine Karte, damit wir auf der Eisenbahn Nachlaß bekämen. Auch übergab er uns einen Brief für den Grenzhauptmann in Loznica. Wir übernachteten dort und begaben uns Dienstag auf die Bahn, wo wir die Ermäßigung für die Fahrt erhielten. Der Major hatte uns auch einen Passierschein mitgegeben.

Präs.: Lautete dieser Passierschein auf Ihren Namen oder auf einen fremden?

Princ.: Er lautet auf Finanzer.

Präs.: Haben Sie bei Ihrer Ankunft in Loznica dem Grenzhauptmann den Brief vom Major gezeigt?

Princ.: Ja. Er fragte uns: »Wo geht ihr hin?« Wir antworteten: Wir gehen nach Bosnien. Er rief hierauf die Finanzwache ans Telephon und sagte uns, wir sollten morgen kommen.

Präs.: Und was war’s weiter mit Čabrinović?

Princ.: Wir waren beieinander bis Loznica. Am andern Tag kamen drei Finanzer und sagten uns, wir dürften bei ihnen nicht die Grenze überschreiten. Einer sagte uns jedoch, bei ihm könnten wir es tun. In einem Gasthofe entschieden wir, Grabež solle den Passierschein des Čabrinović nehmen und mit mir gehen, Čabrinović aber mit dem des Grabež; denn sie sehen sich ähnlich.

Präs.: Haben Sie sich vorher mit Čabrinović entzweit?

Princ.: Ja, aber nicht ernst. Es war das ein kameradschaftlicher Streit. Čabrinović ging gegen Zvornik, wir aber gegen Lješnica zu und kamen auf die Insel Isaković.

Präs.: Sind Sie auf der Insel in eine Hütte gekommen?

Princ.: Ja, in die Hütte eines Bauern. Dahin kam auch ein gewisser Mišetić, welcher sich uns antrug, uns einen Wagen zu verschaffen. Wir sagten, wir wollten keinen Wagen; denn wir wollten ohne Aufsehen hinüber. Auch der Bauer Jakovljević kam dazu und rief den Milović. Dieser sprach mit dem Finanzer von der Überschreitung der Grenze. Der Finanzer sagte ihm zum Schlusse: »Sieh zu, daß du das Geheimnis wahrst, sonst kostet es dir den Kopf.«

Präs.: Sagten Sie dem Milović, er solle Sie sogleich nach Tuzla führen? Haben Sie ihm von einem gewissen Misko gesprochen?

Princ.: Nein.

Präs.: Sie gingen also mit dem Mićić und Grbić. Was dann?

Princ.: Nach Überschreitung der Grenze gingen wir auf Feldwegen weiter. Es war sehr kotig. Ich weiß nicht, wann wir in das Haus des Grbić kamen. Dort rasteten wir ein wenig. Dann gingen wir durch einen Wald, aus dem wir uns kaum herausfanden. Am Saume des Waldes fanden wir eine Hütte, in der niemand wohnte, dort ruhten wir aus und schliefen. Am nächsten Tag setzten wir unsere Reise fort.

Präs.: Sind Sie bei Tag oder bei Nacht weitergereist?

Princ.: Bei Nacht. Dann kamen wir zu Theodor Obren. Er war draußen auf dem Felde. Wir traten nicht sogleich ins Haus, sondern warteten außerhalb desselben. Doch da es stark regnete und wir schon naß waren, traten wir endlich in das Haus ein. Man nahm uns freundlich auf und bewirtete uns mit Kaffee. Wir baten die Hausleute um Taschen, denn unser Gepäck war schwer. Vier Revolver und sechs Bomben sind nicht leicht zu tragen, besonders unter dem Gürtel, wie wir sie trugen. Damit man jedoch nicht merkte, was wir in den Taschen trügen, so verlangten wir auch Tücher zum Einwickeln.

Präs.: Hat Obren diese Dinge gesehen?

Princ.: Ich weiß es nicht. Ich sagte ihm nur, wenn er uns verrate, so sei es um sein Haus und seinen Kopf geschehen. Ich wußte, daß dies auf ihn, als einen ungebildeten Bauern, großen Eindruck machen werde, und drohte ihm deshalb.

[…]

Das Urteil.

Am 28. Oktober 1914 fällte das Kreisgericht in Sarajevo über die Angeklagten folgendes Urteil:

I. Gabriel Princip, Nedjeljko Čabrinović, Trifko Grabež, Vaso Čubrilović, Cvjetko Popović, Danilo Ilić, Lazar Gjukić, Ivo Kranjčević, Veljko Čubrilović, Michael (Miško) Jovanović, Nedjo Kerović sind schuldig, in der Absicht gewaltsam das Verhältnis der Gebiete Bosnien und Herzegowina gegenüber Österreich-Ungarn ändern und Bosnien-Herzegowina zu Serbien schlagen zu wollen und zu dem Zwecke, den Thronfolger Franz Ferdinand zu ermorden, folgendes unternommen zu haben.

[Nun werden die Taten der einzelnen aufgezählt. – Anmerkung des Herausgebers 1918]

II. Jakob Milović, Mitar Kerović sind schuldig, in der Absicht gewaltsam das Verhältnis der Gebiete Bosnien und Herzegowina gegenüber Österreich-Ungarn ändern und Bosnien-Herzegowina zu Serbien schlagen zu wollen, dem obigen Verbrechen durch ihre Mithilfe Vorschub geleistet zu haben.

III. Cvijan Stepanović ist schuldig, die Anzeige unterlassen zu haben.

Ebenso sind

IV. Branko Zagorac und Marko Perina schuldig, obwohl sie um das geplante politische Attentat wußten, aus eigener Schuld die Anzeige unterlassen zu haben.

Deshalb begingen:

Gabriel Princip, Nedjeljko Čabrinović, Trifko Grabež, Vaso Čubrilović und Cvjetko Popović das Verbrechen des Hochverrats und des Meuchelmordes.

Danilo Ilić das Verbrechen des Hochverrats und der Mitschuld am gedungenen Meuchelmorde.

Veljko Čubrilović, Miško Jovanović, Nedjo Kerović, Lazar Gjukić das Verbrechen des Hochverrats und der Mitschuld am Meuchelmorde.

Jakob Milović und Mitar Kerović das Verbrechen des Hochverrats.

Ivo Kranjčević das Verbrechen der Mitschuld am Meuchelmorde.

Cvijan Stepanović, Branko Zagorac und Marko Perina das Verbrechen der Mitschuld am Hochverrate.$ft$
WHERE id = 'sarajevo' AND full_text = '';
UPDATE public.tresor_entries SET full_text = $ft$[Deutscher Bundestag, Drucksache 12/7600 vom 27. Mai 1994: Beschlußempfehlung und Bericht des 1. Untersuchungsausschusses („Kommerzielle Koordinierung“), Zweiter Teil, Abschnitt G „Bedeutung des Bereichs Kommerzielle Koordinierung für die Volkswirtschaft der DDR“, ein Absatz gekürzt. Seitenköpfe entfernt, Trennungen der Textumwandlung zusammengefügt.]

G. Bedeutung des Bereichs Kommerzielle Koordinierung für die Volkswirtschaft der DDR

Zur Ergänzung seiner Beweiserhebung beauftragte der Untersuchungsausschuß das HWWA - Institut für Wirtschaftsforschung - Hamburg, mit der Erarbeitung eines wirtschaftswissenschaftlichen Gutachtens über „Die Bedeutung des Bereichs Kommerzielle Koordinierung für die Volkswirtschaft der DDR" (vgl. Fünfter Teil, C.I.1.).

Unter Berücksichtigung einer Auswertung umfangreicher Unterlagen über die wirtschaftlichen Aktivitäten von Unternehmen des Bereichs Kommerzielle Koordinierung kamen die Gutachter über Aussagen zu den Ergebnissen wesentlicher Tätigkeitsschwerpunkte des Bereichs Kommerzielle Koordinierung zu einer zusammenfassenden Beschreibung des Beitrags, den der Bereich Kommerzielle Koordinierung für die Entwicklung der Volkswirtschaft der DDR zwischen 1966 und 1989 geleistet hat.

Die Gutachter faßten die Wirkungen einzelner Tätigkeitsschwerpunkte des Bereichs Kommerzielle Koordinierung dahingehend zusammen, daß die „realen Effekte" der zentralen Aufgaben des Bereichs Kommerzielle Koordinierung - Erwirtschaftung zusätzlicher Devisen, Technologieimporte zur Steigerung des DDR-Wirtschaftspotentials und Schuldenmanagement - sich „per Saldo eher negativ" auf die Leistungsfähigkeit der Volkswirtschaft der DDR ausgewirkt hätten, „weil immer mehr Ressourcen aus der Binnenwirtschaft für die Devisenerwirtschaftung mobilisiert werden mußten". Als deutliches Indiz dafür wurde die „sich permanent verschlechternde Devisenrentabilität der DDR-Exportprodukte" angeführt.

I. Der Bereich Kommerzielle Koordinierung als Teil des Wirtschaftssystems der DDR

Der Bereich Kommerzielle Koordinierung war nach Auffassung der Gutachter trotz der ihm gegebenen Sondervollmachten und ungewöhnlicher Handlungsmöglichkeiten Teil des planwirtschaftlichen Systems in der DDR. Er habe „seine Existenz zu einem erheblichen Teil dessen Dysfunktionalität" verdankt; seine Einrichtung habe insoweit „eine partielle Reform des Außenwirtschaftssystems der DDR" dargestellt. Die

Gutachter stellten in diesem Zusammenhang allerdings in Frage, ob Dr. Schalck-Golodkowski „überhaupt ein Interesse an wesentlichen Systemreformen haben konnte, da sie die Existenzberechtigung und die Existenzbedingungen" des Bereichs Kommerzielle Koordinierung „weitgehend in Frage gestellt hätten“.

Zur Rolle des Bereichs Kommerzielle Koordinierung im System des Außenhandels der DDR stellten die Gutachter fest: „Durch die Schaffung von KoKo waren die Außenwirtschaftsbeziehungen der DDR-Planwirtschaft mit dem nichtsozialistischen Wirtschaftsgebiet faktisch zweigeteilt. Es gab die NSW-Außenwirtschaftsbeziehungen des Planbereichs und die NSW-Außenwirtschaftsbeziehungen KoKo's ... Am NSW-Außenhandelsumsatz war der Planbereich etwa doppelt so stark beteiligt wie der Bereich KoKo. Zwischen beiden Bereichen bestand eine Aufgabenteilung. Konkurrenz und Reibungsverluste sollten durch Zusammenarbeit, insbesondere auch auf höchster Ebene, also zwischen Schürer und Schalck, vermieden werden. Beide Bereiche waren jedoch nicht gleichberechtigt. "

[… Absatz mit einem längeren Zitat der Gutachter über Zusammenarbeit und Konkurrenz zwischen KoKo und dem Planbereich hier gekürzt …]

Die Gutachter kamen unter volkswirtschaftlichem Aspekt zu der Beschreibung des Bereichs Kommerzielle Koordinierung als „eine besondere Institution im Rahmen des Außenwirtschaftssystems der DDR, die die Möglichkeit hatte, Mittel, die sonst im Planbereich erwirtschaftet worden wären, im Bereich zu akkumulieren und diese entweder für die Volkswirtschaft oder für andere Zwecke zu verwenden“.

Abgesehen von einem relativ geringen, für außenwirtschaftliche Zwecke - wie die Versorgung der Politbüro-Siedlung Wandlitz oder die Unterstützung für die DKP - eingesetzten Teil sei der größte Teil der Mittel des Bereichs Kommerzielle Koordinierung der Volkswirtschaft wieder zugute gekommen, „aus der sie - von der Devisenabschöpfung abgesehen, die etwa 45% der KoKo-Einnahmen ausmachte - letztlich ja auch stammten“.

Bezüglich der Bedeutung des Bereichs Kommerzielle Koordinierung für die Volkswirtschaft der DDR stellten die Gutachter demnach vor allem die Frage, ob es dem Bereich Kommerzielle Koordinierung als Teil des DDR-Außenhandelssystems möglich war, „zusätzliche Devisen zu erwirtschaften und diese Mittel in effektiverer Weise für die Volkswirtschaft der DDR einzusetzen, als dies dem Planbereich möglich war bzw. möglich gewesen wäre". Nach Auffassung der Gutachter „war beides nicht oder nur in sehr geringem Maße der Fall".

II. Sonderstellung des Bereichs Kommerzielle Koordinierung

Die Gutachter kamen nach einer Analyse der Ergebnisse der Aktivitätsschwerpunkte des Bereichs Kommerzielle Koordinierung seit den 60er Jahren - der Erwirtschaftung von Devisen und der Beschaffung moderner Technologie - zu dem Ergebnis, daß entscheidend für die Bedeutung des Bereichs Kommerzielle Koordinierung nicht dessen hohe Effizienz als Unternehmen war, sondern „eindeutig seine Sonderstellung" im Rahmen der DDR-Planwirtschaft. Dadurch sei es dem Bereich Kommerzielle Koordinierung möglich gewesen,

- „die privaten Transfers aus der Bundesrepublik abzuschöpfen und für den Bereich verfügbar zu machen;

- Teile der öffentlichen Transferleistungen der Bundesrepublik (im Rahmen der sogenannten Kirchengeschäfte) weitgehend ohne Gegenleistungen des Bereichs und nur mit geringen Kosten zu vereinnahmen;

- für Technologieimporte hohe Aufschläge auf den Importwert zu kalkulieren;

- Vertreterprovisionen zu kassieren, denen weitgehend keine oder nur geringe Leistungen des Bereichs gegenüberstanden;

- Reserven - eigene, sowie des Staates - gewinnbringend anzulegen".

Der Erfolg des Bereichs Kommerzielle Koordinierung beruhte, so faßten die Gutachter zusammen, „weder auf der besonderen Cleverness Schalcks noch auf außergewöhnlicher Leistungen seiner Mitarbeiter, sondern auf einer einzigartigen Macht- und Monopolstellung, wie sie kein Unternehmen in der Marktwirtschaft je gehabt hat“.

III. Einzelergebnisse der Aufgaben des Bereichs Kommerzielle Koordinierung

Bei ihrer Gesamtbeurteilung der Bedeutung des Bereichs Kommerzielle Koordinierung für die Volkswirtschaft der DDR gingen die Gutachter von den Ergebnissen einer umfangreichen empirischen Analyse der hauptsächlichen Tätigkeitsschwerpunkte des Bereichs Kommerzielle Koordinierung aus.

Hinsichtlich der Aufgabe des Bereichs Kommerzielle Koordinierung, „die Effizienz der DDR-Volkswirtschaft durch die Vorfinanzierung von Technologieimporten zu stärken", stellten sie fest: „Dies ... gelang offensichtlich in nur unzureichendem Maße." Die Modernisierungsstrategie sei gescheitert, eine Analyse der Außenhandelsstruktur ergebe, ,,daß es mit den Technologieimporten nicht gelang, die dynamische Effizienz der DDR-Wirtschaft nachhaltig zu steigern."

Die Gutachter kamen sogar zu der Einschätzung: „Offenbar reichten die Effizienzeffekte der Technologieimporte nicht einmal aus, das Wachstum der Produktion und damit der Exporte in dem Maße zu steigern, wie es für die Bezahlung der importierten Technologie notwendig gewesen wäre."

Da es vor allem in den 70er und 80er Jahren eine der Hauptaufgaben des Bereichs Kommerzielle Koordinierung gewesen sei, zumindest dies sicherzustellen, meinten die Gutachter, daß der Bereich Kommerzielle Koordinierung diese Aufgabe nicht erfüllt habe. Damit sei nicht gesagt, daß diese Zielverfehlung dem Bereich Kommerzielle Koordinierung zur Last zu legen sei. Der Bereich Kommerzielle Koordinierung sei nur zu einem Teil und in einer Größenordnung, die sich schwer abschätzen lasse, an den Technologieimporten beteiligt gewesen.

Was die Erwirtschaftung von Devisen anbelangt, so schätzten die Gutachter aufgrund ihrer Analyse, daß der Bereich Kommerzielle Koordinierung zwischen 1966 und 1989 insgesamt einen Ertrag von etwa 24,5 Mrd. VM erbracht hat. Dabei waren die sog. Kirchengeschäfte B und andere Transferleistungen aus der Bundesrepublik Deutschland nicht mitgerechnet. Die Betrachtung beschränkte sich ausschließlich auf die wirtschaftlichen Aktivitäten. Die Gutachter sahen bei ihrer Berechnung keine große Differenz zu den Angaben von Dr. Schalck-Golodkowski, der davon sprach, daß der Bereich Kommerzielle Koordinierung insgesamt rund 27 Mrd. VM „erwirtschaftet" habe. Allerdings wiesen die Gutachter darauf hin, daß nur ein geringer Teil der Gewinne des Bereichs Kommerzielle Koordinierung in Form von Devisen „das Resultat von Ex- bzw. kombinierten Ex- und Importgeschäften des Bereichs im Rahmen echter wirtschaftlicher Aktivitäten" war. Da selbst dabei der Bereich Kommerzielle Koordinierung seine Monopolstellung ausgenutzt habe, relativiere dies - so die Gutachter weiter – „die wirtschaftliche Leistung" des Bereichs Kommerzielle Koordinierung als „Quasi-Wirtschaftsunternehmen erheblich“.

Nach den Untersuchungsergebnissen der Gutachter gingen von den Aktivitäten des Bereichs Kommerzielle Koordinierung zudem negative Effekte auf die DDR-Volkswirtschaft aus. So sei die „Refinanzierung

der durch den Bereich vorfinanzierten Investitionen ... zu einem erheblichen Teil zu Lasten des Planbereichs " gegangen; es sei sogar „tendenziell zu einer Schwächung der Exportfähigkeit des Planbereichs" gekommen.

Des weiteren stellten die Gutachter fest, daß „durch die verstärkten und vielfach kurzfristigen Bestrebungen, Ressourcen für den Export zu mobilisieren, die binnenwirtschaftliche Knappheit erhöht und der Planablauf gestört wurde".

Zusätzlich wiesen die Gutachter darauf hin, daß „mit der Haltung von Aktiva bei ausländischen Banken zur Vorspiegelung einer anhaltend hohen Kreditwürdigkeit der DDR, den Geld- und Kapitalanlagen im Ausland und erst recht der Reservehaltung in Form von Gold im Keller der Wallstraße ... ferner Kredit- bzw. Opportunitätskosten" einhergingen.

Unter dem Gesichtspunkt der Verwendung der im Bereich Kommerzielle Koordinierung erwirtschafteten Devisengewinne und eines Teils der Transferleistungen in DM kamen die Gutachter zu dem Ergebnis, daß der Bereich Kommerzielle Koordinierung „bereits Mitte der 80er Jahre an den Grenzen seiner Möglichkeiten angelangt war“. Die Bedeutung des Bereichs Kommerzielle Koordinierung habe in Relation „zu den wirtschaftlichen Problemen der DDR, zu deren Lösung er einen nicht unerheblichen Beitrag leisten sollte, rapide abgenommen“. Für die Gutachter lag es „auf der Hand, daß KoKo nicht den Hauch einer Chance hatte, den Devisenbankrott der DDR in den 90er Jahren abzuwenden “.

Die Gutachter widmeten sich schließlich auch der Frage, inwieweit hinsichtlich des Kreditmanagements der Bereich Kommerzielle Koordinierung und dessen Leiter Dr. Schalck-Golodkowski Anteil daran hatten, „daß es der DDR gelungen ist, in den 80er Jahren das drohende Moratorium abzuwenden", kamen aber dabei zu keiner eindeutigen Bewertung.

„Um der Gefahr einer Legendenbildung entgegenzuwirken", wiesen die Gutachter im übrigen darauf hin, daß der Bereich Kommerzielle Koordinierung seine Erfolge „nur zu einem geringen Teil seiner wirtschaftlichen Leistungsfähigkeit" verdankt habe. „Eine echte Wertschöpfung fand im Bereich nur insoweit statt, wie er wirkliche Dienstleistungen erbrachte", meinten die Gutachter und fügten hinzu, daß es, obgleich der Bereich Kommerzielle Koordinierung bei der Personalrekrutierung eine bevorzugte Stellung genossen habe, keine Anzeichen dafür gegeben habe, „daß der Bereich selbst effizienter arbeitete als die übrige sozialistische Volkswirtschaft der DDR".$ft$
WHERE id = 'schalck' AND full_text = '';
UPDATE public.tresor_entries SET full_text = $ft$[Bundesverfassungsgericht, Erster Senat, Urteil vom 16. Oktober 1977 – 1 BvQ 5/77 – (BVerfGE 46, 160), vollständiger Wortlaut nach der Fallsammlung „Das Fallrecht“ der Universität Bern; Randnummern entfernt. Der Name des Antragstellers ist in der amtlichen Sammlung abgekürzt.]

Urteil

des Ersten Senats vom 16. Oktober 1977 auf die mündliche Verhandlung vom 15. Oktober 1977

-- 1 BvQ 5/77 --

in dem Verfahren über den Antrag des Herrn Dr. Hanns-Martin Sch..., ... gegen 1. die Bundesregierung der Bundesrepublik Deutschland, ... 2. die Regierung des Landes Baden-Württemberg, ... 3. die Regierung des Freistaats Bayern, ... 4. die Regierung des Landes Nordrhein-Westfalen, ... 5. den Senat der Freien und Hansestadt Hamburg, ... auf Erlaß eines einstweiligen Anordnung.

Entscheidungsformel:

Der Antrag auf Erlaß einer einstweiligen Anordnung wird abgelehnt.

Gründe:

A.

1. Der Antragsteller ist am 5. September 1977 nach Ermordung seiner Begleitpersonen von Terroristen entführt worden und befindet sich seither in deren Gewalt. Die Entführer haben gegenüber der Bundesregierung und dem Bundeskriminalamt die Freilassung des Antragstellers von der Erfüllung bestimmter Forderungen abhängig gemacht und bei Nichterfüllung dessen "Hinrichtung" angedroht. Sie fordern u. a., daß elf namentlich benannte, in Untersuchungshaft oder Strafhaft einsitzende Terroristen freizulassen sind und ihnen die Ausreise aus der Bundesrepublik zu gestatten ist.
Die Rechtsvertreter des Antragstellers begehren den Erlaß folgender einstweiliger Anordnung:
"Die Antragsgegner sind gehalten, den Forderungen der Entführer des Dr. Hanns-Martin Sch ... auf Freilassung und Gewährung freier Ausreise aus der Bundesrepublik Deutschland von namentlich von den Entführern benannten Häftlingen als unabdingbare Voraussetzung zur Abwendung gegenwärtiger, drohender Gefahr für das Leben des Antragstellers stattzugeben.
Hilfsweise: Die Antragsgegner haben es zu unterlassen, die Freilassung und Gewährung freier Ausreise aus der Bundesrepublik Deutschland von namentlich von den Entführern des Antragstellers benannten Häftlingen zu verweigern, die zur Abwendung der gegenwärtigen, nicht anders zu beseitigenden Gefahr für Leben und Leib des Antragstellers unabdingbar erforderlich sind."
Sie machen geltend:
Die politische Entscheidung und Verantwortung für die Erfüllung oder Ablehnung der Forderungen der Entführer sei der Antragsgegnerin zu 1 auferlegt; die Antragsgegner zu 2 bis 5 seien als Träger der Verwaltungshoheit über die Straf- und Vollzugsanstalten, in denen die betreffenden Häftlinge einsäßen, passiv legitimiert.
Es sei gerichtsbekannt, daß das Leben des Antragstellers in höchstem Maße bedroht sei. Angesichts der Entschlossenheit der Terroristen komme die Weigerung, auf deren Hauptforderung einzugehen, einem bewußten Einwirken der staatlichen Gewalt auf Leib und Leben des Antragstellers gleich. Auf Grund des Art. 2 Abs. 2 GG sei der Staat zum Lebensschutz verpflichtet, das heiße vor allem, das Leben vor rechtswidrigen Eingriffen von seiten anderer zu bewahren (vgl. BVerfGE 39, 1 [42]). Demgegenüber dürften sich die Antragsgegner nicht darauf berufen, der Schutz höherwertiger Rechtsgüter verpflichte sie, das Leben des Antragstellers zu opfern; denn es gebe kein höherwertiges Rechtsgut als das Leben. Sie seien auch nicht durch Rechtsvorschriften an der Freilassung der Gefangenen gehindert; denn sie könnten sich auf rechtfertigenden Notstand (§ 34 StGB) berufen.
Der Antragsteller habe ferner einen grundrechtlich durch Art. 3 Abs. 1 GG verbürgten Anspruch gegen die staatliche Gewalt auf Gleichbehandlung. Im Entführungsfall Peter Lorenz sei den Forderungen der Entführer auf Freilassung mehrerer Gefangener stattgegeben worden, um das bedrohte Leben des Entführten zu retten.
Die Antragsgegner hätten die Forderungen der terroristischen Entführer bislang nicht akzeptiert, obwohl seit dem 13. Oktober 1977 nach der Entführung einer Lufthansa-Maschine das Leben weiterer 91 Menschen von der Entscheidung der Antragsgegner abhänge. Dies belege die Dringlichkeit und Begründetheit des Antrages.
2. Für die Bundesregierung hat der Bundesminister der Justiz Stellung genommen. Er hält den Antrag für nicht begründet. Art. 2 Abs. 2 Satz 1 GG binde den Staat, das Leben eines Menschen auch gegen Angriffe Dritter zu schützen. Im vorliegenden Falle ständen die verantwortlichen staatlichen Organe jedoch vor folgender Abwägung: Einerseits gehe es darum, alles Menschenmögliche zu tun, um das Leben des Antragstellers zu schützen. Auf der anderen Seite werde aber mit dem Eingehen auf die Forderungen der Entführer das Leben weiterer Unbeteiligter in höchstem Maße gefährdet; denn die elf inhaftierten Terroristen seien besonders gefährlich. Nach ihrer Freilassung würden sie, wie die Erfahrungen nach dem Entführungsfall Lorenz gezeigt hätten, ihr verbrecherisches Tun fortsetzen. Mit diesen Forderungen solle die Grundlage der Rechtsstaatlichkeit getroffen werden. Ihre Erfüllung würde den Staat um die Fähigkeit bringen, Schutz zu gewähren. In dieser außerordentlichen Notsituation gebe es keine Entscheidung, die, an den Maßstäben des Grundgesetzes gemessen, als die allein richtige bezeichnet werden könne. Vielmehr müsse den verantwortlichen staatlichen Organen ein Beurteilungs- und Entscheidungsspielraum verbleiben. Der Grundsatz des judicial self-restraint (vgl. BVerfGE 36, 1 [14 ff.]), der darauf abziele, den von der Verfassung für die anderen Verfassungsorgane garantierten Raum freier politischer Gestaltung offenzuhalten, müsse deshalb auch hier gelten.
3. In der nichtöffentlichen mündlichen Verhandlung haben sich für den Antragsteller die Rechtsanwälte Dr. Mailänder und Dr. Gerstenmaier sowie für die Bundesregierung und die Regierung des Landes Nordrhein-Westfalen Bundesjustizminister Dr. Vogel geäußert.
 B.

Der Antrag auf Erlaß einer einstweiligen Anordnung ist zulässig. Zwar darf durch eine einstweilige Anordnung die Hauptsache nicht vorweggenommen werden (vgl. BVerfGE 3, 41 [43] und ständige Rechtsprechung). Die vom Antragsteller begehrten Maßnahmen kommen einer solchen Vorwegnahme zumindest sehr nahe. Dadurch wird jedoch die Zulässigkeit des Antrages nicht in Frage gestellt, da unter den obwaltenden Umständen eine Entscheidung in der Hauptsache möglicherweise zu spät kommen würde (BVerfGE 34, 160 [163]). Allerdings kann in Fällen dieser Art die Prüfung des Antrages nicht auf die üblicherweise gebotene Abwägung der Folgen (vgl. BVerfGE 12, 276 [279] und ständige Rechtsprechung) beschränkt werden. Vielmehr muß bei der summarischen Prüfung darauf abgestellt werden, wie die Entscheidung in der Hauptsache ausfallen würde.
 C.

Diese Prüfung ergibt, daß der Antrag keinen Erfolg haben kann.
I.

Art. 2 Abs. 2 Satz 1 in Verbindung mit Art. 1 Abs. 1 Satz 2 GG verpflichtet den Staat, jedes menschliche Leben zu schützen. Diese Schutzpflicht ist umfassend. Sie gebietet dem Staat, sich schützend und fördernd vor dieses Leben zu stellen; das heißt vor allem, es auch vor rechtswidrigen Eingriffen von seiten anderer zu bewahren (BVerfGE 39, 1 [42]). An diesem Gebot haben sich alle staatlichen Organe, je nach ihren besonderen Aufgaben, auszurichten. Da das menschliche Leben einen Höchstwert darstellt, muß diese Schutzverpflichtung besonders ernst genommen werden.
II.

Wie die staatlichen Organe ihre Verpflichtung zu einem effektiven Schutz des Lebens erfüllen, ist von ihnen grundsätzlich in eigener Verantwortung zu entscheiden. Sie befinden darüber, welche Schutzmaßnahmen zweckdienlich und geboten sind, um einen wirksamen Lebensschutz zu gewährleisten (BVerfGE a.a.O. S. 44). Ihre Freiheit in der Wahl der Mittel zum Schutz des Lebens kann sich in besonders gelagerten Fällen auch auf die Wahl eines bestimmten Mittels verengen, wenn ein effektiver Lebensschutz auf andere Weise nicht zu erreichen ist. Entgegen der durchaus verständlichen Meinung des Antragstellers ist ein solcher Fall hier jedoch nicht gegeben.
Die Eigenart des Schutzes gegen lebensbedrohende terroristische Erpressungen ist dadurch gekennzeichnet, daß die gebotenen Maßnahmen der Vielfalt singulärer Lagen angepaßt sein müssen. Sie können weder generell im voraus normiert noch aus einem Individualgrundrecht als Norm hergeleitet werden. Das Grundgesetz begründet eine Schutzpflicht nicht nur gegenüber dem Einzelnen, sondern auch gegenüber der Gesamtheit aller Bürger. Eine wirksame Wahrnehmung dieser Pflicht setzt voraus, daß die zuständigen staatlichen Organe in der Lage sind, auf die jeweiligen Umstände des Einzelfalles angemessen zu reagieren; schon dies schließt eine Festlegung auf ein bestimmtes Mittel aus. Darüber hinaus kann eine solche Festlegung insbesondere deshalb nicht von Verfassungs wegen erfolgen, weil dann die Reaktion des Staates für Terroristen von vornherein kalkulierbar würde. Damit würde dem Staat der effektive Schutz seiner Bürger unmöglich gemacht. Dies stünde mit der Aufgabe, die ihm durch Art. 2 Abs. 2 Satz 1 GG gestellt ist, in unaufhebbarem Widerspruch.
Aus den gleichen Gründen kann auch unter dem Gesichtspunkt des allgemeinen Gleichheitssatzes (Art. 3 Abs. 1 GG) nicht in allen Entführungsfällen eine schematisch gleiche Entscheidung geboten sein.
Angesichts dieser verfassungsrechtlichen Lage kann das Bundesverfassungsgericht den zuständigen staatlichen Organen keine bestimmte Entschließung vorschreiben. Es liegt in der Entscheidung der Antragsgegner, welche Maßnahmen zur Erfüllung der ihnen obliegenden Schutzpflichten zu ergreifen sind.
Dr. Benda, Dr. Böhmer, Dr. Simon, Dr. Faller, Dr. Hesse, Dr. Katzenstein$ft$
WHERE id = 'schleyer' AND full_text = '';
