import 'package:flutter/material.dart';

import '../tokens/ds_tokens.dart';

class DSScaffold extends StatelessWidget {
  const DSScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.bottomNavigationBar,
    this.heroBackground = false,
    this.contentPadding,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? bottomNavigationBar;
  final bool heroBackground;
  final EdgeInsetsGeometry? contentPadding;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: tokens.colors.bgBase,
        appBar: appBar,
        bottomNavigationBar: bottomNavigationBar,
        body: SafeArea(
          top: appBar == null,
          child: Stack(
            children: [
              if (heroBackground || true)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 240,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: tokens.gradients.hero,
                      ),
                    ),
                  ),
                ),
              Positioned.fill(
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
            ],
          ),
        ),
      ),
    );
  }
}
