import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:genui_playing/home/home.dart';

class HomePage extends StatelessWidget {
  const HomePage({required this.apiKey, super.key});

  /// Gemini API key. Typically passed in via
  /// `--dart-define=GEMINI_API_KEY=...`.
  final String apiKey;

  @override
  Widget build(BuildContext context) {
    if (apiKey.isEmpty) {
      return const _MissingApiKeyView();
    }
    return BlocProvider(
      create: (_) {
        final cubit = HomeCubit.fromApiKey(apiKey);
        cubit.refresh().ignore();
        return cubit;
      },
      child: const HomeView(),
    );
  }
}

class _MissingApiKeyView extends StatelessWidget {
  const _MissingApiKeyView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('GenUI Playground')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.vpn_key_off, size: 48, color: theme.colorScheme.error),
              const SizedBox(height: 16),
              Text(
                'Missing GEMINI_API_KEY',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              const Text(
                'Run with --dart-define=GEMINI_API_KEY=<your key>.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
