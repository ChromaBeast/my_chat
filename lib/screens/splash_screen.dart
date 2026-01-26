import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/splash_controller.dart';
import '../theme.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(SplashController());
    final colors = AppTheme.colors;
    final textStyles = AppTheme.textStyles;

    return Scaffold(
      backgroundColor: colors.surface,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/logo.png', width: 96, height: 96),
            const SizedBox(height: 24),
            Text("Made by Sheersh Jaiswal", style: textStyles.bodyMedium),
          ],
        ),
      ),
    );
  }
}
