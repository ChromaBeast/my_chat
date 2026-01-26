import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/noise_background.dart';
import '../widgets/blob_shape.dart';
import '../widgets/ripple_breathing_button.dart';
import 'login_screen.dart';
import '../theme.dart';

class ProfileScreen extends GetView {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final colors = AppTheme.colors;
    // Theme data for Monochrome Look using AppTheme
    final monoTheme = Theme.of(context).copyWith(
      textTheme: GoogleFonts.interTextTheme(
        AppTheme.textStyles,
      ).apply(bodyColor: colors.primary, displayColor: colors.primary),
    );

    if (user == null) {
      return const Center(child: Text('No user signed in.'));
    }

    return Theme(
      data: monoTheme,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: NoiseBackground(
          child: Stack(
            children: [
              // Content
              SafeArea(
                child: Column(
                  children: [
                    // Header
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 20,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.arrow_back,
                              color: Colors.white70,
                            ),
                            onPressed: () => Get.back(),
                          ),
                          Text(
                            'PROFILE',
                            style: GoogleFonts.spaceMono(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2.0,
                              color: Colors.white,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.notifications_none,
                              color: Colors.white70,
                            ),
                            onPressed: () {},
                          ),
                        ],
                      ),
                    ),

                    // Profile Section
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 40),

                            // Avatar Blob
                            Center(
                              child: SizedBox(
                                width: 150,
                                height: 150,
                                child: Stack(
                                  children: [
                                    Positioned.fill(
                                      child: BlobShape(
                                        color: const Color(
                                          0xFF1A1A1A,
                                        ), // Charcoal
                                        borderColor: Colors.white.withValues(
                                          alpha: 0.2,
                                        ),
                                        padding: EdgeInsets.zero,
                                        child: ClipRRect(
                                          // Simple clipping for the image inside the blob container
                                          borderRadius: const BorderRadius.only(
                                            topLeft: Radius.circular(24),
                                            topRight: Radius.circular(36),
                                            bottomLeft: Radius.circular(32),
                                            bottomRight: Radius.circular(16),
                                          ),
                                          child: user.photoURL != null
                                              ? Image.network(
                                                  user.photoURL!,
                                                  fit: BoxFit.cover,
                                                )
                                              : Icon(
                                                  Icons.person,
                                                  size: 60,
                                                  color: Colors.white
                                                      .withValues(alpha: 0.5),
                                                ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 32),

                            // Name Blob
                            BlobShape(
                              color: const Color(0xFF1A1A1A),
                              borderColor: Colors.white.withValues(alpha: 0.1),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "DISPLAY NAME",
                                    style: GoogleFonts.spaceMono(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white60,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    user.displayName ?? 'Anonymous',
                                    style: GoogleFonts.inter(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 16),

                            // Email Blob (Alt shape/color logic simulated via BlobShape params if it was more flexible,
                            // for now re-using BlobShape)
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFF2A2A2A,
                                ), // Charcoal Light
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(16),
                                  topRight: Radius.circular(32),
                                  bottomLeft: Radius.circular(24),
                                  bottomRight: Radius.circular(36),
                                ),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.1),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "EMAIL ADDRESS",
                                    style: GoogleFonts.spaceMono(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white60,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    user.email ?? 'No Email',
                                    style: GoogleFonts.inter(
                                      fontSize: 16,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 60),

                            // Mic Button (Interactive Element)
                            Center(
                              child: RippleBreathingButton(
                                onTap: () {
                                  // Action to sign out or speak
                                  FirebaseAuth.instance.signOut().then((_) {
                                    Get.offAll(() => const LoginScreen());
                                  });
                                },
                                icon: Icons
                                    .logout, // Using logout icon as the action
                              ),
                            ),

                            const SizedBox(
                              height: 120,
                            ), // Space for Floating Nav
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Floating Nav Bar removed (moved to NavigationScreen)

              // Watermark
              Positioned(
                top: 100,
                right: -50,
                child: Opacity(
                  opacity: 0.1,
                  child: Transform.rotate(
                    angle: -0.2,
                    child: Text(
                      'PROFILE',
                      style: GoogleFonts.spaceMono(
                        fontSize: 120,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
