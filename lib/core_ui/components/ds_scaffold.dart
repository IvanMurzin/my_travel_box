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
    this.resizeToAvoidBottomInset = true,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? bottomNavigationBar;
  final EdgeInsetsGeometry? contentPadding;
  final bool gradientBackground;
  final bool resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: resizeToAvoidBottomInset,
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
                          tokens.spacing.l,
                          0,
                          tokens.spacing.l,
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
                        tokens.spacing.l,
                        0,
                        tokens.spacing.l,
                        0,
                      ),
                  child: body,
                ),
              ),
      ),
    );
  }
}
