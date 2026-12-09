import 'package:flutter/material.dart';

import '../foundation/yeknom_palette.dart';
import '../foundation/yeknom_tokens.dart';
import 'yeknom_tile_subtitle.dart';

// A smaller corner than any surface radius: at 18 px wide, larger corners make
// a checkbox look like a radio button.
const _checkboxShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(5)),
);

/// A compact checkbox that follows the active [YeknomPalette].
class YeknomCheckbox extends StatelessWidget {
  const YeknomCheckbox({
    required this.value,
    required this.onChanged,
    super.key,
    this.tristate = false,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.materialTapTargetSize,
    this.isError = false,
  }) : assert(tristate || value != null);

  final bool? value;
  final ValueChanged<bool?>? onChanged;
  final bool tristate;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;
  final MaterialTapTargetSize? materialTapTargetSize;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    return Checkbox(
      value: value,
      onChanged: onChanged,
      tristate: tristate,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      materialTapTargetSize: materialTapTargetSize,
      isError: isError,
      fillColor: _fillColor(palette, isError: isError),
      checkColor: _checkColor(isError ? palette.fault : palette.active),
      side: _side(palette, isError: isError),
      shape: _checkboxShape,
    );
  }
}

/// A checkbox paired with a title and optional supporting content.
class YeknomCheckboxTile extends StatelessWidget {
  const YeknomCheckboxTile({
    required this.value,
    required this.onChanged,
    required this.title,
    super.key,
    this.subtitle,
    this.secondary,
    this.contentPadding,
    this.dense,
    this.controlAffinity = ListTileControlAffinity.platform,
    this.tristate = false,
    this.semanticLabel,
    this.isError = false,
  }) : assert(tristate || value != null);

  final bool? value;
  final ValueChanged<bool?>? onChanged;
  final Widget title;
  final Widget? subtitle;
  final Widget? secondary;
  final EdgeInsetsGeometry? contentPadding;
  final bool? dense;
  final ListTileControlAffinity controlAffinity;
  final bool tristate;
  final String? semanticLabel;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    return Material(
      color: Colors.transparent,
      child: _TileSpacing(
        child: CheckboxListTile(
          value: value,
          onChanged: onChanged,
          tristate: tristate,
          title: title,
          subtitle: subtitle == null
              ? null
              : YeknomTileSubtitle(
                  enabled: onChanged != null,
                  child: subtitle!,
                ),
          secondary: secondary,
          contentPadding: contentPadding,
          dense: dense,
          controlAffinity: controlAffinity,
          isError: isError,
          checkboxSemanticLabel: semanticLabel,
          fillColor: _fillColor(palette, isError: isError),
          checkColor: _checkColor(isError ? palette.fault : palette.active),
          side: _side(palette, isError: isError),
          checkboxShape: _checkboxShape,
        ),
      ),
    );
  }
}

/// Keeps a leading control close to its title. The whole row is tappable, so
/// the control does not need Material's wider leading column.
class _TileSpacing extends StatelessWidget {
  const _TileSpacing({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ListTileTheme.merge(
      minLeadingWidth: 0,
      horizontalTitleGap: YeknomSpacing.xs,
      child: child,
    );
  }
}

/// Provides one selected value to descendant [YeknomRadio] controls.
class YeknomRadioGroup<T> extends StatelessWidget {
  const YeknomRadioGroup({
    required this.groupValue,
    required this.onChanged,
    required this.child,
    super.key,
  });

  final T? groupValue;
  final ValueChanged<T?> onChanged;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RadioGroup<T>(
      groupValue: groupValue,
      onChanged: onChanged,
      child: child,
    );
  }
}

/// A compact radio button for use inside a [YeknomRadioGroup].
class YeknomRadio<T> extends StatelessWidget {
  const YeknomRadio({
    required this.value,
    super.key,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.toggleable = false,
    this.enabled = true,
    this.materialTapTargetSize,
  });

  final T value;
  final String? semanticLabel;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool toggleable;
  final bool enabled;
  final MaterialTapTargetSize? materialTapTargetSize;

  @override
  Widget build(BuildContext context) {
    final hasGroup = RadioGroup.maybeOf<T>(context) != null;
    assert(hasGroup, 'YeknomRadio must have a YeknomRadioGroup ancestor.');
    final palette = YeknomPalette.of(context);
    final radio = Radio<T>(
      value: value,
      toggleable: toggleable,
      enabled: enabled && hasGroup,
      focusNode: focusNode,
      autofocus: autofocus,
      materialTapTargetSize: materialTapTargetSize,
      fillColor: _fillColor(palette),
      backgroundColor: _backgroundColor(palette),
      side: _side(palette),
    );
    if (semanticLabel == null) return radio;
    return Semantics(label: semanticLabel, child: radio);
  }
}

/// A radio option with a full-width interactive title row.
class YeknomRadioTile<T> extends StatelessWidget {
  const YeknomRadioTile({
    required this.value,
    required this.title,
    super.key,
    this.subtitle,
    this.secondary,
    this.contentPadding,
    this.dense,
    this.controlAffinity = ListTileControlAffinity.platform,
    this.toggleable = false,
    this.enabled = true,
  });

  final T value;
  final Widget title;
  final Widget? subtitle;
  final Widget? secondary;
  final EdgeInsetsGeometry? contentPadding;
  final bool? dense;
  final ListTileControlAffinity controlAffinity;
  final bool toggleable;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final hasGroup = RadioGroup.maybeOf<T>(context) != null;
    assert(hasGroup, 'YeknomRadioTile must have a YeknomRadioGroup ancestor.');
    final palette = YeknomPalette.of(context);
    return Material(
      color: Colors.transparent,
      child: _TileSpacing(
        child: RadioListTile<T>(
          value: value,
          toggleable: toggleable,
          enabled: enabled && hasGroup,
          title: title,
          subtitle: subtitle == null
              ? null
              : YeknomTileSubtitle(
                  enabled: enabled && hasGroup,
                  child: subtitle!,
                ),
          secondary: secondary,
          contentPadding: contentPadding,
          dense: dense,
          controlAffinity: controlAffinity,
          fillColor: _fillColor(palette),
          radioBackgroundColor: _backgroundColor(palette),
          radioSide: _side(palette),
        ),
      ),
    );
  }
}

WidgetStateProperty<Color?> _fillColor(
  YeknomPalette palette, {
  bool isError = false,
}) {
  return WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.disabled)) return palette.faint;
    if (states.contains(WidgetState.error)) return palette.fault;
    if (states.contains(WidgetState.selected)) {
      return isError ? palette.fault : palette.active;
    }
    return Colors.transparent;
  });
}

WidgetStateProperty<Color?> _backgroundColor(YeknomPalette palette) {
  return WidgetStatePropertyAll(palette.field);
}

WidgetStateBorderSide _side(YeknomPalette palette, {bool isError = false}) {
  return WidgetStateBorderSide.resolveWith((states) {
    if (states.contains(WidgetState.disabled)) {
      return BorderSide(color: palette.faint);
    }
    if (states.contains(WidgetState.error) || isError) {
      return BorderSide(color: palette.fault);
    }
    if (states.contains(WidgetState.selected)) {
      return BorderSide(color: palette.active);
    }
    return BorderSide(color: _selectionOutline(palette));
  });
}

Color _selectionOutline(YeknomPalette palette) {
  final preferred = Color.alphaBlend(palette.controlBorder, palette.field);
  if (_contrast(preferred, palette.field) >= 3) {
    return preferred;
  }
  final muted = Color.alphaBlend(palette.muted, palette.field);
  if (_contrast(muted, palette.field) >= 3) return muted;
  if (_contrast(palette.trace, palette.field) >= 3) return palette.trace;

  return _contrast(Colors.black, palette.field) >
          _contrast(Colors.white, palette.field)
      ? Colors.black
      : Colors.white;
}

Color _checkColor(Color fillColor) {
  return ThemeData.estimateBrightnessForColor(fillColor) == Brightness.dark
      ? Colors.white
      : const Color(0xFF102226);
}

double _contrast(Color first, Color second) {
  final firstLuminance = first.computeLuminance();
  final secondLuminance = second.computeLuminance();
  final lighter = firstLuminance > secondLuminance
      ? firstLuminance
      : secondLuminance;
  final darker = firstLuminance > secondLuminance
      ? secondLuminance
      : firstLuminance;
  return (lighter + 0.05) / (darker + 0.05);
}
