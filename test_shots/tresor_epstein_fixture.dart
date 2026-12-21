// Rows of the Epstein room as the database holds them.
const tresorEpsteinJson = r'''
[
 {
  "id": "epstein-zeit-1976",
  "part": "zeit",
  "sort": 10,
  "date_from": "1976-01-01",
  "date_text": "1976",
  "title": "Vom Lehrer zur Wall Street",
  "body": "Epstein unterrichtet ohne Abschluss an einer Privatschule in New York und wechselt dann zur Bank Bear Stearns. 1981 verlässt er sie.",
  "source_title": "Wikipedia: Jeffrey Epstein",
  "source_url": "https://en.wikipedia.org/wiki/Jeffrey_Epstein",
  "data": {}
 },
 {
  "id": "epstein-zeit-wexner",
  "part": "zeit",
  "sort": 20,
  "date_from": "1991-07-01",
  "date_text": "1991",
  "title": "Vollmacht über ein Vermögen",
  "body": "Der Unternehmer Les Wexner gibt Epstein eine Vollmacht über sein Geld. Diese Verbindung macht Epstein reich.",
  "source_title": "Wikipedia: Jeffrey Epstein",
  "source_url": "https://en.wikipedia.org/wiki/Jeffrey_Epstein",
  "data": {}
 },
 {
  "id": "epstein-zeit-insel",
  "part": "zeit",
  "sort": 30,
  "date_from": "1998-01-01",
  "date_text": "1998",
  "title": "Die Insel Little St. James",
  "body": "Epstein kauft eine kleine Insel bei St. Thomas in den US-Jungferninseln. Sie wird später zu einem der Tatorte in den Klagen.",
  "source_title": "Wikipedia: Jeffrey Epstein",
  "source_url": "https://en.wikipedia.org/wiki/Jeffrey_Epstein",
  "data": {}
 },
 {
  "id": "epstein-zeit-polizei",
  "part": "zeit",
  "sort": 40,
  "date_from": "2005-03-01",
  "date_text": "März 2005",
  "title": "Die Polizei ermittelt",
  "body": "In Palm Beach zeigen Eltern Epstein an. Die Polizei findet viele weitere Betroffene.",
  "source_title": "Berufsaufsicht des US-Justizministeriums",
  "source_url": "https://www.justice.gov/opr/page/file/1336471/download",
  "data": {}
 },
 {
  "id": "epstein-zeit-abkommen",
  "part": "zeit",
  "sort": 50,
  "date_from": "2007-09-24",
  "date_text": "24. September 2007",
  "title": "Das milde Abkommen",
  "body": "Die Bundesstaatsanwaltschaft in Südflorida verzichtet auf eine Anklage, wenn Epstein sich vor einem Gericht des Bundesstaats schuldig bekennt. Die Betroffenen erfahren nichts davon.",
  "source_title": "Berufsaufsicht des US-Justizministeriums",
  "source_url": "https://www.justice.gov/opr/page/file/1336471/download",
  "data": {}
 },
 {
  "id": "epstein-zeit-schuldig",
  "part": "zeit",
  "sort": 60,
  "date_from": "2008-06-30",
  "date_text": "30. Juni 2008",
  "title": "Schuldspruch und offene Türen",
  "body": "Epstein bekommt 18 Monate und sitzt knapp 13 davon ab. An vielen Tagen darf er das Gefängnis für Arbeit im Büro verlassen.",
  "source_title": "Berufsaufsicht des US-Justizministeriums",
  "source_url": "https://www.justice.gov/opr/page/file/1336471/download",
  "data": {}
 },
 {
  "id": "epstein-zeit-bank",
  "part": "zeit",
  "sort": 70,
  "date_from": "2013-08-01",
  "date_text": "2013",
  "title": "JPMorgan beendet die Verbindung",
  "body": "Die Bank trennt sich erst fünf Jahre nach dem Schuldspruch von ihrem Kunden. Danach geht er zur Deutschen Bank.",
  "source_title": "Finanzaufsicht des Staates New York",
  "source_url": "https://www.dfs.ny.gov/reports_and_publications/press_releases/pr202007071",
  "data": {}
 },
 {
  "id": "epstein-zeit-herald",
  "part": "zeit",
  "sort": 80,
  "date_from": "2018-11-28",
  "date_text": "28. November 2018",
  "title": "Der Miami Herald deckt auf",
  "body": "Die Reihe „Perversion of Justice“ beschreibt das Abkommen von 2007 und lässt Betroffene zu Wort kommen. Der Fall wird neu aufgerollt.",
  "source_title": "Wikipedia: Jeffrey Epstein",
  "source_url": "https://en.wikipedia.org/wiki/Jeffrey_Epstein",
  "data": {}
 },
 {
  "id": "epstein-zeit-festnahme",
  "part": "zeit",
  "sort": 90,
  "date_from": "2019-07-06",
  "date_text": "6. Juli 2019",
  "title": "Festnahme in New Jersey",
  "body": "Epstein wird nach der Landung in Teterboro festgenommen und zwei Tage später wegen Sexhandels mit Minderjährigen angeklagt.",
  "source_title": "Staatsanwaltschaft New York",
  "source_url": "https://www.justice.gov/usao-sdny/pr/jeffrey-epstein-charged-manhattan-federal-court-sex-trafficking-minors",
  "data": {}
 },
 {
  "id": "epstein-zeit-acosta",
  "part": "zeit",
  "sort": 100,
  "date_from": "2019-07-12",
  "date_text": "12. Juli 2019",
  "title": "Acosta tritt zurück",
  "body": "Der frühere Staatsanwalt aus Florida ist inzwischen Arbeitsminister. Wegen des Abkommens von 2007 kündigt er seinen Rücktritt an.",
  "source_title": "Wikipedia: Jeffrey Epstein",
  "source_url": "https://en.wikipedia.org/wiki/Jeffrey_Epstein",
  "data": {}
 },
 {
  "id": "epstein-zeit-tod",
  "part": "zeit",
  "sort": 110,
  "date_from": "2019-08-10",
  "date_text": "10. August 2019",
  "title": "Tod in der Zelle",
  "body": "Epstein stirbt im Untersuchungsgefängnis in Manhattan. Die Gerichtsmedizin stellt Suizid fest. Ein Prüfbericht zählt schwere Fehler des Gefängnisses auf.",
  "source_title": "Generalinspekteur des US-Justizministeriums",
  "source_url": "https://oig.justice.gov/sites/default/files/reports/23-085.pdf",
  "data": {}
 },
 {
  "id": "epstein-zeit-maxwell",
  "part": "zeit",
  "sort": 120,
  "date_from": "2020-07-02",
  "date_text": "2. Juli 2020",
  "title": "Ghislaine Maxwell wird gefasst",
  "body": "Das FBI nimmt sie in New Hampshire fest.",
  "source_title": "Wikipedia: Ghislaine Maxwell",
  "source_url": "https://en.wikipedia.org/wiki/Ghislaine_Maxwell",
  "data": {}
 },
 {
  "id": "epstein-zeit-brunel",
  "part": "zeit",
  "sort": 130,
  "date_from": "2020-12-16",
  "date_text": "16. Dezember 2020",
  "title": "Festnahme in Paris",
  "body": "Der Modelagent Jean-Luc Brunel wird festgenommen. Im Februar 2022 wird er tot in seiner Zelle gefunden, bevor es zu einem Prozess kommt.",
  "source_title": "Wikipedia: Jean-Luc Brunel",
  "source_url": "https://en.wikipedia.org/wiki/Jean-Luc_Brunel",
  "data": {}
 },
 {
  "id": "epstein-zeit-urteil",
  "part": "zeit",
  "sort": 140,
  "date_from": "2021-12-29",
  "date_text": "29. Dezember 2021",
  "title": "Maxwell ist schuldig",
  "body": "Die Jury spricht sie in fünf von sechs Punkten schuldig. Im Juni 2022 bekommt sie 20 Jahre Haft.",
  "source_title": "Staatsanwaltschaft New York",
  "source_url": "https://www.justice.gov/usao-sdny/pr/ghislaine-maxwell-sentenced-20-years-prison-conspiring-jeffrey-epstein-sexually-abuse",
  "data": {}
 },
 {
  "id": "epstein-zeit-inseln",
  "part": "zeit",
  "sort": 150,
  "date_from": "2022-11-30",
  "date_text": "30. November 2022",
  "title": "Der Nachlass zahlt",
  "body": "Epsteins Nachlass einigt sich mit den US-Jungferninseln auf mehr als 105 Millionen Dollar.",
  "source_title": "CNBC",
  "source_url": "https://www.cnbc.com/2022/11/30/jeffrey-epstein-estate-settles-virgin-islands-sex-trafficking-case-for-over-105-million.html",
  "data": {}
 },
 {
  "id": "epstein-zeit-berufung",
  "part": "zeit",
  "sort": 160,
  "date_from": "2024-09-17",
  "date_text": "17. September 2024",
  "title": "Berufung verloren",
  "body": "Das Berufungsgericht bestätigt Maxwells Urteil. Am 6. Oktober 2025 lehnt auch der Oberste Gerichtshof ihren Antrag ab.",
  "source_title": "Wikipedia: Ghislaine Maxwell",
  "source_url": "https://en.wikipedia.org/wiki/Ghislaine_Maxwell",
  "data": {}
 },
 {
  "id": "epstein-zeit-phase1",
  "part": "zeit",
  "sort": 170,
  "date_from": "2025-02-27",
  "date_text": "27. Februar 2025",
  "title": "Die erste Freigabe",
  "body": "Das Justizministerium veröffentlicht Fluglisten und ein geschwärztes Kontaktbuch. Vieles war schon bekannt.",
  "source_title": "US-Justizministerium",
  "source_url": "https://www.justice.gov/epstein/doj-disclosures/first-phase-declassified-epstein-files",
  "data": {}
 },
 {
  "id": "epstein-zeit-ausschuss",
  "part": "zeit",
  "sort": 180,
  "date_from": "2025-09-02",
  "date_text": "2. September 2025",
  "title": "Der Kongress veröffentlicht Akten",
  "body": "Ein Ausschuss des Repräsentantenhauses stellt Tausende Seiten aus dem Ministerium online. Im November folgen E-Mails aus dem Nachlass.",
  "source_title": "Aufsichtsausschuss des Repräsentantenhauses",
  "source_url": "https://oversight.house.gov/release/oversight-committee-releases-epstein-records-provided-by-the-department-of-justice/",
  "data": {}
 },
 {
  "id": "epstein-zeit-gesetz",
  "part": "zeit",
  "sort": 190,
  "date_from": "2025-11-19",
  "date_text": "19. November 2025",
  "title": "Ein Gesetz zwingt zur Offenlegung",
  "body": "Präsident Trump unterschreibt das Gesetz, nach dem das Ministerium seine Epstein-Akten veröffentlichen muss.",
  "source_title": "Wikipedia: Gesetz zur Offenlegung der Epstein-Akten",
  "source_url": "https://en.wikipedia.org/wiki/Epstein_Files_Transparency_Act",
  "data": {}
 },
 {
  "id": "epstein-zeit-million",
  "part": "zeit",
  "sort": 200,
  "date_from": "2026-01-30",
  "date_text": "30. Januar 2026",
  "title": "Mehr als drei Millionen Seiten",
  "body": "Das Ministerium veröffentlicht die bisher größte Menge an Unterlagen. Aus ihr stammen die meisten E-Mails im Archiv.",
  "source_title": "Wikipedia: Gesetz zur Offenlegung der Epstein-Akten",
  "source_url": "https://en.wikipedia.org/wiki/Epstein_Files_Transparency_Act",
  "data": {}
 },
 {
  "id": "epstein-zeit-andrew",
  "part": "zeit",
  "sort": 210,
  "date_from": "2026-02-19",
  "date_text": "19. Februar 2026",
  "title": "Andrew Mountbatten-Windsor festgenommen",
  "body": "Die britische Polizei ermittelt, ob er als Handelsbeauftragter vertrauliche Papiere an Epstein gab. Er kommt wieder frei und bestreitet jede Schuld.",
  "source_title": "Al Jazeera",
  "source_url": "https://www.aljazeera.com/news/2026/2/24/epstein-files-the-arrests-and-the-resignations",
  "data": {}
 },
 {
  "id": "epstein-zeit-mandelson",
  "part": "zeit",
  "sort": 220,
  "date_from": "2026-02-23",
  "date_text": "23. Februar 2026",
  "title": "Peter Mandelson festgenommen",
  "body": "Der frühere Botschafter in Washington soll Regierungspapiere an Epstein weitergegeben haben. Er kommt gegen Auflagen frei und bestreitet Fehlverhalten.",
  "source_title": "Al Jazeera",
  "source_url": "https://www.aljazeera.com/news/2026/2/24/epstein-files-the-arrests-and-the-resignations",
  "data": {}
 },
 {
  "id": "epstein-zeit-entsiegelt",
  "part": "zeit",
  "sort": 230,
  "date_from": "2026-08-10",
  "date_text": "August 2026",
  "title": "Weitere Akten dürfen heraus",
  "body": "Eine Richterin in New York erlaubt gegen Maxwells Widerspruch die Freigabe bisher versiegelter Unterlagen aus der Zivilklage. Betroffene müssen unkenntlich bleiben.",
  "source_title": "Spokesman-Review mit Bloomberg",
  "source_url": "https://spokesman.com/stories/2026/aug/11/epstein-victim-files-cleared-for-release-over-maxw/",
  "data": {}
 },
 {
  "id": "epstein-zeit-gesetz2",
  "part": "zeit",
  "sort": 240,
  "date_from": "2026-12-02",
  "date_text": "Dezember 2026",
  "title": "Ein zweites Gesetz",
  "body": "Der Kongress beschließt mit großer Mehrheit, dass Betroffene und Bundesstaaten die Freigabe künftig einklagen können.",
  "source_title": "NBC News",
  "source_url": "https://www.nbcnews.com/politics/congress/senate-passes-bill-epstein-files-trump-rcna612390",
  "data": {}
 },
 {
  "id": "epstein-zeit-plan",
  "part": "zeit",
  "sort": 250,
  "date_from": "2026-12-15",
  "date_text": "15. Dezember 2026",
  "title": "Neue Untersuchung angekündigt",
  "body": "Demokratische Abgeordnete legen einen Plan vor. Nach ihren Angaben fehlen noch rund 2,5 Millionen Seiten.",
  "source_title": "Al Jazeera",
  "source_url": "https://www.aljazeera.com/news/2026/12/15/us-house-democrats-lay-out-plan-to-renew-epstein-investigation-next-year",
  "data": {}
 },
 {
  "id": "epstein-flug-teterboro",
  "part": "flug",
  "sort": 10,
  "date_from": null,
  "date_text": "",
  "title": "Teterboro bei New York",
  "body": "Heimatflughafen der Flugzeuge. Hier wurde Epstein 2019 nach der Landung aus Paris festgenommen.",
  "source_title": "Fluglisten beim US-Justizministerium",
  "source_url": "https://www.justice.gov/epstein/doj-disclosures/first-phase-declassified-epstein-files",
  "data": {
   "lat": 40.8501,
   "lng": -74.0608,
   "ziele": [
    "palmbeach",
    "stthomas",
    "santafe",
    "paris",
    "columbus"
   ]
  }
 },
 {
  "id": "epstein-flug-palmbeach",
  "part": "flug",
  "sort": 20,
  "date_from": null,
  "date_text": "",
  "title": "Palm Beach",
  "body": "Flughafen bei seinem Haus in Florida, wo 2005 die ersten Ermittlungen begannen.",
  "source_title": "Fluglisten beim US-Justizministerium",
  "source_url": "https://www.justice.gov/epstein/doj-disclosures/first-phase-declassified-epstein-files",
  "data": {
   "lat": 26.6832,
   "lng": -80.0956,
   "ziele": [
    "stthomas",
    "santafe"
   ]
  }
 },
 {
  "id": "epstein-flug-stthomas",
  "part": "flug",
  "sort": 30,
  "date_from": null,
  "date_text": "",
  "title": "St. Thomas",
  "body": "Zielflughafen für die Insel. Von hier ging es mit Boot oder Hubschrauber weiter.",
  "source_title": "Fluglisten beim US-Justizministerium",
  "source_url": "https://www.justice.gov/epstein/doj-disclosures/first-phase-declassified-epstein-files",
  "data": {
   "lat": 18.3373,
   "lng": -64.9734,
   "ziele": [
    "insel",
    "paris"
   ]
  }
 },
 {
  "id": "epstein-flug-insel",
  "part": "flug",
  "sort": 40,
  "date_from": null,
  "date_text": "",
  "title": "Little St. James",
  "body": "Epsteins Privatinsel. Sie gehörte ihm von 1998 bis zu seinem Tod.",
  "source_title": "Fluglisten beim US-Justizministerium",
  "source_url": "https://www.justice.gov/epstein/doj-disclosures/first-phase-declassified-epstein-files",
  "data": {
   "lat": 18.3,
   "lng": -64.8256,
   "ziele": []
  }
 },
 {
  "id": "epstein-flug-santafe",
  "part": "flug",
  "sort": 50,
  "date_from": null,
  "date_text": "",
  "title": "Santa Fe",
  "body": "Flughafen für seine Ranch in New Mexico. Der Bundesstaat will bis heute Taten dort aufklären.",
  "source_title": "Fluglisten beim US-Justizministerium",
  "source_url": "https://www.justice.gov/epstein/doj-disclosures/first-phase-declassified-epstein-files",
  "data": {
   "lat": 35.6171,
   "lng": -106.0881,
   "ziele": []
  }
 },
 {
  "id": "epstein-flug-columbus",
  "part": "flug",
  "sort": 60,
  "date_from": null,
  "date_text": "",
  "title": "Columbus",
  "body": "In der Nähe lebt Les Wexner, dessen Vermögen Epstein verwaltete.",
  "source_title": "Fluglisten beim US-Justizministerium",
  "source_url": "https://www.justice.gov/epstein/doj-disclosures/first-phase-declassified-epstein-files",
  "data": {
   "lat": 39.998,
   "lng": -82.8919,
   "ziele": []
  }
 },
 {
  "id": "epstein-flug-paris",
  "part": "flug",
  "sort": 70,
  "date_from": null,
  "date_text": "",
  "title": "Paris, Le Bourget",
  "body": "Epstein besaß eine Wohnung in Paris. Auch die französische Justiz ermittelte.",
  "source_title": "Fluglisten beim US-Justizministerium",
  "source_url": "https://www.justice.gov/epstein/doj-disclosures/first-phase-declassified-epstein-files",
  "data": {
   "lat": 48.9694,
   "lng": 2.4414,
   "ziele": [
    "london"
   ]
  }
 },
 {
  "id": "epstein-flug-london",
  "part": "flug",
  "sort": 80,
  "date_from": null,
  "date_text": "",
  "title": "London, Luton",
  "body": "Landeplatz bei Besuchen in London.",
  "source_title": "Fluglisten beim US-Justizministerium",
  "source_url": "https://www.justice.gov/epstein/doj-disclosures/first-phase-declassified-epstein-files",
  "data": {
   "lat": 51.8747,
   "lng": -0.3683,
   "ziele": []
  }
 },
 {
  "id": "epstein-geld-maxwell",
  "part": "geld",
  "sort": 10,
  "date_from": "1999-10-19",
  "date_text": "1999 bis 2007",
  "title": "30,7 Millionen für Maxwell",
  "body": "Ein Mitarbeiter von JPMorgan legte im Prozess 2021 die Überweisungen vor. Die Anklage sah darin ein Motiv, die Verteidigung normale Geschäfte unter Reichen.",
  "source_title": "Yahoo News mit The Independent",
  "source_url": "https://news.yahoo.com/epstein-gave-ghislaine-maxwell-more-134627136.html",
  "data": {
   "von": "Epstein",
   "nach": "Ghislaine Maxwell",
   "mio": 30.7
  }
 },
 {
  "id": "epstein-geld-harvard",
  "part": "geld",
  "sort": 20,
  "date_from": "2003-01-01",
  "date_text": "vor 2008",
  "title": "8,9 Millionen für Harvard",
  "body": "Die Universität fand Spenden aus der Zeit vor dem Schuldspruch. Eine spätere Spende lehnte sie ab.",
  "source_title": "CBS News",
  "source_url": "https://www.cbsnews.com/news/jeffrey-epstein-donated-8-9-million-to-harvard-university-says",
  "data": {
   "von": "Epstein",
   "nach": "Universität Harvard",
   "mio": 8.9
  }
 },
 {
  "id": "epstein-geld-wexner",
  "part": "geld",
  "sort": 30,
  "date_from": "2008-01-01",
  "date_text": "2008",
  "title": "46 Millionen zurück an Wexner",
  "body": "Wexner erklärte 2019, Epstein habe ihm große Summen veruntreut. Diese Zahlung sei nur ein Teil davon gewesen.",
  "source_title": "Jewish Telegraphic Agency",
  "source_url": "https://www.jta.org/2019/08/08/ny/leslie-wexner-accuses-jeffrey-epstein-of-misappropriating-vast-sums-of-money",
  "data": {
   "von": "Epstein",
   "nach": "Stiftung der Familie Wexner",
   "mio": 46
  }
 },
 {
  "id": "epstein-geld-mit",
  "part": "geld",
  "sort": 40,
  "date_from": "2017-01-01",
  "date_text": "2002 bis 2017",
  "title": "850.000 für das MIT",
  "body": "Ein Teil floss nach dem Schuldspruch. Der Leiter des Media Lab, Joi Ito, trat 2019 zurück.",
  "source_title": "The Tech, Zeitung am MIT",
  "source_url": "https://thetech.com/2026/02/02/epstein-mit-2026-documents",
  "data": {
   "von": "Epstein",
   "nach": "Universität MIT",
   "mio": 0.85
  }
 },
 {
  "id": "epstein-geld-black",
  "part": "geld",
  "sort": 50,
  "date_from": "2012-01-01",
  "date_text": "2012 bis 2017",
  "title": "158 Millionen von Leon Black",
  "body": "Der Gründer von Apollo zahlte für Steuerberatung, so eine Prüfung im Auftrag seiner Firma. Ein Bericht aus dem US-Senat nennt rund 170 Millionen. Black bestreitet, von den Taten gewusst zu haben.",
  "source_title": "Al Jazeera",
  "source_url": "https://aljazeera.com/news/2026/2/25/how-banks-billionaires-aided-epstein-after-his-2008-conviction",
  "data": {
   "von": "Leon Black",
   "nach": "Epstein",
   "mio": 158
  }
 },
 {
  "id": "epstein-geld-db",
  "part": "geld",
  "sort": 60,
  "date_from": "2020-07-07",
  "date_text": "Juli 2020",
  "title": "150 Millionen Strafe für die Deutsche Bank",
  "body": "Die Finanzaufsicht bestrafte unter anderem, dass die Bank auffällige Zahlungen Epsteins kaum prüfte. Die Bank räumte Fehler ein.",
  "source_title": "Finanzaufsicht des Staates New York",
  "source_url": "https://www.dfs.ny.gov/reports_and_publications/press_releases/pr202007071",
  "data": {
   "von": "Deutsche Bank",
   "nach": "Staat New York",
   "mio": 150
  }
 },
 {
  "id": "epstein-geld-fonds",
  "part": "geld",
  "sort": 70,
  "date_from": "2021-08-09",
  "date_text": "bis August 2021",
  "title": "121 Millionen aus dem Entschädigungsfonds",
  "body": "Rund 225 Anträge gingen ein, rund 150 wurden anerkannt.",
  "source_title": "NBC News",
  "source_url": "https://www.nbcnews.com/news/us-news/jeffrey-epstein-victims-fund-paid-out-121-million-about-150-n1276357",
  "data": {
   "von": "Epsteins Nachlass",
   "nach": "rund 150 Betroffene",
   "mio": 121
  }
 },
 {
  "id": "epstein-geld-usvi",
  "part": "geld",
  "sort": 80,
  "date_from": "2022-11-30",
  "date_text": "November 2022",
  "title": "105 Millionen für die Jungferninseln",
  "body": "Dazu kommt die Hälfte aus dem Verkauf der Insel. Der Nachlass gestand keine Schuld ein.",
  "source_title": "CNBC",
  "source_url": "https://www.cnbc.com/2022/11/30/jeffrey-epstein-estate-settles-virgin-islands-sex-trafficking-case-for-over-105-million.html",
  "data": {
   "von": "Epsteins Nachlass",
   "nach": "US-Jungferninseln",
   "mio": 105
  }
 },
 {
  "id": "epstein-geld-jpm",
  "part": "geld",
  "sort": 90,
  "date_from": "2023-06-12",
  "date_text": "2023",
  "title": "290 Millionen von JPMorgan",
  "body": "Die Bank beendete damit eine Sammelklage. Mit den Jungferninseln einigte sie sich zusätzlich auf 75 Millionen. Ein Fehlverhalten gestand sie nicht ein.",
  "source_title": "Wikipedia: Jeffrey Epstein",
  "source_url": "https://en.wikipedia.org/wiki/Jeffrey_Epstein",
  "data": {
   "von": "JPMorgan",
   "nach": "Betroffene",
   "mio": 290
  }
 },
 {
  "id": "epstein-geld-berater",
  "part": "geld",
  "sort": 100,
  "date_from": "2026-12-01",
  "date_text": "Dezember 2026",
  "title": "35 Millionen wegen seiner Berater",
  "body": "Die Klage warf zwei seiner Berater vor, den Menschenhandel unterstützt zu haben. Beide gaben kein Fehlverhalten zu.",
  "source_title": "Al Jazeera",
  "source_url": "https://www.aljazeera.com/news/2026/12/2/us-court-approves-35m-payout-from-epstein-estate-to-victims",
  "data": {
   "von": "Epsteins Nachlass",
   "nach": "Betroffene",
   "mio": 35
  }
 },
 {
  "id": "epstein-prozess-florida",
  "part": "prozess",
  "sort": 10,
  "date_from": "2006-07-19",
  "date_text": "2006 bis 2008",
  "title": "Florida gegen Epstein",
  "body": "Verurteilt wegen Anstiftung zur Prostitution, auch einer Minderjährigen. 18 Monate, knapp 13 abgesessen.",
  "source_title": "Berufsaufsicht des US-Justizministeriums",
  "source_url": "https://www.justice.gov/opr/page/file/1336471/download",
  "data": {
   "ergebnis": "Schuldig"
  }
 },
 {
  "id": "epstein-prozess-bund",
  "part": "prozess",
  "sort": 20,
  "date_from": "2007-09-24",
  "date_text": "2007",
  "title": "Das Abkommen mit dem Bund",
  "body": "Die Berufsaufsicht urteilte 2020, der Staatsanwalt habe schlecht entschieden. Ein dienstliches Fehlverhalten sah sie nicht.",
  "source_title": "Berufsaufsicht des US-Justizministeriums",
  "source_url": "https://www.justice.gov/opr/page/file/1336471/download",
  "data": {
   "ergebnis": "Keine Anklage"
  }
 },
 {
  "id": "epstein-prozess-opfer",
  "part": "prozess",
  "sort": 30,
  "date_from": "2008-07-07",
  "date_text": "2008 bis 2021",
  "title": "Betroffene gegen die USA",
  "body": "2019 stellte ein Richter fest, dass die Regierung die Rechte der Betroffenen verletzt hatte. 2021 entschied das Berufungsgericht, dass sie dagegen nicht klagen konnten.",
  "source_title": "Wikipedia: Jeffrey Epstein",
  "source_url": "https://en.wikipedia.org/wiki/Jeffrey_Epstein",
  "data": {
   "ergebnis": "Abgewiesen"
  }
 },
 {
  "id": "epstein-prozess-zivil",
  "part": "prozess",
  "sort": 40,
  "date_from": "2015-09-21",
  "date_text": "2015 bis 2017",
  "title": "Zivilklage gegen Maxwell",
  "body": "Die Akten wurden ab 2019 in Schritten entsiegelt und brachten viele Namen ans Licht.",
  "source_title": "US-Justizministerium",
  "source_url": "https://www.justice.gov/epstein/doj-disclosures/court-records-v-maxwell-no-115-cv-07433-sdny-2015",
  "data": {
   "ergebnis": "Vergleich"
  }
 },
 {
  "id": "epstein-prozess-newyork",
  "part": "prozess",
  "sort": 50,
  "date_from": "2019-07-08",
  "date_text": "2019",
  "title": "USA gegen Epstein",
  "body": "Die Anklage lautete auf Sexhandel mit Minderjährigen. Sie endete mit seinem Tod.",
  "source_title": "Staatsanwaltschaft New York",
  "source_url": "https://www.justice.gov/usao-sdny/pr/jeffrey-epstein-charged-manhattan-federal-court-sex-trafficking-minors",
  "data": {
   "ergebnis": "Eingestellt"
  }
 },
 {
  "id": "epstein-prozess-maxwell",
  "part": "prozess",
  "sort": 60,
  "date_from": "2020-07-02",
  "date_text": "2020 bis 2025",
  "title": "USA gegen Maxwell",
  "body": "Schuldig in fünf von sechs Punkten. Berufung und Antrag beim Obersten Gerichtshof scheiterten.",
  "source_title": "Staatsanwaltschaft New York",
  "source_url": "https://www.justice.gov/usao-sdny/pr/ghislaine-maxwell-sentenced-20-years-prison-conspiring-jeffrey-epstein-sexually-abuse",
  "data": {
   "ergebnis": "20 Jahre Haft"
  }
 },
 {
  "id": "epstein-prozess-prinz",
  "part": "prozess",
  "sort": 70,
  "date_from": "2021-08-09",
  "date_text": "2021 bis 2022",
  "title": "Zivilklage gegen Prinz Andrew",
  "body": "Er zahlte und bestritt weiter jede Schuld. Ein Gericht hat den Vorwurf nie geklärt.",
  "source_title": "Al Jazeera",
  "source_url": "https://www.aljazeera.com/news/2026/2/24/epstein-files-the-arrests-and-the-resignations",
  "data": {
   "ergebnis": "Vergleich"
  }
 },
 {
  "id": "epstein-prozess-banken",
  "part": "prozess",
  "sort": 80,
  "date_from": "2022-11-24",
  "date_text": "2022 bis 2023",
  "title": "Betroffene gegen JPMorgan",
  "body": "290 Millionen Dollar für Betroffene, 75 Millionen für die Jungferninseln.",
  "source_title": "Wikipedia: Jeffrey Epstein",
  "source_url": "https://en.wikipedia.org/wiki/Jeffrey_Epstein",
  "data": {
   "ergebnis": "Vergleich"
  }
 },
 {
  "id": "epstein-prozess-staley",
  "part": "prozess",
  "sort": 90,
  "date_from": "2023-10-12",
  "date_text": "2023 bis 2025",
  "title": "Britische Aufsicht gegen Jes Staley",
  "body": "Ein Gericht bestätigte im Juni 2025, dass der frühere Chef von Barclays die Aufsicht leichtfertig über seine Nähe zu Epstein getäuscht hat.",
  "source_title": "Wikipedia: Jes Staley",
  "source_url": "https://en.wikipedia.org/wiki/Jes_Staley",
  "data": {
   "ergebnis": "Bestätigt"
  }
 },
 {
  "id": "epstein-prozess-uk",
  "part": "prozess",
  "sort": 100,
  "date_from": "2026-02-19",
  "date_text": "seit Februar 2026",
  "title": "Ermittlungen in Großbritannien",
  "body": "Gegen Andrew Mountbatten-Windsor und Peter Mandelson wird wegen Amtsmissbrauchs ermittelt. Beide bestreiten Fehlverhalten. Es gilt die Unschuldsvermutung.",
  "source_title": "Al Jazeera",
  "source_url": "https://www.aljazeera.com/news/2026/2/24/epstein-files-the-arrests-and-the-resignations",
  "data": {
   "ergebnis": "Offen"
  }
 },
 {
  "id": "epstein-prozess-norwegen",
  "part": "prozess",
  "sort": 110,
  "date_from": "2026-02-12",
  "date_text": "seit Februar 2026",
  "title": "Ermittlungen in Norwegen",
  "body": "Dem früheren Regierungschef Thorbjørn Jagland wird schwere Korruption vorgeworfen. Es gilt die Unschuldsvermutung.",
  "source_title": "Al Jazeera",
  "source_url": "https://www.aljazeera.com/news/2026/2/24/epstein-files-the-arrests-and-the-resignations",
  "data": {
   "ergebnis": "Offen"
  }
 },
 {
  "id": "epstein-mail-maxwell-schweigen",
  "part": "mail",
  "sort": 50,
  "date_from": "2015-01-10",
  "date_text": "Januar 2015",
  "title": "Wem nützt das Schweigen?",
  "body": "Der Anwalt warnt Maxwell, dass Epstein andere Interessen hat als sie.",
  "source_title": "Aufsichtsausschuss des US-Kongresses, über Jmail",
  "source_url": "https://jmail.world/thread/HOUSE_OVERSIGHT_030295",
  "data": {
   "teile": [
    {
     "wer": "Ghislaine Maxwell",
     "wann": "10. Januar 2015",
     "de": "Ich verstehe zu wenig von Verleumdung und anderen rechtlichen Gefahren und will nicht verklagt werden. […] Ich versuche, mich aus Prozessen herauszuhalten.",
     "en": "I am out of my depth to understanding defamation and other legal hazards and don't want to end up in a law suit [...] I am trying to stay out of litigation"
    },
    {
     "wer": "Philip Barden, Anwalt",
     "wann": "10. Januar 2015",
     "de": "[…] Epstein hat einen Interessenkonflikt mit dir und wird dein Schweigen wollen. Solange du angegriffen wirst, steht er weniger im Feuer.",
     "en": "[...] JE has a conflict with you and will want your silence as whilst you are being attacked there is less heat on him."
    },
    {
     "wer": "Philip Barden, Anwalt",
     "wann": "11. Januar 2015",
     "de": "Nichts zu sagen ist Selbstmord für den Ruf. […]",
     "en": "Saying nothing is reputational suicide. [...]"
    }
   ],
   "beleg": "belegt"
  }
 },
 {
  "id": "epstein-mail-mit-2019",
  "part": "mail",
  "sort": 110,
  "date_from": "2019-02-28",
  "date_text": "Februar 2019",
  "title": "Das MIT und das Geld",
  "body": "Joi Ito leitete das Media Lab am MIT. Ein halbes Jahr später trat er wegen dieser Spenden zurück.",
  "source_title": "Aufsichtsausschuss des US-Kongresses, über Jmail",
  "source_url": "https://jmail.world/thread/HOUSE_OVERSIGHT_025603",
  "data": {
   "teile": [
    {
     "wer": "Joi Ito",
     "wann": "28. Februar 2019",
     "de": "Hallo Jeffrey, […] nur zur Information: Das Geld von Leon Black konnten wir behalten, aber die 25.000 Dollar von deiner Stiftung gibt das MIT zurück. Tut mir leid.",
     "en": "Hey Jeffrey. [...] We were able to keep the Leon Black money, but the $25K from your foundation is getting bounced by MIT back to ASU. Sorry..."
    },
    {
     "wer": "Jeffrey Epstein",
     "wann": "28. Februar 2019",
     "de": "Kein Problem. Ich versuche, noch mehr von Black für dich zu bekommen.",
     "en": "No problem- Trying to get more black for you"
    },
    {
     "wer": "Joi Ito",
     "wann": "28. Februar 2019",
     "de": "Danke!",
     "en": "Thanks!"
    },
    {
     "wer": "Jeffrey Epstein",
     "wann": "4. März 2019",
     "de": "Schlimme Presse, tut mir leid. Anscheinend bin ich das Symbol für alles Übel. […]",
     "en": "brutal press.. sorry it seems im a symbol for all ills. [...]"
    }
   ],
   "beleg": "belegt"
  }
 },
 {
  "id": "epstein-mail-gemaelde-2019",
  "part": "mail",
  "sort": 150,
  "date_from": "2019-05-30",
  "date_text": "Mai 2019",
  "title": "Die Theorie vom Gemälde",
  "body": "Gemeint ist „Salvator Mundi“, 2017 für 450 Millionen Dollar versteigert. Dass der Verkauf eine versteckte Zahlung war, ist nur eine Vermutung aus dieser E-Mail. Belege fehlen.",
  "source_title": "Aufsichtsausschuss des US-Kongresses, über Jmail",
  "source_url": "https://jmail.world/thread/HOUSE_OVERSIGHT_031686",
  "data": {
   "teile": [
    {
     "wer": "Jeffrey Epstein",
     "wann": "30. Mai 2019",
     "de": "Ist es Zufall, dass der Russe, der das Haus in Palm Beach kaufte […], derselbe ist, der letztes Jahr ein Gemälde für 450 Millionen Dollar an MBS verkaufte? […]",
     "en": "is it a coincidence that the russian that bought the house in palm beach [...] is the same guy that sold a painting last year to mbs for 450 million dollars. [...]"
    },
    {
     "wer": "Michael Wolff",
     "wann": "30. Mai 2019",
     "de": "MBS hat ihn also bezahlt? Warum? Ideen?",
     "en": "So MBS was paying him off? Why? Ideas?"
    },
    {
     "wer": "Jeffrey Epstein",
     "wann": "30. Mai 2019",
     "de": "Zur Erinnerung: Trump hat sich beim Jemen über den Kongress hinweggesetzt.",
     "en": "reminder trump overuled congress on yemen ."
    },
    {
     "wer": "Michael Wolff",
     "wann": "30. Mai 2019",
     "de": "Du hast einen Kunstberater?",
     "en": "You have an art guy?"
    },
    {
     "wer": "Jeffrey Epstein",
     "wann": "30. Mai 2019",
     "de": "Hat den nicht jeder?",
     "en": "Doesn't everyone"
    }
   ],
   "beleg": "umstritten"
  }
 }
]
''';
