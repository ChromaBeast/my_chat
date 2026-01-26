import 'package:get/get.dart';
import '../controllers/live_chat_controller.dart';
import '../controllers/speech_to_text_controller.dart';
import '../controllers/text_to_speech_controller.dart';
import '../services/cloudflare_ai_service.dart';

class LiveChatBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SpeechToTextController>(() => SpeechToTextController());
    Get.lazyPut<TextToSpeechController>(() => TextToSpeechController());
    Get.lazyPut<CloudflareAIService>(() => CloudflareAIService());
    Get.lazyPut<LiveChatController>(() => LiveChatController());
  }
}
