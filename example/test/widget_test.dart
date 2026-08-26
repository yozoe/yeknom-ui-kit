import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yeknom_ui_kit/yeknom_workbench.dart';
import 'package:yeknom_ui_kit_example/catalog_app.dart';

void main() {
  tearDown(YeknomToast.clear);

  testWidgets('desktop catalog navigates and switches theme', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(() {
      tester.binding.setSurfaceSize(null);
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    await tester.pumpWidget(const YeknomCatalogApp());
    await tester.pumpAndSettle();

    expect(find.text('把工作台视觉，\n变成可复用的系统'), findsOneWidget);
    expect(find.byType(YeknomTextField), findsOneWidget);
    final buildBranchField = tester.widget<YeknomTextField>(
      find.byType(YeknomTextField),
    );
    expect(buildBranchField.decoration?.labelText, '构建分支');
    expect(
      buildBranchField.decoration?.floatingLabelBehavior,
      FloatingLabelBehavior.never,
    );
    expect(find.byType(YeknomSegmentedTabs<String>), findsOneWidget);
    expect(find.byType(YeknomSegmentedTabs<ThemeMode>), findsOneWidget);
    expect(find.byType(YeknomButton), findsNWidgets(3));
    expect(
      find.byKey(const ValueKey('catalog_nav_components')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('experience_app')), findsNothing);
    expect(find.text('前端应用'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('catalog_nav_components')));
    await tester.pump();

    expect(find.text('Surface 与标题'), findsOneWidget);
    expect(find.text('基础信息'), findsOneWidget);
    expect(find.text('名称（必填）'), findsNWidgets(2));
    expect(find.text('Git 分支'), findsNothing);
    expect(find.text('目标平台'), findsNWidgets(2));
    final textFieldDecorations = tester
        .widgetList<YeknomTextField>(find.byType(YeknomTextField))
        .map((field) => field.decoration)
        .whereType<InputDecoration>();
    for (final label in ['名称（必填）', '名称']) {
      expect(
        textFieldDecorations.any(
          (decoration) =>
              decoration.labelText == label &&
              decoration.floatingLabelBehavior == FloatingLabelBehavior.never,
        ),
        isTrue,
      );
    }
    final platformDropdown = tester.widget<YeknomDropdown<String>>(
      find.byType(YeknomDropdown<String>),
    );
    expect(platformDropdown.decoration.labelText, '目标平台');
    expect(
      platformDropdown.decoration.floatingLabelBehavior,
      FloatingLabelBehavior.never,
    );
    expect(find.text('状态徽标'), findsOneWidget);
    expect(find.text('分段 Tab'), findsOneWidget);
    expect(find.text('Toast 通知'), findsOneWidget);
    expect(find.byType(YeknomSearchField), findsOneWidget);
    expect(find.byType(YeknomCheckboxTile), findsOneWidget);
    expect(find.byType(YeknomRadioGroup<String>), findsOneWidget);
    expect(find.byType(YeknomSkeleton), findsNWidgets(3));

    await tester.tap(find.byKey(const ValueKey('color_preset_selector')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final deepGraphitePreset = find.byKey(
      const ValueKey('color_preset_deepGraphite'),
    );
    await tester.ensureVisible(deepGraphitePreset);
    await tester.pump();
    await tester.tap(deepGraphitePreset.last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    var materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(
      materialApp.theme?.extension<YeknomPalette>()?.active,
      YeknomPalette.fromPreset(
        YeknomColorPreset.deepGraphite,
        Brightness.light,
      ).active,
    );

    final successToastButton = find.text('成功 Toast');
    await tester.ensureVisible(successToastButton);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(successToastButton);
    await tester.pump();
    expect(find.text('操作已成功完成'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('theme_mode_dark')));
    await tester.pump(const Duration(milliseconds: 300));

    materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.dark);
    expect(materialApp.darkTheme?.extension<YeknomPalette>()?.dark, isTrue);
    expect(
      materialApp.darkTheme?.extension<YeknomPalette>()?.active,
      YeknomPalette.fromPreset(
        YeknomColorPreset.deepGraphite,
        Brightness.dark,
      ).active,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('workbench desktop hides the app experience selector', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(() {
      tester.binding.setSurfaceSize(null);
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    await tester.pumpWidget(const YeknomCatalogApp());
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('workbench_desktop_shell')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('experience_workbench')), findsNothing);
    expect(find.byKey(const ValueKey('experience_app')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('minimum compact width keeps foundations in bounds', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 700));
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(() {
      tester.binding.setSurfaceSize(null);
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    await tester.pumpWidget(const YeknomCatalogApp());
    await tester.pumpAndSettle();

    final foundations = find.byKey(const ValueKey('catalog_nav_foundations'));
    await tester.ensureVisible(foundations);
    await tester.tap(foundations);
    await tester.pumpAndSettle();

    expect(find.text('间距比例'), findsOneWidget);
    expect(find.text('32 px'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('short desktop height keeps appearance controls scrollable', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1000, 360));
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(() {
      tester.binding.setSurfaceSize(null);
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    await tester.pumpWidget(const YeknomCatalogApp());
    await tester.pump();

    expect(
      find.byKey(const ValueKey('desktop_catalog_controls')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('color_preset_selector')),
      240,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('desktop_catalog_controls')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets('compact catalog fits enlarged text and previews an error', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(() {
      tester.binding.setSurfaceSize(null);
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    await tester.pumpWidget(const YeknomCatalogApp());
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('compact_catalog_navigation')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('catalog_nav_states')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Error'));
    await tester.pumpAndSettle();

    expect(find.text('无法载入构建记录'), findsOneWidget);
    expect(find.text('重新连接'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
