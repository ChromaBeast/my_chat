import 'package:flutter/material.dart';
import '../theme.dart';

class FeatureRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;

  const FeatureRow({
    super.key,
    required this.icon,
    required this.title,
    required this.desc,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colors;
    final textStyles = AppTheme.textStyles;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: colors.primary, size: 28),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: textStyles.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                desc,
                style: textStyles.bodyMedium?.copyWith(
                  color: textStyles.bodyMedium?.color?.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
