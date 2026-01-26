import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import '../controllers/image_generation_controller.dart';
import 'dart:convert';
import '../widgets/blob_shape.dart';
import '../theme.dart';

class ImageGenerationScreen extends GetView<ImageGenerationController> {
  const ImageGenerationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Uses AppTheme static accessors as requested
    final colors = AppTheme.colors;

    return Scaffold(
      backgroundColor: Colors.transparent, // Transparent for NoiseBackground
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'IMAGE GEN',
          style: GoogleFonts.spaceMono(
            fontWeight: FontWeight.bold,
            letterSpacing: 2.0,
            color: colors.primary, // PrimaryWhite
          ),
        ),
        actions: [
          Obx(() {
            if (controller.generatedImageUrl.isEmpty) return const SizedBox();
            return IconButton(
              icon: Icon(
                Icons.refresh_outlined,
                color: colors.primary,
              ), // PrimaryWhite
              onPressed: controller.clearImage,
              tooltip: 'Clear and start over',
            );
          }),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              return Stack(
                children: [
                  // Empty State
                  if (controller.generatedImageUrl.isEmpty &&
                      !controller.isLoading.value)
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.auto_awesome,
                            size: 60,
                            color: colors.primary.withValues(
                              alpha: 0.2,
                            ), // PrimaryWhite with alpha
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'DREAM IT',
                            style: GoogleFonts.spaceMono(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: colors.primary.withValues(
                                alpha: 0.5,
                              ), // PrimaryWhite with alpha
                            ),
                          ),
                        ],
                      ),
                    )
                  // Loading State
                  else if (controller.isLoading.value)
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          LoadingAnimationWidget.inkDrop(
                            color: colors.primary, // PrimaryWhite
                            size: 60,
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: 250.0,
                            child: DefaultTextStyle(
                              style: GoogleFonts.spaceMono(
                                fontSize: 14,
                                color: colors.onSurfaceVariant, // TextGrey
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
                    )
                  // Result State
                  else if (controller.generatedImageUrl.isNotEmpty)
                    Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            BlobShape(
                              color: colors
                                  .surfaceContainerHighest, // SurfaceCharcoal
                              borderColor: colors.outline.withValues(
                                alpha: 0.2,
                              ), // BorderGrey with alpha
                              padding: const EdgeInsets.all(12),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Image.memory(
                                  base64Decode(
                                    controller.generatedImageUrl.value
                                        .replaceFirst(
                                          RegExp(r'data:image/[^;]+;base64,'),
                                          '',
                                        ),
                                  ),
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Save Button
                            Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: controller.isDownloading.value
                                    ? null
                                    : () async {
                                        await controller.downloadImage();
                                        if (!controller.isDownloading.value) {
                                          controller.showDownloadSuccess();
                                        }
                                      },
                                borderRadius: BorderRadius.circular(30),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: colors.primary,
                                    ), // PrimaryWhite
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  child: Obx(
                                    () => Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          controller.downloadSuccess.value
                                              ? Icons.check
                                              : Icons.download,
                                          color: colors.primary, // PrimaryWhite
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          controller.downloadSuccess.value
                                              ? 'SAVED'
                                              : 'SAVE TO GALLERY',
                                          style: GoogleFonts.spaceMono(
                                            fontWeight: FontWeight.bold,
                                            color:
                                                colors.primary, // PrimaryWhite
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            }),
          ),

          // Input Area container
          Container(
            padding: const EdgeInsets.fromLTRB(
              16,
              16,
              16,
              130,
            ), // HUGE bottom padding for Nav Bar
            decoration: BoxDecoration(
              color: colors.surface, // BackgroundBlack
              border: Border(
                top: BorderSide(
                  color: colors.outline.withValues(alpha: 0.2),
                ), // BorderGrey
              ),
              boxShadow: [
                BoxShadow(
                  color: colors.surface, // BackgroundBlack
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
                    color: colors.surfaceContainerHighest, // SurfaceCharcoal
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: colors.outline.withValues(
                        alpha: 0.2,
                      ), // BorderGrey
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: controller.promptController,
                          cursorColor: colors.primary, // PrimaryWhite
                          style: GoogleFonts.inter(
                            color: colors.primary,
                          ), // PrimaryWhite
                          decoration: InputDecoration(
                            hintText: 'Describe your dream...',
                            hintStyle: GoogleFonts.inter(
                              color: colors.onSurfaceVariant.withValues(
                                alpha: 0.5,
                              ), // TextGrey
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 16,
                            ),
                          ),
                          maxLines: 1,
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.arrow_upward,
                          color: colors.primary, // PrimaryWhite
                        ),
                        onPressed: () => controller.generateImage(),
                        style: IconButton.styleFrom(
                          backgroundColor: colors.primary.withValues(
                            alpha: 0.1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Quick Settings
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _OptionChip(
                        label: controller.selectedSize.value,
                        icon: Icons.aspect_ratio,
                        height: 36, // Explicit height constraint
                        onTap: () => _showOptionsSheet(context, controller),
                      ),
                      const SizedBox(width: 8),
                      _OptionChip(
                        label: 'Style',
                        icon: Icons.palette_outlined,
                        height: 36,
                        onTap: () => _showOptionsSheet(context, controller),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showOptionsSheet(
    BuildContext context,
    ImageGenerationController controller,
  ) {
    final colors = AppTheme.colors;

    showModalBottomSheet(
      context: context,
      backgroundColor: colors.surfaceContainerHighest, // SurfaceCharcoal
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
                color: colors.primary, // PrimaryWhite
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'SIZE',
              style: GoogleFonts.spaceMono(
                fontSize: 12,
                color: colors.onSurfaceVariant.withValues(
                  alpha: 0.7,
                ), // TextGrey
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: controller.availableSizes
                  .map(
                    (size) => _OptionChip(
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
}

class _OptionChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool isSelected;
  final VoidCallback onTap;
  final double? height;

  const _OptionChip({
    required this.label,
    this.icon,
    this.isSelected = false,
    required this.onTap,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colors;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? colors
                    .primary // PrimaryWhite
              : colors.primary.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? colors
                      .primary // PrimaryWhite
                : colors.primary.withValues(alpha: 0.1),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 16,
                color: isSelected
                    ? colors.surface
                    : colors.primary, // Black if selected, White if not
              ),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: GoogleFonts.spaceMono(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isSelected
                    ? colors.surface
                    : colors.primary, // Black if selected, White if not
              ),
            ),
          ],
        ),
      ),
    );
  }
}
