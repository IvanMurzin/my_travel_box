import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_travel_box/core/routing/app_routes.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return DSScaffold(
      appBar: const DSAppBar(title: 'Login'),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DSCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Auth module placeholder', style: tokens.typography.h2),
                  SizedBox(height: tokens.spacing.s),
                  Text(
                    'Sign-in UI and providers will be added in the next feature.',
                    style: tokens.typography.bodyMuted,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            SizedBox(height: tokens.spacing.l),
            DSButton(
              label: 'Check session bootstrap',
              onPressed: () => context.go(AppRoutes.bootstrap),
            ),
            SizedBox(height: tokens.spacing.s),
            DSButton(
              label: 'Open sign up',
              variant: DSButtonVariant.secondary,
              onPressed: () => context.go(AppRoutes.signup),
            ),
          ],
        ),
      ),
    );
  }
}
