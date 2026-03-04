import 'package:flutter/material.dart';

import '../tokens/ds_tokens.dart';
import 'ds_app_bar.dart';
import 'ds_scaffold.dart';
import 'ds_text_field.dart';

class DSPickerPage extends StatelessWidget {
  const DSPickerPage({
    super.key,
    required this.title,
    required this.searchController,
    required this.onSearchChanged,
    required this.child,
    this.searchHintText = 'Поиск',
  });

  final String title;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final Widget child;
  final String searchHintText;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return DSScaffold(
      appBar: DSAppBar(title: title),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DSTextField(
            controller: searchController,
            hintText: searchHintText,
            variant: DSTextFieldVariant.search,
            onChanged: onSearchChanged,
          ),
          SizedBox(height: tokens.spacing.m),
          Expanded(child: child),
        ],
      ),
    );
  }
}
