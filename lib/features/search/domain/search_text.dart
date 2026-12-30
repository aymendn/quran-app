/// Makes different spellings of the same Arabic words equal: no vowels, one
/// form of alif, and hamza written like the letter that carries it.
///
/// `tool/build_quran_index.py` does the same to the text of the Quran.
String normalizeArabic(String text) => text
    // Uthmanic spelling of الصلاة and الزكاة
    .replaceAll('و\u0670', 'ا')
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll('ؤ', 'و')
    .replaceAll('ئ', 'ي')
    .replaceAll('ة', 'ه')
    .replaceAll(RegExp('[ىیے]'), 'ي')
    .replaceAll('ک', 'ك')
    .replaceAll(RegExp(r'[^ا-ي\s]|ـ'), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// Forgives what people often write differently: a missing or extra alif
/// (السموات, الرحمان) and doubled letters (اليل). Only for a second try.
String loosenArabic(String normalized) => normalized
    .split(' ')
    .map((word) => word.isEmpty
        ? word
        : (word[0] + word.substring(1).replaceAll('ا', ''))
            .replaceAllMapped(RegExp(r'(.)\1+'), (match) => match[1]!))
    .join(' ');

/// `Al-Fatihah`, `al fatiha` and `El Fatiha` all become `fatihah` or `fatiha`.
String normalizeLatin(String text) => text
    .toLowerCase()
    .replaceAll(RegExp('[âāàáä]'), 'a')
    .replaceAll(RegExp('[îīìíï]'), 'i')
    .replaceAll(RegExp('[ûūùúü]'), 'u')
    .replaceAll(RegExp('[éèêë]'), 'e')
    .replaceAll(RegExp("['’`ʿʾ]"), '')
    .replaceAll(RegExp('[^a-z0-9]+'), ' ')
    .trim()
    .replaceFirst(RegExp('^(surat|surah|sura|sourate) '), '')
    .replaceFirst(RegExp('^(al|el|an|ar|as|ash|at|ad|adh|az) '), '')
    .replaceAll(' ', '');

/// The consonants, which most ways of writing Arabic in Latin letters agree on:
/// `yaseen`, `yacine` and `Ya-Sin` are all `ysn`.
String latinConsonants(String normalized) => normalized
    .replaceAll('c', 's')
    .replaceAll(RegExp('[aeiou]'), '')
    .replaceAllMapped(RegExp(r'(.)\1+'), (match) => match[1]!)
    .replaceFirst(RegExp(r'(?<=.)h$'), '');

/// Arabic and Persian digits become 0-9.
String westernDigits(String text) => text.replaceAllMapped(
      RegExp('[٠-٩۰-۹]'),
      (match) {
        final code = match[0]!.codeUnitAt(0);
        return '${code - (code >= 0x6F0 ? 0x6F0 : 0x660)}';
      },
    );
