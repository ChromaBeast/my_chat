import 'package:flutter/material.dart';

class BlobShape extends StatelessWidget {
  final Widget child;
  final Color color;
  final EdgeInsets padding;
  final Color? borderColor;

  const BlobShape({
    super.key,
    required this.child,
    required this.color,
    this.padding = const EdgeInsets.all(24),
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        border: borderColor != null
            ? Border.all(color: borderColor!, width: 1)
            : null,
        // Approximating border-radius: 40% 60% 70% 30% / 40% 50% 60% 50%
        // Since we can't do exact percentages easily without layout info,
        // we use a specific asymmetric rounded corner set.
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(36),
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(16),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: 0.2,
            ), // Updated to use withValues
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
