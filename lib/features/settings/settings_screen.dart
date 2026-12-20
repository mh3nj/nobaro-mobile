import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../../core/constants/lang_options.dart';
import '../../core/constants/pixel_pets.dart';
import '../../core/constants/strings.dart';
import '../../core/models/note.dart';
import '../../core/utils/crypto_utils.dart';
import '../../core/utils/id_generator.dart';
import '../../core/utils/sound_manager.dart';
import '../../core/utils/word_counter.dart';
import '../../data/session_state.dart';
import '../../design/desktop_colors.dart';
import '../../design/nobaro_theme.dart';
import '../../design/retro_modal.dart';
import '../../design/theme_definitions.dart';
import '../../design/theme_provider.dart';

/// Mobile rendition of the desktop SettingsModal (ToolModals.tsx).
/// Settings only — achievements live in Stats & Achievements and About is
/// its own window (Help → About). Desktop-only tray/autostart toggles are
/// intentionally omitted (not applicable on Android).
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _PickItem {
  final String value;
  final String label;
  final Widget? trailing;
  const _PickItem(this.value, this.label, {this.trailing});
}

class _SettingsScreenState extends State<SettingsScreen> {
  final SessionState _session = SessionState();
  bool _loading = true;

  // ---- desktop SettingsModal state (mirrors every useState there) ----
  String _selectedTheme = 'QBasic Classic';
  String _uiLang = 'en';
  bool _defaultRtl = false;
  final TextEditingController _autoSaveCtrl = TextEditingController();
  final TextEditingController _wordGoalCtrl = TextEditingController();
  bool _showQuote = true;
  bool _showLastYear = true;
  bool _soundEnabled = true;
  bool _crtScanlines = false;
  bool _keystrokeBeeps = false;
  bool _usePahlavi = false;
  bool _petEnabled = true;
  String _petType = 'cat';
  double _petSize = 2;
  double _petSpeed = 2;

  final TextEditingController _pwInput = TextEditingController();
  final TextEditingController _pwConfirm = TextEditingController();
  String _pwStatus = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _autoSaveCtrl.dispose();
    _wordGoalCtrl.dispose();
    _pwInput.dispose();
    _pwConfirm.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    await _session.initialize();
    final player = _session.player;
    _selectedTheme = ThemeDefinitions.normalizeThemeName(player.theme);
    if (!ThemeDefinitions.all.containsKey(_selectedTheme)) {
      _selectedTheme = 'QBasic Classic';
    }
    _uiLang = Strings.supported.contains(player.uiLanguage) ? player.uiLanguage : 'en';
    _defaultRtl = player.defaultRtl;
    _autoSaveCtrl.text = '${player.autoSaveSecs}';
    _wordGoalCtrl.text = '${player.dailyWordGoal}';
    _showQuote = player.showDailyQuote;
    _showLastYear = player.showLastYear;
    _soundEnabled = player.soundEnabled;
    _crtScanlines = player.crtScanlines;
    _keystrokeBeeps = player.keystrokeBeeps;
    _usePahlavi = player.usePahlavi;
    _petEnabled = player.petEnabled;
    _petType = PixelPets.ids.contains(player.petType) ? player.petType : 'cat';
    _petSize = player.petSize.clamp(1, 5).toDouble();
    _petSpeed = player.petSpeed.clamp(0, 5).toDouble();
    if (mounted) setState(() => _loading = false);
  }

  /// Translates with the *selected* language (not the saved one) so the
  /// settings window previews a language the moment it is picked, exactly
  /// like the desktop modal's `activeLang`.
  String _t(String key) => Strings.t(key, _uiLang);

  NobaroThemeData get _previewTheme =>
      ThemeDefinitions.all[_selectedTheme] ?? ThemeDefinitions.all['QBasic Classic']!;

  // ------------------------------------------------------------------
  //  Actions
  // ------------------------------------------------------------------

  Future<void> _handleSetPassword() async {
    final input = _pwInput.text;
    if (input.isEmpty) {
      await _session.updatePlayer((p) {
        p.hasPassword = false;
        p.passwordHash = 0;
      });
      if (mounted) setState(() => _pwStatus = _t('password_off'));
      return;
    }
    if (input != _pwConfirm.text) {
      SoundManager.playPasswordFail();
      if (mounted) setState(() => _pwStatus = _t('password_wrong'));
      return;
    }
    final hash = CryptoUtils.hashPassword(input);
    await _session.updatePlayer((p) {
      p.hasPassword = true;
      p.passwordHash = hash;
    });
    SoundManager.playPasswordOk();
    if (!mounted) return;
    setState(() {
      _pwStatus = _t('password_set');
      _pwInput.clear();
      _pwConfirm.clear();
    });
  }

  Future<void> _importV2() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['txt'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final file = result.files.single;
      String raw;
      if (file.bytes != null) {
        raw = utf8.decode(file.bytes!, allowMalformed: true);
      } else if (file.path != null) {
        raw = await File(file.path!).readAsString();
      } else {
        return;
      }
      final lines = raw.split(RegExp(r'\r?\n'));
      final existing = await _session.noteRepo.normalNotes();
      final existingDates = existing.map((n) => n.date).toSet();
      final imported = <Note>[];
      for (int i = 0; i <= lines.length - 7; i += 7) {
        final date = lines[i].trim();
        final moodRaw = lines[i + 1].trim();
        final mood = moodRaw.isEmpty ? ':|' : moodRaw;
        final content = lines[i + 2].trim();
        final tags = lines[i + 3].trim();
        final typeRaw = lines[i + 4].trim();
        final noteType = typeRaw.isEmpty ? 'normal' : typeRaw;
        final sealed = lines[i + 5].trim();
        final xpRaw = num.tryParse(lines[i + 6].trim());
        final xp = (xpRaw == null || xpRaw == 0) ? 0 : xpRaw.toInt();
        if (date.isEmpty || existingDates.contains(date)) continue;
        existingDates.add(date);
        imported.add(Note(
          id: IdGenerator.generateNoteId(),
          date: date,
          timeWritten: '00:00',
          mood: mood,
          content: content,
          tags: tags,
          noteType: noteType,
          sealedUntil: sealed,
          xpEarned: xp,
          wordCount: WordCounter.countWords(content),
        ));
      }
      if (imported.isNotEmpty) {
        for (final n in imported) {
          await _session.noteRepo.saveNote(n);
        }
        _session.notifyChanged();
      }
      if (mounted) {
        setState(() => _pwStatus = imported.isNotEmpty ? '${imported.length}' : _t('no_notes'));
      }
    } catch (_) {
      if (mounted) setState(() => _pwStatus = _t('error_save'));
    }
  }

  Future<void> _saveAndClose() async {
    final autoRaw = int.tryParse(_autoSaveCtrl.text.trim()) ?? 0;
    final autoSecs = autoRaw < 0 ? 0 : autoRaw;
    var goalRaw = int.tryParse(_wordGoalCtrl.text.trim());
    if (goalRaw == null || goalRaw == 0) goalRaw = 200;
    final goal = goalRaw < 20 ? 20 : goalRaw;
    await _session.updatePlayer((p) {
      p.theme = _selectedTheme;
      p.uiLanguage = _uiLang;
      p.defaultRtl = _defaultRtl;
      p.autoSaveSecs = autoSecs;
      p.dailyWordGoal = goal;
      p.showDailyQuote = _showQuote;
      p.showLastYear = _showLastYear;
      p.soundEnabled = _soundEnabled;
      p.crtScanlines = _crtScanlines;
      p.keystrokeBeeps = _keystrokeBeeps;
      p.usePahlavi = _usePahlavi;
      p.petEnabled = _petEnabled;
      p.petType = _petType;
      p.petSize = _petSize.round();
      p.petSpeed = _petSpeed.round();
    });
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  void _cancel() => Navigator.of(context).maybePop();

  // ------------------------------------------------------------------
  //  Build
  // ------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return RetroModal(title: Strings.t('settings'), child: const RetroLoading());
    }
    return Directionality(
      textDirection:
          LangOptions.isRtl(_uiLang) ? TextDirection.rtl : TextDirection.ltr,
      child: NobaroTheme(
        data: _previewTheme,
        lang: _uiLang,
        child: Builder(
          builder: (context) {
            final p = DesktopColors.of(NobaroTheme.of(context).name);
            return RetroModal(
              title: Strings.t('settings', _uiLang),
              onClose: _cancel,
              child: _buildSettingsBody(p),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSettingsBody(DesktopColors p) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _row(p, '${_t('change_theme')}:', _selectField(p, _selectedTheme, _pickTheme)),
          _row(
            p,
            '${_t('ui_language_label')}:',
            _selectField(p, _currentLangLabel, _pickLanguage),
          ),
          _row(
            p,
            '${_t('default_dir_label')}:',
            Wrap(
              spacing: 20,
              runSpacing: 4,
              children: [
                _radio(p, 'LTR', !_defaultRtl, () => setState(() => _defaultRtl = false)),
                _radio(p, 'RTL', _defaultRtl, () => setState(() => _defaultRtl = true)),
              ],
            ),
          ),
          _row(
            p,
            _t('auto_save'),
            SizedBox(
              width: 110,
              child: RetroInput(
                controller: _autoSaveCtrl,
                keyboardType: TextInputType.number,
              ),
            ),
          ),
          _row(
            p,
            _t('word_goal_label'),
            SizedBox(
              width: 110,
              child: RetroInput(
                controller: _wordGoalCtrl,
                keyboardType: TextInputType.number,
              ),
            ),
          ),
          _row(
            p,
            '${_t('daily_quote')}:',
            _check(p, _showQuote, _t('show_in_sidebar'),
                (v) => setState(() => _showQuote = v)),
          ),
          _row(
            p,
            '${_t('last_year')}:',
            _check(p, _showLastYear, _t('show_at_startup'),
                (v) => setState(() => _showLastYear = v)),
          ),
          _row(
            p,
            '${_t('retro_beeps')}:',
            _check(p, _soundEnabled, _t('enable_sounds'),
                (v) => setState(() => _soundEnabled = v)),
          ),
          _row(
            p,
            '${_t('crt_monitor')}:',
            _check(p, _crtScanlines, _t('crt_desc'),
                (v) => setState(() => _crtScanlines = v)),
          ),
          _row(
            p,
            '${_t('key_clicks')}:',
            _check(p, _keystrokeBeeps, _t('key_clicks_desc'),
                (v) => setState(() => _keystrokeBeeps = v)),
          ),
          _row(
            p,
            '${_t('calendar_mode')}:',
            _check(p, _usePahlavi, _t('pahlavi_label'),
                (v) => setState(() => _usePahlavi = v)),
          ),
          _sectionDivider(p),
          _buildPetSection(p),
          _sectionDivider(p),
          _buildPasswordSection(p),
          _sectionDivider(p),
          _buildImportV2Section(p),
          if (_pwStatus.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                _pwStatus,
                style: TextStyle(fontFamily: kMono, fontSize: 11, color: p.accent),
              ),
            ),
          _sectionDivider(p),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: [
              RetroButton(label: _t('cancel'), onTap: _cancel),
              RetroButton(
                label: _t('save_close'),
                primary: true,
                onTap: _saveAndClose,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String get _currentLangLabel {
    final opt = LangOptions.all.firstWhere(
      (o) => o.code == _uiLang,
      orElse: () => LangOptions.all.first,
    );
    return '${opt.native} (${opt.label})';
  }

  Widget _buildPetSection(DesktopColors p) {
    final petLabel = Strings.t(PixelPets.get(_petType).nameKey, _uiLang);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 6,
          children: [
            Text(
              _t('pixel_pets'),
              style: TextStyle(
                fontFamily: kMono,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: p.accent,
              ),
            ),
            _check(p, _petEnabled, _t('pet_enabled_label'),
                (v) => setState(() => _petEnabled = v)),
          ],
        ),
        const SizedBox(height: 10),
        _selectField(p, petLabel, _pickPet),
        const SizedBox(height: 8),
        _slider(p, '${_t('pet_size_label')}:', _petSize, 1, 5,
            (v) => setState(() => _petSize = v)),
        const SizedBox(height: 4),
        _slider(p, '${_t('pet_speed_label')}:', _petSpeed, 0, 5,
            (v) => setState(() => _petSpeed = v)),
      ],
    );
  }

  Widget _buildPasswordSection(DesktopColors p) {
    final hasPw = _session.player.hasPassword;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${_t('app_password')} ${hasPw ? _t('password_active') : _t('password_off')}',
          style: TextStyle(
            fontFamily: kMono,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: p.accent,
          ),
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, c) {
            final fieldWidth = c.maxWidth >= 460
                ? (c.maxWidth - 8) / 2
                : (c.maxWidth >= 260 ? (c.maxWidth - 8) / 2 : c.maxWidth);
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: fieldWidth,
                  child: RetroInput(
                    controller: _pwInput,
                    placeholder: _t('password_new'),
                    obscureText: true,
                  ),
                ),
                SizedBox(
                  width: fieldWidth,
                  child: RetroInput(
                    controller: _pwConfirm,
                    placeholder: _t('password_confirm'),
                    obscureText: true,
                  ),
                ),
                RetroButton(
                  label: _t('set_btn'),
                  onTap: _handleSetPassword,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildImportV2Section(DesktopColors p) {
    final label = Text(
      '${_t('import_v2')}:',
      style: TextStyle(fontFamily: kMono, fontSize: 12, color: p.fgDim),
    );
    final button = RetroButton(
      label: _t('choose_v2_file'),
      onTap: _importV2,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth >= 460) {
          return Row(
            children: [
              Expanded(child: label),
              const SizedBox(width: 8),
              button,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            label,
            const SizedBox(height: 8),
            button,
          ],
        );
      },
    );
  }

  // ------------------------------------------------------------------
  //  Shared building blocks
  // ------------------------------------------------------------------

  Widget _row(DesktopColors p, String label, Widget control) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: LayoutBuilder(
        builder: (context, c) {
          final labelWidget = Text(
            label,
            style: TextStyle(fontFamily: kMono, fontSize: 12, color: p.fgDim),
          );
          if (c.maxWidth >= 520) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 175, child: labelWidget),
                const SizedBox(width: 12),
                Expanded(
                  child: Align(alignment: AlignmentDirectional.centerStart, child: control),
                ),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              labelWidget,
              const SizedBox(height: 5),
              control,
            ],
          );
        },
      ),
    );
  }

  Widget _sectionDivider(DesktopColors p) => Container(
        height: 1,
        margin: const EdgeInsets.only(top: 4, bottom: 12),
        color: p.border,
      );

  Widget _selectField(DesktopColors p, String value, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
        decoration: BoxDecoration(
          color: p.bgEdit,
          border: Border.all(color: p.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                value,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontFamily: kMono, fontSize: 12, color: p.fg),
              ),
            ),
            const SizedBox(width: 6),
            Text('▾', style: TextStyle(fontFamily: kMono, fontSize: 12, color: p.fgDim)),
          ],
        ),
      ),
    );
  }

  Widget _check(DesktopColors p, bool value, String label, ValueChanged<bool> onChanged) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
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
                      fontWeight: FontWeight.bold,
                      color: p.accent,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              style: TextStyle(fontFamily: kMono, fontSize: 12, color: p.fg),
            ),
          ),
        ],
      ),
    );
  }

  Widget _radio(DesktopColors p, String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 16,
            height: 16,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: p.bgEdit,
              border: Border.all(color: p.border),
            ),
            child: selected
                ? Container(width: 8, height: 8, color: p.accent)
                : null,
          ),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(fontFamily: kMono, fontSize: 12, color: p.fg)),
        ],
      ),
    );
  }

  Widget _slider(
    DesktopColors p,
    String label,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged,
  ) {
    return Row(
      children: [
        Text(
          label,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontFamily: kMono, fontSize: 12, color: p.fgDim),
        ),
        Expanded(
          child: SliderTheme(
            data: SliderThemeData(
              trackHeight: 2,
              activeTrackColor: p.accent,
              inactiveTrackColor: p.border,
              thumbColor: p.accent,
              overlayColor: Colors.transparent,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              trackShape: const RectangularSliderTrackShape(),
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              divisions: (max - min).round(),
              onChanged: onChanged,
            ),
          ),
        ),
        SizedBox(
          width: 18,
          child: Text(
            '${value.round()}',
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: kMono, fontSize: 12, color: p.fg),
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------------
  //  Pickers (desktop <select> equivalents)
  // ------------------------------------------------------------------

  Future<void> _pickTheme() async {
    final p = DesktopColors.of(_selectedTheme);
    final picked = await _showPicker(
      p: p,
      title: '${_t('change_theme')} (${AppConstants.themeNames.length})',
      selected: _selectedTheme,
      items: AppConstants.themeNames.map((name) {
        final c = DesktopColors.of(name);
        return _PickItem(
          name,
          name,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final color in [c.bg, c.fg, c.accent, c.bgBtnSel])
                Container(
                  width: 10,
                  height: 10,
                  margin: const EdgeInsets.only(left: 2),
                  decoration: BoxDecoration(
                    color: color,
                    border: Border.all(color: p.border, width: 0.5),
                  ),
                ),
            ],
          ),
        );
      }).toList(),
    );
    if (picked != null) setState(() => _selectedTheme = picked);
  }

  Future<void> _pickLanguage() async {
    final p = DesktopColors.of(_selectedTheme);
    final picked = await _showPicker(
      p: p,
      title: '${_t('ui_language_label')} (${LangOptions.all.length})',
      selected: _uiLang,
      items: LangOptions.all
          .map((o) => _PickItem(o.code, '${o.native} (${o.label})'))
          .toList(),
    );
    if (picked != null) {
      setState(() {
        _uiLang = picked;
        _defaultRtl = LangOptions.isRtl(picked);
      });
    }
  }

  Future<void> _pickPet() async {
    final p = DesktopColors.of(_selectedTheme);
    final picked = await _showPicker(
      p: p,
      title: _t('pet_type_label'),
      selected: _petType,
      items: PixelPets.all
          .map((pet) => _PickItem(pet.id, Strings.t(pet.nameKey, _uiLang)))
          .toList(),
    );
    if (picked != null) setState(() => _petType = picked);
  }

  Future<String?> _showPicker({
    required DesktopColors p,
    required String title,
    required String selected,
    required List<_PickItem> items,
  }) {
    final dir = Directionality.of(context);
    return showDialog<String>(
      context: context,
      builder: (dCtx) => Directionality(
        textDirection: dir,
        child: Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 42),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(dCtx).size.height * 0.82,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: p.bg,
                border: Border.all(color: p.border),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
                              color: p.accent,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => Navigator.of(dCtx).pop(),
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
                    child: ListView.builder(
                      shrinkWrap: true,
                      padding: const EdgeInsets.all(8),
                      itemCount: items.length,
                      itemBuilder: (ctx, i) {
                        final item = items[i];
                        final sel = item.value == selected;
                        return GestureDetector(
                          onTap: () => Navigator.of(dCtx).pop(item.value),
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
                            decoration: BoxDecoration(
                              color: sel ? p.bgBtnSel : p.bgBtn,
                              border: Border.all(color: sel ? p.accent : p.border),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.label,
                                    style: TextStyle(
                                      fontFamily: kMono,
                                      fontSize: 12,
                                      fontWeight: sel ? FontWeight.bold : FontWeight.normal,
                                      color: sel ? p.accent : p.fg,
                                    ),
                                  ),
                                ),
                                if (item.trailing != null) ...[
                                  const SizedBox(width: 8),
                                  item.trailing!,
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
