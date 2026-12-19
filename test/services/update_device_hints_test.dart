import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/update_device_hints.dart';

void main() {
  const mb = 1024 * 1024;

  test('permission path depends on the manufacturer', () {
    expect(UpdateDeviceHints.permissionPath('samsung'),
        contains('Apps › Weltenbibliothek'));
    expect(
        UpdateDeviceHints.permissionPath('Xiaomi'), contains('Berechtigungen'));
    expect(UpdateDeviceHints.permissionPath('HUAWEI'),
        contains('Spezieller Zugriff'));
    // Unknown or missing (old app version): the plain Android path.
    expect(UpdateDeviceHints.permissionPath(null),
        contains('Spezieller App-Zugriff'));
    expect(UpdateDeviceHints.permissionPath('Google'),
        UpdateDeviceHints.permissionPath(''));
    expect(UpdateDeviceHints.manufacturerNote('Redmi'), isNotNull);
    expect(UpdateDeviceHints.manufacturerNote('Google'), isNull);
  });

  test('storage warning only when it really is too little', () {
    const apk = 230 * mb;
    expect(UpdateDeviceHints.neededBytes(apk), 2 * apk + 150 * mb);
    expect(UpdateDeviceHints.storageWarning(freeBytes: 4000 * mb, apkSize: apk),
        isNull);
    final w =
        UpdateDeviceHints.storageWarning(freeBytes: 300 * mb, apkSize: apk)!;
    expect(w, contains('300 MB'));
    expect(w, contains('610 MB'));
    // Without values there is no warning.
    expect(UpdateDeviceHints.storageWarning(freeBytes: null, apkSize: apk),
        isNull);
    expect(
        UpdateDeviceHints.storageWarning(freeBytes: 1, apkSize: null), isNull);
    expect(
        UpdateDeviceHints.storageWarning(freeBytes: 2 * mb, apkSize: 1500 * mb),
        contains('2 MB'));
  });
}
