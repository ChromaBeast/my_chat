import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;
import 'package:google_fonts/google_fonts.dart';
import '../widgets/blob_shape.dart';
import '../widgets/blob_shape.dart';
import '../controllers/live_chat_controller.dart';
import '../controllers/text_to_speech_controller.dart';

class LiveChatScreen extends GetView<LiveChatController> {
  const LiveChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Transparent scaffold to show noise background from NavigationScreen
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(
          'LIVE VOICE',
          style: GoogleFonts.spaceMono(
            fontWeight: FontWeight.bold,
            letterSpacing: 2.0,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white70),
            tooltip: 'Voice Settings',
            onPressed: () => _showVoiceSettings(context),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white70),
            onPressed: controller.clearChat,
            tooltip: 'Clear Chat',
          ),
        ],
      ),
      body: Column(
        children: [
          // Messages list
          Expanded(
            child: Obx(
              () => ListView.builder(
                reverse: true,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                itemCount: controller.messages.length,
                itemBuilder: (context, index) {
                  final message = controller.messages[index];
                  final isUser = message.isUser;
                  final text = (message.message as types.TextMessage).text;

                  return _MessageBubble(text: text, isUser: isUser);
                },
              ),
            ),
          ),

          // Current transcript display (Blob Style)
          Obx(() {
            final transcript = controller.currentTranscript.value;
            if (transcript.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: BlobShape(
                color: const Color(0xFF1A1A1A),
                borderColor: Colors.white.withValues(alpha: 0.1),
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: Text(
                    transcript,
                    style: GoogleFonts.spaceMono(
                      color: Colors.white70,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ),
            );
          }),

          // Status and mic button
          _BottomControls(controller: controller),
        ],
      ),
    );
  }

  void _showVoiceSettings(BuildContext context) {
    final ttsController = Get.find<TextToSpeechController>();

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.8,
        expand: false,
        builder: (_, scrollController) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Select Persona',
                style: GoogleFonts.spaceMono(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: DefaultTabController(
                length: 2,
                child: Column(
                  children: [
                    TabBar(
                      indicatorColor: Colors.redAccent,
                      labelColor: Colors.redAccent,
                      unselectedLabelColor: Colors.white54,
                      labelStyle: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                      ),
                      tabs: const [
                        Tab(text: 'Male Profiles'),
                        Tab(text: 'Female Profiles'),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _buildVoiceList(
                            ttsController.maleProfiles,
                            ttsController,
                          ),
                          _buildVoiceList(
                            ttsController.femaleProfiles,
                            ttsController,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVoiceList(
    List<Map<String, dynamic>> voices,
    TextToSpeechController ttsController,
  ) {
    if (voices.isEmpty) {
      return const Center(
        child: Text(
          "No profiles found",
          style: TextStyle(color: Colors.white54),
        ),
      );
    }
    return Obx(
      () => ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: voices.length,
        itemBuilder: (context, index) {
          final voice = voices[index];
          final name = voice['name'].toString();
          final isSelected = ttsController.selectedVoice.value == name;

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? Colors.redAccent.withValues(alpha: 0.2)
                  : Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: isSelected
                  ? Border.all(color: Colors.redAccent.withValues(alpha: 0.5))
                  : null,
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: isSelected
                    ? Colors.redAccent
                    : Colors.grey[800],
                child: Icon(Icons.person, color: Colors.white, size: 20),
              ),
              title: Text(
                'Persona ${index + 1}', // Abstract name like "Persona 1"
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                name, // Show actual system name as subtitle
                style: GoogleFonts.inter(color: Colors.white54, fontSize: 12),
              ),
              trailing: isSelected
                  ? const Icon(Icons.check_circle, color: Colors.redAccent)
                  : null,
              onTap: () {
                ttsController.selectedVoice.value = name;
                Get.back();
              },
            ),
          );
        },
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final String text;
  final bool isUser;

  const _MessageBubble({required this.text, required this.isUser});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: isUser ? Colors.white : const Color(0xFF1A1A1A), // Charcoal
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: isUser
                ? const Radius.circular(20)
                : const Radius.circular(4),
            bottomRight: isUser
                ? const Radius.circular(4)
                : const Radius.circular(20),
          ),
          border: isUser
              ? null
              : Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Text(
          text,
          style: GoogleFonts.inter(
            color: isUser ? Colors.black : Colors.white,
            fontWeight: isUser ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _BottomControls extends StatelessWidget {
  final LiveChatController controller;

  const _BottomControls({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        20,
        20,
        20,
        40,
      ), // Extra bottom padding for floating nav clearance
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: 0),
            Colors.black.withValues(alpha: 0.8),
            Colors.black,
          ],
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Status indicator
            Obx(() {
              String status = 'TAP TO SPEAK';
              IconData icon = Icons.mic_none;
              Color color = Colors.white54;

              if (controller.isListening.value) {
                status = 'LISTENING...';
                icon = Icons.mic;
                color = Colors.redAccent;
              } else if (controller.isProcessing.value) {
                status = 'THINKING...';
                icon = Icons.psychology;
                color = Colors.white;
              } else if (controller.isSpeaking.value) {
                status = 'SPEAKING...';
                icon = Icons.volume_up;
                color = Colors.greenAccent;
              }

              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 16, color: color),
                  const SizedBox(width: 8),
                  Text(
                    status,
                    style: GoogleFonts.spaceMono(
                      color: color,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              );
            }),
            const SizedBox(height: 24),

            // Mic button
            Obx(() {
              final isActive = controller.isListening.value;
              final isDisabled =
                  controller.isProcessing.value || controller.isSpeaking.value;

              return GestureDetector(
                onTap: isDisabled ? null : controller.toggleListening,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: isActive ? 90 : 80,
                  height: isActive ? 90 : 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDisabled
                        ? const Color(0xFF2A2A2A)
                        : isActive
                        ? Colors.redAccent
                        : Colors.white,
                    boxShadow: isActive
                        ? [
                            BoxShadow(
                              color: Colors.redAccent.withValues(alpha: 0.4),
                              blurRadius: 30,
                              spreadRadius: 10,
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: Colors.white.withValues(alpha: 0.2),
                              blurRadius: 20,
                              spreadRadius: 0,
                            ),
                          ],
                  ),
                  child: Icon(
                    isActive ? Icons.stop : Icons.mic,
                    size: isActive ? 40 : 32,
                    color: isDisabled
                        ? Colors.white38
                        : isActive
                        ? Colors.white
                        : Colors.black,
                  ),
                ),
              );
            }),
            const SizedBox(height: 80), // Clearance for FloatingNavBar
          ],
        ),
      ),
    );
  }
}
