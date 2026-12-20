// "Das ist mein Konto": sends the details the team needs to recognise the
// person and to connect the older account with this phone.
import 'package:intl/intl.dart';

import '../../services/profile_sync_service.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_material.dart';

class KontoWiederfindenDialog extends StatefulWidget {
  final String username;
  final String fullName;

  /// As typed in the form: "01.05.1990", may be empty.
  final String birthDate;
  final String birthPlace;

  const KontoWiederfindenDialog({
    super.key,
    required this.username,
    this.fullName = '',
    this.birthDate = '',
    this.birthPlace = '',
  });

  /// "01.05.1990" as "1990-05-01"; null when it is no date.
  static String? isoDate(String typed) {
    try {
      final day = DateFormat('dd.MM.yyyy').parseStrict(typed.trim());
      return DateFormat('yyyy-MM-dd').format(day);
    } catch (_) {
      return null;
    }
  }

  @override
  State<KontoWiederfindenDialog> createState() =>
      _KontoWiederfindenDialogState();
}

class _KontoWiederfindenDialogState extends State<KontoWiederfindenDialog> {
  late final _name = TextEditingController(text: widget.fullName);
  late final _birth = TextEditingController(text: widget.birthDate);
  late final _place = TextEditingController(text: widget.birthPlace);
  bool _sending = false;
  bool _sent = false;
  String? _message;

  @override
  void dispose() {
    _name.dispose();
    _birth.dispose();
    _place.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final typed = _birth.text.trim();
    final iso = KontoWiederfindenDialog.isoDate(typed);
    if (typed.isNotEmpty && iso == null) {
      setState(() => _message = 'Bitte das Datum so schreiben: 01.05.1990');
      return;
    }
    if (_name.text.trim().isEmpty && iso == null) {
      setState(() => _message =
          'Bitte gib deinen Namen oder dein Geburtsdatum an, damit das Team '
              'dich erkennt.');
      return;
    }
    setState(() {
      _sending = true;
      _message = null;
    });
    final answer = await ProfileSyncService().claimAccount(
      username: widget.username,
      fullName: _name.text.trim(),
      birthDate: iso,
      birthPlace: _place.text.trim(),
    );
    if (!mounted) return;
    setState(() {
      _sending = false;
      _sent = answer.ok;
      _message = answer.text;
    });
  }

  Widget _field(TextEditingController c, String label, {String? hint}) =>
      Padding(
        padding: const EdgeInsets.only(top: 12),
        child: TextField(
          controller: c,
          enabled: !_sending,
          decoration: InputDecoration(labelText: label, hintText: hint),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return WBAlertDialog(
      title: const Text('Dein Konto zurückholen'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!_sent) ...[
              Text('Konto: ${widget.username}',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              const Text('Das Team vergleicht deine Angaben mit dem Konto und '
                  'verbindet es dann mit diesem Handy. Nur das Team sieht sie.'),
              _field(_name, 'Vor- und Nachname'),
              _field(_birth, 'Geburtsdatum', hint: '01.05.1990'),
              _field(_place, 'Geburtsort'),
            ],
            if (_message != null) ...[
              const SizedBox(height: 14),
              Text(_message!),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _sending ? null : () => Navigator.pop(context),
          child: Text(_sent ? 'Fertig' : 'Abbrechen'),
        ),
        if (!_sent)
          FilledButton(
            onPressed: _sending ? null : _send,
            child: Text(_sending ? 'Wird gesendet …' : 'Anfrage senden'),
          ),
      ],
    );
  }
}
