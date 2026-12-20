import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants.dart';
import '../../core/constants/strings.dart';
import '../../design/desktop_colors.dart';
import '../../design/retro_modal.dart';
import '../../design/theme_provider.dart';

/// Opens the NOBARO About window (desktop `AboutModal` in ToolModals.tsx).
/// Standalone modal reached from Help → About, independent of Settings.
Future<void> showNobaroAbout(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black54,
    builder: (_) => const _AboutDialog(),
  );
}

class _AboutDialog extends StatelessWidget {
  const _AboutDialog();

  Future<void> _openUrl(String url) async {
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {
      // Ignore — a missing browser must never crash the About window.
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = DesktopColors.of(NobaroTheme.of(context).name);
    final lang = Strings.lang;
    String t(String key) => Strings.t(key, lang);
    final maxH = MediaQuery.of(context).size.height * 0.86;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 540, maxHeight: maxH),
        child: Container(
          decoration: BoxDecoration(
            color: p.bg,
            border: Border.all(color: p.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Retro window title bar, matching RetroModal / desktop QbModal.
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
                        '${t('about')} - ${t('app_name')} v${AppConstants.appVersion}',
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
                      onTap: () => Navigator.of(context).maybePop(),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: p.bgBtn,
                          border: Border.all(color: p.border),
                        ),
                        child: Text(
                          '[X]',
                          style: TextStyle(fontFamily: kMono, fontSize: 11, color: p.fg),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SvgPicture.asset(
                        'assets/logo.svg',
                        width: 96,
                        height: 96,
                        colorFilter: ColorFilter.mode(p.fg, BlendMode.srcIn),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${t('app_name')} v${AppConstants.appVersion} - ${t('app_tagline')}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: kMono,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: p.accent,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        t('about_desc'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: kMono,
                          fontSize: 12,
                          height: 1.6,
                          color: p.fg,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: p.bgEdit,
                          border: Border.all(color: p.border),
                        ),
                        child: Text(
                          t('about_credit'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: kMono,
                            fontSize: 12,
                            height: 1.6,
                            color: p.fg,
                          ),
                        ),
                      ),
                      _divider(p),
                      _creditRow(
                        p,
                        t('dev_by'),
                        [
                          Text('Mohsen Jafari · ', style: _valueStyle(p)),
                          _link(p, 'mh3n.com', 'https://mh3n.com'),
                        ],
                      ),
                      _creditRow(
                        p,
                        t('sponsor_by'),
                        [_link(p, 'Dahgan (dahgan.com)', 'https://dahgan.com')],
                      ),
                      _creditRow(
                        p,
                        t('logo_by'),
                        [_link(p, 'Parsegan (parsegan.com)', 'https://parsegan.com')],
                      ),
                      _divider(p),
                      _section(p, t('about_latest'), [
                        _creditRow(p, t('about_desktop'), [
                          _link(p, 'github.com/mh3nj/nobaro', 'https://github.com/mh3nj/nobaro'),
                        ]),
                        _creditRow(p, t('about_mobile'), [
                          _link(p, 'github.com/mh3nj/nobaro-mobile', 'https://github.com/mh3nj/nobaro-mobile'),
                        ]),
                      ]),
                      _divider(p),
                      _section(p, t('about_report'), [
                        _creditRow(p, t('about_email'), [
                          _link(p, 'report@mh3n.com', 'mailto:report@mh3n.com'),
                        ]),
                        _creditRow(p, 'GitHub', [
                          _link(p, 'github.com/mh3nj/nobaro/issues', 'https://github.com/mh3nj/nobaro/issues'),
                        ]),
                      ]),
                      const SizedBox(height: 16),
                      Text(
                        '10 PRINT "you matter"\n20 GOTO 10',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: kMono,
                          fontSize: 12,
                          height: 1.4,
                          color: p.accent,
                        ),
                      ),
                      const SizedBox(height: 12),
                      RetroButton(
                        label: t('close'),
                        onTap: () => Navigator.of(context).maybePop(),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  TextStyle _valueStyle(DesktopColors p) =>
      TextStyle(fontFamily: kMono, fontSize: 12, color: p.fg);

  Widget _section(DesktopColors p, String title, List<Widget> rows) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: TextStyle(
            fontFamily: kMono,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: p.accent,
          ),
        ),
        const SizedBox(height: 4),
        ...rows,
      ],
    );
  }

  Widget _divider(DesktopColors p) => Container(
        height: 1,
        margin: const EdgeInsets.symmetric(vertical: 14),
        color: p.border,
      );

  Widget _creditRow(DesktopColors p, String label, List<Widget> value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 2,
        children: [
          Text(label, style: TextStyle(fontFamily: kMono, fontSize: 12, color: p.fgDim)),
          ...value,
        ],
      ),
    );
  }

  Widget _link(DesktopColors p, String text, String url) {
    return GestureDetector(
      onTap: () => _openUrl(url),
      behavior: HitTestBehavior.opaque,
      child: Text(
        text,
        style: TextStyle(
          fontFamily: kMono,
          fontSize: 12,
          color: p.accent,
          decoration: TextDecoration.underline,
          decorationColor: p.accent,
        ),
      ),
    );
  }
}
