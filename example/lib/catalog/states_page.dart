import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yeknom_ui_kit/yeknom_workbench.dart';

import 'catalog_section.dart';
import 'catalog_widgets.dart';

enum _Scene {
  empty(
    label: '空',
    when: '第一次使用，或者筛选后没有结果。',
    copy: '说明这里会出现什么，不要只写“暂无数据”。',
    next: '给出产生第一条内容的操作。',
  ),
  loading(
    label: '加载',
    when: '等待超过 1 秒。更短的等待不必提示。',
    copy: '说明正在做什么，能估计时间就写出来。',
    next: '告诉用户能否离开，耗时操作要在后台继续。',
  ),
  error(
    label: '错误',
    when: '内容无法显示，或者整个任务没有完成。',
    copy: '先说结果，再说原因，不要只给错误码。',
    next: '给出最可能解决问题的一个操作。',
  ),
  success(
    label: '成功',
    when: '耗时任务完成，并且用户需要接着处理结果。',
    copy: '说清楚得到了什么，不需要庆祝。',
    next: '直接提供使用结果的操作。',
  );

  const _Scene({
    required this.label,
    required this.when,
    required this.copy,
    required this.next,
  });

  final String label;
  final String when;
  final String copy;
  final String next;
}

class StatesPage extends StatelessWidget {
  const StatesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CatalogPageHeader(section: CatalogSection.states),
        _ScenePanel(),
        SizedBox(height: YeknomSpacing.lg),
        CatalogColumns(
          start: [
            CatalogPanel(
              title: '选择反馈方式',
              description: '影响越大，反馈越醒目。',
              child: _FeedbackChoices(),
            ),
          ],
          end: [
            CatalogPanel(
              title: '反馈文案',
              description: '说明发生了什么，以及接下来怎么做。',
              child: _CopyExamples(),
            ),
          ],
        ),
      ],
    );
  }
}

class _ScenePanel extends StatefulWidget {
  const _ScenePanel();

  @override
  State<_ScenePanel> createState() => _ScenePanelState();
}

class _ScenePanelState extends State<_ScenePanel> {
  static const _downloadLink = 'https://example.com/builds/482';

  var _scene = _Scene.empty;
  Timer? _buildTimer;

  @override
  void dispose() {
    _buildTimer?.cancel();
    super.dispose();
  }

  /// Choosing a state by hand holds it, even while a sample build is running.
  void _show(_Scene scene) {
    _buildTimer?.cancel();
    setState(() => _scene = scene);
  }

  void _runBuild() {
    _show(_Scene.loading);
    _buildTimer = Timer(
      const Duration(seconds: 2),
      () => _show(_Scene.success),
    );
  }

  Future<void> _copyLink() async {
    try {
      await Clipboard.setData(const ClipboardData(text: _downloadLink));
      YeknomToast.showSuccess('已复制下载链接');
    } on PlatformException {
      YeknomToast.showError('无法写入剪贴板');
    }
  }

  @override
  Widget build(BuildContext context) {
    return CatalogPanel(
      title: '完整状态',
      description: '点击示例中的按钮，可以走完一次构建。',
      trailing: YeknomSegmentedTabs<_Scene>(
        key: const ValueKey('state_preview_selector'),
        segments: [
          for (final scene in _Scene.values)
            ButtonSegment(value: scene, label: Text(scene.label)),
        ],
        selected: {_scene},
        onSelectionChanged: (selection) => _show(selection.first),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final preview = _buildPreview(context);
          final guidance = _SceneGuidance(scene: _scene);
          if (constraints.maxWidth < 760) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: YeknomSpacing.lg,
              children: [preview, guidance],
            );
          }
          return Row(
            spacing: YeknomSpacing.xxl,
            children: [
              Expanded(child: preview),
              SizedBox(width: 280, child: guidance),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPreview(BuildContext context) {
    final palette = YeknomPalette.of(context);
    return Container(
      height: 320,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: palette.bench,
        border: Border.all(color: palette.border),
        borderRadius: YeknomRadii.medium,
      ),
      child: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 180),
        child: Semantics(
          key: ValueKey(_scene),
          container: true,
          liveRegion: true,
          child: switch (_scene) {
            _Scene.empty => YeknomStateView.empty(
              title: '还没有构建记录',
              message: '完成第一次构建后，安装包和日志会显示在这里。',
              icon: Icons.inventory_2_outlined,
              actionLabel: '开始构建',
              actionIcon: Icons.play_arrow_rounded,
              onAction: _runBuild,
            ),
            _Scene.loading => const YeknomLoadingView(
              title: '正在构建 1.4.0',
              message: '大约需要 3 分钟。可以离开此页，构建会继续。',
              semanticLabel: '正在构建 1.4.0，大约需要 3 分钟。可以离开此页，构建会继续。',
            ),
            _Scene.error => YeknomStateView.error(
              title: '构建没有完成',
              message: '无法连接签名服务。请检查网络，然后重新构建。',
              actionLabel: '重新构建',
              onAction: _runBuild,
              panelled: false,
            ),
            _Scene.success => YeknomStateView(
              title: '1.4.0 构建完成',
              message: 'macOS 安装包已上传，链接 7 天内有效。',
              icon: Icons.check_rounded,
              tone: YeknomTone.success,
              actionLabel: '复制下载链接',
              actionIcon: Icons.link_rounded,
              onAction: _copyLink,
            ),
          },
        ),
      ),
    );
  }
}

class _SceneGuidance extends StatelessWidget {
  const _SceneGuidance({required this.scene});

  final _Scene scene;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: YeknomSpacing.lg,
      children: [
        _TitledText(title: '什么时候用', text: scene.when),
        _TitledText(title: '怎么写', text: scene.copy),
        _TitledText(title: '下一步', text: scene.next),
      ],
    );
  }
}

class _TitledText extends StatelessWidget {
  const _TitledText({required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: palette.trace,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: YeknomSpacing.xs),
        Text(
          text,
          style: TextStyle(
            color: palette.muted,
            fontSize: 12,
            height: YeknomTypography.bodyHeight,
          ),
        ),
      ],
    );
  }
}

class _FeedbackChoices extends StatelessWidget {
  const _FeedbackChoices();

  @override
  Widget build(BuildContext context) {
    final choices = [
      (
        '状态徽标',
        '持续显示某一项的当前状态。',
        const YeknomStatusBadge(label: '同步中', tone: YeknomTone.info),
      ),
      (
        'Toast',
        '告知刚才的操作结果，随后自动消失。',
        YeknomButton.outlined(
          onPressed: () => YeknomToast.showSuccess('预设已保存'),
          label: const Text('保存预设'),
        ),
      ),
      (
        '对话框',
        '操作无法撤销，需要先得到确认。',
        YeknomButton.outlined(
          danger: true,
          onPressed: () => _confirmDelete(context),
          label: const Text('删除记录'),
        ),
      ),
    ];
    return _DividedRows(
      children: [
        for (final (title, text, example) in choices)
          Row(
            children: [
              Expanded(
                child: _TitledText(title: title, text: text),
              ),
              const SizedBox(width: YeknomSpacing.md),
              example,
            ],
          ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => YeknomDialog.danger(
        title: const Text('删除 #482 的构建记录？'),
        content: const Text('安装包和日志会一起删除，无法恢复。'),
        onClose: () => Navigator.pop(dialogContext),
        closeTooltip: '关闭',
        actions: [
          YeknomDialogAction(
            variant: YeknomDialogActionVariant.secondary,
            onPressed: () => Navigator.pop(dialogContext),
            label: const Text('取消'),
          ),
          YeknomDialogAction(
            variant: YeknomDialogActionVariant.danger,
            onPressed: () => Navigator.pop(dialogContext, true),
            label: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) YeknomToast.showSuccess('已删除 #482 的构建记录');
  }
}

class _CopyExamples extends StatelessWidget {
  const _CopyExamples();

  static const _examples = [
    ('操作失败', '上传失败：你没有写入权限。请联系管理员开通。'),
    ('证书异常', '签名证书将在 14 天后到期，请在此之前更新。'),
    ('操作成功', '安装包已上传，可以复制下载链接。'),
  ];

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    return _DividedRows(
      children: [
        for (final (avoid, prefer) in _examples)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: YeknomSpacing.sm,
            children: [
              _CopyLine(
                icon: Icons.close_rounded,
                iconLabel: '避免',
                iconColor: palette.fault,
                text: avoid,
                textColor: palette.muted,
              ),
              _CopyLine(
                icon: Icons.check_rounded,
                iconLabel: '推荐',
                iconColor: palette.ack,
                text: prefer,
                textColor: palette.trace,
              ),
            ],
          ),
      ],
    );
  }
}

class _CopyLine extends StatelessWidget {
  const _CopyLine({
    required this.icon,
    required this.iconLabel,
    required this.iconColor,
    required this.text,
    required this.textColor,
  });

  final IconData icon;
  final String iconLabel;
  final Color iconColor;
  final String text;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 18, semanticLabel: iconLabel),
          const SizedBox(width: YeknomSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: textColor,
                fontSize: 13,
                height: YeknomTypography.bodyHeight,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DividedRows extends StatelessWidget {
  const _DividedRows({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, child) in children.indexed) ...[
          if (index > 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: YeknomSpacing.md),
              child: Divider(color: palette.border),
            ),
          child,
        ],
      ],
    );
  }
}
