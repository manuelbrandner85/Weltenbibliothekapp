// What was written without internet and has not been sent yet: chat messages
// of the offline queue and the own profile. One place, so that the strip at
// the top and the page behind it always say the same.

import 'dart:async';

import 'package:flutter/foundation.dart';

import 'connectivity_helper.dart';
import 'offline_sync_service.dart';
import 'profile_sync_service.dart';
import 'storage_service.dart';

class SendeStatus extends ChangeNotifier {
  SendeStatus._();
  static final SendeStatus instance = SendeStatus._();

  final _warteschlange = OfflineSyncService();
  StreamSubscription<bool>? _netz;
  int _warten = 0;
  int _fehler = 0;

  /// Waits for the internet.
  int get warten => _warten;

  /// Was given up and needs a decision.
  int get fehler => _fehler;

  /// Called once after the start of the app.
  void starte() {
    if (_netz != null) return;
    _warteschlange.addListener(_rechne);
    ProfileSyncService.wartet.addListener(_rechne);
    unawaited(ProfileSyncService.ladeWartet());
    var vorher = true;
    _netz = ConnectivityHelper.onlineChanges().listen((da) {
      if (da && !vorher) unawaited(sendeProfil());
      vorher = da;
    }, onError: (Object _) {});
    _rechne();
  }

  void _rechne() {
    final profil = ProfileSyncService.wartet.value;
    _setze(
        _warteschlange.pendingActionsCount + (profil == '' ? 1 : 0),
        _warteschlange.failedActionsCount +
            (profil != null && profil.isNotEmpty ? 1 : 0));
  }

  void _setze(int warten, int fehler) {
    if (warten == _warten && fehler == _fehler) return;
    _warten = warten;
    _fehler = fehler;
    notifyListeners();
  }

  /// Sends the profile that is only on this phone. The answer arrives in
  /// [ProfileSyncService.wartet].
  Future<void> sendeProfil() async {
    if (ProfileSyncService.wartet.value == null) return;
    final s = StorageService();
    final energie = s.getEnergieProfile();
    if (energie != null) await ProfileSyncService().saveEnergieProfile(energie);
    final materie = s.getMaterieProfile();
    if (materie != null) await ProfileSyncService().saveMaterieProfile(materie);
  }

  Future<void> sendeAlles() async {
    await sendeProfil();
    await _warteschlange.syncPendingActions();
  }

  @visibleForTesting
  void zeige({int warten = 0, int fehler = 0}) => _setze(warten, fehler);
}

/// "Eine Sache wartet auf Internet", for the strip at the top.
String wartetText(int n) => n == 1
    ? 'Etwas von dir wartet auf Internet'
    : '$n Sachen von dir warten auf Internet';

String fehlerText(int n) => n == 1
    ? 'Etwas von dir wurde nicht gesendet'
    : '$n Sachen von dir wurden nicht gesendet';
