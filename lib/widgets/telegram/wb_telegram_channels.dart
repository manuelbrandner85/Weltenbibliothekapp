// Our own Weltenbibliothek Telegram channels: a plain list with a join
// button each, one link that adds all of them as a Telegram folder, and a
// search over every post (index on the worker, /api/telegram/suche).
// Content stays on Telegram; the app only links to it.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../../config/api_config.dart';

class WbTelegramChannel {
  final String handle;
  final String name;
  final String text;
  final IconData icon;
  const WbTelegramChannel(this.handle, this.name, this.text, this.icon);

  Uri get uri => Uri.parse('https://t.me/$handle');
}

const wbTelegramChannels = <WbTelegramChannel>[
  WbTelegramChannel(
      'weltenbibliothekVerzeichnis',
      'Verzeichnis',
      'Alle Kanäle und das Register aller Themen mit Direktlinks.',
      Icons.list_alt_rounded),
  WbTelegramChannel(
      'Weltenbibliothek',
      'Hauptkanal',
      'Verborgenes Wissen aus Geschichte, Spiritualität und Wissenschaft.',
      Icons.auto_stories_rounded),
  WbTelegramChannel(
      'ArchivWeltenBibliothek',
      'Videoarchiv',
      'Dokus, Vorträge und Interviews, nach Themen geordnet.',
      Icons.play_circle_rounded),
  WbTelegramChannel('weltenbibliothekbilder', 'Bilder',
      'Karten, Grafiken und historische Bilder.', Icons.image_outlined),
  WbTelegramChannel('weltenbibliothekhoerbuch', 'Hörbücher',
      'Hörbücher und Hördokus zum Nachhören.', Icons.headset_rounded),
  WbTelegramChannel('weltenbibliothekpdf', 'PDF-Bücher',
      'Bücher, Schriften und Dokumente als PDF.', Icons.picture_as_pdf_rounded),
  WbTelegramChannel(
      'WeltenbibliothekWachauf',
      'Podcast „Wach auf, aber lach dabei“',
      'Gespräche mit Humor und Tiefgang.',
      Icons.mic_rounded),
  WbTelegramChannel(
      'Weltenbibliothekinfo',
      'Info',
      'Neuigkeiten und Hinweise rund um die Weltenbibliothek.',
      Icons.info_outline_rounded),
  WbTelegramChannel(
      'weltenbibliothekchat',
      'Chat und Diskussion',
      'Hier redest du mit anderen über die Themen. Suche: /suche Stichwort',
      Icons.forum_rounded),
];

/// Telegram folder link (t.me/addlist/...): adds all channels above with
/// one tap. Empty until the folder exists; the button stays hidden then.
const wbTelegramOrdnerLink = 'https://t.me/addlist/-hs3bNiHh0MyMzhi';

/// One hit of the channel search.
class WbTelegramTreffer {
  final String titel;
  final String kanalName;
  final String art;
  final Uri link;
  const WbTelegramTreffer(this.titel, this.kanalName, this.art, this.link);

  static WbTelegramTreffer? fromJson(Object? j) {
    if (j is! Map) return null;
    final link = Uri.tryParse('${j['link'] ?? ''}');
    final titel = '${j['titel'] ?? ''}'.trim();
    if (link == null || !link.host.endsWith('t.me') || titel.isEmpty) {
      return null;
    }
    return WbTelegramTreffer(
        titel, '${j['kanal_name'] ?? ''}', '${j['art'] ?? 'text'}', link);
  }

  IconData get icon => switch (art) {
        'video' => Icons.play_circle_rounded,
        'audio' => Icons.headset_rounded,
        'pdf' => Icons.picture_as_pdf_rounded,
        'bild' => Icons.image_outlined,
        _ => Icons.menu_book_rounded,
      };
}

/// Result of a search: hits, or a German message why there are none.
class WbTelegramSuchErgebnis {
  final List<WbTelegramTreffer> treffer;
  final String? fehler;
  const WbTelegramSuchErgebnis(this.treffer, [this.fehler]);
}

/// Searches all channel posts. Never throws; problems come back as text.
Future<WbTelegramSuchErgebnis> sucheInTelegram(String q,
    {http.Client? client}) async {
  final wort = q.trim();
  if (wort.length < 2) {
    return const WbTelegramSuchErgebnis(
        [], 'Bitte mindestens zwei Buchstaben eingeben.');
  }
  final c = client ?? http.Client();
  try {
    final uri = Uri.parse('${ApiConfig.workerUrl}/api/telegram/suche')
        .replace(queryParameters: {
      if (wort.startsWith('#')) 'thema': wort else 'q': wort,
    });
    final res = await c.get(uri).timeout(const Duration(seconds: 12));
    final data = jsonDecode(utf8.decode(res.bodyBytes));
    final roh = (data is Map ? data['treffer'] : null) as List? ?? const [];
    final treffer = roh
        .map(WbTelegramTreffer.fromJson)
        .whereType<WbTelegramTreffer>()
        .toList();
    final fehler = data is Map ? data['error'] as String? : null;
    if (treffer.isEmpty) {
      return WbTelegramSuchErgebnis(
          const [], fehler ?? 'Zu „$wort“ gibt es noch keinen Beitrag.');
    }
    return WbTelegramSuchErgebnis(treffer);
  } catch (_) {
    return const WbTelegramSuchErgebnis(
        [], 'Die Suche ist gerade nicht erreichbar. Prüfe deine Verbindung.');
  } finally {
    if (client == null) c.close();
  }
}

Future<void> _oeffne(BuildContext context, Uri uri, String name) async {
  final ok = await launchUrl(uri, mode: LaunchMode.externalApplication)
      .catchError((_) => false);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$name ließ sich nicht öffnen. Adresse: $uri')));
  }
}

/// Search field over all posts of all channels.
class WbTelegramSuche extends StatefulWidget {
  final Color accent;
  const WbTelegramSuche({super.key, this.accent = const Color(0xFF2AABEE)});

  @override
  State<WbTelegramSuche> createState() => _WbTelegramSucheState();
}

class _WbTelegramSucheState extends State<WbTelegramSuche> {
  final _feld = TextEditingController();
  WbTelegramSuchErgebnis? _ergebnis;
  bool _laeuft = false;

  @override
  void dispose() {
    _feld.dispose();
    super.dispose();
  }

  Future<void> _suchen() async {
    FocusScope.of(context).unfocus();
    setState(() => _laeuft = true);
    final e = await sucheInTelegram(_feld.text);
    if (!mounted) return;
    setState(() {
      _ergebnis = e;
      _laeuft = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final e = _ergebnis;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      TextField(
        controller: _feld,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => _suchen(),
        style: const TextStyle(color: Colors.white, fontSize: 15),
        decoration: InputDecoration(
          labelText: 'In allen Kanälen suchen',
          labelStyle: const TextStyle(color: Colors.white60),
          hintText: 'z. B. Atlantis oder #Hochkulturen',
          hintStyle: const TextStyle(color: Colors.white38),
          filled: true,
          fillColor: const Color(0xFF14110F),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          suffixIcon: IconButton(
            tooltip: 'Suchen',
            onPressed: _laeuft ? null : _suchen,
            icon: _laeuft
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : Icon(Icons.search_rounded, color: widget.accent),
          ),
        ),
      ),
      if (e != null && e.fehler != null)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text(e.fehler!,
              style: const TextStyle(color: Colors.white70, fontSize: 14)),
        ),
      if (e != null)
        for (final t in e.treffer)
          ListTile(
            contentPadding: EdgeInsets.zero,
            minVerticalPadding: 10,
            leading: Icon(t.icon, color: widget.accent),
            title: Text(t.titel,
                style: const TextStyle(color: Colors.white, fontSize: 15)),
            subtitle: Text(t.kanalName,
                style: const TextStyle(color: Colors.white54, fontSize: 13)),
            trailing: Icon(Icons.open_in_new_rounded,
                color: widget.accent.withValues(alpha: 0.8), size: 20),
            onTap: () => _oeffne(context, t.link, t.titel),
          ),
    ]);
  }
}

/// Card with all channels; tapping a row opens it in Telegram.
class WbTelegramChannelsCard extends StatelessWidget {
  final Color accent;
  const WbTelegramChannelsCard(
      {super.key, this.accent = const Color(0xFF2AABEE)});

  Future<void> _open(BuildContext context, WbTelegramChannel c) async {
    final ok = await launchUrl(c.uri, mode: LaunchMode.externalApplication)
        .catchError((_) => false);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              '${c.name} ließ sich nicht öffnen. Adresse: t.me/${c.handle}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF14110F),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: accent.withValues(alpha: 0.3)),
      ),
      child: Column(children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 14, 16, 4),
          child: Text(
              'Alle Kanäle der Weltenbibliothek auf Telegram. Tippe auf einen '
              'Kanal, um ihn in Telegram zu öffnen und beizutreten.',
              style:
                  TextStyle(color: Colors.white60, fontSize: 14, height: 1.4)),
        ),
        for (var i = 0; i < wbTelegramChannels.length; i++) ...[
          if (i > 0) const Divider(height: 1, color: Colors.white10),
          ListTile(
            minVerticalPadding: 12,
            leading: CircleAvatar(
              backgroundColor: accent.withValues(alpha: 0.15),
              child: Icon(wbTelegramChannels[i].icon, color: accent, size: 22),
            ),
            title: Text(wbTelegramChannels[i].name,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600)),
            subtitle: Text(wbTelegramChannels[i].text,
                style: const TextStyle(color: Colors.white54, fontSize: 14)),
            trailing: Icon(Icons.open_in_new_rounded,
                color: accent.withValues(alpha: 0.8), size: 20),
            onTap: () => _open(context, wbTelegramChannels[i]),
          ),
        ],
      ]),
    );
  }
}

/// Opens the channel list as a sheet.
Future<void> showWbTelegramChannels(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF0D0B0A),
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (ctx, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: const [
          Center(
            child: SizedBox(
                width: 40,
                height: 4,
                child: DecoratedBox(
                    decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.all(Radius.circular(2))))),
          ),
          SizedBox(height: 16),
          Text('Unsere Telegram-Kanäle',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600)),
          SizedBox(height: 12),
          _OrdnerKnopf(),
          WbTelegramSuche(),
          SizedBox(height: 16),
          WbTelegramChannelsCard(),
        ],
      ),
    ),
  );
}

/// One tap adds every channel as a Telegram folder.
class _OrdnerKnopf extends StatelessWidget {
  const _OrdnerKnopf();

  @override
  Widget build(BuildContext context) {
    if (wbTelegramOrdnerLink.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF2AABEE),
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        onPressed: () => _oeffne(context, Uri.parse(wbTelegramOrdnerLink),
            'Der Ordner mit allen Kanälen'),
        icon: const Icon(Icons.folder_special_rounded),
        label: const Text('Alle Kanäle mit einem Tipp abonnieren',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

/// Prominent banner for the start screen.
class WbTelegramBanner extends StatelessWidget {
  const WbTelegramBanner({super.key});

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF2AABEE);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Material(
        color: blue.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => showWbTelegramChannels(context),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: blue.withValues(alpha: 0.35)),
            ),
            child: Row(children: [
              const Icon(Icons.send_rounded, color: blue, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Unsere Telegram-Kanäle',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600)),
                    Text(
                        '${wbTelegramChannels.length} Kanäle: Videos, Bilder, '
                        'PDFs, Hörbücher, Podcast und Chat, mit Suche',
                        style: const TextStyle(
                            color: Colors.white60, fontSize: 13)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.white54),
            ]),
          ),
        ),
      ),
    );
  }
}
