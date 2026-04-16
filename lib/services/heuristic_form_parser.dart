import '../utils/indian_mobile.dart';
import 'gemini_form_parser.dart';

/// Offline parsing: Hindi/English number words + keywords (ladies, gents, bache, kids, mahilaye, purush, …).
class HeuristicFormParser {
  HeuristicFormParser._();

  static const _hindiEnglishNums = <String, int>{
    'ek': 1,
    'do': 2,
    'teen': 3,
    'char': 4,
    'chaar': 4,
    'paanch': 5,
    'panch': 5,
    'chhah': 6,
    'chhe': 6,
    'saat': 7,
    'aath': 8,
    'nau': 9,
    'das': 10,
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
  };

  static final _femaleKws = <String>{
    'mahila',
    'mahilaye',
    'mahilayen',
    'mahilaen',
    'ladies',
    'lady',
    'women',
    'woman',
    'female',
    'females',
    'ladki',
    'ladkiyan',
    'ladkiyon',
    'ladkiyo',
    'girls',
    'girl',
    'stri',
    'stree',
    'महिला',
  };

  static final _maleKws = <String>{
    'purush',
    'purushon',
    'gents',
    'gent',
    'men',
    'man',
    'male',
    'males',
    'boys',
    'boy',
    'aadmi',
    'ladka',
    'ladke',
    'ladkon',
    'mard',
    'पुरुष',
    'लडके',
  };

  /// Kids / undifferentiated counts → "other" field in the app.
  static final _otherKws = <String>{
    'bache',
    'bachche',
    'bachhe',
    'baccha',
    'bacche',
    'bachon',
    'bachcho',
    'kids',
    'kid',
    'children',
    'child',
    'babies',
    'baby',
    'bacchon',
    'बच्चे',
    'बच्चा',
    'anya',
    'अन्य',
    // Not "others" — conflicts with English "and 2 others" (companions).
  };

  static String _norm(String s) {
    var t = s.trim().toLowerCase();
    t = t.replaceAll(RegExp(r'^[^\w\u0900-\u097F]+|[^\w\u0900-\u097F]+$'), '');
    return t;
  }

  static int? _parseNumberToken(String? raw) {
    if (raw == null) return null;
    final t = _norm(raw);
    if (t.isEmpty) return null;
    final digits = RegExp(r'\d+').firstMatch(t);
    if (digits != null) return int.tryParse(digits.group(0)!);
    return _hindiEnglishNums[t];
  }

  static bool _isKw(String token, Set<String> kws) {
    final n = _norm(token);
    if (n.isEmpty) return false;
    if (kws.contains(n)) return true;
    for (final k in kws) {
      if (n.startsWith(k) && n.length <= k.length + 3) return true;
    }
    return false;
  }

  static int? _nearestNumber(List<String> tokens, int i) {
    for (var j = 1; j <= 3; j++) {
      if (i - j >= 0) {
        final n = _parseNumberToken(tokens[i - j]);
        if (n != null) return n;
      }
    }
    for (var j = 1; j <= 3; j++) {
      if (i + j < tokens.length) {
        final n = _parseNumberToken(tokens[i + j]);
        if (n != null) return n;
      }
    }
    return null;
  }

  static Set<int> _indicesForMatch(List<String> tokens, int kwIndex) {
    final used = <int>{kwIndex};
    for (var j = 1; j <= 3; j++) {
      if (kwIndex - j >= 0 && _parseNumberToken(tokens[kwIndex - j]) != null) {
        for (var k = j; k >= 1; k--) {
          used.add(kwIndex - k);
        }
        return used;
      }
    }
    for (var j = 1; j <= 3; j++) {
      if (kwIndex + j < tokens.length &&
          _parseNumberToken(tokens[kwIndex + j]) != null) {
        for (var k = 1; k <= j; k++) {
          used.add(kwIndex + k);
        }
        return used;
      }
    }
    return used;
  }

  static _CountExtract _extractCounts(List<String> tokens) {
    var male = 0;
    var female = 0;
    var other = 0;
    final remove = <int>{};

    for (var i = 0; i < tokens.length; i++) {
      if (remove.contains(i)) continue;
      final tok = tokens[i];
      if (_isKw(tok, _femaleKws)) {
        final n = _nearestNumber(tokens, i);
        if (n != null) {
          female += n;
          remove.addAll(_indicesForMatch(tokens, i));
        }
      } else if (_isKw(tok, _maleKws)) {
        final n = _nearestNumber(tokens, i);
        if (n != null) {
          male += n;
          remove.addAll(_indicesForMatch(tokens, i));
        }
      } else if (_isKw(tok, _otherKws)) {
        final n = _nearestNumber(tokens, i);
        if (n != null) {
          other += n;
          remove.addAll(_indicesForMatch(tokens, i));
        }
      }
    }

    return _CountExtract(male: male, female: female, other: other, remove: remove);
  }

  static String _rebuildWithoutIndices(List<String> tokens, Set<int> remove) {
    final out = <String>[];
    for (var i = 0; i < tokens.length; i++) {
      if (!remove.contains(i)) out.add(tokens[i]);
    }
    return out.join(' ').trim();
  }

  /// Strips spoken "mobile" labels and collapses spaces **between digits** (ASR often emits `9650 214 215`).
  static String _prepareForMobileExtraction(String cleaned) {
    var s = cleaned.trim();
    s = s.replaceAll(RegExp(r'\bमोबाइल\b'), ' ');
    s = s.replaceAll(RegExp(r'\bmobile\b', caseSensitive: false), ' ');
    s = s.replaceAll(RegExp(r'\s+'), ' ').trim();
    s = s.replaceAll(RegExp(r'(?<=\d)\s+(?=\d)'), '');
    return s;
  }

  /// Pulls out one Indian mobile digit run (10–12 digits, verbatim) and removes it from [cleaned].
  static (String? mobile, String cleaned) _extractVerbatimIndianMobile(String cleaned) {
    final s = cleaned.trim();
    if (s.isEmpty) return (null, s);

    Match? best;
    for (final m in RegExp(r'\d{10,12}').allMatches(s)) {
      final g = m.group(0)!;
      if (!IndianMobile.looksLikeIndianMobileDigits(g)) continue;
      if (best == null || g.length > best.group(0)!.length) {
        best = m;
      }
    }
    if (best == null) return (null, s);

    final mobile = best.group(0)!;
    final out =
        '${s.substring(0, best.start)} ${s.substring(best.end)}'
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();
    return (mobile, out);
  }

  static String _stripLegacyPhrases(String rest) {
    var r = rest;
    r = r.replaceAll(
      RegExp(r'\s+plus\s+\d+.*$', caseSensitive: false),
      '',
    );
    r = r.replaceAll(
      RegExp(
        r'\s+with\s+[\w\u0900-\u097F]+\s+and\s+\d+\s+others?.*$',
        caseSensitive: false,
      ),
      '',
    );
    return r.trim();
  }

  static ParsedFormFields parseRegistration(String raw) {
    final t = raw.trim();
    if (t.isEmpty) {
      return const ParsedFormFields();
    }

    var other = 0;
    var male = 0;
    var female = 0;

    final withAndOthers = RegExp(
      r'with\s+[\w\u0900-\u097F]+\s+and\s+(\d+)\s+other',
      caseSensitive: false,
    ).firstMatch(t);
    if (withAndOthers != null) {
      other = 1 + int.parse(withAndOthers.group(1)!);
    }

    if (other == 0) {
      final plus = RegExp(r'plus\s+(\d+)', caseSensitive: false).firstMatch(t);
      if (plus != null) {
        other = int.parse(plus.group(1)!);
      }
    }

    if (other == 0) {
      final others = RegExp(r'(\d+)\s+others?', caseSensitive: false)
          .firstMatch(t);
      if (others != null) {
        other = int.parse(others.group(1)!);
      }
    }

    final tokens = t.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
    final ex = _extractCounts(tokens);
    male += ex.male;
    female += ex.female;
    other += ex.other;

    var cleaned = _rebuildWithoutIndices(tokens, ex.remove);
    cleaned = _stripLegacyPhrases(cleaned);

    final lower = cleaned.toLowerCase();
    final m =
        RegExp(r'(\d+)\s*(male|males|पुरुष|gents?)', caseSensitive: false)
            .firstMatch(lower);
    if (m != null) male += int.parse(m.group(1)!);

    final f = RegExp(
      r'(\d+)\s*(female|females|ladies|women|महिला)',
      caseSensitive: false,
    ).firstMatch(lower);
    if (f != null) female += int.parse(f.group(1)!);

    cleaned = cleaned
        .replaceAll(
          RegExp(
            r'(\d+)\s*(male|males|female|females|ladies|women|gents)\b',
            caseSensitive: false,
          ),
          '',
        )
        .trim();

    final cleanedForMobile = _prepareForMobileExtraction(cleaned);

    final extracted = _extractVerbatimIndianMobile(cleanedForMobile);
    final mobile = extracted.$1;
    cleaned = extracted.$2;

    final parts =
        cleaned.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    String? name;
    String? place;
    if (parts.length >= 2) {
      name = '${parts[0]} ${parts[1]}';
      if (parts.length > 2) {
        place = parts.sublist(2).join(' ');
      }
    } else if (parts.length == 1) {
      name = parts[0];
    }

    String? description;
    final tl = t.toLowerCase();
    if (withAndOthers != null ||
        (tl.contains('with ') && tl.contains('other'))) {
      description = t;
    }

    final junkDigits =
        RegExp(r'\d{13,}').allMatches(t).map((m) => m.group(0)!).toList();
    if (junkDigits.isNotEmpty) {
      final line = junkDigits.join(' ');
      description = (description == null || description.isEmpty)
          ? line
          : '$description\n$line';
    }

    return ParsedFormFields(
      name: name,
      place: (place != null && place.isNotEmpty) ? place : null,
      mobile: mobile,
      male: male,
      female: female,
      other: other,
      description: description,
    );
  }

  static ParsedFormFields parseVisit(String raw) {
    final t = raw.trim();
    if (t.isEmpty) return const ParsedFormFields();

    var other = 0;
    var male = 0;
    var female = 0;

    final withAndOthers = RegExp(
      r'with\s+[\w\u0900-\u097F]+\s+and\s+(\d+)\s+other',
      caseSensitive: false,
    ).firstMatch(t);
    if (withAndOthers != null) {
      other = 1 + int.parse(withAndOthers.group(1)!);
    }

    if (other == 0) {
      final plus = RegExp(r'plus\s+(\d+)', caseSensitive: false).firstMatch(t);
      if (plus != null) other = int.parse(plus.group(1)!);
    }

    if (other == 0) {
      final others = RegExp(r'(\d+)\s+others?', caseSensitive: false)
          .firstMatch(t);
      if (others != null) other = int.parse(others.group(1)!);
    }

    final tokens = t.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
    final ex = _extractCounts(tokens);
    male += ex.male;
    female += ex.female;
    other += ex.other;

    final lower = t.toLowerCase();
    final m =
        RegExp(r'(\d+)\s*(male|males|पुरुष|gents?)', caseSensitive: false)
            .firstMatch(lower);
    if (m != null) male += int.parse(m.group(1)!);

    final f = RegExp(
      r'(\d+)\s*(female|females|ladies|women|महिला)',
      caseSensitive: false,
    ).firstMatch(lower);
    if (f != null) female += int.parse(f.group(1)!);

    return ParsedFormFields(
      male: male,
      female: female,
      other: other,
      description: t.length > 3 ? t : null,
    );
  }
}

class _CountExtract {
  _CountExtract({
    required this.male,
    required this.female,
    required this.other,
    required this.remove,
  });

  final int male;
  final int female;
  final int other;
  final Set<int> remove;
}
