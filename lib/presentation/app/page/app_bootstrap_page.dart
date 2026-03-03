import 'package:flutter/material.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';

class AppBootstrapPage extends StatelessWidget {
  const AppBootstrapPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const DSScaffold(body: Center(child: DSLoading()));
  }
}
