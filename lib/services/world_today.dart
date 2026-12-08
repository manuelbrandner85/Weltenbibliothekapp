// What happened on earth today: earthquakes (USGS), natural events (NASA
// EONET) and NASA's newest picture of the whole earth. Nothing is made up:
// without an answer from the source the list stays empty.

import '../screens/materie/kaninchenbau/services/kb_result.dart';

class WorldEvent {
  const WorldEvent({
    required this.title,
    required this.source,
    required this.when,
    required this.lat,
    required this.lon,
    required this.url,
  });

  final String title;
  final String source;
  final DateTime when;
  final double lat;
  final double lon;
  final String url;
}

class EarthPicture {
  const EarthPicture(this.url, this.taken);

  final String url;
  final DateTime taken;
}

String two(int n) => n.toString().padLeft(2, '0');

/// "heute, 14:05 Uhr" or "5.12., 00:45 Uhr".
String dayAndTime(DateTime time, [DateTime? now]) {
  final t = time.toLocal();
  final n = now ?? DateTime.now();
  final today = t.year == n.year && t.month == n.month && t.day == n.day;
  return '${today ? 'heute' : '${t.day}.${t.month}.'}, '
      '${two(t.hour)}:${two(t.minute)} Uhr';
}

const _directions = {
  'N': 'nördlich',
  'NNE': 'nördlich',
  'NE': 'nordöstlich',
  'ENE': 'östlich',
  'E': 'östlich',
  'ESE': 'östlich',
  'SE': 'südöstlich',
  'SSE': 'südlich',
  'S': 'südlich',
  'SSW': 'südlich',
  'SW': 'südwestlich',
  'WSW': 'westlich',
  'W': 'westlich',
  'WNW': 'westlich',
  'NW': 'nordwestlich',
  'NNW': 'nördlich',
};

/// "45 km SSE of Hihifo, Tonga" in German.
String quakePlace(String place) => place.replaceFirstMapped(
      RegExp(r'^(\d+) km ([NESW]+) of '),
      (m) => '${m[1]} km ${_directions[m[2]] ?? ''} von ',
    );

const _kinds = {
  'wildfires': 'Waldbrand',
  'severeStorms': 'Sturm',
  'volcanoes': 'Vulkan',
  'seaLakeIce': 'Eisberg',
  'floods': 'Hochwasser',
  'landslides': 'Erdrutsch',
  'drought': 'Dürre',
  'dustHaze': 'Staubsturm',
  'snow': 'Schnee',
  'tempExtremes': 'Extreme Temperatur',
  'waterColor': 'Verfärbtes Wasser',
};

Future<List<WorldEvent>> _quakes() async {
  final data = await kbGetJson(Uri.parse(
      'https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/4.5_day.geojson'));
  final all = <(double, WorldEvent)>[];
  for (final f in (data['features'] as List).cast<Map>()) {
    final p = f['properties'] as Map;
    final c = (f['geometry'] as Map)['coordinates'] as List;
    final size = (p['mag'] as num?)?.toDouble();
    if (size == null || p['time'] == null) continue;
    all.add((
      size,
      WorldEvent(
        title: 'Erdbeben der Stärke '
            '${size.toStringAsFixed(1).replaceFirst('.', ',')}: '
            '${quakePlace('${p['place'] ?? 'Ort unbekannt'}')}',
        source: 'USGS',
        when: DateTime.fromMillisecondsSinceEpoch((p['time'] as num).toInt()),
        lat: (c[1] as num).toDouble(),
        lon: (c[0] as num).toDouble(),
        url: '${p['url'] ?? ''}',
      ),
    ));
  }
  all.sort((a, b) => b.$1.compareTo(a.$1));
  return [for (final (_, e) in all) e];
}

Future<List<WorldEvent>> _nature() async {
  final data = await kbGetJson(
    Uri.parse('https://eonet.gsfc.nasa.gov/api/v3/events?status=open&days=10'),
    seconds: 30,
  );
  final newest = <String, WorldEvent>{};
  for (final e in (data['events'] as List).cast<Map>()) {
    final cats = e['categories'] as List? ?? const [];
    final geo = e['geometry'] as List? ?? const [];
    if (cats.isEmpty || geo.isEmpty) continue;
    final kind = '${(cats.first as Map)['id']}';
    final last = geo.last as Map;
    final c = last['coordinates'] as List? ?? const [];
    final when = DateTime.tryParse('${last['date']}');
    if (when == null || c.length < 2 || c[0] is! num || c[1] is! num) continue;
    final known = newest[kind];
    if (known != null && !when.isAfter(known.when)) continue;
    newest[kind] = WorldEvent(
      title: '${_kinds[kind] ?? 'Naturereignis'}: ${e['title']}',
      source: 'NASA EONET',
      when: when,
      lat: (c[1] as num).toDouble(),
      lon: (c[0] as num).toDouble(),
      url: '${e['link'] ?? ''}',
    );
  }
  return newest.values.toList()..sort((a, b) => b.when.compareTo(a.when));
}

/// Up to five events: the newest of each kind, filled up with the strongest
/// earthquakes. Throws if no source answers.
Future<List<WorldEvent>> loadWorldToday() async {
  Object? error;
  Future<List<WorldEvent>> safe(Future<List<WorldEvent>> f) async {
    try {
      return await f;
    } catch (e) {
      error = e;
      return const [];
    }
  }

  final both = await Future.wait([safe(_quakes()), safe(_nature())]);
  if (both[0].isEmpty && both[1].isEmpty && error != null) throw error!;
  final nature = both[1].take(3).toList();
  return [...both[0].take(5 - nature.length), ...nature]
    ..sort((a, b) => b.when.compareTo(a.when));
}

/// NASA's newest picture of the sunlit earth, null without an answer.
Future<EarthPicture?> loadEarthPicture() async {
  try {
    final list =
        await kbGetJson(Uri.parse('https://epic.gsfc.nasa.gov/api/natural'))
            as List;
    final p = list.last as Map;
    final taken =
        DateTime.parse('${'${p['date']}'.replaceFirst(' ', 'T')}Z').toLocal();
    final u = taken.toUtc();
    return EarthPicture(
      'https://epic.gsfc.nasa.gov/archive/natural/${u.year}/${two(u.month)}/'
      '${two(u.day)}/jpg/${p['image']}.jpg',
      taken,
    );
  } catch (_) {
    return null;
  }
}
