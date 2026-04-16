import 'dart:math' as math;

import 'gemini_form_parser.dart';
import 'heuristic_form_parser.dart';

/// Orchestrates optional Gemini + offline heuristics.
class FormFillCoordinator {
  FormFillCoordinator._();

  static String _emptySpeechMessage() =>
      'No speech detected. Tap the mic, speak clearly, then wait a moment — or tap Stop when finished.';

  /// [apiKey] null or empty → heuristics only (no network).
  static Future<ParsedFormFields> parseRegistration(
    String transcript,
    String? apiKey,
  ) async {
    final t = transcript.trim();
    if (t.isEmpty) {
      throw GeminiParseException(_emptySpeechMessage());
    }

    final heur = HeuristicFormParser.parseRegistration(t);
    ParsedFormFields? gemini;

    final key = apiKey?.trim();
    if (key != null && key.isNotEmpty) {
      try {
        gemini = await GeminiFormParser(apiKey: key).parseRegistration(t);
      } catch (_) {}
    }

    if (gemini != null) {
      return _mergeRegistration(gemini, heur);
    }

    if (_registrationHasData(heur)) {
      return heur;
    }

    return ParsedFormFields(description: t);
  }

  static Future<ParsedFormFields> parseVisit(
    String transcript,
    String? apiKey,
  ) async {
    final t = transcript.trim();
    if (t.isEmpty) {
      throw GeminiParseException(_emptySpeechMessage());
    }

    final heur = HeuristicFormParser.parseVisit(t);
    ParsedFormFields? gemini;

    final key = apiKey?.trim();
    if (key != null && key.isNotEmpty) {
      try {
        gemini = await GeminiFormParser(apiKey: key).parseVisit(t);
      } catch (_) {}
    }

    if (gemini != null) {
      return _mergeVisit(gemini, heur);
    }

    if (heur.male > 0 || heur.female > 0 || heur.other > 0) {
      return heur;
    }

    return ParsedFormFields(description: t);
  }

  static bool _registrationHasData(ParsedFormFields p) =>
      (p.name != null && p.name!.trim().isNotEmpty) ||
      (p.place != null && p.place!.trim().isNotEmpty) ||
      (p.mobile != null && p.mobile!.trim().isNotEmpty) ||
      p.male > 0 ||
      p.female > 0 ||
      p.other > 0 ||
      (p.description != null && p.description!.trim().isNotEmpty);

  static ParsedFormFields _mergeRegistration(
    ParsedFormFields g,
    ParsedFormFields h,
  ) {
    return ParsedFormFields(
      name: _pickStr(g.name, h.name),
      place: _pickStr(g.place, h.place),
      mobile: _pickStr(g.mobile, h.mobile),
      male: math.max(g.male, h.male),
      female: math.max(g.female, h.female),
      other: math.max(g.other, h.other),
      description: _mergeDescription(g.description, h.description),
    );
  }

  static ParsedFormFields _mergeVisit(ParsedFormFields g, ParsedFormFields h) {
    return ParsedFormFields(
      male: math.max(g.male, h.male),
      female: math.max(g.female, h.female),
      other: math.max(g.other, h.other),
      description: _mergeDescription(g.description, h.description),
    );
  }

  /// Keeps both Gemini and heuristic narrative when both are non-empty.
  static String? _mergeDescription(String? g, String? h) {
    final a = g?.trim() ?? '';
    final b = h?.trim() ?? '';
    if (a.isEmpty) return b.isEmpty ? null : h;
    if (b.isEmpty) return g;
    if (a == b) return g;
    return '$g\n$h';
  }

  static String? _pickStr(String? a, String? b) {
    final ta = a?.trim() ?? '';
    if (ta.isNotEmpty) return a;
    final tb = b?.trim() ?? '';
    if (tb.isNotEmpty) return b;
    return null;
  }
}
