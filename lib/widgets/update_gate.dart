// 🟢 UPDATE GATE – Steuert In-App-Update-Flow
//
// Wird als Wrapper um das Root-Widget der App verwendet (siehe main.dart).
// Prüft bei App-Start und beim Wechsel in den Foreground:
//   1. Release-Update (Supabase app_config) → Fullscreen ReleaseUpdateScreen
//   2. Shorebird-Patch bereits bereit        → PatchReadyDialog
//   3. Trigger neuen Patch-Download → Stream benachrichtigt uns automatisch
//
// Der Patch-Ready-Dialog wird stream-basiert gezeigt: UpdateService feuert
// ein Event sobald ein Patch erfolgreich heruntergeladen wurde — damit
// sehen User den Dialog auch während einer laufenden Session.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../screens/release_update_screen.dart';
import '../services/live_audio_state.dart';
import '../services/patch_restart_reminder.dart';
import '../services/update_confirmation_service.dart';
import '../services/update_report_service.dart';
import '../services/update_service.dart';
import '../services/update_status_service.dart';
import 'patch_download_indicator.dart';
import 'patch_ready_dialog.dart';
import 'update_success_banner.dart';

class UpdateGate extends StatefulWidget {
  final Widget child;
  const UpdateGate({super.key, required this.child});

  @override
  State<UpdateGate> createState() => _UpdateGateState();
}

class _UpdateGateState extends State<UpdateGate> with WidgetsBindingObserver {
  bool _releaseGateOpen = false;
  bool _patchDialogShown = false;
  Timer? _periodicTimer;
  StreamSubscription<PatchCheckResult>? _patchSub;
  UpdateConfirmationResult? _confirmationResult;
  Timer? _callWait;
  Timer? _reminderTimer;

  /// Runs [action] once no live room or call is active any more. Update
  /// screens and the restart prompt never interrupt a running live session.
  void _afterCall(VoidCallback action) {
    _callWait?.cancel();
    _callWait = Timer.periodic(const Duration(seconds: 15), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (!LiveAudioState.active) {
        timer.cancel();
        _callWait = null;
        action();
      }
    });
  }

  @override
  void initState() {
    super.initState();
    // Auf Web: keine Update-Checks (Shorebird/OTA nur auf Mobile)
    if (kIsWeb) return;
    WidgetsBinding.instance.addObserver(this);

    // Stream-Listener: sobald ein Patch heruntergeladen ist, zeigt der
    // UpdateService ein Event hier. Der Dialog erscheint dann sofort.
    _patchSub = UpdateService.instance.onPatchReady.listen((result) {
      UpdateStatusService.instance.send(result);
      if (!mounted || _patchDialogShown) return;
      _showPatchDialog(result);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // A reminder from the last session is over: the patch is active now.
      await PatchRestartReminder.instance.clear();
      await _checkUpdateConfirmation();
      _runChecks();
    });

    // Alle 3 Minuten prüfen ob ein Patch inzwischen heruntergeladen wurde
    // (Fallback falls der Stream aus irgendeinem Grund nichts liefert).
    _periodicTimer = Timer.periodic(const Duration(minutes: 3), (_) {
      if (mounted && !_patchDialogShown) _checkPatchReady();
    });
  }

  @override
  void dispose() {
    if (!kIsWeb) {
      _periodicTimer?.cancel();
      _patchSub?.cancel();
      _callWait?.cancel();
      _reminderTimer?.cancel();
      WidgetsBinding.instance.removeObserver(this);
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _runChecks();
    }
  }

  Future<void> _checkUpdateConfirmation() async {
    // Confirms an APK update after the new version started (anonymous).
    UpdateReportService.instance.confirmAfterStart();
    final result = await UpdateConfirmationService.instance.checkAndConfirm();
    if (!mounted || !result.wasUpdated) return;
    setState(() => _confirmationResult = result);
  }

  Future<void> _checkPatchReady() async {
    if (!mounted || _patchDialogShown) return;
    final result = await UpdateService.instance.checkPatchReady();
    UpdateStatusService.instance.send(result);
    if (mounted && result.patchReady && !_patchDialogShown) {
      _showPatchDialog(result);
    }
  }

  Future<void> _showPatchDialog(PatchCheckResult result) async {
    if (LiveAudioState.active) {
      _afterCall(() {
        if (mounted && !_patchDialogShown) _showPatchDialog(result);
      });
      return;
    }
    // The user chose a later restart time: wait for it.
    if (_patchDialogShown) return;
    // Taken at once, so two checks at the same moment show one dialog.
    _patchDialogShown = true;
    final now = DateTime.now();
    final reminder = await PatchRestartReminder.instance.load();
    if (!mounted) return;
    if (!reminder.mayShow(now)) {
      _patchDialogShown = reminder.nextStart;
      _planReminder(reminder.waitFrom(now), result);
      return;
    }
    final choice = await PatchReadyDialog.show(context, result);
    if (!mounted || choice == null) return;
    final due =
        await PatchRestartReminder.instance.choose(choice, DateTime.now());
    if (due == null) return; // next start: no reminder in this session
    _patchDialogShown = false;
    _planReminder(due.difference(DateTime.now()), result);
  }

  /// Shows the restart dialog again after [wait]. Coming back to the app
  /// (resume) also checks it, so a sleeping timer does not matter.
  void _planReminder(Duration? wait, PatchCheckResult result) {
    _reminderTimer?.cancel();
    if (wait == null) return;
    _reminderTimer = Timer(wait + const Duration(seconds: 1), () {
      if (mounted && !_patchDialogShown) _showPatchDialog(result);
    });
  }

  Future<void> _runChecks() async {
    if (!mounted) return;
    if (LiveAudioState.active) {
      _afterCall(_runChecks);
      return;
    }

    // 1) Release-Update? (Supabase app_config vs. APP_VERSION)
    //    Debug-Builds (APP_VERSION='0.0.0') werden im Service abgefangen.
    if (!_releaseGateOpen) {
      final result = await UpdateService.instance.checkReleaseUpdate();
      if (!mounted) return;
      if (result.releaseUpdateAvailable) {
        _releaseGateOpen = true;
        await Navigator.of(context, rootNavigator: true).push(
          PageRouteBuilder(
            opaque: true,
            fullscreenDialog: true,
            barrierDismissible: false,
            transitionDuration: const Duration(milliseconds: 280),
            pageBuilder: (_, __, ___) => ReleaseUpdateScreen(info: result),
            transitionsBuilder: (_, anim, __, child) =>
                FadeTransition(opacity: anim, child: child),
          ),
        );
        _releaseGateOpen = false;
      }
    }

    // 2) Patch bereits heruntergeladen?
    await _checkPatchReady();
    if (_patchDialogShown) return;

    // 3) Patch-Download anstoßen — Stream-Listener kümmert sich um den Dialog.
    UpdateService.instance.checkAndDownloadPatch().catchError((Object e) {
      if (kDebugMode) debugPrint('⚠️ [UpdateGate] patch download error: $e');
    });
  }

  @override
  Widget build(BuildContext context) {
    // Auf Web: direkt das Kind rendern ohne Update-Overlay
    if (kIsWeb) return widget.child;

    return Stack(
      children: [
        widget.child,
        const PatchDownloadIndicator(),
        if (_confirmationResult != null)
          UpdateSuccessBanner(result: _confirmationResult!),
      ],
    );
  }
}
