import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'dart:convert';
import '../../controllers/image_generation_controller.dart';
import '../../theme.dart';
import '../blob_shape.dart';

/// Displays the generated image with save button
class ImageGenResultView extends GetView<ImageGenerationController> {
  const ImageGenResultView({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colors;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BlobShape(
              color: colors.surfaceContainerHighest,
              borderColor: colors.outline.withValues(alpha: 0.2),
              padding: const EdgeInsets.all(12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.memory(
                  base64Decode(
                    controller.generatedImageUrl.value.replaceFirst(
                      RegExp(r'data:image/[^;]+;base64,'),
                      '',
                    ),
                  ),
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 24),
            _SaveButton(),
          ],
        ),
      ),
    );
  }
}

class _SaveButton extends GetView<ImageGenerationController> {
  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colors;

    return Material(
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
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(color: colors.primary),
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
                  color: colors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  controller.downloadSuccess.value
                      ? 'SAVED'
                      : 'SAVE TO GALLERY',
                  style: GoogleFonts.spaceMono(
                    fontWeight: FontWeight.bold,
                    color: colors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
