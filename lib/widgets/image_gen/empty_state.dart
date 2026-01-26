import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme.dart';

/// Displays "DREAM IT" placeholder when no image is generated
class ImageGenEmptyState extends StatelessWidget {
  const ImageGenEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colors;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.auto_awesome,
            size: 60,
            color: colors.primary.withValues(alpha: 0.2),
          ),
          const SizedBox(height: 20),
          Text(
            'DREAM IT',
            style: GoogleFonts.spaceMono(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: colors.primary.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}
