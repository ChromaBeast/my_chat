import 'package:get/get.dart';
import '../controllers/chat_controller.dart';
import '../controllers/image_generation_controller.dart';
import '../controllers/navigation_controller.dart';
import '../controllers/text_to_speech_controller.dart';
import '../controllers/live_chat_controller.dart';
import '../services/cloudflare_ai_service.dart';

class NavigationBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(NavigationController());
    Get.put(CloudflareAIService());
    Get.put(ChatController());
    Get.put(ImageGenerationController());
    Get.put(TextToSpeechController());
    Get.lazyPut<LiveChatController>(() => LiveChatController());
  }
}
