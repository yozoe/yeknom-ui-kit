import 'package:flutter/material.dart';

import '../foundation/yeknom_palette.dart';

/// Previews a [YeknomColorPreset] as three dots: its active, signal and
/// success (`ack`) colors.
///
/// The dots follow [brightness], which defaults to the current theme's, so a
/// list of presets shows how each looks in the mode the user is in. The
/// swatch is decorative unless [semanticLabel] is given; place it beside the
/// preset's [YeknomColorPreset.label].
class YeknomPresetSwatch extends StatelessWidget {
  const YeknomPresetSwatch({
    required this.preset,
    super.key,
    this.brightness,
    this.size = 8,
    this.spacing = 3,
    this.semanticLabel,
  });

  final YeknomColorPreset preset;
  final Brightness? brightness;

  /// Diameter of each dot.
  final double size;

  /// Gap between dots.
  final double spacing;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = YeknomPalette.fromPreset(
      preset,
      brightness ?? Theme.of(context).brightness,
    );
    // A hairline keeps a dot visible when its color is close to the surface
    // it sits on, such as a near-black accent in a dark menu.
    final outline = YeknomPalette.of(context).border;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (index, color) in [
            colors.active,
            colors.signal,
            colors.ack,
          ].indexed) ...[
            if (index > 0) SizedBox(width: spacing),
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: outline, width: 0.5),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
