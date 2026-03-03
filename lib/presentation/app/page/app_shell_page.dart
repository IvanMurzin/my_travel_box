import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';

class AppShellPage extends StatelessWidget {
  const AppShellPage({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: navigationShell,
      bottomNavigationBar: DSBottomNav(
        items: const [
          DSBottomNavItem(icon: Icons.luggage_outlined, label: 'Trips'),
          DSBottomNavItem(icon: Icons.wallet_travel_outlined, label: 'Current'),
          DSBottomNavItem(icon: Icons.person_outline, label: 'Profile'),
        ],
        currentIndex: navigationShell.currentIndex,
        onTap: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
      ),
    );
  }
}
