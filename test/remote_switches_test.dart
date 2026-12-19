// Value format, kinds and automatic end of the admin notices.
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/remote_switches.dart';

void main() {
  final rs = RemoteSwitches.instance;
  final now = DateTime.utc(2026, 12, 19, 12);

  group('NoticeValue', () {
    test('plain text stays plain text', () {
      final v = NoticeValue.parse('  Heute Live-Fragestunde.  ');
      expect(v.text, 'Heute Live-Fragestunde.');
      expect(v.kind, NoticeKind.info);
      expect(v.until, isNull);
      expect(v.end, isNull);
      expect(const NoticeValue(text: 'Nur Text').encode(), 'Nur Text');
    });

    test('null and empty values', () {
      expect(NoticeValue.parse(null).text, '');
      expect(NoticeValue.parse('').text, '');
      expect(const NoticeValue().encode(), '');
    });

    test('text first, settings in a trailer, round trip', () {
      final until = DateTime.utc(2026, 12, 19, 21);
      final end = DateTime.utc(2026, 12, 19, 22, 30);
      final raw = NoticeValue(
              text: 'Server-Umzug',
              kind: NoticeKind.warn,
              until: until,
              end: end)
          .encode();
      expect(raw.startsWith('Server-Umzug'), isTrue);
      expect(raw.contains(NoticeValue.metaMark), isTrue);
      final v = NoticeValue.parse(raw);
      expect(v.text, 'Server-Umzug');
      expect(v.kind, NoticeKind.warn);
      expect(v.until, until);
      expect(v.end, end);
    });

    test('whole JSON object is understood too', () {
      final v = NoticeValue.parse(
          '{"text":"Neue Lektionen","type":"good","until":"2026-12-20T00:00:00Z"}');
      expect(v.text, 'Neue Lektionen');
      expect(v.kind, NoticeKind.good);
      expect(v.until, DateTime.utc(2026, 12, 20));
    });

    test('unknown kind falls back to info, broken trailer is text', () {
      expect(NoticeValue.parse('{"text":"A","type":"boom"}').kind,
          NoticeKind.info);
      expect(NoticeValue.parse('{"text":"A","type":5}').kind, NoticeKind.info);
      final broken = 'Hallo${NoticeValue.metaMark}{kaputt';
      expect(NoticeValue.parse(broken).text, broken.trim());
      // JSON without a text field is shown as it is.
      expect(NoticeValue.parse('{"a":1}').text, '{"a":1}');
    });

    test('expiry', () {
      final v = NoticeValue(text: 'x', until: now);
      expect(v.expiredAt(now), isTrue);
      expect(v.expiredAt(now.subtract(const Duration(seconds: 1))), isFalse);
      expect(const NoticeValue(text: 'x').expiredAt(now), isFalse);
    });

    test('time labels', () {
      final n = DateTime(2026, 12, 19, 12);
      expect(NoticeValue.timeLabel(DateTime(2026, 12, 19, 22), n), '22:00 Uhr');
      expect(NoticeValue.timeLabel(DateTime(2026, 12, 20, 0, 5), n),
          'morgen 0:05 Uhr');
      expect(NoticeValue.timeLabel(DateTime(2026, 12, 24, 18), n),
          '24.12. 18:00 Uhr');
    });
  });

  group('RemoteSwitches.noticeFor', () {
    tearDown(() => rs.debugSetRows(const []));

    test('world notice with kind and title', () {
      rs.debugSetRows([
        {
          'key': 'banner_materie',
          'enabled': true,
          'value':
              const NoticeValue(text: 'Achtung Karte', kind: NoticeKind.warn)
                  .encode(),
        },
      ]);
      final n = rs.noticeFor('materie', now: now)!;
      expect(n.text, 'Achtung Karte');
      expect(n.kind, NoticeKind.warn);
      expect(n.title, 'Achtung');
      expect(n.maintenance, isFalse);
      expect(rs.noticeFor('energie', now: now), isNull);
      expect(rs.noticeFor(null, now: now), isNull);
    });

    test('switched on without text shows nothing', () {
      rs.debugSetRows([
        {'key': 'banner_vorhang', 'enabled': true, 'value': null},
        {'key': 'banner_energie', 'enabled': true, 'value': '   '},
      ]);
      expect(rs.noticeFor('vorhang', now: now), isNull);
      expect(rs.noticeFor('energie', now: now), isNull);
    });

    test('switched off shows nothing', () {
      rs.debugSetRows([
        {'key': 'banner_vorhang', 'enabled': false, 'value': 'Text'},
      ]);
      expect(rs.noticeFor('vorhang', now: now), isNull);
    });

    test('expired notice is hidden', () {
      rs.debugSetRows([
        {
          'key': 'banner_ursprung',
          'enabled': true,
          'value': NoticeValue(
                  text: 'Bald vorbei', until: now.add(const Duration(hours: 1)))
              .encode(),
        },
      ]);
      expect(rs.noticeFor('ursprung', now: now)?.text, 'Bald vorbei');
      expect(rs.noticeFor('ursprung', now: now.add(const Duration(hours: 1))),
          isNull);
    });

    test('maintenance wins, default text, expected end', () {
      final end = now.add(const Duration(hours: 3));
      rs.debugSetRows([
        {
          'key': 'maintenance',
          'enabled': true,
          'value': NoticeValue(end: end).encode(),
        },
        {'key': 'banner_materie', 'enabled': true, 'value': 'Welt'},
      ]);
      final n = rs.noticeFor('materie', now: now)!;
      expect(n.maintenance, isTrue);
      expect(n.kind, NoticeKind.maintenance);
      expect(n.title, 'Wartungsarbeiten');
      expect(n.text, RemoteSwitches.maintenanceText);
      expect(n.end, end);
      expect(rs.noticeFor(null, now: now)?.maintenance, isTrue);
    });

    test('expired maintenance falls back to the world notice', () {
      rs.debugSetRows([
        {
          'key': 'maintenance',
          'enabled': true,
          'value': NoticeValue(
                  text: 'Wartung',
                  until: now.subtract(const Duration(minutes: 1)))
              .encode(),
        },
        {'key': 'banner_materie', 'enabled': true, 'value': 'Welt'},
      ]);
      final n = rs.noticeFor('materie', now: now)!;
      expect(n.maintenance, isFalse);
      expect(n.text, 'Welt');
      expect(rs.noticeFor(null, now: now), isNull);
    });

    test('a changed value gets a new id so a closed notice comes back', () {
      final a = RemoteNotice.fromValue('banner_materie', 'Eins')!;
      final b = RemoteNotice.fromValue('banner_materie',
          const NoticeValue(text: 'Eins', kind: NoticeKind.good).encode())!;
      expect(a.id == b.id, isFalse);
      expect(RemoteNotice.fromValue('banner_materie', 'Eins')!.id, a.id);
    });
  });
}
