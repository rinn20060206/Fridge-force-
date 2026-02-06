import 'package:kana_kit/kana_kit.dart';

class ItemNameNormalizer {
  // 1. Initialize KanaKit
  static final _kanaKit = KanaKit();

  // 2. Define your custom Kanji to Kana mapping dictionary.
  //    The key is the Kanji, the value is the Hiragana reading.
  //    You will need to expand this for all your items.
  static const Map<String, String> _kanjiToHiraganaMap = {
    '人参': 'にんじん', // Carrot
    'じゃがいも': 'じゃがいも', // Potato (already hiragana, but good to have)
    '玉ねぎ': 'たまねぎ', // Onion
    '鶏肉': 'とりにく', // Chicken
    '豚肉': 'ぶたにく', // Pork
    // Add all the items you need to support here
  };

  /// Normalizes a string by converting Katakana to Hiragana and then
  /// looking up any Kanji in a predefined map.
  ///
  /// Example:
  /// normalize("ニンジン") -> "にんじん"
  /// normalize("人参")   -> "にんじん"
  /// normalize("にんじん") -> "にんじん"
  static String normalize(String input) {
    // First, convert any Katakana to Hiragana.
    String hiraganaText = _kanaKit.toHiragana(input);

    // Then, check if the result is in our Kanji map.
    // This handles cases where the input is pure Kanji.
    if (_kanjiToHiraganaMap.containsKey(hiraganaText)) {
      return _kanjiToHiraganaMap[hiraganaText]!;
    }

    // Also, check the original input in case it was pure Kanji that
    // didn't need Katakana conversion.
    if (_kanjiToHiraganaMap.containsKey(input)) {
      return _kanjiToHiraganaMap[input]!;
    }

    // If no mapping is found, return the hiragana-converted text.
    return hiraganaText;
  }
}
