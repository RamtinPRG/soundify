import 'package:material_ui/material_ui.dart';

// First recognized Persian/Arabic/Hebrew or Latin letter determines the
// paragraph direction. Numbers, whitespace and punctuation are ignored.
// Callers can explicitly override the direction for other writing systems.
final _rtlLetter = RegExp(
  r'[\u05D0-\u05EA\u05EF-\u05F2\u0620-\u063F\u0641-\u064A'
  r'\u066E-\u066F\u0671-\u06D3\u06D5\u06EE-\u06EF\u06FA-\u06FC\u06FF'
  r'\u0750-\u077F\u08A0-\u08C8\uFB50-\uFD3D\uFD50-\uFDFC\uFE70-\uFEFC]',
);
final _ltrLetter = RegExp(
  r'[A-Za-z\u00C0-\u00D6\u00D8-\u00F6\u00F8-\u024F\u1E00-\u1EFF]',
);

TextDirection metadataDirection(
  String text, {
  required TextDirection fallback,
}) {
  for (final rune in text.runes) {
    final character = String.fromCharCode(rune);
    if (_rtlLetter.hasMatch(character)) return TextDirection.rtl;
    if (_ltrLetter.hasMatch(character)) return TextDirection.ltr;
  }
  return fallback;
}

/// Localize UI counts, not identifiers, timestamps, or API parameters.
String toPersianDigits(String value) => value.replaceAllMapped(
  RegExp(r'[0-9]'),
  (match) => '۰۱۲۳۴۵۶۷۸۹'[int.parse(match[0]!)],
);
