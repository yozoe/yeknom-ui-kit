import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yeknom_ui_kit/yeknom_ui_kit.dart';

Widget _app(Widget child) {
  return MaterialApp(
    theme: YeknomTheme.light(),
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('unselected selection outlines meet contrast requirements', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(brightness),
          theme: YeknomTheme.build(brightness),
          home: Scaffold(body: YeknomCheckbox(value: false, onChanged: (_) {})),
        ),
      );

      final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
      final side = checkbox.side! as WidgetStateBorderSide;
      final outline = side.resolve(const <WidgetState>{})!;
      final palette = YeknomPalette.of(
        tester.element(find.byType(YeknomCheckbox)),
      );

      expect(
        _contrast(
          Color.alphaBlend(outline.color, palette.field),
          palette.field,
        ),
        greaterThanOrEqualTo(3),
        reason: '${brightness.name} unselected outline',
      );
    }
  });

  testWidgets('checkboxes update from direct and tile interactions', (
    tester,
  ) async {
    var directValue = false;
    var tileValue = false;

    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) => Column(
            children: [
              YeknomCheckbox(
                value: directValue,
                semanticLabel: 'Include diagnostics',
                onChanged: (value) => setState(() => directValue = value!),
              ),
              YeknomCheckboxTile(
                value: tileValue,
                title: const Text('Include manifest'),
                subtitle: const Text('Adds a build manifest to the output.'),
                onChanged: (value) => setState(() => tileValue = value!),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.byType(YeknomCheckbox));
    await tester.tap(find.text('Include manifest'));
    await tester.pump();

    expect(directValue, isTrue);
    expect(tileValue, isTrue);
    expect(find.byType(Checkbox), findsNWidgets(2));
  });

  testWidgets('radio groups select direct radios and full-width options', (
    tester,
  ) async {
    var directSelection = 'team';
    var tileSelection = 'internal';

    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) => Column(
            children: [
              YeknomRadioGroup<String>(
                groupValue: directSelection,
                onChanged: (value) => setState(() => directSelection = value!),
                child: const Row(
                  children: [
                    YeknomRadio(value: 'team', semanticLabel: 'Team scope'),
                    YeknomRadio(value: 'public', semanticLabel: 'Public scope'),
                  ],
                ),
              ),
              YeknomRadioGroup<String>(
                groupValue: tileSelection,
                onChanged: (value) => setState(() => tileSelection = value!),
                child: const Column(
                  children: [
                    YeknomRadioTile(
                      value: 'internal',
                      title: Text('Internal release'),
                    ),
                    YeknomRadioTile(
                      value: 'external',
                      title: Text('External release'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.bySemanticsLabel('Public scope'));
    await tester.tap(find.text('External release'));
    await tester.pump();

    expect(directSelection, 'public');
    expect(tileSelection, 'external');
    expect(find.byType(Radio<String>), findsNWidgets(4));
  });

  testWidgets('radio controls remain disabled when their option is disabled', (
    tester,
  ) async {
    var selection = 'enabled';

    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) => YeknomRadioGroup<String>(
            groupValue: selection,
            onChanged: (value) => setState(() => selection = value!),
            child: const Column(
              children: [
                YeknomRadio(value: 'enabled', semanticLabel: 'Enabled option'),
                YeknomRadio(
                  value: 'disabled',
                  enabled: false,
                  semanticLabel: 'Disabled option',
                ),
                YeknomRadioTile(
                  value: 'disabled-tile',
                  enabled: false,
                  title: Text('Disabled tile option'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.bySemanticsLabel('Disabled option'));
    await tester.tap(find.text('Disabled tile option'));
    await tester.pump();

    expect(selection, 'enabled');
  });
}

double _contrast(Color first, Color second) {
  final firstLuminance = first.computeLuminance();
  final secondLuminance = second.computeLuminance();
  final lighter = firstLuminance > secondLuminance
      ? firstLuminance
      : secondLuminance;
  final darker = firstLuminance > secondLuminance
      ? secondLuminance
      : firstLuminance;
  return (lighter + 0.05) / (darker + 0.05);
}
