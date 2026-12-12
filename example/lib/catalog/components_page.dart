import 'package:flutter/material.dart';
import 'package:yeknom_ui_kit/yeknom_workbench.dart';

import 'catalog_section.dart';
import 'catalog_widgets.dart';

enum _Category {
  actions('操作', '触发动作，或在视图之间切换。'),
  forms('表单', '输入内容、做选择，并及时说明错误。'),
  display('展示', '呈现状态、列表和只读信息。'),
  feedback('反馈', '告诉用户正在发生什么、结果如何。');

  const _Category(this.label, this.description);

  final String label;
  final String description;
}

class ComponentsPage extends StatefulWidget {
  const ComponentsPage({super.key});

  @override
  State<ComponentsPage> createState() => _ComponentsPageState();
}

class _ComponentsPageState extends State<ComponentsPage> {
  _Category? _filter;

  @override
  Widget build(BuildContext context) {
    final visible = _filter == null ? _Category.values : [_filter!];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CatalogPageHeader(section: CatalogSection.components),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: YeknomSegmentedTabs<_Category?>(
            segments: [
              const ButtonSegment(value: null, label: Text('全部')),
              for (final category in _Category.values)
                ButtonSegment(value: category, label: Text(category.label)),
            ],
            selected: {_filter},
            onSelectionChanged: (selection) {
              setState(() => _filter = selection.single);
            },
          ),
        ),
        for (final category in visible)
          _CategorySection(key: ValueKey(category), category: category),
      ],
    );
  }
}

class _CategorySection extends StatelessWidget {
  const _CategorySection({required this.category, super.key});

  final _Category category;

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: YeknomSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              category.label,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontSize: 18),
            ),
          ),
          const SizedBox(height: YeknomSpacing.xs),
          Text(
            category.description,
            style: TextStyle(color: palette.muted, fontSize: 13),
          ),
          const SizedBox(height: YeknomSpacing.lg),
          switch (category) {
            _Category.actions => const CatalogColumns(
              start: [
                CatalogPanel(
                  title: '按钮',
                  description: '一个区域只放一个主操作。',
                  trailing: CatalogCode('YeknomButton'),
                  child: _ButtonSample(),
                ),
                CatalogPanel(
                  title: '导航项',
                  description: '侧栏导航；收起时只显示图标，悬停显示名称。',
                  trailing: CatalogCode('YeknomNavItem'),
                  child: _NavItemSample(),
                ),
              ],
              end: [
                CatalogPanel(
                  title: '分段 Tab',
                  description: '在少量互斥选项之间快速切换。',
                  trailing: CatalogCode('YeknomSegmentedTabs'),
                  child: _SegmentedTabsSample(),
                ),
                CatalogPanel(
                  title: '图标按钮',
                  description: '空间有限时使用，必须提供提示文字。',
                  trailing: CatalogCode('YeknomIconButton'),
                  child: _IconButtonSample(),
                ),
              ],
            ),
            _Category.forms => const CatalogColumns(
              start: [
                CatalogPanel(
                  title: '输入控件',
                  description: '标签始终可见，提示文字只举例。',
                  trailing: CatalogCode('YeknomField'),
                  child: _InputSample(),
                ),
              ],
              end: [
                CatalogPanel(
                  title: '选择控件',
                  description: '多选用复选框，单选用单选框，立即生效用开关。',
                  child: _SelectionSample(),
                ),
              ],
            ),
            _Category.display => const CatalogColumns(
              start: [
                CatalogPanel(
                  title: '列表卡片',
                  description: '统一选中、悬停、焦点和禁用状态。',
                  trailing: CatalogCode('YeknomListCard'),
                  child: _ListCardSample(),
                ),
                CatalogPanel(
                  title: '图标容器',
                  description: '统一功能入口和状态图标的尺寸与底色。',
                  trailing: CatalogCode('YeknomIconFrame'),
                  child: _IconFrameSample(),
                ),
              ],
              end: [
                CatalogPanel(
                  title: '状态徽标',
                  description: '颜色和文字一起表达状态。',
                  trailing: CatalogCode('YeknomStatusBadge'),
                  child: _BadgeSample(),
                ),
                CatalogPanel(
                  title: '信息行',
                  description: '用于详情和确认页，内容可以选中复制。',
                  trailing: CatalogCode('YeknomInfoRow'),
                  child: _InfoRowSample(),
                ),
                CatalogPanel(
                  title: 'Surface 与标题',
                  description: '面板可以嵌套，内层用更浅一级的底色。',
                  trailing: CatalogCode('YeknomSurface'),
                  child: _SurfaceSample(),
                ),
                CatalogPanel(
                  title: '配色色点',
                  description: '用主色、辅助色和成功色预览一套配色，随当前明暗变化。',
                  trailing: CatalogCode('YeknomPresetSwatch'),
                  child: _PresetSwatchSample(),
                ),
              ],
            ),
            _Category.feedback => const CatalogColumns(
              start: [
                CatalogPanel(
                  title: 'Toast 通知',
                  description: '操作后的简短反馈，不打断当前工作。',
                  trailing: CatalogCode('YeknomToast'),
                  child: _ToastSample(),
                ),
                CatalogPanel(
                  title: '对话框',
                  description: '只在需要确认或操作不可撤销时使用。',
                  trailing: CatalogCode('YeknomDialog'),
                  child: _DialogSample(),
                ),
              ],
              end: [
                CatalogPanel(
                  title: '行内提示',
                  description: '在内容旁说明情况；比状态徽标完整，又不替换整块内容。',
                  trailing: CatalogCode('YeknomNotice'),
                  child: _NoticeSample(),
                ),
                CatalogPanel(
                  title: '加载与骨架',
                  description: '知道内容结构时用骨架，否则用加载提示。',
                  trailing: CatalogCode('YeknomSkeleton'),
                  child: _LoadingSample(),
                ),
              ],
            ),
          },
        ],
      ),
    );
  }
}

class _ButtonSample extends StatelessWidget {
  const _ButtonSample();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CatalogExample(
          label: '层级',
          child: _wrap([
            YeknomButton.filled(
              onPressed: () {},
              icon: const Icon(Icons.play_arrow_rounded, size: 18),
              label: const Text('主操作'),
            ),
            YeknomButton.outlined(
              onPressed: () {},
              icon: const Icon(Icons.tune_rounded, size: 17),
              label: const Text('次操作'),
            ),
            YeknomButton.text(onPressed: () {}, label: const Text('文字操作')),
          ]),
        ),
        const SizedBox(height: YeknomSpacing.lg),
        CatalogExample(
          label: '危险操作',
          child: _wrap([
            YeknomButton.filled(
              danger: true,
              onPressed: () {},
              label: const Text('删除'),
            ),
            YeknomButton.outlined(
              danger: true,
              onPressed: () {},
              label: const Text('移除成员'),
            ),
            YeknomButton.text(
              danger: true,
              onPressed: () {},
              label: const Text('放弃更改'),
            ),
          ]),
        ),
        const SizedBox(height: YeknomSpacing.lg),
        CatalogExample(
          label: '加载与禁用',
          child: _wrap([
            YeknomButton.filled(
              loading: true,
              loadingSemanticsLabel: '正在保存',
              onPressed: () {},
              icon: const Icon(Icons.save_outlined, size: 17),
              label: const Text('正在保存'),
            ),
            const YeknomButton.filled(label: Text('主操作')),
            const YeknomButton.outlined(label: Text('次操作')),
            const YeknomButton.text(label: Text('文字操作')),
          ]),
        ),
      ],
    );
  }

  Widget _wrap(List<Widget> children) {
    return Wrap(
      spacing: YeknomSpacing.sm,
      runSpacing: YeknomSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: children,
    );
  }
}

class _IconButtonSample extends StatelessWidget {
  const _IconButtonSample();

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    return Wrap(
      spacing: YeknomSpacing.sm,
      children: [
        YeknomIconButton(
          onPressed: () {},
          tooltip: '刷新',
          icon: const Icon(Icons.refresh_rounded),
        ),
        YeknomIconButton(
          onPressed: () {},
          tooltip: '编辑',
          icon: const Icon(Icons.edit_outlined),
        ),
        YeknomIconButton(
          onPressed: () {},
          tooltip: '删除',
          color: palette.fault,
          icon: const Icon(Icons.delete_outline_rounded),
        ),
        YeknomIconButton(
          loading: true,
          loadingSemanticsLabel: '正在同步',
          onPressed: () {},
          icon: const Icon(Icons.sync_rounded),
        ),
        const YeknomIconButton(
          tooltip: '更多（不可用）',
          icon: Icon(Icons.more_horiz_rounded),
        ),
      ],
    );
  }
}

class _SegmentedTabsSample extends StatefulWidget {
  const _SegmentedTabsSample();

  @override
  State<_SegmentedTabsSample> createState() => _SegmentedTabsSampleState();
}

class _SegmentedTabsSampleState extends State<_SegmentedTabsSample> {
  String _view = 'builds';
  String _range = 'week';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CatalogExample(
          label: '图标与文字',
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: YeknomSegmentedTabs<String>(
              segments: const [
                ButtonSegment(
                  value: 'builds',
                  icon: Icon(Icons.construction_outlined),
                  label: Text('构建'),
                ),
                ButtonSegment(
                  value: 'artifacts',
                  icon: Icon(Icons.inventory_2_outlined),
                  label: Text('制品'),
                ),
              ],
              selected: {_view},
              onSelectionChanged: (selection) {
                setState(() => _view = selection.single);
              },
            ),
          ),
        ),
        const SizedBox(height: YeknomSpacing.lg),
        CatalogExample(
          label: '纯文字，含不可用选项',
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: YeknomSegmentedTabs<String>(
              segments: const [
                ButtonSegment(value: 'day', label: Text('今天')),
                ButtonSegment(value: 'week', label: Text('本周')),
                ButtonSegment(value: 'month', label: Text('本月')),
                ButtonSegment(value: 'year', label: Text('全年'), enabled: false),
              ],
              selected: {_range},
              onSelectionChanged: (selection) {
                setState(() => _range = selection.single);
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _InputSample extends StatelessWidget {
  const _InputSample();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const YeknomField(
          label: '名称',
          required: true,
          semanticLabel: '名称，必填',
          helper: '会显示在构建记录和安装包中。',
          child: YeknomTextField(
            decoration: InputDecoration(hintText: '例如：发布计划'),
          ),
        ),
        const SizedBox(height: YeknomSpacing.lg),
        YeknomField(
          label: '目标平台',
          child: YeknomDropdown<String>(
            initialValue: 'macOS',
            options: const [
              YeknomDropdownOption(value: 'macOS', label: 'macOS'),
              YeknomDropdownOption(value: 'Web', label: 'Web'),
              YeknomDropdownOption(
                value: 'Windows',
                label: 'Windows（暂不可用）',
                enabled: false,
              ),
            ],
            onChanged: (_) {},
          ),
        ),
        const SizedBox(height: YeknomSpacing.lg),
        const YeknomField(
          label: '搜索',
          child: YeknomSearchField(hintText: '搜索分支或制品', clearTooltip: '清空搜索'),
        ),
        const SizedBox(height: YeknomSpacing.lg),
        const YeknomField(label: '版本号', child: _InvalidVersionField()),
        const SizedBox(height: YeknomSpacing.lg),
        const YeknomField(
          label: '工作区',
          child: YeknomTextField(
            enabled: false,
            decoration: InputDecoration(hintText: '由管理员设置'),
          ),
        ),
      ],
    );
  }
}

class _InvalidVersionField extends StatefulWidget {
  const _InvalidVersionField();

  @override
  State<_InvalidVersionField> createState() => _InvalidVersionFieldState();
}

class _InvalidVersionFieldState extends State<_InvalidVersionField> {
  static final _version = RegExp(r'^\d+\.\d+\.\d+$');
  final _controller = TextEditingController(text: '1.4');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return YeknomTextField(
      controller: _controller,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: '1.4.0',
        errorText: _version.hasMatch(_controller.text)
            ? null
            : '请使用三段式版本号，例如 1.4.0',
      ),
    );
  }
}

class _SelectionSample extends StatefulWidget {
  const _SelectionSample();

  @override
  State<_SelectionSample> createState() => _SelectionSampleState();
}

class _SelectionSampleState extends State<_SelectionSample> {
  bool _notify = true;
  bool _autoUpdate = false;
  bool _includeDebugInfo = true;
  bool _includeSource = false;
  String _releaseScope = 'team';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CatalogExample(
          label: '复选框',
          child: Column(
            children: [
              YeknomCheckboxTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: const Text('包含调试信息'),
                subtitle: const Text('便于排查问题，安装包会更大。'),
                value: _includeDebugInfo,
                onChanged: (value) {
                  setState(() => _includeDebugInfo = value ?? false);
                },
              ),
              YeknomCheckboxTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: const Text('附带源代码'),
                value: _includeSource,
                onChanged: (value) {
                  setState(() => _includeSource = value ?? false);
                },
              ),
              const YeknomCheckboxTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text('签名安装包'),
                subtitle: Text('由工作区策略强制开启。'),
                value: true,
                onChanged: null,
              ),
            ],
          ),
        ),
        const _SampleDivider(),
        CatalogExample(
          label: '单选框',
          child: YeknomRadioGroup<String>(
            groupValue: _releaseScope,
            onChanged: (value) {
              if (value != null) setState(() => _releaseScope = value);
            },
            child: const Column(
              children: [
                YeknomRadioTile<String>(
                  contentPadding: EdgeInsets.zero,
                  value: 'team',
                  title: Text('团队可见'),
                  subtitle: Text('仅向当前工作区成员发布。'),
                ),
                YeknomRadioTile<String>(
                  contentPadding: EdgeInsets.zero,
                  value: 'public',
                  title: Text('公开发布'),
                  subtitle: Text('所有获得链接的人都可以访问。'),
                ),
              ],
            ),
          ),
        ),
        const _SampleDivider(),
        CatalogExample(
          label: '开关',
          child: Column(
            children: [
              YeknomSwitchTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('完成后通知'),
                subtitle: const Text('构建结束时发送系统通知。'),
                value: _notify,
                onChanged: (value) => setState(() => _notify = value),
              ),
              YeknomSwitchTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('自动更新'),
                value: _autoUpdate,
                onChanged: (value) => setState(() => _autoUpdate = value),
              ),
              const YeknomSwitchTile(
                contentPadding: EdgeInsets.zero,
                title: Text('实验功能'),
                subtitle: Text('当前账号没有权限。'),
                value: false,
                onChanged: null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SampleDivider extends StatelessWidget {
  const _SampleDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: YeknomSpacing.md),
      child: Divider(),
    );
  }
}

class _SurfaceSample extends StatelessWidget {
  const _SurfaceSample();

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    return YeknomSurface(
      backgroundColor: palette.raised,
      borderRadius: YeknomRadii.medium,
      child: const YeknomSectionHeader(
        icon: Icons.folder_outlined,
        title: '基础信息',
        description: '标题、说明和尾部内容组成模块的开头。',
        trailing: YeknomStatusBadge(label: '已同步', tone: YeknomTone.success),
      ),
    );
  }
}

class _BadgeSample extends StatelessWidget {
  const _BadgeSample();

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: YeknomSpacing.sm,
      runSpacing: YeknomSpacing.sm,
      children: [
        YeknomStatusBadge(label: '等待中'),
        YeknomStatusBadge(label: '构建中', tone: YeknomTone.info),
        YeknomStatusBadge(label: '已完成', tone: YeknomTone.success),
        YeknomStatusBadge(label: '需关注', tone: YeknomTone.warning),
        YeknomStatusBadge(label: '失败', tone: YeknomTone.danger),
        YeknomStatusBadge(label: 'Release', tone: YeknomTone.accent),
      ],
    );
  }
}

class _InfoRowSample extends StatelessWidget {
  const _InfoRowSample();

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    return Column(
      children: [
        const YeknomInfoRow(label: '版本', value: '1.4.0+482'),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: YeknomSpacing.sm),
          child: Divider(color: palette.border),
        ),
        const YeknomInfoRow(label: '分支', value: 'release/1.4.0'),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: YeknomSpacing.sm),
          child: Divider(color: palette.border),
        ),
        const YeknomInfoRow(label: '制品', value: 'yeknom-desktop-arm64.dmg'),
      ],
    );
  }
}

class _ListCardSample extends StatefulWidget {
  const _ListCardSample();

  @override
  State<_ListCardSample> createState() => _ListCardSampleState();
}

class _ListCardSampleState extends State<_ListCardSample> {
  String _selected = 'stable';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        YeknomListCard(
          leading: const Icon(Icons.verified_outlined),
          title: const Text('稳定版本'),
          subtitle: const Text('release/1.4.0 · 推荐用于正式构建'),
          selected: _selected == 'stable',
          selectable: true,
          showChevron: true,
          onPressed: () => setState(() => _selected = 'stable'),
        ),
        const SizedBox(height: YeknomSpacing.sm),
        YeknomListCard(
          leading: const Icon(Icons.science_outlined),
          title: const Text('预览版本'),
          subtitle: const Text('develop · 包含尚未发布的功能'),
          selected: _selected == 'preview',
          selectable: true,
          trailing: const YeknomStatusBadge(
            label: 'Beta',
            tone: YeknomTone.warning,
          ),
          onPressed: () => setState(() => _selected = 'preview'),
        ),
        const SizedBox(height: YeknomSpacing.sm),
        YeknomListCard(
          leading: const Icon(Icons.lock_outline_rounded),
          title: const Text('归档版本'),
          subtitle: const Text('当前账号没有访问权限'),
          enabled: false,
          onPressed: () {},
        ),
      ],
    );
  }
}

class _IconFrameSample extends StatelessWidget {
  const _IconFrameSample();

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    return Wrap(
      spacing: YeknomSpacing.md,
      runSpacing: YeknomSpacing.md,
      children: [
        const YeknomIconFrame(
          icon: Icons.construction_rounded,
          semanticLabel: '构建',
        ),
        YeknomIconFrame(
          icon: Icons.cloud_done_outlined,
          color: palette.ack,
          semanticLabel: '同步完成',
        ),
        YeknomIconFrame(
          icon: Icons.warning_amber_rounded,
          color: palette.warning,
          semanticLabel: '警告',
        ),
        YeknomIconFrame(
          icon: Icons.error_outline_rounded,
          color: palette.fault,
          semanticLabel: '错误',
        ),
        const YeknomIconFrame(text: 'YK', semanticLabel: 'Yeknom 项目'),
        YeknomIconFrame(text: '构', color: palette.signal),
      ],
    );
  }
}

class _LoadingSample extends StatelessWidget {
  const _LoadingSample();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CatalogExample(
          label: '骨架',
          child: Row(
            children: [
              YeknomSkeleton.circle(size: 36),
              SizedBox(width: YeknomSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    YeknomSkeleton.line(width: 150),
                    SizedBox(height: YeknomSpacing.sm),
                    YeknomSkeleton.line(width: 220, height: 9),
                  ],
                ),
              ),
            ],
          ),
        ),
        _SampleDivider(),
        CatalogExample(
          label: '整体加载',
          child: SizedBox(
            height: 120,
            child: YeknomLoadingView(
              title: '正在读取构建记录',
              semanticLabel: '构建记录加载中',
            ),
          ),
        ),
      ],
    );
  }
}

class _DialogSample extends StatelessWidget {
  const _DialogSample();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: YeknomSpacing.sm,
      runSpacing: YeknomSpacing.sm,
      children: [
        YeknomButton.outlined(
          label: const Text('打开确认框'),
          onPressed: () => _showConfirmation(context),
        ),
        YeknomButton.outlined(
          danger: true,
          label: const Text('打开危险操作'),
          onPressed: () => _showDanger(context),
        ),
        YeknomButton.text(
          label: const Text('YeknomDialog.confirm'),
          onPressed: () => _confirm(context),
        ),
      ],
    );
  }

  Future<void> _confirm(BuildContext context) async {
    final confirmed = await YeknomDialog.confirm(
      context,
      title: '移除这个项目？',
      message: '项目文件不会被删除，之后可以重新添加。',
      confirmLabel: '移除',
      cancelLabel: '取消',
      danger: true,
    );
    YeknomToast.show(confirmed ? '已确认移除' : '已取消');
  }

  Future<void> _showConfirmation(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => YeknomDialog(
        icon: Icons.rocket_launch_outlined,
        title: const Text('开始正式构建？'),
        content: const Text('系统将使用 release/1.4.0 分支生成 macOS 安装包。'),
        onClose: () => Navigator.pop(dialogContext),
        closeTooltip: '关闭',
        actions: [
          YeknomDialogAction(
            variant: YeknomDialogActionVariant.secondary,
            onPressed: () => Navigator.pop(dialogContext),
            label: const Text('取消'),
          ),
          YeknomDialogAction(
            onPressed: () => Navigator.pop(dialogContext),
            label: const Text('开始构建'),
          ),
        ],
      ),
    );
  }

  Future<void> _showDanger(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => YeknomDialog.danger(
        title: const Text('删除构建记录？'),
        content: const Text('该操作会移除记录及关联制品，完成后无法撤销。'),
        onClose: () => Navigator.pop(dialogContext),
        closeTooltip: '关闭',
        actions: [
          YeknomDialogAction(
            variant: YeknomDialogActionVariant.secondary,
            onPressed: () => Navigator.pop(dialogContext),
            label: const Text('保留记录'),
          ),
          YeknomDialogAction(
            variant: YeknomDialogActionVariant.danger,
            onPressed: () => Navigator.pop(dialogContext),
            label: const Text('确认删除'),
          ),
        ],
      ),
    );
  }
}

class _ToastSample extends StatelessWidget {
  const _ToastSample();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: YeknomSpacing.sm,
      runSpacing: YeknomSpacing.sm,
      children: [
        YeknomButton.outlined(
          onPressed: () => YeknomToast.show('普通 Toast 通知'),
          label: const Text('普通 Toast'),
        ),
        YeknomButton.outlined(
          onPressed: () => YeknomToast.showSuccess('操作已成功完成'),
          label: const Text('成功 Toast'),
        ),
        YeknomButton.outlined(
          onPressed: () => YeknomToast.showWarning('请检查当前输入'),
          label: const Text('警告 Toast'),
        ),
        YeknomButton.outlined(
          onPressed: () => YeknomToast.showError('操作执行失败'),
          label: const Text('错误 Toast'),
        ),
        YeknomButton.outlined(
          onPressed: () =>
              YeknomToast.show('此 Toast 需要手动关闭', showCloseButton: true),
          label: const Text('可关闭 Toast'),
        ),
      ],
    );
  }
}

class _NavItemSample extends StatefulWidget {
  const _NavItemSample();

  @override
  State<_NavItemSample> createState() => _NavItemSampleState();
}

class _NavItemSampleState extends State<_NavItemSample> {
  static const _items = [
    (icon: Icons.inbox_outlined, label: '全部技能', count: 42),
    (icon: Icons.public_rounded, label: '全局', count: 18),
    (icon: Icons.folder_outlined, label: '项目', count: 24),
  ];

  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: CatalogExample(
            label: '展开',
            child: Column(
              children: [
                for (final (index, item) in _items.indexed) ...[
                  YeknomNavItem(
                    icon: item.icon,
                    label: item.label,
                    selected: index == _selected,
                    trailing: Text('${item.count}'),
                    onPressed: () => setState(() => _selected = index),
                  ),
                  const SizedBox(height: YeknomSpacing.xs),
                ],
                const YeknomNavItem(
                  icon: Icons.lock_outline_rounded,
                  label: '归档（不可用）',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: YeknomSpacing.lg),
        SizedBox(
          width: 64,
          child: CatalogExample(
            label: '收起',
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: palette.border)),
              ),
              child: Padding(
                padding: const EdgeInsets.only(left: YeknomSpacing.sm),
                child: Column(
                  children: [
                    for (final (index, item) in _items.indexed) ...[
                      YeknomNavItem(
                        compact: true,
                        icon: item.icon,
                        label: item.label,
                        tooltip: '${item.label} · ${item.count}',
                        selected: index == _selected,
                        onPressed: () => setState(() => _selected = index),
                      ),
                      const SizedBox(height: YeknomSpacing.xs),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NoticeSample extends StatelessWidget {
  const _NoticeSample();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const YeknomNotice(message: '修改会在下次同步时生效。'),
        const SizedBox(height: YeknomSpacing.sm),
        const YeknomNotice(tone: YeknomTone.info, message: '这份副本与仓库版本一致。'),
        const SizedBox(height: YeknomSpacing.sm),
        const YeknomNotice(tone: YeknomTone.success, message: '已部署到 3 个项目。'),
        const SizedBox(height: YeknomSpacing.sm),
        YeknomNotice(
          tone: YeknomTone.warning,
          title: '仓库版本有更新',
          message: '这份副本还是旧内容，可以直接更新为仓库版本。',
          action: YeknomButton.outlined(
            label: const Text('更新'),
            onPressed: () => YeknomToast.showSuccess('已更新'),
          ),
        ),
        const SizedBox(height: YeknomSpacing.sm),
        const YeknomNotice(
          tone: YeknomTone.danger,
          message: 'SKILL.md 缺少 description 字段，代理不会加载这个技能。',
        ),
        const SizedBox(height: YeknomSpacing.sm),
        const YeknomNotice(
          tone: YeknomTone.accent,
          icon: Icons.keyboard_command_key_rounded,
          message: '按 ⌘K 可以在任意页面搜索技能。',
        ),
      ],
    );
  }
}

class _PresetSwatchSample extends StatelessWidget {
  const _PresetSwatchSample();

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    return Wrap(
      spacing: YeknomSpacing.lg,
      runSpacing: YeknomSpacing.sm,
      children: [
        for (final preset in YeknomColorPreset.values)
          SizedBox(
            width: 96,
            child: Row(
              children: [
                YeknomPresetSwatch(preset: preset),
                const SizedBox(width: YeknomSpacing.sm),
                Flexible(
                  child: Text(
                    preset.label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: palette.trace, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
