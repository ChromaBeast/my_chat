import 'package:get/get.dart';
import '../controllers/chat_controller.dart';
import '../services/cloudflare_ai_service.dart';

class ChatBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(CloudflareAIService());
    Get.lazyPut<ChatController>(() => ChatController());
  }
}
