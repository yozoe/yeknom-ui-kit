import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yeknom_ui_kit/yeknom_workbench.dart';

import 'catalog_section.dart';
import 'catalog_widgets.dart';

class FoundationsPage extends StatelessWidget {
  const FoundationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CatalogPageHeader(section: CatalogSection.foundations),
        _PalettePanel(),
        SizedBox(height: YeknomSpacing.lg),
        CatalogPanel(
          title: '文字层级',
          description: '用字号和字重区分主次，说明文字不小于 12。',
          child: _TypeScale(),
        ),
        SizedBox(height: YeknomSpacing.lg),
        CatalogColumns(
          start: [
            CatalogPanel(
              title: '间距比例',
              description: '相关内容靠近，不同模块拉开。',
              child: _SpacingScale(),
            ),
          ],
          end: [
            CatalogPanel(
              title: '圆角层级',
              description: '容器越大，圆角越大。',
              child: _RadiusScale(),
            ),
          ],
        ),
      ],
    );
  }
}

enum _Preview { fill, text, outline }

class _ColorToken {
  const _ColorToken(
    this.name,
    this.role,
    this.color, {
    this.preview = _Preview.fill,
    this.on,
    this.showContrast = false,
  });

  final String name;
  final String role;
  final Color color;
  final _Preview preview;

  /// Background the token is meant to sit on. Defaults to `module`.
  final Color? on;
  final bool showContrast;
}

class _PalettePanel extends StatelessWidget {
  const _PalettePanel();

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    final groups = [
      (
        '强调',
        '引导操作和视线。',
        [
          _ColorToken(
            'active',
            '主按钮、选中、链接',
            palette.active,
            showContrast: true,
          ),
          _ColorToken(
            'signal',
            '标题图标、辅助强调',
            palette.signal,
            showContrast: true,
          ),
        ],
      ),
      (
        '状态',
        '只用来表达结果，不作装饰。',
        [
          _ColorToken('ack', '成功、就绪', palette.ack, showContrast: true),
          _ColorToken('warning', '需要留意', palette.warning, showContrast: true),
          _ColorToken('fault', '失败、危险操作', palette.fault, showContrast: true),
        ],
      ),
      (
        '文字',
        '数值是与所在背景的对比度。',
        [
          _ColorToken(
            'trace',
            '标题和正文',
            palette.trace,
            preview: _Preview.text,
            showContrast: true,
          ),
          _ColorToken(
            'muted',
            '说明和次要信息',
            palette.muted,
            preview: _Preview.text,
            showContrast: true,
          ),
          _ColorToken(
            'faint',
            '仅用于禁用内容',
            palette.faint,
            preview: _Preview.text,
            showContrast: true,
          ),
          _ColorToken(
            'onSignal',
            'signal 上的文字',
            palette.onSignal,
            preview: _Preview.text,
            on: palette.signal,
            showContrast: true,
          ),
        ],
      ),
      (
        '表面',
        '从页面底色到浮起的内容。',
        [
          _ColorToken('bench', '页面底色', palette.bench),
          _ColorToken('module', '面板、对话框', palette.module),
          _ColorToken('field', '输入框、轨道', palette.field),
          _ColorToken('raised', '悬停、嵌套面板', palette.raised),
          _ColorToken('selected', '选中底色', palette.selected),
          _ColorToken('signalSelected', '辅助选中底色', palette.signalSelected),
        ],
      ),
      (
        '边框',
        '分隔内容，标出可操作的范围。',
        [
          _ColorToken(
            'border',
            '面板和分隔线',
            palette.border,
            preview: _Preview.outline,
          ),
          _ColorToken(
            'controlBorder',
            '输入框和按钮',
            palette.controlBorder,
            preview: _Preview.outline,
          ),
        ],
      ),
    ];
    return CatalogPanel(
      title: '语义色板',
      description: '按用途取色，切换主题时会自动更新。点击色块可复制色值。',
      trailing: CatalogCode(palette.dark ? '深色' : '浅色'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, group) in groups.indexed) ...[
            if (index > 0)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: YeknomSpacing.lg),
                child: Divider(),
              ),
            _ColorGroup(
              title: group.$1,
              description: group.$2,
              tokens: group.$3,
            ),
          ],
        ],
      ),
    );
  }
}

class _ColorGroup extends StatelessWidget {
  const _ColorGroup({
    required this.title,
    required this.description,
    required this.tokens,
  });

  final String title;
  final String description;
  final List<_ColorToken> tokens;

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    final heading = Column(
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
          description,
          style: TextStyle(
            color: palette.muted,
            fontSize: 12,
            height: YeknomTypography.bodyHeight,
          ),
        ),
      ],
    );
    final tiles = LayoutBuilder(
      builder: (context, constraints) {
        const gap = YeknomSpacing.md;
        final minWidth = MediaQuery.textScalerOf(context).scale(136);
        final columns = ((constraints.maxWidth + gap) / (minWidth + gap))
            .floor()
            .clamp(1, 6);
        final width = (constraints.maxWidth - (columns - 1) * gap) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final token in tokens)
              SizedBox(
                // Few tokens keep the size of a regular tile instead of
                // stretching across the row.
                width: width.clamp(0, columns == 1 ? double.infinity : 220),
                child: _ColorTile(token: token),
              ),
          ],
        );
      },
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 680) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              heading,
              const SizedBox(height: YeknomSpacing.md),
              tiles,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 172, child: heading),
            const SizedBox(width: YeknomSpacing.xl),
            Expanded(child: tiles),
          ],
        );
      },
    );
  }
}

class _ColorTile extends StatelessWidget {
  const _ColorTile({required this.token});

  final _ColorToken token;

  Future<void> _copy() async {
    final value = colorCssValue(token.color);
    try {
      await Clipboard.setData(ClipboardData(text: value));
      YeknomToast.showSuccess('已复制 ${token.name}：$value');
    } on PlatformException {
      YeknomToast.showError('无法写入剪贴板');
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    final background = token.on ?? palette.module;
    final contrast = token.showContrast
        ? '${contrastRatio(token.color, background).toStringAsFixed(1)}:1'
        : null;
    final swatch = Container(
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: token.preview == _Preview.fill ? token.color : background,
        borderRadius: YeknomRadii.control,
        border: Border.all(
          color: token.preview == _Preview.outline
              ? token.color
              : palette.border,
          width: token.preview == _Preview.outline ? 2 : 1,
        ),
      ),
      child: token.preview == _Preview.text
          ? Text(
              'Aa',
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                color: token.color,
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            )
          : null,
    );
    return Semantics(
      button: true,
      label: [
        token.name,
        token.role,
        colorTokenValue(token.color),
        if (contrast != null) '对比度 $contrast',
        '复制色值',
      ].join('，'),
      excludeSemantics: true,
      onTap: () => unawaited(_copy()),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => unawaited(_copy()),
          borderRadius: YeknomRadii.medium,
          child: Padding(
            padding: const EdgeInsets.all(YeknomSpacing.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                swatch,
                const SizedBox(height: YeknomSpacing.sm),
                Text(
                  token.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: palette.trace,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: YeknomSpacing.xxs),
                Text(
                  token.role,
                  style: TextStyle(color: palette.muted, fontSize: 12),
                ),
                const SizedBox(height: YeknomSpacing.xs),
                Wrap(
                  spacing: YeknomSpacing.sm,
                  children: [
                    Text(
                      colorTokenValue(token.color),
                      style: YeknomTypography.mono.copyWith(
                        color: palette.muted,
                        fontSize: 11,
                      ),
                    ),
                    if (contrast != null)
                      Text(
                        contrast,
                        style: YeknomTypography.mono.copyWith(
                          color: palette.trace,
                          fontSize: 11,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TypeScale extends StatelessWidget {
  const _TypeScale();

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    final theme = Theme.of(context).textTheme;
    final rows = [
      ('页面标题', 'headlineSmall', '发布计划已就绪', theme.headlineSmall!),
      ('模块标题', 'titleMedium', '最近的构建记录', theme.titleMedium!),
      ('正文', 'bodyMedium', '说明当前状态，以及接下来可以做什么。', theme.bodyMedium!),
      ('说明', 'bodySmall', '补充信息保持克制，但仍然清晰可读。', theme.bodySmall!),
      (
        '代码与数据',
        'YeknomTypography.mono',
        'release/1.4.0  #482',
        YeknomTypography.mono.copyWith(color: palette.trace, fontSize: 13),
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 680;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, row) in rows.indexed) ...[
              if (index > 0)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: YeknomSpacing.md),
                  child: Divider(),
                ),
              _TypeRow(
                name: row.$1,
                token: row.$2,
                sample: row.$3,
                style: row.$4,
                wide: wide,
              ),
            ],
          ],
        );
      },
    );
  }
}

class _TypeRow extends StatelessWidget {
  const _TypeRow({
    required this.name,
    required this.token,
    required this.sample,
    required this.style,
    required this.wide,
  });

  final String name;
  final String token;
  final String sample;
  final TextStyle style;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    final size = style.fontSize?.round();
    final weight = (style.fontWeight ?? FontWeight.w400).value;
    final label = Text(
      name,
      style: TextStyle(color: palette.muted, fontSize: 12),
    );
    final text = Text(sample, style: style);
    final spec = Text(
      '$token · $size / $weight',
      style: YeknomTypography.mono.copyWith(color: palette.muted, fontSize: 11),
    );
    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          label,
          const SizedBox(height: YeknomSpacing.xs),
          text,
          const SizedBox(height: YeknomSpacing.xs),
          spec,
        ],
      );
    }
    return Row(
      children: [
        SizedBox(width: 172, child: label),
        const SizedBox(width: YeknomSpacing.xl),
        Expanded(child: text),
        const SizedBox(width: YeknomSpacing.lg),
        spec,
      ],
    );
  }
}

class _SpacingScale extends StatelessWidget {
  const _SpacingScale();

  static const _values = [
    ('xxs', YeknomSpacing.xxs),
    ('xs', YeknomSpacing.xs),
    ('sm', YeknomSpacing.sm),
    ('md', YeknomSpacing.md),
    ('lg', YeknomSpacing.lg),
    ('xl', YeknomSpacing.xl),
    ('xxl', YeknomSpacing.xxl),
  ];

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    return Column(
      children: [
        for (final value in _values)
          _ScaleRow(
            leading: SizedBox(
              width: MediaQuery.textScalerOf(context).scale(36),
              child: _TokenName(value.$1),
            ),
            value: '${value.$2.toInt()} px',
            child: FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: value.$2 / YeknomSpacing.xxl,
              child: Container(
                height: 12,
                decoration: BoxDecoration(
                  color: palette.active,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _RadiusScale extends StatelessWidget {
  const _RadiusScale();

  static const _values = [
    ('compact', '色块、分段选项', YeknomRadii.compact),
    ('control', '按钮、输入框', YeknomRadii.control),
    ('medium', '列表卡片、菜单', YeknomRadii.medium),
    ('large', '面板、对话框', YeknomRadii.large),
    ('pill', '徽标、开关', YeknomRadii.pill),
  ];

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    return Column(
      children: [
        for (final value in _values)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: _ScaleRow(
              value: value.$3 == YeknomRadii.pill
                  ? '全圆角'
                  : '${value.$3.topLeft.x.toInt()} px',
              leading: Container(
                width: 56,
                height: 36,
                decoration: BoxDecoration(
                  color: palette.selected,
                  borderRadius: value.$3,
                  border: Border.all(color: palette.active, width: 1.5),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _TokenName(value.$1),
                  Text(
                    value.$2,
                    style: TextStyle(color: palette.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _TokenName extends StatelessWidget {
  const _TokenName(this.name);

  final String name;

  @override
  Widget build(BuildContext context) {
    return Text(
      name,
      maxLines: 1,
      style: TextStyle(
        color: YeknomPalette.of(context).trace,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _ScaleRow extends StatelessWidget {
  const _ScaleRow({
    required this.leading,
    required this.value,
    required this.child,
  });

  final Widget leading;
  final String value;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 30),
      child: Row(
        children: [
          leading,
          const SizedBox(width: YeknomSpacing.md),
          Expanded(child: child),
          const SizedBox(width: YeknomSpacing.md),
          SizedBox(
            width: MediaQuery.textScalerOf(context).scale(42),
            child: Text(
              value,
              maxLines: 1,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: palette.muted,
                fontSize: 12,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
