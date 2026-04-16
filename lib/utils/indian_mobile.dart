/// Indian mobile: optional empty, or 10 digits starting with 6–9.
/// Accepts pasted values with optional leading `91` / `+91`.
/// [isValidOptionalLoose] / [storageForRegistration] also allow 11-digit ASR-style runs.
class IndianMobile {
  IndianMobile._();

  static final _tenDigit = RegExp(r'^[6-9]\d{9}$');
  static final _elevenDigit = RegExp(r'^[6-9]\d{10}$');
  static final _twelveWith91 = RegExp(r'^91[6-9]\d{9}$');

  /// Keeps only digits; if 12 digits start with `91`, uses the last 10.
  static String normalizeDigits(String raw) {
    var d = raw.replaceAll(RegExp(r'\D'), '');
    if (d.length == 12 && d.startsWith('91')) {
      d = d.substring(2);
    }
    return d;
  }

  /// Strict: 10-digit Indian mobile after normalizing `91` prefix.
  static bool isValidOptional(String? raw) {
    if (raw == null || raw.trim().isEmpty) return true;
    return _tenDigit.hasMatch(normalizeDigits(raw));
  }

  /// Loose: empty, or 10-digit national, 11-digit ASR-style, or `91` + 10 digits (12 chars).
  static bool isValidOptionalLoose(String? raw) {
    if (raw == null || raw.trim().isEmpty) return true;
    final d = raw.replaceAll(RegExp(r'\D'), '');
    if (d.isEmpty) return false;
    if (_twelveWith91.hasMatch(d)) return true;
    if (_tenDigit.hasMatch(d)) return true;
    if (_elevenDigit.hasMatch(d)) return true;
    return false;
  }

  /// Digit-only string looks like an Indian mobile segment (speech / paste).
  static bool looksLikeIndianMobileDigits(String digitsOnly) {
    if (digitsOnly.isEmpty) return false;
    if (_twelveWith91.hasMatch(digitsOnly)) return true;
    if (_tenDigit.hasMatch(digitsOnly)) return true;
    if (_elevenDigit.hasMatch(digitsOnly)) return true;
    return false;
  }

  /// Returns `null` when empty or invalid; otherwise 10-digit string for storage.
  static String? storageDigits(String? raw) {
    final d = normalizeDigits(raw ?? '');
    if (d.isEmpty) return null;
    if (!_tenDigit.hasMatch(d)) return null;
    return d;
  }

  /// For DB insert: canonical 10 digits when possible; keeps 11-digit ASR verbatim.
  static String? storageForRegistration(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final d = raw.replaceAll(RegExp(r'\D'), '');
    if (d.isEmpty) return null;
    if (_twelveWith91.hasMatch(d)) return d.substring(2);
    if (_tenDigit.hasMatch(d)) return d;
    if (_elevenDigit.hasMatch(d)) return d;
    return null;
  }
}
