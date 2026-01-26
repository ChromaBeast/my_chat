import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/text_to_speech_controller.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/section_header.dart';
import '../widgets/speak_button.dart';
import '../widgets/voice_selector.dart';
import '../theme.dart';

class TextToSpeechScreen extends GetView<TextToSpeechController> {
  const TextToSpeechScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.darkTheme;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              child: Image.asset('assets/logo.png', width: 24, height: 24),
            ),
            const SizedBox(width: 8),
            Text(
              'Text to Speech',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          // Scrollable Content
          Positioned.fill(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Voice Selection Section
                  const SectionHeader(title: 'Voice'),
                  const SizedBox(height: 12),
                  VoiceSelector(
                    voices: controller.voices,
                    selectedVoice: controller.selectedVoice,
                  ),

                  const SizedBox(height: 24),

                  // Text Input Section
                  const SectionHeader(title: 'Message'),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: CustomTextField(
                      controller: controller.textController,
                      labelText: 'Type something to speak...',
                      minLines: 6,
                      maxLines: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Floating Action Button
          Positioned(
            left: 20,
            right: 20,
            bottom: 110, // Sufficient clearance for the floating nav bar
            child: SpeakButton(
              isSpeaking: controller.isSpeaking,
              onSpeak: controller.speak,
            ),
          ),
        ],
      ),
    );
  }
}
