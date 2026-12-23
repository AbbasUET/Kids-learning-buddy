import 'dart:math';

import '../models/alphabet_item.dart';
import '../models/word_game_item.dart';

const alphabetData = <AlphabetItem>[
  AlphabetItem(
    letter: 'A',
    word: 'APPLE',
    pictureEmoji: '🍎',
    letterPronunciation: 'A',
    wordPronunciation: 'apple',
  ),
  AlphabetItem(
    letter: 'B',
    word: 'BALL',
    pictureEmoji: '⚽',
    letterPronunciation: 'B',
    wordPronunciation: 'ball',
  ),
  AlphabetItem(
    letter: 'C',
    word: 'CAT',
    pictureEmoji: '🐱',
    letterPronunciation: 'C',
    wordPronunciation: 'cat',
  ),
  AlphabetItem(
    letter: 'D',
    word: 'DOG',
    pictureEmoji: '🐶',
    letterPronunciation: 'D',
    wordPronunciation: 'dog',
  ),
  AlphabetItem(
    letter: 'E',
    word: 'EGG',
    pictureEmoji: '🥚',
    letterPronunciation: 'E',
    wordPronunciation: 'egg',
  ),
  AlphabetItem(
    letter: 'F',
    word: 'FISH',
    pictureEmoji: '🐟',
    letterPronunciation: 'F',
    wordPronunciation: 'fish',
  ),
  AlphabetItem(
    letter: 'G',
    word: 'GOAT',
    pictureEmoji: '🐐',
    letterPronunciation: 'G',
    wordPronunciation: 'goat',
  ),
  AlphabetItem(
    letter: 'H',
    word: 'HAT',
    pictureEmoji: '🎩',
    letterPronunciation: 'H',
    wordPronunciation: 'hat',
  ),
  AlphabetItem(
    letter: 'I',
    word: 'IGLOO',
    pictureEmoji: '🧊',
    letterPronunciation: 'I',
    wordPronunciation: 'igloo',
  ),
  AlphabetItem(
    letter: 'J',
    word: 'JUICE',
    pictureEmoji: '🧃',
    letterPronunciation: 'J',
    wordPronunciation: 'juice',
  ),
  AlphabetItem(
    letter: 'K',
    word: 'KITE',
    pictureEmoji: '🪁',
    letterPronunciation: 'K',
    wordPronunciation: 'kite',
  ),
  AlphabetItem(
    letter: 'L',
    word: 'LION',
    pictureEmoji: '🦁',
    letterPronunciation: 'L',
    wordPronunciation: 'lion',
  ),
  AlphabetItem(
    letter: 'M',
    word: 'MOON',
    pictureEmoji: '🌙',
    letterPronunciation: 'M',
    wordPronunciation: 'moon',
  ),
  AlphabetItem(
    letter: 'N',
    word: 'NEST',
    pictureEmoji: '🪺',
    letterPronunciation: 'N',
    wordPronunciation: 'nest',
  ),
  AlphabetItem(
    letter: 'O',
    word: 'ORANGE',
    pictureEmoji: '🍊',
    letterPronunciation: 'O',
    wordPronunciation: 'orange',
  ),
  AlphabetItem(
    letter: 'P',
    word: 'PANDA',
    pictureEmoji: '🐼',
    letterPronunciation: 'P',
    wordPronunciation: 'panda',
  ),
  AlphabetItem(
    letter: 'Q',
    word: 'QUEEN',
    pictureEmoji: '👑',
    letterPronunciation: 'Q',
    wordPronunciation: 'queen',
  ),
  AlphabetItem(
    letter: 'R',
    word: 'RABBIT',
    pictureEmoji: '🐰',
    letterPronunciation: 'R',
    wordPronunciation: 'rabbit',
  ),
  AlphabetItem(
    letter: 'S',
    word: 'SUN',
    pictureEmoji: '☀️',
    letterPronunciation: 'S',
    wordPronunciation: 'sun',
  ),
  AlphabetItem(
    letter: 'T',
    word: 'TIGER',
    pictureEmoji: '🐯',
    letterPronunciation: 'T',
    wordPronunciation: 'tiger',
  ),
  AlphabetItem(
    letter: 'U',
    word: 'UMBRELLA',
    pictureEmoji: '☂️',
    letterPronunciation: 'U',
    wordPronunciation: 'umbrella',
  ),
  AlphabetItem(
    letter: 'V',
    word: 'VAN',
    pictureEmoji: '🚐',
    letterPronunciation: 'V',
    wordPronunciation: 'van',
  ),
  AlphabetItem(
    letter: 'W',
    word: 'WHALE',
    pictureEmoji: '🐳',
    letterPronunciation: 'W',
    wordPronunciation: 'whale',
  ),
  AlphabetItem(
    letter: 'X',
    word: 'XYLOPHONE',
    pictureEmoji: '🎼',
    letterPronunciation: 'X',
    wordPronunciation: 'xylophone',
  ),
  AlphabetItem(
    letter: 'Y',
    word: 'YOYO',
    pictureEmoji: '🪀',
    letterPronunciation: 'Y',
    wordPronunciation: 'yo yo',
  ),
  AlphabetItem(
    letter: 'Z',
    word: 'ZEBRA',
    pictureEmoji: '🦓',
    letterPronunciation: 'Z',
    wordPronunciation: 'zebra',
  ),
];

List<LetterChoice> choicesFor(WordGameItem item) {
  final choices = List<LetterChoice>.generate(
    item.word.length,
    (index) => LetterChoice(id: index, letter: item.word[index]),
  );
  final seed = item.prompt.codeUnitAt(0) * 137;
  choices.shuffle(Random(seed));
  if (choices.length > 1 &&
      choices.indexed.every(
        (entry) => entry.$2.letter == item.word[entry.$1],
      )) {
    choices.add(choices.removeAt(0));
  }
  return choices;
}
