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
              fontSize: 10,
            ),
          ),
          Text(
            '$value',
            style: const TextStyle(
              color: Color(0xFFE91E63),
              fontSize: 10,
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
      await box.delete(id);
      await _loadCalculationHistory();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🗑️ Berechnung gelöscht'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Error deleting calculation: $e');
    }
  }

  void _calculateCompatibility() {
    final name1 = _name1Controller.text.trim();
    final name2 = _name2Controller.text.trim();

    if (name1.isEmpty || name2.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ Bitte beide Namen eingeben')),
      );
      return;
    }

    // 🔥 ECHTE KOMPATIBILITÄTS-FORMEL
    final value1 = GematriaEngine.calculateHebrewGematria(name1);
    final value2 = GematriaEngine.calculateHebrewGematria(name2);
    final soul1 = GematriaEngine.calculateReducedGematria(name1);
    final soul2 = GematriaEngine.calculateReducedGematria(name2);

    // Real compatibility calculation
    final valueDiff = (value1 - value2).abs();
    final baseScore = 100 - (valueDiff % 100);
    final resonance = (soul1 + soul2) % 10;

    // Letter frequency harmony
    final freq1 = GematriaEngine.calculateLetterFrequency(name1);
    final freq2 = GematriaEngine.calculateLetterFrequency(name2);
    final commonLetters =
        freq1.keys.toSet().intersection(freq2.keys.toSet()).length;
    final harmonyBonus = (commonLetters * 5).clamp(0, 20);

    final finalScore = ((baseScore + harmonyBonus) / 1.2).round().clamp(0, 100);

    setState(() {
      _compatibilityScore = finalScore;
      _compatibilityDetails = {
        'name1Value': value1,
        'name2Value': value2,
        'soul1': soul1,
        'soul2': soul2,
        'resonance': resonance,
        'commonLetters': commonLetters,
        'valueDiff': valueDiff,
        'baseScore': baseScore,
        'harmonyBonus': harmonyBonus,
      };
    });

    _saveCompatibility(name1, name2, finalScore);
  }

  Future<void> _saveCompatibility(String name1, String name2, int score) async {
    try {
      final box = await StorageService().getBox('compatibility_analyses');
      final analysis = {
        'name1': name1,
        'name2': name2,
        'score': score,
        'details': _compatibilityDetails,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      };

      await box.put(analysis['timestamp'], analysis);
      await _loadCompatibilityHistory();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Kompatibilitäts-Analyse gespeichert!'),
            backgroundColor: Color(0xFF4CAF50),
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

    final text = 'Meine Gematria: Namenswert $_latinFullName (lateinisch), '
        '$_hebrewFullName (hebräische Umschrift), Seelenzahl $_soulNumber.';
    try {
      await Share.share(text, subject: 'Meine Gematria');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(wbErrorText(e))),
      );
    }
  }

  Widget _buildCommunityTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('👥 COMMUNITY', 'Teile deine Gematria-Insights'),
          const SizedBox(height: 12),

          Text(
            'Deine Werte auf einen Blick. Teilen kannst du sie über die Apps auf deinem Gerät.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 13,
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
                colors: [Color(0xFFE91E63), Color(0xFF1E1E1E)],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE91E63)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.trending_up, color: Color(0xFFFFD700), size: 24),
                    SizedBox(width: 12),
                    Text(
                      'STATISTIK AUF DIESEM GERÄT',
                      style: TextStyle(
                        color: Color(0xFFFFD700),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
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
                        'Ø Schwingung',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Share Button
          if (_profile != null)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _shareMyGematria,
                icon: const Icon(Icons.share, size: 18),
                label: const Text('MEIN GEMATRIA TEILEN'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9C27B0),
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
            '💬 NEUESTE BEITRÄGE',
            style: TextStyle(
              color: Color(0xFFFFD700),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          if (_recentShares.isEmpty)
            const WBEmptyText(
              'Noch keine geteilten Beiträge.',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),

          ...(_recentShares.map((share) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: const Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: const Color(0xFFE91E63).withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF673AB7),
                                    Color(0xFFE91E63)
                                  ],
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${share['user']} '[0],
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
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
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: WBBoxDecoration(
                            world: WBWorld.energie,
                            color:
                                const Color(0xFFE91E63).withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${share['nameValue']}',
                            style: const TextStyle(
                              color: Color(0xFFE91E63),
                              fontSize: 12,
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
                                const Color(0xFF673AB7).withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Seele: ${share['soulNumber']}',
                            style: const TextStyle(
                              color: Color(0xFFFFD700),
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      share['insight'],
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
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
                  const Color(0xFF9C27B0).withValues(alpha: 0.2),
                  const Color(0xFF1E1E1E)
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: const Color(0xFF9C27B0).withValues(alpha: 0.5)),
            ),
            child: Column(
              children: [
                const Icon(Icons.file_download,
                    size: 40, color: Color(0xFF9C27B0)),
                const SizedBox(height: 12),
                const Text(
                  'GEMATRIA-KARTE EXPORTIEREN',
                  style: TextStyle(
                    color: Color(0xFFFFD700),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Erstelle eine schöne Bild-Karte mit deinen Gematria-Werten zum Teilen auf Social Media!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _exportGematriaCard,
                  icon: const Icon(Icons.image, size: 16),
                  label: const Text('ALS BILD EXPORTIEREN'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF9C27B0),
                    side: const BorderSide(color: Color(0xFF9C27B0)),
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
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 10,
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
          content: Text('Bild-Export ist nur in der Mobile-App verfuegbar'),
        ));
        return;
      }
      final dir = await getTemporaryDirectory();
      final fileName = 'gematria_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = await File('${dir.path}/$fileName').writeAsBytes(png);
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'image/png')],
        text:
            'Meine Gematria-Werte (Hebraeisch $_hebrewFullName / Latein $_latinFullName) -- Weltenbibliothek',
      );
    } catch (e) {
      if (kDebugMode) debugPrint('Gematria-Export-Fehler: $e');
      messenger.showSnackBar(SnackBar(
        content: Text('Export fehlgeschlagen. Bitte erneut versuchen.'),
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
        color: const Color(0xFFFFD700), size: 28, bold: true);
    _drawText(canvas, 'GEMATRIA-KARTE', w / 2, 130,
        color: Colors.white, size: 44, bold: true);

    final fullName =
        '${_profile?.firstName ?? ''} ${_profile?.lastName ?? ''}'.trim();
    if (fullName.isNotEmpty) {
      _drawText(canvas, fullName, w / 2, 220,
          color: const Color(0xFFE91E63), size: 36, bold: true);
    }

    // Hauptzahlen
    _drawBigNumber(canvas, 'HEBRAEISCH', _hebrewFullName.toString(),
        w / 2 - 260, 360, const Color(0xFFFFD700));
    _drawBigNumber(canvas, 'LATEIN', _latinFullName.toString(), w / 2 + 260,
        360, const Color(0xFFE91E63));

    _drawBigNumber(canvas, 'SEELE', _soulNumber.toString(), w / 2 - 260, 680,
        const Color(0xFF9C27B0));
    _drawBigNumber(canvas, 'SCHICKSAL', _destinyNumber.toString(), w / 2 + 260,
        680, const Color(0xFF2196F3));

    _drawBigNumber(canvas, 'LEBENSWEG', _lifePathNumber.toString(), w / 2 - 260,
        1000, const Color(0xFF00BCD4));
    _drawBigNumber(canvas, 'AUSDRUCK', _expressionNumber.toString(),
        w / 2 + 260, 1000, const Color(0xFF4CAF50));

    _drawText(canvas, 'weltenbibliothek.app', w / 2, h - 60,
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
