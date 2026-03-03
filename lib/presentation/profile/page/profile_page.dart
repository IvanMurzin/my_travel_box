import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_travel_box/core/routing/app_routes.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return DSScaffold(
      appBar: const DSAppBar(title: 'Profile'),
      body: Center(
        child: SizedBox(
          width: 360,
          child: DSEmptyState(
            icon: Icons.person_outline,
            title: 'Profile placeholder',
            description:
                'Profile and trip settings modules will be added in the next features.',
            primaryButtonLabel: 'Sign out',
            onPrimaryPressed: () async {
              await Supabase.instance.client.auth.signOut();
              if (context.mounted) {
                context.go(AppRoutes.bootstrap);
              }
            },
            secondaryButtonLabel: 'Open login',
            onSecondaryPressed: () {
              context.go(AppRoutes.login);
            },
          ),
        ),
      ),
    );
  }
}
