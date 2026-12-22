part of '../new_spirit_tool_screens.dart';

class GoddessOracleScreen extends StatefulWidget {
  const GoddessOracleScreen({super.key});
  @override
  State<GoddessOracleScreen> createState() => _GoddessOracleScreenState();
}

class _GoddessOracleScreenState extends State<GoddessOracleScreen> {
  Map<String, dynamic>? _selectedDeity;

  final List<Map<String, dynamic>> _deities = [
    {
      'name': 'Aphrodite',
      'culture': 'Griechisch',
      'domain': 'Liebe & Schönheit',
      'message':
          'Öffne dein Herz für die Liebe. Selbstliebe ist der Schlüssel.',
      'color': Color(0xFFE91E63),
    },
    {
      'name': 'Athene',
      'culture': 'Griechisch',
      'domain': 'Weisheit & Strategie',
      'message':
          'Vertraue deiner inneren Weisheit. Du kennst die Antwort bereits.',
      'color': Color(0xFF2196F3),
    },
    {
      'name': 'Isis',
      'culture': 'Ägyptisch',
      'domain': 'Magie & Heilung',
      'message': 'Deine Heilkraft ist erwacht. Nutze sie zum Wohle aller.',
      'color': Color(0xFFAD22C5),
    },
    {
      'name': 'Kali',
      'culture': 'Hinduistisch',
      'domain': 'Transformation & Macht',
      'message':
          'Lass los, was nicht mehr dient. Transformation ist Befreiung.',
      'color': Color(0xFF000000),
    },
    {
      'name': 'Quan Yin',
      'culture': 'Chinesisch',
      'domain': 'Mitgefühl & Barmherzigkeit',
      'message':
          'Sei sanft mit dir selbst. Mitgefühl beginnt im eigenen Herzen.',
      'color': Color(0xFF00D3ED),
    },
    {
      'name': 'Freya',
      'culture': 'Nordisch',
      'domain': 'Liebe & Krieg',
      'message':
          'Kämpfe für das, was du liebst. Wahre Stärke kommt aus dem Herzen.',
      'color': Color(0xFFFF9800),
    },
    {
      'name': 'Zeus',
      'culture': 'Griechisch',
      'domain': 'Himmel & Ordnung',
      'message': 'Übernimm Verantwortung für das, was dir anvertraut ist.',
      'color': Color(0xFFFFC107),
    },
    {
      'name': 'Hera',
      'culture': 'Griechisch',
      'domain': 'Ehe & Würde',
      'message': 'Achte deinen eigenen Wert, auch in Beziehungen.',
      'color': Color(0xFF9D1FBE),
    },
    {
      'name': 'Poseidon',
      'culture': 'Griechisch',
      'domain': 'Meer & Tiefe',
      'message': 'Lass Gefühle kommen und gehen wie Wellen.',
      'color': Color(0xFF0277BD),
    },
    {
      'name': 'Demeter',
      'culture': 'Griechisch',
      'domain': 'Ernte & Mutterliebe',
      'message': 'Was du geduldig nährst, wird wachsen.',
      'color': Color(0xFF7CB342),
    },
    {
      'name': 'Apollon',
      'culture': 'Griechisch',
      'domain': 'Licht, Musik & Heilung',
      'message': 'Bring Klarheit und Maß in deinen Tag.',
      'color': Color(0xFFFFB300),
    },
    {
      'name': 'Artemis',
      'culture': 'Griechisch',
      'domain': 'Wildnis & Unabhängigkeit',
      'message': 'Geh deinen eigenen Weg und schütze deine Freiräume.',
      'color': Color(0xFF22BAAC),
    },
    {
      'name': 'Ares',
      'culture': 'Griechisch',
      'domain': 'Kampf & Mut',
      'message': 'Richte deine Kraft auf ein klares Ziel statt gegen andere.',
      'color': Color(0xFFC62828),
    },
    {
      'name': 'Hephaistos',
      'culture': 'Griechisch',
      'domain': 'Feuer & Handwerk',
      'message': 'Arbeite mit dem, was da ist. Es muss nicht perfekt sein.',
      'color': Color(0xFFD84315),
    },
    {
      'name': 'Hermes',
      'culture': 'Griechisch',
      'domain': 'Wege & Botschaften',
      'message':
          'Sprich aus, was gesagt werden will. Ein Gespräch öffnet den Weg.',
      'color': Color(0xFF29B6F6),
    },
    {
      'name': 'Dionysos',
      'culture': 'Griechisch',
      'domain': 'Wein & Ekstase',
      'message': 'Gönne dir Freude und lass die Kontrolle einmal los.',
      'color': Color(0xFF7316AC),
    },
    {
      'name': 'Hekate',
      'culture': 'Griechisch',
      'domain': 'Wegkreuzungen & Magie',
      'message': 'Du stehst an einer Kreuzung. Nimm dir Zeit, bevor du wählst.',
      'color': Color(0xFF6433C6),
    },
    {
      'name': 'Persephone',
      'culture': 'Griechisch',
      'domain': 'Unterwelt & Frühling',
      'message': 'Nach jeder dunklen Zeit kehrt das Leben zurück.',
      'color': Color(0xFFEC407A),
    },
    {
      'name': 'Osiris',
      'culture': 'Ägyptisch',
      'domain': 'Tod & Wiederkehr',
      'message': 'Etwas endet, damit Neues Wurzeln schlagen kann.',
      'color': Color(0xFF388E3C),
    },
    {
      'name': 'Bastet',
      'culture': 'Ägyptisch',
      'domain': 'Schutz & Lebensfreude',
      'message': 'Schütze dein Zuhause und vergiss das Spielen nicht.',
      'color': Color(0xFFFFA000),
    },
    {
      'name': 'Thoth',
      'culture': 'Ägyptisch',
      'domain': 'Schrift & Weisheit',
      'message': 'Schreib auf, was dich bewegt. Im Schreiben ordnet es sich.',
      'color': Color(0xFF3949AB),
    },
    {
      'name': 'Maat',
      'culture': 'Ägyptisch',
      'domain': 'Wahrheit & Gleichgewicht',
      'message': 'Handle so, dass dein Herz leicht bleibt.',
      'color': Color(0xFF00ACC1),
    },
    {
      'name': 'Odin',
      'culture': 'Nordisch',
      'domain': 'Weisheit & Dichtkunst',
      'message':
          'Erkenntnis hat ihren Preis. Frage dich, was sie dir wert ist.',
      'color': Color(0xFF546E7A),
    },
    {
      'name': 'Thor',
      'culture': 'Nordisch',
      'domain': 'Donner & Schutz',
      'message': 'Stell dich schützend vor das, was dir wichtig ist.',
      'color': Color(0xFFEF5350),
    },
    {
      'name': 'Frigg',
      'culture': 'Nordisch',
      'domain': 'Familie & Voraussicht',
      'message': 'Du ahnst mehr, als du sagst. Vertraue deiner Umsicht.',
      'color': Color(0xFF90CAF9),
    },
    {
      'name': 'Lakshmi',
      'culture': 'Hinduistisch',
      'domain': 'Fülle & Glück',
      'message': 'Sieh, was schon da ist. Dankbarkeit macht reich.',
      'color': Color(0xFFF06292),
    },
    {
      'name': 'Sarasvati',
      'culture': 'Hinduistisch',
      'domain': 'Wissen & Musik',
      'message': 'Lerne etwas Neues und gib deiner Stimme Raum.',
      'color': Color(0xFF81D4FA),
    },
    {
      'name': 'Ganesha',
      'culture': 'Hinduistisch',
      'domain': 'Anfang & Hindernisse',
      'message': 'Ein Hindernis zeigt dir oft den besseren Weg.',
      'color': Color(0xFFFF7043),
    },
    {
      'name': 'Shiva',
      'culture': 'Hinduistisch',
      'domain': 'Wandel & Stille',
      'message': 'Werde still. Aus der Stille kommt die Veränderung.',
      'color': Color(0xFF7986CB),
    },
    {
      'name': 'Brigid',
      'culture': 'Keltisch',
      'domain': 'Heilung, Dichtung & Schmiedekunst',
      'message': 'Hüte dein inneres Feuer, mit kleinen Schritten jeden Tag.',
      'color': Color(0xFFFF8A65),
    },
    {
      'name': 'Inanna',
      'culture': 'Mesopotamisch',
      'domain': 'Liebe & Mut',
      'message': 'Geh durch das Tor, auch wenn du etwas zurücklassen musst.',
      'color': Color(0xFF1565C0),
    },
    {
      'name': 'Schamasch',
      'culture': 'Mesopotamisch',
      'domain': 'Sonne & Recht',
      'message': 'Sprich die Wahrheit, dann wird der Weg hell.',
      'color': Color(0xFFFFB300),
    },
    {
      'name': 'Marduk',
      'culture': 'Mesopotamisch',
      'domain': 'Ordnung & Tatkraft',
      'message': 'Nimm das große Durcheinander und fang mit einem Stück an.',
      'color': Color(0xFF8D6E63),
    },
    {
      'name': 'Tiamat',
      'culture': 'Mesopotamisch',
      'domain': 'Urmeer & Gefühl',
      'message': 'Auch der Sturm in dir gehört zu dir. Gib ihm Raum.',
      'color': Color(0xFF00838F),
    },
    {
      'name': 'Anubis',
      'culture': 'Ägyptisch',
      'domain': 'Übergang & Schutz',
      'message': 'Hab keine Angst vor dem Übergang. Du gehst ihn nicht allein.',
      'color': Color(0xFF37474F),
    },
    {
      'name': 'Horus',
      'culture': 'Ägyptisch',
      'domain': 'Weitblick & Heilung',
      'message': 'Schau von weiter oben. Dann siehst du den Weg.',
      'color': Color(0xFFFBC02D),
    },
    {
      'name': 'Loki',
      'culture': 'Nordisch',
      'domain': 'Witz & Wandel',
      'message': 'Lach über dich selbst, dann löst sich der Knoten.',
      'color': Color(0xFFEF6C00),
    },
    {
      'name': 'Vishnu',
      'culture': 'Hinduistisch',
      'domain': 'Schutz & Gleichgewicht',
      'message': 'Bewahre, was dir wichtig ist, und bleib dabei beweglich.',
      'color': Color(0xFF1976D2),
    },
    {
      'name': 'Krishna',
      'culture': 'Hinduistisch',
      'domain': 'Freude & Hingabe',
      'message': 'Tu deine Sache mit Freude und lass das Ergebnis los.',
      'color': Color(0xFF3949AB),
    },
    {
      'name': 'Mithras',
      'culture': 'Römisch',
      'domain': 'Treue & Freundschaft',
      'message': 'Halte dein Wort. Darauf kann man bauen.',
      'color': Color(0xFFB71C1C),
    },
    {
      'name': 'Quetzalcóatl',
      'culture': 'Aztekisch',
      'domain': 'Wind & Wissen',
      'message': 'Teile, was du weißt. So wird es mehr.',
      'color': Color(0xFF00897B),
    },
    {
      'name': 'Tezcatlipoca',
      'culture': 'Aztekisch',
      'domain': 'Spiegel & Wahrheit',
      'message': 'Schau in den Spiegel und bleib freundlich dabei.',
      'color': Color(0xFF455A64),
    },
  ];

  static const _prefsKey = 'goddess_oracle_day';

  static String get _today {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  @override
  void initState() {
    super.initState();
    _loadToday();
  }

  @override
  void dispose() {
    GodOracleChatScreen.openWith = null;
    super.dispose();
  }

  /// Shows the card if one was already drawn today.
  Future<bool> _loadToday() async {
    final saved =
        (await SharedPreferences.getInstance()).getStringList(_prefsKey);
    if (saved == null || saved.length != 2 || saved[0] != _today) return false;
    for (final d in _deities) {
      if (d['name'] == deityName(saved[1])) {
        _show(d);
        return true;
      }
    }
    return false;
  }

  /// Counts up when the day is kept, so the history loads again.
  int _kept = 0;

  void _show(Map<String, dynamic> deity) {
    if (!mounted) return;
    GodOracleChatScreen.openWith = deityName(deity['name'] as String);
    setState(() => _selectedDeity = deity);
    unawaited(_keep(deity['name'] as String));
  }

  /// One rule for all cards of the day: the day goes into the history with
  /// question and note.
  Future<void> _keep(String name) async {
    try {
      await Tageskarte.ziehe(TageskartenArt.goetter, karte: name);
    } catch (_) {
      // The deity of the day is kept under _prefsKey anyway.
    }
    if (mounted) setState(() => _kept++);
  }

  Future<void> _drawCard() async {
    if (await _loadToday()) return;
    final deity = _deities[math.Random().nextInt(_deities.length)];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_prefsKey, [_today, deity['name'] as String]);
    _show(deity);
  }

  Widget _forYou(Map<String, dynamic> deity) {
    final name = deityName(deity['name'] as String);
    final question = deityQuestions[name]!;
    return SpiritForYou(
      meaning: '${deity['name']} steht für ${deity['domain']}. Dieses Thema '
          'darf heute Platz in deinem Tag haben.',
      today: question[1],
      question: question[0],
      source: 'Götter-Orakel',
      tool: 'Götter-Dialog',
      toolLabel:
          goddesses.contains(name) ? 'Mit ihr schreiben' : 'Mit ihm schreiben',
    );
  }

  /// The portrait from the chat, or [fallback] where there is none yet.
  Widget _photo(Map<String, dynamic> deity, Widget fallback,
          {double size = 40}) =>
      GodPicture(
        deityName(deity['name'] as String),
        size: size,
        fallback: fallback,
      );

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: Color(0xFF0A0A0A),
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: 'Götter-Orakel',
      ),
      body: Container(
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            colors: [Color(0xFFE91E63), Color(0xFF000000)],
          ),
        ),
        child: ListView(
          padding: EdgeInsets.all(20),
          children: [
            // Info Card
            Container(
              padding: EdgeInsets.all(20),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Icon(Icons.auto_awesome, size: 48, color: Colors.white),
                  SizedBox(height: 12),
                  Text(
                    'Orakel der Gottheiten',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Jeden Tag eine Göttin oder ein Gott mit einer Botschaft für dich.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            SizedBox(height: 24),

            // Draw Button
            if (_selectedDeity == null)
              Center(
                child: ElevatedButton(
                  onPressed: _drawCard,
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Color(0xFFE91E63),
                    padding: EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                    shape: WBSlabShape(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    'Karte ziehen',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ),

            // Selected Deity Card
            if (_selectedDeity != null) ...[
              Container(
                padding: EdgeInsets.all(24),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  gradient: LinearGradient(
                    colors: [
                      _selectedDeity!['color'].withValues(alpha: 0.3),
                      _selectedDeity!['color'].withValues(alpha: 0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _selectedDeity!['color'].withValues(alpha: 0.5),
                    width: 2,
                  ),
                ),
                child: Column(
                  children: [
                    ClipOval(
                      child: _photo(
                        _selectedDeity!,
                        const SizedBox.shrink(),
                        size: 112,
                      ),
                    ),
                    Text(
                      _selectedDeity!['name'],
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '${_selectedDeity!['culture']} • ${_selectedDeity!['domain']}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                    SizedBox(height: 20),
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: WBBoxDecoration(
                        world: WBWorld.energie,
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _selectedDeity!['message'],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          height: 1.5,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16),
              _forYou(_selectedDeity!),
              SizedBox(height: 16),
              GottWissenKarte(_selectedDeity!['name'] as String),
              SizedBox(height: 12),
              Text(
                'Das ist deine Karte für heute. Morgen wartet eine neue.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
            SizedBox(height: 16),
            TageskartenVerlauf(art: TageskartenArt.goetter, neu: _kept),

            SizedBox(height: 24),

            // Available Deities
            Text(
              'Alle Göttinnen und Götter',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                        builder: (_) => const GoetterStammbaumScreen())),
                child: const Text('Stammbaum ansehen'),
              ),
            ),
            SizedBox(height: 8),

            ..._deities.map((deity) => GestureDetector(
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => GottSeite(deity['name'] as String))),
                child: Container(
                  margin: EdgeInsets.only(bottom: 8),
                  padding: EdgeInsets.all(12),
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: deity['color'].withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: deity['color'].withValues(alpha: 0.3),
                          shape: BoxShape.circle,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: _photo(
                          deity,
                          const Icon(Icons.auto_awesome,
                              color: Colors.white, size: 20),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              deity['name'],
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              '${deity['culture']} • ${deity['domain']}',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white60,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: Colors.white54),
                    ],
                  ),
                ))),
          ],
        ),
      ),
    );
  }
}
