import 'package:flutter/material.dart';
import 'package:yeknom_ui_kit/yeknom_app.dart';

import '../experience/example_experience.dart';
import '../experience/experience_switcher.dart';

class AppPreviewHome extends StatelessWidget {
  const AppPreviewHome({
    required this.experience,
    required this.themeMode,
    required this.colorPreset,
    required this.destination,
    required this.notificationsEnabled,
    required this.focusModeEnabled,
    required this.goalController,
    required this.onExperienceChanged,
    required this.onThemeModeChanged,
    required this.onColorPresetChanged,
    required this.onDestinationChanged,
    required this.onNotificationsChanged,
    required this.onFocusModeChanged,
    super.key,
  });

  final ExampleExperience experience;
  final ThemeMode themeMode;
  final YeknomColorPreset colorPreset;
  final int destination;
  final bool notificationsEnabled;
  final bool focusModeEnabled;
  final TextEditingController goalController;
  final ValueChanged<ExampleExperience> onExperienceChanged;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final ValueChanged<YeknomColorPreset> onColorPresetChanged;
  final ValueChanged<int> onDestinationChanged;
  final ValueChanged<bool> onNotificationsChanged;
  final ValueChanged<bool> onFocusModeChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final wide = constraints.maxWidth >= 1100 && textScale < 1.5;
        return Scaffold(
          key: const ValueKey('app_preview_shell'),
          appBar: AppBar(
            title: const _AppBrand(),
            actions: [
              if (wide)
                _WideNavigation(
                  selectedIndex: destination,
                  onDestinationSelected: onDestinationChanged,
                ),
              _ColorPresetButton(
                preset: colorPreset,
                onChanged: onColorPresetChanged,
              ),
              _ThemeModeButton(
                mode: themeMode,
                brightness: Theme.of(context).brightness,
                onChanged: onThemeModeChanged,
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: switch (destination) {
            0 => _MobileOverviewPage(
              experience: experience,
              onExperienceChanged: onExperienceChanged,
              onApplySage: () {
                onColorPresetChanged(YeknomColorPreset.sage);
                _showMessage(context, '已切换到护眼配色');
              },
              onContinue: () => _showContinueSheet(context),
              onMessage: (message) => _showMessage(context, message),
            ),
            1 => _MobileFoundationsPage(
              experience: experience,
              onExperienceChanged: onExperienceChanged,
            ),
            2 => _MobileComponentsPage(
              experience: experience,
              onExperienceChanged: onExperienceChanged,
              notificationsEnabled: notificationsEnabled,
              goalController: goalController,
              onNotificationsChanged: onNotificationsChanged,
              onMessage: (message) => _showMessage(context, message),
            ),
            _ => _MobileStatesPage(
              experience: experience,
              onExperienceChanged: onExperienceChanged,
              focusModeEnabled: focusModeEnabled,
              onFocusModeChanged: onFocusModeChanged,
              onMessage: (message) => _showMessage(context, message),
            ),
          },
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: destination,
                  onDestinationSelected: onDestinationChanged,
                  destinations: const [
                    NavigationDestination(
                      key: ValueKey('app_nav_overview'),
                      icon: Icon(Icons.dashboard_outlined),
                      selectedIcon: Icon(Icons.dashboard_rounded),
                      label: '总览',
                    ),
                    NavigationDestination(
                      key: ValueKey('app_nav_foundations'),
                      icon: Icon(Icons.palette_outlined),
                      selectedIcon: Icon(Icons.palette_rounded),
                      label: '基础',
                    ),
                    NavigationDestination(
                      key: ValueKey('app_nav_components'),
                      icon: Icon(Icons.widgets_outlined),
                      selectedIcon: Icon(Icons.widgets_rounded),
                      label: '控件',
                    ),
                    NavigationDestination(
                      key: ValueKey('app_nav_states'),
                      icon: Icon(Icons.notifications_none_rounded),
                      selectedIcon: Icon(Icons.notifications_rounded),
                      label: '状态',
                    ),
                  ],
                ),
        );
      },
    );
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showContinueSheet(BuildContext context) {
    return showYeknomAppSheet<void>(
      context: context,
      builder: (sheetContext) => YeknomAppSheet(
        title: const Text('移动规范检查表'),
        actions: [
          YeknomButton.text(
            label: const Text('关闭'),
            onPressed: () => Navigator.pop(sheetContext),
          ),
          YeknomButton.filled(
            key: const ValueKey('app_sheet_confirm'),
            label: const Text('开始浏览'),
            icon: const Icon(Icons.arrow_forward_rounded),
            onPressed: () {
              Navigator.pop(sheetContext);
              _showMessage(context, '已返回移动规范总览');
            },
          ),
        ],
        child: const Text('从基础、控件到状态逐层检查，重点关注单手操作、安全区域、大字体和移动反馈。'),
      ),
    );
  }
}

class _AppBrand extends StatelessWidget {
  const _AppBrand();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      label: 'Yeknom App',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                'Yeknom',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                ),
              ),
            ),
            const SizedBox(width: 9),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(color: scheme.outlineVariant),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'MOBILE',
                style: textTheme.labelSmall?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0,
                  height: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WideNavigation extends StatelessWidget {
  const _WideNavigation({
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    const destinations = [
      (Icons.dashboard_outlined, Icons.dashboard_rounded, '总览'),
      (Icons.palette_outlined, Icons.palette_rounded, '基础'),
      (Icons.widgets_outlined, Icons.widgets_rounded, '控件'),
      (Icons.notifications_none_rounded, Icons.notifications_rounded, '状态'),
    ];
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 12),
      child: Row(
        children: [
          for (var index = 0; index < destinations.length; index++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Semantics(
                key: ValueKey('app_wide_nav_$index'),
                container: true,
                label: destinations[index].$3,
                button: true,
                selected: selectedIndex == index,
                enabled: true,
                onTap: () => onDestinationSelected(index),
                excludeSemantics: true,
                child: TextButton.icon(
                  onPressed: () => onDestinationSelected(index),
                  style: TextButton.styleFrom(
                    foregroundColor: selectedIndex == index
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                    backgroundColor: Colors.transparent,
                  ),
                  icon: Icon(
                    selectedIndex == index
                        ? destinations[index].$2
                        : destinations[index].$1,
                    size: 18,
                  ),
                  label: Text(destinations[index].$3),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ColorPresetButton extends StatelessWidget {
  const _ColorPresetButton({required this.preset, required this.onChanged});

  final YeknomColorPreset preset;
  final ValueChanged<YeknomColorPreset> onChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<YeknomColorPreset>(
      key: const ValueKey('app_color_preset_selector'),
      initialValue: preset,
      tooltip: '切换配色方案',
      position: PopupMenuPosition.under,
      onSelected: onChanged,
      itemBuilder: (context) => [
        for (final option in YeknomColorPreset.values)
          PopupMenuItem(
            key: ValueKey('app_color_preset_${option.name}'),
            value: option,
            child: _PopupMenuChoice(
              selected: option == preset,
              child: Text(option.appLabel),
            ),
          ),
      ],
      icon: const Icon(Icons.palette_outlined),
    );
  }
}

class _ThemeModeButton extends StatelessWidget {
  const _ThemeModeButton({
    required this.mode,
    required this.brightness,
    required this.onChanged,
  });

  final ThemeMode mode;
  final Brightness brightness;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<ThemeMode>(
      key: const ValueKey('app_theme_toggle'),
      initialValue: mode,
      tooltip: '主题模式：${mode.appLabel}',
      position: PopupMenuPosition.under,
      onSelected: onChanged,
      itemBuilder: (context) => [
        for (final option in ThemeMode.values)
          PopupMenuItem(
            key: ValueKey('app_theme_mode_${option.name}'),
            value: option,
            child: _PopupMenuChoice(
              selected: option == mode,
              child: Text(option.appLabel),
            ),
          ),
      ],
      icon: Icon(
        switch (mode) {
          ThemeMode.system => Icons.brightness_auto_outlined,
          ThemeMode.light => Icons.light_mode_outlined,
          ThemeMode.dark => Icons.dark_mode_outlined,
        },
        semanticLabel: mode == ThemeMode.system
            ? '当前系统外观为${brightness == Brightness.dark ? '深色' : '浅色'}'
            : null,
      ),
    );
  }
}

class _PopupMenuChoice extends StatelessWidget {
  const _PopupMenuChoice({required this.selected, required this.child});

  final bool selected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      child: Row(
        children: [
          ExcludeSemantics(
            child: SizedBox(
              width: 24,
              child: selected ? const Icon(Icons.done) : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _PageExperienceSwitcher extends StatelessWidget {
  const _PageExperienceSwitcher({
    required this.experience,
    required this.onChanged,
  });

  final ExampleExperience experience;
  final ValueChanged<ExampleExperience> onChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final switcher = ExperienceSwitcher(
          current: experience,
          onChanged: onChanged,
        );
        if (constraints.maxWidth < 720) {
          return SizedBox(
            key: const ValueKey('app_experience_switcher_frame'),
            width: double.infinity,
            child: switcher,
          );
        }
        return Align(
          alignment: AlignmentDirectional.centerEnd,
          child: SizedBox(
            key: const ValueKey('app_experience_switcher_frame'),
            width: 360,
            child: switcher,
          ),
        );
      },
    );
  }
}

class _MobileOverviewPage extends StatelessWidget {
  const _MobileOverviewPage({
    required this.experience,
    required this.onExperienceChanged,
    required this.onApplySage,
    required this.onContinue,
    required this.onMessage,
  });

  final ExampleExperience experience;
  final ValueChanged<ExampleExperience> onExperienceChanged;
  final VoidCallback onApplySage;
  final VoidCallback onContinue;
  final ValueChanged<String> onMessage;

  @override
  Widget build(BuildContext context) {
    return YeknomAppPage(
      key: const ValueKey('app_home_page'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PageExperienceSwitcher(
            experience: experience,
            onChanged: onExperienceChanged,
          ),
          const SizedBox(height: 24),
          YeknomAppHero(
            key: const ValueKey('app_signature_hero'),
            eyebrow: const Text('YEKNOM / MOBILE SYSTEM'),
            title: const Text('把移动体验，\n整理成可执行的规范'),
            description: const Text(
              '围绕单手操作、连续阅读和即时反馈建立规则；组件按移动任务重新选择，不照搬管理后台。',
            ),
            actions: [
              YeknomButton.filled(
                key: const ValueKey('app_primary_action'),
                label: const Text('查看检查表'),
                icon: const Icon(Icons.fact_check_outlined),
                onPressed: onContinue,
              ),
              YeknomButton.text(
                label: const Text('预览护眼配色'),
                onPressed: onApplySage,
              ),
            ],
            visual: const _MobileSystemSnapshot(),
          ),
          const SizedBox(height: 32),
          YeknomAppSection(
            title: const Text('移动设计基线'),
            description: const Text('先保证拇指够得到、内容看得清、状态来得及理解，再增加视觉表达。'),
            child: _ResponsiveFeatureCards(onMessage: onMessage),
          ),
          const SizedBox(height: 32),
          YeknomAppSection(
            title: const Text('规范地图'),
            description: const Text('四个层级分别回答视觉从哪里来、控件如何使用，以及异常如何恢复。'),
            child: Column(
              children: [
                _MobileMapTile(
                  icon: Icons.palette_outlined,
                  title: '基础',
                  subtitle: '颜色、文字、间距、圆角和触控尺寸',
                  onPressed: () => onMessage('请从底部导航进入「基础」'),
                ),
                const SizedBox(height: 12),
                _MobileMapTile(
                  icon: Icons.widgets_outlined,
                  title: '控件',
                  subtitle: '移动动作、输入、列表、导航与底部弹层',
                  onPressed: () => onMessage('请从底部导航进入「控件」'),
                ),
                const SizedBox(height: 12),
                _MobileMapTile(
                  icon: Icons.notifications_none_rounded,
                  title: '状态',
                  subtitle: '页面反馈、权限、加载、空态和失败恢复',
                  onPressed: () => onMessage('请从底部导航进入「状态」'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileFoundationsPage extends StatelessWidget {
  const _MobileFoundationsPage({
    required this.experience,
    required this.onExperienceChanged,
  });

  final ExampleExperience experience;
  final ValueChanged<ExampleExperience> onExperienceChanged;

  @override
  Widget build(BuildContext context) {
    return YeknomAppPage(
      key: const ValueKey('app_foundations_page'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PageExperienceSwitcher(
            experience: experience,
            onChanged: onExperienceChanged,
          ),
          const SizedBox(height: 28),
          const _MobilePageHeading(
            eyebrow: 'FOUNDATIONS',
            title: '基础',
            description: '移动基础规范围绕触控、可读性和安全区域展开，密度比管理后台更舒展。',
          ),
          const SizedBox(height: 32),
          const YeknomAppSection(
            title: Text('触控与布局'),
            description: Text('主操作使用 56 px 高度，其他交互至少保留 48 × 48 px 的命中区域。'),
            child: _TouchFoundationCard(),
          ),
          const SizedBox(height: 32),
          const YeknomAppSection(
            title: Text('间距与圆角'),
            description: Text('间距服从内容节奏；圆角区分控件、卡片和模态层级。'),
            child: _SpacingAndRadiusCard(),
          ),
          const SizedBox(height: 32),
          const YeknomAppSection(
            title: Text('文字与语义色'),
            description: Text('正文保持阅读舒适，颜色只承担强调、成功、提醒和失败等职责。'),
            child: _TypeAndColorCard(),
          ),
        ],
      ),
    );
  }
}

class _MobileComponentsPage extends StatelessWidget {
  const _MobileComponentsPage({
    required this.experience,
    required this.onExperienceChanged,
    required this.notificationsEnabled,
    required this.goalController,
    required this.onNotificationsChanged,
    required this.onMessage,
  });

  final ExampleExperience experience;
  final ValueChanged<ExampleExperience> onExperienceChanged;
  final bool notificationsEnabled;
  final TextEditingController goalController;
  final ValueChanged<bool> onNotificationsChanged;
  final ValueChanged<String> onMessage;

  @override
  Widget build(BuildContext context) {
    return YeknomAppPage(
      key: const ValueKey('app_components_page'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PageExperienceSwitcher(
            experience: experience,
            onChanged: onExperienceChanged,
          ),
          const SizedBox(height: 28),
          const _MobilePageHeading(
            eyebrow: 'COMPONENTS',
            title: '控件',
            description: '优先覆盖高频移动任务：主动作、输入、设置、列表导航和底部弹层。',
          ),
          const SizedBox(height: 32),
          YeknomAppSection(
            title: const Text('动作与输入'),
            description: const Text('主动作在窄屏占满可用宽度；输入与开关保留明确标签和反馈。'),
            child: _MobileControlsCard(
              controller: goalController,
              notificationsEnabled: notificationsEnabled,
              onNotificationsChanged: onNotificationsChanged,
              onClear: () {
                goalController.clear();
                onMessage('输入已经清除');
              },
              onSubmit: () => onMessage('表单示例已提交'),
            ),
          ),
          const SizedBox(height: 32),
          YeknomAppSection(
            title: const Text('列表与导航'),
            description: const Text('整行可点、信息主次明确，常用入口靠近拇指可达区域。'),
            child: Column(
              children: [
                _MobileMapTile(
                  icon: Icons.account_circle_outlined,
                  title: '账户与安全',
                  subtitle: '头像、标题、说明和进入提示组成完整命中区',
                  onPressed: () => onMessage('已打开账户与安全示例'),
                ),
                const SizedBox(height: 12),
                _MobileMapTile(
                  icon: Icons.download_for_offline_outlined,
                  title: '离线内容',
                  subtitle: '支持附加状态，但不挤压主要信息',
                  onPressed: () => onMessage('已打开离线内容示例'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          YeknomAppSection(
            title: const Text('底部弹层'),
            description: const Text('用于移动端的补充任务和轻量确认，内容可滚动，操作区保持可达。'),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: YeknomButton.outlined(
                key: const ValueKey('app_component_sheet_action'),
                label: const Text('打开底部弹层'),
                icon: const Icon(Icons.vertical_align_top_rounded),
                onPressed: () => _showComponentSheet(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showComponentSheet(BuildContext context) {
    return showYeknomAppSheet<void>(
      context: context,
      builder: (sheetContext) => YeknomAppSheet(
        title: const Text('保存到离线内容'),
        actions: [
          YeknomButton.text(
            label: const Text('取消'),
            onPressed: () => Navigator.pop(sheetContext),
          ),
          YeknomButton.filled(
            label: const Text('确认保存'),
            onPressed: () => Navigator.pop(sheetContext),
          ),
        ],
        child: const Text('下载完成后可在没有网络时继续浏览；系统会在空间不足时提醒你。'),
      ),
    );
  }
}

class _MobileStatesPage extends StatelessWidget {
  const _MobileStatesPage({
    required this.experience,
    required this.onExperienceChanged,
    required this.focusModeEnabled,
    required this.onFocusModeChanged,
    required this.onMessage,
  });

  final ExampleExperience experience;
  final ValueChanged<ExampleExperience> onExperienceChanged;
  final bool focusModeEnabled;
  final ValueChanged<bool> onFocusModeChanged;
  final ValueChanged<String> onMessage;

  @override
  Widget build(BuildContext context) {
    return YeknomAppPage(
      key: const ValueKey('app_states_page'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PageExperienceSwitcher(
            experience: experience,
            onChanged: onExperienceChanged,
          ),
          const SizedBox(height: 28),
          const _MobilePageHeading(
            eyebrow: 'FEEDBACK',
            title: '状态',
            description: '状态先说明发生了什么，再提供下一步；反馈强度应与影响范围一致。',
          ),
          const SizedBox(height: 32),
          const YeknomAppSection(
            title: Text('页面状态'),
            description: Text('移动端优先使用就地反馈，避免每个结果都打断用户。'),
            child: _MobileStateExamples(),
          ),
          const SizedBox(height: 32),
          YeknomAppSection(
            title: const Text('持续状态与轻提示'),
            description: const Text('开关表达持续偏好，Snackbar 表达当前操作的短暂结果。'),
            child: YeknomAppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Material(
                    color: Colors.transparent,
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('专注状态示例'),
                      subtitle: const Text('状态在页面切换和体验模式往返后继续保留'),
                      value: focusModeEnabled,
                      onChanged: onFocusModeChanged,
                    ),
                  ),
                  const Divider(height: 24),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: YeknomButton.outlined(
                      label: const Text('显示轻提示'),
                      icon: const Icon(Icons.notifications_active_outlined),
                      onPressed: () => onMessage('内容已保存，可在离线页面查看'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MobilePageHeading extends StatelessWidget {
  const _MobilePageHeading({
    required this.eyebrow,
    required this.title,
    required this.description,
  });

  final String eyebrow;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: scheme.primary,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          description,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.55,
          ),
        ),
      ],
    );
  }
}

class _MobileMapTile extends StatelessWidget {
  const _MobileMapTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return YeknomAppActionTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
      onPressed: onPressed,
    );
  }
}

class _MobileControlsCard extends StatelessWidget {
  const _MobileControlsCard({
    required this.controller,
    required this.notificationsEnabled,
    required this.onNotificationsChanged,
    required this.onClear,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final bool notificationsEnabled;
  final ValueChanged<bool> onNotificationsChanged;
  final VoidCallback onClear;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    return YeknomAppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: Text(
              '页面标题',
              style: TextStyle(
                color: palette.trace,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 8),
          YeknomTextField(
            key: const ValueKey('app_text_field'),
            controller: controller,
            decoration: const InputDecoration(
              labelText: '页面标题',
              floatingLabelBehavior: FloatingLabelBehavior.never,
              hintText: '例如：我的下载内容',
              prefixIcon: Icon(Icons.edit_outlined),
            ),
          ),
          const SizedBox(height: 12),
          Material(
            color: Colors.transparent,
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('完成后通知'),
              subtitle: const Text('使用开关表达持续偏好，而不是一次性操作。'),
              value: notificationsEnabled,
              onChanged: onNotificationsChanged,
            ),
          ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              final stack =
                  constraints.maxWidth < 340 ||
                  MediaQuery.textScalerOf(context).scale(14) >= 20;
              final submit = YeknomButton.filled(
                label: const Text('保存示例'),
                icon: const Icon(Icons.check_rounded),
                onPressed: onSubmit,
              );
              final clear = YeknomButton.text(
                key: const ValueKey('app_clear_input'),
                label: const Text('清除'),
                onPressed: onClear,
              );
              if (stack) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    submit,
                    const SizedBox(height: 8),
                    Align(alignment: AlignmentDirectional.center, child: clear),
                  ],
                );
              }
              return Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [clear, const SizedBox(width: 12), submit],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _TouchFoundationCard extends StatelessWidget {
  const _TouchFoundationCard();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        _MetricRow(label: '主要按钮', value: '56 px', color: scheme.primary),
        const SizedBox(height: 12),
        _MetricRow(label: '最小命中区', value: '48 × 48', color: scheme.secondary),
        const SizedBox(height: 12),
        _MetricRow(label: '页面水平边距', value: '16–24 px', color: scheme.tertiary),
      ],
    );
  }
}

class _SpacingAndRadiusCard extends StatelessWidget {
  const _SpacingAndRadiusCard();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final item in [
          ('紧凑', '8 px'),
          ('内容', '16 px'),
          ('区块', '24 px'),
          ('卡片', '24 px'),
          ('弹层', '28 px'),
        ])
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.$1, style: Theme.of(context).textTheme.labelMedium),
                const SizedBox(height: 2),
                Text(item.$2, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
      ],
    );
  }
}

class _TypeAndColorCard extends StatelessWidget {
  const _TypeAndColorCard();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('页面标题', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          '正文保持 1.5 倍行高，辅助信息不低于 13 px。',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _ColorPill(label: 'Primary', color: scheme.primary),
            _ColorPill(label: 'Success', color: scheme.tertiary),
            _ColorPill(label: 'Error', color: scheme.error),
          ],
        ),
      ],
    );
  }
}

class _ColorPill extends StatelessWidget {
  const _ColorPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: CircleAvatar(backgroundColor: color, radius: 6),
      label: Text(label),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 32,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
        Text(value, style: Theme.of(context).textTheme.titleSmall),
      ],
    );
  }
}

class _MobileStateExamples extends StatelessWidget {
  const _MobileStateExamples();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        _MobileStatusNotice(
          key: const ValueKey('app_status_success'),
          icon: Icons.cloud_done_outlined,
          title: '已同步',
          description: '最新内容已经安全保存到云端。',
          background: scheme.tertiaryContainer,
          foreground: scheme.onTertiaryContainer,
        ),
        const SizedBox(height: 12),
        _MobileStatusNotice(
          key: const ValueKey('app_status_permission'),
          icon: Icons.lock_outline_rounded,
          title: '需要权限',
          description: '允许访问通知后，才能及时接收完成提醒。',
          background: scheme.secondaryContainer,
          foreground: scheme.onSecondaryContainer,
        ),
        const SizedBox(height: 12),
        _MobileStatusNotice(
          key: const ValueKey('app_status_error'),
          icon: Icons.cloud_off_outlined,
          title: '无法连接',
          description: '请检查网络后重试，当前编辑内容不会丢失。',
          background: scheme.errorContainer,
          foreground: scheme.onErrorContainer,
        ),
      ],
    );
  }
}

class _MobileStatusNotice extends StatelessWidget {
  const _MobileStatusNotice({
    required this.icon,
    required this.title,
    required this.description,
    required this.background,
    required this.foreground,
    super.key,
  });

  final IconData icon;
  final String title;
  final String description;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: '$title，$description',
      child: ExcludeSemantics(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: foreground.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: foreground, size: 23),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: foreground,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResponsiveFeatureCards extends StatelessWidget {
  const _ResponsiveFeatureCards({required this.onMessage});

  final ValueChanged<String> onMessage;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final first = _FeatureCard(
          icon: Icons.view_quilt_outlined,
          title: '首屏内容层级',
          description: 'Hero、Section 与 Card 共同定义主任务、说明和后续内容。',
          meta: '结构组合',
          onPressed: () => onMessage('首屏结构由 Hero、Section 与 Card 组成'),
        );
        final second = _FeatureCard(
          icon: Icons.touch_app_outlined,
          title: '触控与反馈',
          description: '控件保留至少 48 px 触控目标，并覆盖聚焦、悬停与按下状态。',
          meta: '交互规则',
          onPressed: () => onMessage('App 控件使用至少 48 px 的触控目标'),
        );

        if (constraints.maxWidth < 680) {
          return Column(children: [first, const SizedBox(height: 16), second]);
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: first),
            const SizedBox(width: 20),
            Expanded(child: second),
          ],
        );
      },
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.meta,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String description;
  final String meta;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return YeknomAppCard(
      onPressed: onPressed,
      semanticLabel: '$title，$description，$meta',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: scheme.primary, size: 24),
              const Spacer(),
              Text(
                meta,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            description,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  '查看示例',
                  style: Theme.of(
                    context,
                  ).textTheme.labelLarge?.copyWith(color: scheme.primary),
                ),
              ),
              Icon(
                Icons.arrow_forward_rounded,
                color: scheme.primary,
                size: 20,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MobileSystemSnapshot extends StatelessWidget {
  const _MobileSystemSnapshot();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: '移动规范概览',
      value: '4 个规范层级，48 px 最小触控目标，2 种响应式导航',
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final stackMetrics =
                constraints.maxWidth < 280 ||
                MediaQuery.textScalerOf(context).scale(1) >= 1.5;
            const metrics = [
              _SnapshotMetric(value: '48 px', label: '最小触控目标'),
              _SnapshotMetric(value: '2 种', label: '响应式导航'),
            ];

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Row(
                  children: [
                    Expanded(
                      child: Text(
                        '移动规范',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Icon(Icons.layers_outlined, size: 20),
                  ],
                ),
                const SizedBox(height: 18),
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '4',
                      style: TextStyle(
                        fontSize: 40,
                        height: 1,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0,
                      ),
                    ),
                    SizedBox(width: 9),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 3),
                        child: Text('个规范层级'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (stackMetrics)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      metrics[0],
                      const SizedBox(height: 12),
                      metrics[1],
                    ],
                  )
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: metrics[0]),
                      const SizedBox(width: 16),
                      Expanded(child: metrics[1]),
                    ],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SnapshotMetric extends StatelessWidget {
  const _SnapshotMetric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final inheritedStyle = DefaultTextStyle.of(context).style;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: inheritedStyle.copyWith(
            fontSize: 17,
            height: 1.3,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: inheritedStyle.copyWith(fontSize: 13, height: 1.4)),
      ],
    );
  }
}

extension on YeknomColorPreset {
  String get appLabel => switch (this) {
    YeknomColorPreset.workbench => '工作台',
    YeknomColorPreset.graphite => '石墨',
    YeknomColorPreset.obsidian => '黑曜',
    YeknomColorPreset.midnight => '午夜',
    YeknomColorPreset.sage => '护眼',
    YeknomColorPreset.morandi => '莫兰迪',
    YeknomColorPreset.pine => '松林',
    YeknomColorPreset.frost => '雪境',
    YeknomColorPreset.ink => '纸墨',
    YeknomColorPreset.sunset => '晚霞',
    YeknomColorPreset.matcha => '抹茶',
    YeknomColorPreset.burgundy => '酒红',
    YeknomColorPreset.volt => '电光',
    YeknomColorPreset.seaSalt => '海盐',
  };
}

extension on ThemeMode {
  String get appLabel => switch (this) {
    ThemeMode.system => '跟随系统',
    ThemeMode.light => '浅色',
    ThemeMode.dark => '深色',
  };
}
