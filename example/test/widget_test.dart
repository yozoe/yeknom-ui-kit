import 'dart:ui';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yeknom_ui_kit/yeknom_workbench.dart';
import 'package:yeknom_ui_kit_example/catalog/catalog_widgets.dart';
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

    expect(find.text('发布工作台'), findsOneWidget);
    expect(find.byType(YeknomTextField), findsOneWidget);
    expect(find.byType(YeknomSegmentedTabs<String>), findsOneWidget);
    expect(find.byType(YeknomSegmentedTabs<ThemeMode>), findsOneWidget);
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
    for (final label in ['名称', '目标平台', '搜索', '版本号', '工作区']) {
      expect(
        tester
            .widgetList<YeknomField>(find.byType(YeknomField))
            .where((field) => field.label == label),
        hasLength(1),
      );
    }
    expect(find.text('例如：发布计划'), findsOneWidget);
    expect(find.text('请使用三段式版本号，例如 1.4.0'), findsOneWidget);
    expect(find.text('状态徽标'), findsOneWidget);
    expect(find.text('分段 Tab'), findsOneWidget);
    expect(find.text('Toast 通知'), findsOneWidget);
    expect(find.byType(YeknomSearchField), findsOneWidget);
    expect(find.byType(YeknomCheckboxTile), findsNWidgets(3));
    expect(find.byType(YeknomRadioGroup<String>), findsOneWidget);
    expect(find.byType(YeknomSkeleton), findsNWidgets(3));

    await tester.tap(find.byKey(const ValueKey('color_preset_selector')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final seaSaltPreset = find.byKey(const ValueKey('color_preset_seaSalt'));
    await tester.ensureVisible(seaSaltPreset);
    await tester.pump();
    await tester.tap(seaSaltPreset.last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    var materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(
      materialApp.theme?.extension<YeknomPalette>()?.active,
      YeknomPalette.fromPreset(
        YeknomColorPreset.seaSalt,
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
        YeknomColorPreset.seaSalt,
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
    final error = find.text('错误');
    await tester.ensureVisible(error);
    await tester.tap(error);
    await tester.pumpAndSettle();

    expect(find.text('构建没有完成'), findsOneWidget);
    expect(find.text('重新构建'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('components filter by category', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const YeknomCatalogApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('catalog_nav_components')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('按钮'), findsOneWidget);
    expect(find.text('输入控件'), findsOneWidget);

    await tester.tap(find.text('表单').first);
    await tester.pump();

    expect(find.text('按钮'), findsNothing);
    expect(find.text('输入控件'), findsOneWidget);

    final version = find.widgetWithText(YeknomTextField, '1.4');
    await tester.ensureVisible(version);
    await tester.enterText(version, '1.4.0');
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('请使用三段式版本号，例如 1.4.0'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('components fit the minimum width with enlarged text', (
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
    final components = find.byKey(const ValueKey('catalog_nav_components'));
    await tester.ensureVisible(components);
    await tester.tap(components);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('加载与骨架'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('color tokens copy their value', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpWidget(const YeknomCatalogApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('catalog_nav_foundations')));
    await tester.pumpAndSettle();

    final palette = YeknomPalette.of(tester.element(find.text('语义色板')));
    final rgb = (palette.active.toARGB32() & 0xFFFFFF)
        .toRadixString(16)
        .padLeft(6, '0')
        .toUpperCase();
    await tester.tap(find.text('active'));
    await tester.pump();

    expect(copied, '#$rgb');
    expect(find.text('已复制 active：#$rgb'), findsOneWidget);
  });

  testWidgets('hovering the page scrollbar does not throw', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const YeknomCatalogApp());
    await tester.pumpAndSettle();

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: const Offset(900, 300));
    await tester.sendEventToBinding(
      const PointerScrollEvent(
        position: Offset(900, 300),
        scrollDelta: Offset(0, 80),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    for (var x = 1260.0; x < 1280; x += 2) {
      await mouse.moveTo(Offset(x, 150));
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('overview sample validates and completes a build', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const YeknomCatalogApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(YeknomTextField), ' ');
    await tester.tap(find.text('开始构建'));
    await tester.pumpAndSettle();
    expect(find.text('请填写要构建的分支'), findsOneWidget);
    expect(find.text('构建中'), findsNothing);

    await tester.enterText(find.byType(YeknomTextField), 'hotfix/login');
    await tester.pumpAndSettle();
    expect(find.text('请填写要构建的分支'), findsNothing);
    await tester.tap(find.text('开始构建'));
    await tester.pump();
    expect(find.text('hotfix/login  #483', findRichText: true), findsOneWidget);
    expect(find.text('构建中'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    expect(find.text('构建中'), findsNothing);
    expect(find.text('#483 构建完成'), findsOneWidget);
    expect(find.text('开始构建'), findsOneWidget);
  });

  testWidgets('leaving the overview cancels its sample build', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const YeknomCatalogApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('开始构建'));
    await tester.pump();

    final link = find.byKey(const ValueKey('overview_link_foundations'));
    await tester.ensureVisible(link);
    await tester.tap(link);
    await tester.pumpAndSettle();
    expect(find.text('语义色板'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    expect(find.text('#483 构建完成'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('page headers stay in place across sections', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const YeknomCatalogApp());
    await tester.pumpAndSettle();
    final header = find.byType(CatalogPageHeader);
    final top = tester.getTopLeft(header).dy;

    for (final section in ['foundations', 'states', 'overview']) {
      await tester.tap(find.byKey(ValueKey('catalog_nav_$section')));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(header).dy, top, reason: section);
    }
  });

  testWidgets('state sample runs to success and holds a chosen state', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const YeknomCatalogApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('catalog_nav_states')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('开始构建'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('正在构建 1.4.0'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('1.4.0 构建完成'), findsOneWidget);
    expect(find.text('复制下载链接'), findsOneWidget);

    await tester.tap(find.text('错误'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('重新构建'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('空'));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('还没有构建记录'), findsOneWidget);
  });

  testWidgets('overview and states fit the minimum width', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 700));
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(() {
      tester.binding.setSurfaceSize(null);
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });
    await tester.pumpWidget(const YeknomCatalogApp());
    await tester.pumpAndSettle();
    expect(find.text('最近构建'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final states = find.byKey(const ValueKey('catalog_nav_states'));
    await tester.ensureVisible(states);
    await tester.tap(states);
    await tester.pumpAndSettle();
    for (final label in ['加载', '错误', '成功']) {
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull, reason: label);
    }
  });
}
