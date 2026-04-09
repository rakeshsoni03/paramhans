import 'package:flutter/material.dart';
import 'package:temple_visitor_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/locale_controller.dart';

class LanguageMenuButton extends ConsumerWidget {
  const LanguageMenuButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final current = ref.watch(localeProvider);

    return PopupMenuButton<String>(
      icon: const Icon(Icons.language),
      tooltip: l10n.language,
      onSelected: (value) async {
        final notifier = ref.read(localeProvider.notifier);
        switch (value) {
          case 'en':
            await notifier.setLocale(const Locale('en'));
            break;
          case 'hi':
            await notifier.setLocale(const Locale('hi'));
            break;
          case 'system':
            await notifier.useSystemLocale();
            break;
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'en',
          child: Row(
            children: [
              if (current?.languageCode == 'en') const Icon(Icons.check, size: 18),
              if (current?.languageCode != 'en') const SizedBox(width: 18),
              const SizedBox(width: 8),
              Text(l10n.languageEnglish),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'hi',
          child: Row(
            children: [
              if (current?.languageCode == 'hi') const Icon(Icons.check, size: 18),
              if (current?.languageCode != 'hi') const SizedBox(width: 18),
              const SizedBox(width: 8),
              Text(l10n.languageHindi),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'system',
          child: Row(
            children: [
              if (current == null) const Icon(Icons.check, size: 18),
              if (current != null) const SizedBox(width: 18),
              const SizedBox(width: 8),
              Text(l10n.systemLocale),
            ],
          ),
        ),
      ],
    );
  }
}
