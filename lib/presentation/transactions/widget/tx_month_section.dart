import 'package:flutter/material.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';

class TxMonthSection extends StatelessWidget {
  const TxMonthSection({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: tokens.spacing.s),
        Text(title, style: tokens.typography.h2),
        SizedBox(height: tokens.spacing.s),
        for (var index = 0; index < children.length; index++) ...[
          children[index],
          if (index < children.length - 1) SizedBox(height: tokens.spacing.s),
        ],
      ],
    );
  }
}
