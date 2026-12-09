import 'package:flutter/material.dart';
import 'package:yeknom_ui_kit/yeknom_workbench.dart';

import 'catalog_section.dart';

class CatalogPageHeader extends StatelessWidget {
  const CatalogPageHeader({required this.section, super.key});

  final CatalogSection section;

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: YeknomSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            section.eyebrow,
            style: TextStyle(
              color: palette.signal,
              fontFamily: 'monospace',
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: YeknomSpacing.sm),
          Text(
            section.label,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontSize: 25,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: YeknomSpacing.sm),
          Text(
            section.description,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: palette.muted, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class CatalogPanel extends StatelessWidget {
  const CatalogPanel({
    required this.title,
    required this.child,
    super.key,
    this.icon,
    this.description,
    this.trailing,
    this.padding = const EdgeInsets.all(YeknomSpacing.lg),
  });

  final String title;
  final IconData? icon;
  final String? description;
  final Widget child;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return YeknomSurface(
      padding: padding,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stackTrailing = trailing != null && constraints.maxWidth < 440;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              YeknomSectionHeader(
                icon: icon,
                title: title,
                description: description,
                trailing: stackTrailing ? null : trailing,
              ),
              if (stackTrailing) ...[
                const SizedBox(height: YeknomSpacing.md),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: trailing!,
                ),
              ],
              const SizedBox(height: YeknomSpacing.lg),
              child,
            ],
          );
        },
      ),
    );
  }
}

/// Two independent columns, so a short panel never leaves a gap beside a tall
/// one. Narrow layouts stack [start] before [end].
class CatalogColumns extends StatelessWidget {
  const CatalogColumns({
    required this.start,
    required this.end,
    super.key,
    this.breakpoint = 760,
    this.gap = YeknomSpacing.lg,
  });

  final List<Widget> start;
  final List<Widget> end;
  final double breakpoint;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < breakpoint) {
          return _stack([...start, ...end]);
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _stack(start)),
            SizedBox(width: gap),
            Expanded(child: _stack(end)),
          ],
        );
      },
    );
  }

  Widget _stack(List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, child) in children.indexed) ...[
          if (index > 0) SizedBox(height: gap),
          child,
        ],
      ],
    );
  }
}

/// Names one variant or state inside a component panel.
class CatalogExample extends StatelessWidget {
  const CatalogExample({required this.label, required this.child, super.key});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: TextStyle(color: palette.muted, fontSize: 12)),
        const SizedBox(height: YeknomSpacing.sm),
        child,
      ],
    );
  }
}

class CatalogCode extends StatelessWidget {
  const CatalogCode(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = YeknomPalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: palette.field,
        border: Border.all(color: palette.border),
        borderRadius: YeknomRadii.compact,
      ),
      child: Text(
        text,
        style: YeknomTypography.mono.copyWith(
          color: palette.muted,
          fontSize: 11,
        ),
      ),
    );
  }
}

String colorHex(Color color) {
  final rgb = color.toARGB32() & 0xFFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

String colorTokenValue(Color color) {
  final argb = color.toARGB32();
  final alpha = (argb >> 24) & 0xFF;
  if (alpha == 0xFF) return colorHex(color);
  final opacity = (alpha / 0xFF * 100).round();
  return '${colorHex(color)} · $opacity%';
}

/// CSS notation, with the alpha channel included when it is not opaque.
String colorCssValue(Color color) {
  final argb = color.toARGB32();
  final alpha = (argb >> 24) & 0xFF;
  if (alpha == 0xFF) return colorHex(color);
  return '${colorHex(color)}'
      '${alpha.toRadixString(16).padLeft(2, '0').toUpperCase()}';
}

double contrastRatio(Color foreground, Color background) {
  final first = Color.alphaBlend(foreground, background).computeLuminance();
  final second = background.computeLuminance();
  final lighter = first > second ? first : second;
  final darker = first > second ? second : first;
  return (lighter + 0.05) / (darker + 0.05);
}
