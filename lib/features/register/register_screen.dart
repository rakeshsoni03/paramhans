import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:temple_visitor_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/repository_provider.dart';
import '../../widgets/language_menu_button.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key, this.initialQuery});

  final String? initialQuery;

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  final _place = TextEditingController();
  final _mobile = TextEditingController();
  final _males = TextEditingController(text: '0');
  final _females = TextEditingController(text: '0');
  final _boys = TextEditingController(text: '0');
  final _girls = TextEditingController(text: '0');
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initialQuery ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _place.dispose();
    _mobile.dispose();
    _males.dispose();
    _females.dispose();
    _boys.dispose();
    _girls.dispose();
    super.dispose();
  }

  int _parse(String s) => int.tryParse(s.trim()) ?? 0;

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    if (_name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorNameRequired)),
      );
      return;
    }
    if (_place.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.errorPlaceRequired)),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      final id = await ref.read(visitorRepositoryProvider).insertVisitor(
            name: _name.text,
            place: _place.text,
            mobile: _mobile.text,
            adultMales: _parse(_males.text),
            adultFemales: _parse(_females.text),
            childBoys: _parse(_boys.text),
            childGirls: _parse(_girls.text),
          );
      if (!mounted) return;
      context.go('/visitor/$id');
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
          onPressed: _saving
              ? null
              : () => context.canPop() ? context.pop() : context.go('/search'),
        ),
        title: Text(l10n.registerVisitor),
        actions: const [LanguageMenuButton()],
      ),
      body: Stack(
        children: [
          AbsorbPointer(
            absorbing: _saving,
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
              TextFormField(
                controller: _name,
                decoration: InputDecoration(labelText: l10n.nameLabel),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _place,
                decoration: InputDecoration(labelText: l10n.placeLabel),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _mobile,
                decoration: InputDecoration(
                  labelText: '${l10n.mobileLabel} (${l10n.optional})',
                ),
                keyboardType: TextInputType.phone,
              ),
              const Divider(height: 32),
              Text(l10n.logVisit, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              _IntField(controller: _males, label: l10n.adultMales),
              const SizedBox(height: 12),
              _IntField(controller: _females, label: l10n.adultFemales),
              const SizedBox(height: 12),
              _IntField(controller: _boys, label: l10n.childBoys),
              const SizedBox(height: 12),
              _IntField(controller: _girls, label: l10n.childGirls),
              const SizedBox(height: 24),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: _saving ? null : _save,
                child: _saving
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(l10n.saving),
                        ],
                      )
                    : Text(l10n.save),
              ),
            ],
              ),
            ),
          ),
          if (_saving)
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: LinearProgressIndicator(
                minHeight: 3,
                backgroundColor:
                    Theme.of(context).colorScheme.surfaceContainerHighest,
              ),
            ),
          if (_saving)
            Positioned(
              left: 16,
              right: 16,
              bottom: 24,
              child: Material(
                elevation: 2,
                borderRadius: BorderRadius.circular(12),
                color: Theme.of(context).colorScheme.surfaceContainerHigh,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.storage_outlined,
                        size: 20,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.savingRegisterHint,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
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
