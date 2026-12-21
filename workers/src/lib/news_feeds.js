// News feeds behind GET /api/rss/aggregate, in three groups. Every group is
// its own request, so the number of subrequests stays small.
//
// full: the feed carries whole articles, so the topic may stand anywhere in one.
// en: English site, asked with the English topic as well.
// search: the site searches its whole stock and answers as a feed. Only sites
// whose robots.txt allows it; all others contribute their newest entries.
export const NEWS_FEEDS = {
  medien: [
    { name: 'Spiegel', url: 'https://www.spiegel.de/schlagzeilen/index.rss', lens: 'establishment-left' },
    { name: 'FAZ', url: 'https://www.faz.net/rss/aktuell/', lens: 'establishment-right' },
    { name: 'Welt', url: 'https://www.welt.de/feeds/latest.rss', lens: 'establishment-right' },
    { name: 'Tichys', url: 'https://www.tichyseinblick.de/feed/', lens: 'alt-right' },
    { name: 'NachDenkSeiten', url: 'https://www.nachdenkseiten.de/?feed=rss2', lens: 'alt-left' },
    { name: 'Telepolis', url: 'https://www.telepolis.de/news-atom.xml', lens: 'alt' },
    { name: 'BBC', url: 'https://feeds.bbci.co.uk/news/world/rss.xml', lens: 'establishment' },
    { name: 'Guardian', url: 'https://www.theguardian.com/world/rss', lens: 'establishment-left' },
  ],
  stimmen: [
    { name: 'Multipolar', url: 'https://multipolar-magazin.de/atom-artikel.xml', full: true },
    { name: 'Multipolar Meldungen', url: 'https://multipolar-magazin.de/atom-meldungen.xml', full: true },
    { name: 'Overton-Magazin', search: 'https://overton-magazin.de/?feed=rss2&s=', full: true },
    { name: 'Manova', url: 'https://www.manova.news/artikel.atom', full: true },
    { name: 'Apolut', url: 'https://apolut.net/rss/', full: true },
    { name: 'uncut-news', url: 'https://uncut-news.ch/feed/', full: true },
    { name: 'WhoWhatWhy', url: 'https://whowhatwhy.org/feed/', full: true, en: true },
    { name: 'Kennedys and King', url: 'https://www.kennedysandking.com/john-f-kennedy-articles?format=feed&type=rss', full: true, en: true },
    { name: 'Corbett Report', search: 'https://corbettreport.com/?feed=rss2&s=', full: true, en: true },
    { name: 'Graham Hancock', url: 'https://grahamhancock.com/feed/', full: true, en: true, ttl: 3600 },
    { name: 'AE911Truth', search: 'https://www.ae911truth.org/?feed=rss2&s=', full: true, en: true },
    { name: 'MUFON', url: 'https://mufon.com/feed/', full: true, en: true },
  ].map((f) => ({ ...f, lens: 'stimmen' })),
  archive: [
    { name: 'The Black Vault', url: 'https://www.theblackvault.com/documentarchive/feed/', full: true, en: true },
    { name: 'National Security Archive', search: 'https://unredacted.com/?feed=rss2&s=', full: true, en: true },
    { name: 'MuckRock', url: 'https://www.muckrock.com/news/feeds/', full: true, en: true },
  ].map((f) => ({ ...f, lens: 'archiv' })),
};
