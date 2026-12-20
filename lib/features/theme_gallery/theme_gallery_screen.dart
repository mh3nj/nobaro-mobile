import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../design/desktop_colors.dart';
import '../../design/retro_modal.dart';
import '../../design/theme_definitions.dart';
import '../../design/theme_provider.dart';
import '../../core/constants.dart';
import '../../core/constants/strings.dart';
import '../../data/session_state.dart';

class ThemeGalleryScreen extends StatefulWidget {
  final Function(String)? onThemeChanged;
  const ThemeGalleryScreen({super.key, this.onThemeChanged});

  @override
  State<ThemeGalleryScreen> createState() => _ThemeGalleryScreenState();
}

class _ThemeGalleryScreenState extends State<ThemeGalleryScreen> {
  final SessionState _session = SessionState();
  final TextEditingController _search = TextEditingController();
  String _filter = 'all';
  String _current = 'QBasic Classic';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    await _session.initialize();
    if (mounted) {
      setState(() {
        _current = ThemeDefinitions.normalizeThemeName(_session.player.theme);
      });
    }
  }

  List<String> get _filtered {
    final search = _search.text.trim().toLowerCase();
    return AppConstants.themeNames.where((name) {
      final isRetro = ThemeDefinitions.isRetro(name);
      if (_filter == 'retro' && !isRetro) return false;
      if (_filter == 'dark' && !ThemeDefinitions.isDark(name)) return false;
      if (_filter == 'light' && !ThemeDefinitions.isLight(name)) return false;
      if (search.isNotEmpty && !name.toLowerCase().contains(search)) return false;
      return true;
    }).toList();
  }

  Future<void> _select(String name) async {
    final key = ThemeDefinitions.normalizeThemeName(name);
    widget.onThemeChanged?.call(key);
    if (_session.initialized) {
      _session.player.theme = key;
      await _session.playerRepo.save(_session.player);
      _session.notifyChanged();
    }
    if (mounted) setState(() => _current = key);
  }

  @override
  Widget build(BuildContext context) {
    final p = DesktopColors.of(NobaroTheme.of(context).name);
    final flipped = ThemeDefinitions.flipThemeVariant(_current);
    final filtered = _filtered;

    const filters = ['all', 'retro', 'dark', 'light'];

    return RetroModal(
      title: '${Strings.t('theme_gallery')} (${AppConstants.themeNames.length})',
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: p.bgHeader,
              border: Border(bottom: BorderSide(color: p.border)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final f in filters)
                      RetroButton(
                        label: Strings.t('theme_filter_$f').toUpperCase(),
                        active: _filter == f,
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        onTap: () => setState(() => _filter = f),
                      ),
                    if (flipped != _current)
                      RetroButton(
                        label: '⇄ ${Strings.t('flip_theme')}',
                        primary: true,
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        onTap: () => _select(flipped),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: RetroInput(
                        controller: _search,
                        placeholder: Strings.t('theme_search_ph'),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  Strings.t('theme_subtitle'),
                  style: TextStyle(fontFamily: kMono, fontSize: 9, color: p.fgDim),
                ),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(10),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 260,
                mainAxisExtent: 108,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: filtered.length,
              itemBuilder: (context, i) {
                final name = filtered[i];
                final cfg = ThemeDefinitions.configs[name]!;
                final active = name == _current;
                final isRetro = ThemeDefinitions.isRetro(name);
                final cBg = DesktopColors.parseHex(cfg['bg'] ?? '#000000');
                final cBgEdit = DesktopColors.parseHex(cfg['bg_edit'] ?? '#111111');
                final cFg = DesktopColors.parseHex(cfg['fg'] ?? '#FFFFFF');
                final cFgDim = DesktopColors.parseHex(cfg['fg_dim'] ?? '#888888');
                final cAccent = DesktopColors.parseHex(cfg['accent'] ?? '#FFFF00');
                final cBorder = DesktopColors.parseHex(cfg['border'] ?? '#444444');
                return GestureDetector(
                  onTap: () => _select(name),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: cBg,
                      border: Border.all(
                        color: active ? cAccent : cBorder,
                        width: active ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${active ? '► ' : ''}$name',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: kMono,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: cAccent,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              decoration: BoxDecoration(
                                border: Border.all(color: cBorder),
                              ),
                              child: Text(
                                isRetro ? 'QB' : 'mh3nj',
                                style: TextStyle(fontFamily: kMono, fontSize: 7, color: cFgDim),
                              ),
                            ),
                            const SizedBox(width: 4),
                            SvgPicture.asset(
                              'assets/logo.svg',
                              width: 13,
                              height: 13,
                              colorFilter: ColorFilter.mode(cAccent, BlendMode.srcIn),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                          decoration: BoxDecoration(
                            color: cBgEdit,
                            border: Border.all(color: cBorder),
                          ),
                          child: Text(
                            '10 PRINT "you matter"',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontFamily: kMono, fontSize: 8, color: cFg),
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            for (final c in [cBg, cBgEdit, cFg, cAccent, cBorder])
                              Expanded(
                                child: Container(
                                  height: 9,
                                  margin: const EdgeInsets.only(right: 3),
                                  color: c,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
