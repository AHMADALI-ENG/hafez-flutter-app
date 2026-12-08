import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Labeled text field matching the design (12dp radius, hairline border).
///
/// [sensitive] fields (passwords, PINs) disable suggestions, autocorrect and
/// keyboard personalised learning so the keyboard does not store the input.
class HafizTextField extends StatelessWidget {
  const HafizTextField({
    super.key,
    required this.label,
    this.controller,
    this.hintText,
    this.helperText,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.inputFormatters,
    this.maxLength,
    this.maxLines = 1,
    this.enabled = true,
    this.sensitive = false,
    this.tabularFigures = false,
    this.autofocus = false,
    this.prefixIcon,
    this.suffix,
    this.autofillHints,
  });

  final String label;
  final TextEditingController? controller;
  final String? hintText;
  final String? helperText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final int maxLines;
  final bool enabled;
  final bool sensitive;
  final bool tabularFigures;
  final bool autofocus;
  final IconData? prefixIcon;
  final Widget? suffix;
  final Iterable<String>? autofillHints;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final text = theme.textTheme;

    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    final baseStyle = text.bodyMedium;
    final inputStyle = tabularFigures ? baseStyle?.tabular : baseStyle;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: text.labelLarge?.copyWith(color: cs.onSurface),
          ),
        ),
        const SizedBox(height: Gaps.sm - 2),
        Semantics(
          label: label,
          child: TextFormField(
            controller: controller,
            enabled: enabled,
            autofocus: autofocus,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            validator: validator,
            onChanged: onChanged,
            onFieldSubmitted: onFieldSubmitted,
            inputFormatters: inputFormatters,
            maxLength: maxLength,
            maxLines: sensitive ? 1 : maxLines,
            obscureText: sensitive,
            enableSuggestions: !sensitive,
            autocorrect: !sensitive,
            enableIMEPersonalizedLearning: !sensitive,
            autofillHints: autofillHints,
            style: inputStyle,
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: baseStyle?.copyWith(
                color: cs.onSurfaceVariant.withValues(alpha: 0.75),
              ),
              helperText: helperText,
              helperMaxLines: 2,
              counterText: '',
              filled: true,
              fillColor: cs.surfaceContainerLowest,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              prefixIcon: prefixIcon == null ? null : Icon(prefixIcon),
              suffixIcon: suffix,
              border: border(cs.outlineVariant),
              enabledBorder: border(cs.outlineVariant),
              disabledBorder:
                  border(cs.outlineVariant.withValues(alpha: 0.5)),
              focusedBorder: border(cs.primary, 2),
              errorBorder: border(cs.error),
              focusedErrorBorder: border(cs.error, 2),
            ),
          ),
        ),
      ],
    );
  }
}
