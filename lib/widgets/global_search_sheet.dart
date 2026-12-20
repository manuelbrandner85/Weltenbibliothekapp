// The search of the whole app: `GlobalSearchSheet.open(context)`.
//
// What can be found is registered in services/app_suche/app_suche_quellen.dart.
// A part that cannot be searched is named, with a button to try again. Opened
// hits lie above the search, so going back returns to the list.

import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../screens/materie/kaninchenbau/kaninchenbau_screen.dart';
import '../screens/wissen/wissen_screen.dart';
import '../utils/suche.dart';
import '../services/app_suche/app_suche.dart';
import '../services/app_suche/app_suche_quellen.dart';

const _gold = Color(0xFFEBBE3A);
const _merker = 'app_suche_zuletzt';

/// Themes for an empty search field. Each one is in several worlds.
const suchVorschlaege = [
  'Pyramide',
  'Mond',
  'Auge',
  'MK-Ultra',
  'Schlange',
  'Wasser',
  'Geheimbund',
  'Heilige Geometrie',
  'Träume',
];

class GlobalSearchSheet {
  /// [frage] is searched right away.
  static Future<void> open(BuildContext context, {String frage = ''}) {
    return showGeneralDialog(
      context: context,
      barrierColor: Colors.black54,
      barrierDismissible: true,
      barrierLabel: 'Suche schließen',
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (_, __, ___) => GlobalSearchView(frage: frage),
      transitionBuilder: (_, animation, __, child) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween(begin: 0.97, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            ),
            child: child,
          ),
        );
      },
    );
  }
}

class GlobalSearchView extends StatefulWidget {
  const GlobalSearchView({super.key, this.frage = '', this.suche});

  final String frage;

  /// Other register for tests.
  final AppSuche? suche;

  @override
  State<GlobalSearchView> createState() => _GlobalSearchViewState();
}

class _GlobalSearchViewState extends State<GlobalSearchView> {
  late final AppSuche _suche = widget.suche ?? appSuche;
  late final _ctrl = TextEditingController(text: widget.frage);
  final _focus = FocusNode();
  Timer? _debounce;
  StreamSubscription<SuchErgebnis>? _lauf;

  /// Null while nothing was searched.
  SuchErgebnis? _ergebnis;
  List<String> _aehnlich = const [];
  List<String> _zuletzt = const [];

  /// Groups that show all their hits.
  final Set<String> _offen = {};

  String get _frage => _ctrl.text.trim();

  @override
  void initState() {
    super.initState();
    _ladeZuletzt();
    if (widget.frage.trim().isEmpty) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _focus.requestFocus());
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _los());
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _lauf?.cancel();
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _ladeZuletzt() async {
    final p = await SharedPreferences.getInstance();
    if (mounted) setState(() => _zuletzt = p.getStringList(_merker) ?? []);
  }

  /// Remembered on this phone only, and only what led somewhere.
  Future<void> _merke(String frage) async {
    if (frage.length < 2) return;
    final neu = [
      frage,
      for (final z in _zuletzt)
        if (z.toLowerCase() != frage.toLowerCase()) z,
    ].take(8).toList();
    if (mounted) setState(() => _zuletzt = neu);
    final p = await SharedPreferences.getInstance();
    await p.setStringList(_merker, neu);
  }

  Future<void> _vergiss() async {
    setState(() => _zuletzt = const []);
    final p = await SharedPreferences.getInstance();
    await p.remove(_merker);
  }

  void _getippt(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _los);
  }

  void _setze(String frage) {
    _ctrl.text = frage;
    _ctrl.selection = TextSelection.collapsed(offset: frage.length);
    _focus.unfocus();
    _los();
  }

  void _los() {
    _debounce?.cancel();
    _lauf?.cancel();
    if (!mounted) return;
    final q = _frage;
    // One sign is enough when it is a symbol such as "☯".
    if (q.isEmpty || (q.length < 2 && q.codeUnitAt(0) < 0x2000)) {
      setState(() => _ergebnis = null);
      return;
    }
    setState(() {
      _ergebnis = SuchErgebnis(offen: _suche.quellen.length);
      _aehnlich = const [];
      _offen.clear();
    });
    _lauf = _suche.suche(q).listen((e) {
      if (!mounted) return;
      setState(() {
        _ergebnis = e;
        if (e.offen == 0 && e.anzahl == 0) _aehnlich = _suche.aehnliche(q);
      });
    });
  }

  Future<void> _oeffne(SuchTreffer t) async {
    _focus.unfocus();
    unawaited(_merke(_frage));
    await t.oeffnen(context);
  }

  void _zeige(Widget seite) {
    _focus.unfocus();
    unawaited(_merke(_frage));
    Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => seite));
  }

  @override
  Widget build(BuildContext context) {
    final groesse = MediaQuery.sizeOf(context);
    return SafeArea(
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: groesse.width > 720 ? 680.0 : groesse.width - 24,
            constraints: BoxConstraints(maxHeight: groesse.height * 0.86),
            decoration: WBBoxDecoration(
              color: const Color(0xFF100E0C),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _gold.withValues(alpha: 0.35)),
              boxShadow: const [
                BoxShadow(color: Colors.black54, blurRadius: 28),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _kopf(),
                SizedBox(
                  height: 2,
                  child: (_ergebnis?.offen ?? 0) > 0
                      ? const LinearProgressIndicator(
                          minHeight: 2,
                          backgroundColor: Colors.transparent,
                          valueColor: AlwaysStoppedAnimation(_gold),
                        )
                      : null,
                ),
                Flexible(
                  // Taps would be drawn below the coloured box without it.
                  child: Material(
                    type: MaterialType.transparency,
                    child: ListView(
                      shrinkWrap: true,
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                      children:
                          _ergebnis == null ? _anfang() : _treffer(_ergebnis!),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _kopf() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 6, 8),
        child: Row(
          children: [
            const Icon(Icons.search_rounded, color: _gold, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _ctrl,
                focusNode: _focus,
                style: const TextStyle(color: Colors.white, fontSize: 16),
                autocorrect: false,
                textInputAction: TextInputAction.search,
                onChanged: _getippt,
                onSubmitted: (_) => _los(),
                decoration: const InputDecoration(
                  hintText: 'In allen Welten suchen',
                  hintStyle: TextStyle(color: Colors.white54, fontSize: 15),
                  border: InputBorder.none,
                  isCollapsed: true,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Schließen',
              icon: const Icon(Icons.close_rounded, color: Colors.white70),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      );

  Widget _titel(String text, {Widget? rechts}) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  color: _gold,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (rechts != null) rechts,
          ],
        ),
      );

  Widget _woerter(List<String> worte) => Wrap(
        spacing: 8,
        children: [
          for (final w in worte)
            ActionChip(
              label: Text(w),
              labelStyle: const TextStyle(color: Colors.white, fontSize: 14),
              backgroundColor: const Color(0xFF1C1815),
              side: BorderSide(color: _gold.withValues(alpha: 0.3)),
              onPressed: () => _setze(w),
            ),
        ],
      );

  List<Widget> _anfang() => [
        if (_zuletzt.isNotEmpty) ...[
          _titel(
            'Zuletzt gesucht',
            rechts: TextButton(
              onPressed: _vergiss,
              style: TextButton.styleFrom(foregroundColor: Colors.white70),
              child: const Text('Löschen'),
            ),
          ),
          _woerter(_zuletzt),
        ],
        _titel('Zum Stöbern'),
        _woerter(suchVorschlaege),
        const SizedBox(height: 12),
        const Text(
          'Gesucht wird in Lektionen, Büchern, Akten, Symbolen, Orten, '
          'Videos, Beiträgen und Werkzeugen aller vier Welten.',
          style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.4),
        ),
      ];

  List<Widget> _treffer(SuchErgebnis e) => [
        for (final g in e.gruppen) ..._gruppe(g),
        if (e.ausgefallen.isNotEmpty) _ausfall(e.ausgefallen),
        if (e.offen == 0 && e.anzahl == 0) ...[
          Padding(
            padding: const EdgeInsets.only(top: 18),
            child: Text(
              'Zu „$_frage“ haben wir nichts gefunden.',
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),
          ),
          if (_aehnlich.isNotEmpty) ...[
            _titel('Meintest du'),
            _woerter(_aehnlich),
          ],
        ],
        if (e.offen == 0) ...[
          _titel(e.anzahl == 0 ? 'So kommst du weiter' : 'Mehr dazu'),
          _zeile(
            icon: Icons.auto_stories_outlined,
            titel: 'Frag die Bibliothek',
            unter: 'Antwort auf eine ganze Frage, mit Fundstellen',
            tipp: () => _zeige(WissenScreen(frage: _frage)),
          ),
          _zeile(
            icon: Icons.travel_explore,
            titel: 'Im Internet recherchieren',
            unter: 'Öffentliche Quellen zu „$_frage“',
            tipp: () => _zeige(KaninchenbauScreen(initialTopic: _frage)),
          ),
        ],
      ];

  List<Widget> _gruppe(SuchGruppe g) {
    final alle = _offen.contains(g.quelle.id);
    final zeigen =
        alle ? g.treffer : g.treffer.take(g.quelle.hoechstens).toList();
    final mehr = g.treffer.length - zeigen.length;
    return [
      _titel(g.quelle.name),
      for (final t in zeigen)
        _zeile(
          icon: g.quelle.icon,
          titel: t.titel,
          markieren: true,
          unter: t.untertitel,
          tipp: () => _oeffne(t),
        ),
      if (mehr > 0)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => setState(() => _offen.add(g.quelle.id)),
            style: TextButton.styleFrom(foregroundColor: _gold),
            child: Text('$mehr weitere anzeigen'),
          ),
        ),
    ];
  }

  Widget _ausfall(List<SuchQuelle> weg) => Container(
        margin: const EdgeInsets.only(top: 16),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
        decoration: BoxDecoration(
          color: const Color(0xFF1C1815),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hier konnten wir gerade nicht suchen: '
              '${[for (final q in weg) q.name].join(', ')}. '
              'Vielleicht fehlt die Verbindung zum Internet.',
              style: const TextStyle(
                  color: Colors.white, fontSize: 14, height: 1.4),
            ),
            TextButton.icon(
              onPressed: _los,
              style: TextButton.styleFrom(foregroundColor: _gold),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Noch einmal versuchen'),
            ),
          ],
        ),
      );

  Widget _zeile({
    required IconData icon,
    required String titel,
    required String unter,
    required VoidCallback tipp,
    bool markieren = false,
  }) =>
      ListTile(
        contentPadding: EdgeInsets.zero,
        horizontalTitleGap: 12,
        leading: Icon(icon, color: _gold, size: 22),
        title: Text.rich(
          sucheMarkiert(
            titel,
            markieren ? _frage : '',
            stil: const TextStyle(color: Colors.white, fontSize: 15),
            farbe: _gold,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: unter.isEmpty
            ? null
            : Text(
                unter,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
        onTap: tipp,
      );
}
