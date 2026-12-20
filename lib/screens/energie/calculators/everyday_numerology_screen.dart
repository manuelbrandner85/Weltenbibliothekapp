// Adresse, Telefon und Kennzeichen numerologisch auswerten.
// Cinema-Glass-Style konsistent mit anderen Calculator-Screens.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:ui';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';

import '../../../services/spirit_calculations/numerology_engine.dart';
import '../../../services/spirit_numbers.dart';
import '../../../services/storage_service.dart';
import '../../../services/streak_tracking_service.dart';
import '../../../widgets/cinematic/wb_ambient_particles.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/cinematic/wb_vignette.dart';
import '../../../widgets/energie/rechenweg_box.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import 'shared_calc_bg.dart';
import '../../../widgets/restriction_gate.dart';

class EverydayNumerologyScreen extends StatefulWidget {
  const EverydayNumerologyScreen({super.key});

  @override
  State<EverydayNumerologyScreen> createState() =>
      _EverydayNumerologyScreenState();
}

class _EverydayNumerologyScreenState extends State<EverydayNumerologyScreen> {
  final _addressCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _plateCtrl = TextEditingController();

  int? _addressNumber;
  int? _phoneNumber;
  int? _plateNumber;

  /// The card belongs to the number that was calculated last.
  EverydayThing? _last;
  int? _lifePath;

  @override
  void initState() {
    super.initState();
    StreakTrackingService().trackToolUsage('numerology_everyday');
    _loadLifePath();
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _plateCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadLifePath() async {
    try {
      final p = (await StorageService().loadEnergieProfile())?.forCalculation;
      if (p == null || !mounted) return;
      setState(
          () => _lifePath = NumerologyEngine.calculateLifePath(p.birthDate));
    } catch (_) {
      // Without a profile the card works without the comparison.
    }
  }

  /// Card for [thing], or nothing if another number was calculated last.
  List<Widget> _forYou(EverydayThing thing, int? number) {
    if (_last != thing || number == null) return const [];
    final texts = everydayTexts(thing, number, _lifePath);
    if (texts == null) return const [];
    final input = switch (thing) {
      EverydayThing.home => _addressCtrl.text,
      EverydayThing.phone => _phoneCtrl.text,
      EverydayThing.plate => _plateCtrl.text,
    };
    final digits = [
      for (final ch in input.split(''))
        if (int.tryParse(ch) != null) ch,
    ];
    final digitSum = digits.fold<int>(0, (a, d) => a + int.parse(d));
    final rechnung = thing == EverydayThing.plate
        ? 'Buchstaben zählen nach der pythagoreischen Tabelle (A=1, B=2 … '
            'I=9, J=1 …), Ziffern mit ihrem Wert. Alles zusammen wird auf '
            'eine Ziffer verkürzt: $number.'
        : digits.isEmpty
            ? 'Keine Ziffern gefunden.'
            : 'Ziffern ${digits.join('+')} = '
                '${reduzierWeg(digitSum, master: false).$2}.';
    return [
      const SizedBox(height: 14),
      RechenwegBox(
        tool: 'Alltags-Numerologie',
        ueberlieferung: 'alltagszahlen',
        accent: const Color(0xFFBB85FF),
        schritte: [RechenSchritt(thing.label, '$number', rechnung: rechnung)],
      ),
      SpiritForYou(meaning: texts.$1, today: texts.$2),
    ];
  }

  void _calcAddress() {
    final n = NumerologyEngine.calculateAddressNumber(_addressCtrl.text);
    setState(() {
      _addressNumber = n;
      _last = EverydayThing.home;
    });
  }

  void _calcPhone() {
    final n = NumerologyEngine.calculatePhoneNumber(_phoneCtrl.text);
    setState(() {
      _phoneNumber = n;
      _last = EverydayThing.phone;
    });
  }

  void _calcPlate() {
    final n = NumerologyEngine.calculateLicensePlate(_plateCtrl.text);
    setState(() {
      _plateNumber = n;
      _last = EverydayThing.plate;
    });
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: const Color(0xFF070608),
      extendBodyBehindAppBar: true,
      appBar: const WBGlassAppBar(
        title: 'Alltags-Numerologie',
        world: WBWorld.energie,
      ),
      body: CalcAnimatedBg(
        primaryColor: const Color(0xFF7C4DFF),
        secondaryColor: const Color(0xFFBB85FF),
        child: Stack(
          children: [
            const IgnorePointer(
              child: WBAmbientParticles(world: WBWorld.energie, count: 30),
            ),
            const WBVignette(),
            SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
                children: [
                  const _IntroCard(),
                  const SizedBox(height: 18),
                  _SectionCard(
                    title: 'Deine Adresse',
                    hint: 'Straße und Hausnummer',
                    icon: Icons.home_rounded,
                    controller: _addressCtrl,
                    inputType: TextInputType.streetAddress,
                    onCalc: _calcAddress,
                    result: _addressNumber,
                    meaning: _addressNumber == null
                        ? null
                        : NumerologyEngine.getAddressNumberMeaning(
                            _addressNumber!),
                  ),
                  ..._forYou(EverydayThing.home, _addressNumber),
                  const SizedBox(height: 14),
                  _SectionCard(
                    title: 'Deine Telefonnummer',
                    hint: 'z.B. +43 660 1234567',
                    icon: Icons.phone_rounded,
                    controller: _phoneCtrl,
                    inputType: TextInputType.phone,
                    formatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9\s+\-/]'))
                    ],
                    onCalc: _calcPhone,
                    result: _phoneNumber,
                    meaning: _phoneNumber == null
                        ? null
                        : NumerologyEngine.getPhoneNumberMeaning(_phoneNumber!),
                  ),
                  ..._forYou(EverydayThing.phone, _phoneNumber),
                  const SizedBox(height: 14),
                  _SectionCard(
                    title: 'Dein Kennzeichen',
                    hint: 'z.B. W-12345',
                    icon: Icons.directions_car_rounded,
                    controller: _plateCtrl,
                    inputType: TextInputType.text,
                    formatters: [
                      FilteringTextInputFormatter.allow(
                          RegExp(r'[A-Za-zÄÖÜäöü0-9\-\s]'))
                    ],
                    onCalc: _calcPlate,
                    result: _plateNumber,
                    meaning: _plateNumber == null
                        ? null
                        : NumerologyEngine.getLicensePlateMeaning(
                            _plateNumber!),
                  ),
                  ..._forYou(EverydayThing.plate, _plateNumber),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IntroCard extends StatelessWidget {
  const _IntroCard();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            gradient: LinearGradient(
              colors: [
                Colors.white.withValues(alpha: 0.06),
                Colors.white.withValues(alpha: 0.02),
              ],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFF7C4DFF).withValues(alpha: 0.35),
            ),
          ),
          child: const Text(
            'Jede Zahl trägt eine Schwingung. Prüfe deine Adresse, '
            'Telefonnummer oder dein Kennzeichen - oft erklärt die '
            'Hauszahl, warum sich ein Ort harmonisch oder anstrengend '
            'anfühlt.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final TextInputType inputType;
  final List<TextInputFormatter>? formatters;
  final VoidCallback onCalc;
  final int? result;
  final String? meaning;

  const _SectionCard({
    required this.title,
    required this.hint,
    required this.icon,
    required this.controller,
    required this.inputType,
    this.formatters,
    required this.onCalc,
    required this.result,
    required this.meaning,
  });

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF7C4DFF);
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                accent.withValues(alpha: 0.12),
                accent.withValues(alpha: 0.04),
              ],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: accent.withValues(alpha: 0.35)),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.18),
                blurRadius: 22,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: wbReadable(accent), size: 22),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: TextStyle(
                      color: wbReadable(accent).withValues(alpha: 0.95),
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                keyboardType: inputType,
                inputFormatters: formatters,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: const TextStyle(color: Colors.white60),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.05),
                  border: WBInsetBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
                onSubmitted: (_) => onCalc(),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onCalc,
                  icon: const Icon(Icons.calculate_rounded),
                  label: const Text('Berechnen'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: WBSlabShape(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              if (result != null) ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            accent.withValues(alpha: 0.6),
                            accent.withValues(alpha: 0.15),
                          ],
                        ),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.6),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: accent.withValues(alpha: 0.5),
                            blurRadius: 16,
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '$result',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        meaning ?? '',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
