import '../models/lesson_model.dart';
import '../models/word_model.dart';

const readingLessons = <LessonModel>[
  LessonModel(
    id: 'first_words',
    title: 'First words',
    description: 'Short words to say, trace, and read.',
    words: [
      WordModel(
        word: 'bird',
        emoji: '🐦',
        phonics: 'b · ir · d',
        sentence: 'The bird can fly.',
      ),
      WordModel(
        word: 'cat',
        emoji: '🐱',
        phonics: 'c · a · t',
        sentence: 'The cat is soft.',
      ),
      WordModel(
        word: 'sun',
        emoji: '☀️',
        phonics: 's · u · n',
        sentence: 'The sun is bright.',
      ),
      WordModel(
        word: 'dog',
        emoji: '🐶',
        phonics: 'd · o · g',
        sentence: 'The dog can run.',
      ),
    ],
  ),
  LessonModel(
    id: 'growing_words',
    title: 'Growing words',
    description: 'Practice more letter sounds and everyday words.',
    words: [
      WordModel(
        word: 'fish',
        emoji: '🐠',
        phonics: 'f · i · sh',
        sentence: 'The fish swims.',
      ),
      WordModel(
        word: 'frog',
        emoji: '🐸',
        phonics: 'f · r · o · g',
        sentence: 'The frog can hop.',
      ),
      WordModel(
        word: 'apple',
        emoji: '🍎',
        phonics: 'a · p · p · l · e',
        sentence: 'I see a red apple.',
      ),
      WordModel(
        word: 'duck',
        emoji: '🦆',
        phonics: 'd · u · ck',
        sentence: 'The duck is in the pond.',
      ),
    ],
  ),
  LessonModel(
    id: 'word_adventures',
    title: 'Word adventures',
    description: 'Read longer words and say them in a sentence.',
    words: [
      WordModel(
        word: 'panda',
        emoji: '🐼',
        phonics: 'p · a · n · d · a',
        sentence: 'The panda eats bamboo.',
      ),
      WordModel(
        word: 'flower',
        emoji: '🌼',
        phonics: 'f · l · ow · er',
        sentence: 'The flower is yellow.',
      ),
      WordModel(
        word: 'rabbit',
        emoji: '🐰',
        phonics: 'r · a · bb · i · t',
        sentence: 'The rabbit likes carrots.',
      ),
      WordModel(
        word: 'butterfly',
        emoji: '🦋',
        phonics: 'but · ter · fly',
        sentence: 'A butterfly lands on a flower.',
      ),
    ],
  ),
];
