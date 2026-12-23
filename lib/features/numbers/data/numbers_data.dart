import '../models/number_item.dart';

const _ones = <String>[
  'zero',
  'one',
  'two',
  'three',
  'four',
  'five',
  'six',
  'seven',
  'eight',
  'nine',
];

const _teens = <String>[
  'ten',
  'eleven',
  'twelve',
  'thirteen',
  'fourteen',
  'fifteen',
  'sixteen',
  'seventeen',
  'eighteen',
  'nineteen',
];

const _tens = <String>[
  '',
  '',
  'twenty',
  'thirty',
  'forty',
  'fifty',
  'sixty',
  'seventy',
  'eighty',
  'ninety',
];

String numberWord(int value) {
  if (value < 1 || value > 100) {
    throw RangeError.range(value, 1, 100, 'value');
  }
  if (value < 10) return _ones[value];
  if (value < 20) return _teens[value - 10];
  if (value == 100) return 'one hundred';

  final ten = _tens[value ~/ 10];
  final one = value % 10;
  return one == 0 ? ten : '$ten-${_ones[one]}';
}

/// Number lesson items are generated from 1 through 100.
final List<NumberItem> numbersData = List<NumberItem>.generate(
  100,
  (index) {
    final value = index + 1;
    return NumberItem(value: value, word: numberWord(value));
  },
  growable: false,
);
