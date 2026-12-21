// The whole Epstein archive of jmail.world inside the Tresor: its sections,
// the script that swaps the visible words of a page for German ones, and the
// cutting of long passages for the translator.

/// One section of the archive.
class TresorArchivTeil {
  const TresorArchivTeil(this.id, this.name, this.satz, this.pfad);
  final String id;
  final String name;
  final String satz;
  final String pfad;
}

const tresorArchivUrl = 'https://jmail.world';

const tresorArchivTeile = <TresorArchivTeil>[
  TresorArchivTeil('mails', 'E-Mails', 'Rund 1,8 Millionen Nachrichten', '/'),
  TresorArchivTeil('chats', 'Nachrichten',
      'Kurznachrichten mit bekannten Namen', '/messages'),
  TresorArchivTeil('fotos', 'Fotos', 'Bilder aus den Freigaben', '/photos'),
  TresorArchivTeil('dokumente', 'Dokumente',
      'Gerichtsakten, Berichte und Anhänge mit Textsuche', '/drive'),
  TresorArchivTeil(
      'fluege', 'Flüge', 'Fluglisten und Strecken auf dem Globus', '/flights'),
  TresorArchivTeil(
      'kalender', 'Kalender', 'Was an welchem Tag geschah', '/calendar'),
  TresorArchivTeil(
      'kontakte', 'Kontakte', 'Wer mit ihm in Verbindung stand', '/jacebook'),
  TresorArchivTeil('bestellungen', 'Bestellungen',
      'Einkäufe, aus den E-Mails gelesen', '/jamazon'),
  TresorArchivTeil(
      'videos', 'Videos', 'Filmaufnahmen aus dem Archiv', '/jefftube'),
  TresorArchivTeil('lexikon', 'Lexikon',
      'Artikel über die Personen, von einer KI geschrieben', '/wiki'),
  TresorArchivTeil('ton', 'Ton', 'Aufnahmen aus dem Archiv', '/jotify'),
];

/// Whether an address belongs to the archive and may open inside the page.
bool tresorArchivEigen(String url) {
  final u = Uri.tryParse(url);
  return u != null &&
      u.scheme == 'https' &&
      (u.host == 'jmail.world' || u.host == 'www.jmail.world');
}

/// Cuts a long passage at sentence ends into pieces the translator takes.
List<String> tresorTeileText(String text, {int hoechstens = 1500}) {
  final teile = <String>[];
  var rest = text.trim();
  while (rest.length > hoechstens) {
    final stueck = rest.substring(0, hoechstens);
    var schnitt = stueck.lastIndexOf(RegExp(r'[.!?\n]\s'));
    if (schnitt < hoechstens ~/ 3) schnitt = stueck.lastIndexOf(' ');
    if (schnitt < hoechstens ~/ 3) schnitt = hoechstens - 1;
    // Never cut a character in two that takes two code units.
    final z = rest.codeUnitAt(schnitt);
    if (z >= 0xD800 && z <= 0xDBFF) schnitt--;
    teile.add(rest.substring(0, schnitt + 1).trim());
    rest = rest.substring(schnitt + 1).trim();
  }
  if (rest.isNotEmpty) teile.add(rest);
  return teile;
}

/// Groups pieces so that each group fits into one request.
List<List<String>> tresorGruppiere(List<String> texte,
    {int stueck = 20, int zeichen = 5500}) {
  final gruppen = <List<String>>[];
  var laenge = 0;
  for (final t in texte) {
    if (gruppen.isEmpty ||
        gruppen.last.length >= stueck ||
        laenge + t.length > zeichen) {
      gruppen.add([]);
      laenge = 0;
    }
    gruppen.last.add(t);
    laenge += t.length;
  }
  return gruppen;
}

/// The passages of a message from the page, or null when it does not come
/// from our own script ([zeichen] is only known there) or is out of bounds.
List<String>? tresorSeitenTexte(Object? m, String zeichen) {
  if (m is! Map || m['z'] != zeichen || m['id'] is! int) return null;
  final t = m['texte'];
  if (t is! List || t.isEmpty || t.length > 20) return null;
  if (t.any((e) => e is! String)) return null;
  final texte = t.cast<String>();
  final laenge = texte.fold<int>(0, (n, e) => n + e.length);
  return laenge > 60000 ? null : texte;
}

/// The page script with the secret mark of this page load.
String tresorUebersetzerFuer(String zeichen) =>
    tresorUebersetzerJs.replaceFirst('WB_ZEICHEN', zeichen);

/// Runs inside the page. It collects the words that come into view, sends
/// them to the app (channel WbDe) and puts the German ones in their place.
/// Icon fonts, addresses and form fields stay as they are.
const tresorUebersetzerJs = r'''
(function () {
  if (window.__wbDe) { window.__wbDe.an(); return; }
  var zustand = new WeakMap(), wartende = new Map(), warte = [], offen = {}, merk = {};
  var kanal = window.WbDe, zeichen = 'WB_ZEICHEN';
  var nr = 0, aktiv = true, timer = null, wurzeln = [];
  function tabu(el) {
    if (!el || !el.closest) return true;
    if (el.closest('script,style,noscript,textarea,input,select,code,svg,[translate="no"],[contenteditable="true"]')) return true;
    if (el.closest('.material-icons,.material-icons-outlined,.material-symbols-outlined,.material-symbols-rounded,.google-symbols')) return true;
    return /material (icons|symbols)|google symbols/i.test(getComputedStyle(el).fontFamily);
  }
  function lohnt(t) {
    t = t.trim();
    return t.length > 1 && /[A-Za-z]{2}/.test(t) && !/^(https?:\S+|www\.\S+|<?\S+@\S+>?)$/.test(t);
  }
  var blick = new IntersectionObserver(function (liste) {
    liste.forEach(function (e) {
      if (!e.isIntersecting) return;
      blick.unobserve(e.target);
      var ks = wartende.get(e.target) || [];
      wartende.delete(e.target);
      ks.forEach(stelleAn);
    });
  }, { rootMargin: '500px 0px' });
  function stelleAn(k) {
    if (!aktiv || !k.isConnected || !lohnt(k.nodeValue)) return;
    var roh = k.nodeValue, kern = roh.trim();
    if (merk[kern] !== undefined) { setze(k, roh, merk[kern]); return; }
    warte.push([k, roh, kern]);
    if (!timer) timer = setTimeout(schicke, 250);
  }
  function sammle(wurzel) {
    if (!aktiv || !wurzel) return;
    var liste = [];
    (function gehe(k) {
      if (k.nodeType === 3) { liste.push(k); return; }
      if (k.shadowRoot) { beobachte(k.shadowRoot); gehe(k.shadowRoot); }
      if (k.nodeType === 1 && k.placeholder && lohnt(k.placeholder)) feld(k);
      for (var c = k.firstChild; c; c = c.nextSibling) gehe(c);
    })(wurzel);
    liste.forEach(function (k) {
      var z = zustand.get(k), p = k.parentElement;
      if (z && (k.nodeValue === z.de || k.nodeValue === z.en)) return;
      if (!lohnt(k.nodeValue) || tabu(p)) return;
      zustand.set(k, { en: k.nodeValue, de: k.nodeValue });
      if (!wartende.has(p)) wartende.set(p, []);
      wartende.get(p).push(k);
      blick.observe(p);
    });
  }
  var felder = [];
  function feld(el) {
    if (el.__wbEn) return;
    el.__wbEn = el.placeholder; felder.push(el);
    warte.push([null, el.__wbEn, el.__wbEn.trim(), el]);
    if (!timer) timer = setTimeout(schicke, 250);
  }
  function setze(k, roh, de) {
    if (k.nodeValue !== roh) return;
    var neu = roh.match(/^\s*/)[0] + de + roh.match(/\s*$/)[0];
    zustand.set(k, { en: roh, de: neu });
    k.nodeValue = neu;
  }
  function trage(e) {
    var de = merk[e[2]];
    if (!aktiv || de === undefined) return;
    if (e[3]) e[3].placeholder = de; else setze(e[0], e[1], de);
  }
  function schicke() {
    timer = null;
    var texte = [], da = {}, zahl = 0;
    offen[++nr] = [];
    while (warte.length && texte.length < 20 && zahl < 4000) {
      var e = warte.shift();
      if (e[0] && !e[0].isConnected) continue;
      if (merk[e[2]] !== undefined) { trage(e); continue; }
      if (!da[e[2]]) { da[e[2]] = true; texte.push(e[2]); zahl += e[2].length; }
      offen[nr].push(e);
    }
    if (texte.length) kanal.postMessage(JSON.stringify({ z: zeichen, id: nr, texte: texte })); else delete offen[nr];
    if (warte.length) timer = setTimeout(schicke, 400);
  }
  function beobachte(w) {
    if (wurzeln.indexOf(w) >= 0) return;
    wurzeln.push(w);
    new MutationObserver(function (m) {
      m.forEach(function (x) {
        if (x.type === 'characterData') sammle(x.target);
        else x.addedNodes.forEach(sammle);
      });
    }).observe(w, { childList: true, subtree: true, characterData: true });
  }
  window.__wbDe = {
    fertig: function (id, texte, deutsch) {
      texte.forEach(function (t, i) { if (deutsch[i]) merk[t] = deutsch[i]; });
      (offen[id] || []).forEach(function (e) {
        // Not translated: may be tried again when it comes into view anew.
        if (merk[e[2]] === undefined && e[0]) zustand.delete(e[0]);
        trage(e);
      });
      delete offen[id];
    },
    an: function () {
      aktiv = true;
      felder.forEach(function (f) { if (merk[f.__wbEn.trim()]) f.placeholder = merk[f.__wbEn.trim()]; });
      sammle(document.body);
    },
    aus: function () {
      aktiv = false; warte = []; wartende.clear();
      felder.forEach(function (f) { f.placeholder = f.__wbEn; });
      [document.body].concat(wurzeln).forEach(function (w) {
        var g = document.createTreeWalker(w, NodeFilter.SHOW_TEXT), n;
        while ((n = g.nextNode())) {
          var z = zustand.get(n);
          if (z && n.nodeValue === z.de) n.nodeValue = z.en;
          zustand.delete(n);
        }
      });
    }
  };
  beobachte(document.body);
  sammle(document.body);
})();
''';
