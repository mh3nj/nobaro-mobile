import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../design/desktop_colors.dart';
import '../../design/pixel_pet_widgets.dart';
import '../../design/retro_modal.dart';
import '../../design/theme_definitions.dart';
import '../../design/theme_provider.dart';
import '../../core/constants/lang_options.dart';
import '../../core/constants/strings.dart';
import '../../core/models/note.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/sound_manager.dart';
import '../../data/session_state.dart';
import '../../router/app_router.dart';

class HotSyncScreen extends StatefulWidget {
  const HotSyncScreen({super.key});

  @override
  State<HotSyncScreen> createState() => _HotSyncScreenState();
}

class _HotSyncScreenState extends State<HotSyncScreen> {
  final SessionState _session = SessionState();
  bool _loading = true;
  List<Note> _notes = [];
  List<String> _syncLog = [
    'NOBARO HOTSYNC v1.1 READY',
    'PROTOCOL: CONFLICT-FREE ID MERGE (DESKTOP <-> FLUTTER MOBILE)',
  ];
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await _session.initialize();
    final notes = await _session.noteRepo.normalNotes();
    if (mounted) {
      setState(() {
        _notes = notes;
        _loading = false;
      });
    }
  }

  void _appendLog(String line) {
    if (mounted) setState(() => _syncLog = [..._syncLog, line]);
  }

  Future<void> _exportSyncPack() async {
    if (_busy) return;
    _busy = true;
    try {
      final pack = {
        'format': 'NOBARO_HOTSYNC_V1',
        'exported_at': DateTime.now().toUtc().toIso8601String(),
        'player': _session.player.toJson(),
        'notes': _notes.map((n) => n.toJson()).toList(),
        'achievements': _session.achievements.map((a) => a.toJson()).toList(),
        'letters': _session.letters.map((l) => l.toJson()).toList(),
        'templates': _session.templates.map((t) => t.toJson()).toList(),
      };
      final content = const JsonEncoder.withIndent('  ').convert(pack);
      final filename =
          'nobaro_hotsync_${DateHelper.formatDateISO(DateTime.now())}.nobaro-pack.json';
      await _session.noteRepo.writeExportFile(filename, content);
      SoundManager.playNotify();
      _appendLog(
        '> EXPORTED ${_notes.length} NOTES + ${_session.letters.length} LETTERS TO .nobaro-pack.json',
      );
    } finally {
      _busy = false;
    }
  }

  Future<void> _exportThemesBundle() async {
    if (_busy) return;
    _busy = true;
    try {
      final content = const JsonEncoder.withIndent('  ')
          .convert(ThemeDefinitions.configs);
      await _session.noteRepo.writeExportFile('nobaro_39_themes.json', content);
      SoundManager.playNotify();
      _appendLog(
        '> EXPORTED ALL ${ThemeDefinitions.configs.length} THEMES (FOR DESKTOP + FLUTTER MOBILE)',
      );
    } finally {
      _busy = false;
    }
  }

  Future<void> _handleImportPack() async {
    if (_busy) return;
    _busy = true;
    try {
      final result = await FilePicker.platform.pickFiles(
        withData: true,
        type: FileType.custom,
        allowedExtensions: const ['json'],
      );
      if (result == null || result.files.isEmpty) return;
      final f = result.files.single;
      try {
        String text;
        if (f.bytes != null) {
          text = utf8.decode(f.bytes!, allowMalformed: true);
        } else if (f.path != null) {
          text = await File(f.path!).readAsString();
        } else {
          throw const FormatException('no data');
        }
        final parsed = jsonDecode(text);
        if (parsed is! Map) throw const FormatException('not an object');
        final map = Map<String, dynamic>.from(parsed);
        final incNotes = map['notes'] is List ? map['notes'] as List : const [];
        final incLetters = map['letters'] is List ? map['letters'] as List : const [];
        final incTemplates = map['templates'] is List ? map['templates'] as List : const [];
        final added = await _session.mergeSyncPack(incNotes, incLetters, incTemplates);
        SoundManager.playNotify();
        _appendLog(
          '> MERGED ${f.name}: +$added NEW ITEMS IMPORTED (RECONCILED XP & STREAKS)',
        );
        await _load();
      } catch (_) {
        _appendLog('> ERROR: INVALID .nobaro-pack.json FILE');
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> _setLanguage(LangOption opt) async {
    await _session.updatePlayer((pl) {
      pl.uiLanguage = opt.code;
      pl.defaultRtl = opt.rtl;
    });
  }

  void _openPetStudio() {
    Navigator.of(context).pushNamed(AppRouter.pixelPet).then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = DesktopColors.of(NobaroTheme.of(context).name);
    final title = Strings.t('hotsync_title');
    if (_loading) {
      return RetroModal(title: title, child: const RetroLoading());
    }
    final player = _session.player;
    final lang = player.uiLanguage;
    final recent = _notes.reversed.take(4).toList();

    return RetroModal(
      title: title,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '[ ${Strings.t('hotsync_heading')} ]',
              style: TextStyle(
                fontFamily: kMono,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: p.accent,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              Strings.t('hotsync_desc'),
              style: TextStyle(fontFamily: kMono, fontSize: 11, height: 1.4, color: p.fgDim),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                RetroButton(
                  label: Strings.t('hotsync_export'),
                  primary: true,
                  onTap: _busy ? null : _exportSyncPack,
                ),
                RetroButton(
                  label: Strings.t('hotsync_merge'),
                  onTap: _busy ? null : _handleImportPack,
                ),
                RetroButton(
                  label: Strings.t('hotsync_themes'),
                  onTap: _busy ? null : _exportThemesBundle,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              constraints: const BoxConstraints(minHeight: 140),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: p.bgEdit,
                border: Border.all(color: p.border),
              ),
              child: Text(
                _syncLog.join('\n'),
                textDirection: TextDirection.ltr,
                style: TextStyle(fontFamily: kMono, fontSize: 10, height: 1.4, color: p.fg),
              ),
            ),
            const SizedBox(height: 16),
            // Live Mobile Companion Preview
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: p.bgEdit,
                border: Border.all(color: p.border, width: 2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.only(bottom: 5),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: p.border)),
                    ),
                    child: Row(
                      children: [
                        SvgPicture.asset(
                          'assets/logo.svg',
                          width: 14,
                          height: 14,
                          colorFilter: ColorFilter.mode(p.accent, BlendMode.srcIn),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          Strings.t('mobile_title'),
                          style: TextStyle(
                            fontFamily: kMono,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: p.accent,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${player.currentStreak}d🔥',
                          style: TextStyle(fontFamily: kMono, fontSize: 10, color: p.fgDim),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      for (final opt in LangOptions.all)
                        GestureDetector(
                          onTap: () => _setLanguage(opt),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: lang == opt.code ? p.bgBtnSel : p.bg,
                              border: Border.all(
                                color: lang == opt.code ? p.accent : p.border,
                              ),
                            ),
                            child: Text(
                              opt.short,
                              style: TextStyle(
                                fontFamily: kMono,
                                fontSize: 9,
                                color: lang == opt.code ? p.accent : p.fgDim,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    decoration: BoxDecoration(
                      color: p.bg,
                      border: Border.all(color: p.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: RichText(
                            overflow: TextOverflow.ellipsis,
                            text: TextSpan(
                              style: TextStyle(fontFamily: kMono, fontSize: 10, color: p.fg),
                              children: [
                                TextSpan(text: '${Strings.t('mobile_theme_label')} '),
                                TextSpan(
                                  text: player.theme,
                                  style: TextStyle(fontWeight: FontWeight.bold, color: p.accent),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: _openPetStudio,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: player.petEnabled ? p.bgBtnSel : p.bgBtn,
                              border: Border.all(color: p.border),
                            ),
                            child: Text(
                              player.petEnabled ? Strings.t('pet_on') : Strings.t('pet_off'),
                              style: TextStyle(
                                fontFamily: kMono,
                                fontSize: 9,
                                color: player.petEnabled ? p.accent : p.fgDim,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (recent.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        Strings.t('mobile_empty'),
                        textAlign: TextAlign.center,
                        style: TextStyle(fontFamily: kMono, fontSize: 10, color: p.fgDim),
                      ),
                    )
                  else
                    Column(
                      children: [
                        for (final n in recent)
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                            decoration: BoxDecoration(
                              color: p.bgBtn,
                              border: Border.all(color: p.border),
                            ),
                            child: Text(
                              '${DateHelper.friendlyDate(n.date, usePahlavi: player.usePahlavi)} ${n.mood} '
                              '${n.content.length > 18 ? n.content.substring(0, 18) : n.content}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: kMono,
                                fontSize: 10,
                                color: DesktopColors.mood(n.mood),
                              ),
                            ),
                          ),
                      ],
                    ),
                  const SizedBox(height: 8),
                  if (player.petEnabled) ...[
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: p.border),
                      ),
                      child: PixelPetRoamer(
                        petType: player.petType,
                        petSize: player.petSize > 3 ? 3 : player.petSize,
                        petSpeed: player.petSpeed,
                        compact: true,
                        onOpenStudio: _openPetStudio,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  RetroButton(
                    label: Strings.t('mobile_quick_note'),
                    primary: true,
                    expand: true,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    onTap: () {
                      Navigator.of(context)
                          .pushReplacementNamed(AppRouter.editor);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
