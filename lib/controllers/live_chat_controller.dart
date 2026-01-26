import 'package:get/get.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;
import '../models/chat_message_model.dart';
import '../services/cloudflare_ai_service.dart';
import '../controllers/speech_to_text_controller.dart';
import '../controllers/text_to_speech_controller.dart';
import 'dart:developer' as developer;

/// Controller for real-time voice-based live chat
/// Coordinates STT → AI → TTS pipeline for seamless voice conversation
class LiveChatController extends GetxController {
  late final CloudflareAIService _aiService;
  late final SpeechToTextController _sttController;
  late final TextToSpeechController _ttsController;

  final RxList<ChatMessageModel> messages = <ChatMessageModel>[].obs;
  final RxBool isListening = false.obs;
  final RxBool isProcessing = false.obs;
  final RxBool isSpeaking = false.obs;
  final RxString currentTranscript = ''.obs;

  static const String _userId = 'user';
  static const String _botId = 'assistant';
  static const String _userName = 'You';
  static const String _botName = 'AI';

  @override
  void onInit() {
    super.onInit();
    _aiService = Get.find<CloudflareAIService>();
    _sttController = Get.find<SpeechToTextController>();
    _ttsController = Get.find<TextToSpeechController>();

    // Listen to speech recognition results
    ever(_sttController.recognizedText, _onSpeechRecognized);
    ever(_sttController.isListening, (listening) {
      isListening.value = listening;
    });

    // Add welcome message
    final welcomeMessage = ChatMessageModel.fromBot(
      text: 'Tap the microphone to start talking with me!',
      botId: _botId,
      botName: _botName,
    );
    messages.insert(0, welcomeMessage);
  }

  void _onSpeechRecognized(String text) {
    currentTranscript.value = text;
  }

  /// Start listening for voice input
  Future<void> startListening() async {
    if (isListening.value || isProcessing.value || isSpeaking.value) return;

    // Stop any ongoing TTS
    await _ttsController.stop();

    currentTranscript.value = '';
    _sttController.recognizedText.value = '';
    await _sttController.listen();
  }

  /// Stop listening and process the recognized speech
  Future<void> stopListening() async {
    if (!isListening.value) return;

    await _sttController.speech.stop();

    final text = currentTranscript.value.trim();
    if (text.isEmpty) return;

    await _processUserMessage(text);
  }

  /// Toggle listening state
  Future<void> toggleListening() async {
    if (isListening.value) {
      await stopListening();
    } else {
      await startListening();
    }
  }

  Future<void> _processUserMessage(String text) async {
    if (text.isEmpty) return;

    try {
      isProcessing.value = true;
      currentTranscript.value = '';

      // Add user message
      final userMessage = ChatMessageModel.fromUser(
        text: text,
        userId: _userId,
        userName: _userName,
      );
      messages.insert(0, userMessage);

      // Prepare conversation history
      final history = messages.reversed.map((m) {
        final role = m.isUser ? 'user' : 'assistant';
        final content = (m.message as types.TextMessage).text;
        return {'role': role, 'content': content};
      }).toList();

      // Create bot message placeholder
      final botMessage = ChatMessageModel.fromBot(
        text: '',
        botId: _botId,
        botName: _botName,
      );
      messages.insert(0, botMessage);

      // Stream AI response
      String fullResponse = '';
      final stream = _aiService.getChatCompletion(history);
      await for (final chunk in stream) {
        botMessage.appendContent(chunk);
        fullResponse += chunk;
        messages.refresh();
      }

      developer.log('AI Response: $fullResponse', name: 'LiveChat');

      // Speak the response
      isProcessing.value = false;
      isSpeaking.value = true;
      await _ttsController.speakWithLocale(fullResponse, locale: 'en-US');
      isSpeaking.value = false;
    } catch (e) {
      developer.log('Error in live chat: $e', name: 'LiveChat/Error', error: e);
      final errorMessage = ChatMessageModel.fromBot(
        text: 'Sorry, I encountered an error. Please try again.',
        botId: _botId,
        botName: _botName,
      );
      messages.insert(0, errorMessage);
      isProcessing.value = false;
      isSpeaking.value = false;
    }
  }

  /// Clear chat and reset state
  void clearChat() {
    messages.clear();
    _aiService.conversationHistory.clear();
    _aiService.conversationHistory.add({
      'role': 'system',
      'content':
          'You are a helpful AI assistant. Keep responses concise and conversational since they will be spoken aloud.',
    });

    final welcomeMessage = ChatMessageModel.fromBot(
      text: 'Tap the microphone to start talking with me!',
      botId: _botId,
      botName: _botName,
    );
    messages.insert(0, welcomeMessage);
  }

  @override
  void onClose() {
    _sttController.speech.stop();
    _ttsController.stop();
    messages.clear();
    super.onClose();
  }
}
