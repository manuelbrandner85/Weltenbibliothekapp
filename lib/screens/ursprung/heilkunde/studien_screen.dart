// Newest papers about a plant from Europe PMC, the free library of medical
// research. Studies with people come first.

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/heilkunde/heilkunde_modell.dart';
import '../../../data/heilkunde/pflanzen.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../energie/jahreslauf/jahreslauf_teile.dart';
import 'heilkunde_teile.dart';

class HeilStudie {
  const HeilStudie(this.titel, this.art, this.wo, this.url);
  final String titel;
  final String art;
  final String wo;
  final String url;
}

/// Titles carry tags such as `<i>`, sometimes escaped.
String studienTitel(String roh) => roh
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&amp;', '&')
    .replaceAll(RegExp('<[^>]*>'), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

String studienArt(String typ) {
  final t = typ.toLowerCase();
  if (t.contains('meta-analysis') || t.contains('systematic')) {
    return 'Auswertung vieler Studien';
  }
  if (t.contains('randomized') || t.contains('clinical trial')) {
    return 'Studie mit Menschen';
  }
  if (t.contains('review')) return 'Übersicht';
  return 'Forschungsarbeit';
}

List<HeilStudie> studienAus(String json) {
  final daten = jsonDecode(json) as Map<String, dynamic>;
  final liste = (daten['resultList'] as Map?)?['result'] as List? ?? const [];
  return [
    for (final p in liste.cast<Map<String, dynamic>>())
      if (p['title'] != null && p['id'] != null && p['source'] != null)
        HeilStudie(
          studienTitel('${p['title']}'),
          studienArt('${p['pubType'] ?? ''}'),
          [
            if (p['journalTitle'] != null) '${p['journalTitle']}',
            if (p['pubYear'] != null) '${p['pubYear']}',
          ].join(', '),
          'https://europepmc.org/article/${p['source']}/${p['id']}',
        ),
  ];
}

/// Trials and reviews first, filled up with other papers when there are few.
Future<List<HeilStudie>> holeStudien(String begriff,
    {http.Client? client}) async {
  final c = client ?? http.Client();
  final wort = begriff.replaceAll('"', ' ').trim();
  Future<List<HeilStudie>> frage(String zusatz) async {
    final r = await c
        .get(
          Uri.https('www.ebi.ac.uk', '/europepmc/webservices/rest/search', {
            'query': '(TITLE:"$wort" OR ABSTRACT:"$wort")$zusatz sort_date:y',
            'format': 'json',
            'pageSize': '15',
          }),
        )
        .timeout(const Duration(seconds: 20));
    if (r.statusCode != 200) {
      throw http.ClientException('Status ${r.statusCode}');
    }
    return studienAus(utf8.decode(r.bodyBytes));
  }

  try {
    final gesehen = <String>{};
    final alle = <HeilStudie>[];
    for (final zusatz in const [
      ' AND (PUB_TYPE:"systematic review" OR PUB_TYPE:"meta-analysis" OR '
          'PUB_TYPE:"randomized controlled trial" OR '
          'PUB_TYPE:"clinical trial")',
      ' AND PUB_TYPE:"review"',
      '',
    ]) {
      for (final s in await frage(zusatz)) {
        if (gesehen.add(s.url)) alle.add(s);
      }
      if (alle.length >= 15) break;
    }
    return alle.take(25).toList();
  } finally {
    if (client == null) c.close();
  }
}

class StudienScreen extends StatefulWidget {
  const StudienScreen({super.key, this.pflanze, this.client});
  final HeilPflanze? pflanze;
  final http.Client? client;

  @override
  State<StudienScreen> createState() => _StudienScreenState();
}

class _StudienScreenState extends State<StudienScreen> {
  late HeilPflanze? _pflanze = widget.pflanze;
  Future<List<HeilStudie>>? _studien;

  @override
  void initState() {
    super.initState();
    if (_pflanze != null) _suche();
  }

  void _suche() {
    _studien = holeStudien(_pflanze!.lat, client: widget.client);
  }

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.ursprung,
        title: 'Studien',
        children: [
          const Text(
            'Wähl eine Pflanze. Du siehst die neuesten Arbeiten dazu, zuerst '
            'die mit Menschen. Die Titel sind meist englisch.',
            style: jlText,
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<HeilPflanze>(
            initialValue: _pflanze,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Pflanze'),
            items: [
              for (final p in heilPflanzen)
                DropdownMenuItem(value: p, child: Text(p.name)),
            ],
            onChanged: (p) => setState(() {
              _pflanze = p;
              _suche();
            }),
          ),
          const SizedBox(height: 10),
          if (_studien != null)
            FutureBuilder<List<HeilStudie>>(
              future: _studien,
              builder: (context, s) {
                if (s.connectionState != ConnectionState.done) {
                  return const WissenLaden('Studien werden gesucht');
                }
                if (s.hasError) {
                  return WissenFehler(
                    'Die Studien ließen sich gerade nicht laden. Prüf deine '
                    'Verbindung und versuch es noch einmal.',
                    onRetry: () => setState(_suche),
                  );
                }
                if (s.data!.isEmpty) {
                  return const Text(
                    'Zu dieser Pflanze wurde hier nichts gefunden.',
                    style: jlText,
                  );
                }
                return Column(
                  children: [for (final e in s.data!) _Zeile(e)],
                );
              },
            ),
          const WissenTitel('Wie du Studien liest'),
          const Text(
            'Eine einzelne Arbeit beweist selten etwas. Schau, ob Menschen '
            'untersucht wurden oder nur Zellen und Tiere, wie viele es waren '
            'und wer bezahlt hat. Am meisten sagt eine Auswertung vieler '
            'Studien.',
            style: jlText,
          ),
          const QuelleLink('Europe PMC', 'https://europepmc.org/'),
          const HeilHinweis(),
        ],
      );
}

class _Zeile extends StatelessWidget {
  const _Zeile(this.studie);
  final HeilStudie studie;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () => oeffneQuelle(context, studie.url),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(studie.art, style: jlSub.copyWith(color: jlGold)),
                    Text(studie.titel, style: jlText),
                    Text(studie.wo, style: jlSub),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.open_in_new, color: Colors.white54, size: 20),
            ],
          ),
        ),
      );
}
