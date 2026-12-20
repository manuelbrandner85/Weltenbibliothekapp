import 'package:weltenbibliothek/config/meldungsfarben.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:async' show Timer, unawaited;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import '../../services/account_service.dart';
import '../../services/activity_log_service.dart';
import '../../services/upload_auth.dart';
import '../../services/spirit_profile_service.dart';
import '../../services/storage_service.dart';
import '../../services/unified_profile_service.dart';
import '../../services/username_availability_service.dart';
import '../../widgets/profile_chat_preview.dart';
import '../../widgets/profile_completeness_bar.dart';
import '../../widgets/responsive_web_container.dart';
import 'package:flutter/services.dart'; // ✅ Für InputFormatters
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint, kIsWeb;
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io' if (dart.library.html) '../../stubs/dart_io_stub.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // 🆕 RIVERPOD
import '../../services/image_upload_service.dart';
import '../../services/konto_wahl.dart';
import '../../services/mitnahme/mitnahme_signal.dart';
import '../../services/profile_sync_service.dart'; // 🆕 Cloud-Sync
import '../../services/user_auth_service.dart'; // ✅ User Auth Service
import '../../models/materie_profile.dart';
import '../../models/energie_profile.dart';
import '../../features/admin/state/admin_state.dart'; // 🆕 Admin State Provider
import '../../core/persistence/auto_save_manager.dart'; // 🔄 Auto-Save System
import '../../core/storage/unified_storage_service.dart'; // ✅ user_data Box Sync
import 'dart:convert'; // v92 username change request JSON
import 'package:http/http.dart' as http; // v92 worker calls
import '../../config/api_config.dart'; // v92 ApiConfig.workerUrl
import '../../services/timezone_helper.dart'; // ✨ v93 TZ inference
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../widgets/profile/birth_place_autocomplete.dart'; // ✨ v93 Geocoding
import '../../widgets/wb/wb_emoji_icon.dart';
import '../../utils/wb_error_text.dart';
import '../onboarding/konto_wahl_screen.dart';
import 'konto_wiederfinden_dialog.dart';
import 'profile_editor_input.dart';

/// Vollständiger Profil-Editor für Materie & Energie Welten
/// Alle Felder bearbeitbar + neue Features (Avatar, Bio)
/// 🆕 RIVERPOD: ConsumerStatefulWidget für Auto-Refresh nach Speichern
class ProfileEditorScreen extends ConsumerStatefulWidget {
  final String world; // 'materie' oder 'energie'

  const ProfileEditorScreen({
    super.key,
    required this.world,
  });

  @override
  ConsumerState<ProfileEditorScreen> createState() =>
      _ProfileEditorScreenState();
}

class _ProfileEditorScreenState extends ConsumerState<ProfileEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  // Username-Live-Check
  Timer? _usernameDebounce;
  UsernameCheckResult? _usernameCheck;
  bool _usernameChecking = false;
  String _lastCheckedUsername = '';

  // Geladene Profile — werden für den Username-Check (Vergleich gegen
  // bereits gespeicherten Namen) und beim Save (wasUsernameChanged?) gebraucht.
  MaterieProfile? _materieProfile;
  EnergieProfile? _energieProfile;

  /// The stored name belongs to another account: it can be chosen anew.
  bool _nameLost = false;

  /// The stored name of this person, or null when there is none (any more).
  String? get _ownStoredName =>
      _nameLost ? null : _materieProfile?.username ?? _energieProfile?.username;

  /// A name that was taken in the meantime (older versions kept it on the
  /// phone without saying so) is unlocked, so the person can act.
  Future<void> _checkStoredName(String name) async {
    if (name.trim().isEmpty || _isTeamAccount(name)) return;
    final service = UsernameAvailabilityService.instance;
    if (!await service.belongsToSomebodyElse(name)) return;
    final result = await service.check(name);
    if (!mounted || result.status != UsernameStatus.taken) return;
    setState(() {
      _nameLost = true;
      _originalUsername = null;
      _usernameCheck = result;
    });
  }

  Future<void> _claimAccount() async {
    final energie = widget.world != 'materie';
    await showDialog<void>(
      context: context,
      builder: (_) => KontoWiederfindenDialog(
        username: _usernameController.text.trim(),
        fullName: energie
            ? '${_firstNameController.text.trim()} '
                    '${_lastNameController.text.trim()}'
                .trim()
            : _nameController.text.trim(),
        birthDate: energie ? _birthDateController.text.trim() : '',
        birthPlace: energie ? _birthPlaceController.text.trim() : '',
      ),
    );
  }

  /// With an open request for the old account a new profile gets in the way:
  /// the team can connect the old one only to a sign-in without a profile.
  /// True when [name] may be created.
  Future<bool> _confirmDespiteClaim(String name) async {
    final claimed = await ProfileSyncService.openClaim();
    if (claimed == null || claimed.toLowerCase() == name.toLowerCase()) {
      return true;
    }
    if (!mounted) return false;
    final create = await showDialog<bool>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        title: const Text('Du wartest noch auf dein Konto'),
        content: Text('Du hast das Team gebeten, dir dein Konto „$claimed“ '
            'zurückzugeben. Wenn du jetzt ein neues Profil anlegst, kann das '
            'Team das alte Konto nicht mehr mit diesem Handy verbinden.\n\n'
            'Ohne neues Profil kommt dein altes Konto nach der Freigabe beim '
            'nächsten Start von selbst zurück.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Trotzdem neu anlegen'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Warten'),
          ),
        ],
      ),
    );
    return create == true;
  }

  Future<void> _showNameTaken(String name) async {
    final claim = await showDialog<bool>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        title: const Text('Diesen Namen gibt es schon'),
        content: Text('„$name“ gehört schon zu einem Konto.\n\n'
            'War das früher dein Konto, zum Beispiel auf einem anderen Handy '
            'oder vor einer neuen Installation? Dann hol es dir zurück. '
            'Sonst nimm bitte einen anderen Namen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Anderen Namen nehmen'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Das bin ich'),
          ),
        ],
      ),
    );
    if (claim == true && mounted) await _claimAccount();
  }

  /// The server refused this person (not just a missing connection): say why
  /// and keep nothing on the phone that does not exist. True when handled.
  Future<bool> _showRefusal(String name) async {
    final code = ProfileSyncService.lastSaveCode;
    final text = ProfileSyncService.lastSaveText ?? '';
    if (!mounted) return false;
    if (code == 'name_taken') {
      UsernameAvailabilityService.instance.invalidate(name);
      await _showNameTaken(name);
      return true;
    }
    final main = code == 'admin_password' || code == 'admin_not_ready';
    if (!main && code != 'name_not_allowed' && code != 'identity_blocked') {
      return false;
    }
    final blocked = code == 'identity_blocked';
    final ask = await showDialog<bool>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        title: Text(main
            ? 'Nicht gespeichert'
            : blocked
                ? 'Anmeldung gesperrt'
                : 'Dieser Name geht leider nicht'),
        content: Text(text),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Schließen'),
          ),
          if (blocked)
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Freischaltung beantragen'),
            ),
        ],
      ),
    );
    if (ask == true && mounted) {
      final birth = _selectedBirthDate;
      final sent = await AccountService.instance.requestReactivation(
        username: name,
        fullName: widget.world == 'materie'
            ? _nameController.text.trim()
            : '${_firstNameController.text.trim()} '
                    '${_lastNameController.text.trim()}'
                .trim(),
        birthDate:
            birth == null ? null : DateFormat('yyyy-MM-dd').format(birth),
        birthPlace: _birthPlaceController.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(sent
              ? 'Deine Anfrage ist beim Team.'
              : 'Die Anfrage kam nicht an. Bitte gleich noch einmal.'),
        ));
      }
    }
    return true;
  }

  /// Triggert nach 250ms Tipppause einen Server-Check.
  /// Bricht laufende Debounce-Timer ab.
  void _scheduleUsernameCheck(String value) {
    _usernameDebounce?.cancel();
    final trimmed = value.trim();
    // Wenn Eingabe = bereits gespeicherter Username → kein Check nötig
    if (trimmed == _ownStoredName) {
      setState(() {
        _usernameCheck = const UsernameCheckResult(
          status: UsernameStatus.available,
          message: 'Aktueller Benutzername.',
        );
        _usernameChecking = false;
      });
      return;
    }
    if (trimmed.isEmpty) {
      setState(() {
        _usernameCheck = null;
        _usernameChecking = false;
      });
      return;
    }
    _usernameDebounce = Timer(const Duration(milliseconds: 250), () async {
      if (!mounted) return;
      setState(() => _usernameChecking = true);
      // currentUsername mitschicken: eigener Name kollidiert nie mit sich selbst.
      final result = await UsernameAvailabilityService.instance.check(
        trimmed,
        currentUsername: _ownStoredName,
      );
      if (!mounted || _usernameController.text.trim() != trimmed) return;
      setState(() {
        _usernameCheck = result;
        _usernameChecking = false;
        _lastCheckedUsername = trimmed;
      });
    });
  }

  Widget? _buildUsernameStatusIcon() {
    if (_usernameChecking) {
      return const Padding(
        padding: EdgeInsets.all(14),
        child: SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    final status = _usernameCheck?.status;
    if (status == null) return null;
    switch (status) {
      case UsernameStatus.available:
        return const Icon(Icons.check_circle_rounded, color: Colors.green);
      case UsernameStatus.taken:
        return const Icon(Icons.cancel_rounded, color: Colors.red);
      case UsernameStatus.invalidFormat:
        return const Icon(Icons.warning_amber_rounded, color: Colors.orange);
      case UsernameStatus.checkFailed:
        return const Icon(Icons.cloud_off_rounded, color: Colors.grey);
    }
  }

  String? _buildUsernameHelperText() {
    if (_usernameChecking) return 'Verfügbarkeit wird geprüft …';
    return _usernameCheck?.message;
  }

  TextStyle? _buildUsernameHelperStyle() {
    final status = _usernameCheck?.status;
    Color? color;
    switch (status) {
      case UsernameStatus.available:
        color = Colors.green;
        break;
      case UsernameStatus.taken:
        color = Colors.red;
        break;
      case UsernameStatus.invalidFormat:
        color = Colors.orange;
        break;
      case UsernameStatus.checkFailed:
        color = Colors.grey;
        break;
      case null:
        return null;
    }
    return TextStyle(color: color, fontSize: 14);
  }

  // Gemeinsame Felder
  final _usernameController = TextEditingController();
  final _bioController = TextEditingController();

  // ✅ NEU: Root-Admin Flow
  final _passwordController = TextEditingController();
  bool _isWeltenbibliothek =
      false; // Zeigt Admin Passwortfeld an (Root-Admin ODER Content-Editor)

  // Materie-spezifisch
  final _nameController = TextEditingController();

  // Energie-spezifisch
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  // v94 -- Geburtsname-Felder (optional, fuer Numerologie-Vergleich)
  final _birthFirstNameController = TextEditingController();
  final _birthMiddleNamesController = TextEditingController();
  final _birthLastNameController = TextEditingController();
  final _birthPlaceController = TextEditingController();
  final _birthTimeController = TextEditingController();
  final _birthDateController =
      TextEditingController(); // ✅ NEU: Für manuelle Datumseingabe
  DateTime? _selectedBirthDate;

  // ✨ v93 Spirit-Tools-Extras (alle nullable, werden via Geocoding aus
  // Geburtsort automatisch befuellt - User tippt sie nie manuell)
  double? _birthLatitude;
  double? _birthLongitude;
  double? _timezoneOffsetHours;
  bool _birthTimeUnknown = false;
  String? _gender; // 'male'|'female'|'diverse'|'prefer_not_say'|null

  // ✨ v92: Username-Immutability. Sobald Profil geladen mit existierendem
  // username -> Feld disabled. Aenderung nur via Change-Request (Antrag).
  // Ausnahme: Root-Admin (effectiveRole == 'root_admin').
  String? _originalUsername;
  bool _userIsRootAdmin = false;
  bool _pendingUsernameRequest = false; // bereits offener Antrag?
  String? _pendingRequestedUsername;

  // Neue Features
  String? _selectedEmoji;
  String? _avatarUrl;
  File? _selectedImageFile;

  bool _isLoading = true;
  bool _isSaving = false;

  /// True sobald der User irgendein Feld geändert hat. Wird vom
  /// Form-onChanged-Handler gesetzt und nach erfolgreichem Speichern oder
  /// erfolgtem Verwerfen-Bestätigung zurückgesetzt.
  bool _hasUnsavedChanges = false;

  /// PopScope-Bestätigung: warnt bevor User mit ungespeicherten Daten zurückgeht.
  Future<bool> _confirmDiscardChanges() async {
    if (!_hasUnsavedChanges) return true;
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => WBAlertDialog(
        title: const Text('Ungespeicherte Änderungen'),
        content: const Text(
          'Du hast Änderungen am Profil vorgenommen. '
          'Wenn du jetzt zurück gehst, gehen sie verloren.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Bleiben'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.withValues(alpha: 0.15),
              foregroundColor: Colors.red,
            ),
            child: const Text('Verwerfen'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  // Emoji-Auswahl
  final List<String> _emojiOptions = [
    '🧙‍♂️',
    '🔬',
    '📚',
    '🗿',
    '👁️',
    '🔮',
    '🌟',
    '💫',
    '🧘‍♀️',
    '🕉️',
    '☯️',
    '🌙',
    '✨',
    '🦋',
    '🌸',
    '🍃',
    '🎭',
    '🎨',
    '🎯',
    '🗝️',
    '⚡',
    '🔥',
    '💎',
    '🌈',
  ];

  @override
  void initState() {
    super.initState();
    _loadProfile();
    _setupAutoSave(); // 🔄 Auto-Save Setup
    WidgetsBinding.instance.addPostFrameCallback((_) => _erstFragen());
  }

  /// Before the first profile: "Neu hier" or "Ich habe schon ein Konto".
  Future<void> _erstFragen() async {
    if (!await KontoWahl.offen(amStart: false) || !mounted) return;
    final neu = await Navigator.of(context).push<bool>(MaterialPageRoute(
      builder: (c) => KontoWahlScreen(
        amStart: false,
        onFertig: (neu) => Navigator.of(c).pop(neu),
      ),
    ));
    if (neu != true && mounted) Navigator.of(context).pop(false);
  }

  // 🔄 AUTO-SAVE SETUP
  void _setupAutoSave() {
    // Text-Felder mit Auto-Save verbinden (500ms Debounce)
    _usernameController.addListener(() {
      AutoSaveManager().scheduleSave(
        key: 'profile_${widget.world}_username_draft',
        data: {'username': _usernameController.text},
        boxName: 'profile_drafts',
        priority: SavePriority.medium,
      );
    });

    _bioController.addListener(() {
      AutoSaveManager().scheduleSave(
        key: 'profile_${widget.world}_bio_draft',
        data: {'bio': _bioController.text},
        boxName: 'profile_drafts',
        priority: SavePriority.low,
      );
    });

    if (widget.world == 'materie') {
      _nameController.addListener(() {
        AutoSaveManager().scheduleSave(
          key: 'profile_materie_name_draft',
          data: {'name': _nameController.text},
          boxName: 'profile_drafts',
          priority: SavePriority.low,
        );
      });
    } else {
      _firstNameController.addListener(() {
        AutoSaveManager().scheduleSave(
          key: 'profile_energie_firstname_draft',
          data: {'firstName': _firstNameController.text},
          boxName: 'profile_drafts',
          priority: SavePriority.low,
        );
      });
      _lastNameController.addListener(() {
        AutoSaveManager().scheduleSave(
          key: 'profile_energie_lastname_draft',
          data: {'lastName': _lastNameController.text},
          boxName: 'profile_drafts',
          priority: SavePriority.low,
        );
      });
      _birthPlaceController.addListener(() {
        AutoSaveManager().scheduleSave(
          key: 'profile_energie_birthplace_draft',
          data: {'birthPlace': _birthPlaceController.text},
          boxName: 'profile_drafts',
          priority: SavePriority.low,
        );
      });
    }
  }

  @override
  void dispose() {
    // 🔄 AUTO-SAVE: Flush pending saves before dispose
    AutoSaveManager().flushAll();

    _usernameDebounce?.cancel();
    _usernameController.dispose();
    _passwordController.dispose(); // ✅ NEU
    _nameController.dispose();
    _bioController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _birthFirstNameController.dispose();
    _birthMiddleNamesController.dispose();
    _birthLastNameController.dispose();
    _birthPlaceController.dispose();
    _birthTimeController.dispose();
    _birthDateController.dispose(); // ✅ NEU
    super.dispose();
  }

  // 🖼️ BILD-UPLOAD FUNKTIONEN
  Future<void> _pickImage(ImageSource source) async {
    if (kIsWeb) return;
    try {
      final pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        // Keep the previous (remote) avatar URL until the upload succeeds;
        // the picked file is only used as a local preview.
        setState(() {
          _selectedImageFile = File(pickedFile.path);
        });

        if (kDebugMode) {
          debugPrint('✅ Bild ausgewählt: ${pickedFile.path}');
        }

        // 🚀 SOFORT HOCHLADEN zu Cloudflare
        await _uploadImageToCloudflare(pickedFile);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Bild-Auswahl Fehler: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text('Fehler beim Laden des Bildes. Bitte erneut versuchen.'),
            backgroundColor: meldungFehler,
          ),
        );
      }
    }
  }

  Future<void> _uploadImageToCloudflare(XFile imageFile) async {
    try {
      final uploadService = ImageUploadService();

      // Upload mit User-ID
      final userId = _usernameController.text.trim().isEmpty
          ? 'user_${DateTime.now().millisecondsSinceEpoch}'
          : _usernameController.text.trim();

      final imageUrl = await uploadService.uploadProfileImage(
        imageFile: imageFile,
        userId: userId,
        profileType: widget.world,
      );

      if (!mounted) return;
      setState(() {
        _avatarUrl = imageUrl; // CDN URL setzen
        _hasUnsavedChanges = true;
      });

      if (kDebugMode) {
        debugPrint('✅ Bild hochgeladen: $imageUrl');
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profilbild hochgeladen!'),
            backgroundColor: meldungErfolg,
          ),
        );
      }
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Upload Fehler: $e');
      if (mounted) {
        // Drop the local preview; the previous avatar URL stays unchanged.
        setState(() {
          _selectedImageFile = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Profilbild konnte nicht hochgeladen werden: ${wbErrorText(e)}\nDein bisheriges Bild bleibt erhalten.'),
            backgroundColor: meldungFehler,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: WBBoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF1E1E1E)
              : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: WBBoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.blue),
                title: const Text('Aus Galerie wählen'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
              if (!kIsWeb) // Kamera nur auf Mobile
                ListTile(
                  leading: const Icon(Icons.camera_alt, color: Colors.green),
                  title: const Text('Foto aufnehmen'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera);
                  },
                ),
              if (_avatarUrl != null || _selectedEmoji != null)
                ListTile(
                  leading: const Icon(Icons.delete, color: Colors.red),
                  title: const Text('Profilbild entfernen'),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() {
                      _avatarUrl = null;
                      _selectedImageFile = null;
                      _selectedEmoji = null;
                      _hasUnsavedChanges = true;
                    });
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  /// The two team accounts prove themselves with a password on every save.
  static bool _isTeamAccount(String name) => const {
        'weltenbibliothek',
        'weltenbibliothekedit',
      }.contains(name.trim().toLowerCase());

  bool get _isMainName =>
      _usernameController.text.trim().toLowerCase() == 'weltenbibliothek';

  /// This phone is signed in to the main account: no password needed.
  bool _mainConnected = false;

  Future<void> _checkMainConnected() async {
    if (!_isTeamAccount(_usernameController.text)) return;
    final own = await UsernameAvailabilityService.instance.ownChosenName();
    if (!mounted || own?.trim().toLowerCase() != 'weltenbibliothek') return;
    setState(() => _mainConnected = true);
  }

  /// A team account exists only with the answer of the server: without it
  /// nothing is stored, so nobody believes it worked. True when handled.
  Future<bool> _teamNeedsServer(String name) async {
    if (!_isTeamAccount(name) || ProfileSyncService.lastSaveReached) {
      return false;
    }
    if (!mounted) return true;
    await showDialog<void>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        title: const Text('Nicht gespeichert'),
        content: Text(ProfileSyncService.lastSaveText ??
            'Der Server hat gerade nicht geantwortet. Prüf bitte dein '
                'Internet und speichere dann noch einmal.'),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Verstanden'),
          ),
        ],
      ),
    );
    return true;
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);

    try {
      final storage = StorageService();
      await storage.init();

      if (widget.world == 'materie') {
        final profile = storage.getMaterieProfile();
        _materieProfile = profile;
        if (profile != null) {
          _usernameController.text = profile.username;
          _isWeltenbibliothek = _isTeamAccount(profile.username);
          _nameController.text = profile.name ?? '';
          _bioController.text = profile.bio ?? '';
          _selectedEmoji = profile.avatarEmoji;
          _avatarUrl = profile.avatarUrl;
          unawaited(_checkStoredName(profile.username));
        }
      } else {
        // energie, vorhang, ursprung all use the unified EnergieProfile (birth data)
        final profile = storage.getEnergieProfile();
        _energieProfile = profile;
        if (profile != null) {
          _usernameController.text = profile.username;
          _firstNameController.text = profile.firstName;
          _lastNameController.text = profile.lastName;
          _birthFirstNameController.text = profile.birthFirstName ?? '';
          _birthMiddleNamesController.text = profile.birthMiddleNames ?? '';
          _birthLastNameController.text = profile.birthLastName ?? '';
          _birthPlaceController.text = profile.birthPlace;
          final birthTime = profile.birthTime ?? '';
          _birthTimeController.text = parseBirthTime(birthTime) ?? birthTime;
          // Without a stored date the field stays empty, not "today".
          if (profile.birthDateKnown) {
            _selectedBirthDate = profile.birthDate;
            _birthDateController.text =
                DateFormat('dd.MM.yyyy').format(profile.birthDate);
          }
          _bioController.text = profile.bio ?? '';
          _selectedEmoji = profile.avatarEmoji;
          _avatarUrl = profile.avatarUrl;
          // ✨ v93: Spirit-Tools-Extras laden
          _birthLatitude = profile.birthLatitude;
          _birthLongitude = profile.birthLongitude;
          _timezoneOffsetHours = profile.timezoneOffsetHours;
          _birthTimeUnknown = profile.birthTimeUnknown;
          _gender = profile.gender;
          // ✨ v92: Username-Immutability-Tracking
          _originalUsername =
              profile.username.isEmpty ? null : profile.username;
          // The name is locked then, so typing it never shows the field.
          _isWeltenbibliothek = _isTeamAccount(profile.username);
          _userIsRootAdmin = profile.isRootAdmin();
          // Check for pending change request (async, fire-and-forget)
          if (_originalUsername != null && profile.userId != null) {
            _loadPendingUsernameRequest(profile.userId!);
          }
          unawaited(_checkStoredName(profile.username));
        }
      }
      unawaited(_checkMainConnected());
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Fehler beim Laden des Profils: $e');
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  /// v92: Check ob ein pending Username-Change-Request fuer diesen User
  /// existiert. Wird beim Profile-Load gerufen damit UI das Feld als
  /// "Antrag laeuft" markieren kann.
  Future<void> _loadPendingUsernameRequest(String userId) async {
    try {
      final res = await http
          .get(
            Uri.parse(
                '${ApiConfig.workerUrl}/api/profile/my-username-request?userId=$userId'),
            headers: await identityHeaders(),
          )
          .timeout(const Duration(seconds: 6));
      if (res.statusCode != 200 || !mounted) return;
      final data = jsonDecode(res.body) as Map<String, dynamic>? ?? {};
      final req = data['request'];
      if (req is Map) {
        setState(() {
          _pendingUsernameRequest = true;
          _pendingRequestedUsername = req['requested_username'] as String?;
        });
      }
    } catch (_) {/* non-fatal */}
  }

  /// v92: Bottom-Sheet Dialog wo der User einen Username-Wechsel beantragt.
  Future<void> _openUsernameChangeRequestDialog() async {
    if (_originalUsername == null) return;
    final userId = _energieProfile?.userId ?? _materieProfile?.userId;
    if (userId == null || userId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Erst Profil speichern, dann Antrag stellen.'),
      ));
      return;
    }

    final newNameCtrl = TextEditingController();
    final reasonCtrl = TextEditingController();
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0D0B0A),
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Neuen Benutzernamen beantragen',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(
            'Aktuell: @$_originalUsername\n\n'
            'Dein Benutzername steht nach dem Anlegen fest. '
            'Ein Admin entscheidet über deinen Wunschnamen.',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 14,
                height: 1.4),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: newNameCtrl,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: 'Wunsch-Username',
              labelStyle: const TextStyle(color: Colors.white70),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.05),
              border: WBInsetBorder(borderRadius: BorderRadius.circular(10)),
              helperText: '3-32 Zeichen, nur a-z A-Z 0-9 . _ -',
              helperStyle: const TextStyle(color: Colors.white60, fontSize: 14),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: reasonCtrl,
            maxLines: 3,
            maxLength: 500,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: 'Begründung (optional)',
              labelStyle: const TextStyle(color: Colors.white70),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.05),
              border: WBInsetBorder(borderRadius: BorderRadius.circular(10)),
              counterStyle:
                  const TextStyle(color: Colors.white60, fontSize: 12),
            ),
          ),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Abbrechen',
                    style: TextStyle(color: Colors.white70)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pop(ctx, true),
                icon: const Icon(Icons.send, size: 16),
                label: const Text('Antrag senden'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7C4DFF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ]),
        ]),
      ),
    );

    if (result != true) return;
    final requested = newNameCtrl.text.trim();
    if (requested.isEmpty || requested == _originalUsername) return;
    try {
      final res = await http
          .post(
            Uri.parse(
                '${ApiConfig.workerUrl}/api/profile/username-change-request'),
            headers: {
              'Content-Type': 'application/json',
              ...await identityHeaders(),
            },
            body: jsonEncode({
              'userId': userId,
              'requested_username': requested,
              'reason': reasonCtrl.text.trim(),
            }),
          )
          .timeout(const Duration(seconds: 10));
      if (!mounted) return;
      final data = jsonDecode(res.body) as Map<String, dynamic>? ?? {};
      if (res.statusCode == 200 && data['success'] == true) {
        setState(() {
          _pendingUsernameRequest = data['direct'] != true;
          _pendingRequestedUsername = requested;
          if (data['direct'] == true) {
            // Root-Admin: sofort uebernommen
            _originalUsername = requested;
            _usernameController.text = requested;
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(data['message']?.toString() ?? 'Antrag eingereicht'),
          backgroundColor: const Color(0xFF22BAAC),
        ));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(data['error']?.toString() ?? 'Antrag fehlgeschlagen'),
          backgroundColor: meldungFehler,
        ));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Netzwerk-Fehler. Bitte erneut versuchen.'),
        backgroundColor: meldungFehler,
      ));
    }
  }

  double? _inferBirthOffset() {
    final date = _selectedBirthDate;
    if (date == null) return null;
    final time = _birthTimeUnknown
        ? const <String>[]
        : _birthTimeController.text.trim().split(':');
    final hour = time.length >= 2 ? int.tryParse(time[0]) : null;
    final minute = time.length >= 2 ? int.tryParse(time[1]) : null;
    return TimezoneHelper.inferOffsetHours(
      latitude: _birthLatitude,
      longitude: _birthLongitude,
      birthDate: DateTime(
        date.year,
        date.month,
        date.day,
        hour ?? 12,
        minute ?? 0,
      ),
    );
  }

  Future<void> _saveProfile() async {
    // The place field hands over typed text (and drops the coordinates of the
    // old place) only when it loses the focus.
    FocusManager.instance.primaryFocus?.unfocus();
    await Future<void>.delayed(Duration.zero);
    if (!mounted || !_formKey.currentState!.validate()) return;
    final birthTime = parseBirthTime(_birthTimeController.text);
    if (birthTime != null) _birthTimeController.text = birthTime;

    // Pre-Save: finaler Username-Verfügbarkeits-Check (auch wenn User
    // schnell auf Speichern klickt während Live-Check noch lief).
    final desiredUsername = _usernameController.text.trim();
    final wasUsernameChanged = desiredUsername != (_ownStoredName ?? '');
    if (wasUsernameChanged) {
      setState(() => _isSaving = true);
      final result = await UsernameAvailabilityService.instance.check(
        desiredUsername,
        currentUsername: _ownStoredName,
      );
      if (!mounted) return;
      if (result.status == UsernameStatus.taken) {
        setState(() {
          _isSaving = false;
          _usernameCheck = result;
        });
        await _showNameTaken(desiredUsername);
        return;
      }
      if (result.status == UsernameStatus.invalidFormat) {
        setState(() {
          _isSaving = false;
          _usernameCheck = result;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${result.message}'),
            backgroundColor: meldungHinweis,
          ),
        );
        return;
      }
      // Bei checkFailed lassen wir durch — Insert-Conflict fängt es ggf. ab
      if (_ownStoredName == null &&
          !await _confirmDespiteClaim(desiredUsername)) {
        if (mounted) setState(() => _isSaving = false);
        return;
      }
      if (!mounted) return;
    }

    setState(() => _isSaving = true);

    // 🔥 FIX: Track Admin-Status für Toast
    bool isAdmin = false;
    bool isRootAdmin = false;

    try {
      final storage = StorageService();
      final syncService = ProfileSyncService(); // 🆕 Cloud-Sync Service

      if (widget.world == 'materie') {
        // 🔥 FIX: Verwende saveMaterieProfileAndGetUpdated für vollständige Backend-Sync
        final password =
            _isWeltenbibliothek ? _passwordController.text.trim() : null;

        final profile = MaterieProfile(
          username: _usernameController.text.trim(),
          name: _nameController.text.trim().isEmpty
              ? null
              : _nameController.text.trim(),
          bio: _bioController.text.trim().isEmpty
              ? null
              : _bioController.text.trim(),
          avatarEmoji: _selectedEmoji,
          avatarUrl: remoteAvatarUrlOrNull(_avatarUrl),
        );

        // 🔥 FIX: Backend-Sync + Get Updated Profile (mit userId & role)
        final updatedProfile =
            await syncService.saveMaterieProfileAndGetUpdated(
          profile,
          password: password,
        );
        if (updatedProfile == null &&
            (await _showRefusal(desiredUsername) ||
                await _teamNeedsServer(desiredUsername))) {
          return;
        }

        if (updatedProfile != null) {
          // 💾 Vollständiges Profil lokal speichern (mit userId & role)
          await storage.saveMaterieProfile(updatedProfile, clearEmpty: true);
          // ✅ Sync in user_data Box (für AdminStateNotifier + Chat)
          await UnifiedStorageService().saveProfile('materie', {
            'username': updatedProfile.username,
            'role': updatedProfile.role ?? 'user',
            'avatar_emoji': updatedProfile.avatarEmoji,
            'avatar_url': updatedProfile.avatarUrl,
          });

          // ✅ Auth-Service aktualisieren für Inline-Tools
          await UserAuthService.setUsername(updatedProfile.username,
              world: 'materie');
          if (updatedProfile.userId != null) {
            await UserAuthService.setUserId(updatedProfile.userId!,
                world: 'materie');
          }

          // 🔥 Track Admin-Status für Toast
          isAdmin = updatedProfile.isAdmin();
          isRootAdmin = updatedProfile.isRootAdmin();

          if (kDebugMode) {
            debugPrint('✅ Materie-Profil gespeichert mit Backend-Daten:');
            debugPrint('   Username: ${updatedProfile.username}');
            debugPrint('   User ID: ${updatedProfile.userId}');
            debugPrint('   Role: ${updatedProfile.role}');
            debugPrint('   Is Admin: ${updatedProfile.isAdmin()}');
            debugPrint('   Is Root Admin: ${updatedProfile.isRootAdmin()}');
          }
        } else {
          // ✅ SECURITY FIX: Keine lokalen Admin-Rechte ohne Backend-Validierung
          // Speichere Profil NUR als normalen User
          await storage.saveMaterieProfile(profile, clearEmpty: true);
          // ✅ Sync in user_data Box auch für Offline-Fallback
          await UnifiedStorageService().saveProfile('materie', {
            'username': profile.username,
            'role': 'user',
            'avatar_emoji': profile.avatarEmoji,
            'avatar_url': profile.avatarUrl,
          });

          // ✅ Auth-Service aktualisieren (ohne Backend-User-ID)
          await UserAuthService.setUsername(profile.username, world: 'materie');

          if (kDebugMode) {
            debugPrint(
                '⚠️ Materie-Profil nur lokal gespeichert (Backend nicht erreichbar)');
            debugPrint('⚠️ Admin-Status erfordert Backend-Verbindung');
          }

          // Das alte Profil muss erst vom Team verknüpft werden. Sonst sagt
          // die Meldung unten, dass nur auf dem Handy gespeichert wurde.
          final notice = ProfileSyncService.lastSyncNotice;
          if (notice != null && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(notice),
                duration: const Duration(seconds: 6),
              ),
            );
          }
        }
      } else {
        // energie, vorhang, ursprung: all use the unified EnergieProfile (birth data)
        if (_selectedBirthDate == null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Bitte wähle ein Geburtsdatum'),
                backgroundColor: meldungHinweis,
              ),
            );
          }
          setState(() => _isSaving = false);
          return;
        }

        // 🔥 FIX: Verwende saveEnergieProfileAndGetUpdated für vollständige Backend-Sync
        final password =
            _isWeltenbibliothek ? _passwordController.text.trim() : null;

        final profile = EnergieProfile(
          username: _usernameController.text.trim(),
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          birthDate: _selectedBirthDate!,
          birthPlace: _birthPlaceController.text.trim(),
          birthTime: _birthTimeController.text.trim().isEmpty
              ? null
              : _birthTimeController.text.trim(),
          bio: _bioController.text.trim().isEmpty
              ? null
              : _bioController.text.trim(),
          avatarEmoji: _selectedEmoji,
          avatarUrl: remoteAvatarUrlOrNull(_avatarUrl),
          // ✨ v93: Spirit-Tools-Extras (Auto-Geocoding)
          birthLatitude: _birthLatitude,
          birthLongitude: _birthLongitude,
          // Passend zum Datum und zur Uhrzeit, auch wenn beides nach dem Ort
          // geändert wurde.
          timezoneOffsetHours: _inferBirthOffset() ?? _timezoneOffsetHours,
          birthTimeUnknown: _birthTimeUnknown,
          gender: _gender,
          // v94 -- Geburtsname (nur speichern wenn ausgefuellt)
          birthFirstName: _birthFirstNameController.text.trim().isEmpty
              ? null
              : _birthFirstNameController.text.trim(),
          birthMiddleNames: _birthMiddleNamesController.text.trim().isEmpty
              ? null
              : _birthMiddleNamesController.text.trim(),
          birthLastName: _birthLastNameController.text.trim().isEmpty
              ? null
              : _birthLastNameController.text.trim(),
        );

        // 🔥 FIX: Backend-Sync + Get Updated Profile (mit userId & role)
        final updatedProfile =
            await syncService.saveEnergieProfileAndGetUpdated(
          profile,
          password: password,
          clearEmpty: true,
        );
        if (updatedProfile == null &&
            (await _showRefusal(desiredUsername) ||
                await _teamNeedsServer(desiredUsername))) {
          return;
        }

        if (updatedProfile != null) {
          // 💾 Vollständiges Profil lokal speichern (mit userId & role)
          await storage.saveEnergieProfile(updatedProfile);
          // v95: UnifiedProfileService benachrichtigen + Activity loggen.
          await UnifiedProfileService.instance.save(updatedProfile);
          ActivityLogService.instance.logProfileEdit();
          // Cross-sync username to MaterieProfile (unified profile)
          final existingMat = storage.getMaterieProfile();
          final syncedMat = MaterieProfile(
            username: updatedProfile.username,
            name: existingMat?.name ?? updatedProfile.fullName,
            avatarUrl: updatedProfile.avatarUrl,
            bio: updatedProfile.bio,
            avatarEmoji: updatedProfile.avatarEmoji,
            userId: updatedProfile.userId,
            role: updatedProfile.role,
          );
          await storage.saveMaterieProfile(syncedMat);
          // ✅ Sync in user_data Box (für AdminStateNotifier + Chat)
          await UnifiedStorageService().saveProfile('energie', {
            'username': updatedProfile.username,
            'role': updatedProfile.role ?? 'user',
            'avatar_emoji': updatedProfile.avatarEmoji,
            'avatar_url': updatedProfile.avatarUrl,
          });

          // ✅ Auth-Service aktualisieren für Inline-Tools
          await UserAuthService.setUsername(updatedProfile.username,
              world: 'energie');
          await UserAuthService.setUsername(updatedProfile.username,
              world: 'materie');
          if (updatedProfile.userId != null) {
            await UserAuthService.setUserId(updatedProfile.userId!,
                world: 'energie');
            await UserAuthService.setUserId(updatedProfile.userId!,
                world: 'materie');
          }

          // 🔥 Track Admin-Status für Toast
          isAdmin = updatedProfile.isAdmin();
          isRootAdmin = updatedProfile.isRootAdmin();

          if (kDebugMode) {
            debugPrint('✅ Energie-Profil gespeichert mit Backend-Daten:');
            debugPrint('   Username: ${updatedProfile.username}');
            debugPrint('   User ID: ${updatedProfile.userId}');
            debugPrint('   Role: ${updatedProfile.role}');
            debugPrint('   Is Admin: ${updatedProfile.isAdmin()}');
            debugPrint('   Is Root Admin: ${updatedProfile.isRootAdmin()}');
          }
        } else {
          // ✅ SECURITY FIX: Keine lokalen Admin-Rechte ohne Backend-Validierung
          // Speichere Profil NUR als normalen User
          await storage.saveEnergieProfile(profile);
          // Cross-sync username to MaterieProfile (unified profile)
          final existingMat2 = storage.getMaterieProfile();
          await storage.saveMaterieProfile(MaterieProfile(
            username: profile.username,
            name: existingMat2?.name ?? profile.fullName,
            avatarUrl: profile.avatarUrl,
            bio: profile.bio,
            avatarEmoji: profile.avatarEmoji,
          ));
          // ✅ Sync in user_data Box auch für Offline-Fallback
          await UnifiedStorageService().saveProfile('energie', {
            'username': profile.username,
            'role': 'user',
            'avatar_emoji': profile.avatarEmoji,
            'avatar_url': profile.avatarUrl,
          });

          // ✅ Auth-Service aktualisieren (ohne Backend-User-ID)
          await UserAuthService.setUsername(profile.username, world: 'energie');
          await UserAuthService.setUsername(profile.username, world: 'materie');

          if (kDebugMode) {
            debugPrint(
                '⚠️ Energie-Profil nur lokal gespeichert (Backend nicht erreichbar)');
            debugPrint('⚠️ Admin-Status erfordert Backend-Verbindung');
          }

          // Das alte Profil muss erst vom Team verknüpft werden. Sonst sagt
          // die Meldung unten, dass nur auf dem Handy gespeichert wurde.
          final notice = ProfileSyncService.lastSyncNotice;
          if (notice != null && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(notice),
                duration: const Duration(seconds: 6),
              ),
            );
          }
        }
      }

      final reached = ProfileSyncService.lastSaveReached;
      if (reached) {
        await ProfileSyncService.clearClaim();
        // The saved things may move along with the account now.
        MitnahmeSignal.melde();
      } else if (widget.world == 'materie' &&
          ProfileSyncService.lastSyncNotice == null) {
        await ProfileSyncService.merkeMaterieWartet();
      }

      if (mounted) {
        // 🔥 FIX: Rolle-basierter Toast
        String message;
        Color backgroundColor;

        if (!reached) {
          message = 'Auf diesem Handy gespeichert. In dein Konto kommt es, '
              'sobald du die App mit Internet öffnest.';
          backgroundColor = meldungHinweis;
        } else if (isRootAdmin) {
          message = '👑 Root-Admin aktiviert!';
          backgroundColor = const Color(0xFFFF6B00); // Orange
        } else if (isAdmin) {
          message = '⭐ Admin aktiviert!';
          backgroundColor = const Color(0xFFFF6B00); // Orange
        } else {
          message = '✅ Profil gespeichert!';
          backgroundColor = Colors.green;
        }

        if (reached || ProfileSyncService.lastSyncNotice == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: backgroundColor,
            ),
          );
        }

        // 🌍 Spirit-Daten weltübergreifend in Supabase profiles speichern
        if (_selectedBirthDate != null ||
            _birthPlaceController.text.isNotEmpty ||
            _birthTimeController.text.isNotEmpty) {
          final fullName = widget.world == 'energie'
              ? '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}'
                  .trim()
              : _nameController.text.trim();
          unawaited(SpiritProfileService.instance.save(
            fullName: fullName.isNotEmpty ? fullName : null,
            birthDate: _selectedBirthDate,
            birthTime: _birthTimeController.text.trim().isNotEmpty
                ? _birthTimeController.text.trim()
                : null,
            birthPlace: _birthPlaceController.text.trim().isNotEmpty
                ? _birthPlaceController.text.trim()
                : null,
          ));
        }

        // 🆕 RIVERPOD: Admin-State aktualisieren nach Profil-Speicherung
        ref.read(adminStateProvider(widget.world).notifier).refresh();

        // 🔄 AUTO-SAVE: Clear drafts after successful save
        AutoSaveManager().clearSavesForPrefix('profile_${widget.world}_');

        // PopScope: Dirty-Flag zurücksetzen damit Back-Navigation ohne Warnung geht
        if (mounted) {
          setState(() => _hasUnsavedChanges = false);
        }

        if (kDebugMode) {
          debugPrint('🔄 Admin-State für "${widget.world}" wurde refreshed');
          debugPrint('🗑️ Auto-Save drafts cleared for ${widget.world}');
        }

        Navigator.pop(context, true);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Fehler beim Speichern: $e');
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Etwas ist schiefgelaufen. Bitte erneut versuchen.'),
            backgroundColor: meldungFehler,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // Berechnet die Felder die für den Completeness-Banner zählen.
  // Materie hat weniger Pflichtfelder als Energie (Geburtsdaten für die
  // Spirit-Tools).
  List<ProfileField> _completenessFields() {
    final hasAvatar = (_avatarUrl != null && _avatarUrl!.isNotEmpty) ||
        (_selectedEmoji != null && _selectedEmoji!.isNotEmpty);
    final fields = <ProfileField>[
      ProfileField(
        key: 'username',
        label: 'Benutzername',
        filled: _usernameController.text.trim().isNotEmpty,
      ),
      ProfileField(key: 'avatar', label: 'Avatar', filled: hasAvatar),
      ProfileField(
        key: 'bio',
        label: 'Bio',
        filled: _bioController.text.trim().isNotEmpty,
      ),
    ];
    if (widget.world == 'materie') {
      fields.add(ProfileField(
        key: 'name',
        label: 'Name',
        filled: _nameController.text.trim().isNotEmpty,
      ));
    } else {
      fields.addAll([
        ProfileField(
          key: 'firstName',
          label: 'Vorname',
          filled: _firstNameController.text.trim().isNotEmpty,
        ),
        ProfileField(
          key: 'lastName',
          label: 'Nachname',
          filled: _lastNameController.text.trim().isNotEmpty,
        ),
        ProfileField(
          key: 'birthDate',
          label: 'Geburtsdatum',
          filled: _selectedBirthDate != null,
        ),
        ProfileField(
          key: 'birthPlace',
          label: 'Geburtsort',
          filled: _birthPlaceController.text.trim().isNotEmpty,
        ),
      ]);
    }
    return fields;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final worldColor = widget.world == 'materie'
        ? const Color(0xFF0086FC)
        : const Color(0xFF895AD9);

    return PopScope(
      canPop: !_hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldPop = await _confirmDiscardChanges();
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: WBScaffold(
        backgroundColor: const Color(0xFF0A0A0A),
        appBar: WBGlassAppBar(
          world: WBWorld.neutral,
          title:
              '${widget.world == 'materie' ? 'Materie' : 'Energie'}-Profil bearbeiten',
        ),
        // ⛔ Speichern-FAB entfernt — der ElevatedButton "Profil speichern"
        // unten im Form reicht (User-Wunsch: nur EIN Save-Button).
        body: _isLoading
            ? const WBLoading()
            : ResponsiveWebContainer(
                variant: WebContainerVariant.compact,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    onChanged: () {
                      if (!_hasUnsavedChanges) {
                        setState(() => _hasUnsavedChanges = true);
                      }
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Gamification: Fortschritts-Banner motiviert User
                        // die fehlenden Felder zu füllen.
                        ProfileCompletenessBar(
                          accent: worldColor,
                          fields: _completenessFields(),
                        ),
                        // Live-Preview: so sieht das Profil im Chat aus
                        ProfileChatPreview(
                          avatarUrl: _avatarUrl,
                          avatarEmoji: _selectedEmoji,
                          username: _usernameController.text,
                          displayName: widget.world == 'materie'
                              ? _nameController.text
                              : '${_firstNameController.text} ${_lastNameController.text}'
                                  .trim(),
                          accent: worldColor,
                        ),
                        // Avatar-Bereich
                        Center(
                          child: Column(
                            children: [
                              Container(
                                width: 120,
                                height: 120,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: [
                                      worldColor,
                                      worldColor.withValues(alpha: 0.6),
                                    ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: worldColor.withValues(alpha: 0.5),
                                      blurRadius: 20,
                                      spreadRadius: 5,
                                    ),
                                  ],
                                ),
                                child: _selectedImageFile != null ||
                                        (_avatarUrl != null &&
                                            _avatarUrl!.startsWith('http'))
                                    ? ClipOval(
                                        child: _selectedImageFile != null &&
                                                !kIsWeb
                                            ? Image.file(
                                                _selectedImageFile! as dynamic,
                                                fit: BoxFit.cover,
                                                width: 120,
                                                height: 120,
                                              )
                                            : _avatarUrl != null
                                                ? Image.network(
                                                    _avatarUrl!,
                                                    fit: BoxFit.cover,
                                                    width: 120,
                                                    height: 120,
                                                    errorBuilder: (context,
                                                        error, stack) {
                                                      return Center(
                                                        child: WBEmojiIcon(
                                                            _selectedEmoji ??
                                                                '👤',
                                                            size: 60),
                                                      );
                                                    },
                                                  )
                                                : Center(
                                                    child: WBEmojiIcon(
                                                        _selectedEmoji ?? '👤',
                                                        size: 60),
                                                  ),
                                      )
                                    : Center(
                                        child: WBEmojiIcon(
                                            _selectedEmoji ?? '👤',
                                            size: 60),
                                      ),
                              ),

                              const SizedBox(height: 16),

                              // Profilbild Buttons
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  ElevatedButton.icon(
                                    onPressed: _showImageSourceDialog,
                                    icon: const Icon(Icons.photo_camera,
                                        size: 18),
                                    label: const Text('Bild'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: worldColor,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 12),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  ElevatedButton.icon(
                                    onPressed: _showEmojiPicker,
                                    icon: const Icon(Icons.emoji_emotions,
                                        size: 18),
                                    label: const Text('Emoji'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          worldColor.withValues(alpha: 0.8),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 12),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 32),

                        // ✨ v92: Username-Lock. Sobald _originalUsername gesetzt und
                        // User NICHT root_admin -> Feld readOnly + Antrag-Button.
                        // Root-Admin kann immer direkt aendern.
                        if (_originalUsername != null && !_userIsRootAdmin) ...[
                          // Read-only Anzeige
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: WBBoxDecoration(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.04)
                                  : Colors.grey.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.1)),
                            ),
                            child: Row(children: [
                              const Icon(Icons.lock_outline,
                                  color: Colors.white54, size: 18),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Benutzername (gesperrt)',
                                        style: TextStyle(
                                            color: Colors.white54,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500)),
                                    const SizedBox(height: 2),
                                    Text('@$_originalUsername',
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700)),
                                  ],
                                ),
                              ),
                            ]),
                          ),
                          const SizedBox(height: 8),
                          if (_pendingUsernameRequest) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: WBBoxDecoration(
                                color: const Color(0xFFFFA726)
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: const Color(0xFFFFA726)
                                        .withValues(alpha: 0.4)),
                              ),
                              child: Row(children: [
                                const Icon(Icons.hourglass_top,
                                    color: Color(0xFFFFA726), size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Antrag offen: @${_pendingRequestedUsername ?? ""} (wartet auf Admin)',
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 14),
                                  ),
                                ),
                              ]),
                            ),
                          ] else ...[
                            TextButton.icon(
                              onPressed: _openUsernameChangeRequestDialog,
                              icon: const Icon(Icons.edit_note, size: 18),
                              label: const Text(
                                  'Anderen Benutzernamen beantragen'),
                              style: TextButton.styleFrom(
                                foregroundColor: const Color(0xFF7C4DFF),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                              ),
                            ),
                          ],
                        ] else
                          // Normal-Fall: erstes Anlegen ODER Root-Admin -> editable
                          TextFormField(
                            controller: _usernameController,
                            decoration: InputDecoration(
                              labelText: _userIsRootAdmin
                                  ? 'Benutzername (Root-Admin: direkt änderbar)'
                                  : 'Benutzername (Chat-Name)',
                              hintText: 'Dein Chat-Name',
                              prefixIcon: const Icon(Icons.person),
                              suffixIcon: _buildUsernameStatusIcon(),
                              border: WBInsetBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: true,
                              fillColor: isDark
                                  ? Colors.white.withValues(alpha: 0.05)
                                  : Colors.white,
                              helperText: _buildUsernameHelperText(),
                              helperStyle: _buildUsernameHelperStyle(),
                              helperMaxLines: 2,
                            ),
                            onChanged: (value) {
                              setState(() {
                                _isWeltenbibliothek = _isTeamAccount(value);
                              });
                              _scheduleUsernameCheck(value);
                            },
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Benutzername ist erforderlich';
                              }
                              return null;
                            },
                          ),
                        // Vorschläge bei vergebenem Namen
                        if (_usernameCheck?.status == UsernameStatus.taken &&
                            _usernameCheck!.suggestions.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: _usernameCheck!.suggestions
                                .where((s) => s.length >= 3 && s.length <= 20)
                                .map((s) => ActionChip(
                                      label: Text(s),
                                      avatar: const Icon(Icons.auto_awesome,
                                          size: 14, color: Colors.amber),
                                      onPressed: () {
                                        _usernameController.text = s;
                                        _usernameController.selection =
                                            TextSelection.collapsed(
                                                offset: s.length);
                                        _scheduleUsernameCheck(s);
                                      },
                                    ))
                                .toList(),
                          ),
                        ],
                        if (_usernameCheck?.status == UsernameStatus.taken) ...[
                          const SizedBox(height: 8),
                          const Text(
                              'Gehört dieser Name dir? Zum Beispiel von einem '
                              'anderen Handy oder vor einer neuen Installation?'),
                          const SizedBox(height: 4),
                          OutlinedButton.icon(
                            onPressed: _claimAccount,
                            icon: const Icon(Icons.person_search_rounded),
                            label: const Text('Das ist mein Konto'),
                          ),
                        ],

                        // ✅ NEU: Root-Admin Passwortfeld (conditional)
                        if (_isWeltenbibliothek &&
                            _mainConnected &&
                            _isMainName) ...[
                          const SizedBox(height: 16),
                          const Row(
                            children: [
                              Icon(Icons.check_circle,
                                  color: Color(0xFF66BB6A)),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Dieses Handy ist mit dem Hauptkonto '
                                  'verbunden. Du brauchst kein Passwort.',
                                ),
                              ),
                            ],
                          ),
                        ] else if (_isWeltenbibliothek) ...[
                          const SizedBox(height: 16),
                          Container(
                            decoration: WBBoxDecoration(
                              color: Colors.amber.withValues(alpha: 0.1),
                              border: Border.all(color: Colors.amber, width: 2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.admin_panel_settings,
                                        color: Colors.amber),
                                    const SizedBox(width: 8),
                                    Text(
                                      _isMainName
                                          ? '👑 Root-Admin Zugriff'
                                          : '✏️ Content-Editor Zugriff',
                                      style: TextStyle(
                                        color: Colors.amber.shade700,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _passwordController,
                                  obscureText: true,
                                  decoration: InputDecoration(
                                    labelText:
                                        _isMainName
                                            ? '🔐 Root-Admin Passwort'
                                            : '🔐 Content-Editor Passwort',
                                    hintText: _isMainName
                                        ? 'Erforderlich für Root-Admin Rechte'
                                        : 'Erforderlich für Content-Editor Rechte',
                                    prefixIcon: const Icon(Icons.lock),
                                    border: WBInsetBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    filled: true,
                                    fillColor: isDark
                                        ? Colors.white.withValues(alpha: 0.05)
                                        : Colors.white,
                                  ),
                                  validator: (value) {
                                    if (_isWeltenbibliothek) {
                                      // Right or wrong is for the server to say.
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'Admin-Passwort erforderlich';
                                      }
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'ℹ️ Admin-Accounts benötigen ein Passwort:\n'
                                  '👑 "Weltenbibliothek" = Root-Admin (Vollzugriff)\n'
                                  '✏️ "Weltenbibliothekedit" = Content-Editor (nur Content)',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.white60,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 16),

                        // MATERIE-SPEZIFISCHE FELDER
                        if (widget.world == 'materie') ...[
                          TextFormField(
                            controller: _nameController,
                            decoration: InputDecoration(
                              labelText: 'Name (optional)',
                              hintText: 'Dein echter Name',
                              prefixIcon: const Icon(Icons.badge),
                              border: WBInsetBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: true,
                              fillColor: isDark
                                  ? Colors.white.withValues(alpha: 0.05)
                                  : Colors.white,
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],

                        // ENERGIE-SPEZIFISCHE FELDER
                        if (widget.world == 'energie') ...[
                          // Vorname
                          TextFormField(
                            controller: _firstNameController,
                            decoration: InputDecoration(
                              labelText: 'Vorname',
                              hintText: 'Dein Vorname',
                              prefixIcon: const Icon(Icons.person_outline),
                              border: WBInsetBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: true,
                              fillColor: isDark
                                  ? Colors.white.withValues(alpha: 0.05)
                                  : Colors.white,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Vorname ist erforderlich';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          // Nachname
                          TextFormField(
                            controller: _lastNameController,
                            decoration: InputDecoration(
                              labelText: 'Nachname',
                              hintText: 'Dein Nachname',
                              prefixIcon: const Icon(Icons.person_outline),
                              border: WBInsetBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: true,
                              fillColor: isDark
                                  ? Colors.white.withValues(alpha: 0.05)
                                  : Colors.white,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Nachname ist erforderlich';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          // ✨ v94 -- Geburtsname (optional, fuer Numerologie)
                          // Klappbares ExpansionTile, damit die normale UX
                          // nicht ueberladen wirkt. Erscheint NICHT als Pflicht.
                          Theme(
                            data: Theme.of(context).copyWith(
                              dividerColor: Colors.transparent,
                            ),
                            child: ExpansionTile(
                              tilePadding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              collapsedShape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              backgroundColor: const Color(0xFFEBBE3A)
                                  .withValues(alpha: 0.05),
                              collapsedBackgroundColor: isDark
                                  ? Colors.white.withValues(alpha: 0.03)
                                  : Colors.white,
                              iconColor: const Color(0xFFEBBE3A),
                              collapsedIconColor: const Color(0xFFEBBE3A)
                                  .withValues(alpha: 0.6),
                              title: const Text(
                                'Geburtsname (optional)',
                                style: TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w600),
                              ),
                              subtitle: const Padding(
                                padding: EdgeInsets.only(top: 2),
                                child: Text(
                                  'Falls sich dein Name seit Geburt geändert hat',
                                  style: TextStyle(fontSize: 14),
                                ),
                              ),
                              childrenPadding:
                                  const EdgeInsets.fromLTRB(8, 0, 8, 12),
                              children: [
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 4, vertical: 8),
                                  child: Text(
                                    'Trage hier deinen vollständigen Geburtsnamen ein '
                                    '(Heirat, Adoption etc.). Wir nutzen ihn für die '
                                    'Vergleichskarte im Numerologie-Screen.',
                                    style: TextStyle(fontSize: 14, height: 1.4),
                                  ),
                                ),
                                TextFormField(
                                  controller: _birthFirstNameController,
                                  decoration: InputDecoration(
                                    labelText: 'Geburts-Vorname',
                                    hintText: 'z.B. Maria',
                                    prefixIcon:
                                        const Icon(Icons.history_edu_outlined),
                                    border: WBInsetBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    filled: true,
                                    fillColor: isDark
                                        ? Colors.white.withValues(alpha: 0.05)
                                        : Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                TextFormField(
                                  controller: _birthMiddleNamesController,
                                  decoration: InputDecoration(
                                    labelText: 'Zweitnamen bei Geburt',
                                    hintText: 'z.B. Anna Theresia',
                                    prefixIcon:
                                        const Icon(Icons.notes_outlined),
                                    border: WBInsetBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    filled: true,
                                    fillColor: isDark
                                        ? Colors.white.withValues(alpha: 0.05)
                                        : Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                TextFormField(
                                  controller: _birthLastNameController,
                                  decoration: InputDecoration(
                                    labelText: 'Geburts-Nachname',
                                    hintText: 'z.B. Mädchenname',
                                    prefixIcon:
                                        const Icon(Icons.account_tree_outlined),
                                    border: WBInsetBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    filled: true,
                                    fillColor: isDark
                                        ? Colors.white.withValues(alpha: 0.05)
                                        : Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // ✅ Geburtsdatum - Manuelle Eingabe mit Punkten + Kalender-Icon
                          TextFormField(
                            controller: _birthDateController,
                            decoration: InputDecoration(
                              labelText: 'Geburtsdatum',
                              hintText: 'TT.MM.JJJJ (z.B. 15.03.1990)',
                              prefixIcon: const Icon(Icons.cake),
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.calendar_today),
                                onPressed: _selectBirthDate,
                                tooltip: 'Kalender öffnen',
                              ),
                              border: WBInsetBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: true,
                              fillColor: isDark
                                  ? Colors.white.withValues(alpha: 0.05)
                                  : Colors.white,
                            ),
                            keyboardType: TextInputType
                                .text, // ⌨️ Vollständige Text-Tastatur (nicht nur Zahlen)
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9.]')),
                              LengthLimitingTextInputFormatter(10),
                              _DateInputFormatter(), // ✅ Auto-format with dots
                            ],
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Bitte Geburtsdatum eingeben';
                              }
                              // Validate format DD.MM.YYYY
                              final dateRegex =
                                  RegExp(r'^\d{2}\.\d{2}\.\d{4}$');
                              if (!dateRegex.hasMatch(value)) {
                                return 'Format: TT.MM.JJJJ (z.B. 15.03.1990)';
                              }
                              // Parse and validate date
                              try {
                                final parts = value.split('.');
                                final year = int.parse(parts[2]);
                                final date = parseGermanDate(value);
                                if (date == null) {
                                  return 'Dieses Datum gibt es nicht (z.B. 31.02.). Bitte Tag und Monat prüfen.';
                                }
                                if (date.isAfter(DateTime.now())) {
                                  return 'Datum darf nicht in der Zukunft liegen';
                                }
                                if (year < 1900) {
                                  return 'Jahr muss nach 1900 liegen';
                                }
                                // Update _selectedBirthDate when valid
                                _selectedBirthDate = date;
                              } catch (e) {
                                return 'Ungültiges Datum';
                              }
                              return null;
                            },
                            onChanged: (value) {
                              // Try to parse date on each change
                              if (value.length == 10) {
                                try {
                                  _selectedBirthDate = parseGermanDate(value);
                                } catch (e) {
                                  _selectedBirthDate = null;
                                }
                              }
                            },
                          ),
                          const SizedBox(height: 16),

                          // ✨ v93: Geburtsort mit Auto-Geocoding (Stadt -> lat/lng/tz)
                          // User tippt nur Stadt-Name, wir holen Koordinaten + Timezone
                          // automatisch via OpenStreetMap Nominatim. Keine manuelle
                          // Eingabe von lat/lng/tz noetig.
                          BirthPlaceAutocomplete(
                            initialPlace: _birthPlaceController.text,
                            initialLatitude: _birthLatitude,
                            initialLongitude: _birthLongitude,
                            accentColor:
                                const Color(0xFF7C4DFF), // Energie Lila
                            label: 'Geburtsort',
                            hintText: 'Stadt, Land tippen...',
                            onSelected: (place, lat, lng) {
                              setState(() {
                                _birthPlaceController.text = place;
                                _birthLatitude = lat;
                                _birthLongitude = lng;
                                // Timezone auto-inferieren aus lat/lng + Geburtsdatum
                                if (lat != null && lng != null) {
                                  _timezoneOffsetHours =
                                      TimezoneHelper.inferOffsetHours(
                                    latitude: lat,
                                    longitude: lng,
                                    birthDate: _selectedBirthDate,
                                  );
                                } else {
                                  // User hat frei getippt - Koordinaten zuruecksetzen
                                  _timezoneOffsetHours = null;
                                }
                                _hasUnsavedChanges = true;
                              });
                            },
                          ),
                          if (_birthLatitude != null &&
                              _birthLongitude != null) ...[
                            const SizedBox(height: 6),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                'Koordinaten: ${_birthLatitude!.toStringAsFixed(4)}°, ${_birthLongitude!.toStringAsFixed(4)}°'
                                '${_timezoneOffsetHours != null ? "  ·  TZ ${TimezoneHelper.formatOffset(_timezoneOffsetHours!)}" : ""}',
                                style: TextStyle(
                                  color: const Color(0xFF7C4DFF)
                                      .withValues(alpha: 0.75),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),

                          // Geburtszeit (optional, oder explizit "unbekannt")
                          TextFormField(
                            controller: _birthTimeController,
                            enabled: !_birthTimeUnknown,
                            decoration: InputDecoration(
                              labelText: _birthTimeUnknown
                                  ? 'Geburtszeit (als unbekannt markiert)'
                                  : 'Geburtszeit (optional)',
                              hintText: 'HH:MM (z.B. 14:30)',
                              prefixIcon: const Icon(Icons.access_time),
                              border: WBInsetBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: true,
                              fillColor: isDark
                                  ? Colors.white.withValues(alpha: 0.05)
                                  : Colors.white,
                            ),
                            validator: (value) {
                              final text = value?.trim() ?? '';
                              if (_birthTimeUnknown || text.isEmpty) {
                                return null;
                              }
                              return parseBirthTime(text) == null
                                  ? 'Bitte so schreiben: 14:30'
                                  : null;
                            },
                          ),
                          // ✨ v93: birth_time_unknown Checkbox
                          CheckboxListTile(
                            value: _birthTimeUnknown,
                            onChanged: (v) => setState(() {
                              _birthTimeUnknown = v ?? false;
                              if (_birthTimeUnknown) {
                                _birthTimeController.clear();
                              }
                              _hasUnsavedChanges = true;
                            }),
                            title: const Text(
                              'Geburtszeit ist unbekannt',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 14),
                            ),
                            subtitle: Text(
                              'Spirit-Tools nehmen 12:00 lokal als Annahme - keine Aszendent-Berechnung',
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.6),
                                  fontSize: 14),
                            ),
                            controlAffinity: ListTileControlAffinity.leading,
                            contentPadding: EdgeInsets.zero,
                            activeColor: const Color(0xFF7C4DFF),
                          ),
                          const SizedBox(height: 16),

                          // ✨ v93: Geschlecht (optional, fuer gender-tuned Content)
                          DropdownButtonFormField<String?>(
                            value: _gender,
                            decoration: InputDecoration(
                              labelText: 'Geschlecht (optional)',
                              prefixIcon: const Icon(Icons.wc),
                              border: WBInsetBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: true,
                              fillColor: isDark
                                  ? Colors.white.withValues(alpha: 0.05)
                                  : Colors.white,
                            ),
                            items: const [
                              DropdownMenuItem(
                                  value: null, child: Text('Keine Angabe')),
                              DropdownMenuItem(
                                  value: 'female', child: Text('Weiblich')),
                              DropdownMenuItem(
                                  value: 'male', child: Text('Männlich')),
                              DropdownMenuItem(
                                  value: 'diverse', child: Text('Divers')),
                              DropdownMenuItem(
                                  value: 'prefer_not_say',
                                  child: Text('Möchte ich nicht angeben')),
                            ],
                            onChanged: (v) => setState(() {
                              _gender = v;
                              _hasUnsavedChanges = true;
                            }),
                          ),
                          const SizedBox(height: 16),
                        ],

                        // Bio (für beide Welten)
                        TextFormField(
                          controller: _bioController,
                          maxLines: 4,
                          maxLength: 200,
                          decoration: InputDecoration(
                            labelText: 'Bio (optional)',
                            hintText: 'Erzähl etwas über dich...',
                            prefixIcon: const Icon(Icons.description),
                            border: WBInsetBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: isDark
                                ? Colors.white.withValues(alpha: 0.05)
                                : Colors.white,
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Speichern-Button
                        ElevatedButton(
                          onPressed: _isSaving ? null : _saveProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: worldColor,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: WBSlabShape(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isSaving
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Profil speichern',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Future<void> _selectBirthDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedBirthDate ?? DateTime(1990, 1, 1),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: widget.world == 'materie'
                  ? const Color(0xFF0086FC)
                  : const Color(0xFF895AD9),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedBirthDate = picked;
        // ✅ Update controller when date is picked from calendar
        _birthDateController.text = DateFormat('dd.MM.yyyy').format(picked);
      });
    }
  }

  void _showEmojiPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: WBBoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF1A1A1A)
              : Colors.white,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(20),
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: WBBoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Wähle deinen Avatar',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 6,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                  ),
                  itemCount: _emojiOptions.length,
                  itemBuilder: (context, index) {
                    final emoji = _emojiOptions[index];
                    final isSelected = emoji == _selectedEmoji;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedEmoji = emoji;
                          _hasUnsavedChanges = true;
                        });
                        Navigator.pop(context);
                      },
                      child: Container(
                        decoration: WBBoxDecoration(
                          color: isSelected
                              ? (widget.world == 'materie'
                                      ? const Color(0xFF0086FC)
                                      : const Color(0xFF895AD9))
                                  .withValues(alpha: 0.2)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? (widget.world == 'materie'
                                    ? const Color(0xFF0086FC)
                                    : const Color(0xFF895AD9))
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: WBEmojiIcon(emoji, size: 32),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

/// ✅ Custom Date Input Formatter
/// Erlaubt manuelle Eingabe mit Punkten (z.B. 15.03.1990)
/// Auto-formatiert während der Eingabe
class _DateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;

    // Nur Zahlen und Punkte erlauben
    if (text.isNotEmpty && !RegExp(r'^[0-9.]*$').hasMatch(text)) {
      return oldValue;
    }

    // Auto-insert dots at positions 2 and 5 (after DD and MM)
    String formatted = text.replaceAll('.', ''); // Remove existing dots

    if (formatted.length > 2) {
      formatted = '${formatted.substring(0, 2)}.${formatted.substring(2)}';
    }
    if (formatted.length > 5) {
      formatted = '${formatted.substring(0, 5)}.${formatted.substring(5)}';
    }

    // Limit to 10 characters (DD.MM.YYYY)
    if (formatted.length > 10) {
      formatted = formatted.substring(0, 10);
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
