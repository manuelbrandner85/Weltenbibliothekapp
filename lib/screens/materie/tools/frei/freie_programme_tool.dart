// Free alternatives to well-known programs (Weltenbibliothek 7.0, item 4,
// instead of AlternativeTo). Checked list in data/freie_programme.dart.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../../data/freie_programme.dart';
import '../osint_tools_hub.dart' show openMaterieTool;
import 'frei_ui.dart';

class FreieProgrammeTool extends StatefulWidget {
  const FreieProgrammeTool({super.key, this.query});
  final String? query;

  @override
  State<FreieProgrammeTool> createState() => _FreieProgrammeToolState();
}

class _FreieProgrammeToolState extends State<FreieProgrammeTool> {
  final _ctrl = TextEditingController();
  String _frage = '';

  @override
  void initState() {
    super.initState();
    _ctrl.text = widget.query ?? '';
    _frage = _ctrl.text;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Widget _eintrag(ProgrammEintrag e) {
    if (e.inApp != null && e.frei.isEmpty) {
      return FreiKarte(
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
        child: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: kFreiGut, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Statt ${e.bekannt}',
                      style: const TextStyle(
                          color: kFreiText,
                          fontSize: 15,
                          fontWeight: FontWeight.w600)),
                  const Text('Gibt es frei hier in der App',
                      style: TextStyle(color: kFreiLeise, fontSize: 14)),
                ],
              ),
            ),
            TextButton(
              onPressed: () => openMaterieTool(context, e.inApp!),
              child: const Text('Öffnen'),
            ),
          ],
        ),
      );
    }
    return FreiKarte(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Statt ${e.bekannt}',
              style: const TextStyle(
                  color: kFreiText, fontSize: 16, fontWeight: FontWeight.w600)),
          Text(e.bereich,
              style: const TextStyle(color: kFreiLeise, fontSize: 13)),
          const SizedBox(height: 6),
          for (final p in e.frei)
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => freiExtern(context, p.url),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.name,
                              style: const TextStyle(
                                  color: kFreiAkzent,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600)),
                          Text(p.was,
                              style: const TextStyle(
                                  color: kFreiText,
                                  fontSize: 14,
                                  height: 1.35)),
                          Text('${p.geraete} · ${p.lizenz}',
                              style: const TextStyle(
                                  color: kFreiLeise, fontSize: 13)),
                        ],
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(left: 6, right: 4, top: 2),
                      child: Icon(Icons.open_in_new_rounded,
                          color: kFreiLeise, size: 18),
                    ),
                  ],
                ),
              ),
            ),
          if (e.inApp != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => openMaterieTool(context, e.inApp!),
                icon: const Icon(Icons.check_circle_outline,
                    color: kFreiGut, size: 18),
                label: const Text('Ohne Installieren: hier in der App'),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final liste = kFreieProgramme.where((e) => e.passt(_frage)).toList();
    return FreiSeite(
      titel: 'Freie Programme',
      kinder: [
        const FreiErklaerung(
          'Für bekannte Programme und Webseiten gibt es oft eine freie '
          'Alternative: kostenlos, ohne Abo und mit offenem Quelltext. Gib '
          'ein, was du sonst benutzt.',
        ),
        TextField(
          controller: _ctrl,
          style: const TextStyle(color: kFreiText, fontSize: 16),
          decoration: freiFeld('z. B. Photoshop, Word, Zoom',
              icon: Icons.search_rounded),
          onChanged: (v) => setState(() => _frage = v),
        ),
        const SizedBox(height: 14),
        if (liste.isEmpty)
          const FreiMeldung(
            'Dazu steht noch nichts in der Liste. Versuch einen anderen '
            'Namen oder einen Bereich wie „Bild“ oder „Büro“.',
            farbe: kFreiLeise,
            icon: Icons.info_outline,
          ),
        for (final e in liste) _eintrag(e),
        const Padding(
          padding: EdgeInsets.fromLTRB(2, 8, 2, 0),
          child: Text(
            'Geprüfte Liste, Stand Dezember 2026. Geladen wird immer von der '
            'Seite des Programms selbst.',
            style: TextStyle(color: kFreiLeise, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
