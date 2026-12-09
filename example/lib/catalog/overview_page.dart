import 'dart:async';

import 'package:flutter/material.dart';
import 'package:yeknom_ui_kit/yeknom_workbench.dart';

import 'catalog_section.dart';
import 'catalog_widgets.dart';

class OverviewPage extends StatelessWidget {
  const OverviewPage({required this.onSectionSelected, super.key});

  final ValueChanged<CatalogSection> onSectionSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CatalogPageHeader(section: CatalogSection.overview),
        const _ReleaseWorkbench(),
        const SizedBox(height: YeknomSpacing.xxl),
        const YeknomSectionHeader(title: '继续浏览', description: '从设计基础到完整的状态反馈。'),
        const SizedBox(height: YeknomSpacing.md),
        _SectionLinks(onSelected: onSectionSelected),
      ],
    );
  }
}

class _SectionLinks extends StatelessWidget {
  const _SectionLinks({required this.onSelected});

  final ValueChanged<CatalogSection> onSelected;

  @override
  Widget build(BuildContext context) {
    final links = [
      for (final section in CatalogSection.values)
        if (section != CatalogSection.overview)
          YeknomListCard(
            key: ValueKey('overview_link_${section.name}'),
            leading: Icon(section.icon),
            title: Text(section.label),
            subtitle: Text(section.summary),
            showChevron: true,
            padding: const EdgeInsets.all(YeknomSpacing.lg),
            onPressed: () => onSelected(section),
          ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 760) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: YeknomSpacing.sm,
            children: links,
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: YeknomSpacing.lg,
            children: [for (final link in links) Expanded(child: link)],
          ),
        );
      },
    );
  }
}

enum _BuildStatus {
  running('构建中', YeknomTone.info),
  succeeded('已完成', YeknomTone.success),
  expiring('需关注', YeknomTone.warning),
  failed('失败', YeknomTone.danger);

  const _BuildStatus(this.label, this.tone);

  final String label;
  final YeknomTone tone;
}

typedef _Build = ({
  int number,
  String branch,
  String detail,
  _BuildStatus status,
});

/// A small working application, so a theme can be judged as a whole instead of
/// control by control.
class _ReleaseWorkbench extends StatefulWidget {
  const _ReleaseWorkbench();

  @override
  State<_ReleaseWorkbench> createState() => _ReleaseWorkbenchState();
}

class _ReleaseWorkbenchState extends State<_ReleaseWorkbench> {
  static const _visibleBuilds = 4;

  final _branch = TextEditingController(text: 'release/1.4.0');
  Timer? _buildTimer;
  var _environment = '预发';
  var _notify = true;
  String? _branchError;
  var _builds = const <_Build>[
    (
      number: 482,
      branch: 'release/1.4.0',
      detail: '正式 · 用时 3 分 12 秒',
      status: _BuildStatus.succeeded,
    ),
    (
      number: 481,
      branch: 'release/1.4.0',
      detail: '正式 · 没有上传权限',
      status: _BuildStatus.failed,
    ),
    (
      number: 480,
      branch: 'feature/search',
      detail: '预发 · 证书 14 天后到期',
      status: _BuildStatus.expiring,
    ),
    (
      number: 479,
      branch: 'main',
      detail: '测试 · 用时 2 分 48 秒',
      status: _BuildStatus.succeeded,
    ),
  ];

  bool get _building => _buildTimer != null;

  @override
  void dispose() {
    _buildTimer?.cancel();
    _branch.dispose();
    super.dispose();
  }

  void _startBuild() {
    final branch = _branch.text.trim();
    if (branch.isEmpty) {
      setState(() => _branchError = '请填写要构建的分支');
      return;
    }
    final environment = _environment;
    final number = _builds.first.number + 1;
    setState(() {
      _branchError = null;
      _builds = [
        (
          number: number,
          branch: branch,
          detail: '$environment · 刚刚开始',
          status: _BuildStatus.running,
        ),
        ..._builds,
      ].take(_visibleBuilds).toList();
      _buildTimer = Timer(
        const Duration(seconds: 2),
        () => _finishBuild(number, branch, environment),
      );
    });
  }

  void _finishBuild(int number, String branch, String environment) {
    setState(() {
      _buildTimer = null;
      _builds = [
        (
          number: number,
          branch: branch,
          detail: '$environment · 用时 2 秒',
          status: _BuildStatus.succeeded,
        ),
        ..._builds.skip(1),
      ];
    });
    if (_notify) YeknomToast.showSuccess('#$number 构建完成');
  }

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    final form = Padding(
      padding: const EdgeInsets.all(YeknomSpacing.xl),
      child: _buildForm(),
    );
    final history = Padding(
      padding: const EdgeInsets.all(YeknomSpacing.xl),
      child: _BuildHistory(builds: _builds),
    );
    return YeknomSurface(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: YeknomSpacing.xl,
              vertical: YeknomSpacing.lg,
            ),
            child: YeknomSectionHeader(
              icon: Icons.rocket_launch_outlined,
              title: '发布工作台',
              description: '示例应用，所有操作只在本页生效。',
            ),
          ),
          Divider(color: palette.border),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 760) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    form,
                    Divider(color: palette.border),
                    history,
                  ],
                );
              }
              final formWidth = constraints.maxWidth * 0.42;
              return Stack(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: formWidth, child: form),
                      Expanded(child: history),
                    ],
                  ),
                  // Spans whichever column is taller.
                  PositionedDirectional(
                    start: formWidth,
                    top: 0,
                    bottom: 0,
                    child: VerticalDivider(width: 1, color: palette.border),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _GroupTitle('新建构建'),
        const SizedBox(height: YeknomSpacing.lg),
        YeknomField(
          label: '分支',
          child: YeknomTextField(
            controller: _branch,
            enabled: !_building,
            onChanged: (_) {
              if (_branchError != null) setState(() => _branchError = null);
            },
            decoration: InputDecoration(
              hintText: '例如：release/1.4.0',
              errorText: _branchError,
            ),
          ),
        ),
        const SizedBox(height: YeknomSpacing.lg),
        YeknomField(
          label: '环境',
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: YeknomSegmentedTabs<String>(
              segments: const [
                ButtonSegment(value: '测试', label: Text('测试')),
                ButtonSegment(value: '预发', label: Text('预发')),
                ButtonSegment(value: '正式', label: Text('正式')),
              ],
              selected: {_environment},
              onSelectionChanged: _building
                  ? null
                  : (selection) =>
                        setState(() => _environment = selection.first),
            ),
          ),
        ),
        const SizedBox(height: YeknomSpacing.sm),
        YeknomSwitchTile(
          contentPadding: EdgeInsets.zero,
          value: _notify,
          onChanged: (value) => setState(() => _notify = value),
          title: const Text('完成后通知我'),
        ),
        const SizedBox(height: YeknomSpacing.md),
        YeknomButton.filled(
          loading: _building,
          loadingSemanticsLabel: '正在构建',
          onPressed: _startBuild,
          icon: const Icon(Icons.play_arrow_rounded, size: 17),
          label: Text(_building ? '正在构建' : '开始构建'),
        ),
      ],
    );
  }
}

class _BuildHistory extends StatelessWidget {
  const _BuildHistory({required this.builds});

  final List<_Build> builds;

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _GroupTitle('最近构建'),
        const SizedBox(height: YeknomSpacing.sm),
        for (final (index, build) in builds.indexed) ...[
          if (index > 0) Divider(color: palette.border),
          Padding(
            key: ValueKey(build.number),
            padding: const EdgeInsets.symmetric(vertical: YeknomSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        TextSpan(
                          text: build.branch,
                          children: [
                            TextSpan(
                              text: '  #${build.number}',
                              style: TextStyle(
                                color: palette.muted,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                        style: TextStyle(
                          color: palette.trace,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        build.detail,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: YeknomSpacing.md),
                YeknomStatusBadge(
                  label: build.status.label,
                  tone: build.status.tone,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleSmall),
    );
  }
}
