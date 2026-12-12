import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

/// Input decoration shared by every form control (matches HafizTextField).
InputDecoration hafizInputDecoration(
  BuildContext context, {
  String? hintText,
  Widget? prefixIcon,
  Widget? suffixIcon,
}) {
  final cs = Theme.of(context).colorScheme;
  OutlineInputBorder border(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(Radii.md),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  return InputDecoration(
    hintText: hintText,
    filled: true,
    fillColor: cs.surfaceContainerLowest,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    border: border(cs.outlineVariant),
    enabledBorder: border(cs.outlineVariant),
    focusedBorder: border(cs.primary, 2),
  );
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: context.text.labelLarge?.copyWith(
              color: context.colors.onSurface,
            ),
          ),
        ),
        const SizedBox(height: Gaps.sm - 2),
        child,
      ],
    );
  }
}

/// Labeled dropdown (always has a value; use a sentinel for "none").
class HafizDropdownField<T> extends StatelessWidget {
  const HafizDropdownField({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    return _LabeledField(
      label: label,
      child: Semantics(
        label: label,
        child: InputDecorator(
          decoration: hafizInputDecoration(context),
          isEmpty: value == null,
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              isExpanded: true,
              isDense: true,
              items: items,
              onChanged: onChanged,
              borderRadius: BorderRadius.circular(Radii.md),
              dropdownColor: cs.surfaceContainerLowest,
            ),
          ),
        ),
      ),
    );
  }
}

/// Labeled read-only field that opens a date picker when tapped.
class HafizDateField extends StatelessWidget {
  const HafizDateField({
    super.key,
    required this.label,
    required this.valueText,
    required this.onTap,
  });

  final String label;
  final String valueText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _LabeledField(
      label: label,
      child: Semantics(
        button: true,
        label: '$label, $valueText',
        excludeSemantics: true,
        onTap: onTap,
        child: InkWell(
          borderRadius: BorderRadius.circular(Radii.md),
          onTap: onTap,
          child: InputDecorator(
            decoration: hafizInputDecoration(
              context,
              suffixIcon: const Icon(Icons.calendar_today_outlined, size: 20),
            ),
            child: Text(valueText, style: context.text.bodyMedium),
          ),
        ),
      ),
    );
  }
}
