import 'package:flutter/material.dart';
import '../design/theme_provider.dart';
import 'desktop_colors.dart';

/// Full-screen mobile rendition of the desktop QbModal look:
/// bordered window, header bar with accent title and [X] close button.
class RetroModal extends StatelessWidget {
  final String title;
  final Widget child;
  final VoidCallback? onClose;
  final bool safeArea;

  const RetroModal({
    super.key,
    required this.title,
    required this.child,
    this.onClose,
    this.safeArea = true,
  });

  @override
  Widget build(BuildContext context) {
    final p = DesktopColors.of(NobaroTheme.of(context).name);
    final content = Container(
      margin: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: p.bg,
        border: Border.all(color: p.border),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: p.bgHeader,
              border: Border(bottom: BorderSide(color: p.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: kMono,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.4,
                      color: p.accent,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: onClose ?? () => Navigator.of(context).maybePop(),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: p.bgBtn,
                      border: Border.all(color: p.border),
                    ),
                    child: Text(
                      '[X]',
                      style: TextStyle(
                        fontFamily: kMono,
                        fontSize: 11,
                        color: p.fg,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
    return Scaffold(
      backgroundColor: p.bg,
      body: safeArea ? SafeArea(child: content) : content,
    );
  }
}

class RetroLoading extends StatelessWidget {
  const RetroLoading({super.key});

  @override
  Widget build(BuildContext context) {
    final p = DesktopColors.of(NobaroTheme.of(context).name);
    return Center(
      child: Text(
        'LOADING...',
        style: TextStyle(fontFamily: kMono, fontSize: 12, color: p.accent),
      ),
    );
  }
}

class RetroButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool primary;
  final bool active;
  final Color? textColor;
  final Color? borderColor;
  final Color? background;
  final EdgeInsetsGeometry padding;
  final bool expand;

  const RetroButton({
    super.key,
    required this.label,
    required this.onTap,
    this.primary = false,
    this.active = false,
    this.textColor,
    this.borderColor,
    this.background,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = DesktopColors.of(NobaroTheme.of(context).name);
    final bool isPrimary = primary || active;
    final bool disabled = onTap == null;
    final c = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: background ?? (isPrimary ? p.bgBtnSel : p.bgBtn),
        border: Border.all(
          color: borderColor ?? (isPrimary ? p.accent : p.border),
        ),
      ),
      alignment: expand ? Alignment.center : null,
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: kMono,
          fontSize: 11,
          fontWeight: isPrimary ? FontWeight.bold : FontWeight.normal,
          color: textColor ?? (isPrimary ? p.accent : p.fg),
        ),
      ),
    );
    return Opacity(
      opacity: disabled ? 0.4 : 1,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: c,
      ),
    );
  }
}

class RetroInput extends StatelessWidget {
  final TextEditingController? controller;
  final String? placeholder;
  final bool obscureText;
  final TextInputType? keyboardType;
  final int? maxLines;
  final int? minLines;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  final double? width;
  final TextStyle? style;

  const RetroInput({
    super.key,
    this.controller,
    this.placeholder,
    this.obscureText = false,
    this.keyboardType,
    this.maxLines = 1,
    this.minLines,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.width,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final p = DesktopColors.of(NobaroTheme.of(context).name);
    final field = TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      maxLines: obscureText ? 1 : maxLines,
      minLines: minLines,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      autofocus: autofocus,
      cursorColor: p.accent,
      style: style ??
          TextStyle(
            fontFamily: kMono,
            fontSize: 12,
            color: p.fg,
          ),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: p.bgEdit,
        hintText: placeholder,
        hintStyle: TextStyle(
          fontFamily: kMono,
          fontSize: 12,
          color: p.fgDim.withValues(alpha: 0.85),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: p.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: p.accent),
        ),
        border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
      ),
    );
    if (width != null) return SizedBox(width: width, child: field);
    return field;
  }
}

class RetroBracketHeader extends StatelessWidget {
  final String text;
  final double fontSize;

  const RetroBracketHeader(this.text, {super.key, this.fontSize = 12});

  @override
  Widget build(BuildContext context) {
    final p = DesktopColors.of(NobaroTheme.of(context).name);
    return Text(
      '[ $text ]',
      style: TextStyle(
        fontFamily: kMono,
        fontSize: fontSize,
        fontWeight: FontWeight.bold,
        color: p.accent,
      ),
    );
  }
}

class RetroCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;
  final Color? labelColor;

  const RetroCheckbox({
    super.key,
    required this.value,
    this.onChanged,
    this.label,
    this.labelColor,
  });

  @override
  Widget build(BuildContext context) {
    final p = DesktopColors.of(NobaroTheme.of(context).name);
    final box = GestureDetector(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 16,
        height: 16,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: p.bgEdit,
          border: Border.all(color: p.border),
        ),
        child: value
            ? Text(
                '✓',
                style: TextStyle(
                  fontFamily: kMono,
                  fontSize: 11,
                  height: 1,
                  color: p.accent,
                  fontWeight: FontWeight.bold,
                ),
              )
            : null,
      ),
    );
    if (label == null) return box;
    return GestureDetector(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          box,
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label!,
              style: TextStyle(
                fontFamily: kMono,
                fontSize: 12,
                color: labelColor ?? p.accent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
