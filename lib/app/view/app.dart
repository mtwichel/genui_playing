import 'package:flutter/material.dart';
import 'package:genui_playing/home/home.dart';
import 'package:genui_playing/l10n/l10n.dart';

class App extends StatelessWidget {
  const App({super.key});

  static const _geminiApiKey = String.fromEnvironment('GEMINI_API_KEY');

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        appBarTheme: AppBarTheme(
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        ),
        useMaterial3: true,
      ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const HomePage(apiKey: _geminiApiKey),
    );
  }
}
