// Image workshop on the device (Weltenbibliothek 7.0, items 11-14):
// edit (Photopea), shrink (Squoosh), cut out (remove.bg) and paint away
// (Cleanup.pictures). Everything runs locally in plain Dart, no upload, no
// account, no paid model.
//
// The work happens on a simple RGBA buffer so the steps are easy to test.
// The `image` package only decodes, resizes and encodes.

import 'dart:collection';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Pixels as RGBA bytes, row by row.
class Rgba {
  Rgba(this.breite, this.hoehe, this.daten)
      : assert(daten.length == breite * hoehe * 4);

  factory Rgba.leer(int breite, int hoehe) =>
      Rgba(breite, hoehe, Uint8List(breite * hoehe * 4));

  final int breite;
  final int hoehe;
  final Uint8List daten;

  Rgba kopie() => Rgba(breite, hoehe, Uint8List.fromList(daten));

  int index(int x, int y) => (y * breite + x) * 4;
}

class BildFehler implements Exception {
  const BildFehler(this.meldung);
  final String meldung;
  @override
  String toString() => meldung;
}

/// Longest side the workshop works with. Phone photos are larger; this keeps
/// every step quick and the memory low.
const kArbeitsSeite = 1600;

img.Image _decode(Uint8List bytes) {
  img.Image? i;
  try {
    i = img.decodeImage(bytes);
  } catch (_) {
    // Broken or unknown files may also throw inside the decoder.
    i = null;
  }
  if (i == null) {
    throw const BildFehler('Dieses Bild kann ich nicht öffnen. Nimm bitte ein '
        'JPG-, PNG- oder WebP-Bild.');
  }
  return i;
}

img.Image _verkleinert(img.Image i, int maxSeite) {
  if (i.width <= maxSeite && i.height <= maxSeite) return i;
  return i.width >= i.height
      ? img.copyResize(i,
          width: maxSeite, interpolation: img.Interpolation.average)
      : img.copyResize(i,
          height: maxSeite, interpolation: img.Interpolation.average);
}

Rgba _ausImage(img.Image i) {
  final vier = i.numChannels == 4 && i.format == img.Format.uint8
      ? i
      : i.convert(format: img.Format.uint8, numChannels: 4, alpha: 255);
  return Rgba(vier.width, vier.height,
      Uint8List.fromList(vier.getBytes(order: img.ChannelOrder.rgba)));
}

img.Image _zuImage(Rgba b) => img.Image.fromBytes(
      width: b.breite,
      height: b.hoehe,
      bytes: Uint8List.fromList(b.daten).buffer,
      numChannels: 4,
      order: img.ChannelOrder.rgba,
    );

/// Opens a photo for the workshop, at most [maxSeite] pixels on its long
/// side. Turns photos the right way up if the camera stored a rotation.
Rgba bildLaden(Uint8List bytes, {int maxSeite = kArbeitsSeite}) {
  final roh = _decode(bytes);
  final gedreht = img.bakeOrientation(roh);
  return _ausImage(_verkleinert(gedreht, maxSeite));
}

Uint8List alsPng(Rgba b) => Uint8List.fromList(img.encodePng(_zuImage(b)));

Uint8List alsJpg(Rgba b, {int qualitaet = 85}) {
  // JPG has no transparency: put it on white.
  final weiss = b.kopie();
  final d = weiss.daten;
  for (var i = 0; i < d.length; i += 4) {
    final a = d[i + 3] / 255;
    if (a < 1) {
      d[i] = (d[i] * a + 255 * (1 - a)).round();
      d[i + 1] = (d[i + 1] * a + 255 * (1 - a)).round();
      d[i + 2] = (d[i + 2] * a + 255 * (1 - a)).round();
      d[i + 3] = 255;
    }
  }
  return Uint8List.fromList(img.encodeJpg(_zuImage(weiss), quality: qualitaet));
}

// ---------------------------------------------------------------------------
// Edit
// ---------------------------------------------------------------------------

int _klemm(num v) => v < 0 ? 0 : (v > 255 ? 255 : v.round());

/// All sliders from -100 to 100, 0 = unchanged.
class Anpassung {
  const Anpassung({
    this.helligkeit = 0,
    this.kontrast = 0,
    this.saettigung = 0,
    this.waerme = 0,
  });
  final double helligkeit;
  final double kontrast;
  final double saettigung;
  final double waerme;

  bool get neutral =>
      helligkeit == 0 && kontrast == 0 && saettigung == 0 && waerme == 0;
}

Rgba anpassen(Rgba b, Anpassung a) {
  final out = b.kopie();
  if (a.neutral) return out;
  final d = out.daten;
  final hell = a.helligkeit * 1.28;
  // Contrast curve around the middle grey, as in common editors.
  final k = a.kontrast * 2.55;
  final kf = (259 * (k + 255)) / (255 * (259 - k));
  final s = 1 + a.saettigung / 100;
  final w = a.waerme * 0.3;
  for (var i = 0; i < d.length; i += 4) {
    var r = d[i] + hell + w;
    var g = d[i + 1] + hell;
    var bl = d[i + 2] + hell - w;
    r = kf * (r - 128) + 128;
    g = kf * (g - 128) + 128;
    bl = kf * (bl - 128) + 128;
    final grau = 0.299 * r + 0.587 * g + 0.114 * bl;
    d[i] = _klemm(grau + (r - grau) * s);
    d[i + 1] = _klemm(grau + (g - grau) * s);
    d[i + 2] = _klemm(grau + (bl - grau) * s);
  }
  return out;
}

enum BildFilter { keiner, schwarzweiss, sepia, negativ, schaerfen, weich }

const kFilterNamen = {
  BildFilter.keiner: 'Ohne',
  BildFilter.schwarzweiss: 'Schwarzweiß',
  BildFilter.sepia: 'Sepia',
  BildFilter.negativ: 'Negativ',
  BildFilter.schaerfen: 'Schärfer',
  BildFilter.weich: 'Weicher',
};

Rgba filtern(Rgba b, BildFilter f) {
  switch (f) {
    case BildFilter.keiner:
      return b.kopie();
    case BildFilter.schaerfen:
      return _falten(b, const [0, -1, 0, -1, 5, -1, 0, -1, 0], 1);
    case BildFilter.weich:
      return _falten(b, const [1, 2, 1, 2, 4, 2, 1, 2, 1], 16);
    case BildFilter.schwarzweiss:
    case BildFilter.sepia:
    case BildFilter.negativ:
      final out = b.kopie();
      final d = out.daten;
      for (var i = 0; i < d.length; i += 4) {
        final r = d[i], g = d[i + 1], bl = d[i + 2];
        if (f == BildFilter.negativ) {
          d[i] = 255 - r;
          d[i + 1] = 255 - g;
          d[i + 2] = 255 - bl;
        } else if (f == BildFilter.schwarzweiss) {
          final y = _klemm(0.299 * r + 0.587 * g + 0.114 * bl);
          d[i] = y;
          d[i + 1] = y;
          d[i + 2] = y;
        } else {
          d[i] = _klemm(0.393 * r + 0.769 * g + 0.189 * bl);
          d[i + 1] = _klemm(0.349 * r + 0.686 * g + 0.168 * bl);
          d[i + 2] = _klemm(0.272 * r + 0.534 * g + 0.131 * bl);
        }
      }
      return out;
  }
}

Rgba _falten(Rgba b, List<int> kern, int teiler) {
  final out = b.kopie();
  final w = b.breite, h = b.hoehe, s = b.daten, d = out.daten;
  for (var y = 1; y < h - 1; y++) {
    for (var x = 1; x < w - 1; x++) {
      for (var c = 0; c < 3; c++) {
        var sum = 0;
        var k = 0;
        for (var dy = -1; dy <= 1; dy++) {
          for (var dx = -1; dx <= 1; dx++) {
            sum += s[((y + dy) * w + x + dx) * 4 + c] * kern[k++];
          }
        }
        d[(y * w + x) * 4 + c] = _klemm(sum / teiler);
      }
    }
  }
  return out;
}

/// Quarter turn to the right.
Rgba drehen(Rgba b) {
  final out = Rgba.leer(b.hoehe, b.breite);
  for (var y = 0; y < b.hoehe; y++) {
    for (var x = 0; x < b.breite; x++) {
      final nx = b.hoehe - 1 - y;
      final ny = x;
      final q = b.index(x, y), z = out.index(nx, ny);
      for (var c = 0; c < 4; c++) {
        out.daten[z + c] = b.daten[q + c];
      }
    }
  }
  return out;
}

/// Mirror left to right.
Rgba spiegeln(Rgba b) {
  final out = Rgba.leer(b.breite, b.hoehe);
  for (var y = 0; y < b.hoehe; y++) {
    for (var x = 0; x < b.breite; x++) {
      final q = b.index(x, y), z = out.index(b.breite - 1 - x, y);
      for (var c = 0; c < 4; c++) {
        out.daten[z + c] = b.daten[q + c];
      }
    }
  }
  return out;
}

/// Cuts the largest centred part with the side ratio [breite]:[hoehe].
Rgba zuschneiden(Rgba b, int breite, int hoehe) {
  final ziel = breite / hoehe;
  var w = b.breite, h = b.hoehe;
  if (w / h > ziel) {
    w = (h * ziel).round();
  } else {
    h = (w / ziel).round();
  }
  final x0 = (b.breite - w) ~/ 2, y0 = (b.hoehe - h) ~/ 2;
  final out = Rgba.leer(w, h);
  for (var y = 0; y < h; y++) {
    final q = b.index(x0, y0 + y);
    out.daten.setRange(y * w * 4, (y + 1) * w * 4, b.daten, q);
  }
  return out;
}

// ---------------------------------------------------------------------------
// Shrink
// ---------------------------------------------------------------------------

enum BildFormat { jpg, png }

class Verkleinert {
  const Verkleinert(this.bytes, this.breite, this.hoehe, this.format);
  final Uint8List bytes;
  final int breite;
  final int hoehe;
  final BildFormat format;
}

class VerkleinerAuftrag {
  const VerkleinerAuftrag(
      this.bytes, this.maxSeite, this.qualitaet, this.format);
  final Uint8List bytes;
  final int maxSeite;
  final int qualitaet;
  final BildFormat format;
}

/// Top-level so it can run in an isolate with `compute`.
Verkleinert verkleinern(VerkleinerAuftrag a) {
  final roh = img.bakeOrientation(_decode(a.bytes));
  final klein = _verkleinert(roh, a.maxSeite);
  final bytes = a.format == BildFormat.png
      ? img.encodePng(klein, level: 9)
      : img.encodeJpg(
          klein.hasAlpha ? _zuImage(_aufWeiss(_ausImage(klein))) : klein,
          quality: a.qualitaet.clamp(10, 100));
  return Verkleinert(
      Uint8List.fromList(bytes), klein.width, klein.height, a.format);
}

Rgba _aufWeiss(Rgba b) {
  final d = b.daten;
  for (var i = 0; i < d.length; i += 4) {
    final a = d[i + 3] / 255;
    for (var c = 0; c < 3; c++) {
      d[i + c] = (d[i + c] * a + 255 * (1 - a)).round();
    }
    d[i + 3] = 255;
  }
  return b;
}

/// "1,2 MB" or "380 KB".
String groesseText(int bytes) {
  if (bytes >= 1000000) {
    return '${(bytes / 1000000).toStringAsFixed(1).replaceAll('.', ',')} MB';
  }
  return '${(bytes / 1000).ceil()} KB';
}

// ---------------------------------------------------------------------------
// Cut out
// ---------------------------------------------------------------------------

int _abstand(Uint8List d, int i, int r, int g, int b) {
  final dr = d[i] - r, dg = d[i + 1] - g, db = d[i + 2] - b;
  // Weighted like the eye: green counts most.
  return (2 * dr * dr + 4 * dg * dg + 3 * db * db);
}

/// Grows a region from [start] pixels over neighbours whose colour is close
/// to the colour of the pixel the region started at. Returns 1 for every
/// pixel of the region.
Uint8List _fluten(Rgba b, Iterable<int> start, int toleranz) {
  final w = b.breite, h = b.hoehe, d = b.daten;
  final drin = Uint8List(w * h);
  final keimR = Int32List(w * h),
      keimG = Int32List(w * h),
      keimB = Int32List(w * h);
  // 0..100 to a squared, weighted colour distance.
  final grenze = math.pow(toleranz * 2.2, 2) * 9;
  final schlange = Queue<int>();
  for (final p in start) {
    if (drin[p] == 1 || d[p * 4 + 3] == 0) {
      if (d[p * 4 + 3] == 0) drin[p] = 1;
      continue;
    }
    drin[p] = 1;
    keimR[p] = d[p * 4];
    keimG[p] = d[p * 4 + 1];
    keimB[p] = d[p * 4 + 2];
    schlange.add(p);
  }
  while (schlange.isNotEmpty) {
    final p = schlange.removeFirst();
    final x = p % w, y = p ~/ w;
    final r = keimR[p], g = keimG[p], bl = keimB[p];
    for (var n = 0; n < 4; n++) {
      final nx = n == 0 ? x - 1 : (n == 1 ? x + 1 : x);
      final ny = n == 2 ? y - 1 : (n == 3 ? y + 1 : y);
      if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
      final q = ny * w + nx;
      if (drin[q] == 1) continue;
      if (_abstand(d, q * 4, r, g, bl) > grenze) continue;
      drin[q] = 1;
      // Let the reference colour drift slowly so soft gradients are followed.
      keimR[q] = (r * 3 + d[q * 4]) ~/ 4;
      keimG[q] = (g * 3 + d[q * 4 + 1]) ~/ 4;
      keimB[q] = (bl * 3 + d[q * 4 + 2]) ~/ 4;
      schlange.add(q);
    }
  }
  return drin;
}

Rgba _ausstanzen(Rgba b, Uint8List weg) {
  final out = b.kopie();
  final w = b.breite, h = b.hoehe, d = out.daten;
  for (var p = 0; p < w * h; p++) {
    if (weg[p] == 1) {
      d[p * 4 + 3] = 0;
      continue;
    }
    // Soft edge: kept pixels next to removed ones get half transparency.
    final x = p % w, y = p ~/ w;
    var nachbarn = 0;
    if (x > 0 && weg[p - 1] == 1) nachbarn++;
    if (x < w - 1 && weg[p + 1] == 1) nachbarn++;
    if (y > 0 && weg[p - w] == 1) nachbarn++;
    if (y < h - 1 && weg[p + w] == 1) nachbarn++;
    if (nachbarn > 0) {
      d[p * 4 + 3] = (d[p * 4 + 3] * (1 - nachbarn * 0.18)).round();
    }
  }
  return out;
}

class FreistellAuftrag {
  const FreistellAuftrag(this.bild, this.toleranz, {this.punktX, this.punktY});
  final Rgba bild;

  /// 0..100: how different a colour may be and still count as background.
  final int toleranz;

  /// When set, only the area around this pixel is removed (magic eraser),
  /// otherwise the background seen from all four edges.
  final int? punktX;
  final int? punktY;
}

/// Removes an even background seen from the edges, or one area around a
/// tapped point. Top-level for `compute`.
Rgba freistellen(FreistellAuftrag a) {
  final b = a.bild;
  final w = b.breite, h = b.hoehe;
  final Iterable<int> start;
  if (a.punktX != null && a.punktY != null) {
    final x = a.punktX!.clamp(0, w - 1), y = a.punktY!.clamp(0, h - 1);
    start = [y * w + x];
  } else {
    start = [
      for (var x = 0; x < w; x++) ...[x, (h - 1) * w + x],
      for (var y = 1; y < h - 1; y++) ...[y * w, y * w + w - 1],
    ];
  }
  return _ausstanzen(b, _fluten(b, start, a.toleranz));
}

/// Share of fully transparent pixels, 0..1.
double durchsichtigAnteil(Rgba b) {
  var n = 0;
  for (var i = 3; i < b.daten.length; i += 4) {
    if (b.daten[i] == 0) n++;
  }
  return n / (b.breite * b.hoehe);
}

// ---------------------------------------------------------------------------
// Paint away
// ---------------------------------------------------------------------------

class WegmalAuftrag {
  const WegmalAuftrag(this.bild, this.maske);
  final Rgba bild;

  /// 1 for every pixel to fill, one byte per pixel.
  final Uint8List maske;
}

/// Fills the painted pixels from their surroundings, from the outside in,
/// then smooths the filled part a little so no rings show. Good for small
/// things on calm ground (a spot, a cable, a stranger far away); large
/// objects on busy ground leave a soft smear. Top-level for `compute`.
Rgba wegmalen(WegmalAuftrag a) {
  final b = a.bild.kopie();
  final w = b.breite, h = b.hoehe, d = b.daten;
  if (a.maske.length != w * h) {
    throw const BildFehler('Die Markierung passt nicht zum Bild.');
  }
  final offen = Uint8List.fromList(a.maske);
  var rest = offen.where((v) => v == 1).length;
  if (rest == 0) return b;
  if (rest == w * h) {
    throw const BildFehler('Lass etwas vom Bild unmarkiert, sonst fehlt die '
        'Umgebung zum Auffüllen.');
  }
  final gefuellt = Uint8List.fromList(a.maske);
  // Onion peeling: each round fills the open pixels that touch known ones.
  while (rest > 0) {
    final runde = <int>[];
    final werte = <int>[];
    for (var p = 0; p < w * h; p++) {
      if (offen[p] == 0) continue;
      final x = p % w, y = p ~/ w;
      var r = 0, g = 0, bl = 0, al = 0, n = 0;
      for (var dy = -1; dy <= 1; dy++) {
        for (var dx = -1; dx <= 1; dx++) {
          if (dx == 0 && dy == 0) continue;
          final nx = x + dx, ny = y + dy;
          if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
          final q = ny * w + nx;
          if (offen[q] == 1) continue;
          r += d[q * 4];
          g += d[q * 4 + 1];
          bl += d[q * 4 + 2];
          al += d[q * 4 + 3];
          n++;
        }
      }
      if (n == 0) continue;
      runde.add(p);
      werte
        ..add(r ~/ n)
        ..add(g ~/ n)
        ..add(bl ~/ n)
        ..add(al ~/ n);
    }
    if (runde.isEmpty) break;
    for (var k = 0; k < runde.length; k++) {
      final p = runde[k];
      d.setRange(p * 4, p * 4 + 4, werte, k * 4);
      offen[p] = 0;
    }
    rest -= runde.length;
  }
  // A few smoothing passes inside the filled part only.
  for (var pass = 0; pass < 6; pass++) {
    final kopie = Uint8List.fromList(d);
    for (var p = 0; p < w * h; p++) {
      if (gefuellt[p] == 0) continue;
      final x = p % w, y = p ~/ w;
      for (var c = 0; c < 3; c++) {
        var sum = 0, n = 0;
        for (var dy = -1; dy <= 1; dy++) {
          for (var dx = -1; dx <= 1; dx++) {
            final nx = x + dx, ny = y + dy;
            if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
            sum += kopie[(ny * w + nx) * 4 + c];
            n++;
          }
        }
        d[p * 4 + c] = sum ~/ n;
      }
    }
  }
  return b;
}

/// Mask from brush dabs: centres in image pixels and one radius.
Uint8List maskeAusPunkten(int breite, int hoehe, List<int> punkte, int radius) {
  final m = Uint8List(breite * hoehe);
  final r2 = radius * radius;
  for (var k = 0; k + 1 < punkte.length; k += 2) {
    final cx = punkte[k], cy = punkte[k + 1];
    for (var y = math.max(0, cy - radius);
        y <= math.min(hoehe - 1, cy + radius);
        y++) {
      for (var x = math.max(0, cx - radius);
          x <= math.min(breite - 1, cx + radius);
          x++) {
        final dx = x - cx, dy = y - cy;
        if (dx * dx + dy * dy <= r2) m[y * breite + x] = 1;
      }
    }
  }
  return m;
}

// ---------------------------------------------------------------------------
// Helpers for the screens
// ---------------------------------------------------------------------------

/// Smaller copy for a quick preview (box average), at most [maxSeite].
Rgba verkleinernRgba(Rgba b, int maxSeite) {
  final f = math.max(b.breite, b.hoehe) / maxSeite;
  if (f <= 1) return b.kopie();
  final w = math.max(1, (b.breite / f).round());
  final h = math.max(1, (b.hoehe / f).round());
  final out = Rgba.leer(w, h);
  for (var y = 0; y < h; y++) {
    final y0 = (y * b.hoehe / h).floor();
    final y1 = math.max(y0 + 1, ((y + 1) * b.hoehe / h).floor());
    for (var x = 0; x < w; x++) {
      final x0 = (x * b.breite / w).floor();
      final x1 = math.max(x0 + 1, ((x + 1) * b.breite / w).floor());
      var r = 0, g = 0, bl = 0, a = 0, n = 0;
      for (var yy = y0; yy < y1; yy++) {
        for (var xx = x0; xx < x1; xx++) {
          final i = (yy * b.breite + xx) * 4;
          r += b.daten[i];
          g += b.daten[i + 1];
          bl += b.daten[i + 2];
          a += b.daten[i + 3];
          n++;
        }
      }
      final z = (y * w + x) * 4;
      out.daten[z] = r ~/ n;
      out.daten[z + 1] = g ~/ n;
      out.daten[z + 2] = bl ~/ n;
      out.daten[z + 3] = a ~/ n;
    }
  }
  return out;
}

class BearbeitAuftrag {
  const BearbeitAuftrag(this.bild, this.anpassung, this.filter);
  final Rgba bild;
  final Anpassung anpassung;
  final BildFilter filter;
}

/// Sliders and filter in one step. Top-level for `compute`.
Rgba bearbeiten(BearbeitAuftrag a) =>
    filtern(anpassen(a.bild, a.anpassung), a.filter);

/// [bildLaden] with one argument, for `compute`.
Rgba bildLadenAuftrag(Uint8List bytes) => bildLaden(bytes);

/// Finished picture as file bytes. Top-level for `compute`.
Uint8List alsPngAuftrag(Rgba b) => alsPng(b);
