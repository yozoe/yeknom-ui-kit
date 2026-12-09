import 'package:flutter/material.dart';

import '../foundation/yeknom_palette.dart';
import '../foundation/yeknom_tokens.dart';

/// Places a persistent label and optional helper text around a form control.
///
/// The label stays visible while the control shows its own hint, and it names
/// the control for assistive technology. Leave `InputDecoration.labelText`
/// empty on the wrapped control so the name is not announced twice.
class YeknomField extends StatelessWidget {
  const YeknomField({
    required this.label,
    required this.child,
    super.key,
    this.helper,
    this.required = false,
    this.semanticLabel,
  });

  final String label;
  final Widget child;
  final String? helper;

  /// Adds a visual marker only. Supply [semanticLabel] to announce it.
  final bool required;

  /// Overrides [label] for assistive technology.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Text.rich(
            TextSpan(
              text: label,
              children: [
                if (required)
                  TextSpan(
                    text: ' *',
                    style: TextStyle(color: palette.fault),
                  ),
              ],
            ),
            style: TextStyle(
              color: palette.trace,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Semantics(label: semanticLabel ?? label, child: child),
        if (helper case final helper?) ...[
          const SizedBox(height: 6),
          Text(
            helper,
            style: TextStyle(
              color: palette.muted,
              fontSize: 12,
              height: YeknomTypography.bodyHeight,
            ),
          ),
        ],
      ],
    );
  }
}
