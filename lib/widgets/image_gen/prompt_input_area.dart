import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import '../../controllers/image_generation_controller.dart';
import '../../theme.dart';
import 'option_chip.dart';

/// Prompt input area with text field and quick settings
class PromptInputArea extends GetView<ImageGenerationController> {
  final VoidCallback onOptionsPressed;

  const PromptInputArea({super.key, required this.onOptionsPressed});

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colors;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 130),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          top: BorderSide(color: colors.outline.withValues(alpha: 0.2)),
        ),
        boxShadow: [
          BoxShadow(
            color: colors.surface,
            blurRadius: 20,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Prompt Input
          Container(
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.outline.withValues(alpha: 0.2)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller.promptController,
                    cursorColor: colors.primary,
                    style: GoogleFonts.inter(color: colors.primary),
                    decoration: InputDecoration(
                      hintText: 'Describe your dream...',
                      hintStyle: GoogleFonts.inter(
                        color: colors.onSurfaceVariant.withValues(alpha: 0.5),
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    maxLines: 1,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.arrow_upward, color: colors.primary),
                  onPressed: () => controller.generateImage(),
                  style: IconButton.styleFrom(
                    backgroundColor: colors.primary.withValues(alpha: 0.1),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Quick Settings
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Obx(
              () => Row(
                children: [
                  OptionChip(
                    label: controller.selectedSize.value,
                    icon: Icons.aspect_ratio,
                    height: 36,
                    onTap: onOptionsPressed,
                  ),
                  const SizedBox(width: 8),
                  OptionChip(
                    label: 'Style',
                    icon: Icons.palette_outlined,
                    height: 36,
                    onTap: onOptionsPressed,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
