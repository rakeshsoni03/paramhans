import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:temple_visitor_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../../core/gemini_config.dart';
import '../../data/repository_provider.dart';
import '../../services/form_fill_coordinator.dart';
import '../../services/gemini_form_parser.dart';
import '../../widgets/language_menu_button.dart';

class VisitEntryScreen extends ConsumerStatefulWidget {
  const VisitEntryScreen({super.key, required this.visitorId});

  final int visitorId;

  @override
  ConsumerState<VisitEntryScreen> createState() => _VisitEntryScreenState();
}

class _VisitEntryScreenState extends ConsumerState<VisitEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _males = TextEditingController();
  final _females = TextEditingController();
  final _other = TextEditingController();
  final _description = TextEditingController();
  bool _saving = false;

  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _speechReady = false;
  bool _listening = false;
  bool _parsing = false;
  String _liveTranscript = '';

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }

  Future<void> _initSpeech() async {
    final ok = await _speech.initialize(
      onStatus: (_) {},
      onError: (_) {},
    );
    if (mounted) setState(() => _speechReady = ok);
  }

  @override
  void dispose() {
    _males.dispose();
    _females.dispose();
    _other.dispose();
    _description.dispose();
    super.dispose();
  }

  int _parse(String s) => int.tryParse(s.trim()) ?? 0;

  void _applyParsed(ParsedFormFields p) {
    if (p.male != 0) _males.text = '${p.male}';
    if (p.female != 0) _females.text = '${p.female}';
    if (p.other != 0) _other.text = '${p.other}';
    if (p.description != null && p.description!.trim().isNotEmpty) {
      final next = p.description!.trim();
      final cur = _description.text.trim();
      _description.text = cur.isEmpty ? next : '$cur\n$next';
    }
  }

  Future<void> _toggleSpeakFill() async {
    final l10n = AppLocalizations.of(context)!;
    final geminiKey = geminiApiKeyFromEnvironment();
    if (!_speechReady) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Speech recognition unavailable')),
      );
      return;
    }
    if (_listening) {
      await _speech.stop();
      if (mounted) {
        setState(() {
          _listening = false;
          _liveTranscript = '';
        });
      }
      return;
    }

    setState(() {
      _listening = true;
      _liveTranscript = '';
    });
    var handled = false;
    await _speech.listen(
      onResult: (result) async {
        if (!mounted) return;
        if (!result.finalResult) {
          setState(() => _liveTranscript = result.recognizedWords);
          return;
        }
        if (handled) return;
        handled = true;
        await _speech.stop();
        if (!mounted) return;
        setState(() {
          _listening = false;
          _liveTranscript = '';
          _parsing = true;
        });
        try {
          final parsed = await FormFillCoordinator.parseVisit(
            result.recognizedWords,
            geminiKey,
          );
          if (!mounted) return;
          _applyParsed(parsed);
        } catch (e) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.geminiError('$e'))),
          );
        } finally {
          if (mounted) setState(() => _parsing = false);
        }
      },
      listenFor: const Duration(seconds: 60),
      pauseFor: const Duration(seconds: 5),
      listenOptions: stt.SpeechListenOptions(
        partialResults: true,
        cancelOnError: true,
        listenMode: stt.ListenMode.dictation,
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref.read(visitorRepositoryProvider).logVisit(
            visitorId: widget.visitorId,
            adultMales: _parse(_males.text),
            adultFemales: _parse(_females.text),
            otherCount: _parse(_other.text),
            description: _description.text.trim().isEmpty
                ? null
                : _description.text,
          );
      if (!mounted) return;
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasGemini = geminiApiKeyFromEnvironment() != null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: Text(l10n.logVisit),
        actions: const [LanguageMenuButton()],
      ),
      body: AbsorbPointer(
        absorbing: _saving,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.speakCardTitle,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.voiceOfflineNotice,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (hasGemini) ...[
                        const SizedBox(height: 6),
                        Text(
                          l10n.voiceGeminiNotice,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          FilledButton.tonalIcon(
                            onPressed:
                                (_saving || _parsing) ? null : _toggleSpeakFill,
                            icon: Icon(_listening ? Icons.stop : Icons.mic),
                            label: Text(
                              _listening
                                  ? l10n.stopListening
                                  : l10n.speakToFill,
                            ),
                          ),
                          if (_parsing) ...[
                            const SizedBox(width: 12),
                            const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (_listening)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            l10n.listening,
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ),
                      if (_liveTranscript.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            _liveTranscript,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    _OptionalIntField(
                      controller: _males,
                      label: l10n.adultMales,
                    ),
                    const SizedBox(height: 12),
                    _OptionalIntField(
                      controller: _females,
                      label: l10n.adultFemales,
                    ),
                    const SizedBox(height: 12),
                    _OptionalIntField(
                      controller: _other,
                      label: l10n.otherCountLabel,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _description,
                      decoration: InputDecoration(
                        labelText:
                            '${l10n.visitDescriptionLabel} (${l10n.optional})',
                        alignLabelWithHint: true,
                      ),
                      textCapitalization: TextCapitalization.sentences,
                      minLines: 2,
                      maxLines: 5,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _saving ? null : _save,
                      child: _saving
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.save),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionalIntField extends StatelessWidget {
  const _OptionalIntField({required this.controller, required this.label});

  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(labelText: label),
    );
  }
}
