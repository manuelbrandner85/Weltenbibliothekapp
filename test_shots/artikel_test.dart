// Preview pictures: article list and workshop of the admin area, and the tab
// "Wissen" with a freshly published article. No backend.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/screens/shared/unified_knowledge_tab.dart';
import 'package:weltenbibliothek/screens/shared/world_admin_dashboard.dart'
    show adminArticleListPreview, adminArticleWorkshopPreview;
import 'package:weltenbibliothek/services/sqlite_storage_service_io.dart';
import 'package:weltenbibliothek/services/unified_knowledge_service.dart';

import 'memory_database.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

const _rows = <Map<String, dynamic>>[
  {
    'id': '1',
    'title': 'MK-Ultra: Geschichte, Methoden und Folgen des '
        'CIA-Programms',
    'excerpt': 'Was die freigegebenen Akten über die Versuche verraten.',
    'content': '## Der Anfang\n\nIm April **1953** begann das Programm.',
    'world': 'materie',
    'category': 'Geschichte',
    'tags': ['CIA', 'Akten'],
    'username': 'Weltenbibliothek',
    'is_published': true,
    'is_featured': true,
    'created_at': '2026-12-20T02:52:00Z',
  },
  {
    'id': '2',
    'title': 'Operation Gladio: die geheimen Truppen der NATO',
    'content': 'Text',
    'world': 'materie',
    'category': 'Geschichte',
    'username': 'Weltenbibliothek',
    'is_published': false,
    'is_featured': false,
    'created_at': '2026-12-19T18:10:00Z',
  },
  {
    'id': '3',
    'title': 'Göbekli Tepe: der älteste Tempel der Welt',
    'content': 'Text',
    'world': 'ursprung',
    'category': 'Archäologie',
    'username': 'Weltenbibliothek',
    'is_published': true,
    'is_featured': false,
    'created_at': '2026-12-18T09:00:00Z',
  },
];

const _topics = <Map<String, dynamic>>[
  {
    'titel': 'Wem gehört die Federal Reserve wirklich?',
    'warum': 'Wie die Zentralbank aufgebaut ist und wer darin mitredet.',
    'gefragt': true,
  },
  {
    'titel': 'Operation Northwoods',
    'warum': 'Ein abgelehnter Plan des US-Militärs aus dem Jahr 1962.',
  },
  {
    'titel': 'Die Panama Papers',
    'warum': 'Was 11,5 Millionen Dokumente über Briefkastenfirmen zeigten.',
  },
  {
    'titel': 'COINTELPRO: das FBI gegen die eigenen Bürger',
    'warum': 'Akten, die 1971 durch einen Einbruch bekannt wurden.',
  },
];

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    await interAlsAsset();
  });

  testWidgets('article list', (tester) async {
    await werkstattShot(
        tester, 'artikel_liste', adminArticleListPreview(_rows),
        height: 1900, folder: '');
  });

  testWidgets('workshop with topic ideas', (tester) async {
    await werkstattShot(tester, 'artikel_ideen',
        adminArticleWorkshopPreview(topics: _topics),
        height: 2600, folder: '', check: () {
      expect(find.text('Danach haben Nutzer gefragt'), findsOneWidget);
    });
  });

  testWidgets('workshop with a draft', (tester) async {
    await werkstattShot(tester, 'artikel_entwurf',
        adminArticleWorkshopPreview(article: _rows[0]),
        height: 2600, folder: '');
  });

  testWidgets('after publishing', (tester) async {
    await werkstattShot(tester, 'artikel_fertig',
        adminArticleWorkshopPreview(published: true),
        height: 1700, folder: '', check: () {
      expect(find.text('Dein Artikel ist veröffentlicht'), findsOneWidget);
      expect(find.text('Artikel ansehen'), findsOneWidget);
    });
  });

  testWidgets('the tab Wissen shows the new article', (tester) async {
    SqliteStorageService.instance.database = MemoryDatabase();
    await tester.runAsync(() => UnifiedKnowledgeService()
        .applyOnlineArticles('materie', [_rows[0]]));
    await werkstattShot(tester, 'artikel_im_wissen',
        const Scaffold(body: UnifiedKnowledgeTab(world: 'materie')),
        height: 2340, folder: '', check: () {
      expect(find.text('Neue Artikel'), findsOneWidget);
    });
  });
}
