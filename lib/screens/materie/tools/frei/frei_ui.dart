// Shared parts of the free tools (Weltenbibliothek 7.0, items 1-20):
// page frame, cards, search field, hit list, sharing a picture and
// picking a photo. Keeps every tool in the same calm Materie look.

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../../services/frei/frei_links.dart';
import '../../../../services/frei/frei_quellen.dart';
import '../../../../theme/wb_cinematic_tokens.dart';
import '../../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../osint_tools_hub.dart' show MaterieWebSeite;

const kFreiBg = Color(0xFF070808);
const kFreiFlaeche = Color(0xFF0D0D0F);
const kFreiAkzent = Color(0xFF1970FF);
const kFreiGut = Color(0xFF66BB6A);
const kFreiWarn = Color(0xFFFFB74D);
const kFreiFehler = Color(0xFFEB6965);
const kFreiText = Colors.white;
const kFreiLeise = Color(0xFFC4BCBC);
const kFreiRand = Color(0x331970FF);

/// Page frame of a tool.
class FreiSeite extends StatelessWidget {
  const FreiSeite({
    super.key,
    required this.titel,
    required this.kinder,
    this.aktionen = const [],
    this.scroll = true,
  });

  final String titel;
  final List<Widget> kinder;
  final List<Widget> aktionen;

  /// False when a child scrolls by itself.
  final bool scroll;

  @override
  Widget build(BuildContext context) {
    final inhalt = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: kinder,
    );
    return WBScaffold(
      world: WBWorld.materie,
      backgroundColor: kFreiBg,
      appBar: WBGlassAppBar(
        world: WBWorld.materie,
        title: titel,
        actions: aktionen,
      ),
      body: scroll
          ? SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: inhalt,
            )
          : Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: inhalt,
            ),
    );
  }
}

class FreiKarte extends StatelessWidget {
  const FreiKarte({super.key, required this.child, this.rand, this.padding});
  final Widget child;
  final Color? rand;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: padding ?? const EdgeInsets.all(16),
        decoration: WBBoxDecoration(
          world: WBWorld.materie,
          color: kFreiFlaeche,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: rand ?? kFreiRand),
        ),
        // Own Material so list tiles and buttons show their ink on the card.
        child: Material(type: MaterialType.transparency, child: child),
      );
}

/// One calm line of explanation above a tool.
class FreiErklaerung extends StatelessWidget {
  const FreiErklaerung(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(text,
            style:
                const TextStyle(color: kFreiLeise, fontSize: 15, height: 1.45)),
      );
}

class FreiMeldung extends StatelessWidget {
  const FreiMeldung(this.text,
      {super.key, this.farbe = kFreiFehler, this.icon});
  final String text;
  final Color farbe;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => FreiKarte(
        rand: farbe.withValues(alpha: 0.5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon ?? Icons.error_outline, color: farbe, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(text,
                  style: TextStyle(color: farbe, fontSize: 15, height: 1.4)),
            ),
          ],
        ),
      );
}

InputDecoration freiFeld(String hinweis, {IconData? icon}) => InputDecoration(
      hintText: hinweis,
      hintStyle: TextStyle(color: kFreiLeise.withValues(alpha: 0.6)),
      prefixIcon: icon == null ? null : Icon(icon, color: kFreiLeise, size: 20),
      filled: true,
      fillColor: const Color(0x66000000),
      border: WBInsetBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: kFreiRand)),
      enabledBorder: WBInsetBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: kFreiRand)),
      focusedBorder: WBInsetBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: kFreiAkzent)),
    );

/// Main button of a tool, shows a spinner while [busy].
class FreiKnopf extends StatelessWidget {
  const FreiKnopf({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
    this.busy = false,
  });
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool busy;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: busy ? null : onPressed,
          icon: busy
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
              : Icon(icon ?? Icons.search_rounded, size: 18),
          label: Text(text),
          style: ElevatedButton.styleFrom(
            backgroundColor: kFreiAkzent,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(48),
            shape: WBSlabShape(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      );
}

/// Search field with its button.
class FreiSuche extends StatelessWidget {
  const FreiSuche({
    super.key,
    required this.controller,
    required this.hinweis,
    required this.onSuche,
    this.knopf = 'Suchen',
    this.busy = false,
    this.icon = Icons.search_rounded,
    this.tastatur,
  });

  final TextEditingController controller;
  final String hinweis;
  final VoidCallback onSuche;
  final String knopf;
  final bool busy;
  final IconData icon;
  final TextInputType? tastatur;

  @override
  Widget build(BuildContext context) => FreiKarte(
        child: Column(
          children: [
            TextField(
              controller: controller,
              keyboardType: tastatur,
              textInputAction: TextInputAction.search,
              style: const TextStyle(color: kFreiText, fontSize: 16),
              decoration: freiFeld(hinweis, icon: icon),
              onSubmitted: (_) => onSuche(),
            ),
            const SizedBox(height: 12),
            FreiKnopf(text: knopf, onPressed: onSuche, busy: busy, icon: icon),
          ],
        ),
      );
}

/// Opens [url] in the browser of the phone.
Future<void> freiExtern(BuildContext context, String url) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  // Links come from third-party answers: only web pages, no other schemes.
  final uri = externErlaubt(url) ? Uri.tryParse(url.trim()) : null;
  var ok = false;
  if (uri != null) {
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('freiExtern: ${e.runtimeType}');
    }
  }
  if (!ok) {
    messenger?.showSnackBar(
        const SnackBar(content: Text('Die Seite ließ sich nicht öffnen.')));
  }
}

/// Opens [url] inside the app if it is an https page of a known source
/// (kFreiImAppHosts), otherwise in the system browser.
void freiImApp(BuildContext context, String titel, String url) {
  if (kIsWeb || !hostErlaubt(url)) {
    freiExtern(context, url);
    return;
  }
  Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => MaterieWebSeite(titel, url, nurHosts: kFreiImAppHosts)));
}

String freiArtName(FreiArt a) => switch (a) {
      FreiArt.buch => 'Buch',
      FreiArt.studie => 'Studie',
      FreiArt.artikel => 'Artikel',
      FreiArt.archiv => 'Archiv',
      FreiArt.hoerbuch => 'Hörbuch',
      FreiArt.film => 'Film',
      FreiArt.audio => 'Ton',
    };

/// One hit with its free ways to read, listen or watch.
class FreiTrefferKarte extends StatelessWidget {
  const FreiTrefferKarte(this.t, {super.key});
  final FreiTreffer t;

  @override
  Widget build(BuildContext context) {
    final zeile = [
      if (t.autor.isNotEmpty) t.autor,
      if (t.jahr.isNotEmpty) t.jahr,
    ].join(' · ');
    return FreiKarte(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.titel,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: kFreiText,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  height: 1.3)),
          if (zeile.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(zeile,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: kFreiLeise, fontSize: 14)),
          ],
          const SizedBox(height: 4),
          Text(
            [freiArtName(t.art), t.quelle, if (t.hinweis != null) t.hinweis!]
                .join(' · '),
            style: TextStyle(
                color: kFreiAkzent.withValues(alpha: 0.9), fontSize: 13),
          ),
          Wrap(
            spacing: 4,
            children: [
              if (t.lesen != null)
                TextButton.icon(
                  onPressed: () => freiImApp(context, t.titel, t.lesen!),
                  icon: const Icon(Icons.menu_book_outlined, size: 18),
                  label: Text(t.art == FreiArt.film || t.art == FreiArt.audio
                      ? 'Öffnen'
                      : 'Lesen'),
                ),
              if (t.pdf != null)
                TextButton.icon(
                  onPressed: () => freiExtern(context, t.pdf!),
                  icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                  label: const Text('PDF'),
                ),
              TextButton.icon(
                onPressed: () => freiExtern(context, t.link),
                icon: const Icon(Icons.open_in_new_rounded, size: 18),
                label: const Text('Zur Quelle'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Says honestly which sources did not answer.
String? freiAusfallText(List<String> ausgefallen) => ausgefallen.isEmpty
    ? null
    : '${ausgefallen.join(', ')} ${ausgefallen.length == 1 ? 'antwortet' : 'antworten'} '
        'gerade nicht. Die übrigen Treffer siehst du unten.';

/// Lets the user pick a photo from the phone. Null if cancelled.
Future<Uint8List?> freiBildWaehlen(BuildContext context) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  try {
    final x = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (x == null) return null;
    return await x.readAsBytes();
  } catch (e) {
    debugPrint('freiBildWaehlen: ${e.runtimeType}');
    messenger?.showSnackBar(const SnackBar(
        content: Text('Das Bild ließ sich nicht laden. Bitte erlaube den '
            'Zugriff auf Fotos und versuch es noch einmal.')));
    return null;
  }
}

/// Shares a finished picture; from the share sheet it can also be saved.
Future<void> freiTeilen(BuildContext context, Uint8List bytes, String name,
    {String mime = 'image/png'}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  try {
    if (kIsWeb) {
      await Share.shareXFiles(
          [XFile.fromData(bytes, mimeType: mime, name: name)]);
      return;
    }
    final dir = await getTemporaryDirectory();
    final file = await File('${dir.path}/$name').writeAsBytes(bytes);
    await Share.shareXFiles([XFile(file.path, mimeType: mime)],
        text: 'Erstellt mit der Weltenbibliothek');
  } catch (e) {
    debugPrint('freiTeilen: ${e.runtimeType}');
    messenger?.showSnackBar(const SnackBar(
        content: Text('Das Bild ließ sich nicht teilen. Bitte versuch es noch '
            'einmal.')));
  }
}

/// Empty state with a button to pick a photo.
class FreiBildLeer extends StatelessWidget {
  const FreiBildLeer({super.key, required this.text, required this.onWaehlen});
  final String text;
  final VoidCallback onWaehlen;

  @override
  Widget build(BuildContext context) => FreiKarte(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
        child: Column(
          children: [
            const Icon(Icons.add_photo_alternate, color: kFreiLeise, size: 44),
            const SizedBox(height: 12),
            Text(text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: kFreiLeise, fontSize: 15, height: 1.45)),
            const SizedBox(height: 16),
            FreiKnopf(
                text: 'Foto wählen',
                icon: Icons.photo_library_outlined,
                onPressed: onWaehlen),
          ],
        ),
      );
}
