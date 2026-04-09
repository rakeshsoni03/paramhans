import 'package:flutter/material.dart';
import 'package:temple_visitor_app/l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/app_theme.dart';
import 'core/locale_controller.dart';
import 'data/db_setup.dart';
import 'router/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupSqlite();
  final saved = await LocaleController.readSaved();

  runApp(
    ProviderScope(
      overrides: [
        localeProvider.overrideWith(
          (ref) => LocaleController(saved),
        ),
      ],
      child: const TempleApp(),
    ),
  );
}

class TempleApp extends ConsumerWidget {
  const TempleApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);
    final locale = ref.watch(localeProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: buildTempleTheme(brightness: Brightness.light),
      darkTheme: buildTempleTheme(brightness: Brightness.dark),
      themeMode: ThemeMode.system,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      localeResolutionCallback: (deviceLocale, supported) {
        final selected = locale;
        if (selected != null) {
          for (final s in supported) {
            if (s.languageCode == selected.languageCode) return s;
          }
        }
        if (deviceLocale != null) {
          for (final s in supported) {
            if (s.languageCode == deviceLocale.languageCode) return s;
          }
        }
        return supported.first;
      },
      routerConfig: router,
    );
  }
}
