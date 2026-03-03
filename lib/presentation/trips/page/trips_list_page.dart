import 'package:flutter/material.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';

class TripsListPage extends StatelessWidget {
  const TripsListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DSScaffold(
      appBar: const DSAppBar(title: 'Trips'),
      body: Center(
        child: SizedBox(
          width: 360,
          child: DSEmptyState(
            icon: Icons.luggage_outlined,
            title: 'Trips list placeholder',
            description:
                'Trips feature modules will be connected in the next feature.',
            primaryButtonLabel: 'Coming soon',
            onPrimaryPressed: () {},
          ),
        ),
      ),
    );
  }
}
