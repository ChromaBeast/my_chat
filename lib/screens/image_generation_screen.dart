import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/image_generation_controller.dart';
import '../theme.dart';
import '../widgets/image_gen/empty_state.dart';
import '../widgets/image_gen/loading_state.dart';
import '../widgets/image_gen/result_view.dart';
import '../widgets/image_gen/prompt_input_area.dart';
import '../widgets/image_gen/options_sheet.dart';

class ImageGenerationScreen extends GetView<ImageGenerationController> {
  const ImageGenerationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colors;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'IMAGE GEN',
          style: GoogleFonts.spaceMono(
            fontWeight: FontWeight.bold,
            letterSpacing: 2.0,
            color: colors.primary,
          ),
        ),
        actions: [
          Obx(() {
            if (controller.generatedImageUrl.isEmpty) return const SizedBox();
            return IconButton(
              icon: Icon(Icons.refresh_outlined, color: colors.primary),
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
              if (controller.generatedImageUrl.isEmpty &&
                  !controller.isLoading.value) {
                return const ImageGenEmptyState();
              } else if (controller.isLoading.value) {
                return const ImageGenLoadingState();
              } else {
                return const ImageGenResultView();
              }
            }),
          ),
          PromptInputArea(
            onOptionsPressed: () => showImageOptionsSheet(context, controller),
          ),
        ],
      ),
    );
  }
}
