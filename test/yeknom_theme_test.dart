import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yeknom_ui_kit/yeknom_ui_kit.dart';

void main() {
  test('themes disable Material ink splashes for every brightness', () {
    for (final brightness in Brightness.values) {
      final theme = YeknomTheme.build(brightness);

      expect(theme.splashFactory, NoSplash.splashFactory);
    }
  });

  group('YeknomPalette', () {
    test('provides the light semantic colors', () {
      final palette = YeknomPalette.fromBrightness(Brightness.light);

      expect(palette.bench, const Color(0xFFF4F8F8));
      expect(palette.module, const Color(0xFFFFFFFF));
      expect(palette.trace, const Color(0xFF142023));
      expect(palette.signal, const Color(0xFF495CC9));
      expect(palette.active, const Color(0xFF03767B));
      expect(palette.ack, const Color(0xFF007C45));
      expect(palette.fault, const Color(0xFFCC2538));
    });

    test('provides the dark semantic colors', () {
      final palette = YeknomPalette.fromBrightness(Brightness.dark);

      expect(palette.bench, const Color(0xFF0D1416));
      expect(palette.module, const Color(0xFF161E20));
      expect(palette.trace, const Color(0xFFE6EDED));
      expect(palette.signal, const Color(0xFF9CABFA));
      expect(palette.active, const Color(0xFF4AD1D1));
      expect(palette.ack, const Color(0xFF5CD695));
      expect(palette.fault, const Color(0xFFF8767A));
    });

    test('supports custom values and interpolation', () {
      final light = YeknomPalette.fromBrightness(Brightness.light);
      final dark = YeknomPalette.fromBrightness(Brightness.dark);
      final custom = light.copyWith(active: Colors.purple);
      final midpoint = light.lerp(dark, 0.5);

      expect(custom.active, Colors.purple);
      expect(custom.signal, light.signal);
      expect(midpoint.active, Color.lerp(light.active, dark.active, 0.5));
      expect(midpoint.dark, isTrue);
    });

    test('provides distinct light and dark color presets', () {
      final lightActiveColors = <Color>{};
      final darkActiveColors = <Color>{};

      for (final preset in YeknomColorPreset.values) {
        final light = YeknomPalette.fromPreset(preset, Brightness.light);
        final dark = YeknomPalette.fromPreset(preset, Brightness.dark);

        expect(light.dark, isFalse, reason: preset.name);
        expect(dark.dark, isTrue, reason: preset.name);
        expect(light.module, isNot(light.bench), reason: preset.name);
        expect(dark.module, isNot(dark.bench), reason: preset.name);
        lightActiveColors.add(light.active);
        darkActiveColors.add(dark.active);
      }

      expect(lightActiveColors, hasLength(YeknomColorPreset.values.length));
      expect(darkActiveColors, hasLength(YeknomColorPreset.values.length));
    });

    test('uses the workbench palette as the default', () {
      for (final brightness in Brightness.values) {
        final defaultPalette = YeknomPalette.fromBrightness(brightness);
        final workbenchPalette = YeknomPalette.fromPreset(
          YeknomColorPreset.workbench,
          brightness,
        );

        expect(
          [
            defaultPalette.bench,
            defaultPalette.module,
            defaultPalette.trace,
            defaultPalette.signal,
            defaultPalette.active,
            defaultPalette.ack,
            defaultPalette.fault,
            defaultPalette.warning,
            defaultPalette.onSignal,
          ],
          [
            workbenchPalette.bench,
            workbenchPalette.module,
            workbenchPalette.trace,
            workbenchPalette.signal,
            workbenchPalette.active,
            workbenchPalette.ack,
            workbenchPalette.fault,
            workbenchPalette.warning,
            workbenchPalette.onSignal,
          ],
        );
      }
    });

    test('near-black presets keep their dark surfaces close to black', () {
      for (final preset in [
        YeknomColorPreset.obsidian,
        YeknomColorPreset.midnight,
        YeknomColorPreset.volt,
      ]) {
        final palette = YeknomPalette.fromPreset(preset, Brightness.dark);

        expect(
          palette.bench.computeLuminance(),
          lessThan(0.005),
          reason: '${preset.name} bench',
        );
        expect(
          palette.module.computeLuminance(),
          lessThan(0.012),
          reason: '${preset.name} module',
        );
        expect(
          _contrast(palette.module, palette.trace),
          greaterThanOrEqualTo(7),
          reason: '${preset.name} primary text',
        );
      }
    });

    test('obsidian uses a neutral graphite active color', () {
      final light = YeknomPalette.fromPreset(
        YeknomColorPreset.obsidian,
        Brightness.light,
      );
      final dark = YeknomPalette.fromPreset(
        YeknomColorPreset.obsidian,
        Brightness.dark,
      );

      expect(light.active, const Color(0xFF1C1E22));
      expect(dark.active, const Color(0xFFDCDEE2));
      expect(_contrast(light.active, light.module), greaterThanOrEqualTo(4.5));
      expect(_contrast(dark.active, dark.module), greaterThanOrEqualTo(4.5));

      final neutralStatus = Color.alphaBlend(
        YeknomTone.neutral.resolve(dark),
        dark.module,
      );
      expect(
        _contrast(neutralStatus, dark.module),
        greaterThanOrEqualTo(3),
        reason: 'dark neutral status indicators remain visible',
      );
      expect(
        _contrast(dark.active, neutralStatus),
        greaterThanOrEqualTo(1.75),
        reason: 'dark info and neutral status indicators remain distinct',
      );
    });

    test('sage preset avoids pure white and pure black surfaces', () {
      final light = YeknomPalette.fromPreset(
        YeknomColorPreset.sage,
        Brightness.light,
      );
      final dark = YeknomPalette.fromPreset(
        YeknomColorPreset.sage,
        Brightness.dark,
      );

      expect(light.bench, isNot(Colors.white));
      expect(light.module, isNot(Colors.white));
      expect(dark.bench, isNot(Colors.black));
      expect(dark.module, isNot(Colors.black));
      expect(_contrast(light.module, light.trace), greaterThanOrEqualTo(7));
      expect(_contrast(dark.module, dark.trace), greaterThanOrEqualTo(7));
    });

    test('morandi uses muted warm neutrals with readable semantic accents', () {
      for (final brightness in Brightness.values) {
        final palette = YeknomPalette.fromPreset(
          YeknomColorPreset.morandi,
          brightness,
        );

        expect(palette.bench, isNot(Colors.white), reason: brightness.name);
        expect(palette.module, isNot(Colors.white), reason: brightness.name);
        expect(palette.bench, isNot(Colors.black), reason: brightness.name);
        expect(palette.module, isNot(Colors.black), reason: brightness.name);
        expect(
          _contrast(palette.trace, palette.module),
          greaterThanOrEqualTo(7),
          reason: '${brightness.name} primary text',
        );
        for (final color in [
          palette.active,
          palette.ack,
          palette.fault,
          palette.warning,
        ]) {
          expect(
            _contrast(color, palette.module),
            greaterThanOrEqualTo(3),
            reason: '${brightness.name} semantic accent',
          );
        }
      }
    });

    test('muted text meets contrast after compositing on surfaces', () {
      for (final preset in YeknomColorPreset.values) {
        for (final brightness in Brightness.values) {
          final palette = YeknomPalette.fromPreset(preset, brightness);

          for (final surface in [palette.bench, palette.module]) {
            final composited = Color.alphaBlend(palette.muted, surface);
            expect(
              _contrast(composited, surface),
              greaterThanOrEqualTo(4.5),
              reason: '${preset.name} ${brightness.name}',
            );
          }
        }
      }
    });

    test('accents and status colors are readable as text on surfaces', () {
      for (final preset in YeknomColorPreset.values) {
        for (final brightness in Brightness.values) {
          final palette = YeknomPalette.fromPreset(preset, brightness);

          for (final MapEntry(key: name, value: color) in _semanticColors(
            palette,
          ).entries) {
            for (final surface in [palette.bench, palette.module]) {
              expect(
                _contrast(color, surface),
                greaterThanOrEqualTo(4.5),
                reason: '${preset.name} ${brightness.name} $name',
              );
            }
          }
          expect(
            _contrast(palette.active, palette.selected),
            greaterThanOrEqualTo(4.5),
            reason: '${preset.name} ${brightness.name} selected item',
          );
        }
      }
    });

    test('accents and status colors stay perceptually distinct', () {
      for (final preset in YeknomColorPreset.values) {
        for (final brightness in Brightness.values) {
          final colors = _semanticColors(
            YeknomPalette.fromPreset(preset, brightness),
          ).entries.toList();

          for (final (index, first) in colors.indexed) {
            for (final second in colors.skip(index + 1)) {
              expect(
                _perceptualDistance(first.value, second.value),
                greaterThanOrEqualTo(0.065),
                reason:
                    '${preset.name} ${brightness.name} '
                    '${first.key}/${second.key}',
              );
            }
          }
        }
      }
    });

    test('neutral status indicators meet graphical contrast on surfaces', () {
      for (final preset in YeknomColorPreset.values) {
        for (final brightness in Brightness.values) {
          final palette = YeknomPalette.fromPreset(preset, brightness);
          final neutral = YeknomTone.neutral.resolve(palette);

          for (final surface in [palette.bench, palette.module]) {
            final badgeBackground = Color.alphaBlend(
              neutral.withValues(alpha: 0.09),
              surface,
            );
            expect(
              _contrast(neutral, badgeBackground),
              greaterThanOrEqualTo(3),
              reason: '${preset.name} ${brightness.name}',
            );
          }
        }
      }
    });
  });

  testWidgets('theme attaches its palette and maps component colors', (
    tester,
  ) async {
    late ThemeData theme;
    late YeknomPalette palette;

    await tester.pumpWidget(
      MaterialApp(
        theme: YeknomTheme.light(),
        home: Builder(
          builder: (context) {
            theme = Theme.of(context);
            palette = YeknomPalette.of(context);
            return const SizedBox();
          },
        ),
      ),
    );

    expect(theme.scaffoldBackgroundColor, palette.bench);
    expect(theme.colorScheme.primary, palette.active);
    expect(theme.colorScheme.secondary, palette.signal);
    expect(theme.colorScheme.error, palette.fault);
    expect(theme.inputDecorationTheme.fillColor, palette.field);
    expect(
      theme.switchTheme.trackColor?.resolve({WidgetState.selected}),
      palette.active,
    );
    expect(theme.dialogTheme.backgroundColor, palette.module);
    expect(theme.extension<YeknomPalette>(), same(palette));
  });

  test('tooltips follow the palette and stay readable', () {
    for (final preset in YeknomColorPreset.values) {
      for (final brightness in Brightness.values) {
        final tooltip = YeknomTheme.build(
          brightness,
          preset: preset,
        ).tooltipTheme;

        expect(
          _contrast(
            (tooltip.decoration! as BoxDecoration).color!,
            tooltip.textStyle!.color!,
          ),
          greaterThanOrEqualTo(7),
          reason: '${preset.name} ${brightness.name}',
        );
      }
    }
  });

  test('theme accepts a custom palette', () {
    final custom = YeknomPalette.fromBrightness(
      Brightness.light,
    ).copyWith(active: Colors.yellow);
    final theme = YeknomTheme.light(palette: custom);

    expect(theme.colorScheme.primary, Colors.yellow);
    expect(theme.colorScheme.onPrimary, const Color(0xFF102226));
    expect(
      _contrast(theme.colorScheme.primary, theme.colorScheme.onPrimary),
      greaterThanOrEqualTo(4.5),
    );
    expect(theme.extension<YeknomPalette>(), same(custom));
  });

  test('theme applies a preset and gives an explicit palette precedence', () {
    final presetTheme = YeknomTheme.light(preset: YeknomColorPreset.pine);
    final custom = YeknomPalette.fromBrightness(
      Brightness.light,
    ).copyWith(active: Colors.yellow);
    final customTheme = YeknomTheme.light(
      preset: YeknomColorPreset.pine,
      palette: custom,
    );

    expect(
      presetTheme.extension<YeknomPalette>()?.active,
      YeknomPalette.fromPreset(YeknomColorPreset.pine, Brightness.light).active,
    );
    expect(customTheme.extension<YeknomPalette>(), same(custom));
  });

  test('solid color-scheme text roles meet normal-text contrast', () {
    for (final preset in YeknomColorPreset.values) {
      for (final theme in [
        YeknomTheme.light(preset: preset),
        YeknomTheme.dark(preset: preset),
      ]) {
        final scheme = theme.colorScheme;

        expect(
          _contrast(scheme.surface, scheme.onSurface),
          greaterThanOrEqualTo(4.5),
          reason: '${preset.name} surface',
        );
        expect(
          _contrast(scheme.primary, scheme.onPrimary),
          greaterThanOrEqualTo(4.5),
          reason: '${preset.name} primary',
        );
        expect(
          _contrast(scheme.secondary, scheme.onSecondary),
          greaterThanOrEqualTo(4.5),
          reason: '${preset.name} secondary',
        );
        expect(
          _contrast(scheme.error, scheme.onError),
          greaterThanOrEqualTo(4.5),
          reason: '${preset.name} error',
        );
      }
    }
  });
}

Map<String, Color> _semanticColors(YeknomPalette palette) => {
  'signal': palette.signal,
  'active': palette.active,
  'ack': palette.ack,
  'fault': palette.fault,
  'warning': palette.warning,
};

/// Euclidean distance in OKLab, where equal steps look roughly equal.
double _perceptualDistance(Color first, Color second) {
  final (l1, a1, b1) = _okLab(first);
  final (l2, a2, b2) = _okLab(second);
  return math.sqrt(
    math.pow(l1 - l2, 2) + math.pow(a1 - a2, 2) + math.pow(b1 - b2, 2),
  );
}

(double, double, double) _okLab(Color color) {
  double linear(double channel) => channel <= 0.04045
      ? channel / 12.92
      : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
  double cubeRoot(double value) => math.pow(value, 1 / 3).toDouble();
  final r = linear(color.r);
  final g = linear(color.g);
  final b = linear(color.b);
  final l = cubeRoot(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  final m = cubeRoot(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  final s = cubeRoot(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  return (
    0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
    1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
    0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
  );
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
