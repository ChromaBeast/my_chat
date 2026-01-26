import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:super_ai/common/custom_toast.dart';
import 'package:super_ai/routes.dart';
import 'package:super_ai/services/google_sign_in_service.dart';
import '../widgets/feature_row.dart'; // Import reusable widget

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
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset('assets/logo.png', width: 40, height: 40),
        ),
        title: Text(
          'Welcome to SuperAI',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
      ),
      body: Stack(
        children: [
          Center(
            child: SingleChildScrollView(
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                color: theme.cardColor,
                margin: const EdgeInsets.symmetric(horizontal: 32),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 40,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'Sign in to continue',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                          fontSize: 18,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      _FeatureList(),
                      const SizedBox(height: 32),
                      // The sign-in button is now at the bottom outside the card
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Sign in button at the bottom
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              minimum: const EdgeInsets.only(bottom: 24, left: 32, right: 32),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _signInWithGoogle,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black87,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Sign in with'),
                      const SizedBox(width: 8),
                      Image.asset('assets/google_g.png', width: 24, height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_isLoading)
            Container(
              color: theme.colorScheme.surface.withValues(alpha: 0.7),
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}

class _FeatureList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FeatureRow(
          icon: Icons.chat_bubble_outline,
          title: 'Chat',
          desc: 'Converse with AI in natural language.',
        ),
        const SizedBox(height: 12),
        FeatureRow(
          icon: Icons.image,
          title: 'Image Generation',
          desc: 'Create images from your prompts.',
        ),
        const SizedBox(height: 12),
        FeatureRow(
          icon: Icons.record_voice_over,
          title: 'Text to Speech',
          desc: 'Let AI read responses aloud.',
        ),
        const SizedBox(height: 12),
        FeatureRow(
          icon: Icons.mic,
          title: 'Speech to Text',
          desc: 'Dictate messages using your voice.',
        ),
      ],
    );
  }
}
