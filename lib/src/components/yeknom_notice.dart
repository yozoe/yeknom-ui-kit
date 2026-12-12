import 'package:flutter/material.dart';

import '../foundation/yeknom_palette.dart';
import '../foundation/yeknom_tokens.dart';
import '../foundation/yeknom_tone.dart';

/// An inline notice: an icon beside a short explanation, tinted by [tone].
///
/// Use it inside a page or panel for context the user should read before
/// acting. It sits between [YeknomStatusBadge] (a one-word state) and
/// [YeknomStateView] (a state that replaces the whole content).
///
/// [action] sits after the text when there is room and moves below it in
/// narrow containers.
class YeknomNotice extends StatelessWidget {
  const YeknomNotice({
    required this.message,
    super.key,
    this.tone = YeknomTone.neutral,
    this.icon,
    this.title,
    this.action,
    this.liveRegion = false,
  });

  final String message;
  final YeknomTone tone;

  /// Defaults to an icon that matches [tone].
  final IconData? icon;
  final String? title;

  /// An optional control, usually a text or outlined [YeknomButton].
  final Widget? action;

  /// Announces the notice when it appears, for notices shown after an action.
  final bool liveRegion;

  /// Containers narrower than this place [action] below the text.
  static const _inlineActionWidth = 420.0;

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    final color = tone.resolve(palette);
    final textTheme = Theme.of(context).textTheme;

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title case final title?) ...[
          Text(
            title,
            style: textTheme.titleSmall?.copyWith(
              color: palette.trace,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: YeknomSpacing.xxs),
        ],
        Text(
          message,
          style: textTheme.bodySmall?.copyWith(
            color: title == null ? palette.trace : palette.muted,
            fontSize: 12,
            height: YeknomTypography.bodyHeight,
          ),
        ),
      ],
    );

    return Semantics(
      container: true,
      liveRegion: liveRegion,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(YeknomSpacing.md),
        decoration: BoxDecoration(
          color: Color.alphaBlend(
            color.withValues(alpha: palette.dark ? 0.1 : 0.07),
            palette.module,
          ),
          border: Border.all(color: color.withValues(alpha: 0.32)),
          borderRadius: YeknomRadii.medium,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final inlineAction =
                action != null && constraints.maxWidth >= _inlineActionWidth;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  // Centers the icon on the first line of text.
                  padding: const EdgeInsets.only(top: 1),
                  child: Icon(icon ?? _defaultIcon, color: color, size: 16),
                ),
                const SizedBox(width: YeknomSpacing.sm),
                Expanded(
                  child: action == null || inlineAction
                      ? text
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            text,
                            const SizedBox(height: YeknomSpacing.sm),
                            action!,
                          ],
                        ),
                ),
                if (inlineAction) ...[
                  const SizedBox(width: YeknomSpacing.md),
                  action!,
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  IconData get _defaultIcon => switch (tone) {
    YeknomTone.neutral || YeknomTone.info => Icons.info_outline_rounded,
    YeknomTone.accent => Icons.auto_awesome_outlined,
    YeknomTone.success => Icons.check_circle_outline_rounded,
    YeknomTone.warning => Icons.warning_amber_rounded,
    YeknomTone.danger => Icons.error_outline_rounded,
  };
}
