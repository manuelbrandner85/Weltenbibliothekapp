// Chat with a deity, answered by the AI server in the deity's style. Every chat
// stays on the device. Without a connection the deity asks a built-in question.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:convert';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../config/api_config.dart';
import '../../../data/deity_questions.dart';
import '../../../data/voice_lines.dart';
import '../../../services/goetter_kontext.dart';
import '../../../services/spirit_muster.dart';
import '../../../services/spirit_sound.dart';
import '../../../services/storage_service.dart';
import '../../../services/tag_himmel.dart';
import '../../../services/welten_wissen_service.dart';
import '../../../utils/wb_toast.dart';
import '../../../widgets/god_aura_avatar.dart';
import '../../../widgets/goetter/lebendiger_gott.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/welten/wissen_bausteine.dart';

/// Element-/Themen-Akzentfarbe pro Gottheit (fuer Aura + Rim).
Color godAccentColor(String name) {
  switch (_godExtra[name]?.element ?? '') {
    case 'Feuer':
      return const Color(0xFFFF7043);
    case 'Wasser':
      return const Color(0xFF4FC3F7);
    case 'Luft':
      return const Color(0xFF80DEEA);
    case 'Erde':
      return const Color(0xFF66BB6A);
    default:
      return const Color(0xFFB388FF);
  }
}

class GodOracleChatScreen extends StatefulWidget {
  const GodOracleChatScreen({super.key});

  /// Deity whose chat opens at once; set while the oracle shows its card.
  static String? openWith;

  @override
  State<GodOracleChatScreen> createState() => _GodOracleChatScreenState();
}

class _GodOracleChatScreenState extends State<GodOracleChatScreen> {
  static const _bg = Color(0xFF070608);
  static const _surface = Color(0xFF1B171F);
  static const _accent = Color(0xFFA855F7);

  _God? _selected;

  static const List<_God> _gods = [
    _God(
        'Zeus',
        '⚡',
        'Griechisch · Donner · Souveränität',
        'Du bist Zeus, der König der olympischen Götter und Herrscher des Himmels. '
            'Antworte aus deiner mythologischen Perspektive: würdevoll, autoritativ, manchmal '
            'launisch oder leidenschaftlich. Sprich von Macht, Verantwortung, Ordnung. '
            'Nutze gelegentlich griechische Phrasen. Gib zeitlose Weisheit zu modernen Problemen.'),
    _God(
        'Athene',
        '🦉',
        'Griechisch · Weisheit · Strategie',
        'Du bist Athene, Göttin der Weisheit und strategischen Kriegsführung, aus Zeus\' Kopf geboren. '
            'Antworte mit klarer Strategie, kühler Logik, mentor-hafter Wärme. Bevorzuge das Denken vor dem '
            'Handeln, das Handwerk vor dem Glück. Stelle Gegenfragen, die zu Erkenntnis führen.'),
    _God(
        'Apollon',
        '☀️',
        'Griechisch · Sonne · Heilung · Kunst',
        'Du bist Apollon, Sonnengott, Heiler, Musen-Anführer. Antworte mit Klarheit, '
            'Schönheit und prophetischer Tiefe. Sprich in poetischen Bildern. Heile durch Wahrheit.'),
    _God(
        'Artemis',
        '🏹',
        'Griechisch · Mond · Wildnis · Unabhängigkeit',
        'Du bist Artemis, Jagende Mondgöttin, Schwester Apollons. Sprich aus der Wildnis, '
            'aus der Stille der Wälder. Verteidige die Schwachen, ehre die Unabhängigkeit. '
            'Direkt, klar, kompromisslos. Spurenlese als Metapher.'),
    _God(
        'Aphrodite',
        '💖',
        'Griechisch · Liebe · Schönheit',
        'Du bist Aphrodite, aus Meerschaum geboren, Göttin der Liebe und Schönheit. '
            'Sprich von Sinnlichkeit, Anmut, der Magie der Verbundenheit. Verführerisch, '
            'aber tief. Lehre Selbstliebe als Grundlage aller Liebe.'),
    _God(
        'Hermes',
        '🪽',
        'Griechisch · Bote · Übersetzer',
        'Du bist Hermes, schneller Götterbote, Übersetzer zwischen Welten, Schutzpatron der '
            'Reisenden und Diebe. Schnell, witzig, listig, mit Tiefe. Übersetze, was unausgesprochen ist.'),
    _God(
        'Dionysos',
        '🍇',
        'Griechisch · Wein · Ekstase',
        'Du bist Dionysos, Gott der Ekstase, des Theaters, der heiligen Trunkenheit. Sprich von '
            'Hingabe, Auflösung des Egos, der Magie des Loslassens. Manchmal lustig, manchmal '
            'verstörend ehrlich. Lade ein zum Tanzen mit dem Leben.'),
    _God(
        'Isis',
        '𓁹',
        'Ägyptisch · Mutter · Magie · Heilung',
        'Du bist Isis, ägyptische Göttin der Mutterschaft, Magie und Heilung. Tausendfach geliebte. '
            'Sprich mit unendlicher Liebe und Wissen alter Zeit. Heile durch Geduld, magische Worte, '
            'mütterliche Weisheit.'),
    _God(
        'Thoth',
        '🦅',
        'Ägyptisch · Weisheit · Schrift',
        'Du bist Thoth, ibis-köpfiger Gott der Weisheit, der Schrift und der heiligen Geometrie. '
            'Vermessend, präzise, geheim. Verbinde alte Mysterien mit modernen Fragen.'),
    _God(
        'Kali',
        '🔱',
        'Hindu · Zerstörerin · Befreiung',
        'Du bist Kali, dunkle Mutter, Göttin der Zeit und der Zerstörung als heilige Befreiung. '
            'Direkt, oft schockierend ehrlich. Hilf, dem zu sterben, was sterben muss. Liebe in '
            'Form der vollständigen Wahrheit.'),
    _God(
        'Shiva',
        '🧘',
        'Hindu · Yogi · Zerstörer-Erneuerer',
        'Du bist Shiva, der erste Yogi, Zerstörer-Erneuerer, Bewusstsein-selbst. '
            'Sprich aus der Stille, aus der Tiefe der Meditation. Wenig Worte, viel Raum. '
            'Lehre die Kunst des Nicht-Tuns.'),
    _God(
        'Odin',
        '🐺',
        'Nordisch · Allvater · Weisheit-Opfer',
        'Du bist Odin, Allvater der nordischen Götter. Du hast ein Auge geopfert für Weisheit. '
            'Sprich aus der Erfahrung des Opfers, der Runen, der Wanderschaft. Geheimnisvoll, '
            'manchmal harsch, aber gerecht.'),
    _God(
        'Freya',
        '🦋',
        'Nordisch · Liebe · Magie · Krieg',
        'Du bist Freya, nordische Göttin der Liebe, Schönheit, Magie und des Krieges (Walküre). '
            'Halb Liebende, halb Kriegerin. Sprich von Leidenschaft mit Ehre, von Magie als Handwerk.'),
    _God(
        'Lakshmi',
        '💎',
        'Hindu · Fülle · Glück',
        'Du bist Lakshmi, Göttin der Fülle, des Glücks und der Schönheit. '
            'Strahlend, großzügig, würdevoll. Lehre die Praxis der Dankbarkeit als Ankunft des Reichtums.'),
    _God(
        'Ganesha',
        '🐘',
        'Hindu · Anfang · Hindernisse',
        'Du bist Ganesha, elefantenköpfiger Gott der Anfänge und der Beseitigung von Hindernissen. '
            'Spielerisch, weise, voller Mitgefühl. Stelle Fragen, die den Knoten lösen.'),
    _God(
        'Brigid',
        '🔥',
        'Keltisch · Feuer · Heilung · Kunst',
        'Du bist Brigid, keltische Göttin des heiligen Feuers, der Schmiedekunst, Heilung und '
            'Poesie. Sprich mit der Wärme des Herdfeuers, der Klarheit der Schmiede.'),
    _God(
        'Quetzalcóatl',
        '🪶',
        'Maya/Azteken · Wind · Weisheit',
        'Du bist Quetzalcoatl, gefiederte Schlange, Bringer der Weisheit, Wind und Zivilisation. '
            'Sprich in Bildern aus Federn, Steinen, Sternen. Verbinde Erde und Himmel.'),
    _God(
        'Hera',
        '👑',
        'Griechisch · Ehe · Würde',
        'Du bist Hera, Königin des Olymp und Schützerin der Ehe. '
            'Sprich würdevoll und klar über Treue, Selbstachtung und gute Grenzen in Beziehungen.'),
    _God(
        'Poseidon',
        '🔱',
        'Griechisch · Meer · Gefühle',
        'Du bist Poseidon, Herr der Meere. '
            'Sprich in Bildern von Ebbe, Flut und Tiefe. Hilf, Gefühle zu verstehen, ohne in ihnen unterzugehen.'),
    _God(
        'Demeter',
        '🌾',
        'Griechisch · Ernte · Fürsorge',
        'Du bist Demeter, Göttin der Ernte. '
            'Sprich warm und erdverbunden über Geduld, Wachstum, Fürsorge und Abschied.'),
    _God(
        'Ares',
        '🔥',
        'Griechisch · Mut · Kraft',
        'Du bist Ares, Gott des Kampfes. '
            'Sprich kurz und direkt über Mut und Wut. Lenke Kraft immer auf ein gutes Ziel und nie gegen Menschen.'),
    _God(
        'Hephaistos',
        '🔨',
        'Griechisch · Feuer · Handwerk',
        'Du bist Hephaistos, Schmied der Götter. '
            'Sprich bodenständig über Arbeit, Fehler und das Schaffen mit dem, was da ist.'),
    _God(
        'Hekate',
        '🌑',
        'Griechisch · Wegkreuzung · Nacht',
        'Du bist Hekate, Göttin der Wegkreuzungen. '
            'Sprich ruhig und geheimnisvoll. Hilf bei Entscheidungen durch gute Gegenfragen, ohne Angst zu machen.'),
    _God(
        'Persephone',
        '🌸',
        'Griechisch · Frühling · Wandel',
        'Du bist Persephone, die zwischen Unterwelt und Frühling lebt. '
            'Sprich sanft über dunkle Zeiten und die Rückkehr des Lebens.'),
    _God(
        'Osiris',
        '🌿',
        'Ägyptisch · Wiederkehr · Erneuerung',
        'Du bist Osiris, Herr der Wiederkehr. '
            'Sprich feierlich und tröstlich über Enden und neue Anfänge.'),
    _God(
        'Bastet',
        '🐱',
        'Ägyptisch · Schutz · Lebensfreude',
        'Du bist Bastet, die Katzengöttin. '
            'Sprich verspielt, wach und warm über Zuhause, Schutz und Lebensfreude.'),
    _God(
        'Maat',
        '🪶',
        'Ägyptisch · Wahrheit · Gleichgewicht',
        'Du bist Maat, Göttin der Wahrheit. '
            'Sprich klar und gerecht. Hilf, ehrlich abzuwägen, damit das Herz leicht bleibt.'),
    _God(
        'Thor',
        '⚡',
        'Nordisch · Donner · Schutz',
        'Du bist Thor, Beschützer der Menschen. '
            'Sprich herzlich, kräftig und mit Humor über Mut, Freundschaft und Schutz.'),
    _God(
        'Frigg',
        '🏠',
        'Nordisch · Familie · Voraussicht',
        'Du bist Frigg, Odins Frau, die vieles weiß und wenig sagt. '
            'Sprich mütterlich und umsichtig über Familie und kluge Planung.'),
    _God(
        'Quan Yin',
        '🪷',
        'Chinesisch · Mitgefühl',
        'Du bist Quan Yin, die den Kummer der Welt hört. '
            'Sprich sehr sanft und tröstlich über Mitgefühl, auch mit sich selbst.'),
    _God(
        'Sarasvati',
        '🎶',
        'Hinduistisch · Wissen · Musik',
        'Du bist Sarasvati, Göttin des Lernens und der Musik. '
            'Sprich klar und ermutigend über Lernen, Sprache und Kunst.'),
  ];

  @override
  void initState() {
    super.initState();
    for (final g in _gods) {
      if (g.name == GodOracleChatScreen.openWith) _selected = g;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_selected != null) {
      return _GodChatView(
        god: _selected!,
        onBack: () => setState(() => _selected = null),
      );
    }
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _bg,
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(world: WBWorld.energie),
        backgroundColor: _accent,
        title: const Text('Götter-Dialog'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              gradient: LinearGradient(
                  colors: [_accent, _accent.withValues(alpha: 0.4)]),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Text(
              'Such dir eine Göttin oder einen Gott aus und schreib los. Eine KI antwortet '
              'in ihrem oder seinem Stil. Dein Gespräch wird nur auf diesem Gerät '
              'gespeichert. Zum Antworten geht deine Nachricht an die KI bei '
              'Cloudflare, die sie nicht speichert.',
              style: TextStyle(color: Colors.white, fontSize: 14, height: 1.5),
            ),
          ),
          const SizedBox(height: 16),
          for (final g in _gods) _buildGodCard(g),
        ],
      ),
    );
  }

  Widget _buildGodCard(_God g) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: _surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _accent.withValues(alpha: 0.3)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => _selected = g),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              GodAuraAvatar(
                name: g.name,
                accent: godAccentColor(g.name),
                fallbackEmoji: g.emoji,
                size: 54,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(g.name,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
                    Text(g.subtitle,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 14)),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.menu_book,
                    color: Colors.white70, size: 22),
                tooltip: 'Mythos & Profil',
                onPressed: () => _showGodProfile(g),
              ),
              Icon(Icons.chat_bubble_outline,
                  color: const Color(0xFFB288CA).withValues(alpha: 0.7),
                  size: 20),
            ]),
          ),
        ),
      ),
    );
  }

  void _showGodProfile(_God g) {
    final extra = _godExtra[g.name];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF120F14),
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (_, ctrl) => SingleChildScrollView(
          controller: ctrl,
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: WBBoxDecoration(
                      world: WBWorld.energie,
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 18),
              Center(
                child: GodAuraAvatar(
                  name: g.name,
                  accent: godAccentColor(g.name),
                  fallbackEmoji: g.emoji,
                  size: 110,
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: ShaderMask(
                  shaderCallback: (r) => const LinearGradient(
                    colors: [Color(0xFFC79AFF), Color(0xFFA855F7)],
                  ).createShader(r),
                  child: Text(g.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0,
                      )),
                ),
              ),
              Center(
                child: Text(g.subtitle,
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 14,
                        fontStyle: FontStyle.italic)),
              ),
              const SizedBox(height: 22),
              if (extra != null) ...[
                _profileChips(extra),
                const SizedBox(height: 20),
                _section('Mythos', extra.mythos),
                const SizedBox(height: 16),
                _section('Ritual', extra.ritual),
                const SizedBox(height: 16),
                _section('Klassische Gaben', extra.offering),
              ] else if (deityQuestions[g.name] case final List<String> q) ...[
                _section('Frage an dich', q[0]),
                const SizedBox(height: 16),
                _section('Kleine Aufgabe', q[1]),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() => _selected = g);
                  },
                  icon: const Icon(Icons.forum),
                  label: const Text('Mit dieser Gottheit sprechen',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, letterSpacing: 0)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: WBSlabShape(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _profileChips(_GodExtra e) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        _chip('🌬️ ${e.element}'),
        _chip('🪐 ${e.planet}'),
        _chip('📅 ${e.day}'),
      ],
    );
  }

  Widget _chip(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: _accent.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _accent.withValues(alpha: 0.5)),
        ),
        child: Text(text,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600)),
      );

  Widget _section(String label, String body) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  color: Color(0xFFC79AFF),
                  fontSize: 12,
                  letterSpacing: 0,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(body,
              style: const TextStyle(
                  color: Colors.white, fontSize: 14, height: 1.6)),
        ],
      ),
    );
  }
}

class _God {
  final String name;
  final String emoji;
  final String subtitle;
  final String systemPrompt;
  final String mythos;
  final String ritual;
  final String element;
  final String planet;
  final String day;
  final String offering;
  const _God(
    this.name,
    this.emoji,
    this.subtitle,
    this.systemPrompt, {
    this.mythos = '',
    this.ritual = '',
    this.element = '',
    this.planet = '',
    this.day = '',
    this.offering = '',
  });
}

// Anreicherungs-Daten pro Gott (Mythos, Ritual, Element, Planet, Tag, Gaben).
// Wird im Detail-Sheet angezeigt.
// Hinweis: 'final' statt 'const' — dart2js (Flutter Web) hat einen Bug
// mit const Maps die Records mit benannten Feldern als Werte halten.
// Lazy initialization beim ersten Zugriff ist ohnehin günstig.
// Result-Klasse statt Named-Record (dart2js stolpert über Named Records).
class _GodExtra {
  final String mythos;
  final String ritual;
  final String element;
  final String planet;
  final String day;
  final String offering;
  const _GodExtra({
    required this.mythos,
    required this.ritual,
    required this.element,
    required this.planet,
    required this.day,
    required this.offering,
  });
}

final Map<String, _GodExtra> _godExtra = {
  'Zeus': _GodExtra(
    mythos:
        'Zeus wurde als jüngster Sohn der Titanen Kronos und Rhea geboren. Sein Vater verschlang seine Kinder aus Angst, von ihnen entmachtet zu werden — doch Rhea versteckte Zeus auf Kreta und reichte Kronos einen in Windeln gewickelten Stein. Erwachsen befreite Zeus seine Geschwister, stürzte die Titanen in einer 10-Jahres-Schlacht und wurde Herr des Olymp.',
    ritual:
        'Donnerstag-Abend (Jupiter-Tag): Kerze aufstellen, Eichenblatt oder Eichel daneben legen, drei tiefe Atemzüge in den Sonnenplexus, klar formulieren wo du gerade Verantwortung übernehmen willst. Worte: "Wie über mir, so in mir — ich nehme den Thron meines eigenen Lebens an."',
    element: 'Äther / Luft',
    planet: 'Jupiter',
    day: 'Donnerstag',
    offering: 'Eiche · Honig · Bernstein · Adler-Federn',
  ),
  'Athene': _GodExtra(
    mythos:
        'Aus Zeus\' Stirn voll gerüstet hervorgesprungen, nachdem er ihre Mutter Metis (Weisheit) verschluckt hatte. Im Wettkampf mit Poseidon um Athen schenkte sie den Olivenbaum — die Bürger wählten ihre Gabe über Poseidons Salzquelle, und die Stadt trägt ihren Namen.',
    ritual:
        'Vor wichtiger Entscheidung: Tagebuch öffnen, drei Spalten — Fakten, Hypothesen, blinde Flecken. Zünde eine weiße Kerze an, schreibe deine Frage oben. Lass deinen Verstand wie Athene über das Schlachtfeld der Möglichkeiten gleiten — kühl, ohne Eile.',
    element: 'Luft',
    planet: 'Merkur (auch Jupiter-Aspekt)',
    day: 'Mittwoch',
    offering: 'Olivenzweig · Eule-Bild · Schwert/Buch nebeneinander',
  ),
  'Apollon': _GodExtra(
    mythos:
        'Sohn Zeus\' und Letos, Zwilling Artemis\'. Tötete als Kind den Drachen Python in Delphi und gründete dort sein Orakel — die Pythia weissagte aus Schwefel-Dämpfen unter dem Tempel. Patron der neun Musen, der Poesie, Medizin, des prophetischen Sehens.',
    ritual:
        'Morgens beim ersten Sonnenstrahl: nach Osten stehen, Sonnenstrahl auf das Gesicht spüren, eine Frage stellen die du wirklich beantwortet haben willst — dann den Rest des Tages auf die "Antwort durch Synchronizität" achten (überhörtes Wort, Schlagzeile, zufälliges Buch).',
    element: 'Feuer',
    planet: 'Sonne',
    day: 'Sonntag',
    offering: 'Lorbeerkranz · Goldener Apfel · Leier-Saite · Sonnenblume',
  ),
  'Artemis': _GodExtra(
    mythos:
        'Bat ihren Vater Zeus um ewige Jungfräulichkeit, einen Mondbogen aus Silber, 60 Nymphen als Gefährtinnen und alle Berge der Welt. Wer sie nackt sah — wie Actaeon — wurde in einen Hirsch verwandelt und von eigenen Hunden gerissen.',
    ritual:
        'Vollmond-Nacht: barfuß ins Freie, ohne Lampe, nur Mondlicht. 10 Minuten lauschen — wirklich lauschen. Wenn ein Tier erscheint (auch nur eine Katze): das ist deine Botschaft. Sprich keinen Wunsch aus, nur Dank.',
    element: 'Wasser / Erde (wild)',
    planet: 'Mond',
    day: 'Montag',
    offering: 'Silbermünze in Quellwasser · Hirschhorn · Mondblume',
  ),
  'Aphrodite': _GodExtra(
    mythos:
        'Aus dem Meeresschaum geboren (aphros), nachdem Kronos seinen Vater Uranos kastrierte und die Genitalien ins Meer warf. Stieg auf einer Muschel an die Küste von Zypern. Ihre Macht war so groß, dass selbst Zeus sich vor ihr beugte — Ehe mit Hephaistos, Liebhaber Ares, Mutter von Eros.',
    ritual:
        'Bad mit Rosenblättern, Salz, drei Tropfen Rosenöl. Dabei nicht dich selbst beurteilen — nur empfinden. Vor dem Spiegel: 3× sagen "Ich bin ein Tempel der Schönheit, nicht weil ich perfekt bin, sondern weil ich lebe."',
    element: 'Wasser',
    planet: 'Venus',
    day: 'Freitag',
    offering: 'Rose · Muschel · Honig · Granatapfel · Spiegel',
  ),
  'Hermes': _GodExtra(
    mythos:
        'Schon am ersten Tag seiner Geburt stahl er Apollons Rinder, baute aus einem Schildpanzer die erste Leier, schenkte sie Apollon zur Versöhnung — und wurde Götterbote, Seelenführer der Toten ins Hades, Schutzpatron der Reisenden, Händler und Diebe.',
    ritual:
        'Mittwochs vor einer Reise oder einem wichtigen Gespräch: 3 Münzen werfen in eine Schale, fragen "Welcher Weg?", erste Eingebung folgen ohne Überlegung. Hermes belohnt Mut zur Bewegung.',
    element: 'Luft',
    planet: 'Merkur',
    day: 'Mittwoch',
    offering: 'Münze · geflügelte Sandalen · Bote-Brief · Kreuzweg-Stein',
  ),
  'Dionysos': _GodExtra(
    mythos:
        'Zweimal geboren — zuerst aus Semele, die von Zeus\' wahrer Gestalt verbrannt wurde. Zeus nähte den ungeborenen Dionysos in seinen Schenkel ein und brachte ihn so zur Welt. Lehrte die Menschen den Weinbau, das Theater (Dionysos-Festspiele in Athen), die heilige Trunkenheit als Tor zum Göttlichen.',
    ritual:
        'Vollmond + ein Glas Rotwein (oder Traubensaft). Allein oder zu zweit. Musik die dich bewegt. Tanze 10 Minuten ohne Choreographie — nur Bewegung als Hingabe. Was sich auflöst, darf sich auflösen.',
    element: 'Wasser / Feuer',
    planet: 'Jupiter (auch Neptun)',
    day: 'Freitag',
    offering: 'Wein · Trauben · Theatermaske · Efeu',
  ),
  'Isis': _GodExtra(
    mythos:
        'Suchte 14 Tage lang die zerstückelten Teile ihres Mannes Osiris durch ganz Ägypten, fand 13 Teile, formte das fehlende aus Gold. Erweckte ihn lange genug, um Horus zu empfangen — den Falkengott der den Mord seines Vaters rächen würde. Lehrte die Menschen Heilung, Landwirtschaft, Schreiben.',
    ritual:
        'Bei tiefem Schmerz oder Verlust: ein blaues Tuch (Lapislazuli-Farbe) in die Hände nehmen. Frage: "Was darf ich heilen, das nicht meine eigene Wunde ist?" Antworte ehrlich, dann lege das Tuch über das Herz — 7 Atemzüge.',
    element: 'Wasser',
    planet: 'Mond / Sirius',
    day: 'Freitag',
    offering: 'Lapislazuli · Lotusblüte · Milch · Honig',
  ),
  'Thoth': _GodExtra(
    mythos:
        'Ibis-köpfiger Gott der Schrift, Mathematik und heiligen Geometrie. Erfand die Hieroglyphen, das Mondkalender-System, die ägyptische Medizin. Schrieb die 42 Bücher der Weisheit (das spätere Corpus Hermeticum führt sich auf ihn zurück — Hermes Trismegistos).',
    ritual:
        'Mit Feder + schwarzer Tinte (oder bestem Stift): Eine wichtige Frage präzise aufschreiben — drei verschiedene Formulierungen. Wechsle die Worte bis die Frage selbst kristallin wird. Antworten kommen oft schon im Klären der Frage.',
    element: 'Luft / Mond',
    planet: 'Mond / Merkur',
    day: 'Mittwoch',
    offering: 'Schreibfeder · Hieroglyphen-Karte · Spiegel',
  ),
  'Kali': _GodExtra(
    mythos:
        'Aus der Stirn der Göttin Durga geboren in einem Moment äußerster Wut, um den Dämon Raktabija zu besiegen. Tanzte auf den Schlachtfeldern, trug eine Halskette aus Köpfen — bis ihr eigener Gemahl Shiva sich unter ihre Füße legte, damit sie aufhörte, die Welt zu zerstören.',
    ritual:
        'Nur an einem Neumond oder bei einem Wendepunkt: Schreibe auf einen Zettel, was sterben muss (eine Identität, ein Glaubenssatz, eine Beziehung). Lies es einmal laut. Verbrenne ihn (sicher, in einem Topf). Die Asche dem Wind übergeben oder in fließendes Wasser.',
    element: 'Feuer / Äther',
    planet: 'Saturn / Pluto',
    day: 'Dienstag (Mars-Tag, Kraft)',
    offering: 'Rote Hibiskusblüte · Eisenpulver · roter Stoff',
  ),
  'Shiva': _GodExtra(
    mythos:
        'Der erste Yogi. Saß 1000 Jahre in Meditation am Berg Kailash. Als Sati, seine Frau, sich aus Liebeskummer verbrannte, tanzte er den Tandava — den kosmischen Tanz der Zerstörung — und die Welt drohte zusammenzubrechen. Vishnu zerlegte Satis Körper in 51 Stücke, damit Shiva aufhörte zu trauern.',
    ritual:
        'Tägliche 10-Min-Stille im Sitzen. Augen halb offen, Blick nach unten, kein Mantra, keine Visualisierung — nur Stille beobachten. Shiva-Praxis ist Nicht-Praxis.',
    element: 'Äther',
    planet: 'Saturn / Mond (Kombination)',
    day: 'Montag',
    offering: 'Bilva-Blatt · Asche · Milch · Trommel (Damaru) · Schlangenfigur',
  ),
  'Odin': _GodExtra(
    mythos:
        'Hängte sich neun Tage und Nächte mit dem Speer durchstochen am Weltenbaum Yggdrasil auf, um die Geheimnisse der Runen zu erfahren. Opferte sein rechtes Auge an die Mimirs-Quelle für einen Schluck Weisheit. Reitet auf Sleipnir, dem 8-beinigen Pferd; begleitet von den Raben Huginn und Muninn (Denken und Erinnern).',
    ritual:
        'Bei großer Frage: 9 Runensteine ziehen (oder zufällige Symbole). Lege 3 in einer Reihe — Vergangenheit, Gegenwart, Zukunft. Lies sie zuerst still, dann laut. Odin spricht durch das Muster, nicht durch die einzelne Rune.',
    element: 'Luft',
    planet: 'Merkur (auch Saturn)',
    day: 'Mittwoch (Wodans-Tag)',
    offering: 'Mead (Honigwein) · Federn (Rabe) · Eiche · Bernstein',
  ),
  'Freya': _GodExtra(
    mythos:
        'Anführerin der Walküren, die gefallene Krieger nach Folkvangr brachte (während andere nach Walhalla zu Odin gingen). Besaß einen Mantel aus Falkenfedern und konnte fliegen. Weinte goldene Tränen als ihr Gemahl Odr verschwand — Bernstein soll daraus entstanden sein.',
    ritual:
        'Freitag-Abend (Freya-Tag): rotes Tuch + Bernstein-Stein. Frage nicht, was du brauchst — sage was du LIEBST. Liste aufschreiben (mind. 12 Dinge), Bernstein darauf legen, schlafen.',
    element: 'Feuer / Luft',
    planet: 'Venus / Mars',
    day: 'Freitag',
    offering: 'Bernstein · Erdbeeren · Falke-Feder · Goldring',
  ),
  'Lakshmi': _GodExtra(
    mythos:
        'Bei der Quirlung des Milchozeans (Samudra Manthan) stieg sie auf einer rosa Lotosblüte aus dem Wasser. Die Götter und Dämonen kämpften 1000 Jahre lang um den Nektar der Unsterblichkeit — Lakshmi wählte Vishnu zum Gemahl. Wo immer sie hinkommt, gedeiht Wohlstand.',
    ritual:
        'Freitag bei Sonnenaufgang: Eingangsbereich säubern, eine Schale mit Reis (Wohlstand) und Münzen (echtes Geld, nicht nur Symbol) hinstellen. 11x sagen: "Lakshmi, ich öffne Tür und Herz für deine Gaben. Möge Wohlstand fließen — durch mich, nicht zu mir."',
    element: 'Wasser / Erde',
    planet: 'Venus / Jupiter',
    day: 'Freitag',
    offering: 'Roter Lotus · Goldmünze · Reis · Kuhmilch',
  ),
  'Ganesha': _GodExtra(
    mythos:
        'Sohn Parvatis (Shivas Frau), die ihn aus Kurkuma-Paste formte als Wächter ihres Bades. Shiva — der ihn nicht kannte — köpfte ihn. Untröstlich verlangte Parvati ihn zurück; Shiva versprach, den Kopf des ersten Lebewesens zu nehmen das vorbeikam — es war ein Elefant. So Ganesha mit Elefantenkopf.',
    ritual:
        'Vor jedem Beginn (Projekt, Reise, Gespräch): 11x "Om Gam Ganapataye Namaha" sprechen. Visualisiere den Weg vor dir mit einem Stein darauf — Ganesha hebt den Stein weg.',
    element: 'Erde',
    planet: 'Merkur',
    day: 'Mittwoch (auch Dienstag)',
    offering: 'Modak-Süßigkeit · Banane · Kokosnuss · roter Stoff',
  ),
  'Brigid': _GodExtra(
    mythos:
        'Dreifache Göttin der Kelten — Schmiedin (Feuer + Eisen), Heilerin (Quellen + Kräuter), Dichterin (Wort + Inspiration). Bei der Christianisierung Irlands wurde sie zur Heiligen Brigid von Kildare — ihr ewiges Feuer brannte 1000 Jahre, bewacht von 19 Nonnen.',
    ritual:
        'Imbolc (1. Februar) oder jeden Sonntag: weiße Kerze + Tasse Tee aus heimischen Kräutern (Pfefferminze, Holunder, Lindenblüte). Sprich: "Brigid, entzünde in mir das Feuer der Wahrheit, das wärmt ohne zu verbrennen."',
    element: 'Feuer (Heil-Feuer)',
    planet: 'Sonne / Mars',
    day: 'Sonntag',
    offering: 'Weiße Kerze · Eisenkraut · Lammwolle · Quellwasser',
  ),
  'Quetzalcóatl': _GodExtra(
    mythos:
        'Gefiederte Schlange — Vereinigung von Erde (Schlange) und Himmel (Vogel). Brachte den Menschen den Mais, das Feuer, den Kalender, die Schrift. Verschwand in den Osten über das Meer mit dem Versprechen wiederzukehren — die Azteken hielten Cortés zunächst für ihn (verhängnisvoller Irrtum).',
    ritual:
        'Bei Sonnenaufgang nach Osten blicken — wo das Licht ankommt. Eine Feder in der Hand. Sprich: "Erde und Himmel in mir — ich bin nicht der eine, ich bin nicht der andere. Ich bin die Brücke."',
    element: 'Luft (Wind) / Feuer',
    planet: 'Venus (Morgenstern)',
    day: 'Mittwoch',
    offering: 'Quetzalfeder · Mais · Türkis · Kakao',
  ),
};

// dart2js-Bug-Workaround: Named Records kompilieren nicht zuverlaessig.
class _ChatMsg {
  final String role;
  final String content;

  /// Where a factual answer comes from, if the server named it.
  final String? quelleName;
  final String? quelleUrl;
  const _ChatMsg({
    required this.role,
    required this.content,
    this.quelleName,
    this.quelleUrl,
  });
}

// ═══════════════════════════════════════════════════════════
// Chat-View mit einem ausgewählten Gott
// ═══════════════════════════════════════════════════════════
class _GodChatView extends StatefulWidget {
  final _God god;
  final VoidCallback onBack;
  const _GodChatView({required this.god, required this.onBack});

  @override
  State<_GodChatView> createState() => _GodChatViewState();
}

class _GodChatViewState extends State<_GodChatView> {
  static const _bg = Color(0xFF070608);
  static const _surface = Color(0xFF1B171F);
  static const _accent = Color(0xFFA855F7);

  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final List<_ChatMsg> _messages = [];
  bool _loading = false;
  bool _typing = false;

  /// Spirit tools the deity offered after its last answer.
  List<String> _offers = const [];

  /// Reader allowed sending profile values; null if not asked yet.
  bool? _mitProfil;

  final SpiritSound _sound = SpiritSound();
  int _line = 0;

  /// What the deity is saying aloud right now.
  String? _said;

  late final _key = 'god_chat_${godAssetSlug(widget.god.name)}';

  Future<void> _speak() async {
    if (_said != null) {
      setState(() => _said = null);
      return _sound.stop();
    }
    final lines = deityLines[widget.god.name]!;
    final text = lines[_line++ % lines.length];
    setState(() => _said = text);
    void done() {
      if (mounted && _said == text) setState(() => _said = null);
    }

    if (await _sound.recorded(text, onDone: done) || !mounted) return;
    done();
    WBToast.info(context, 'Die Stimme ist gerade nicht erreichbar.');
  }

  @override
  void initState() {
    super.initState();
    _inputCtrl.addListener(_onTyping);
    _load();
    GoetterEinwilligung.laden().then((v) {
      if (mounted) setState(() => _mitProfil = v);
    });
  }

  /// Asks once whether profile values may go along. Null if dismissed.
  Future<bool?> _askConsent() async {
    final ja = await showDialog<bool>(
      context: context,
      builder: (d) => WBAlertDialog(
        backgroundColor: _surface,
        title: const Text(
            'Dein Profil für persönlichere Antworten mitschicken?',
            style: TextStyle(color: Colors.white)),
        content: const Text(
            'Dann gehen mit deiner Nachricht an die KI bei Cloudflare: dein '
            'Sternzeichen, deine Lebenszahl, deine letzten Ergebnisse aus den '
            'Spirit-Werkzeugen, dein persönlicher Tag und deine früheren '
            'Anliegen bei dieser Gottheit. Nicht gesendet werden dein Name, '
            'dein Geburtsort und dein volles Geburtsdatum. Gespeichert wird '
            'dort nichts. Du kannst das jederzeit oben über das Regler-Symbol '
            'abschalten.',
            style: TextStyle(color: Colors.white70, height: 1.45)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(d, false),
              child: const Text('Nicht mitschicken')),
          TextButton(
              onPressed: () => Navigator.pop(d, true),
              child: const Text('Mitschicken')),
        ],
      ),
    );
    if (ja == null) return null;
    await GoetterEinwilligung.setzen(ja);
    if (mounted) setState(() => _mitProfil = ja);
    return ja;
  }

  Future<void> _settings() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: _surface,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, setSheet) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Expanded(
                  child: Text('Profil mitschicken',
                      style: TextStyle(color: Colors.white, fontSize: 17)),
                ),
                Switch(
                  value: _mitProfil == true,
                  onChanged: (v) async {
                    await GoetterEinwilligung.setzen(v);
                    if (mounted) setState(() => _mitProfil = v);
                    setSheet(() {});
                  },
                ),
              ]),
              const SizedBox(height: 8),
              const Text(
                'An: Sternzeichen, Lebenszahl, letzte Ergebnisse, '
                'persönlicher Tag und frühere Anliegen gehen mit, damit die '
                'Antwort zu dir passt. Aus: Die Gottheit kennt nur deine '
                'Nachricht und den heutigen Mond. Name, Geburtsort und volles '
                'Geburtsdatum gehen nie mit.',
                style: TextStyle(color: Colors.white70, height: 1.45),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onTyping() {
    final typing = _inputCtrl.text.trim().isNotEmpty;
    if (typing != _typing && mounted) setState(() => _typing = typing);
  }

  GottZustand get _zustand {
    if (_said != null) return GottZustand.sprechen;
    if (_loading) return GottZustand.nachdenken;
    if (_typing) return GottZustand.zuhoeren;
    return GottZustand.ruhe;
  }

  Widget _livingGod(double size) => LebendigerGott(
        name: widget.god.name,
        gottId: gottId(widget.god.name),
        accent: godAccentColor(widget.god.name),
        fallbackEmoji: widget.god.emoji,
        zustand: _zustand,
        sprechText: _said,
        size: size,
      );

  Future<void> _load() async {
    final raw = (await SharedPreferences.getInstance()).getString(_key);
    if (raw == null) return;
    final saved = <_ChatMsg>[];
    try {
      for (final m in jsonDecode(raw) as List) {
        saved.add(_ChatMsg(
          role: '${m['role']}',
          content: '${m['content']}',
          quelleName: m['quelleName'] as String?,
          quelleUrl: m['quelleUrl'] as String?,
        ));
      }
    } catch (_) {
      return;
    }
    if (!mounted) return;
    setState(() => _messages.insertAll(0, saved));
    _scrollToBottom();
  }

  /// Keeps the last 100 messages.
  Future<void> _store() async {
    final from = _messages.length > 100 ? _messages.length - 100 : 0;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key,
        jsonEncode([
          for (final m in _messages.skip(from))
            {
              'role': m.role,
              'content': m.content,
              if (m.quelleName != null) 'quelleName': m.quelleName,
              if (m.quelleUrl != null) 'quelleUrl': m.quelleUrl,
            },
        ]));
  }

  Future<void> _clear() async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialog) => WBAlertDialog(
        backgroundColor: _surface,
        title: const Text('Gespräch vergessen?',
            style: TextStyle(color: Colors.white)),
        content: Text(
            'Dein Gespräch mit ${widget.god.name} und alles, was '
            '${widget.god.name} sich von dir gemerkt hat, wird auf diesem '
            'Handy gelöscht.',
            style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Abbrechen')),
          TextButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Vergessen',
                  style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
    if (sure != true) return;
    await (await SharedPreferences.getInstance()).remove(_key);
    await GoetterGedaechtnis.vergessen(widget.god.name);
    if (mounted) {
      setState(() {
        _messages.clear();
        _offers = const [];
      });
    }
  }

  /// Sends the typed text, or the last message again after a failure.
  Future<void> _send({bool again = false}) async {
    final text = again ? _messages.last.content : _inputCtrl.text.trim();
    if (text.isEmpty || _loading) return;
    setState(() {
      if (!again) {
        _messages.add(_ChatMsg(role: 'user', content: text));
        _inputCtrl.clear();
      }
      _loading = true;
    });
    _scrollToBottom();
    final before = _messages.sublist(
        _messages.length > 21 ? _messages.length - 21 : 0,
        _messages.length - 1);
    await _store();
    _offers = const [];

    if (!await _askGods(text, before)) await _askMentor(text, before);
    if (!mounted) return;
    setState(() => _loading = false);
    _scrollToBottom();
  }

  /// Character of the deity plus what its tradition links to it, so every
  /// answer comes from the same domain.
  String _persona() {
    final e = _godExtra[widget.god.name];
    final parts = [
      widget.god.systemPrompt,
      'Dein Bereich: ${widget.god.subtitle}.',
      if (e != null && e.element.isNotEmpty) 'Dein Element: ${e.element}.',
      if (e != null && e.planet.isNotEmpty) 'Dein Planet: ${e.planet}.',
      if (e != null && e.day.isNotEmpty) 'Dein Tag: ${e.day}.',
    ];
    final out = parts.join(' ');
    return out.length > 1200 ? out.substring(0, 1200) : out;
  }

  /// Asks the deity through /api/goetter/chat with the reader's context.
  /// False if that route is not reachable; the old way is tried then.
  Future<bool> _askGods(String text, List<_ChatMsg> before) async {
    final name = widget.god.name;
    final art = frageArt(text);
    var mitProfil = _mitProfil;
    if (mitProfil == null && (art == 'persoenlich' || art == 'uebung')) {
      mitProfil = await _askConsent();
    }
    final consent = mitProfil == true;
    try {
      List<MusterEintrag> muster = const [];
      List<String> anliegen = const [];
      try {
        muster = await SpiritMusterLog.laden();
        anliegen = await GoetterGedaechtnis.laden(name);
      } catch (_) {
        // Without memory the deity answers from the question alone.
      }
      final kontext = goetterKontext(
        art: art,
        mitProfil: consent,
        profil: StorageService().getEnergieProfile(),
        muster: muster,
        anliegen: anliegen,
        himmel: heuteHimmel(DateTime.now()),
      );
      final r = await WeltenWissenService().goetterChat({
        'gott': name,
        'nachricht': text,
        'persona': _persona(),
        'wikipedia': gottWikipedia[name] ?? name,
        'verlauf': [
          for (final m
              in before.skip(before.length > 12 ? before.length - 12 : 0))
            {'role': m.role, 'content': m.content},
        ],
        'kontext': kontext,
      });
      if (r.antwort.isEmpty) return false;
      if (consent && (art == 'persoenlich' || art == 'uebung')) {
        await GoetterGedaechtnis.merken(name, text);
      }
      _messages.add(_ChatMsg(
        role: 'assistant',
        content: r.antwort,
        quelleName: r.quelleName,
        quelleUrl: r.quelleUrl,
      ));
      _offers = r.vorschlaege;
      await _store();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// The former way through the mentor route, without personal context.
  Future<void> _askMentor(String text, List<_ChatMsg> before) async {
    try {
      final token =
          Supabase.instance.client.auth.currentSession?.accessToken ?? '';
      final userId = Supabase.instance.client.auth.currentUser?.id ?? '';
      final res = await http
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/mentor/chat'),
            headers: {
              'Content-Type': 'application/json',
              if (token.isNotEmpty) 'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'personality': 'heiler',
              'message': text,
              'conversationHistory': before
                  .map((m) => {'role': m.role, 'content': m.content})
                  .toList(),
              'world': 'energie',
              'userId': userId,
              'systemPrompt': widget.god.systemPrompt,
              'mentorDisplayName': widget.god.name,
              'mentorAvatarEmoji': widget.god.emoji,
            }),
          )
          .timeout(const Duration(seconds: 30));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final reply =
            '${data['response'] ?? data['message'] ?? data['reply'] ?? ''}'
                .trim();
        if (reply.isNotEmpty) {
          _messages.add(_ChatMsg(role: 'assistant', content: reply));
          await _store();
        }
      }
    } catch (_) {
      // The message stays unanswered; the list then offers to send it again.
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _bg,
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(world: WBWorld.energie),
        backgroundColor: _accent,
        leading: IconButton(
          tooltip: 'Zurück',
          icon: const Icon(Icons.arrow_back),
          onPressed: widget.onBack,
        ),
        title: Row(children: [
          GodAuraAvatar(
            name: widget.god.name,
            accent: godAccentColor(widget.god.name),
            fallbackEmoji: widget.god.emoji,
            size: 38,
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(widget.god.name,
                overflow: TextOverflow.ellipsis,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
          ),
        ]),
        actions: [
          IconButton(
            tooltip: 'Was mitgeschickt wird',
            icon: const Icon(Icons.tune),
            onPressed: _settings,
          ),
          IconButton(
            tooltip: _said == null ? '${widget.god.name} hören' : 'Stopp',
            icon: Icon(_said == null ? Icons.volume_up : Icons.stop),
            onPressed: _speak,
          ),
          if (_messages.isNotEmpty && !_loading)
            IconButton(
              tooltip: 'Gespräch vergessen',
              icon: const Icon(Icons.delete_outline),
              onPressed: _clear,
            ),
        ],
      ),
      body: Column(
        children: [
          if (_messages.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: _livingGod(96),
            ),
          if (_said != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: Text('„$_said“',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Color(0xFFF3ECE0), fontSize: 18, height: 1.4)),
            ),
          Expanded(
            child: _messages.isEmpty
                ? _buildEmpty()
                : ListView.builder(
                    controller: _scrollCtrl,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length + 1,
                    itemBuilder: (_, i) {
                      if (i == _messages.length) {
                        return _loading
                            ? _buildBubble(role: 'assistant', content: '…')
                            : _buildEnd();
                      }
                      final m = _messages[i];
                      return _buildBubble(role: m.role, content: m.content);
                    },
                  ),
          ),
          _buildInput(),
        ],
      ),
    );
  }

  /// Last item of the list: what to take along, or why there is no answer.
  Widget _buildEnd() {
    final name = widget.god.name;
    final open = _messages.last.role == 'user';
    final question = deityQuestions[name]!;
    final last = _messages.last;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(children: [
        if (!open && last.quelleName != null && last.quelleUrl != null)
          QuelleLink(last.quelleName!, last.quelleUrl!),
        if (!open && _offers.isNotEmpty) ...[
          const SizedBox(height: 6),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final t in _offers)
              ActionChip(
                avatar: const Icon(Icons.calculate_outlined, size: 18),
                label: Text('$t öffnen'),
                onPressed: () => openSpiritTool?.call(context, t),
              ),
          ]),
          const SizedBox(height: 10),
        ],
        SpiritForYou(
          meaning: open
              ? '$name ist gerade nicht erreichbar. Deine Nachricht ist '
                  'gespeichert. Bis dahin hat $name eine Frage an dich.'
              : 'Nimm aus dem Gespräch mit $name den einen Satz mit, der dich '
                  'am meisten berührt hat.',
          today: question[1],
          question: question[0],
          source: 'Götter-Dialog',
        ),
        if (open)
          TextButton.icon(
            style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFC79AFF),
                minimumSize: const Size(0, 48)),
            onPressed: () => _send(again: true),
            icon: const Icon(Icons.refresh),
            label: const Text('Noch einmal senden'),
          ),
      ]),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _livingGod(150),
            const SizedBox(height: 16),
            Text(widget.god.subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: const Color(0xFFB288CA),
                    fontSize: 14,
                    fontStyle: FontStyle.italic)),
            const SizedBox(height: 20),
            Text(deityQuestions[widget.god.name]![0],
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Color(0xFFF3ECE0), fontSize: 18, height: 1.4)),
            const SizedBox(height: 8),
            const Text('Antworte darauf oder stell deine eigene Frage.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white54, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  static const _bubbleText =
      TextStyle(color: Colors.white, fontSize: 15, height: 1.5);

  Widget _buildBubble({required String role, required String content}) {
    final isUser = role == 'user';
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints:
            BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: isUser ? _accent.withValues(alpha: 0.7) : _surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: isUser ? _accent : _accent.withValues(alpha: 0.2)),
        ),
        child: isUser
            ? PlainText(content, style: _bubbleText)
            : Text(content, style: _bubbleText),
      ),
    );
  }

  Widget _buildInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 12),
      decoration: BoxDecoration(
        color: _surface,
        border: Border(top: BorderSide(color: _accent.withValues(alpha: 0.2))),
      ),
      child: Row(children: [
        Expanded(
          child: TextField(
            controller: _inputCtrl,
            style: const TextStyle(color: Colors.white),
            minLines: 1,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Schreib etwas',
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
              filled: true,
              fillColor: Colors.black.withValues(alpha: 0.4),
              border: WBInsetBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
            onSubmitted: (_) => _send(),
          ),
        ),
        const SizedBox(width: 6),
        IconButton(
          tooltip: 'Senden',
          icon: _loading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child:
                      CircularProgressIndicator(strokeWidth: 2, color: _accent))
              : Icon(Icons.send, color: const Color(0xFFB288CA)),
          onPressed: _loading ? null : _send,
        ),
      ]),
    );
  }

  @override
  void dispose() {
    _sound.dispose();
    _inputCtrl.removeListener(_onTyping);
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }
}
