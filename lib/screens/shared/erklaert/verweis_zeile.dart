// Row that leads to another page of the app. It stays away when the page is
// not part of this version.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/erklaert/erklaert_modell.dart';
import '../../../services/app_suche/app_suche.dart';
import '../../../services/app_suche/app_suche_quellen.dart';
import '../../../services/wissen_service.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../wissen/wissen_ort.dart';

/// Articles of the knowledge tab are no list of the register.
bool verweisGibtEs(Verweis v) {
  if (v.quelle == 'artikel') return true;
  final q = appSuche.quelle(v.quelle);
  return q is LokaleQuelle && q.nachId(v.id) != null;
}

Future<void> oeffneVerweis(BuildContext context, Verweis v) async {
  if (v.quelle == 'artikel') {
    return oeffneWissenOrt(context, WissenOrt(art: 'lokal', id: v.id),
        titel: v.text);
  }
  final ok = await appSuche.oeffne(context, v.quelle, v.id);
  if (ok || !context.mounted) return;
  ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(
      content: Text('Die Seite ließ sich nicht öffnen. Bitte versuch es noch '
          'einmal.')));
}

class VerweisListe extends StatelessWidget {
  const VerweisListe(this.verweise, {super.key, this.titel});
  final List<Verweis> verweise;
  final String? titel;

  @override
  Widget build(BuildContext context) {
    final da = verweise.where(verweisGibtEs).toList();
    if (da.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (titel != null) WissenTitel(titel!),
        for (final v in da) VerweisZeile(v),
      ],
    );
  }
}

class VerweisZeile extends StatelessWidget {
  const VerweisZeile(this.verweis, {super.key});
  final Verweis verweis;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: InkWell(
          onTap: () => oeffneVerweis(context, verweis),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(children: [
              const Icon(Icons.menu_book_rounded,
                  size: 18, color: Color(0xFFEBBE3A)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(verweis.text,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 15, height: 1.35)),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white38),
            ]),
          ),
        ),
      );
}
