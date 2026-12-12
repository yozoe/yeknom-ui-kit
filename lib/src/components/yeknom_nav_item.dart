import 'package:flutter/material.dart';

import '../foundation/yeknom_palette.dart';
import '../foundation/yeknom_tokens.dart';

/// A destination in a workbench sidebar or section bar.
///
/// The selected item shows a 3px active bar at its start edge on a
/// `selected` background, without a border. A [compact] item shows only its
/// icon and explains itself with a tooltip, for collapsed sidebars.
///
/// The item is disabled when [onPressed] is null. It is always announced as a
/// selectable button, so assistive technology reports which destination is
/// current.
class YeknomNavItem extends StatefulWidget {
  const YeknomNavItem({
    required this.icon,
    required this.label,
    super.key,
    this.onPressed,
    this.selected = false,
    this.trailing,
    this.compact = false,
    this.tooltip,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool selected;

  /// Content after the label, such as a count. Hidden when [compact].
  final Widget? trailing;

  /// Shows only the icon, with [tooltip] (or [label]) as a tooltip.
  final bool compact;

  /// Tooltip for a [compact] item. Defaults to [label].
  final String? tooltip;

  /// Replaces [label] (and any [trailing] text) for assistive technology.
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<YeknomNavItem> createState() => _YeknomNavItemState();
}

class _YeknomNavItemState extends State<YeknomNavItem> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    final enabled = widget.onPressed != null;
    final selected = widget.selected;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 140);
    final background = selected
        ? palette.selected
        : _hovered && enabled
        ? palette.raised
        : palette.selected.withValues(alpha: 0);
    final foreground = selected ? palette.active : palette.muted;

    final bar = AnimatedContainer(
      duration: duration,
      width: 3,
      height: 22,
      decoration: BoxDecoration(
        color: selected ? palette.active : palette.active.withValues(alpha: 0),
        borderRadius: YeknomRadii.pill,
      ),
    );
    final icon = Icon(
      widget.icon,
      color: foreground,
      size: widget.compact ? 19 : 18,
    );

    Widget content;
    if (widget.compact) {
      // Fills the width a sidebar gives it, and keeps a 44x42 target when the
      // parent leaves the width open.
      content = ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 44, minHeight: 42),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Center(child: icon),
            PositionedDirectional(start: 0, top: 10, bottom: 10, child: bar),
          ],
        ),
      );
    } else {
      final label = Text(
        widget.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: selected ? palette.trace : palette.muted,
          fontSize: 12,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
        ),
      );
      content = Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(0, 10, 10, 10),
        // A sidebar gives the item a fixed width, so the label fills it and
        // pushes [trailing] to the end. A horizontal bar gives it unbounded
        // width, so the item hugs its content instead.
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bounded = constraints.hasBoundedWidth;
            return Row(
              mainAxisSize: bounded ? MainAxisSize.max : MainAxisSize.min,
              children: [
                bar,
                const SizedBox(width: 9),
                icon,
                const SizedBox(width: 9),
                if (bounded) Expanded(child: label) else Flexible(child: label),
                if (widget.trailing case final trailing?) ...[
                  const SizedBox(width: YeknomSpacing.sm),
                  IconTheme.merge(
                    data: IconThemeData(color: foreground, size: 17),
                    child: DefaultTextStyle.merge(
                      style: YeknomTypography.mono.copyWith(
                        color: foreground,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                      child: trailing,
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      );
    }

    // Only the visible text is replaced; the focus semantics of the ink well
    // still merge into the button.
    final semanticsOverride =
        widget.semanticLabel ?? (widget.compact ? widget.label : null);
    if (semanticsOverride != null) {
      content = ExcludeSemantics(child: content);
    }

    Widget item = AnimatedContainer(
      duration: duration,
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: background,
        borderRadius: YeknomRadii.control,
        // The focus ring is the only border, so keyboard users can find the
        // item without selected items gaining an outline.
        border: Border.all(
          color: _focused
              ? palette.active
              : palette.active.withValues(alpha: 0),
          width: 1.6,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: YeknomRadii.control,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onPressed,
          onHover: (value) {
            if (_hovered != value) setState(() => _hovered = value);
          },
          onFocusChange: (value) {
            if (_focused != value) setState(() => _focused = value);
          },
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          canRequestFocus: enabled,
          excludeFromSemantics: true,
          mouseCursor: enabled
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          overlayColor: WidgetStatePropertyAll(
            palette.active.withValues(alpha: 0.06),
          ),
          hoverColor: Colors.transparent,
          focusColor: Colors.transparent,
          child: content,
        ),
      ),
    );

    if (!enabled) {
      item = Opacity(opacity: 0.48, child: item);
    }

    item = MergeSemantics(
      child: Semantics(
        container: true,
        button: true,
        selected: selected,
        enabled: enabled,
        label: semanticsOverride,
        onTap: widget.onPressed,
        child: item,
      ),
    );

    if (widget.compact) {
      item = Tooltip(
        message: widget.tooltip ?? widget.label,
        excludeFromSemantics: true,
        child: item,
      );
    }
    return item;
  }
}
