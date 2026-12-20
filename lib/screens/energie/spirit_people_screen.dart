// "Meine Menschen": list, form, and the button that fills a person into a tool.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/spirit_pair.dart';
import '../../services/spirit_people.dart';
import '../../services/storage_service.dart';
import '../../widgets/personal_transits_panel.dart' show BirthDateHint;
import '../../widgets/profile/birth_place_autocomplete.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_kit.dart';
import '../../widgets/wb/wb_material_surface.dart';
import '../shared/profile_editor_screen.dart';
import 'pair_screen.dart';

const _ink = Color(0xFFF3ECE0);
const _inkSoft = Color(0xFFC9BFB0);
const _bg = Color(0xFF0C0A10);

String _two(int n) => n.toString().padLeft(2, '0');
String _date(DateTime d) => '${_two(d.day)}.${_two(d.month)}.${d.year}';

/// "Aus Meine Menschen" above the fields of a tool.
class SpiritPersonButton extends StatelessWidget {
  const SpiritPersonButton({super.key, required this.onPicked});

  /// The user comes back with [SpiritPerson.istIch].
  final ValueChanged<SpiritPerson> onPicked;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        style: TextButton.styleFrom(
          foregroundColor: _ink,
          minimumSize: const Size(0, 48),
        ),
        icon: const Icon(Icons.people_outline, size: 20),
        label: const Text('Aus „Meine Menschen“'),
        onPressed: () async {
          final p = await Navigator.push<SpiritPerson>(
            context,
            MaterialPageRoute(
              builder: (_) => const SpiritPeopleScreen(pick: true),
            ),
          );
          if (p != null && context.mounted) onPicked(p);
        },
      ),
    );
  }
}

class SpiritPeopleScreen extends StatefulWidget {
  const SpiritPeopleScreen({super.key, this.pick = false, this.mitMir = true});

  /// Return the tapped person instead of opening "Ihr zwei".
  final bool pick;

  /// Offers the user first, with the data of the profile.
  final bool mitMir;

  @override
  State<SpiritPeopleScreen> createState() => _SpiritPeopleScreenState();
}

class _SpiritPeopleScreenState extends State<SpiritPeopleScreen> {
  var _people = SpiritPeople.all();
  SpiritPerson? _me;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    SpiritPerson? me;
    try {
      me = spiritMe(await StorageService().loadEnergieProfile());
    } catch (e) {
      debugPrint('Meine Menschen, Profil: $e');
    }
    if (!mounted) return;
    setState(() {
      _me = me;
      _loaded = true;
    });
    try {
      final added = await SpiritPeople.uebernehmen(me);
      if (mounted && added > 0) setState(() => _people = SpiritPeople.all());
    } catch (e) {
      // Tried again the next time the page is opened.
      debugPrint('Meine Menschen, Übernahme: $e');
    }
  }

  Future<void> _editMe() async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => const ProfileEditorScreen(world: 'energie'),
      ),
    );
    if (mounted) await _load();
  }

  Future<void> _edit([SpiritPerson? person]) async {
    final saved = await Navigator.push<SpiritPerson>(
      context,
      MaterialPageRoute(builder: (_) => _PersonForm(person: person)),
    );
    if (!mounted) return;
    if (saved != null && widget.pick) {
      Navigator.pop(context, saved);
      return;
    }
    setState(() => _people = SpiritPeople.all());
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _bg,
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(world: WBWorld.energie),
        title: Text(widget.pick ? 'Wen möchtest du nehmen?' : 'Meine Menschen'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _edit,
        icon: const Icon(Icons.person_add_outlined),
        label: const Text('Neu'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          const Text(
            'Trag Familie und Freunde einmal ein. Danach wählst du sie in '
            'jedem Werkzeug mit einem Tippen. Tippe hier auf einen Namen und '
            'du siehst, was euch zwei verbindet. Die Daten bleiben auf diesem '
            'Gerät.',
            style: TextStyle(color: _inkSoft, fontSize: 16, height: 1.45),
          ),
          const SizedBox(height: 16),
          if (_loaded && widget.mitMir) ...[
            if (_me != null)
              _PersonTile(
                name: 'Du',
                details: '${_me!.fullName}, ${_details(_me!)}',
                hint: 'Aus deinem Profil',
                onTap: widget.pick ? () => Navigator.pop(context, _me) : null,
                onEdit: _editMe,
              )
            else
              BirthDateHint(
                text: 'Trag es in dein Profil ein, dann kannst du dich selbst '
                    'überall mit einem Tippen auswählen.',
                onReturn: _load,
              ),
            const SizedBox(height: 10),
          ],
          for (final p in _people)
            _PersonTile(
              name: p.fullName,
              details: _details(p),
              onTap: () => widget.pick
                  ? Navigator.pop(context, p)
                  : Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => SpiritPairScreen(person: p),
                      ),
                    ).then((_) {
                      if (mounted) {
                        setState(() => _people = SpiritPeople.all());
                      }
                    }),
              onEdit: () => _edit(p),
            ),
          if (_loaded && _people.isEmpty)
            const Text(
              'Noch ist niemand eingetragen. Tippe unten auf „Neu“.',
              style: TextStyle(color: _ink, fontSize: 16, height: 1.45),
            ),
        ],
      ),
    );
  }
}

/// Birth data in one line.
String _details(SpiritPerson p) => [
      _date(p.birthDate),
      if (p.hour != null) '${_two(p.hour!)}:${_two(p.minute ?? 0)} Uhr',
      if (p.place.trim().isNotEmpty) p.place.split(',').first.trim(),
    ].join(', ');

class _PersonTile extends StatelessWidget {
  const _PersonTile({
    required this.name,
    required this.details,
    required this.onEdit,
    this.hint,
    this.onTap,
  });

  final String name;
  final String details;
  final String? hint;
  final VoidCallback? onTap;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    const small = TextStyle(color: _inkSoft, fontSize: 14);
    final tile = WBMaterialSurface(
      WBMaterial.slatePanel,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 6, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PlainText(
                    name,
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(details, style: small),
                  if (hint != null) Text(hint!, style: small),
                ],
              ),
            ),
            IconButton(
              tooltip: hint != null ? 'Profil bearbeiten' : 'Bearbeiten',
              icon: const Icon(Icons.edit, color: _inkSoft, size: 20),
              onPressed: onEdit,
            ),
          ],
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: onTap == null ? tile : WBPressable(onTap: onTap!, child: tile),
    );
  }
}

class _PersonForm extends StatefulWidget {
  const _PersonForm({this.person});
  final SpiritPerson? person;

  @override
  State<_PersonForm> createState() => _PersonFormState();
}

class _PersonFormState extends State<_PersonForm> {
  late final _first = TextEditingController(text: widget.person?.firstName);
  late final _last = TextEditingController(text: widget.person?.lastName);
  late DateTime? _birth = widget.person?.birthDate;
  late TimeOfDay? _time = widget.person?.hour == null
      ? null
      : TimeOfDay(
          hour: widget.person!.hour!, minute: widget.person!.minute ?? 0);
  late String _place = widget.person?.place ?? '';
  late double? _lat = widget.person?.latitude;
  late double? _lng = widget.person?.longitude;

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    super.dispose();
  }

  void _say(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _save() async {
    // Takes over a place that is still being typed.
    FocusScope.of(context).unfocus();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (!mounted) return;
    if (_first.text.trim().isEmpty || _birth == null) {
      _say('Vorname und Geburtsdatum fehlen noch.');
      return;
    }
    final p = SpiritPerson(
      id: widget.person?.id ?? '${DateTime.now().microsecondsSinceEpoch}',
      firstName: _first.text.trim(),
      lastName: _last.text.trim(),
      birthDate: _birth!,
      hour: _time?.hour,
      minute: _time?.minute,
      place: _place,
      latitude: _lat,
      longitude: _lng,
    );
    try {
      await SpiritPeople.save(p);
      if (mounted) Navigator.pop(context, p);
    } catch (e) {
      debugPrint('Meine Menschen: $e');
      if (mounted)
        _say('Das Speichern hat nicht geklappt. Versuch es noch einmal.');
    }
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        title: Text('${widget.person!.firstName} löschen?'),
        content:
            const Text('Die Geburtsdaten werden von diesem Gerät gelöscht.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Abbrechen'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Löschen'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await SpiritPeople.delete(widget.person!.id);
    if (mounted) Navigator.pop(context);
  }

  Widget _row(IconData icon, String text, VoidCallback onTap,
      {VoidCallback? onClear}) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: WBPressable(
        onTap: onTap,
        child: WBMaterialSurface(
          WBMaterial.slatePanel,
          child: SizedBox(
            height: 56,
            child: Row(
              children: [
                const SizedBox(width: 16),
                Icon(icon, color: _inkSoft, size: 20),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(text,
                      style: const TextStyle(color: _ink, fontSize: 16)),
                ),
                if (onClear != null)
                  IconButton(
                    tooltip: 'Uhrzeit entfernen',
                    icon: const Icon(Icons.close, color: _inkSoft, size: 20),
                    onPressed: onClear,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _bg,
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(world: WBWorld.energie),
        title: Text(widget.person == null ? 'Neuer Mensch' : 'Bearbeiten'),
        actions: [
          if (widget.person != null)
            IconButton(
              tooltip: 'Löschen',
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
        children: [
          TextField(
            controller: _first,
            textCapitalization: TextCapitalization.words,
            style: const TextStyle(color: _ink),
            decoration: const InputDecoration(labelText: 'Vorname'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _last,
            textCapitalization: TextCapitalization.words,
            style: const TextStyle(color: _ink),
            decoration: const InputDecoration(
              labelText: 'Nachname bei der Geburt (freiwillig)',
            ),
          ),
          _row(
            Icons.calendar_today_outlined,
            _birth == null ? 'Geburtsdatum wählen' : _date(_birth!),
            () async {
              final d = await showDatePicker(
                context: context,
                initialDate: _birth ?? DateTime(1990),
                firstDate: DateTime(1900),
                lastDate: DateTime.now(),
              );
              if (d != null && mounted) setState(() => _birth = d);
            },
          ),
          _row(
            Icons.schedule,
            _time == null
                ? 'Geburtszeit (freiwillig)'
                : '${_two(_time!.hour)}:${_two(_time!.minute)} Uhr',
            () async {
              final t = await showTimePicker(
                context: context,
                initialTime: _time ?? const TimeOfDay(hour: 12, minute: 0),
              );
              if (t != null && mounted) setState(() => _time = t);
            },
            onClear: _time == null ? null : () => setState(() => _time = null),
          ),
          const SizedBox(height: 16),
          BirthPlaceAutocomplete(
            accentColor: const Color(0xFFB9A6E8),
            label: 'Geburtsort (freiwillig)',
            hintText: 'Stadt eintippen und auswählen',
            initialPlace: _place,
            initialLatitude: _lat,
            initialLongitude: _lng,
            onSelected: (place, lat, lng) {
              // Leaving the field unchanged keeps the known position.
              if (lat == null && place.trim() == _place.trim()) return;
              _place = place;
              _lat = lat;
              _lng = lng;
            },
          ),
          const SizedBox(height: 8),
          const Text(
            'Für die Suche wird nur der Ortsname verschickt, sonst nichts.',
            style: TextStyle(color: _inkSoft, fontSize: 14),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
            child: const Text('Speichern'),
          ),
        ],
      ),
    );
  }
}
