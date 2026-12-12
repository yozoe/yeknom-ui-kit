import 'package:flutter/material.dart';

/// Curated color combinations for Yeknom desktop tools.
///
/// Brightness is intentionally independent from the preset: every preset has
/// a light and dark palette so applications can still follow the system theme.
///
/// Restore a stored preset by name with `YeknomColorPreset.values.asNameMap()`
/// and fall back to a default for names that no longer exist.
enum YeknomColorPreset {
  workbench('工作台'),
  graphite('石墨'),
  obsidian('黑曜'),
  midnight('午夜'),
  sage('护眼'),
  morandi('莫兰迪'),
  pine('松林'),
  frost('雪境'),
  ink('纸墨'),
  sunset('晚霞'),
  matcha('抹茶'),
  burgundy('酒红'),
  volt('电光'),
  seaSalt('海盐');

  const YeknomColorPreset(this.label);

  /// The preset's Chinese display name, such as `工作台` for [workbench].
  ///
  /// Applications in other languages can map [name] to their own wording.
  final String label;
}

/// Semantic colors used by the Yeknom workbench visual language.
@immutable
class YeknomPalette extends ThemeExtension<YeknomPalette> {
  const YeknomPalette({
    required this.dark,
    required this.bench,
    required this.module,
    required this.trace,
    required this.signal,
    required this.active,
    required this.ack,
    required this.fault,
    required this.warning,
    required this.onSignal,
    required this.muted,
    required this.faint,
    required this.border,
    required this.controlBorder,
    required this.field,
    required this.raised,
    required this.selected,
    required this.signalSelected,
  });

  /// Builds the default Yeknom workbench palette.
  ///
  /// New code that exposes a color preference can use [YeknomPalette.fromPreset].
  factory YeknomPalette.fromBrightness(Brightness brightness) {
    return YeknomPalette.fromPreset(YeknomColorPreset.workbench, brightness);
  }

  /// Builds a semantic palette from a curated color [preset].
  ///
  /// Surfaces carry only a trace of the preset's hue. Accents and status colors
  /// stay readable as text (4.5:1) on both surfaces and clearly distinct from
  /// one another; `yeknom_theme_test.dart` enforces both for every preset.
  factory YeknomPalette.fromPreset(
    YeknomColorPreset preset,
    Brightness brightness,
  ) {
    final dark = brightness == Brightness.dark;
    final colors = switch (preset) {
      YeknomColorPreset.workbench =>
        dark
            ? const _PaletteCore(
                bench: Color(0xFF0D1416),
                module: Color(0xFF161E20),
                trace: Color(0xFFE6EDED),
                signal: Color(0xFF9CABFA),
                active: Color(0xFF4AD1D1),
                ack: Color(0xFF5CD695),
                fault: Color(0xFFF8767A),
                warning: Color(0xFFFBB54A),
              )
            : const _PaletteCore(
                bench: Color(0xFFF4F8F8),
                module: Color(0xFFFFFFFF),
                trace: Color(0xFF142023),
                signal: Color(0xFF495CC9),
                active: Color(0xFF03767B),
                ack: Color(0xFF007C45),
                fault: Color(0xFFCC2538),
                warning: Color(0xFFB65403),
              ),
      YeknomColorPreset.graphite =>
        dark
            ? const _PaletteCore(
                bench: Color(0xFF141516),
                module: Color(0xFF1E1F21),
                trace: Color(0xFFEAEBEC),
                signal: Color(0xFFFD9156),
                active: Color(0xFFB5CADD),
                ack: Color(0xFF5CD695),
                fault: Color(0xFFF67591),
                warning: Color(0xFFEBBE42),
              )
            : const _PaletteCore(
                bench: Color(0xFFF5F6F7),
                module: Color(0xFFFFFFFF),
                trace: Color(0xFF1C1E21),
                signal: Color(0xFFBA4500),
                active: Color(0xFF445465),
                ack: Color(0xFF007C45),
                fault: Color(0xFFC9235B),
                warning: Color(0xFF9A6401),
              ),
      YeknomColorPreset.obsidian =>
        dark
            ? const _PaletteCore(
                bench: Color(0xFF050506),
                module: Color(0xFF0D0E10),
                trace: Color(0xFFECEDEF),
                signal: Color(0xFFE1D0A1),
                active: Color(0xFFDCDEE2),
                ack: Color(0xFF5CD695),
                fault: Color(0xFFF8767A),
                warning: Color(0xFFFBB54A),
              )
            : const _PaletteCore(
                bench: Color(0xFFF6F7F7),
                module: Color(0xFFFFFFFF),
                trace: Color(0xFF151618),
                signal: Color(0xFF53647D),
                active: Color(0xFF1C1E22),
                ack: Color(0xFF007C45),
                fault: Color(0xFFCC2538),
                warning: Color(0xFFB45300),
              ),
      YeknomColorPreset.midnight =>
        dark
            ? const _PaletteCore(
                bench: Color(0xFF04060D),
                module: Color(0xFF0C101B),
                trace: Color(0xFFE8EBF4),
                signal: Color(0xFF5FD8E9),
                active: Color(0xFF929EFE),
                ack: Color(0xFF5CD695),
                fault: Color(0xFFF8767A),
                warning: Color(0xFFFBB54A),
              )
            : const _PaletteCore(
                bench: Color(0xFFF5F6FC),
                module: Color(0xFFFEFEFE),
                trace: Color(0xFF1A1D2C),
                signal: Color(0xFF057488),
                active: Color(0xFF4B48CE),
                ack: Color(0xFF047A45),
                fault: Color(0xFFCB2336),
                warning: Color(0xFFB45300),
              ),
      YeknomColorPreset.sage =>
        dark
            ? const _PaletteCore(
                bench: Color(0xFF141915),
                module: Color(0xFF1D231E),
                trace: Color(0xFFDBE0D7),
                signal: Color(0xFFC8AEE0),
                active: Color(0xFF83C9CC),
                ack: Color(0xFF87CF8F),
                fault: Color(0xFFEA8283),
                warning: Color(0xFFF1B96A),
              )
            : const _PaletteCore(
                bench: Color(0xFFEEF3EB),
                module: Color(0xFFF9FAF5),
                trace: Color(0xFF202C24),
                signal: Color(0xFF6F568A),
                active: Color(0xFF20696D),
                ack: Color(0xFF38753C),
                fault: Color(0xFFB73B40),
                warning: Color(0xFFA75722),
              ),
      YeknomColorPreset.morandi =>
        dark
            ? const _PaletteCore(
                bench: Color(0xFF1D1A16),
                module: Color(0xFF282420),
                trace: Color(0xFFE0DAD1),
                signal: Color(0xFFC49EAF),
                active: Color(0xFF8BABBF),
                ack: Color(0xFF91B898),
                fault: Color(0xFFD78B7F),
                warning: Color(0xFFD4B482),
              )
            : const _PaletteCore(
                bench: Color(0xFFEAE5DD),
                module: Color(0xFFF6F3ED),
                trace: Color(0xFF2E2822),
                signal: Color(0xFF835A6D),
                active: Color(0xFF4C6A7C),
                ack: Color(0xFF4A6E51),
                fault: Color(0xFFA04E42),
                warning: Color(0xFF825F30),
              ),
      YeknomColorPreset.pine =>
        dark
            ? const _PaletteCore(
                bench: Color(0xFF0D1411),
                module: Color(0xFF161E1A),
                trace: Color(0xFFE6EDE8),
                signal: Color(0xFF9DB8F5),
                active: Color(0xFF6FC9A4),
                ack: Color(0xFFA6D65C),
                fault: Color(0xFFF8767A),
                warning: Color(0xFFFB9A4A),
              )
            : const _PaletteCore(
                bench: Color(0xFFF4F7F4),
                module: Color(0xFFFFFFFF),
                trace: Color(0xFF18211C),
                signal: Color(0xFF3A5FB0),
                active: Color(0xFF1B5E45),
                ack: Color(0xFF4B7A12),
                fault: Color(0xFFC42B3A),
                warning: Color(0xFFB4480A),
              ),
      YeknomColorPreset.frost =>
        dark
            ? const _PaletteCore(
                bench: Color(0xFF171D27),
                module: Color(0xFF1E2530),
                trace: Color(0xFFE8ECF3),
                signal: Color(0xFFE9A3C4),
                active: Color(0xFF8FCBEA),
                ack: Color(0xFF98D49B),
                fault: Color(0xFFFA8F90),
                warning: Color(0xFFF4BE6C),
              )
            : const _PaletteCore(
                bench: Color(0xFFF0F3F7),
                module: Color(0xFFFBFCFE),
                trace: Color(0xFF232B38),
                signal: Color(0xFFA23E6E),
                active: Color(0xFF34648F),
                ack: Color(0xFF2B7550),
                fault: Color(0xFFBE2F3C),
                warning: Color(0xFFA9560F),
              ),
      YeknomColorPreset.ink =>
        dark
            ? const _PaletteCore(
                bench: Color(0xFF14151A),
                module: Color(0xFF1D1F26),
                trace: Color(0xFFECE8DE),
                signal: Color(0xFFFF8F6B),
                active: Color(0xFF9DB6EC),
                ack: Color(0xFF74CF98),
                fault: Color(0xFFF5759A),
                warning: Color(0xFFEBC04C),
              )
            : const _PaletteCore(
                bench: Color(0xFFF6F3EC),
                module: Color(0xFFFDFBF6),
                trace: Color(0xFF1F2430),
                signal: Color(0xFFB93A1E),
                active: Color(0xFF27406F),
                ack: Color(0xFF2F7347),
                fault: Color(0xFFB3214F),
                warning: Color(0xFF94600A),
              ),
      YeknomColorPreset.sunset =>
        dark
            ? const _PaletteCore(
                bench: Color(0xFF17121A),
                module: Color(0xFF211B25),
                trace: Color(0xFFF2EBEF),
                signal: Color(0xFFAFA6FA),
                active: Color(0xFFFF8A66),
                ack: Color(0xFF5CD695),
                fault: Color(0xFFFA7FA9),
                warning: Color(0xFFF2C24A),
              )
            : const _PaletteCore(
                bench: Color(0xFFFBF6F5),
                module: Color(0xFFFFFFFF),
                trace: Color(0xFF2A1E24),
                signal: Color(0xFF5A4FC0),
                active: Color(0xFFC23C1C),
                ack: Color(0xFF0B7A4B),
                fault: Color(0xFFB81E55),
                warning: Color(0xFF946200),
              ),
      YeknomColorPreset.matcha =>
        dark
            ? const _PaletteCore(
                bench: Color(0xFF171A13),
                module: Color(0xFF20241B),
                trace: Color(0xFFE5E8DA),
                signal: Color(0xFFE5A3B0),
                active: Color(0xFFB9CE85),
                ack: Color(0xFF66CDB0),
                fault: Color(0xFFF58375),
                warning: Color(0xFFF2B45C),
              )
            : const _PaletteCore(
                bench: Color(0xFFF3F3E8),
                module: Color(0xFFFBFBF4),
                trace: Color(0xFF262B1E),
                signal: Color(0xFF8E3F52),
                active: Color(0xFF52682A),
                ack: Color(0xFF1D7560),
                fault: Color(0xFFBA3325),
                warning: Color(0xFFA35A08),
              ),
      YeknomColorPreset.burgundy =>
        dark
            ? const _PaletteCore(
                bench: Color(0xFF140E11),
                module: Color(0xFF1E161A),
                trace: Color(0xFFF1E9EB),
                signal: Color(0xFF86CBDD),
                active: Color(0xFFEE9AB4),
                ack: Color(0xFF6FD398),
                fault: Color(0xFFFF7D5C),
                warning: Color(0xFFF0C050),
              )
            : const _PaletteCore(
                bench: Color(0xFFF8F5F5),
                module: Color(0xFFFFFFFF),
                trace: Color(0xFF271A1E),
                signal: Color(0xFF27677A),
                active: Color(0xFF7F1F41),
                ack: Color(0xFF22774A),
                fault: Color(0xFFCB3517),
                warning: Color(0xFF966000),
              ),
      YeknomColorPreset.volt =>
        dark
            ? const _PaletteCore(
                bench: Color(0xFF08090A),
                module: Color(0xFF121315),
                trace: Color(0xFFEEF0EA),
                signal: Color(0xFFB9A2FF),
                active: Color(0xFFC8F04A),
                ack: Color(0xFF45D6A8),
                fault: Color(0xFFF8767A),
                warning: Color(0xFFFFA04D),
              )
            : const _PaletteCore(
                bench: Color(0xFFF6F7F3),
                module: Color(0xFFFFFFFF),
                trace: Color(0xFF181A14),
                signal: Color(0xFF6B3FD0),
                active: Color(0xFF4A6400),
                ack: Color(0xFF007A5E),
                fault: Color(0xFFCC2538),
                warning: Color(0xFFB54A00),
              ),
      YeknomColorPreset.seaSalt =>
        dark
            ? const _PaletteCore(
                bench: Color(0xFF0C151B),
                module: Color(0xFF151F27),
                trace: Color(0xFFE5EEF3),
                signal: Color(0xFFFF9C8A),
                active: Color(0xFF55C2F0),
                ack: Color(0xFF72D596),
                fault: Color(0xFFF57FA8),
                warning: Color(0xFFF2C14E),
              )
            : const _PaletteCore(
                bench: Color(0xFFF1F7FA),
                module: Color(0xFFFFFFFF),
                trace: Color(0xFF15232B),
                signal: Color(0xFFBC3F33),
                active: Color(0xFF07658C),
                ack: Color(0xFF1E7A48),
                fault: Color(0xFFB3205C),
                warning: Color(0xFF936000),
              ),
    };

    return YeknomPalette(
      dark: dark,
      bench: colors.bench,
      module: colors.module,
      trace: colors.trace,
      signal: colors.signal,
      active: colors.active,
      ack: colors.ack,
      fault: colors.fault,
      warning: colors.warning,
      onSignal:
          ThemeData.estimateBrightnessForColor(colors.signal) == Brightness.dark
          ? Colors.white
          : const Color(0xFF21170E),
      muted: colors.trace.withValues(alpha: dark ? 0.62 : 0.68),
      faint: colors.trace.withValues(alpha: dark ? 0.46 : 0.52),
      border: colors.trace.withValues(alpha: 0.1),
      controlBorder: colors.trace.withValues(alpha: dark ? 0.24 : 0.22),
      field: Color.alphaBlend(
        colors.trace.withValues(alpha: dark ? 0.035 : 0.025),
        colors.module,
      ),
      raised: Color.alphaBlend(
        colors.trace.withValues(alpha: dark ? 0.065 : 0.04),
        colors.module,
      ),
      selected: Color.alphaBlend(
        colors.active.withValues(alpha: dark ? 0.14 : 0.1),
        colors.module,
      ),
      signalSelected: Color.alphaBlend(
        colors.signal.withValues(alpha: dark ? 0.12 : 0.09),
        colors.module,
      ),
    );
  }

  /// Resolves the palette attached to [ThemeData], with a brightness fallback.
  static YeknomPalette of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<YeknomPalette>() ??
        YeknomPalette.fromBrightness(theme.brightness);
  }

  final bool dark;
  final Color bench;
  final Color module;
  final Color trace;
  final Color signal;
  final Color active;
  final Color ack;
  final Color fault;
  final Color warning;
  final Color onSignal;
  final Color muted;
  final Color faint;
  final Color border;
  final Color controlBorder;
  final Color field;
  final Color raised;
  final Color selected;
  final Color signalSelected;

  @override
  YeknomPalette copyWith({
    bool? dark,
    Color? bench,
    Color? module,
    Color? trace,
    Color? signal,
    Color? active,
    Color? ack,
    Color? fault,
    Color? warning,
    Color? onSignal,
    Color? muted,
    Color? faint,
    Color? border,
    Color? controlBorder,
    Color? field,
    Color? raised,
    Color? selected,
    Color? signalSelected,
  }) {
    return YeknomPalette(
      dark: dark ?? this.dark,
      bench: bench ?? this.bench,
      module: module ?? this.module,
      trace: trace ?? this.trace,
      signal: signal ?? this.signal,
      active: active ?? this.active,
      ack: ack ?? this.ack,
      fault: fault ?? this.fault,
      warning: warning ?? this.warning,
      onSignal: onSignal ?? this.onSignal,
      muted: muted ?? this.muted,
      faint: faint ?? this.faint,
      border: border ?? this.border,
      controlBorder: controlBorder ?? this.controlBorder,
      field: field ?? this.field,
      raised: raised ?? this.raised,
      selected: selected ?? this.selected,
      signalSelected: signalSelected ?? this.signalSelected,
    );
  }

  @override
  YeknomPalette lerp(covariant YeknomPalette? other, double t) {
    if (other == null) return this;
    return YeknomPalette(
      dark: t < 0.5 ? dark : other.dark,
      bench: Color.lerp(bench, other.bench, t)!,
      module: Color.lerp(module, other.module, t)!,
      trace: Color.lerp(trace, other.trace, t)!,
      signal: Color.lerp(signal, other.signal, t)!,
      active: Color.lerp(active, other.active, t)!,
      ack: Color.lerp(ack, other.ack, t)!,
      fault: Color.lerp(fault, other.fault, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onSignal: Color.lerp(onSignal, other.onSignal, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      faint: Color.lerp(faint, other.faint, t)!,
      border: Color.lerp(border, other.border, t)!,
      controlBorder: Color.lerp(controlBorder, other.controlBorder, t)!,
      field: Color.lerp(field, other.field, t)!,
      raised: Color.lerp(raised, other.raised, t)!,
      selected: Color.lerp(selected, other.selected, t)!,
      signalSelected: Color.lerp(signalSelected, other.signalSelected, t)!,
    );
  }
}

extension YeknomPaletteBuildContext on BuildContext {
  /// The nearest [YeknomPalette].
  YeknomPalette get yeknomPalette => YeknomPalette.of(this);
}

@immutable
class _PaletteCore {
  const _PaletteCore({
    required this.bench,
    required this.module,
    required this.trace,
    required this.signal,
    required this.active,
    required this.ack,
    required this.fault,
    required this.warning,
  });

  final Color bench;
  final Color module;
  final Color trace;
  final Color signal;
  final Color active;
  final Color ack;
  final Color fault;
  final Color warning;
}
