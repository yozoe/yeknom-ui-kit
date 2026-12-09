import 'package:flutter/material.dart';

import '../foundation/yeknom_palette.dart';
import '../foundation/yeknom_tokens.dart';

abstract final class YeknomTheme {
  static ThemeData light({
    YeknomPalette? palette,
    YeknomColorPreset preset = YeknomColorPreset.workbench,
  }) {
    return build(Brightness.light, palette: palette, preset: preset);
  }

  static ThemeData dark({
    YeknomPalette? palette,
    YeknomColorPreset preset = YeknomColorPreset.workbench,
  }) {
    return build(Brightness.dark, palette: palette, preset: preset);
  }

  /// Builds a theme from a curated [preset] or an explicitly supplied
  /// [palette]. When both are provided, [palette] takes precedence.
  static ThemeData build(
    Brightness brightness, {
    YeknomPalette? palette,
    YeknomColorPreset preset = YeknomColorPreset.workbench,
  }) {
    final resolvedPalette =
        palette ?? YeknomPalette.fromPreset(preset, brightness);
    final dark = brightness == Brightness.dark;
    final base = ThemeData(useMaterial3: true, brightness: brightness);
    final scheme =
        ColorScheme.fromSeed(
          seedColor: resolvedPalette.active,
          brightness: brightness,
        ).copyWith(
          primary: resolvedPalette.active,
          onPrimary:
              ThemeData.estimateBrightnessForColor(resolvedPalette.active) ==
                  Brightness.dark
              ? Colors.white
              : const Color(0xFF102226),
          primaryContainer: resolvedPalette.selected,
          onPrimaryContainer: resolvedPalette.trace,
          secondary: resolvedPalette.signal,
          onSecondary: resolvedPalette.onSignal,
          secondaryContainer: resolvedPalette.signalSelected,
          onSecondaryContainer: resolvedPalette.trace,
          surface: resolvedPalette.module,
          onSurface: resolvedPalette.trace,
          surfaceContainerLowest: resolvedPalette.bench,
          surfaceContainerLow: resolvedPalette.bench,
          surfaceContainer: resolvedPalette.module,
          surfaceContainerHigh: resolvedPalette.field,
          surfaceContainerHighest: resolvedPalette.raised,
          outline: resolvedPalette.controlBorder,
          outlineVariant: resolvedPalette.border,
          error: resolvedPalette.fault,
          onError:
              ThemeData.estimateBrightnessForColor(resolvedPalette.fault) ==
                  Brightness.dark
              ? Colors.white
              : const Color(0xFF32120D),
          errorContainer: resolvedPalette.fault.withValues(
            alpha: dark ? 0.14 : 0.1,
          ),
          onErrorContainer: resolvedPalette.fault,
        );
    final textTheme = base.textTheme
        .apply(
          bodyColor: resolvedPalette.trace,
          displayColor: resolvedPalette.trace,
        )
        .copyWith(
          headlineSmall: base.textTheme.headlineSmall?.copyWith(
            color: resolvedPalette.trace,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
          titleLarge: base.textTheme.titleLarge?.copyWith(
            color: resolvedPalette.trace,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
          titleMedium: base.textTheme.titleMedium?.copyWith(
            color: resolvedPalette.trace,
            fontWeight: FontWeight.w600,
          ),
          titleSmall: base.textTheme.titleSmall?.copyWith(
            color: resolvedPalette.trace,
            fontWeight: FontWeight.w600,
          ),
          bodySmall: base.textTheme.bodySmall?.copyWith(
            color: resolvedPalette.muted,
          ),
          labelMedium: base.textTheme.labelMedium?.copyWith(
            color: resolvedPalette.muted,
            fontWeight: FontWeight.w600,
          ),
        );
    final fieldBorder = OutlineInputBorder(
      borderRadius: YeknomRadii.control,
      borderSide: BorderSide(color: resolvedPalette.controlBorder),
    );
    const compactShape = RoundedRectangleBorder(
      borderRadius: YeknomRadii.control,
    );
    // One height for every button, independent of the platform's density.
    const buttonSize = Size(44, 36);
    const buttonTextStyle = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
    );

    return base.copyWith(
      extensions: <ThemeExtension<dynamic>>[resolvedPalette],
      colorScheme: scheme,
      scaffoldBackgroundColor: resolvedPalette.bench,
      canvasColor: resolvedPalette.module,
      dividerColor: resolvedPalette.border,
      splashFactory: NoSplash.splashFactory,
      textTheme: textTheme,
      iconTheme: base.iconTheme.copyWith(
        color: resolvedPalette.muted,
        size: 19,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: resolvedPalette.module,
        foregroundColor: resolvedPalette.trace,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 66,
        titleSpacing: 14,
        shape: Border(bottom: BorderSide(color: resolvedPalette.border)),
        titleTextStyle: TextStyle(
          color: resolvedPalette.trace,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: resolvedPalette.module,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: resolvedPalette.border),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: resolvedPalette.module,
        surfaceTintColor: Colors.transparent,
        elevation: 16,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: resolvedPalette.border),
        ),
        titleTextStyle: TextStyle(
          color: resolvedPalette.trace,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
        contentTextStyle: TextStyle(
          color: resolvedPalette.trace,
          fontSize: 13,
          height: 1.45,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: resolvedPalette.border,
        space: 1,
        thickness: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: resolvedPalette.field,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        labelStyle: TextStyle(color: resolvedPalette.muted, fontSize: 13),
        hintStyle: TextStyle(color: resolvedPalette.muted, fontSize: 13),
        prefixIconColor: resolvedPalette.muted,
        suffixIconColor: resolvedPalette.muted,
        // Icons must not make a field taller than one without icons.
        prefixIconConstraints: const BoxConstraints(minWidth: 40),
        suffixIconConstraints: const BoxConstraints(minWidth: 40),
        border: fieldBorder,
        enabledBorder: fieldBorder,
        disabledBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: resolvedPalette.border),
        ),
        focusedBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: resolvedPalette.active, width: 1.6),
        ),
        errorBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: resolvedPalette.fault),
        ),
        focusedErrorBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: resolvedPalette.fault, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style:
            FilledButton.styleFrom(
              elevation: 0,
              minimumSize: buttonSize,
              visualDensity: VisualDensity.standard,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              textStyle: buttonTextStyle,
              shape: compactShape,
            ).copyWith(
              side: _ButtonSide(
                focused: BorderSide(
                  color: resolvedPalette.trace,
                  width: 2,
                  strokeAlign: BorderSide.strokeAlignOutside,
                ),
              ),
            ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style:
            OutlinedButton.styleFrom(
              foregroundColor: resolvedPalette.trace,
              minimumSize: buttonSize,
              visualDensity: VisualDensity.standard,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              textStyle: buttonTextStyle,
              shape: compactShape,
            ).copyWith(
              side: _ButtonSide(
                resting: BorderSide(color: resolvedPalette.controlBorder),
                disabled: BorderSide(color: resolvedPalette.border),
                focused: BorderSide(color: resolvedPalette.active, width: 2),
              ),
            ),
      ),
      textButtonTheme: TextButtonThemeData(
        style:
            TextButton.styleFrom(
              minimumSize: buttonSize,
              visualDensity: VisualDensity.standard,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              textStyle: buttonTextStyle,
              shape: compactShape,
            ).copyWith(
              side: _ButtonSide(
                focused: BorderSide(color: resolvedPalette.active, width: 2),
              ),
            ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: resolvedPalette.muted,
          disabledForegroundColor: resolvedPalette.faint.withValues(alpha: 0.6),
          shape: compactShape,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          visualDensity: VisualDensity.compact,
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
          shape: const WidgetStatePropertyAll(compactShape),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return resolvedPalette.faint.withValues(alpha: 0.7);
          }
          if (states.contains(WidgetState.selected)) {
            return dark ? resolvedPalette.bench : Colors.white;
          }
          return resolvedPalette.muted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return resolvedPalette.field.withValues(alpha: 0.6);
          }
          if (states.contains(WidgetState.selected)) {
            return resolvedPalette.active;
          }
          return resolvedPalette.field;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return resolvedPalette.active;
          }
          return resolvedPalette.controlBorder;
        }),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: resolvedPalette.field,
        selectedColor: resolvedPalette.selected,
        disabledColor: resolvedPalette.field.withValues(alpha: 0.55),
        side: BorderSide(color: resolvedPalette.border),
        labelStyle: TextStyle(color: resolvedPalette.trace, fontSize: 12),
        secondaryLabelStyle: TextStyle(
          color: resolvedPalette.active,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
        checkmarkColor: resolvedPalette.active,
        shape: compactShape,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: resolvedPalette.muted,
        textColor: resolvedPalette.trace,
        selectedColor: resolvedPalette.active,
        selectedTileColor: resolvedPalette.selected,
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        shape: compactShape,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: resolvedPalette.module,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: resolvedPalette.border),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: dark
              ? Color.alphaBlend(
                  resolvedPalette.trace.withValues(alpha: 0.14),
                  resolvedPalette.module,
                )
              : resolvedPalette.trace,
          borderRadius: BorderRadius.circular(7),
        ),
        textStyle: TextStyle(
          color: dark ? resolvedPalette.trace : resolvedPalette.module,
          fontSize: 12,
        ),
        waitDuration: const Duration(milliseconds: 450),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        linearTrackColor: resolvedPalette.field,
        circularTrackColor: resolvedPalette.field,
      ),
      scrollbarTheme: base.scrollbarTheme.copyWith(
        thumbColor: WidgetStatePropertyAll(resolvedPalette.controlBorder),
        radius: const Radius.circular(999),
        thickness: const WidgetStatePropertyAll(5),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: resolvedPalette.active,
        selectionColor: resolvedPalette.active.withValues(alpha: 0.22),
        selectionHandleColor: resolvedPalette.active,
      ),
    );
  }
}

/// Button border per state. Compares by value so equal themes stay equal.
@immutable
class _ButtonSide implements WidgetStateProperty<BorderSide?> {
  const _ButtonSide({required this.focused, this.resting, this.disabled});

  final BorderSide focused;
  final BorderSide? resting;
  final BorderSide? disabled;

  @override
  BorderSide? resolve(Set<WidgetState> states) {
    if (states.contains(WidgetState.disabled)) return disabled;
    if (states.contains(WidgetState.focused)) return focused;
    return resting;
  }

  @override
  bool operator ==(Object other) {
    return other is _ButtonSide &&
        other.focused == focused &&
        other.resting == resting &&
        other.disabled == disabled;
  }

  @override
  int get hashCode => Object.hash(focused, resting, disabled);
}
