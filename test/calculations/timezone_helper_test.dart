import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/timezone_helper.dart';

double _at(double lat, double lng, DateTime local) =>
    TimezoneHelper.offsetForCoordinate(lat, lng, local);

void main() {
  test('western Germany and its neighbours are on central European time', () {
    final winter = DateTime(1990, 1, 15, 8);
    final summer = DateTime(1990, 7, 15, 8);
    const places = <String, List<double>>{
      'Koeln': [50.94, 6.96],
      'Saarbruecken': [49.23, 7.0],
      'Bern': [46.95, 7.45],
      'Paris': [48.86, 2.35],
      'Amsterdam': [52.37, 4.90],
      'Madrid': [40.42, -3.70],
      'Wien': [48.21, 16.37],
    };
    places.forEach((name, p) {
      expect(_at(p[0], p[1], winter), 1.0, reason: name);
      expect(_at(p[0], p[1], summer), 2.0, reason: name);
    });
  });

  test('Germany had no summer time from 1950 to 1979', () {
    for (final year in [1950, 1965, 1970, 1979]) {
      expect(_at(52.52, 13.40, DateTime(year, 7, 15, 8)), 1.0);
    }
    expect(_at(52.52, 13.40, DateTime(1949, 7, 15, 8)), 2.0);
    expect(_at(52.52, 13.40, DateTime(1980, 7, 15, 8)), 2.0);
  });

  test('summer time ended in September until 1995', () {
    expect(_at(50.11, 8.68, DateTime(1995, 10, 10)), 1.0);
    expect(_at(50.11, 8.68, DateTime(1996, 10, 10)), 2.0);
  });

  test('changes over at the right hour', () {
    // 31 March 2024: 02:00 -> 03:00.
    expect(_at(52.52, 13.40, DateTime(2024, 3, 31, 1, 59)), 1.0);
    expect(_at(52.52, 13.40, DateTime(2024, 3, 31, 3, 0)), 2.0);
    // 27 October 2024: 03:00 -> 02:00.
    expect(_at(52.52, 13.40, DateTime(2024, 10, 27, 1, 30)), 2.0);
    expect(_at(52.52, 13.40, DateTime(2024, 10, 27, 3, 30)), 1.0);
  });

  test('zones with half and quarter hours stay inside their countries', () {
    final d = DateTime(2000, 1, 15, 12);
    expect(_at(19.08, 72.88, d), 5.5); // Mumbai
    expect(_at(27.72, 85.32, d), 5.75); // Kathmandu
    expect(_at(23.81, 90.41, d), 6.0); // Dhaka
    expect(_at(35.69, 51.39, d), 3.5); // Teheran
    expect(_at(33.31, 44.37, d), 3.0); // Bagdad
    expect(_at(25.20, 55.27, d), 4.0); // Dubai
    expect(_at(51.51, -0.13, d), 0.0); // London
    expect(_at(40.71, -74.01, d), -5.0); // New York
    expect(_at(-33.87, 151.21, d), 11.0); // Sydney, summer
  });

  test('birthMomentUtc prefers the place over a stored offset', () {
    final local = DateTime(1990, 1, 15, 8);
    expect(
      TimezoneHelper.birthMomentUtc(
        local: local,
        latitude: 50.94,
        longitude: 6.96,
        storedOffsetHours: 0,
      ),
      DateTime.utc(1990, 1, 15, 7),
    );
    expect(
      TimezoneHelper.birthMomentUtc(local: local, storedOffsetHours: 5.5),
      DateTime.utc(1990, 1, 15, 2, 30),
    );
    expect(
      TimezoneHelper.birthMomentUtc(local: local),
      DateTime.utc(1990, 1, 15, 7),
    );
  });
}
