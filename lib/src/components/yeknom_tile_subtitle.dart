import 'package:flutter/material.dart';

import '../foundation/yeknom_palette.dart';
import '../foundation/yeknom_tokens.dart';

/// Keeps supporting text quieter than the title inside Material list tiles.
///
/// `ListTileThemeData.textColor` applies to both lines, so the tile components
/// restore the hierarchy here. This widget is internal to the package.
class YeknomTileSubtitle extends StatelessWidget {
  const YeknomTileSubtitle({
    required this.enabled,
    required this.child,
    super.key,
  });

  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    return DefaultTextStyle.merge(
      style: TextStyle(
        color: enabled ? palette.muted : palette.faint,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: YeknomTypography.bodyHeight,
      ),
      child: child,
    );
  }
}
