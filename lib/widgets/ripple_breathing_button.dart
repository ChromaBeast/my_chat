import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class RippleBreathingButton extends StatelessWidget {
  final VoidCallback onTap;
  final IconData icon;

  const RippleBreathingButton({
    super.key,
    required this.onTap,
    this.icon = Icons.mic,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      height: 140,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Ripple 1
          Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                ),
              )
              .animate(onPlay: (controller) => controller.repeat())
              .scale(
                duration: 3000.ms,
                begin: const Offset(1, 1),
                end: const Offset(3, 3),
              )
              .fadeOut(duration: 3000.ms, curve: Curves.easeOut),

          // Ripple 2
          Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                ),
              )
              .animate(
                onPlay: (controller) => controller.repeat(),
                delay: 1000.ms,
              )
              .scale(
                duration: 3000.ms,
                begin: const Offset(1, 1),
                end: const Offset(3, 3),
              )
              .fadeOut(duration: 3000.ms, curve: Curves.easeOut),

          // Core Button
          GestureDetector(
                onTap: onTap,
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withValues(alpha: 0.15),
                        blurRadius: 50,
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                  child: Icon(icon, color: Colors.white, size: 40),
                ),
              )
              .animate(onPlay: (controller) => controller.repeat(reverse: true))
              .scale(
                duration: 2000.ms,
                begin: const Offset(0.95, 0.95),
                end: const Offset(1.05, 1.05),
              ),
        ],
      ),
    );
  }
}
