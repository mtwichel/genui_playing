import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:genui/genui.dart' as genui;
import 'package:genui_playing/genui/genui.dart';
import 'package:logging/logging.dart';

part 'home_state.dart';

/// Owns a [GeminiGenUiService] and drives a single GenUI home surface.
class HomeCubit extends Cubit<HomeState> {
  HomeCubit({required GeminiGenUiService service})
    : _service = service,
      super(const HomeInitial()) {
    _eventsSub = _service.conversation.events.listen(_onEvent);
  }

  /// Opens a service for the given [apiKey] and starts a cubit around it.
  ///
  /// Uses [AppCatalog.build] and the bundled [_systemPrompt].
  factory HomeCubit.fromApiKey(String apiKey) {
    final service = GeminiGenUiService(
      apiKey: apiKey,
      systemPrompt: _systemPrompt,
      catalog: AppCatalog.build(),
    );
    return HomeCubit(service: service);
  }

  final GeminiGenUiService _service;
  final Logger _log = Logger('HomeCubit');
  StreamSubscription<genui.ConversationEvent>? _eventsSub;

  /// Exposes the underlying service so views can resolve a
  /// [genui.SurfaceContext] for the current surface.
  GeminiGenUiService get service => _service;

  /// Requests a new Gemini-composed home surface.
  Future<void> refresh() async {
    if (state is HomeLoading) return;
    emit(const HomeLoading());
    try {
      await _service.sendUserMessage(_userTurnPrompt);
    } on Object catch (error, stackTrace) {
      _log.severe('Refresh failed', error, stackTrace);
      if (!isClosed) emit(HomeError(error.toString()));
    }
  }

  void _onEvent(genui.ConversationEvent event) {
    switch (event) {
      case genui.ConversationSurfaceAdded(:final surfaceId):
        emit(HomeReady(surfaceId));
      case genui.ConversationError(:final error):
        _log.warning('Conversation error', error);
        if (state is! HomeReady) {
          emit(HomeError(error.toString()));
        }
      case genui.ConversationComponentsUpdated():
      case genui.ConversationSurfaceRemoved():
      case genui.ConversationContentReceived():
      case genui.ConversationWaiting():
        break;
    }
  }

  @override
  Future<void> close() async {
    await _eventsSub?.cancel();
    _service.dispose();
    await super.close();
  }
}

const _systemPrompt = '''
You are composing a Flutter home screen from a widget catalog.
Render a simple, pleasant greeting screen. Use a Column with a short header,
one friendly body line, and 1-3 content cards picked from the catalog.
Keep the design calm, warm, and uncluttered.
When you cannot express something with the catalog, use the FeatureRequest
component rather than making up a widget.
''';

const _userTurnPrompt = 'Compose a home screen for a new visitor.';
