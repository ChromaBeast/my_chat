import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import '../../theme.dart';

/// Displays loading animation with animated "Generating..." text
class ImageGenLoadingState extends StatelessWidget {
  const ImageGenLoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colors;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          LoadingAnimationWidget.inkDrop(color: colors.primary, size: 60),
          const SizedBox(height: 24),
          SizedBox(
            width: 250.0,
            child: DefaultTextStyle(
              style: GoogleFonts.spaceMono(
                fontSize: 14,
                color: colors.onSurfaceVariant,
              ),
              child: AnimatedTextKit(
                animatedTexts: [
                  TyperAnimatedText(
                    'Generating...',
                    speed: const Duration(milliseconds: 100),
                  ),
                  TyperAnimatedText(
                    'Dreaming...',
                    speed: const Duration(milliseconds: 100),
                  ),
                  TyperAnimatedText(
                    'Rendering...',
                    speed: const Duration(milliseconds: 100),
                  ),
                ],
                repeatForever: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
