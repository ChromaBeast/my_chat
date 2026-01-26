import 'package:flutter/material.dart';
import 'package:flutter_markdown_selectionarea/flutter_markdown.dart';

class MessageBubble extends StatelessWidget {
  final String text;
  final bool isUser;

  const MessageBubble({super.key, required this.text, required this.isUser});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;

    // Use text directly for Markdown rendering, trimming whitespace.
    final cleanText = text.trim();

    final backgroundColor = isUser
        ? theme.colorScheme.primary
        : (isLight ? Colors.grey.shade100 : Colors.grey.shade900);

    final textColor = isUser ? theme.colorScheme.onPrimary : Colors.white;

    return Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.75,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(isUser ? 16 : 4),
          topRight: Radius.circular(isUser ? 4 : 16),
          bottomLeft: const Radius.circular(16),
          bottomRight: const Radius.circular(16),
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SelectionArea(
        child: MarkdownBody(
          data: cleanText,
          shrinkWrap: true,
          styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
            p: TextStyle(fontSize: 15, color: textColor, height: 1.4),
            strong: TextStyle(fontWeight: FontWeight.bold, color: textColor),
            em: TextStyle(fontStyle: FontStyle.italic, color: textColor),
            h1: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: textColor,
              height: 1.8,
            ),
            h2: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: textColor,
              height: 1.8,
            ),
            h3: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textColor,
              height: 1.8,
            ),
            blockquote: TextStyle(
              fontSize: 15,
              fontStyle: FontStyle.italic,
              color: textColor.withValues(alpha: 0.9),
              height: 1.5,
            ),
            code: TextStyle(
              fontFamily: 'monospace',
              fontSize: 14,
              color: textColor,
              backgroundColor: isUser
                  ? theme.colorScheme.primary.withValues(alpha: 0.3)
                  : Colors.grey.shade200.withValues(
                      alpha: 0.2,
                    ), // Added alpha for better dark mode look
              height: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}
