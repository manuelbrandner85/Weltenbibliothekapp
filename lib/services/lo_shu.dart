// Lo Shu square: the digits of the birth date on the old 3x3 square, in
// which every line adds up to 15.

/// The square, row by row.
const loShu = [4, 9, 2, 3, 5, 7, 8, 1, 6];

/// How often each digit 1..9 occurs in day, month and year. Zeros have no
/// place in the square.
Map<int, int> loShuZahlen(DateTime birth) {
  final out = {for (var i = 1; i <= 9; i++) i: 0};
  for (final c in '${birth.day}${birth.month}${birth.year}'.split('')) {
    final n = int.parse(c);
    if (n > 0) out[n] = out[n]! + 1;
  }
  return out;
}

/// The eight lines of the square.
const loShuLinien = [
  [4, 9, 2],
  [3, 5, 7],
  [8, 1, 6],
  [4, 3, 8],
  [9, 5, 1],
  [2, 7, 6],
  [4, 5, 6],
  [2, 5, 8],
];

/// Indices in [loShuLinien] of the lines with every digit present.
List<int> volleLinien(Map<int, int> digits) => [
      for (var i = 0; i < loShuLinien.length; i++)
        if (loShuLinien[i].every((n) => (digits[n] ?? 0) > 0)) i,
    ];

/// Indices of the lines without any digit.
List<int> leereLinien(Map<int, int> digits) => [
      for (var i = 0; i < loShuLinien.length; i++)
        if (loShuLinien[i].every((n) => (digits[n] ?? 0) == 0)) i,
    ];
