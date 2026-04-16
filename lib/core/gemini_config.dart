/// Pass at build time: `--dart-define=GEMINI_API_KEY=...`
String? geminiApiKeyFromEnvironment() {
  const k = String.fromEnvironment('GEMINI_API_KEY');
  return k.isEmpty ? null : k;
}
