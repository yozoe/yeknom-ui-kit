import 'package:flutter/material.dart';
import 'package:yeknom_ui_kit/yeknom_workbench.dart';

import 'catalog/catalog_home.dart';
import 'catalog/catalog_section.dart';

class YeknomCatalogApp extends StatefulWidget {
  const YeknomCatalogApp({super.key});

  @override
  State<YeknomCatalogApp> createState() => _YeknomCatalogAppState();
}

class _YeknomCatalogAppState extends State<YeknomCatalogApp> {
  ThemeMode _themeMode = ThemeMode.system;
  YeknomColorPreset _colorPreset = YeknomColorPreset.workbench;
  CatalogSection _catalogSection = CatalogSection.overview;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: YeknomToast.navigatorKey,
      title: 'Yeknom UI Kit',
      debugShowCheckedModeBanner: false,
      theme: YeknomWorkbenchTheme.light(preset: _colorPreset),
      darkTheme: YeknomWorkbenchTheme.dark(preset: _colorPreset),
      themeMode: _themeMode,
      home: CatalogHome(
        selected: _catalogSection,
        themeMode: _themeMode,
        colorPreset: _colorPreset,
        onSectionChanged: (section) {
          setState(() {
            _catalogSection = section;
          });
        },
        onThemeModeChanged: _setThemeMode,
        onColorPresetChanged: _setColorPreset,
      ),
    );
  }

  void _setThemeMode(ThemeMode mode) {
    setState(() {
      _themeMode = mode;
    });
  }

  void _setColorPreset(YeknomColorPreset preset) {
    setState(() {
      _colorPreset = preset;
    });
  }
}
