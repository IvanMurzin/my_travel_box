import 'package:flutter/material.dart';

import '../tokens/ds_tokens.dart';
import '../utils/ds_localizer.dart';

enum DSTextFieldVariant { standard, search }

class DSTextField extends StatelessWidget {
  const DSTextField({
    super.key,
    this.controller,
    this.hintText,
    this.errorText,
    this.enabled = true,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
    this.autocorrect = true,
    this.autofillHints,
    this.variant = DSTextFieldVariant.standard,
    this.onChanged,
    this.suffixIcon,
  });

  final TextEditingController? controller;
  final String? hintText;
  final String? errorText;
  final bool enabled;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final bool autocorrect;
  final Iterable<String>? autofillHints;
  final DSTextFieldVariant variant;
  final ValueChanged<String>? onChanged;
  final Widget? suffixIcon;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);
    final localizedHint = hintText == null
        ? null
        : DSLocalizer.tr(context, hintText!);
    final localizedError = errorText == null
        ? null
        : DSLocalizer.tr(context, errorText!);

    return TextField(
      controller: controller,
      enabled: enabled,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      autocorrect: autocorrect,
      autofillHints: autofillHints,
      onChanged: onChanged,
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      style: tokens.typography.body.copyWith(color: tokens.colors.textPrimary),
      decoration: InputDecoration(
        hintText: localizedHint,
        errorText: localizedError,
        hintStyle: tokens.typography.body.copyWith(
          color: tokens.colors.textTertiary,
        ),
        filled: true,
        fillColor: tokens.colors.surface,
        prefixIcon: variant == DSTextFieldVariant.search
            ? Icon(Icons.search, color: tokens.colors.textTertiary)
            : null,
        suffixIcon: suffixIcon,
        contentPadding: EdgeInsets.symmetric(
          horizontal: tokens.spacing.m,
          vertical: tokens.spacing.s,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: tokens.radii.m,
          borderSide: BorderSide(color: tokens.colors.borderSubtle),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: tokens.radii.m,
          borderSide: BorderSide(color: tokens.colors.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: tokens.radii.m,
          borderSide: BorderSide(color: tokens.colors.accentMuted, width: 1.2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: tokens.radii.m,
          borderSide: BorderSide(color: tokens.colors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: tokens.radii.m,
          borderSide: BorderSide(color: tokens.colors.error, width: 1.2),
        ),
      ),
    );
  }
}
