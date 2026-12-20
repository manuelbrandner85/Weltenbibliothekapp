// Free pictures for articles from Wikimedia Commons, each with its credit.
const API = 'https://commons.wikimedia.org/w/api.php';

const plain = (html) => String(html || '').replace(/<[^>]*>/g, ' ')
  .replace(/&amp;/g, '&').replace(/&quot;/g, '"').replace(/&#0?39;/g, "'").replace(/&nbsp;/g, ' ')
  .replace(/\s+/g, ' ').trim();

/** One Commons page -> { url, thumb, title, credit, page }, or null. */
export function imageFromPage(p) {
  const i = p?.imageinfo?.[0];
  if (!i || !/^image\/(jpeg|png|webp)$/.test(i.mime || '')) return null;
  // Too small or a very long strip looks bad at the top of an article.
  if (!(i.width >= 800) || !(i.height >= 400) || i.width / i.height > 3 || i.height / i.width > 2) return null;
  const meta = i.extmetadata || {};
  const license = plain(meta.LicenseShortName?.value).slice(0, 40);
  const author = plain(meta.Artist?.value).slice(0, 80) || 'Unbekannt';
  if (!license || !/^https:\/\/upload\.wikimedia\.org\//.test(i.thumburl || '')) return null;
  return {
    url: i.thumburl,
    title: String(p.title || '').replace(/^File:/, '').replace(/\.\w+$/, '').replace(/_/g, ' ').slice(0, 120),
    credit: `Bild: ${author}. Lizenz: ${license}. Quelle: Wikimedia Commons`,
    page: i.descriptionurl || '',
  };
}

export async function searchArticleImages(q, fetcher = fetch) {
  const u = `${API}?action=query&generator=search&gsrnamespace=6&gsrlimit=30`
    + `&gsrsearch=${encodeURIComponent(`${q} filetype:bitmap`)}`
    + '&prop=imageinfo&iiprop=url|mime|size|extmetadata&iiextmetadatafilter=LicenseShortName|Artist'
    + '&iiurlwidth=1280&format=json';
  const r = await fetcher(u, { headers: { 'User-Agent': 'ArticleImageSearch/1.0' }, signal: AbortSignal.timeout(10000) });
  if (!r.ok) throw new Error(`commons ${r.status}`);
  const pages = Object.values((await r.json())?.query?.pages || {});
  return pages.sort((a, b) => (a.index || 0) - (b.index || 0)).map(imageFromPage).filter(Boolean).slice(0, 18);
}

/** Picture address an article may carry: https, or '' to take it away. */
export function articleImage(value) {
  const s = String(value ?? '').trim();
  if (!s) return { ok: true, value: null };
  return /^https:\/\/[^\s"'<>]+$/.test(s) && s.length <= 900 ? { ok: true, value: s } : { ok: false };
}
