// The list "Update-Stand" in the admin area, with sample data.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/screens/shared/world_admin_dashboard.dart'
    show updatePeoplePreview;

import 'werkstatt/shot.dart';

Map<String, dynamic> _p(String name, String state, {int min = 30}) {
  final t = DateTime.now()
      .toUtc()
      .subtract(Duration(minutes: min))
      .toIso8601String();
  return {
    'name': name,
    'state': state,
    'version': state == 'silent' ? null : '5.81.0',
    'since': t,
    'seenAt': t,
  };
}

Map<String, dynamic> _sample() => {
      'newest': {
        'type': 'patch',
        'version': '5.81.0',
        'publishedAt': DateTime.now()
            .toUtc()
            .subtract(const Duration(hours: 2))
            .toIso8601String(),
      },
      'counts': {'updated': 4, 'received': 2, 'older': 1, 'silent': 3},
      'unnamed': {'updated': 2, 'received': 0, 'older': 3},
      'people': [
        _p('Anna', 'received'),
        _p('Ben', 'received', min: 55),
        _p('Clara', 'older', min: 900),
        _p('David', 'silent', min: 1500),
        _p('Eva', 'silent', min: 3000),
        _p('Felix', 'silent', min: 4000),
        _p('Greta', 'updated'),
        _p('Hannes', 'updated', min: 45),
        _p('Ida', 'updated', min: 70),
        _p('Jonas', 'updated', min: 90),
      ],
    };

Widget _page(Future<Map<String, dynamic>> Function() loader) => Scaffold(
      backgroundColor: const Color(0xFF0E0C0A),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: updatePeoplePreview(loader),
        ),
      ),
    );

void main() {
  setUpAll(werkstattSetUp);

  testWidgets('update state list', (tester) async {
    await werkstattShot(tester, 'update_stand', _page(() async => _sample()),
        height: 2900, folder: 'admin');
  });

  testWidgets('update state list, not readable', (tester) async {
    await werkstattShot(tester, 'update_stand_fehler',
        _page(() async => throw Exception('offline')),
        height: 700, folder: 'admin');
  });
}
