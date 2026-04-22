import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:genui/genui.dart' as genui;
import 'package:genui_playing/genui/genui.dart';
import 'package:genui_playing/home/home.dart';

/// Test service that exposes a real [genui.SurfaceController] + transport but
/// replays a canned A2UI message instead of calling Gemini.
class _FakeGeminiGenUiService implements GeminiGenUiService {
  _FakeGeminiGenUiService() {
    _controller = genui.SurfaceController(catalogs: [AppCatalog.build()]);
    _transport = genui.A2uiTransportAdapter(onSend: _handleSend);
    _conversation = genui.Conversation(
      controller: _controller,
      transport: _transport,
    );
  }

  late final genui.SurfaceController _controller;
  late final genui.A2uiTransportAdapter _transport;
  late final genui.Conversation _conversation;

  String? sentMessage;
  Exception? errorToThrow;

  Future<void> _handleSend(genui.ChatMessage message) async {
    sentMessage = message.text;
    final error = errorToThrow;
    if (error != null) {
      throw error;
    }
    _transport
      ..addChunk('''
```json
{"version": "v0.9", "createSurface": {"surfaceId": "s1", "catalogId": "basic_catalog"}}
```
''')
      ..addChunk('''
```json
{"version": "v0.9", "updateComponents": {"surfaceId": "s1", "components": [
  {"id": "root", "component": "Text", "text": "hello"}
]}}
```
''');
  }

  @override
  genui.Conversation get conversation => _conversation;
  @override
  genui.SurfaceController get controller => _controller;
  @override
  genui.A2uiTransportAdapter get transport => _transport;
  @override
  String get systemPrompt => 'test';

  @override
  Future<void> sendUserMessage(String text) =>
      _conversation.sendRequest(genui.ChatMessage.user(text));

  @override
  void dispose() {
    _conversation.dispose();
    _controller.dispose();
    _transport.dispose();
  }
}

void main() {
  group('HomeCubit', () {
    test('initial state is HomeInitial', () async {
      final cubit = HomeCubit(service: _FakeGeminiGenUiService());
      expect(cubit.state, const HomeInitial());
      await cubit.close();
    });

    blocTest<HomeCubit, HomeState>(
      'emits HomeLoading then HomeReady on refresh',
      build: () => HomeCubit(service: _FakeGeminiGenUiService()),
      act: (cubit) => cubit.refresh(),
      wait: const Duration(milliseconds: 200),
      expect: () => [const HomeLoading(), const HomeReady('s1')],
    );

    blocTest<HomeCubit, HomeState>(
      'emits HomeError when the service throws',
      build: () {
        final fake = _FakeGeminiGenUiService()
          ..errorToThrow = Exception('boom');
        return HomeCubit(service: fake);
      },
      act: (cubit) => cubit.refresh(),
      wait: const Duration(milliseconds: 200),
      expect: () => [const HomeLoading(), isA<HomeError>()],
    );

    blocTest<HomeCubit, HomeState>(
      'ignores a refresh while already loading',
      build: () => HomeCubit(service: _FakeGeminiGenUiService()),
      act: (cubit) async {
        final first = cubit.refresh();
        await cubit.refresh();
        await first;
      },
      wait: const Duration(milliseconds: 200),
      expect: () => [const HomeLoading(), const HomeReady('s1')],
    );
  });
}
