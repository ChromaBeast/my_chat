import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/image_generation_controller.dart';
import '../../theme.dart';
import 'option_chip.dart';

/// Shows the options bottom sheet for image generation settings
void showImageOptionsSheet(
  BuildContext context,
  ImageGenerationController controller,
) {
  final colors = AppTheme.colors;

  showModalBottomSheet(
    context: context,
    backgroundColor: colors.surfaceContainerHighest,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'OPTIONS',
            style: GoogleFonts.spaceMono(
              fontSize: 18,
              color: colors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'SIZE',
            style: GoogleFonts.spaceMono(
              fontSize: 12,
              color: colors.onSurfaceVariant.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: controller.availableSizes
                .map(
                  (size) => OptionChip(
                    label: size,
                    isSelected: controller.selectedSize.value == size,
                    onTap: () => controller.updateSize(size),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 48),
        ],
      ),
    ),
  );
}
