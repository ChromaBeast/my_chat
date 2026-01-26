import 'dart:ui';
import 'package:flutter/material.dart';

class FloatingNavBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTap;

  const FloatingNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(50),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          height: 80,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF0F0F0F).withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(50),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _NavIcon(
                icon: Icons.chat_bubble_outline,
                isActive: selectedIndex == 0,
                onTap: () => onTap(0),
              ),
              _NavIcon(
                icon: Icons.image_outlined,
                isActive: selectedIndex == 1,
                onTap: () => onTap(1),
              ),

              // Active Center Pill (Live Chat)
              GestureDetector(
                onTap: () => onTap(2),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: selectedIndex == 2
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(50),
                    boxShadow: [
                      if (selectedIndex == 2)
                        BoxShadow(
                          color: Colors.white.withValues(alpha: 0.3),
                          blurRadius: 20,
                          spreadRadius: 0,
                        ),
                    ],
                  ),
                  child: Icon(
                    Icons.graphic_eq,
                    color: selectedIndex == 2 ? Colors.black : Colors.white,
                    size: 28,
                  ),
                ),
              ),

              _NavIcon(
                icon: Icons.history,
                isActive:
                    selectedIndex ==
                    3, // Assuming History/TTS is index 3 for now, adjusting as per NavigationScreen screens list
                onTap: () => onTap(3),
              ),
              _NavIcon(
                icon:
                    Icons.person_outline, // Changed to person to match Profile
                isActive:
                    selectedIndex ==
                    5, // Profile is index 5 in NavigationScreen list
                onTap: () => onTap(5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  const _NavIcon({
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isActive ? Colors.white : Colors.transparent,
        ),
        child: Icon(
          icon,
          color: isActive ? Colors.black : Colors.white.withValues(alpha: 0.4),
          size: 24,
        ),
      ),
    );
  }
}
