import 'package:flutter/material.dart';

import '../foundation/yeknom_palette.dart';
import '../foundation/yeknom_tokens.dart';

/// A tinted square that frames an icon or a short [text] such as initials.
///
/// Give exactly one of [icon] and [text]. [text] is scaled down to fit the
/// frame, so long strings and large text scales never overflow it.
class YeknomIconFrame extends StatelessWidget {
  const YeknomIconFrame({
    super.key,
    this.icon,
    this.text,
    this.color,
    this.backgroundColor,
    this.borderColor,
    this.size = 44,
    this.iconSize = 22,
    this.borderRadius = YeknomRadii.medium,
    this.semanticLabel,
  }) : assert(
         (icon == null) != (text == null),
         'Provide exactly one of icon and text.',
       );

  final IconData? icon;

  /// One or two characters shown instead of [icon], such as initials.
  final String? text;
  final Color? color;
  final Color? backgroundColor;
  final Color? borderColor;
  final double size;

  /// The icon size; [text] uses a matching optical size.
  final double iconSize;
  final BorderRadiusGeometry borderRadius;

  /// Replaces the announced content; for [text] the text is announced otherwise.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    final foreground = color ?? palette.active;
    final Widget content;
    if (text case final text?) {
      content = Semantics(
        label: semanticLabel,
        excludeSemantics: semanticLabel != null,
        child: Padding(
          padding: EdgeInsets.all(size * 0.14),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              text,
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                color: foreground,
                fontSize: iconSize * 0.72,
                fontWeight: FontWeight.w700,
                height: 1,
                letterSpacing: 0,
              ),
            ),
          ),
        ),
      );
    } else {
      content = Icon(
        icon,
        color: foreground,
        size: iconSize,
        semanticLabel: semanticLabel,
      );
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor ?? foreground.withValues(alpha: 0.11),
        borderRadius: borderRadius,
        border: borderColor == null ? null : Border.all(color: borderColor!),
      ),
      alignment: Alignment.center,
      child: content,
    );
  }
}
