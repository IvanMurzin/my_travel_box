import 'package:flutter/material.dart';

import '../tokens/ds_tokens.dart';

class DSScaffold extends StatelessWidget {
  const DSScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.bottomNavigationBar,
    this.contentPadding,
    this.gradientBackground = false,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? bottomNavigationBar;
  final EdgeInsetsGeometry? contentPadding;
  final bool gradientBackground;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: gradientBackground ? null : tokens.colors.bgBase,
        appBar: appBar,
        bottomNavigationBar: bottomNavigationBar,
        body: gradientBackground
            ? Container(
                decoration: BoxDecoration(gradient: tokens.gradients.hero),
                child: SafeArea(
                  top: appBar == null,
                  child: Padding(
                    padding:
                        contentPadding ??
                        EdgeInsets.fromLTRB(
                          tokens.spacing.xl,
                          0,
                          tokens.spacing.xl,
                          0,
                        ),
                    child: body,
                  ),
                ),
              )
            : SafeArea(
                top: appBar == null,
                child: Padding(
                  padding:
                      contentPadding ??
                      EdgeInsets.fromLTRB(
                        tokens.spacing.xl,
                        0,
                        tokens.spacing.xl,
                        0,
                      ),
                  child: body,
                ),
              ),
      ),
    );
  }
}
