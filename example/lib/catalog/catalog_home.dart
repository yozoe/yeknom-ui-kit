import 'package:flutter/material.dart';
import 'package:yeknom_ui_kit/yeknom_workbench.dart';

import 'catalog_section.dart';
import 'components_page.dart';
import 'foundations_page.dart';
import 'overview_page.dart';
import 'states_page.dart';

class CatalogHome extends StatelessWidget {
  const CatalogHome({
    required this.selected,
    required this.themeMode,
    required this.colorPreset,
    required this.onSectionChanged,
    required this.onThemeModeChanged,
    required this.onColorPresetChanged,
    super.key,
  });

  final CatalogSection selected;
  final ThemeMode themeMode;
  final YeknomColorPreset colorPreset;
  final ValueChanged<CatalogSection> onSectionChanged;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final ValueChanged<YeknomColorPreset> onColorPresetChanged;

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    return Scaffold(
      backgroundColor: palette.bench,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 960) {
              return _DesktopShell(
                selected: selected,
                themeMode: themeMode,
                colorPreset: colorPreset,
                onSectionChanged: onSectionChanged,
                onThemeModeChanged: onThemeModeChanged,
                onColorPresetChanged: onColorPresetChanged,
              );
            }
            return _CompactShell(
              selected: selected,
              themeMode: themeMode,
              colorPreset: colorPreset,
              onSectionChanged: onSectionChanged,
              onThemeModeChanged: onThemeModeChanged,
              onColorPresetChanged: onColorPresetChanged,
            );
          },
        ),
      ),
    );
  }
}

class _DesktopShell extends StatelessWidget {
  const _DesktopShell({
    required this.selected,
    required this.themeMode,
    required this.colorPreset,
    required this.onSectionChanged,
    required this.onThemeModeChanged,
    required this.onColorPresetChanged,
  });

  final CatalogSection selected;
  final ThemeMode themeMode;
  final YeknomColorPreset colorPreset;
  final ValueChanged<CatalogSection> onSectionChanged;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final ValueChanged<YeknomColorPreset> onColorPresetChanged;

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    final eyebrow = YeknomTypography.eyebrow.copyWith(color: palette.muted);
    return Row(
      key: const ValueKey('workbench_desktop_shell'),
      children: [
        SizedBox(
          width: 242,
          child: ColoredBox(
            color: palette.module,
            child: CustomScrollView(
              key: const ValueKey('desktop_catalog_controls'),
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _BrandLockup(),
                      Divider(color: palette.border),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
                        child: Text('CATALOG', style: eyebrow),
                      ),
                    ],
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  sliver: SliverList.list(
                    children: [
                      for (final section in CatalogSection.values)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: _SectionNavItem(
                            section: section,
                            selected: section == selected,
                            onSelected: onSectionChanged,
                          ),
                        ),
                    ],
                  ),
                ),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Divider(color: palette.border),
                      Padding(
                        padding: const EdgeInsets.all(YeknomSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text('APPEARANCE', style: eyebrow),
                            const SizedBox(height: YeknomSpacing.sm),
                            _ThemeModeSelector(
                              themeMode: themeMode,
                              onChanged: onThemeModeChanged,
                            ),
                            const SizedBox(height: YeknomSpacing.md),
                            Text('COLOR COMBINATION', style: eyebrow),
                            const SizedBox(height: YeknomSpacing.sm),
                            _ColorPresetSelector(
                              preset: colorPreset,
                              onChanged: onColorPresetChanged,
                            ),
                            const SizedBox(height: YeknomSpacing.md),
                            _CatalogFooterStatus(palette: palette),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        VerticalDivider(width: 1, color: palette.border),
        Expanded(
          child: Column(
            children: [
              _WorkspaceHeader(section: selected),
              Expanded(
                child: _CatalogPage(
                  section: selected,
                  onSectionChanged: onSectionChanged,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CompactShell extends StatelessWidget {
  const _CompactShell({
    required this.selected,
    required this.themeMode,
    required this.colorPreset,
    required this.onSectionChanged,
    required this.onThemeModeChanged,
    required this.onColorPresetChanged,
  });

  final CatalogSection selected;
  final ThemeMode themeMode;
  final YeknomColorPreset colorPreset;
  final ValueChanged<CatalogSection> onSectionChanged;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final ValueChanged<YeknomColorPreset> onColorPresetChanged;

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    return Column(
      key: const ValueKey('workbench_compact_shell'),
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
          decoration: BoxDecoration(
            color: palette.module,
            border: Border(bottom: BorderSide(color: palette.border)),
          ),
          child: Row(
            children: [
              const YeknomIconFrame(
                icon: Icons.design_services_outlined,
                size: 38,
                iconSize: 19,
              ),
              const SizedBox(width: YeknomSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Yeknom UI Kit',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 1),
                    const CatalogVersion(),
                  ],
                ),
              ),
              _ColorPresetSelector(
                compact: true,
                preset: colorPreset,
                onChanged: onColorPresetChanged,
              ),
              const SizedBox(width: 4),
              _ThemeModeSelector(
                compact: true,
                themeMode: themeMode,
                onChanged: onThemeModeChanged,
              ),
            ],
          ),
        ),
        ColoredBox(
          color: palette.module,
          child: SingleChildScrollView(
            key: const ValueKey('compact_catalog_navigation'),
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 9),
            child: Row(
              children: [
                for (final section in CatalogSection.values) ...[
                  _SectionNavItem(
                    section: section,
                    selected: section == selected,
                    onSelected: onSectionChanged,
                  ),
                  if (section != CatalogSection.values.last)
                    const SizedBox(width: 6),
                ],
              ],
            ),
          ),
        ),
        Divider(height: 1, color: palette.border),
        Expanded(
          child: _CatalogPage(
            section: selected,
            onSectionChanged: onSectionChanged,
          ),
        ),
      ],
    );
  }
}

class _BrandLockup extends StatelessWidget {
  const _BrandLockup();

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
      child: Row(
        children: [
          const YeknomIconFrame(
            icon: Icons.design_services_outlined,
            size: 40,
            iconSize: 20,
          ),
          const SizedBox(width: YeknomSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Yeknom UI Kit',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 3),
                Text(
                  'VISUAL SYSTEM',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: YeknomTypography.eyebrow.copyWith(
                    color: palette.signal,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionNavItem extends StatelessWidget {
  const _SectionNavItem({
    required this.section,
    required this.selected,
    required this.onSelected,
  });

  final CatalogSection section;
  final bool selected;
  final ValueChanged<CatalogSection> onSelected;

  @override
  Widget build(BuildContext context) {
    return YeknomNavItem(
      key: ValueKey('catalog_nav_${section.name}'),
      icon: section.icon,
      label: section.label,
      selected: selected,
      onPressed: () => onSelected(section),
    );
  }
}

class _WorkspaceHeader extends StatelessWidget {
  const _WorkspaceHeader({required this.section});

  final CatalogSection section;

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: palette.module,
        border: Border(bottom: BorderSide(color: palette.border)),
      ),
      child: Row(
        children: [
          Icon(section.icon, color: palette.signal, size: 18),
          const SizedBox(width: 9),
          Text(
            section.eyebrow,
            style: YeknomTypography.eyebrow.copyWith(
              color: palette.trace,
              fontSize: 10.5,
            ),
          ),
          const Spacer(),
          const CatalogVersion(),
        ],
      ),
    );
  }
}

class _ColorPresetSelector extends StatelessWidget {
  const _ColorPresetSelector({
    required this.preset,
    required this.onChanged,
    this.compact = false,
  });

  final YeknomColorPreset preset;
  final ValueChanged<YeknomColorPreset> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    final button = PopupMenuButton<YeknomColorPreset>(
      key: const ValueKey('color_preset_selector'),
      initialValue: preset,
      tooltip: '切换配色方案',
      position: PopupMenuPosition.under,
      offset: compact ? Offset.zero : const Offset(0, -246),
      onSelected: onChanged,
      itemBuilder: (context) => [
        for (final option in YeknomColorPreset.values)
          PopupMenuItem(
            key: ValueKey('color_preset_${option.name}'),
            value: option,
            child: Row(
              children: [
                YeknomPresetSwatch(preset: option),
                const SizedBox(width: YeknomSpacing.md),
                Text(option.label),
                if (option == preset) ...[
                  const Spacer(),
                  Icon(Icons.check, color: palette.active, size: 16),
                ],
              ],
            ),
          ),
      ],
      child: compact
          ? Padding(
              padding: const EdgeInsets.all(8),
              child: YeknomPresetSwatch(preset: preset, size: 7),
            )
          : Container(
              height: 38,
              padding: const EdgeInsets.symmetric(horizontal: 11),
              decoration: BoxDecoration(
                color: palette.field,
                border: Border.all(color: palette.controlBorder),
                borderRadius: YeknomRadii.control,
              ),
              child: Row(
                children: [
                  YeknomPresetSwatch(preset: preset),
                  const SizedBox(width: YeknomSpacing.sm),
                  Expanded(
                    child: Text(
                      preset.label,
                      style: Theme.of(
                        context,
                      ).textTheme.labelMedium?.copyWith(color: palette.trace),
                    ),
                  ),
                  Icon(
                    Icons.unfold_more_rounded,
                    color: palette.muted,
                    size: 16,
                  ),
                ],
              ),
            ),
    );

    return Semantics(
      button: true,
      label: '配色方案：${preset.label}',
      child: button,
    );
  }
}

class _ThemeModeSelector extends StatelessWidget {
  const _ThemeModeSelector({
    required this.themeMode,
    required this.onChanged,
    this.compact = false,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return YeknomSegmentedTabs<ThemeMode>(
      key: const ValueKey('theme_mode_selector'),
      segments: [
        _segment(
          ThemeMode.system,
          '自动',
          '跟随系统',
          Icons.brightness_auto_outlined,
        ),
        _segment(ThemeMode.light, '浅色', '浅色主题', Icons.light_mode_outlined),
        _segment(ThemeMode.dark, '深色', '深色主题', Icons.dark_mode_outlined),
      ],
      selected: {themeMode},
      onSelectionChanged: (selection) => onChanged(selection.first),
    );
  }

  /// The sidebar is too narrow for an icon beside each label, so every layout
  /// shows one or the other.
  ButtonSegment<ThemeMode> _segment(
    ThemeMode mode,
    String label,
    String tooltip,
    IconData icon,
  ) {
    final key = ValueKey('theme_mode_${mode.name}');
    return ButtonSegment(
      value: mode,
      icon: compact ? Icon(icon, key: key, size: 16) : null,
      label: compact ? null : Text(label, key: key),
      tooltip: tooltip,
    );
  }
}

class _CatalogPage extends StatelessWidget {
  const _CatalogPage({required this.section, required this.onSectionChanged});

  final CatalogSection section;
  final ValueChanged<CatalogSection> onSectionChanged;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 180),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      // The default layout centers pages shorter than the window, which moves
      // the header when switching sections.
      layoutBuilder: (currentChild, previousChildren) => Stack(
        fit: StackFit.expand,
        children: [...previousChildren, ?currentChild],
      ),
      child: _CatalogScrollView(
        key: ValueKey(section),
        section: section,
        onSectionChanged: onSectionChanged,
      ),
    );
  }
}

/// Owns the controller shared by the scrollbar and its scroll view.
///
/// Desktop scroll views do not attach to the primary controller, so without an
/// explicit one the scrollbar throws as soon as the pointer reaches it.
class _CatalogScrollView extends StatefulWidget {
  const _CatalogScrollView({
    required this.section,
    required this.onSectionChanged,
    super.key,
  });

  final CatalogSection section;
  final ValueChanged<CatalogSection> onSectionChanged;

  @override
  State<_CatalogScrollView> createState() => _CatalogScrollViewState();
}

class _CatalogScrollViewState extends State<_CatalogScrollView> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scrollbar(
      controller: _controller,
      child: SingleChildScrollView(
        key: PageStorageKey(widget.section),
        controller: _controller,
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 48),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: switch (widget.section) {
              CatalogSection.overview => OverviewPage(
                onSectionSelected: widget.onSectionChanged,
              ),
              CatalogSection.foundations => const FoundationsPage(),
              CatalogSection.components => const ComponentsPage(),
              CatalogSection.states => const StatesPage(),
            },
          ),
        ),
      ),
    );
  }
}

class CatalogVersion extends StatelessWidget {
  const CatalogVersion({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    return Text(
      'v0.3.0',
      style: YeknomTypography.mono.copyWith(
        color: palette.muted,
        fontSize: 9.5,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _CatalogFooterStatus extends StatelessWidget {
  const _CatalogFooterStatus({required this.palette});

  final YeknomPalette palette;

  @override
  Widget build(BuildContext context) {
    final ready = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, color: palette.ack, size: 8),
        const SizedBox(width: 6),
        Text(
          'READY',
          style: YeknomTypography.eyebrow.copyWith(color: palette.muted),
        ),
      ],
    );
    final stack = MediaQuery.textScalerOf(context).scale(9) >= 16;
    if (stack) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [const CatalogVersion(), const SizedBox(height: 6), ready],
      );
    }
    return Row(children: [const CatalogVersion(), const Spacer(), ready]);
  }
}
