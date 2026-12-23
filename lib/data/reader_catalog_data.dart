import '../models/word_model.dart';

class ReaderNumberRange {
  const ReaderNumberRange(this.title, this.start, this.end);
  final String title;
  final int start;
  final int end;
}

const readerNumberRanges = <ReaderNumberRange>[
  ReaderNumberRange('1-10', 1, 10),
  ReaderNumberRange('11-20', 11, 20),
  ReaderNumberRange('21-50', 21, 50),
  ReaderNumberRange('51-100', 51, 100),
];

List<WordModel> numbersBetween(int start, int end) => [
  for (var number = start; number <= end; number++)
    WordModel(
      word: _spellNumber(number),
      emoji: _keycap(number),
      phonics: _spellNumber(number).replaceAll('-', ' / '),
      sentence: 'This is the number $number.',
      traceCharacter: '$number',
    ),
];

String _keycap(int number) =>
    number.toString().split('').map((digit) => '$digit\uFE0F\u20E3').join();

String _spellNumber(int number) {
  const small = [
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
  const tens = [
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
  if (number == 100) return 'one hundred';
  if (number < 20) return small[number];
  final ten = tens[number ~/ 10];
  final one = number % 10;
  return one == 0 ? ten : '$ten-${small[one]}';
}

final alphabetItems = List<WordModel>.generate(26, (index) {
  const letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  const examples = [
    'apple',
    'ball',
    'cat',
    'dog',
    'egg',
    'fish',
    'goat',
    'hat',
    'igloo',
    'juice',
    'kite',
    'lion',
    'moon',
    'nest',
    'orange',
    'panda',
    'queen',
    'rabbit',
    'sun',
    'tiger',
    'umbrella',
    'van',
    'whale',
    'xylophone',
    'yo-yo',
    'zebra',
  ];
  const pictures = [
    '\u{1F34E}',
    '\u{26BD}',
    '\u{1F431}',
    '\u{1F436}',
    '\u{1F95A}',
    '\u{1F41F}',
    '\u{1F410}',
    '\u{1F3A9}',
    '\u{1F9CA}',
    '\u{1F9C3}',
    '\u{1FA81}',
    '\u{1F981}',
    '\u{1F319}',
    '\u{1F9BA}',
    '\u{1F34A}',
    '\u{1F43C}',
    '\u{1F451}',
    '\u{1F430}',
    '\u{2600}\u{FE0F}',
    '\u{1F42F}',
    '\u{2602}\u{FE0F}',
    '\u{1F69A}',
    '\u{1F433}',
    '\u{1F3BC}',
    '\u{1FA80}',
    '\u{1F993}',
  ];
  final letter = letters[index];
  final example = examples[index];
  return WordModel(
    word: letter,
    emoji: pictures[index],
    phonics: '$letter says ${_letterSound(letter)}',
    sentence: '$letter is for $example.',
    traceCharacter: letter,
  );
});

String _letterSound(String letter) => switch (letter) {
  'A' => 'ah',
  'E' => 'eh',
  'I' => 'ih',
  'O' => 'oh',
  'U' => 'uh',
  _ => letter.toLowerCase(),
};

const colorItems = <WordModel>[
  WordModel(
    word: 'Red',
    emoji: '\u{1F534}',
    phonics: 'r / e / d',
    sentence: 'A stop sign is red.',
  ),
  WordModel(
    word: 'Blue',
    emoji: '\u{1F535}',
    phonics: 'b / l / ue',
    sentence: 'The sky is blue.',
  ),
  WordModel(
    word: 'Green',
    emoji: '\u{1F7E2}',
    phonics: 'g / r / ee / n',
    sentence: 'Leaves are green.',
  ),
  WordModel(
    word: 'Yellow',
    emoji: '\u{1F7E1}',
    phonics: 'y / e / ll / ow',
    sentence: 'The sun looks yellow.',
  ),
  WordModel(
    word: 'Orange',
    emoji: '\u{1F7E0}',
    phonics: 'o / r / a / n / ge',
    sentence: 'An orange is orange.',
  ),
  WordModel(
    word: 'Purple',
    emoji: '\u{1F7E3}',
    phonics: 'p / ur / p / le',
    sentence: 'A plum can be purple.',
  ),
  WordModel(
    word: 'Pink',
    emoji: '\u{1F338}',
    phonics: 'p / i / n / k',
    sentence: 'A flower can be pink.',
  ),
  WordModel(
    word: 'Black',
    emoji: '\u{26AB}',
    phonics: 'b / l / a / ck',
    sentence: 'A night sky can look black.',
  ),
  WordModel(
    word: 'White',
    emoji: '\u{26AA}',
    phonics: 'wh / i / te',
    sentence: 'A cloud can look white.',
  ),
  WordModel(
    word: 'Brown',
    emoji: '\u{1F7E4}',
    phonics: 'b / r / ow / n',
    sentence: 'A tree trunk is brown.',
  ),
];

const animalItems = <WordModel>[
  WordModel(
    word: 'Dog',
    emoji: '\u{1F436}',
    phonics: 'd / o / g',
    sentence: 'A dog can be a friendly pet.',
  ),
  WordModel(
    word: 'Cat',
    emoji: '\u{1F431}',
    phonics: 'c / a / t',
    sentence: 'A cat says meow.',
  ),
  WordModel(
    word: 'Lion',
    emoji: '\u{1F981}',
    phonics: 'l / i / o / n',
    sentence: 'A lion has a big mane.',
  ),
  WordModel(
    word: 'Tiger',
    emoji: '\u{1F42F}',
    phonics: 't / i / g / er',
    sentence: 'A tiger has stripes.',
  ),
  WordModel(
    word: 'Elephant',
    emoji: '\u{1F418}',
    phonics: 'e / le / ph / a / nt',
    sentence: 'An elephant has a long trunk.',
  ),
  WordModel(
    word: 'Horse',
    emoji: '\u{1F40E}',
    phonics: 'h / or / se',
    sentence: 'A horse can gallop.',
  ),
  WordModel(
    word: 'Cow',
    emoji: '\u{1F404}',
    phonics: 'c / ow',
    sentence: 'A cow gives milk.',
  ),
  WordModel(
    word: 'Goat',
    emoji: '\u{1F410}',
    phonics: 'g / oa / t',
    sentence: 'A goat likes to climb.',
  ),
  WordModel(
    word: 'Monkey',
    emoji: '\u{1F435}',
    phonics: 'm / on / key',
    sentence: 'A monkey can swing.',
  ),
  WordModel(
    word: 'Panda',
    emoji: '\u{1F43C}',
    phonics: 'p / a / n / d / a',
    sentence: 'A panda eats bamboo.',
  ),
  WordModel(
    word: 'Bird',
    emoji: '\u{1F426}',
    phonics: 'b / ir / d',
    sentence: 'A bird can fly.',
  ),
  WordModel(
    word: 'Frog',
    emoji: '\u{1F438}',
    phonics: 'f / r / o / g',
    sentence: 'A frog can hop.',
  ),
  WordModel(
    word: 'Rabbit',
    emoji: '\u{1F430}',
    phonics: 'r / a / bb / i / t',
    sentence: 'A rabbit has long ears.',
  ),
  WordModel(
    word: 'Fish',
    emoji: '\u{1F41F}',
    phonics: 'f / i / sh',
    sentence: 'A fish swims in water.',
  ),
  WordModel(
    word: 'Duck',
    emoji: '\u{1F986}',
    phonics: 'd / u / ck',
    sentence: 'A duck can paddle.',
  ),
];

final allReaderItems = <WordModel>[
  ...numbersBetween(1, 100),
  ...alphabetItems,
  ...colorItems,
  ...animalItems,
];
