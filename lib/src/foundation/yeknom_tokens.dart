import 'package:flutter/widgets.dart';

abstract final class YeknomSpacing {
  static const xxs = 2.0;
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

abstract final class YeknomRadii {
  static const compact = BorderRadius.all(Radius.circular(6));
  static const control = BorderRadius.all(Radius.circular(9));
  static const medium = BorderRadius.all(Radius.circular(12));
  static const large = BorderRadius.all(Radius.circular(16));
  static const pill = BorderRadius.all(Radius.circular(999));
}

abstract final class YeknomTypography {
  /// Line height for supporting text that may wrap.
  static const bodyHeight = 1.45;

  /// Fixed-width style for code, identifiers and token values.
  ///
  /// The generic `monospace` family only resolves on some platforms, so the
  /// fallback list names the fixed-width fonts that ship with each system.
  static const mono = TextStyle(
    fontFamily: _monoFamily,
    fontFamilyFallback: _monoFallback,
  );

  /// Small fixed-width label above a group, such as `APPEARANCE` in a sidebar.
  ///
  /// Pass uppercase text: a [TextStyle] cannot change letter case. The style
  /// sets no color so it can follow the surrounding text; workbench chrome
  /// usually pairs it with `YeknomPalette.muted`.
  static const eyebrow = TextStyle(
    fontFamily: _monoFamily,
    fontFamilyFallback: _monoFallback,
    fontSize: 9.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.1,
    height: 1.3,
  );

  static const _monoFamily = 'Menlo';
  static const _monoFallback = [
    'SF Mono',
    'Cascadia Mono',
    'Consolas',
    'Roboto Mono',
    'DejaVu Sans Mono',
    'monospace',
  ];
}
