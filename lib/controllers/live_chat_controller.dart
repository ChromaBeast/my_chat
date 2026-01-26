import 'package:get/get.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;
import '../models/chat_message_model.dart';
import '../services/cloudflare_ai_service.dart';
import '../models/chat_session_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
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
    ever(_sttController.isListening, (listening) async {
      isListening.value = listening;

      // Auto-submit when listening stops (silence detected)
      if (!listening &&
          currentTranscript.value.isNotEmpty &&
          !isProcessing.value &&
          !isSpeaking.value) {
        // Debounce slightly or just process
        final text = currentTranscript.value;
        // Check if we should process (maybe explicit stop vs silence?)
        // speech_to_text stops on silence automatically.
        await _processUserMessage(text);
      }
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
    // Check processing only. Allow interruption if speaking.
    if (isListening.value || isProcessing.value) return;

    // Stop any ongoing TTS immediately (Barge-in)
    if (isSpeaking.value) {
      await _ttsController.stop();
      isSpeaking.value = false;
    }

    // Also stop any queued TTS just in case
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
      // Speak the response
      isProcessing.value = false;
      isSpeaking.value = true;
      // Using speakWithLocale without hardcoded locale allows TextToSpeechController
      // to use the user's selectedVoice if set.
      await _ttsController.speakWithLocale(fullResponse);
      isSpeaking.value = false;

      // Continuous Conversation Mode: Auto-restart listening
      // Brief delay to avoid capturing TTS echo if using speaker
      if (!isListening.value) {
        // Ensure user didn't manually stop
        developer.log('Auto-restarting microphone...', name: 'LiveChat');
        await Future.delayed(
          const Duration(milliseconds: 800),
        ); // Increased delay slightly
        try {
          await startListening();
          developer.log('Microphone restarted successfully', name: 'LiveChat');
        } catch (e) {
          developer.log(
            'Failed to auto-restart microphone: $e',
            name: 'LiveChat/Error',
          );
        }
      }
    } catch (e) {
      developer.log('Error in live chat: $e', name: 'LiveChat/Error', error: e);
      final errorMessage = ChatMessageModel.fromBot(
        text: 'Sorry, I encountered an error. Please try again.',
        botId: _botId,
        botName: _botName,
      );
      messages.insert(0, errorMessage);
      messages.refresh(); // Ensure UI updates
      isProcessing.value = false;
      isSpeaking.value = false;

      // Even on error, try to restart listening if it was a minor error?
      // Maybe not, better to let user retry.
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

  /// Save the current session to Firestore
  Future<void> saveSession() async {
    // Only save if we have messages (excluding the initial welcome message if that's all there is)
    // The welcome message is inserted at index 0 initially, but new messages are inserted at 0.
    // So if length > 1, we likely have user interactions.
    // Or check if any message is from user.
    final hasUserMessage = messages.any((m) => m.isUser);

    if (!hasUserMessage) {
      developer.log('No user messages to save.', name: 'LiveChat');
      return;
    }

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final sessionId = const Uuid().v4();
      final title = _generateSessionTitle();

      final session = ChatSessionModel(
        id: sessionId,
        title: title,
        timestamp: DateTime.now(),
        messages: messages.toList(), // Save all messages
        userId: user.uid,
        sessionType: 'voice',
      );

      await FirebaseFirestore.instance
          .collection('chat_sessions')
          .doc(sessionId)
          .set(session.toMap());

      developer.log('Voice session saved: $sessionId', name: 'LiveChat');

      // Notify user? Maybe just silent save.
    } catch (e) {
      developer.log('Error saving session: $e', name: 'LiveChat/Error');
    }
  }

  String _generateSessionTitle() {
    // Try to find the first user message
    try {
      final firstUserMsg = messages.lastWhere((m) => m.isUser);
      final text = (firstUserMsg.message as types.TextMessage).text;
      // Truncate
      return text.length > 30 ? '${text.substring(0, 30)}...' : text;
    } catch (_) {
      return 'Voice Session ${DateTime.now().toString().split('.')[0]}';
    }
  }

  @override
  void onClose() {
    // Auto-save on close
    saveSession();

    _sttController.speech.stop();
    _ttsController.stop();
    messages.clear();
    super.onClose();
  }
}
