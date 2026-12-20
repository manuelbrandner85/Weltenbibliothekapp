// Module intros: showing, on/off switch, missing photos and the inventory.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/modul_intros.dart';
import 'package:weltenbibliothek/screens/energie/spirit_tool_info.dart';
import 'package:weltenbibliothek/screens/materie/tools/osint_tools_hub.dart';
import 'package:weltenbibliothek/screens/ursprung/tools/ursprung_tools.dart';
import 'package:weltenbibliothek/screens/vorhang/tools/vorhang_tools.dart';
import 'package:weltenbibliothek/services/modul_intro_service.dart';

/// Photos "on the device" by address; [online] decides whether a download
/// works.
class _FakeStore implements ModulIntroStore {
  final Map<String, String> files = {};
  bool online = true;
  bool wifi = true;
  final List<String> downloads = [];

  @override
  Future<String?> cached(String url) async => files[url];

  @override
  Future<String?> download(String url) async {
    downloads.add(url);
    if (!online) return null;
    return files[url] = '/cache/${url.split('/').last}';
  }

  @override
  Future<bool> onWifi() async => wifi;
}

const _id = 'materie:bibliothek';

String _url(String id) => modulIntroUrl(modulIntroById(id)!);

void main() {
  late _FakeStore store;
  late ModulIntroService service;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    store = _FakeStore();
    service = ModulIntroService(store: store, enabled: true);
  });

  group('seen state', () {
    test('the intro shows on every opening, not only the first', () async {
      store.files[_url(_id)] = '/cache/bibliothek.webp';
      await service.prepare(_id);
      expect(service.pathToShow(_id), '/cache/bibliothek.webp');

      await service.markSeen(_id);
      expect(service.pathToShow(_id), '/cache/bibliothek.webp');

      // A new start of the app shows it again as well.
      final again = ModulIntroService(store: store, enabled: true);
      await again.prepare(_id);
      expect(again.pathToShow(_id), '/cache/bibliothek.webp');
    });

    test('switched off in the settings, no intro until switched on', () async {
      store.files[_url(_id)] = '/cache/bibliothek.webp';
      await service.prepare(_id);
      expect(service.showIntros, isTrue);

      await service.setShowIntros(false);
      expect(service.pathToShow(_id), isNull);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(ModulIntroService.offKey), isTrue);

      // Remembered across a new start.
      final again = ModulIntroService(store: store, enabled: true);
      await again.prepare(_id);
      expect(again.showIntros, isFalse);
      expect(again.pathToShow(_id), isNull);

      await again.setShowIntros(true);
      expect(again.pathToShow(_id), '/cache/bibliothek.webp');
      expect(prefs.getBool(ModulIntroService.offKey), isNull);
    });

    test('a missing photo skips the intro and does not mark it', () async {
      store.online = false;
      await service.prepare(_id);
      expect(service.pathToShow(_id), isNull);
      expect(service.isSeen(_id), isFalse);
      expect(store.downloads, [_url(_id)]);

      // Once the photo arrives, the first real showing still comes.
      store.online = true;
      await service.prepare(_id);
      expect(service.pathToShow(_id), isNotNull);
      expect(service.isSeen(_id), isFalse);
    });

    test('nothing before the seen list is loaded', () {
      expect(service.pathToShow(_id), isNull);
    });

    test('unknown ids and a switched off service show nothing', () async {
      await service.prepare('materie:gibt_es_nicht');
      expect(service.pathToShow('materie:gibt_es_nicht'), isNull);

      store.files[_url(_id)] = '/cache/bibliothek.webp';
      final off = ModulIntroService(store: store, enabled: false);
      await off.prepare(_id);
      expect(off.pathToShow(_id), isNull);
    });

    test('a world is loaded in the background only on Wi-Fi', () async {
      store.wifi = false;
      await service.precacheWorld('vorhang');
      expect(store.downloads, isEmpty);

      store.wifi = true;
      await service.precacheWorld('vorhang');
      final vorhang = kModulIntros.where((m) => m.world == 'vorhang');
      expect(store.downloads.length, vorhang.length);
      for (final m in vorhang) {
        expect(service.pathToShow(m.id), isNotNull, reason: m.id);
      }
    });

    test('photos already on the device count without Wi-Fi', () async {
      store.wifi = false;
      store.files[_url('ursprung:heilkunde')] = '/cache/heilkunde.webp';
      await service.precacheWorld('ursprung');
      expect(service.pathToShow('ursprung:heilkunde'), '/cache/heilkunde.webp');
      expect(store.downloads, isEmpty);
    });

    test('only real WebP files count', () {
      expect(isWebpHeader('RIFF\x00\x00\x00\x00WEBP'.codeUnits), isTrue);
      expect(isWebpHeader('<!DOCTYPE html>'.codeUnits), isFalse);
      expect(isWebpHeader(const []), isFalse);
    });
  });

  group('inventory', () {
    const worlds = ['materie', 'energie', 'vorhang', 'ursprung'];

    test('ids and photos are unique, every world is covered', () {
      final ids = kModulIntros.map((m) => m.id).toList();
      final images = kModulIntros.map((m) => m.image).toList();
      expect(ids.toSet().length, ids.length);
      expect(images.toSet().length, images.length);
      for (final w in worlds) {
        expect(kModulIntros.where((m) => m.world == w).length,
            greaterThanOrEqualTo(15),
            reason: w);
      }
      for (final m in kModulIntros) {
        expect(worlds, contains(m.world));
        expect(m.id.startsWith('${m.world}:'), isTrue, reason: m.id);
        expect(m.image, matches(RegExp(r'^[a-z]+/[a-z0-9_]+\.webp$')));
        expect(m.image.startsWith('${m.world}/'), isTrue, reason: m.id);
        expect(m.title.trim(), isNotEmpty);
        expect(m.sentence.trim(), isNotEmpty);
        expect(m.sentence.length, lessThanOrEqualTo(60), reason: m.id);
        expect(modulIntroById(m.id), same(m));
      }
    });

    test('ids follow the labels of the start pages', () {
      expect(modulIntroSlug('Stimmt das?'), 'stimmt_das');
      expect(modulIntroSlug('Übernatürliches'), 'uebernatuerliches');
      expect(modulIntroSlug('Draußen, jetzt'), 'draussen_jetzt');
      expect(modulIntroSlug('Geburtshoroskop 360°'), 'geburtshoroskop_360');
      expect(modulIntroWayId('vorhang', 'Versteckte Botschaften'),
          'vorhang:versteckte_botschaften');
      expect(modulIntroById(modulIntroWayId('energie', 'Spirit')), isNotNull);
      // Renamed way: the old id stays.
      expect(modulIntroWayId('ursprung', 'Lehren'), 'ursprung:bibliothek');
    });

    test('every tool group and Spirit tile has an intro', () {
      void tiles(String world, List<MaterieToolTile> list) {
        for (final t in list) {
          final id = modulIntroToolId(world, t.tools.first.id);
          expect(modulIntroById(id), isNotNull, reason: id);
        }
      }

      tiles('materie', kMaterieTools);
      tiles('vorhang', kVorhangTools);
      tiles('ursprung', kUrsprungTools);
      for (final e in kSpiritToolInfo.entries) {
        if (e.value.leader != null) continue;
        final id = modulIntroSpiritId(e.key);
        expect(modulIntroById(id), isNotNull, reason: id);
      }
    });

    test('every photo is published, small and a real WebP', () {
      for (final m in kModulIntros) {
        final f = File('pages_extra/intros/${m.image}');
        expect(f.existsSync(), isTrue, reason: f.path);
        final bytes = f.readAsBytesSync();
        expect(isWebpHeader(bytes), isTrue, reason: f.path);
        expect(bytes.length, lessThanOrEqualTo(160 * 1024), reason: f.path);
      }
    });
  });
}
