import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../core/constants/strings.dart';
import 'theme_definitions.dart';

/// Raw desktop ThemeConfig palette resolved for the active theme.
/// Screen code can use these exact hex values to match the desktop app 1:1.
class DesktopColors {
  final Color bg;
  final Color bgEdit;
  final Color bgHeader;
  final Color bgBtn;
  final Color bgBtnSel;
  final Color fg;
  final Color fgDim;
  final Color accent;
  final Color border;
  final Color selectBg;
  final Color selectFg;
  final String font;

  const DesktopColors({
    required this.bg,
    required this.bgEdit,
    required this.bgHeader,
    required this.bgBtn,
    required this.bgBtnSel,
    required this.fg,
    required this.fgDim,
    required this.accent,
    required this.border,
    required this.selectBg,
    required this.selectFg,
    required this.font,
  });

  static Color parseHex(String hex) {
    var h = hex.trim();
    if (h.startsWith('#')) h = h.substring(1);
    if (h.length == 6) h = 'FF$h';
    final v = int.tryParse(h, radix: 16);
    return Color(v ?? 0xFF000000);
  }

  static DesktopColors of(String themeName) {
    final key = ThemeDefinitions.normalizeThemeName(themeName);
    final m = ThemeDefinitions.configs[key] ?? ThemeDefinitions.configs['QBasic Classic']!;
    return DesktopColors(
      bg: parseHex(m['bg'] ?? '#0000AA'),
      bgEdit: parseHex(m['bg_edit'] ?? '#000088'),
      bgHeader: parseHex(m['bg_header'] ?? '#0000CC'),
      bgBtn: parseHex(m['bg_btn'] ?? '#000099'),
      bgBtnSel: parseHex(m['bg_btn_sel'] ?? '#000066'),
      fg: parseHex(m['fg'] ?? '#55FFFF'),
      fgDim: parseHex(m['fg_dim'] ?? '#0088AA'),
      accent: parseHex(m['accent'] ?? '#FFFF55'),
      border: parseHex(m['border'] ?? '#5555FF'),
      selectBg: parseHex(m['select_bg'] ?? '#5555FF'),
      selectFg: parseHex(m['select_fg'] ?? '#FFFFFF'),
      font: m['font'] ?? 'monospace',
    );
  }

  Color moodColor(String mood) {
    final v = AppConstants.moodColors[mood];
    return v == null ? fg : Color(v);
  }

  static Color mood(String mood) => Color(AppConstants.moodColors[mood] ?? 0xFFAAAAAA);

  static String moodLabel(String symbol) =>
      Strings.t(AppConstants.moodNameKeys[symbol] ?? 'mood_neutral');
}

const String kMono = 'JetBrainsMono';
