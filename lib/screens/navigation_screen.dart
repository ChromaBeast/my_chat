import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/navigation_controller.dart';
import '../controllers/speech_to_text_controller.dart';
import 'chat_screen.dart';
import 'image_generation_screen.dart';
import 'text_to_speech_screen.dart';
import 'speech_to_text_screen.dart';
import 'profile_screen.dart';
import 'live_chat_screen.dart';
import '../widgets/floating_nav_bar.dart';
import '../widgets/noise_background.dart';

class NavigationScreen extends GetView<NavigationController> {
  const NavigationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      const ChatScreenTabView(),
      const ImageGenerationScreen(),
      const LiveChatScreen(), // Replaces empty center slot
      const TextToSpeechScreen(), // Using History icon for now but maps to TTS? User logic check needed, mapping TTS to history icon for now.
      const SpeechToTextScreen(), // Settings or similar?
      const ProfileScreen(),
    ];
    // Map icons: Chat (0), Image (1), Live (2), History/TTS (3), Settings/STT (4), Profile (5)
    // The FloatingNavBar has indices 0, 1, 2, 3, 5 based on icons roughly.
    // 0: Chat
    // 1: Image
    // 2: Live
    // 3: History (Mapping to TTS based on list order? Or TextToSpeechScreen) -> Let's map to index 3 (TTS)
    // 5: Profile -> index 5
    // Note: The controller probably manages index 0-5.

    Get.lazyPut<SpeechToTextController>(() => SpeechToTextController());

    return Scaffold(
      backgroundColor: Colors.black, // Match monochrome theme base
      body: NoiseBackground(
        child: Stack(
          children: [
            // Active Screen
            Obx(() => screens[controller.selectedIndex.value]),

            // Floating Nav Bar
            Positioned(
              bottom: 30,
              left: 24,
              right: 24,
              child: Obx(
                () => FloatingNavBar(
                  selectedIndex: controller.selectedIndex.value,
                  onTap: (index) {
                    controller.changeIndex(index);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
