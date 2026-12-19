// Our own Weltenbibliothek Telegram channels: a plain list with a join
// button each. Content stays on Telegram; the app only links to it.
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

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
      'Weltenbibliothek',
      'Weltenbibliothek',
      'Der Hauptkanal: Neuigkeiten, Videos und Beiträge aus allen Welten.',
      Icons.auto_stories_rounded),
  WbTelegramChannel(
      'ArchivWeltenBibliothek',
      'Video-Archiv',
      'Die große Sammlung an Dokumentationen und Vorträgen.',
      Icons.play_circle_rounded),
  WbTelegramChannel(
      'weltenbibliothekbilder',
      'Bilder',
      'Bilder, Grafiken und Fundstücke zu den Themen der Welten.',
      Icons.image_outlined),
  WbTelegramChannel('weltenbibliothekpdf', 'PDF',
      'Bücher, Studien und Dokumente zum Lesen.', Icons.picture_as_pdf_rounded),
  WbTelegramChannel('pdfarchivweltenbibliothek', 'PDF-Archiv',
      'Das Archiv mit älteren und seltenen Schriften.', Icons.archive_rounded),
  WbTelegramChannel('weltenbibliothekhoerbuch', 'Hörbücher',
      'Hörbücher und Vorträge zum Anhören.', Icons.headset_rounded),
  WbTelegramChannel('weltenbibliothekchat', 'Chat und Diskussion',
      'Hier redest du mit anderen über die Themen.', Icons.forum_rounded),
];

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
          WbTelegramChannelsCard(),
        ],
      ),
    ),
  );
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
                        'PDFs, Hörbücher und Chat',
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
