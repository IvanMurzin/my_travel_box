import 'package:flutter/material.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';

class CurrentPage extends StatelessWidget {
  const CurrentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DSScaffold(
      appBar: const DSAppBar(title: 'Current Trip'),
      body: Center(
        child: SizedBox(
          width: 360,
          child: DSEmptyState(
            icon: Icons.wallet_travel_outlined,
            title: 'Current trip placeholder',
            description:
                'Transactions and analytics will appear here after foundation stage.',
            primaryButtonLabel: 'Coming soon',
            onPrimaryPressed: () {},
          ),
        ),
      ),
    );
  }
}
