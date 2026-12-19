// Password leak check (Weltenbibliothek 7.0, item 20, instead of the paid
// part of Have I Been Pwned). Only five characters of the SHA-1 hash leave
// the phone, see services/frei/passwort_check.dart. E-mail addresses are
// checked by the existing "E-Mail" tool (XposedOrNot, free).

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../../services/frei/passwort_check.dart';
import '../../../../widgets/materie/osint_source_banner.dart';
import '../osint_tools_hub.dart' show openMaterieTool;
import 'frei_ui.dart';

class PasswortTool extends StatefulWidget {
  const PasswortTool({super.key, this.check});

  /// For tests.
  final PasswortCheck? check;

  @override
  State<PasswortTool> createState() => _PasswortToolState();
}

class _PasswortToolState extends State<PasswortTool> {
  final _ctrl = TextEditingController();
  late final PasswortCheck _check = widget.check ?? PasswortCheck();
  bool _verdeckt = true;
  bool _busy = false;
  int? _treffer;
  String? _fehler;

  @override
  void dispose() {
    // The password lives only in this field and goes with the page.
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _pruefen() async {
    final p = _ctrl.text;
    if (p.isEmpty) {
      setState(() => _fehler = 'Gib das Passwort ein, das du prüfen willst.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _fehler = null;
      _treffer = null;
    });
    try {
      final n = await _check.pruefen(p);
      if (mounted) setState(() => _treffer = n);
    } on PasswortFehler {
      if (mounted) {
        setState(() => _fehler = 'Die Prüfstelle antwortet gerade nicht. Es '
            'wurde nichts geprüft. Bitte später noch einmal versuchen.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static const _staerkeText = [
    'sehr schwach',
    'schwach',
    'mittel',
    'gut',
    'stark',
  ];

  @override
  Widget build(BuildContext context) {
    final n = _treffer;
    final staerke = passwortStaerke(_ctrl.text);
    return FreiSeite(
      titel: 'Passwort prüfen',
      kinder: [
        const FreiErklaerung(
          'Prüft, ob ein Passwort schon in einem bekannten Datenleck '
          'aufgetaucht ist. Dein Passwort verlässt dabei nie das Handy: '
          'Nur die ersten fünf Zeichen eines daraus berechneten Prüfwerts '
          'werden abgefragt, verglichen wird hier.',
        ),
        FreiKarte(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _ctrl,
                obscureText: _verdeckt,
                autocorrect: false,
                enableSuggestions: false,
                enableIMEPersonalizedLearning: false,
                style: const TextStyle(color: kFreiText, fontSize: 16),
                decoration:
                    freiFeld('Passwort', icon: Icons.lock_outline).copyWith(
                  suffixIcon: IconButton(
                    tooltip: _verdeckt ? 'Zeigen' : 'Verbergen',
                    icon: Icon(
                        _verdeckt
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: kFreiLeise),
                    onPressed: () => setState(() => _verdeckt = !_verdeckt),
                  ),
                ),
                onChanged: (_) => setState(() => _treffer = null),
                onSubmitted: (_) => _pruefen(),
              ),
              if (_ctrl.text.isNotEmpty) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (staerke + 1) / 5,
                    minHeight: 6,
                    color: staerke >= 3
                        ? kFreiGut
                        : (staerke >= 2 ? kFreiWarn : kFreiFehler),
                  ),
                ),
                const SizedBox(height: 6),
                Text('Aufbau: ${_staerkeText[staerke]} (nur ein Hinweis)',
                    style: const TextStyle(color: kFreiLeise, fontSize: 13)),
              ],
              const SizedBox(height: 12),
              FreiKnopf(
                text: 'Auf Datenlecks prüfen',
                icon: Icons.shield_outlined,
                busy: _busy,
                onPressed: _pruefen,
              ),
            ],
          ),
        ),
        const OsintSourceBanner(
          source: 'Pwned Passwords von Have I Been Pwned, kostenlos. Abgefragt '
              'wird nur ein Bereich von Prüfwerten (k-Anonymität).',
          accent: kFreiAkzent,
          sources: [
            OsintSource(
                'Pwned Passwords', 'https://haveibeenpwned.com/Passwords'),
          ],
        ),
        if (_fehler != null) FreiMeldung(_fehler!),
        if (n != null && n == 0)
          const FreiMeldung(
            'In keinem bekannten Datenleck gefunden. Das heißt nicht, dass es '
            'sicher ist: Nimm für jeden Dienst ein eigenes Passwort.',
            farbe: kFreiGut,
            icon: Icons.verified_user_rounded,
          ),
        if (n != null && n > 0)
          FreiMeldung(
            'Dieses Passwort steckt ${n == 1 ? 'einmal' : '$n-mal'} in '
            'bekannten Datenlecks. Benutze es nirgends mehr und ändere es '
            'überall, wo du es hast.',
            farbe: kFreiFehler,
            icon: Icons.warning_amber_rounded,
          ),
        FreiKarte(
          child: Row(
            children: [
              const Icon(Icons.alternate_email_rounded, color: kFreiLeise),
              const SizedBox(width: 10),
              const Expanded(
                child: Text('Steckt deine E-Mail-Adresse in einem Leck?',
                    style: TextStyle(color: kFreiText, fontSize: 15)),
              ),
              TextButton(
                onPressed: () => openMaterieTool(context, 'email'),
                child: const Text('Prüfen'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
