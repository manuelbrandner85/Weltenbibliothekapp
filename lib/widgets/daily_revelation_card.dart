// The thought of the day in Vorhang and Ursprung; the same for everyone and
// new every midnight.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';

import '../data/ursprung_gedanken.dart';
import 'wb/wb_box_decoration.dart';
import 'wb/wb_panel.dart';
import 'welten/wissen_bausteine.dart';

// dart2js-Bug-Workaround: Named Records kompilieren nicht zuverlaessig.
class Principle {
  final String title;
  final String body;

  /// Page with the details, if the text states a fact.
  final String? quelle;
  const Principle({required this.title, required this.body, this.quelle});
}

class DailyRevelationCard extends StatelessWidget {
  final WBWorld world;
  final Principle principle;

  const DailyRevelationCard({
    super.key,
    required this.world,
    required this.principle,
  });

  static Principle today(List<Principle> set) {
    final now = DateTime.now();
    return set[now.difference(DateTime(now.year)).inDays % set.length];
  }

  static const List<Principle> ursprungInsights = ursprungGedanken;

  // Kuratierte Macht-Prinzipien (Kurzform, inspiriert von Greene/Cialdini/
  // Sun Tzu). Erweiterbar.
  static const List<Principle> vorhangPrinciples = [
    Principle(
      title: 'Verberge deine Absichten',
      body:
          'Halte Menschen im Unklaren, und sie können sich nicht verteidigen. '
          'Was sie nicht kommen sehen, können sie nicht abwehren.',
    ),
    Principle(
      title: 'Rede nie mehr als nötig',
      body: 'Wer viel sagt, sagt Banales: und gibt Angriffsfläche. Schweigen '
          'wirkt machtvoller und lässt andere sich offenbaren.',
    ),
    Principle(
      title: 'Geben und Nehmen',
      body: 'Ein kleiner Gefallen erzeugt das Bedürfnis, ihn zu erwidern. Wer '
          'zuerst gibt, kontrolliert oft den nächsten Zug.',
    ),
    Principle(
      title: 'Sozialer Beweis',
      body: 'Menschen orientieren sich am Verhalten anderer. Zeige, dass viele '
          'etwas tun: und der Einzelne folgt fast automatisch.',
    ),
    Principle(
      title: 'Knappheit',
      body: 'Was selten ist, wirkt wertvoller. Verfügbarkeit zu begrenzen '
          'steigert Begehrlichkeit stärker als jedes Argument.',
    ),
    Principle(
      title: 'Framing',
      body: 'Nicht die Fakten entscheiden, sondern ihr Rahmen. Wer den Kontext '
          'setzt, bestimmt, wie die gleiche Information gedeutet wird.',
    ),
    Principle(
      title: 'Ankereffekt',
      body: 'Die erste Zahl im Raum prägt alle folgenden Urteile. Wer zuerst '
          'ankert, verschiebt die gesamte Verhandlung.',
    ),
    Principle(
      title: 'Spiegle, um zu binden',
      body: 'Subtiles Angleichen von Sprache und Körperhaltung erzeugt '
          'unbewusstes Vertrauen. Ähnlichkeit schafft Nähe.',
    ),
    Principle(
      title: 'Lass andere die Arbeit tun',
      body: 'Nutze fremde Kompetenz und Energie für deine Ziele: aber sorge '
          'dafür, dass der Verdienst dir zugeschrieben wird.',
    ),
    Principle(
      title: 'Kenne das Spielfeld',
      body: 'Sun Tzu: Wer sich selbst und den Gegner kennt, muss hundert '
          'Schlachten nicht fürchten. Aufklärung schlägt Stärke.',
    ),
    Principle(
      title: 'Kontrolliere die Optionen',
      body: 'Lass andere wählen: aber zwischen Alternativen, die DU gesetzt '
          'hast. Die Illusion der Wahl ist machtvoller als Zwang.',
    ),
    Principle(
      title: 'Geduld als Waffe',
      body: 'Wer warten kann, diktiert das Tempo. Ungeduld ist eine Schwäche, '
          'die der Geduldige gegen den Hastigen ausspielt.',
    ),
    Principle(
      title: 'Erzeuge Abhängigkeit',
      body: 'Mache dich unverzichtbar. Solange andere dich brauchen, bist du '
          'sicher: Loyalität folgt dem Eigeninteresse.',
    ),
    Principle(
      title: 'Das Gesetz der Verknappung von Lob',
      body: 'Selten verteiltes Lob wiegt schwerer. Wer ständig lobt, entwertet '
          'die eigene Anerkennung.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return WBPanel(
      world: world,
      padding: const EdgeInsets.fromLTRB(18, 14, 8, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Gedanke des Tages',
                  style: TextStyle(color: Colors.white60, fontSize: 14),
                ),
              ),
              IconButton(
                tooltip: 'Text kopieren',
                icon: Icon(
                  Icons.copy_rounded,
                  color: context.wb.palette(world).primary,
                  size: 20,
                ),
                onPressed: () {
                  Clipboard.setData(
                    ClipboardData(
                      text: '${principle.title}\n\n${principle.body}',
                    ),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Text kopiert')),
                  );
                },
              ),
            ],
          ),
          Text(
            principle.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Text(
              principle.body,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 16,
                height: 1.5,
              ),
            ),
          ),
          if (principle.quelle != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => oeffneQuelle(context, principle.quelle!),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(48, 48),
                  foregroundColor: context.wb.palette(world).primary,
                ),
                child: const Text('Mehr dazu lesen'),
              ),
            ),
        ],
      ),
    );
  }
}
