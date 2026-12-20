// The name check: own name, similar names, names of other people.
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/screens/shared/konto_wiederfinden_dialog.dart';
import 'package:weltenbibliothek/services/username_availability_service.dart';

void main() {
  final service = UsernameAvailabilityService.instance;

  void setNames(List<String> found, String? own) {
    service.findNames = (_) async => found;
    service.ownName = () async => own;
  }

  test('the own name is not taken', () async {
    setNames(['Stern_a'], 'stern_A');
    final r = await service.check('Stern_a');
    expect(r.status, UsernameStatus.available);
    expect(await service.belongsToSomebodyElse('Stern_a'), isFalse);
  });

  test('a similar name does not block', () async {
    setNames(['SternXb'], '');
    expect((await service.check('Stern_b')).status, UsernameStatus.available);
    expect(await service.belongsToSomebodyElse('Stern_b'), isFalse);
  });

  test('the name of another person is taken', () async {
    setNames(['stern_c'], 'user_0a1b2c3d0a1b2c3d');
    expect((await service.check('Stern_c')).status, UsernameStatus.taken);
    expect(await service.belongsToSomebodyElse('Stern_c'), isTrue);
    expect(await service.ownChosenName(), isNull);
  });

  test('without a sign-in nothing is claimed to be lost', () async {
    setNames(['Stern_d'], null);
    expect(await service.belongsToSomebodyElse('Stern_d'), isFalse);
  });

  test('dates are read strictly', () {
    expect(KontoWiederfindenDialog.isoDate('01.05.1990'), '1990-05-01');
    expect(KontoWiederfindenDialog.isoDate('31.02.1990'), isNull);
    expect(KontoWiederfindenDialog.isoDate('1990'), isNull);
  });
}
