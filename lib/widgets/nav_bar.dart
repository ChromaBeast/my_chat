import 'package:flutter/material.dart';
import '../theme.dart';

class NavBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;

  const NavBar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.colors;

    return BottomNavigationBar(
      currentIndex: selectedIndex,
      onTap: onItemSelected,
      selectedItemColor: colors.primary,
      unselectedItemColor: colors.onSurfaceVariant,
      backgroundColor: colors.surface,
      elevation: 8,
      type: BottomNavigationBarType.fixed,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.chat_bubble_outline),
          activeIcon: Icon(Icons.chat_bubble),
          label: 'Chat',
          backgroundColor: Colors.transparent,
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.image_outlined),
          activeIcon: Icon(Icons.image),
          label: 'Generate Image',
          backgroundColor: Colors.transparent,
        ),
      ],
    );
  }
}
