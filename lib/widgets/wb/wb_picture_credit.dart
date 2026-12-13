// Author and licence line under a Wikimedia Commons picture.

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/karten_bildnachweise.dart';

/// Opens the Commons page of the picture, where author and licence are named.
Future<void> openPicturePage(BuildContext context, String url) async {
  final page = commonsSeite(url);
  if (page == null) return;
  final messenger = ScaffoldMessenger.maybeOf(context);
  var ok = false;
  try {
    ok = await launchUrl(page, mode: LaunchMode.externalApplication);
  } catch (_) {
    ok = false;
  }
  if (!ok) {
    messenger?.showSnackBar(
      const SnackBar(content: Text('Die Seite ließ sich nicht öffnen.')),
    );
  }
}

/// Names author and licence. Unknown Commons pictures get a link to their page.
class WbPictureCredit extends StatelessWidget {
  const WbPictureCredit(this.url, {super.key});

  final String url;

  @override
  Widget build(BuildContext context) {
    if (commonsSeite(url) == null) return const SizedBox.shrink();
    final credit = kartenBildnachweis(url);
    return Semantics(
      link: true,
      child: InkWell(
        onTap: () => openPicturePage(context, url),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(
            credit == null
                ? 'Urheber und Lizenz bei Wikimedia Commons ansehen'
                : 'Bild: ${credit.urheber}. Lizenz: ${credit.lizenz}. '
                    'Quelle: Wikimedia Commons',
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.35,
            ),
          ),
        ),
      ),
    );
  }
}
