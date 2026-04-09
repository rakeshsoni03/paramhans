import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:temple_visitor_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/repository_provider.dart';
import '../../widgets/language_menu_button.dart';

class VisitEntryScreen extends ConsumerStatefulWidget {
  const VisitEntryScreen({super.key, required this.visitorId});

  final int visitorId;

  @override
  ConsumerState<VisitEntryScreen> createState() => _VisitEntryScreenState();
}

class _VisitEntryScreenState extends ConsumerState<VisitEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _males = TextEditingController(text: '0');
  final _females = TextEditingController(text: '0');
  final _boys = TextEditingController(text: '0');
  final _girls = TextEditingController(text: '0');
  bool _saving = false;

  @override
  void dispose() {
    _males.dispose();
    _females.dispose();
    _boys.dispose();
    _girls.dispose();
    super.dispose();
  }

  int _parse(String s) => int.tryParse(s.trim()) ?? 0;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref.read(visitorRepositoryProvider).logVisit(
            visitorId: widget.visitorId,
            adultMales: _parse(_males.text),
            adultFemales: _parse(_females.text),
            childBoys: _parse(_boys.text),
            childGirls: _parse(_girls.text),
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
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _IntField(
                controller: _males,
                label: l10n.adultMales,
              ),
              const SizedBox(height: 12),
              _IntField(
                controller: _females,
                label: l10n.adultFemales,
              ),
              const SizedBox(height: 12),
              _IntField(
                controller: _boys,
                label: l10n.childBoys,
              ),
              const SizedBox(height: 12),
              _IntField(
                controller: _girls,
                label: l10n.childGirls,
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
    );
  }
}

class _IntField extends StatelessWidget {
  const _IntField({required this.controller, required this.label});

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
