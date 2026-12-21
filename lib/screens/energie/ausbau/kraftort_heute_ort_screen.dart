// One place of power: its story, the way there, a small exercise on site and
// the note afterwards.

import 'dart:async';

import '../../../data/energie/kraftort_heute_uebungen.dart';
import '../../../data/karten_modell.dart';
import '../../../services/energie/kraftort_heute_wahl.dart';
import '../../../services/practice_audio.dart';
import '../../../utils/wb_toast.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/karten/karten_foto.dart';
import '../../../widgets/wb/wb_material.dart';
import '../../../widgets/wb/wb_picture_credit.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../energie_karte_tab_pro.dart';
import 'kraftort_heute_teile_screen.dart';

class KraftortOrtScreen extends StatefulWidget {
  const KraftortOrtScreen(
      {super.key, required this.ort, this.km, this.eigener});

  final KartenOrt ort;
  final double? km;

  /// Set for a place of one's own.
  final EigenerKraftort? eigener;

  @override
  State<KraftortOrtScreen> createState() => _KraftortOrtScreenState();
}

class _KraftortOrtScreenState extends State<KraftortOrtScreen> {
  final _audio = PracticeAudio();
  final _notiz = TextEditingController();
  bool _spricht = false;
  bool _speichert = false;

  KraftortUebung get _uebung => widget.eigener == null
      ? kraftortUebung(widget.ort.category)
      : kraftortUebungEigen;

  @override
  void dispose() {
    _audio.dispose();
    _notiz.dispose();
    super.dispose();
  }

  Future<void> _vorlesen() async {
    setState(() => _spricht = true);
    final ok =
        await _audio.speak([_uebung.titel, ..._uebung.schritte].join(' '));
    if (ok || !mounted) return;
    setState(() => _spricht = false);
    WBToast.error(
        context, 'Auf diesem Handy gibt es keine Stimme zum Vorlesen.');
  }

  void _still() {
    _audio.silenceVoice();
    setState(() => _spricht = false);
  }

  Future<void> _warHier() async {
    setState(() => _speichert = true);
    try {
      await KraftortSpeicher.besucht(KraftortBesuch(
          widget.ort.name, DateTime.now(),
          notiz: _notiz.text.trim()));
      if (!mounted) return;
      _notiz.clear();
      WBToast.success(context, 'Steht jetzt unter „Wo du schon warst“.');
    } catch (e) {
      debugPrint('Kraftort: $e');
      if (mounted) {
        WBToast.error(context, 'Das Speichern hat nicht geklappt.');
      }
    }
    if (mounted) setState(() => _speichert = false);
  }

  Future<void> _entfernen(EigenerKraftort e) async {
    try {
      await KraftortSpeicher.eigenerWeg(e);
      if (mounted) Navigator.pop(context);
    } catch (fehler) {
      debugPrint('Kraftort: $fehler');
      if (mounted) {
        WBToast.error(context, 'Das Löschen hat nicht geklappt.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.ort;
    final km = widget.km;
    final eigener = widget.eigener;
    final bild = o.imageUrl;
    final u = _uebung;
    return AusbauSeite(
      titel: o.name,
      children: [
        if (bild != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
                aspectRatio: 16 / 10,
                child: KartenFoto(bild, width: double.infinity)),
          ),
          WbPictureCredit(bild),
          const SizedBox(height: 10),
        ],
        if (km != null)
          Text('${kraftortWeg(km)} Luftlinie von dir', style: geburtKlein),
        const SizedBox(height: 10),
        FilledButton.icon(
          style: ausbauKnopf,
          onPressed: () =>
              unawaited(oeffneQuelle(context, kraftortRoute(o.lat, o.lng))),
          icon: const Icon(Icons.open_in_new, size: 20),
          label: const Text('Route in der Karten-App'),
        ),
        if (eigener == null) ...[
          const SizedBox(height: 10),
          OutlinedButton.icon(
            style: ausbauLeise,
            onPressed: () => unawaited(Navigator.of(context).push(
                MaterialPageRoute<void>(
                    builder: (_) => Scaffold(
                        backgroundColor: Colors.black,
                        appBar: AppBar(
                            backgroundColor: const Color(0xFF0D0E12),
                            foregroundColor: Colors.white,
                            title: const Text('Karte der Energie',
                                style: TextStyle(fontSize: 18))),
                        body: EnergieKarteTabPro(start: o.name))))),
            icon: const Icon(Icons.map, size: 20),
            label: const Text('Auf der Karte der Energie'),
          ),
          const AusbauHinweis(
              'Schau vor der Fahrt nach, ob der Ort offen ist und ob man ihn '
              'betreten darf.'),
          const SizedBox(height: 20),
          const Text('Die Geschichte', style: ausbauStark),
          const SizedBox(height: 6),
          if (o.founded.isNotEmpty) Text(o.founded, style: geburtKlein),
          const SizedBox(height: 6),
          Text(o.description, style: geburtText),
          for (final p in o.punkte)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(p, style: geburtKlein),
            ),
          const SizedBox(height: 8),
          for (final q in o.quellen)
            if (q.split(' | ') case [final String name, final String url])
              QuelleLink(name, url),
        ],
        const SizedBox(height: 22),
        Text('Übung vor Ort: ${u.titel}', style: ausbauStark),
        const SizedBox(height: 8),
        for (var i = 0; i < u.schritte.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                    width: 28,
                    child: Text('${i + 1}.',
                        style: geburtText.copyWith(color: geburtAkzent))),
                Expanded(child: Text(u.schritte[i], style: geburtText)),
              ],
            ),
          ),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              style: ausbauLeise,
              onPressed: () => unawaited(_vorlesen()),
              icon: const Icon(Icons.volume_up, size: 20),
              label: const Text('Vorlesen'),
            ),
            if (_spricht)
              OutlinedButton.icon(
                style: ausbauLeise,
                onPressed: _still,
                icon: const Icon(Icons.stop, size: 20),
                label: const Text('Stopp'),
              ),
          ],
        ),
        const SizedBox(height: 22),
        Text(u.rueckblick, style: ausbauStark),
        const SizedBox(height: 8),
        TextField(
          controller: _notiz,
          minLines: 2,
          maxLines: 6,
          maxLength: 500,
          style: const TextStyle(color: Colors.white, fontSize: 16),
          decoration: const InputDecoration(
            hintText: 'Ein Satz genügt. Er bleibt auf deinem Handy.',
            hintStyle: TextStyle(color: Colors.white54),
            filled: true,
            fillColor: ausbauFlaeche,
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          style: ausbauKnopf,
          onPressed: _speichert ? null : _warHier,
          icon: const Icon(Icons.check, size: 20),
          label: const Text('Ich war hier'),
        ),
        if (eigener != null) ...[
          const SizedBox(height: 12),
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () => unawaited(_entfernen(eigener)),
            child: const Text('Diesen Platz entfernen',
                style: TextStyle(color: Colors.white70, fontSize: 16)),
          ),
        ],
      ],
    );
  }
}
