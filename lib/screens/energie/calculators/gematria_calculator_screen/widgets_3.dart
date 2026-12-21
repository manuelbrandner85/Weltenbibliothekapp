// setState is called from an extension of the same State class.
// ignore_for_file: invalid_use_of_protected_member
part of '../gematria_calculator_screen.dart';

extension _Widgets3 on _GematriaCalculatorScreenState {
  Widget _buildVibeChip(String label, int value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: const Color(0xFF0D0D0D).withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 14,
            ),
          ),
          Text(
            '$value',
            style: const TextStyle(
              color: Color(0xFF9E38FF),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveCalculationToHistory(String name, int value) async {
    try {
      final calculation = {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'timestamp': DateTime.now().toIso8601String(),
        'name': name,
        'hebrew': GematriaEngine.calculateHebrewGematria(name),
        'latin': GematriaEngine.calculateLatinGematria(name),
        'english': GematriaEngine.calculateEnglishGematria(name),
        'pythagorean': GematriaEngine.calculatePythagorean(name),
      };

      final box = await StorageService().getBox('gematria_calculations');
      await box.put(calculation['id'], calculation);

      // Reload stats and history
      _loadCommunityData();
      _loadCalculationHistory();
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ Could not save calculation: $e');
    }
  }

  Future<void> _deleteCalculation(String id) async {
    try {
      final box = await StorageService().getBox('gematria_calculations');
      final weg = box.get(id);
      await box.delete(id);
      await _loadCalculationHistory();

      if (mounted) {
        zeigeRueckgaengig(ScaffoldMessenger.of(context), 'Berechnung gelöscht.',
            () async {
          await box.put(id, weg);
          if (mounted) await _loadCalculationHistory();
        });
      }
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Error deleting calculation: $e');
    }
  }

  NamePair? _compareNames() {
    final name1 = _name1Controller.text.trim();
    final name2 = _name2Controller.text.trim();

    if (name1.isEmpty || name2.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bitte beide Namen eingeben')),
      );
      return null;
    }

    final pair = NamePair(name1, name2);
    if (!pair.valid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('Bitte schreib beide Namen mit lateinischen Buchstaben.'),
        ),
      );
      return null;
    }
    setState(() => _pair = pair);
    return pair;
  }

  void _calculateCompatibility() {
    final pair = _compareNames();
    if (pair == null) return;
    _saveCompatibility(
        _name1Controller.text.trim(), _name2Controller.text.trim(), pair);
  }

  Future<void> _saveCompatibility(
      String name1, String name2, NamePair pair) async {
    try {
      final box = await StorageService().getBox('compatibility_analyses');
      final analysis = {
        'name1': name1,
        'name2': name2,
        'details': {'name1Value': pair.valueA, 'name2Value': pair.valueB},
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };

      await box.put(analysis['timestamp'], analysis);
      await _loadCompatibilityHistory();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Vergleich gespeichert'),
            backgroundColor: meldungErfolg,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Error saving compatibility: $e');
    }
  }

  Future<void> _shareMyGematria() async {
    if (_profile == null) return;

    final title =
        _person == null ? 'Meine Gematria' : 'Gematria, ${_person!.fullName}';
    final text = '$title: Namenswert $_latinFullName (lateinisch), '
        '$_hebrewFullName (hebräische Umschrift), Seelenzahl $_soulNumber.';
    try {
      await Share.share(text, subject: title);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(wbErrorText(e))),
      );
    }
  }

  Widget _shareForYou() {
    final most = _globalStats['mostPopularNumber'] ?? 0;
    final number = _digit(most > 0 ? most : _destinyNumber);
    final text = most > 0
        ? 'In deinen Tagebuch-Einträgen kommt die $number am häufigsten vor'
        : 'Deine Grundzahl ist die $number';
    return _forYou(
      number,
      meaning: '$text. Sie steht für ${numberMeaning(number).theme}. '
          '${numberMeaning(number).sentence}',
      today: 'Lies diesen Satz einem Menschen vor, der dich gut kennt, '
          'und frag ihn, ob er stimmt.',
      question: 'Was sehen andere in dir, das du selbst übersiehst?',
    );
  }

  Widget _buildCommunityTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Teilen', 'Zeig anderen deine Zahlen'),
          const SizedBox(height: 12),

          Text(
            'Deine Werte auf einen Blick. Teilen kannst du sie über die Apps auf deinem Gerät.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 14,
              height: 1.6,
            ),
          ),

          const SizedBox(height: 24),

          // Global Stats
          Container(
            padding: const EdgeInsets.all(20),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              gradient: const LinearGradient(
                colors: [Color(0xFF9E38FF), Color(0xFF1E1E1E)],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF9E38FF)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.trending_up, color: Color(0xFFBB85FF), size: 24),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Statistik auf diesem Gerät',
                        style: TextStyle(
                          color: Color(0xFFBB85FF),
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        '👤',
                        '${_globalStats['totalUsers'] ?? 0}',
                        'Profile',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        '🔢',
                        '${_globalStats['totalCalculations'] ?? 0}',
                        'Berechnungen',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        '⭐',
                        (_globalStats['mostPopularNumber'] ?? 0) == 0
                            ? '–'
                            : '${_globalStats['mostPopularNumber']}',
                        'Häufigste Zahl',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        '💫',
                        (_globalStats['averageVibration'] ?? 0) == 0
                            ? '–'
                            : '${_globalStats['averageVibration']}',
                        'Durchschnitt',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          _shareForYou(),

          const SizedBox(height: 24),

          // Share Button
          if (_profile != null)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _shareMyGematria,
                icon: const Icon(Icons.share, size: 18),
                label: Text(_person == null
                    ? 'Meine Zahlen teilen'
                    : 'Diese Zahlen teilen'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9E38FF),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: WBSlabShape(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

          const SizedBox(height: 24),

          // Recent Shares
          const Text(
            'Neueste Beiträge',
            style: TextStyle(
              color: Color(0xFFBB85FF),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          if (_recentShares.isEmpty)
            const WBEmptyText(
              'Noch keine geteilten Beiträge.',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),

          ...(_recentShares.map((share) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: const Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: const Color(0xFF9E38FF).withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                            child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF9E38FF),
                                    Color(0xFF9E38FF)
                                  ],
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${share['user']} '[0],
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                                child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                PlainText(
                                  share['user'],
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  share['timestamp'],
                                  style: const TextStyle(
                                    color: Colors.white54,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            )),
                          ],
                        )),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: WBBoxDecoration(
                            world: WBWorld.energie,
                            color:
                                const Color(0xFF9E38FF).withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${share['nameValue']}',
                            style: const TextStyle(
                              color: Color(0xFF9E38FF),
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: WBBoxDecoration(
                            world: WBWorld.energie,
                            color:
                                const Color(0xFF9E38FF).withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Seele: ${share['soulNumber']}',
                            style: const TextStyle(
                              color: Color(0xFFBB85FF),
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    PlainText(
                      share['insight'],
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ))),

          const SizedBox(height: 24),

          // Export Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF9E38FF).withValues(alpha: 0.2),
                  const Color(0xFF1E1E1E)
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: const Color(0xFF9E38FF).withValues(alpha: 0.5)),
            ),
            child: Column(
              children: [
                const Icon(Icons.file_download,
                    size: 40, color: Color(0xFF9E38FF)),
                const SizedBox(height: 12),
                const Text(
                  'Als Bild speichern',
                  style: TextStyle(
                    color: Color(0xFFBB85FF),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Eine Karte mit deinen Zahlen, zum Verschicken oder Aufheben.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _exportGematriaCard,
                  icon: const Icon(Icons.image, size: 16),
                  label: const Text('Bild erstellen'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF9E38FF),
                    side: const BorderSide(color: Color(0xFF9E38FF)),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    shape: WBSlabShape(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: const Color(0xFF0D0D0D).withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          WBEmojiIcon(icon, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _exportGematriaCard() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final png = await _renderGematriaPng();
      if (kIsWeb) {
        // Web: nur Hinweis, share_plus + path_provider sind dort eingeschraenkt
        messenger.showSnackBar(const SnackBar(
          content: Text(
              'Das Bild kannst du nur in der App auf dem Handy erstellen.'),
        ));
        return;
      }
      final dir = await getTemporaryDirectory();
      final fileName = 'gematria_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = await File('${dir.path}/$fileName').writeAsBytes(png);
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'image/png')],
        text:
            'Meine Gematria-Werte (Hebräisch $_hebrewFullName / Latein $_latinFullName) -- Weltenbibliothek',
      );
    } catch (e) {
      if (kDebugMode) debugPrint('Gematria-Export-Fehler: $e');
      messenger.showSnackBar(SnackBar(
        content: Text(
            'Das Bild konnte nicht erstellt werden. Bitte versuch es noch einmal.'),
      ));
    }
  }

  Future<Uint8List> _renderGematriaPng() async {
    const double w = 1080;
    const double h = 1350;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, w, h));

    final bgPaint = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, 0),
        const Offset(w, h),
        [const Color(0xFF19151C), const Color(0xFF000000)],
      );
    canvas.drawRect(const Rect.fromLTWH(0, 0, w, h), bgPaint);

    _drawText(canvas, 'WELTENBIBLIOTHEK', w / 2, 80,
        color: const Color(0xFFBB85FF), size: 28, bold: true);
    _drawText(canvas, 'GEMATRIA-KARTE', w / 2, 130,
        color: Colors.white, size: 44, bold: true);

    final fullName =
        '${_profile?.firstName ?? ''} ${_profile?.lastName ?? ''}'.trim();
    if (fullName.isNotEmpty) {
      _drawText(canvas, fullName, w / 2, 220,
          color: const Color(0xFF9E38FF), size: 36, bold: true);
    }

    // Hauptzahlen
    _drawBigNumber(canvas, 'HEBRÄISCH', _hebrewFullName.toString(), w / 2 - 260,
        360, const Color(0xFFBB85FF));
    _drawBigNumber(canvas, 'LATEIN', _latinFullName.toString(), w / 2 + 260,
        360, const Color(0xFF9E38FF));

    _drawBigNumber(canvas, 'SEELE', _soulNumber.toString(), w / 2 - 260, 680,
        const Color(0xFF9E38FF));
    _drawBigNumber(canvas, 'SCHICKSAL', _destinyNumber.toString(), w / 2 + 260,
        680, const Color(0xFF2196F3));

    _drawBigNumber(canvas, 'LEBENSWEG', _lifePathNumber.toString(), w / 2 - 260,
        1000, const Color(0xFF00D3ED));
    _drawBigNumber(canvas, 'AUSDRUCK', _expressionNumber.toString(),
        w / 2 + 260, 1000, const Color(0xFF4CAF50));

    _drawText(canvas, 'Aus der App Weltenbibliothek', w / 2, h - 60,
        color: Colors.white54, size: 22);

    final picture = recorder.endRecording();
    final image = await picture.toImage(w.toInt(), h.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  void _drawText(Canvas c, String text, double cx, double cy,
      {required Color color, required double size, bool bold = false}) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          letterSpacing: bold ? 1.5 : 0,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout();
    tp.paint(c, Offset(cx - tp.width / 2, cy - tp.height / 2));
  }

  void _drawBigNumber(
      Canvas c, String label, String value, double cx, double cy, Color color) {
    final boxPaint = Paint()..color = color.withValues(alpha: 0.18);
    final rect =
        Rect.fromCenter(center: Offset(cx, cy), width: 380, height: 240);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(24));
    c.drawRRect(rrect, boxPaint);
    final border = Paint()
      ..color = color.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    c.drawRRect(rrect, border);
    _drawText(c, label, cx, cy - 70,
        color: Colors.white70, size: 22, bold: true);
    _drawText(c, value, cx, cy + 20, color: color, size: 86, bold: true);
  }
}
