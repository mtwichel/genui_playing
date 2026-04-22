import 'package:genui/genui.dart' as genui;
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:logging/logging.dart';

/// Bridges `package:google_generative_ai` to a `genui.Conversation`.
///
/// Owns the [GenerativeModel], `genui.SurfaceController`,
/// `genui.A2uiTransportAdapter` and `genui.Conversation`. Callers pump user
/// messages in via [sendUserMessage] and observe the resulting surfaces by
/// listening to `conversation.events`.
class GeminiGenUiService {
  GeminiGenUiService({
    required String apiKey,
    required this.systemPrompt,
    required genui.Catalog catalog,
    String modelId = 'gemini-2.5-flash',
  }) : _model = GenerativeModel(
         model: modelId,
         apiKey: apiKey,
         systemInstruction: Content.system(systemPrompt),
       ) {
    _controller = genui.SurfaceController(catalogs: [catalog]);
    _transport = genui.A2uiTransportAdapter(onSend: _handleSend);
    _conversation = genui.Conversation(
      controller: _controller,
      transport: _transport,
    );
  }

  /// The system prompt handed to Gemini.
  final String systemPrompt;

  final GenerativeModel _model;
  final List<Content> _history = [];
  final Logger _log = Logger('GeminiGenUiService');
  bool _disposed = false;

  late final genui.SurfaceController _controller;
  late final genui.A2uiTransportAdapter _transport;
  late final genui.Conversation _conversation;

  genui.SurfaceController get controller => _controller;
  genui.A2uiTransportAdapter get transport => _transport;
  genui.Conversation get conversation => _conversation;

  /// Dispatches [text] as a user turn and streams Gemini's response into the
  /// `genui.Conversation`.
  Future<void> sendUserMessage(String text) {
    return _conversation.sendRequest(genui.ChatMessage.user(text));
  }

  Future<void> _handleSend(genui.ChatMessage message) async {
    final userContent = Content.text(message.text);
    _history.add(userContent);

    final responseStream = _model.generateContentStream(_history);
    final modelBuffer = StringBuffer();
    try {
      await for (final chunk in responseStream) {
        if (_disposed) break;
        final chunkText = chunk.text;
        if (chunkText == null || chunkText.isEmpty) continue;
        modelBuffer.write(chunkText);
        _transport.addChunk(chunkText);
      }
    } on Object catch (error, stackTrace) {
      _log.severe('Gemini stream failed', error, stackTrace);
      rethrow;
    }
    if (!_disposed) {
      _history.add(Content.model([TextPart(modelBuffer.toString())]));
    }
  }

  void dispose() {
    _disposed = true;
    _conversation.dispose();
    _controller.dispose();
    _transport.dispose();
  }
}
