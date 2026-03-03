import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_travel_box/core/routing/app_routes.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';

class SignupPage extends StatelessWidget {
  const SignupPage({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return DSScaffold(
      appBar: const DSAppBar(title: 'Sign up'),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DSCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Signup placeholder', style: tokens.typography.h2),
                  SizedBox(height: tokens.spacing.s),
                  Text(
                    'Registration flow will be implemented with Supabase auth.',
                    style: tokens.typography.bodyMuted,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            SizedBox(height: tokens.spacing.l),
            DSButton(
              label: 'Back to login',
              onPressed: () => context.go(AppRoutes.login),
            ),
          ],
        ),
      ),
    );
  }
}
