import 'package:flutter/material.dart';

enum CatalogSection {
  overview(
    label: '总览',
    eyebrow: 'OVERVIEW',
    description: '用一个完整的小应用查看整体效果，可以直接操作，也可以切换配色对比。',
    summary: '整体效果与页面入口。',
    icon: Icons.dashboard_outlined,
  ),
  foundations(
    label: '基础',
    eyebrow: 'FOUNDATIONS',
    description: '颜色、文字、间距和圆角，所有控件都由它们组成。',
    summary: '颜色、文字、间距和圆角。',
    icon: Icons.palette_outlined,
  ),
  components(
    label: '控件',
    eyebrow: 'COMPONENTS',
    description: '按用途浏览全部控件，并查看加载、错误和禁用等状态。',
    summary: '按钮、表单、展示和反馈。',
    icon: Icons.widgets_outlined,
  ),
  states(
    label: '状态',
    eyebrow: 'FEEDBACK',
    description: '从空白到完成，每个状态都说明发生了什么，并给出下一步。',
    summary: '空、加载、错误和成功。',
    icon: Icons.monitor_heart_outlined,
  );

  const CatalogSection({
    required this.label,
    required this.eyebrow,
    required this.description,
    required this.summary,
    required this.icon,
  });

  final String label;
  final String eyebrow;
  final String description;

  /// Short contents line for links to this section.
  final String summary;
  final IconData icon;
}
