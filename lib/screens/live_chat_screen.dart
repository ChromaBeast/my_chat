import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;
import '../controllers/live_chat_controller.dart';

class LiveChatScreen extends GetView<LiveChatController> {
  const LiveChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Chat'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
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

                  return _MessageBubble(
                    text: text,
                    isUser: isUser,
                    colorScheme: colorScheme,
                  );
                },
              ),
            ),
          ),

          // Current transcript display
          Obx(() {
            final transcript = controller.currentTranscript.value;
            if (transcript.isEmpty) return const SizedBox.shrink();
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: colorScheme.surfaceContainerHighest,
              child: Text(
                transcript,
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
              ),
            );
          }),

          // Status and mic button
          _BottomControls(controller: controller, colorScheme: colorScheme),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final String text;
  final bool isUser;
  final ColorScheme colorScheme;

  const _MessageBubble({
    required this.text,
    required this.isUser,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isUser
              ? colorScheme.primary
              : colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isUser ? colorScheme.onPrimary : colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

class _BottomControls extends StatelessWidget {
  final LiveChatController controller;
  final ColorScheme colorScheme;

  const _BottomControls({required this.controller, required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Status indicator
            Obx(() {
              String status = 'Tap to speak';
              IconData icon = Icons.mic_none;
              Color color = colorScheme.onSurfaceVariant;

              if (controller.isListening.value) {
                status = 'Listening...';
                icon = Icons.mic;
                color = colorScheme.error;
              } else if (controller.isProcessing.value) {
                status = 'Thinking...';
                icon = Icons.psychology;
                color = colorScheme.primary;
              } else if (controller.isSpeaking.value) {
                status = 'Speaking...';
                icon = Icons.volume_up;
                color = colorScheme.tertiary;
              }

              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 16, color: color),
                  const SizedBox(width: 8),
                  Text(
                    status,
                    style: TextStyle(color: color, fontWeight: FontWeight.w500),
                  ),
                ],
              );
            }),
            const SizedBox(height: 16),

            // Mic button
            Obx(() {
              final isActive = controller.isListening.value;
              final isDisabled =
                  controller.isProcessing.value || controller.isSpeaking.value;

              return GestureDetector(
                onTap: isDisabled ? null : controller.toggleListening,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: isActive ? 80 : 64,
                  height: isActive ? 80 : 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDisabled
                        ? colorScheme.surfaceContainerHighest
                        : isActive
                        ? colorScheme.error
                        : colorScheme.primary,
                    boxShadow: isActive
                        ? [
                            BoxShadow(
                              color: colorScheme.error.withValues(alpha: 0.4),
                              blurRadius: 20,
                              spreadRadius: 4,
                            ),
                          ]
                        : null,
                  ),
                  child: Icon(
                    isActive ? Icons.stop : Icons.mic,
                    size: isActive ? 36 : 28,
                    color: isDisabled
                        ? colorScheme.onSurfaceVariant
                        : isActive
                        ? colorScheme.onError
                        : colorScheme.onPrimary,
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
