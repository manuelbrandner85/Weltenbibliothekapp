// Preview picture of the update centre in the admin area (item 25), with
// sample data and no backend.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/screens/shared/world_admin_dashboard.dart'
    show updateCenterPreview;

import 'werkstatt/shot.dart';

Map<String, dynamic> _sample({bool paused = false}) {
  final now = DateTime.now().toUtc();
  return {
    'success': true,
    'config': {
      'latestVersion': '5.80.0',
      'minVersion': '5.70.0',
      'apkSize': 98566144,
      'hasChecksum': true,
      'signed': true,
      'releasedAt': now.subtract(const Duration(hours: 9)).toIso8601String(),
      'rolloutPercent': 100,
      'rolloutPaused': paused,
      'rolloutPausedReason': paused ? 'vom Admin angehalten' : null,
    },
    'reportsAvailable': true,
    'live': {
      'available': true,
      'counts': {'running': 2, 'stalled': 1, 'waiting': 0, 'done': 3, 'failed': 1},
      'runs': [
        {
          'fromVersion': '5.79.0',
          'toVersion': '5.80.0',
          'progress': 60,
          'state': 'running',
          'lastAt': now.subtract(const Duration(minutes: 1)).toIso8601String(),
        },
        {
          'fromVersion': '5.78.0',
          'toVersion': '5.80.0',
          'progress': 20,
          'state': 'running',
          'lastAt': now.subtract(const Duration(minutes: 2)).toIso8601String(),
        },
        {
          'fromVersion': '5.79.0',
          'toVersion': '5.80.0',
          'progress': 100,
          'state': 'done',
          'lastAt': now.subtract(const Duration(minutes: 7)).toIso8601String(),
        },
        {
          'fromVersion': '5.79.0',
          'toVersion': '5.80.0',
          'progress': 80,
          'state': 'failed',
          'lastAt': now.subtract(const Duration(minutes: 20)).toIso8601String(),
        },
      ],
    },
    'versions': [
      {
        'version': '5.80.0',
        'total': 41,
        'installed': 34,
        'failed': 4,
        'failRate': 11,
        'outcomes': {
          'installed': 34,
          'download_failed': 3,
          'install_failed': 1,
          'permission_missing': 3,
        },
        'topReasons': [
          {'reason': 'attempt 3', 'count': 2},
          {'reason': 'no_space', 'count': 1},
        ],
        'last': now.subtract(const Duration(minutes: 12)).toIso8601String(),
      },
    ],
    'history': [
      {
        'type': 'patch',
        'version': '5.80.0',
        'patch_number': 2,
        'published_at': now.subtract(const Duration(hours: 2)).toIso8601String(),
      },
      {
        'type': 'release',
        'version': '5.80.0',
        'published_at': now.subtract(const Duration(hours: 9)).toIso8601String(),
      },
    ],
  };
}

Widget _page(Map<String, dynamic> data) => Scaffold(
      backgroundColor: const Color(0xFF0E0C0A),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: updateCenterPreview(data),
        ),
      ),
    );

void main() {
  setUpAll(werkstattSetUp);

  testWidgets('update centre', (tester) async {
    await werkstattShot(tester, 'update_zentrale', _page(_sample()),
        height: 3000, folder: 'admin');
  });

  testWidgets('update centre, paused', (tester) async {
    await werkstattShot(
        tester, 'update_zentrale_angehalten', _page(_sample(paused: true)),
        height: 1600, folder: 'admin');
  });
}
