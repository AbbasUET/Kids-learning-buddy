import '../services/speech_to_text_service.dart';

class VoiceController {
  VoiceController(this.service);

  final SpeechToTextService service;

  String normalize(String text) => text
      .toLowerCase()
      .replaceAll(RegExp(r"[^a-z0-9\s']"), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  bool matchesWord(String spoken, String expected) {
    final normalized = normalize(spoken);
    final target = normalize(expected);
    if (normalized == target) return true;
    final expectedNumber = _numberValue(target);
    if (expectedNumber != null) {
      return _numberValue(normalized) == expectedNumber ||
          int.tryParse(normalized) == expectedNumber;
    }
    if (normalized.split(' ').any((word) => word == target)) return true;

    if (target.length == 1 && RegExp(r'[a-z]').hasMatch(target)) {
      const letterNames = <String, Set<String>>{
        'a': {'a', 'ay'},
        'b': {'b', 'bee'},
        'c': {'c', 'cee', 'see'},
        'd': {'d', 'dee'},
        'e': {'e', 'ee'},
        'f': {'f', 'ef', 'eff'},
        'g': {'g', 'gee'},
        'h': {'h', 'aitch'},
        'i': {'i', 'eye'},
        'j': {'j', 'jay'},
        'k': {'k', 'kay'},
        'l': {'l', 'el'},
        'm': {'m', 'em'},
        'n': {'n', 'en'},
        'o': {'o', 'oh'},
        'p': {'p', 'pee'},
        'q': {'q', 'cue', 'queue'},
        'r': {'r', 'are'},
        's': {'s', 'ess'},
        't': {'t', 'tee'},
        'u': {'u', 'you'},
        'v': {'v', 'vee'},
        'w': {'w', 'double u', 'double you'},
        'x': {'x', 'ex'},
        'y': {'y', 'why'},
        'z': {'z', 'zee', 'zed'},
      };
      if (letterNames[target]!.contains(normalized)) return true;
    }

    return false;
  }

  int? _numberValue(String text) {
    const small = <String, int>{
      'zero': 0,
      'one': 1,
      'two': 2,
      'three': 3,
      'four': 4,
      'five': 5,
      'six': 6,
      'seven': 7,
      'eight': 8,
      'nine': 9,
      'ten': 10,
      'eleven': 11,
      'twelve': 12,
      'thirteen': 13,
      'fourteen': 14,
      'fifteen': 15,
      'sixteen': 16,
      'seventeen': 17,
      'eighteen': 18,
      'nineteen': 19,
    };
    const tens = <String, int>{
      'twenty': 20,
      'thirty': 30,
      'forty': 40,
      'fifty': 50,
      'sixty': 60,
      'seventy': 70,
      'eighty': 80,
      'ninety': 90,
    };
    if (small.containsKey(text)) return small[text];
    if (text == 'one hundred') return 100;
    final parts = text.replaceAll('-', ' ').split(' ');
    if (parts.length == 2 &&
        tens.containsKey(parts[0]) &&
        small.containsKey(parts[1]) &&
        small[parts[1]]! < 10) {
      return tens[parts[0]]! + small[parts[1]]!;
    }
    return null;
  }
}
