import 'package:flutter/material.dart';
import 'nobaro_theme.dart';

class NobaroTheme extends InheritedWidget {
  final NobaroThemeData data;

  /// Active UI language. Included here so a language change (which keeps
  /// the same theme) still rebuilds every screen that reads the theme —
  /// that is how the mobile app mirrors the desktop `lang` re-render.
  final String lang;

  const NobaroTheme({
    super.key,
    required this.data,
    this.lang = 'en',
    required super.child,
  });

  static NobaroThemeData of(BuildContext context) {
    final widget = context.dependOnInheritedWidgetOfExactType<NobaroTheme>();
    assert(widget != null, 'No NobaroTheme found in context');
    return widget!.data;
  }

  @override
  bool updateShouldNotify(NobaroTheme oldWidget) =>
      data.name != oldWidget.data.name || lang != oldWidget.lang;
}
