import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yeknom_ui_kit/yeknom_app.dart' as app;
import 'package:yeknom_ui_kit/yeknom_foundation.dart' as foundation;
import 'package:yeknom_ui_kit/yeknom_ui_kit.dart';
import 'package:yeknom_ui_kit/yeknom_workbench.dart' as workbench;

Widget _app(
  Widget child, {
  Brightness brightness = Brightness.light,
  YeknomColorPreset preset = YeknomColorPreset.workbench,
}) {
  return MaterialApp(
    theme: brightness == Brightness.dark
        ? YeknomTheme.dark(preset: preset)
        : YeknomTheme.light(preset: preset),
    home: Scaffold(body: child),
  );
}

YeknomPalette _palette(Brightness brightness, [YeknomColorPreset? preset]) {
  return YeknomPalette.fromPreset(
    preset ?? YeknomColorPreset.workbench,
    brightness,
  );
}

BoxDecoration _navDecoration(WidgetTester tester, Finder item) {
  final container = tester.widget<AnimatedContainer>(
    find.descendant(of: item, matching: find.byType(AnimatedContainer)).first,
  );
  return container.decoration! as BoxDecoration;
}

BoxDecoration _navBar(WidgetTester tester, Finder item) {
  final bar = tester.widget<AnimatedContainer>(
    find.descendant(of: item, matching: find.byType(AnimatedContainer)).last,
  );
  return bar.decoration! as BoxDecoration;
}

void main() {
  test('new controls are exported from every matching entry point', () {
    expect(workbench.YeknomNavItem, YeknomNavItem);
    expect(workbench.YeknomNotice, YeknomNotice);
    expect(workbench.YeknomPresetSwatch, YeknomPresetSwatch);
    expect(app.YeknomPresetSwatch, YeknomPresetSwatch);
    expect(foundation.YeknomColorPreset.pine.label, '松林');
    expect(foundation.YeknomTypography.eyebrow, YeknomTypography.eyebrow);
  });

  group('YeknomColorPreset.label', () {
    test('names every preset in Chinese, uniquely', () {
      expect(
        {
          for (final preset in YeknomColorPreset.values)
            preset.name: preset.label,
        },
        {
          'workbench': '工作台',
          'graphite': '石墨',
          'obsidian': '黑曜',
          'midnight': '午夜',
          'sage': '护眼',
          'morandi': '莫兰迪',
          'pine': '松林',
          'frost': '雪境',
          'ink': '纸墨',
          'sunset': '晚霞',
          'matcha': '抹茶',
          'burgundy': '酒红',
          'volt': '电光',
          'seaSalt': '海盐',
        },
      );
    });

    test('stored names restore through asNameMap', () {
      final byName = YeknomColorPreset.values.asNameMap();
      expect(byName['seaSalt'], YeknomColorPreset.seaSalt);
      expect(
        byName['cobalt'] ?? YeknomColorPreset.workbench,
        YeknomColorPreset.workbench,
      );
    });
  });

  test('eyebrow is a small fixed-width label without a color', () {
    const style = YeknomTypography.eyebrow;
    expect(style.fontFamily, YeknomTypography.mono.fontFamily);
    expect(style.fontFamilyFallback, YeknomTypography.mono.fontFamilyFallback);
    expect(style.fontWeight, FontWeight.w700);
    expect(style.letterSpacing, greaterThan(0));
    expect(style.fontSize, lessThan(12));
    expect(style.color, isNull);
  });

  group('YeknomNavItem', () {
    for (final brightness in Brightness.values) {
      testWidgets('selected and idle states in ${brightness.name}', (
        tester,
      ) async {
        final palette = _palette(brightness);
        await tester.pumpWidget(
          _app(
            brightness: brightness,
            SizedBox(
              width: 220,
              child: Column(
                children: [
                  YeknomNavItem(
                    key: const ValueKey('selected'),
                    icon: Icons.inbox_outlined,
                    label: '全部',
                    selected: true,
                    trailing: const Text('42'),
                    onPressed: () {},
                  ),
                  YeknomNavItem(
                    key: const ValueKey('idle'),
                    icon: Icons.public,
                    label: '全局',
                    trailing: const Text('7'),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        );

        final selected = find.byKey(const ValueKey('selected'));
        final idle = find.byKey(const ValueKey('idle'));

        final selectedBox = _navDecoration(tester, selected);
        expect(selectedBox.color, palette.selected);
        expect((selectedBox.border! as Border).top.color.a, 0);
        expect(_navBar(tester, selected).color, palette.active);
        expect(
          tester
              .getSize(
                find
                    .descendant(
                      of: selected,
                      matching: find.byType(AnimatedContainer),
                    )
                    .last,
              )
              .width,
          3,
        );

        expect(_navDecoration(tester, idle).color!.a, 0);
        expect(_navBar(tester, idle).color!.a, 0);

        final icons = tester.widgetList<Icon>(
          find.descendant(of: selected, matching: find.byType(Icon)),
        );
        expect(icons.single.color, palette.active);
        expect(
          tester
              .widget<Icon>(
                find.descendant(of: idle, matching: find.byType(Icon)),
              )
              .color,
          palette.muted,
        );
        final count = tester.widget<RichText>(
          find.descendant(of: find.text('42'), matching: find.byType(RichText)),
        );
        expect(count.text.style?.color, palette.active);
      });
    }

    testWidgets('announces one selectable button per destination', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 220,
            child: Column(
              children: [
                YeknomNavItem(
                  icon: Icons.inbox_outlined,
                  label: '全部',
                  selected: true,
                  trailing: const Text('42'),
                  onPressed: () {},
                ),
                YeknomNavItem(
                  icon: Icons.public,
                  label: '全局',
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(YeknomNavItem).first),
        matchesSemantics(
          label: '全部\n42',
          isButton: true,
          hasSelectedState: true,
          isSelected: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      expect(
        tester.getSemantics(find.byType(YeknomNavItem).last),
        matchesSemantics(
          label: '全局',
          isButton: true,
          hasSelectedState: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('keyboard focus shows a ring and Enter activates', (
      tester,
    ) async {
      var taps = 0;
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      final palette = _palette(Brightness.light);
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 220,
            child: YeknomNavItem(
              icon: Icons.inbox_outlined,
              label: '全部',
              focusNode: focusNode,
              onPressed: () => taps += 1,
            ),
          ),
        ),
      );

      final item = find.byType(YeknomNavItem);
      expect((_navDecoration(tester, item).border! as Border).top.color.a, 0);

      focusNode.requestFocus();
      await tester.pumpAndSettle();
      expect(
        (_navDecoration(tester, item).border! as Border).top.color,
        palette.active,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(taps, 2);
    });

    testWidgets('disabled item ignores taps and focus', (tester) async {
      final semantics = tester.ensureSemantics();
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 220,
            child: YeknomNavItem(
              icon: Icons.lock_outline,
              label: '归档',
              focusNode: focusNode,
            ),
          ),
        ),
      );

      focusNode.requestFocus();
      await tester.pump();
      expect(focusNode.hasFocus, isFalse);
      expect(
        tester
            .widget<Opacity>(
              find.descendant(
                of: find.byType(YeknomNavItem),
                matching: find.byType(Opacity),
              ),
            )
            .opacity,
        lessThan(1),
      );
      expect(
        tester.getSemantics(find.byType(YeknomNavItem)),
        matchesSemantics(
          label: '归档',
          isButton: true,
          hasSelectedState: true,
          hasEnabledState: true,
        ),
      );
      semantics.dispose();
    });

    for (final brightness in Brightness.values) {
      testWidgets('compact shows only the icon in ${brightness.name}', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        final palette = _palette(brightness);
        var taps = 0;
        await tester.pumpWidget(
          _app(
            brightness: brightness,
            SizedBox(
              width: 52,
              child: YeknomNavItem(
                compact: true,
                icon: Icons.inbox_outlined,
                label: '全部技能',
                tooltip: '全部技能 · 42',
                selected: true,
                trailing: const Text('42'),
                onPressed: () => taps += 1,
              ),
            ),
          ),
        );

        expect(find.text('全部技能'), findsNothing);
        expect(find.text('42'), findsNothing);
        expect(find.byType(Tooltip), findsOneWidget);
        expect(
          tester.widget<Tooltip>(find.byType(Tooltip)).message,
          '全部技能 · 42',
        );
        final item = find.byType(YeknomNavItem);
        expect(_navDecoration(tester, item).color, palette.selected);
        expect(_navBar(tester, item).color, palette.active);
        expect(
          tester.getSemantics(find.bySemanticsLabel('全部技能')),
          matchesSemantics(
            label: '全部技能',
            isButton: true,
            hasSelectedState: true,
            isSelected: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );

        await tester.tap(item);
        expect(taps, 1);
        semantics.dispose();
      });
    }

    testWidgets('compact item fills a sidebar and keeps the bar clear', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 56,
              child: Column(
                children: [
                  YeknomNavItem(
                    compact: true,
                    selected: true,
                    icon: Icons.inbox_outlined,
                    label: '全部',
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      final item = find.byType(YeknomNavItem);
      expect(tester.getSize(item).width, 56);
      expect(tester.getSize(item).height, greaterThanOrEqualTo(42));
      final bar = tester.getRect(
        find
            .descendant(of: item, matching: find.byType(AnimatedContainer))
            .last,
      );
      final icon = tester.getRect(
        find.descendant(of: item, matching: find.byType(Icon)),
      );
      expect(bar.right, lessThan(icon.left));
    });

    testWidgets('long labels ellipsize and unbounded rows hug content', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          Column(
            children: [
              SizedBox(
                width: 120,
                child: YeknomNavItem(
                  icon: Icons.inbox_outlined,
                  label: '一个非常非常非常长的导航名称',
                  trailing: const Text('1024'),
                  onPressed: () {},
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    YeknomNavItem(
                      key: const ValueKey('hug'),
                      icon: Icons.inbox_outlined,
                      label: '总览',
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byKey(const ValueKey('hug'))).width,
        lessThan(120),
      );
    });
  });

  group('YeknomNotice', () {
    const icons = {
      YeknomTone.neutral: Icons.info_outline_rounded,
      YeknomTone.info: Icons.info_outline_rounded,
      YeknomTone.accent: Icons.auto_awesome_outlined,
      YeknomTone.success: Icons.check_circle_outline_rounded,
      YeknomTone.warning: Icons.warning_amber_rounded,
      YeknomTone.danger: Icons.error_outline_rounded,
    };

    for (final brightness in Brightness.values) {
      for (final tone in YeknomTone.values) {
        testWidgets('${tone.name} tone in ${brightness.name}', (tester) async {
          final palette = _palette(brightness);
          final color = tone.resolve(palette);
          await tester.pumpWidget(
            _app(
              brightness: brightness,
              YeknomNotice(tone: tone, message: '说明文字'),
            ),
          );

          final icon = tester.widget<Icon>(find.byType(Icon));
          expect(icon.icon, icons[tone]);
          expect(icon.color, color);

          final box =
              tester
                      .widget<Container>(
                        find
                            .descendant(
                              of: find.byType(YeknomNotice),
                              matching: find.byType(Container),
                            )
                            .first,
                      )
                      .decoration!
                  as BoxDecoration;
          expect(box.color!.a, 1, reason: 'tint is blended onto the surface');
          expect(
            (box.border! as Border).top.color,
            color.withValues(alpha: 0.32),
          );

          final text = tester.widget<Text>(find.text('说明文字'));
          expect(text.style?.color, palette.trace);
          // Message text stays readable on the tinted background.
          expect(_contrast(palette.trace, box.color!), greaterThanOrEqualTo(7));
        });
      }
    }

    testWidgets('message contrast holds on every preset tint', (tester) async {
      for (final preset in YeknomColorPreset.values) {
        for (final brightness in Brightness.values) {
          final palette = _palette(brightness, preset);
          for (final tone in YeknomTone.values) {
            final background = Color.alphaBlend(
              tone
                  .resolve(palette)
                  .withValues(alpha: palette.dark ? 0.1 : 0.07),
              palette.module,
            );
            expect(
              _contrast(palette.trace, background),
              greaterThanOrEqualTo(4.5),
              reason: '${preset.name} ${brightness.name} ${tone.name}',
            );
          }
        }
      }
    });

    testWidgets('title, custom icon and live region', (tester) async {
      final semantics = tester.ensureSemantics();
      final palette = _palette(Brightness.light);
      await tester.pumpWidget(
        _app(
          const YeknomNotice(
            tone: YeknomTone.warning,
            icon: Icons.sync_problem,
            title: '仓库有更新',
            message: '这份副本还是旧内容。',
            liveRegion: true,
          ),
        ),
      );

      expect(tester.widget<Icon>(find.byType(Icon)).icon, Icons.sync_problem);
      expect(find.text('仓库有更新'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('这份副本还是旧内容。')).style?.color,
        palette.muted,
      );
      // `isSemantics`/`flagsCollection` postdate the supported Flutter 3.32,
      // so check the configured node instead of the semantics flags.
      final notice = tester.widget<Semantics>(
        find
            .descendant(
              of: find.byType(YeknomNotice),
              matching: find.byType(Semantics),
            )
            .first,
      );
      expect(notice.properties.liveRegion, isTrue);
      expect(find.bySemanticsLabel(RegExp('这份副本')), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('action sits inline when wide and below text when narrow', (
      tester,
    ) async {
      Future<void> pumpAt(double width) {
        return tester.pumpWidget(
          _app(
            Center(
              child: SizedBox(
                width: width,
                child: YeknomNotice(
                  message: '有一条较长的说明文字，用来检查窄窗口下的换行。',
                  action: YeknomButton.outlined(
                    label: const Text('处理'),
                    onPressed: () {},
                  ),
                ),
              ),
            ),
          ),
        );
      }

      await pumpAt(560);
      final wideText = tester.getRect(find.textContaining('有一条'));
      final wideAction = tester.getRect(find.byType(YeknomButton));
      expect(wideAction.left, greaterThan(wideText.right));

      await pumpAt(220);
      expect(tester.takeException(), isNull);
      final narrowText = tester.getRect(find.textContaining('有一条'));
      final narrowAction = tester.getRect(find.byType(YeknomButton));
      expect(narrowAction.top, greaterThan(narrowText.bottom));
    });
  });

  group('YeknomPresetSwatch', () {
    for (final brightness in Brightness.values) {
      testWidgets('dots follow the theme brightness (${brightness.name})', (
        tester,
      ) async {
        for (final preset in YeknomColorPreset.values) {
          await tester.pumpWidget(
            _app(brightness: brightness, YeknomPresetSwatch(preset: preset)),
          );
          final expected = _palette(brightness, preset);
          expect(_dotColors(tester), [
            expected.active,
            expected.signal,
            expected.ack,
          ], reason: preset.name);
        }
      });
    }

    testWidgets('explicit brightness, size and semantics', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          const Row(
            children: [
              YeknomPresetSwatch(
                key: ValueKey('labelled'),
                preset: YeknomColorPreset.volt,
                brightness: Brightness.dark,
                size: 10,
                semanticLabel: '电光配色',
              ),
              YeknomPresetSwatch(
                key: ValueKey('decorative'),
                preset: YeknomColorPreset.volt,
              ),
            ],
          ),
        ),
      );

      final dark = _palette(Brightness.dark, YeknomColorPreset.volt);
      expect(_dotColors(tester, find.byKey(const ValueKey('labelled'))), [
        dark.active,
        dark.signal,
        dark.ack,
      ]);
      expect(
        tester.getSize(
          find
              .descendant(
                of: find.byKey(const ValueKey('labelled')),
                matching: find.byType(Container),
              )
              .first,
        ),
        const Size(10, 10),
      );
      expect(
        tester.getSemantics(find.byKey(const ValueKey('labelled'))),
        matchesSemantics(label: '电光配色'),
      );
      expect(
        tester.getSemantics(find.byKey(const ValueKey('decorative'))).label,
        isEmpty,
      );
      semantics.dispose();
    });
  });

  group('YeknomDialog.confirm', () {
    Future<Future<bool>> open(
      WidgetTester tester, {
      bool danger = false,
      String? cancelLabel = '取消',
      Brightness brightness = Brightness.light,
    }) async {
      late Future<bool> result;
      await tester.pumpWidget(
        _app(
          brightness: brightness,
          Builder(
            builder: (context) => TextButton(
              onPressed: () {
                result = YeknomDialog.confirm(
                  context,
                  title: '移除项目？',
                  message: '项目文件不会被删除。',
                  confirmLabel: '移除',
                  cancelLabel: cancelLabel,
                  danger: danger,
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return result;
    }

    for (final brightness in Brightness.values) {
      testWidgets('confirm and cancel complete with the answer '
          '(${brightness.name})', (tester) async {
        var result = await open(tester, brightness: brightness);
        expect(find.text('移除项目？'), findsOneWidget);
        expect(find.text('项目文件不会被删除。'), findsOneWidget);
        await tester.tap(find.text('移除'));
        await tester.pumpAndSettle();
        expect(await result, isTrue);

        result = await open(tester, brightness: brightness);
        await tester.tap(find.text('取消'));
        await tester.pumpAndSettle();
        expect(await result, isFalse);
      });
    }

    testWidgets('standard variant focuses the confirm action', (tester) async {
      final result = await open(tester);
      final dialog = tester.widget<YeknomDialog>(find.byType(YeknomDialog));
      expect(dialog.variant, YeknomDialogVariant.standard);
      expect(dialog.icon, isNull);
      final actions = tester
          .widgetList<YeknomDialogAction>(find.byType(YeknomDialogAction))
          .toList();
      expect(actions.map((action) => action.variant), [
        YeknomDialogActionVariant.secondary,
        YeknomDialogActionVariant.primary,
      ]);
      expect(actions.map((action) => action.autofocus), [false, true]);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(await result, isTrue);
    });

    testWidgets('danger variant focuses cancel so Enter keeps the data', (
      tester,
    ) async {
      final result = await open(tester, danger: true);
      final dialog = tester.widget<YeknomDialog>(find.byType(YeknomDialog));
      expect(dialog.variant, YeknomDialogVariant.danger);
      expect(dialog.icon, Icons.warning_amber_rounded);
      final actions = tester
          .widgetList<YeknomDialogAction>(find.byType(YeknomDialogAction))
          .toList();
      expect(actions.map((action) => action.variant), [
        YeknomDialogActionVariant.secondary,
        YeknomDialogActionVariant.danger,
      ]);
      expect(actions.map((action) => action.autofocus), [true, false]);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(await result, isFalse);
    });

    testWidgets('Escape and the barrier dismiss as false', (tester) async {
      var result = await open(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(await result, isFalse);

      result = await open(tester);
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(find.byType(YeknomDialog), findsNothing);
      expect(await result, isFalse);
    });

    testWidgets('cancel label falls back to Material localizations', (
      tester,
    ) async {
      await open(tester, cancelLabel: null);
      expect(find.text('Cancel'), findsOneWidget);
    });
  });

  group('YeknomIconFrame text', () {
    for (final brightness in Brightness.values) {
      testWidgets('shows initials in the frame color (${brightness.name})', (
        tester,
      ) async {
        final palette = _palette(brightness);
        await tester.pumpWidget(
          _app(
            brightness: brightness,
            Row(
              children: [
                const YeknomIconFrame(text: 'YK'),
                YeknomIconFrame(text: '构', color: palette.fault),
              ],
            ),
          ),
        );
        expect(find.byType(Icon), findsNothing);
        expect(
          tester.widget<Text>(find.text('YK')).style?.color,
          palette.active,
        );
        expect(tester.widget<Text>(find.text('构')).style?.color, palette.fault);
      });
    }

    testWidgets('semantic label replaces the text', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          const Row(
            children: [
              YeknomIconFrame(
                key: ValueKey('labelled'),
                text: 'YK',
                semanticLabel: 'Yeknom 项目',
              ),
              YeknomIconFrame(key: ValueKey('plain'), text: 'AB'),
            ],
          ),
        ),
      );
      expect(find.bySemanticsLabel('Yeknom 项目'), findsOneWidget);
      expect(find.bySemanticsLabel('YK'), findsNothing);
      expect(find.bySemanticsLabel('AB'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('text fits small frames at large text scales', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2.4)),
          child: _app(
            const YeknomIconFrame(text: 'WWW', size: 28, iconSize: 14),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final frame = tester.getRect(find.byType(YeknomIconFrame));
      final text = tester.getRect(find.text('WWW'));
      expect(
        frame.contains(text.topLeft) && frame.contains(text.bottomRight),
        isTrue,
      );
    });

    test('requires exactly one of icon and text', () {
      expect(
        () => YeknomIconFrame(icon: Icons.add, text: 'A'),
        throwsAssertionError,
      );
      expect(YeknomIconFrame.new, throwsAssertionError);
    });
  });
}

List<Color> _dotColors(WidgetTester tester, [Finder? within]) {
  return tester
      .widgetList<Container>(
        find.descendant(
          of: within ?? find.byType(YeknomPresetSwatch),
          matching: find.byType(Container),
        ),
      )
      .map((container) => (container.decoration! as BoxDecoration).color!)
      .toList();
}

double _contrast(Color foreground, Color background) {
  final composited = Color.alphaBlend(foreground, background);
  final a = composited.computeLuminance();
  final b = background.computeLuminance();
  return (a > b ? a + 0.05 : b + 0.05) / (a > b ? b + 0.05 : a + 0.05);
}
