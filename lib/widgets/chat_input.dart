import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/speech_to_text_controller.dart';
import 'animated_dots.dart';
import '../theme.dart';

class ChatInput extends StatefulWidget {
  final Function(String) onSendPressed;
  final bool isLoading;

  const ChatInput({
    super.key,
    required this.onSendPressed,
    this.isLoading = false,
  });

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput> {
  final _textController = TextEditingController();
  bool _canSend = false;
  final FocusNode _focusNode = FocusNode();
  late final SpeechToTextController _sttController;

  @override
  void initState() {
    super.initState();
    _textController.addListener(_updateSendButton);
    _sttController = Get.put(SpeechToTextController(), tag: 'chatInput');
    ever<String>(_sttController.recognizedText, (text) {
      if (text.isNotEmpty) {
        setState(() {
          _textController.text = text;
          _textController.selection = TextSelection.fromPosition(
            TextPosition(offset: _textController.text.length),
          );
        });
      }
    });
  }

  void _updateSendButton() {
    final canSend = _textController.text.trim().isNotEmpty;
    if (canSend != _canSend) {
      setState(() => _canSend = canSend);
    }
  }

  void _handleSend() {
    if (_canSend && !widget.isLoading) {
      final message = _textController.text.trim();
      _textController.clear();
      widget.onSendPressed(message);
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    Get.delete<SpeechToTextController>(tag: 'chatInput');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Uses AppTheme static accessors as requested
    final colors = AppTheme.colors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colors.surface, // BackgroundBlack
        border: Border(
          top: BorderSide(
            color: colors.outline.withValues(alpha: 0.2), // BorderGrey
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest, // SurfaceCharcoal
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: colors.outline.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      focusNode: _focusNode,
                      enabled: !widget.isLoading,
                      decoration: InputDecoration(
                        hintText: widget.isLoading
                            ? 'Waiting...'
                            : 'Type a message',
                        hintStyle: TextStyle(
                          color: colors.onSurfaceVariant.withValues(
                            alpha: 0.5,
                          ), // TextGrey
                          fontSize: 15,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      style: TextStyle(
                        color: colors.primary, // PrimaryWhite
                        fontSize: 15,
                      ),
                      maxLines: 5,
                      minLines: 1,
                      textCapitalization: TextCapitalization.sentences,
                      onSubmitted: _canSend ? (_) => _handleSend() : null,
                      keyboardAppearance: Brightness.dark,
                    ),
                  ),
                  Obx(() {
                    if (_sttController.isListening.value) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: AnimatedDots(
                          color: colors.error, // AccentRed
                          size: 10,
                        ),
                      );
                    } else {
                      return IconButton(
                        icon: Icon(
                          Icons.mic,
                          color: colors.onSurfaceVariant, // TextGrey
                          size: 22,
                        ),
                        onPressed: widget.isLoading
                            ? null
                            : () async {
                                await _sttController.listen(localeId: 'en-IN');
                              },
                        splashRadius: 20,
                        tooltip: 'Speak',
                      );
                    }
                  }),
                  AnimatedOpacity(
                    opacity: _canSend && !widget.isLoading ? 1.0 : 0.3,
                    duration: const Duration(milliseconds: 200),
                    child: IconButton(
                      icon: Icon(
                        Icons.arrow_upward_rounded, // Changed to arrow style
                        color: colors.primary, // PrimaryWhite
                        size: 24,
                      ),
                      onPressed: _canSend ? _handleSend : null,
                      splashRadius: 20,
                      tooltip: 'Send',
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
