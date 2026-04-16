import 'dart:convert';

import 'package:google_generative_ai/google_generative_ai.dart';

/// Parsed form fields from natural language (registration: all fields; visit: counts only).
class ParsedFormFields {
  const ParsedFormFields({
    this.name,
    this.place,
    this.mobile,
    this.male = 0,
    this.female = 0,
    this.other = 0,
    this.description,
  });

  final String? name;
  final String? place;
  final String? mobile;
  final int male;
  final int female;
  final int other;
  final String? description;
}

class GeminiFormParser {
  GeminiFormParser({required String apiKey}) : _apiKey = apiKey;

  final String _apiKey;

  /// Try in order — your API key may only allow certain models.
  static const _modelCandidates = [
    'gemini-2.0-flash',
    'gemini-1.5-flash',
    'gemini-1.5-flash-latest',
  ];

  static const _systemRegistration = '''
You extract visitor registration data from spoken or written Hindi/English/Hinglish phrases.
You MUST reply with a single JSON object only (no markdown, no explanation) using exactly these keys:
"name" (string or null), "place" (string or null), "mobile" (string or null),
"male" (number), "female" (number), "other" (number), "description" (string or null).

Count mapping (Hindi word numbers: ek=1, do=2, teen=3, char=4, paanch=5…):
- female: mahila, mahilaye, mahilayen, ladies, women, girls, ladki, stri…
- male: purush, gents, men, boys, male, aadmi, ladka…
- other: bache, baccha, kids, children, anya, अन्य, "plus N" extras not split by gender.

Examples:
- "Rakesh Soni sadulshahar do mahilayen teen purush" -> name Rakesh Soni, place sadulshahar, female 2, male 3.
- "two ladies three gents" -> female 2, male 3.
- "char bache" or "4 kids" -> other 4.

Place must be ONLY the location name — never put count phrases into "place".
Use 0 for unspecified numeric fields.
''';

  static const _systemVisit = '''
You extract visit headcount fields from spoken Hindi/English.
Reply with ONE JSON object only, keys: "male", "female", "other" (numbers), "description" (string or null).
Map ladies/women/girls/mahilaye -> female; gents/men/boys/purush -> male; kids/bache/children/anya -> other.
Use 0 for unspecified numbers.
''';

  Future<ParsedFormFields> parseRegistration(String transcript) async {
    return _runBestModel(
      system: _systemRegistration,
      user:
          'User said (transcript):\n"""$transcript"""\nFill JSON from this transcript.',
      visitOnly: false,
    );
  }

  Future<ParsedFormFields> parseVisit(String transcript) async {
    return _runBestModel(
      system: _systemVisit,
      user:
          'User said (transcript):\n"""$transcript"""\nFill JSON from this transcript.',
      visitOnly: true,
    );
  }

  Future<ParsedFormFields> _runBestModel({
    required String system,
    required String user,
    required bool visitOnly,
  }) async {
    Object? lastError;
    for (final modelName in _modelCandidates) {
      try {
        return await _generateWithModel(
          modelName: modelName,
          system: system,
          user: user,
          visitOnly: visitOnly,
        );
      } catch (e) {
        lastError = e;
      }
    }
    if (lastError != null) {
      throw lastError;
    }
    throw const GeminiParseException('All Gemini models failed');
  }

  Future<ParsedFormFields> _generateWithModel({
    required String modelName,
    required String system,
    required String user,
    required bool visitOnly,
  }) async {
    // 1) JSON MIME (strict JSON when supported)
    try {
      final r = await _callModel(
        modelName: modelName,
        system: system,
        user: user,
        jsonMime: true,
      );
      return _parseJsonLoose(r, visitOnly: visitOnly);
    } catch (_) {
      // 2) Plain text, still ask for JSON in prompt
    }

    final r = await _callModel(
      modelName: modelName,
      system: system,
      user: user,
      jsonMime: false,
    );
    return _parseJsonLoose(r, visitOnly: visitOnly);
  }

  Future<String> _callModel({
    required String modelName,
    required String system,
    required String user,
    required bool jsonMime,
  }) async {
    final model = GenerativeModel(
      model: modelName,
      apiKey: _apiKey,
      generationConfig: GenerationConfig(
        temperature: 0.1,
        responseMimeType: jsonMime ? 'application/json' : null,
      ),
      systemInstruction: Content.system(system),
    );
    final response = await model.generateContent([Content.text(user)]);
    final text = response.text;
    if (text == null || text.trim().isEmpty) {
      throw const GeminiParseException('Empty model response');
    }
    return text;
  }

  ParsedFormFields _parseJsonLoose(String raw, {required bool visitOnly}) {
    final slice = _extractJsonObject(raw) ?? _stripCodeFence(raw).trim();
    Object? decoded;
    try {
      decoded = jsonDecode(slice);
    } catch (_) {
      final inner = _extractJsonObject(slice);
      if (inner != null) {
        try {
          decoded = jsonDecode(inner);
        } catch (_) {
          throw const GeminiParseException('Could not parse model JSON');
        }
      } else {
        throw const GeminiParseException('Could not parse model JSON');
      }
    }

    if (decoded is! Map) {
      throw const GeminiParseException('Expected JSON object');
    }
    final map = Map<String, dynamic>.from(decoded);

    int n(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      if (v is num) return v.round();
      return int.tryParse(v.toString().trim()) ?? 0;
    }

    String? s(dynamic v) {
      if (v == null) return null;
      final t = v.toString().trim();
      return t.isEmpty ? null : t;
    }

    if (visitOnly) {
      return ParsedFormFields(
        male: n(map['male']),
        female: n(map['female']),
        other: n(map['other']),
        description: s(map['description']),
      );
    }

    return ParsedFormFields(
      name: s(map['name']),
      place: s(map['place']),
      mobile: s(map['mobile']),
      male: n(map['male']),
      female: n(map['female']),
      other: n(map['other']),
      description: s(map['description']),
    );
  }

  /// First balanced `{ ... }` substring (handles prose before/after JSON).
  static String? _extractJsonObject(String raw) {
    final start = raw.indexOf('{');
    if (start < 0) return null;
    var depth = 0;
    for (var i = start; i < raw.length; i++) {
      final c = raw[i];
      if (c == '{') depth++;
      if (c == '}') {
        depth--;
        if (depth == 0) {
          return raw.substring(start, i + 1);
        }
      }
    }
    return null;
  }

  static String _stripCodeFence(String raw) {
    var s = raw.trim();
    if (s.startsWith('```')) {
      final lines = s.split('\n');
      if (lines.length > 2) {
        s = lines.sublist(1, lines.length - 1).join('\n').trim();
        if (s.endsWith('```')) {
          s = s.substring(0, s.length - 3).trim();
        }
      }
    }
    return s;
  }
}

class GeminiParseException implements Exception {
  const GeminiParseException(this.message);
  final String message;
  @override
  String toString() => message;
}
