import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yeknom_ui_kit/yeknom_ui_kit.dart';

Widget _app(Widget child, {ThemeData? theme}) {
  return MaterialApp(
    theme: theme ?? YeknomTheme.light(),
    home: Scaffold(
      body: Center(child: SizedBox(width: 360, child: child)),
    ),
  );
}

void main() {
  testWidgets('field names its control and keeps the hint visible', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    await tester.pumpWidget(
      _app(
        YeknomField(
          label: 'Name',
          required: true,
          semanticLabel: 'Name, required',
          helper: 'Shown in the build log.',
          child: YeknomTextField(
            focusNode: focusNode,
            decoration: const InputDecoration(hintText: 'Release plan'),
          ),
        ),
      ),
    );

    void expectNamedTextField() {
      final node = tester.getSemantics(find.byType(EditableText));
      expect(node.label, contains('Name, required'));
      // The replacement matcher is missing from the minimum Flutter version.
      // ignore: deprecated_member_use
      expect(node, containsSemantics(isTextField: true));
    }

    expect(find.text('Name *', findRichText: true), findsOneWidget);
    expect(find.text('Release plan'), findsOneWidget);
    expect(find.text('Shown in the build log.'), findsOneWidget);
    expectNamedTextField();

    focusNode.requestFocus();
    await tester.pumpAndSettle();
    expectNamedTextField();
    semantics.dispose();
  });

  testWidgets('typed text uses the hint size unless a style overrides it', (
    tester,
  ) async {
    double? inputSize() =>
        tester.widget<EditableText>(find.byType(EditableText)).style.fontSize;

    await tester.pumpWidget(_app(const YeknomTextField()));
    expect(inputSize(), 13);

    await tester.pumpWidget(
      _app(const YeknomTextField(style: TextStyle(fontSize: 18))),
    );
    expect(inputSize(), 18);
  });

  testWidgets('fields share one height with and without icons', (tester) async {
    await tester.pumpWidget(
      _app(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            YeknomTextField(decoration: InputDecoration(hintText: 'Plain')),
            YeknomSearchField(hintText: 'Search'),
          ],
        ),
      ),
    );

    expect(
      tester.getSize(find.byType(YeknomSearchField)).height,
      tester.getSize(find.byType(YeknomTextField).first).height,
    );
  });

  testWidgets('tile subtitles stay quieter than their titles', (tester) async {
    await tester.pumpWidget(
      _app(
        YeknomRadioGroup<int>(
          groupValue: 1,
          onChanged: (_) {},
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              YeknomCheckboxTile(
                value: true,
                onChanged: (_) {},
                title: const Text('Checkbox'),
                subtitle: const Text('Checkbox detail'),
              ),
              const YeknomRadioTile<int>(
                value: 1,
                title: Text('Radio'),
                subtitle: Text('Radio detail'),
              ),
              YeknomSwitchTile(
                value: true,
                onChanged: (_) {},
                title: const Text('Switch'),
                subtitle: const Text('Switch detail'),
              ),
              const YeknomSwitchTile(
                value: false,
                onChanged: null,
                title: Text('Disabled'),
                subtitle: Text('Disabled detail'),
              ),
            ],
          ),
        ),
      ),
    );

    Color? colorOf(String text) =>
        DefaultTextStyle.of(tester.element(find.text(text))).style.color;
    final palette = YeknomPalette.of(tester.element(find.text('Checkbox')));
    for (final name in ['Checkbox', 'Radio', 'Switch']) {
      expect(colorOf(name), palette.trace, reason: name);
      expect(colorOf('$name detail'), palette.muted, reason: name);
    }
    expect(colorOf('Disabled detail'), palette.faint);
  });

  testWidgets('checkbox corners stay clearly square', (tester) async {
    await tester.pumpWidget(
      _app(YeknomCheckbox(value: true, onChanged: (_) {})),
    );
    final shape =
        tester.widget<Checkbox>(find.byType(Checkbox)).shape!
            as RoundedRectangleBorder;
    final radius = (shape.borderRadius as BorderRadius).topLeft.x;
    expect(radius, lessThanOrEqualTo(Checkbox.width / 3));
  });

  testWidgets('switch track and thumb are distinct for every preset', (
    tester,
  ) async {
    for (final preset in YeknomColorPreset.values) {
      for (final brightness in Brightness.values) {
        await tester.pumpWidget(
          MaterialApp(
            key: ValueKey((preset, brightness)),
            theme: YeknomTheme.build(brightness, preset: preset),
            home: Scaffold(body: YeknomSwitch(value: true, onChanged: (_) {})),
          ),
        );
        final palette = YeknomPalette.of(
          tester.element(find.byType(YeknomSwitch)),
        );
        final decorations = tester
            .widgetList<AnimatedContainer>(
              find.descendant(
                of: find.byType(YeknomSwitch),
                matching: find.byType(AnimatedContainer),
              ),
            )
            .map((container) => container.decoration! as BoxDecoration)
            .toList();
        final reason = '${preset.name} ${brightness.name}';
        expect(decorations.first.color, palette.active, reason: reason);
        expect(
          _contrast(decorations.last.color!, decorations.first.color!),
          greaterThanOrEqualTo(3),
          reason: reason,
        );
        expect(
          _contrast(decorations.first.color!, palette.field),
          greaterThanOrEqualTo(3),
          reason: reason,
        );
      }
    }
  });

  testWidgets('danger buttons use the fault color and respect overrides', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            YeknomButton.filled(
              danger: true,
              onPressed: () {},
              label: const Text('Filled'),
            ),
            YeknomButton.outlined(
              danger: true,
              onPressed: () {},
              label: const Text('Outlined'),
            ),
            YeknomButton.text(
              danger: true,
              onPressed: () {},
              style: TextButton.styleFrom(foregroundColor: Colors.purple),
              label: const Text('Text'),
            ),
          ],
        ),
      ),
    );

    final palette = YeknomPalette.of(tester.element(find.text('Filled')));
    final filled = tester.widget<FilledButton>(find.byType(FilledButton));
    final outlined = tester.widget<OutlinedButton>(find.byType(OutlinedButton));
    final text = tester.widget<TextButton>(find.byType(TextButton));
    expect(filled.style!.backgroundColor!.resolve({}), palette.fault);
    expect(outlined.style!.foregroundColor!.resolve({}), palette.fault);
    expect(text.style!.foregroundColor!.resolve({}), Colors.purple);
  });

  testWidgets('buttons share one height on desktop and mobile', (tester) async {
    for (final platform in [TargetPlatform.macOS, TargetPlatform.android]) {
      await tester.pumpWidget(
        _app(
          theme: YeknomTheme.light().copyWith(
            platform: platform,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          Row(
            children: [
              YeknomButton.filled(onPressed: () {}, label: const Text('A')),
              YeknomButton.outlined(onPressed: () {}, label: const Text('B')),
              YeknomButton.text(onPressed: () {}, label: const Text('C')),
            ],
          ),
        ),
      );
      for (final type in [FilledButton, OutlinedButton, TextButton]) {
        expect(tester.getSize(find.byType(type)).height, 36, reason: '$type');
      }
    }
  });

  testWidgets('segments have equal sizes for the corner painter', (
    tester,
  ) async {
    for (final direction in Axis.values) {
      await tester.pumpWidget(
        _app(
          YeknomSegmentedTabs<int>(
            direction: direction,
            segments: const [
              ButtonSegment(value: 1, label: Text('A')),
              ButtonSegment(value: 2, label: Text('Much longer')),
              ButtonSegment(value: 3, label: Text('Mid')),
            ],
            selected: const {2},
            onSelectionChanged: (_) {},
          ),
        ),
      );
      final whole = tester.getSize(find.byType(SegmentedButton<int>));
      final horizontal = direction == Axis.horizontal;
      for (final element in find.byType(TextButton).evaluate()) {
        final size = element.size!;
        expect(
          horizontal ? size.width : size.height,
          moreOrLessEquals((horizontal ? whole.width : whole.height) / 3),
          reason: '$direction',
        );
      }
    }
  });
}

double _contrast(Color first, Color second) {
  final a = first.computeLuminance();
  final b = second.computeLuminance();
  return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);
}
