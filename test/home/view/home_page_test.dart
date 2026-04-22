import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:genui_playing/home/home.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/helpers.dart';

class _MockHomeCubit extends MockCubit<HomeState> implements HomeCubit {}

void main() {
  group('HomePage', () {
    testWidgets('shows a missing API key message when apiKey is empty', (
      tester,
    ) async {
      await tester.pumpApp(const HomePage(apiKey: ''));
      expect(find.textContaining('GEMINI_API_KEY'), findsWidgets);
    });
  });

  group('HomeView', () {
    late HomeCubit cubit;

    setUp(() {
      cubit = _MockHomeCubit();
      when(() => cubit.refresh()).thenAnswer((_) async {});
    });

    testWidgets('renders a progress indicator while loading', (tester) async {
      when(() => cubit.state).thenReturn(const HomeLoading());
      await tester.pumpApp(
        BlocProvider.value(value: cubit, child: const HomeView()),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('renders the error message when in error state', (
      tester,
    ) async {
      when(() => cubit.state).thenReturn(const HomeError('nope'));
      await tester.pumpApp(
        BlocProvider.value(value: cubit, child: const HomeView()),
      );
      expect(find.text('nope'), findsOneWidget);
    });
  });
}
