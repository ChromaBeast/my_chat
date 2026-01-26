import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:super_ai/common/custom_toast.dart';
import 'package:super_ai/routes.dart';
import 'package:super_ai/services/google_sign_in_service.dart';
import '../widgets/noise_background.dart';
import '../widgets/blob_shape.dart';
import '../theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLoading = false;

  Future<void> _signInWithGoogle() async {
    debugPrint('[LoginScreen] _signInWithGoogle() started');
    setState(() => _isLoading = true);
    try {
      debugPrint('[LoginScreen] Calling GoogleSignInService...');
      await GoogleSignInService.instance.signInWithGoogle();
      debugPrint('[LoginScreen] Sign-in successful, navigating to navigation');
      // On success, go to main app
      Get.offAllNamed(AppRoutes.navigation);
      debugPrint('[LoginScreen] Navigation called');
    } on GoogleSignInException catch (e) {
      debugPrint('[LoginScreen] GoogleSignInException: ${e.message}');
      CustomToast.showError(e.message);
    } catch (e) {
      debugPrint('[LoginScreen] Unknown error: $e');
      CustomToast.showError('Login Failed');
    } finally {
      debugPrint('[LoginScreen] Finally block, setting _isLoading = false');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colors;

    return Scaffold(
      backgroundColor: colors.surface,
      body: NoiseBackground(
        child: Stack(
          children: [
            // Center Content
            Center(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo / Title in Blob
                      BlobShape(
                        color: colors.surfaceContainerHighest,
                        borderColor: colors.outline.withValues(alpha: 0.1),
                        child: Column(
                          children: [
                            Image.asset(
                              'assets/logo.png',
                              width: 60,
                              height: 60,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'SUPER AI',
                              style: GoogleFonts.spaceMono(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 4.0,
                                color: colors.primary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Access the future',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 48),

                      // Feature List with styling override context
                      Theme(
                        data: Theme.of(context).copyWith(
                          textTheme:
                              GoogleFonts.interTextTheme(
                                AppTheme.textStyles,
                              ).apply(
                                bodyColor: colors.primary,
                                displayColor: colors.primary,
                              ),
                          iconTheme: IconThemeData(color: colors.primary),
                        ),
                        child: _FeatureList(),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Sign in button at the bottom
            Align(
              alignment: Alignment.bottomCenter,
              child: SafeArea(
                minimum: const EdgeInsets.only(bottom: 40, left: 32, right: 32),
                child: SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _signInWithGoogle,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.5),
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.black,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'Sign in with',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Image.asset(
                                'assets/google_g.png',
                                width: 24,
                                height: 24,
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),

            // Background Watermark
            Positioned(
              top: -50,
              left: -50,
              child: Opacity(
                opacity: 0.05,
                child: Text(
                  'AI',
                  style: GoogleFonts.spaceMono(
                    fontSize: 400,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Custom styled features ensuring high contrast
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFeatureRow(Icons.chat_bubble_outline, 'Chat', 'Converse with AI'),
        const SizedBox(height: 20),
        _buildFeatureRow(
          Icons.image_outlined,
          'Image Gen',
          'Create from prompts',
        ),
        const SizedBox(height: 20),
        _buildFeatureRow(Icons.mic_none, 'Voice', 'Speak naturally'),
      ],
    );
  }

  Widget _buildFeatureRow(IconData icon, String title, String desc) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A2A),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.spaceMono(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.white,
              ),
            ),
            Text(
              desc,
              style: GoogleFonts.inter(fontSize: 12, color: Colors.white54),
            ),
          ],
        ),
      ],
    );
  }
}
