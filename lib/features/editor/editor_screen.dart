import 'dart:async';
import 'package:flutter/material.dart';
import '../../design/desktop_colors.dart';
import '../../design/theme_provider.dart';
import '../../design/nobaro_theme.dart';
import '../../core/models/note.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/word_counter.dart';
import '../../core/utils/id_generator.dart';
import '../../core/utils/sound_manager.dart';
import '../../core/utils/player_logic.dart';
import '../../core/constants.dart';
import '../../core/constants/strings.dart';
import '../../data/session_state.dart';
import '../../router/app_router.dart';
import '../letters/seal_letter_dialog.dart';

import 'package:flutter_tts/flutter_tts.dart';

class EditorScreen extends StatefulWidget {
  final Note? note;

  const EditorScreen({super.key, this.note});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final SessionState _session = SessionState();
  final FlutterTts _tts = FlutterTts();
  late Note _currentNote;
  late TextEditingController _controller;
  late FocusNode _focusNode;
  bool _isSaving = false;
  bool _isSpeaking = false;
  bool _isNew = true;
  Timer? _autoSaveTimer;
  int _lastTextLen = 0;
  String? _lastSaved;
  String _oldContent = '';
  String _linkedNoteId = '';
  bool _metaModified = false;
  final List<String> _moods = [':D', ':)', ':|', ':(', ';('];

  @override
  void initState() {
    super.initState();
    // Seed _currentNote synchronously so the very first build() never
    // touches an uninitialized field — _initNote() below is async and
    // wouldn't resolve before Flutter's first build pass otherwise.
    // The only thing that genuinely needs the async round-trip is
    // confirming _isNew against disk; everything else is known up front.
    _currentNote = widget.note != null
        ? Note.clone(widget.note!)
        : Note(
            id: IdGenerator.generateNoteId(),
            date: DateHelper.today(),
            timeWritten: DateHelper.nowTime(),
            mood: ':)',
          );
    // Conservative default: assume "not new" for a handed-in note until
    // proven otherwise, so a save that lands before the disk check
    // resolves can never double-award XP for an already-existing note.
    _isNew = widget.note == null;
    _oldContent = _currentNote.content;
    _linkedNoteId = _currentNote.linkedNoteId;
    _controller = TextEditingController(text: _currentNote.content);
    _focusNode = FocusNode();
    _lastTextLen = _controller.text.length;
    _controller.addListener(_onContentChanged);
    _focusNode.requestFocus();
    _initNote();
    _initTts();
  }

  void _initTts() {
    _tts.setCompletionHandler(() => setState(() => _isSpeaking = false));
  }

  Future<void> _speak() async {
    if (_isSpeaking) {
      await _tts.stop();
      setState(() => _isSpeaking = false);
    } else {
      if (_controller.text.isNotEmpty) {
        setState(() => _isSpeaking = true);
        await _tts.speak(_controller.text);
      }
    }
  }

  Future<void> _initNote() async {
    await _session.initialize();
    // Auto-save interval comes from the player settings (auto_save_secs,
    // 0 = off), mirroring desktop App.tsx's auto-save effect.
    _startAutoSave();
    if (widget.note != null) {
      // A note was handed to us — either an existing entry (opened from
      // the sidebar/timeline) or a not-yet-saved one (e.g. a gap-fill
      // note). Check disk, not just "was an argument passed", so XP is
      // only ever awarded the first time a note is truly created —
      // and a day is never capped at reopening the same entry.
      final existing = await _session.noteRepo.findById(widget.note!.id);
      final isNew = existing == null;
      if (mounted) {
        setState(() => _isNew = isNew);
      } else {
        _isNew = isNew;
      }
    }
  }

  void _startAutoSave() {
    _autoSaveTimer?.cancel();
    final secs = _session.player.autoSaveSecs;
    if (secs <= 0) return;
    _autoSaveTimer = Timer.periodic(Duration(seconds: secs), (_) {
      if (_controller.text.isNotEmpty &&
          (_controller.text != _oldContent || _metaModified) &&
          !_isSaving) {
        _save(silent: true);
      }
    });
  }

  void _onContentChanged() {
    final text = _controller.text;
    // Mirrors desktop contentEditable onKeyDown: one key click per typed
    // character while the keystroke_beeps setting is on.
    if (_session.player.keystrokeBeeps && text.length == _lastTextLen + 1) {
      SoundManager.playKeyClick();
    }
    _lastTextLen = text.length;
    _currentNote.content = text;
  }

  @override
  void dispose() {
    _autoSaveTimer?.cancel();
    _controller.removeListener(_onContentChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _save({bool silent = false}) async {
    if (_isSaving) return;
    _isSaving = true;
    try {
      // Mirrors the desktop app: an empty brand-new note is never saved
      // (nothing to lose either — the guard just avoids littering the
      // notes folder with blank files from an idle "New Entry" tap).
      if (_isNew && _controller.text.trim().isEmpty) {
        if (!silent && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(Strings.t('empty_note_skipped'), style: const TextStyle(fontFamily: 'JetBrainsMono')),
              duration: const Duration(seconds: 2),
            ),
          );
        }
        return;
      }

      _currentNote.content = _controller.text;
      _currentNote.wordCount = WordCounter.countWords(_controller.text);
      _currentNote.timeWritten = DateHelper.nowTime();
      _currentNote.linkedNoteId = _linkedNoteId;

      int leveledTo = -1;
      if (_isNew) {
        leveledTo = await _session.onNoteCreated(_currentNote);
        _isNew = false;
      } else {
        await _session.onNoteUpdated(_currentNote);
      }
      _oldContent = _currentNote.content;
      _metaModified = false;

      if (!silent) {
        SoundManager.playSave();
        if (mounted) {
          setState(() => _lastSaved = DateHelper.nowTime());
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✓ ${Strings.t('save_ok')}', style: const TextStyle(fontFamily: 'JetBrainsMono')),
              duration: const Duration(seconds: 1),
              backgroundColor: const Color(0xFF00AA00),
              behavior: SnackBarBehavior.floating,
              shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
            ),
          );
        }
      }

      if (leveledTo >= 0 && mounted) {
        SoundManager.playLevelUp();
        await _showLevelUpDialog(leveledTo);
      }
    } finally {
      _isSaving = false;
    }
  }

  Future<void> _showLevelUpDialog(int levelIndex) async {
    if (!mounted) return;
    final theme = NobaroTheme.of(context);
    final levelName = PlayerLogic.getLevelName(_session.player.xp);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.surfaceContainer,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        title: Text(Strings.t('level_up_title'), style: TextStyle(fontFamily: 'JetBrainsMono', color: theme.primary, fontWeight: FontWeight.bold)),
        content: Text(
          'You have reached\n$levelName',
          textAlign: TextAlign.center,
          style: TextStyle(fontFamily: 'JetBrainsMono', color: theme.onSurface, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('CONTINUE', style: TextStyle(fontFamily: 'JetBrainsMono', color: theme.primary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _burnNote() async {
    final theme = NobaroTheme.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => _buildRetroConfirm(theme, 'BURN THIS MEMORY FOREVER?\nThis cannot be undone.'),
    );
    if (confirm != true) return;
    await _session.noteRepo.deleteNote(_currentNote);
    await _session.unlockEventAchievement('BURNED_NOTE');
    SoundManager.playBurn();
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _handleExit() async {
    final hasUnsaved =
        (_controller.text != _oldContent || _metaModified) && _controller.text.trim().isNotEmpty;
    if (hasUnsaved) {
      final theme = NobaroTheme.of(context);
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => _buildRetroConfirm(theme, Strings.t('unsaved_warn')),
      );
      if (confirm == true) {
        await _save();
      }
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = NobaroTheme.of(context);
    final wordCount = WordCounter.countWords(_controller.text);

    return Scaffold(
      backgroundColor: theme.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopStatus(theme),
            _buildEditorToolbar(theme),
            Expanded(
              child: Container(
                color: theme.surfaceContainerLowest,
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  textDirection: _session.player.defaultRtl
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  textAlign: _session.player.defaultRtl
                      ? TextAlign.right
                      : TextAlign.left,
                  style: TextStyle(
                    fontFamily: 'JetBrainsMono',
                    fontSize: 14,
                    height: 1.5,
                    color: theme.onSurface,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(16),
                    hintText: 'Start writing your soul here...',
                    hintStyle: TextStyle(
                      fontFamily: 'JetBrainsMono',
                      fontSize: 14,
                      color: theme.onSurfaceVariant.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ),
            ),
            _buildBottomStatusBar(theme, wordCount),
          ],
        ),
      ),
    );
  }

  Widget _buildTopStatus(NobaroThemeData theme) {
    return Container(
      height: 32,
      color: theme.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back, color: theme.secondary, size: 16),
            onPressed: _handleExit,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              DateHelper.friendlyDate(
                _currentNote.date,
                usePahlavi: _session.player.usePahlavi,
                lang: Strings.lang,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontFamily: 'JetBrainsMono', fontSize: 11, color: theme.primary, fontWeight: FontWeight.bold),
            ),
          ),
          const Spacer(),
          _buildMoodPicker(theme),
        ],
      ),
    );
  }

  Widget _buildMoodPicker(NobaroThemeData theme) {
    return PopupMenuButton<String>(
      initialValue: _currentNote.mood,
      onSelected: (val) => setState(() => _currentNote.mood = val),
      color: theme.surfaceContainer,
      offset: const Offset(0, 30),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          border: Border.all(color: theme.outline),
          color: theme.surfaceContainerLow,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('MOOD: ${_currentNote.mood}', style: TextStyle(fontFamily: 'JetBrainsMono', fontSize: 10, color: theme.secondary)),
            Icon(Icons.arrow_drop_down, color: theme.secondary, size: 14),
          ],
        ),
      ),
      itemBuilder: (context) => _moods.map((m) => PopupMenuItem(
        value: m,
        child: Text(m, style: TextStyle(fontFamily: 'JetBrainsMono', color: theme.onSurface)),
      )).toList(),
    );
  }

  Future<void> _sealLetter() async {
    final res = await showDialog<SealResult>(
      context: context,
      builder: (_) => const SealLetterDialog(),
    );
    if (res == null) return;
    final content = _controller.text;
    final unlockDate = res.unlockDate;
    await _session.sealLetter(
      content: content,
      unlockDate: unlockDate,
      toName: res.toName,
    );
    SoundManager.playSeal();
    if (!mounted) return;
    _setupNewNote();
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: NobaroTheme.of(context).surfaceContainer,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        title: Text(
          AppConstants.appName,
          style: TextStyle(
            fontFamily: 'JetBrainsMono',
            fontWeight: FontWeight.bold,
            color: NobaroTheme.of(context).primary,
          ),
        ),
        content: Text(
          '${Strings.t('future_sealed')} $unlockDate\n\nPast-you will be waiting there.',
          style: TextStyle(
            fontFamily: 'JetBrainsMono',
            fontSize: 12,
            color: NobaroTheme.of(context).onSurface,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'OK',
              style: TextStyle(
                fontFamily: 'JetBrainsMono',
                fontWeight: FontWeight.bold,
                color: NobaroTheme.of(context).primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _setupNewNote() {
    setState(() {
      _currentNote = Note(
        id: IdGenerator.generateNoteId(),
        date: DateHelper.today(),
        timeWritten: DateHelper.nowTime(),
        mood: ':)',
      );
      _controller.text = '';
      _oldContent = '';
      _linkedNoteId = '';
      _metaModified = false;
      _isNew = true;
      _lastSaved = null;
    });
    _focusNode.requestFocus();
  }

  Future<void> _openLinkThread() async {
    final result = await Navigator.of(context).pushNamed(
      AppRouter.linkThread,
      arguments: <String, String>{
        'currentNoteId': _currentNote.id,
        'currentLinkedId': _linkedNoteId,
      },
    );
    if (result is String) {
      setState(() {
        _linkedNoteId = result;
        _currentNote.linkedNoteId = result;
        _metaModified = true;
      });
    }
  }

  Future<void> _openCassette() async {
    final result = await Navigator.of(context).pushNamed(AppRouter.cassette);
    if (result is MediaRef) {
      setState(() {
        _currentNote.media.add(result);
        _insertAtCursor(' [TAPE] ${result.caption} ');
        _metaModified = true;
      });
      await _session.awardMediaAttachXp();
    }
  }

  void _insertAtCursor(String snippet) {
    final text = _controller.text;
    int start = _controller.selection.start;
    int end = _controller.selection.end;
    if (start < 0 || start > text.length) start = text.length;
    if (end < start || end > text.length) end = start;
    final newText = text.replaceRange(start, end, snippet);
    _controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: start + snippet.length),
    );
  }

  Widget _buildEditorToolbar(NobaroThemeData theme) {
    return Container(
      height: 36,
      decoration: BoxDecoration(
        color: theme.surfaceContainer,
        border: Border(bottom: BorderSide(color: theme.outline)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _toolBtn(theme, 'SAVE', _save),
            if (!_isNew) _toolBtn(theme, 'BURN', _burnNote),
            _toolBtn(theme, 'TMPL', () async {
              final result = await Navigator.of(context).pushNamed(AppRouter.templates);
              if (result != null && result is Map<String, dynamic>) {
                final content = result['content'] as String;
                final tags = result['tags'] as String;
                if (_controller.text.isNotEmpty) {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => _buildRetroConfirm(theme, 'REPLACE CONTENT WITH TEMPLATE?'),
                  );
                  if (confirm != true) return;
                }
                setState(() {
                  _controller.text = content;
                  _currentNote.tags = tags;
                });
                await _session.unlockEventAchievement('TEMPLATE_USER', xp: 5);
              }
            }),
            _toolBtn(theme, 'ASCII', () async {
              final result = await Navigator.of(context).pushNamed(AppRouter.asciiGallery);
              if (result != null && result is String) {
                final text = _controller.text;
                final selection = _controller.selection;
                final newText = text.replaceRange(selection.start, selection.end, '\n$result\n');
                _controller.value = TextEditingController.fromValue(
                  TextEditingValue(
                    text: newText,
                    selection: TextSelection.collapsed(offset: selection.start + result.length + 2),
                  ),
                ).value;
                await _session.unlockEventAchievement('ASCII_ARTIST', xp: 15);
              }
            }),
            _toolBtn(theme, 'LINK', _openLinkThread),
            _toolBtn(theme, 'TAPE', _openCassette),
            _toolBtn(theme, 'SEAL', _sealLetter),
            _toolBtn(theme, _isSpeaking ? 'STOP' : 'SPEAK', _speak),
            _toolBtn(theme, 'QUIT', _handleExit),
          ],
        ),
      ),
    );
  }

  Widget _buildRetroConfirm(NobaroThemeData theme, String message) {
    return AlertDialog(
      backgroundColor: theme.surfaceContainer,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      title: Text('CONFIRMATION', style: TextStyle(fontFamily: 'JetBrainsMono', color: theme.primary, fontSize: 14)),
      content: Text(message, style: TextStyle(fontFamily: 'JetBrainsMono', color: theme.onSurface, fontSize: 12)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(Strings.t('no').toUpperCase(), style: TextStyle(fontFamily: 'JetBrainsMono', color: theme.tertiary)),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(Strings.t('yes').toUpperCase(), style: TextStyle(fontFamily: 'JetBrainsMono', color: theme.primary, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Widget _toolBtn(NobaroThemeData theme, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        child: Text(label, style: TextStyle(fontFamily: 'JetBrainsMono', fontSize: 11, color: theme.onSurface, fontWeight: FontWeight.w500)),
      ),
    );
  }

  Widget _buildBottomStatusBar(NobaroThemeData theme, int wordCount) {
    final p = DesktopColors.of(theme.name);
    final rawGoal = _session.player.dailyWordGoal;
    final dailyGoal = rawGoal <= 20 ? (rawGoal == 0 ? 200 : 20) : rawGoal;
    final goalPct = ((wordCount * 100) / dailyGoal).round().clamp(0, 100);
    return Container(
      height: 28,
      color: theme.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$wordCount ${Strings.t('words')}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontFamily: 'JetBrainsMono', fontSize: 10, color: theme.tertiary),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 48,
            height: 8,
            decoration: BoxDecoration(
              color: p.bg,
              border: Border.all(color: p.border, width: 0.5),
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FractionallySizedBox(
                widthFactor: goalPct / 100,
                heightFactor: 1,
                child: ColoredBox(color: p.accent),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$wordCount/$dailyGoal',
            maxLines: 1,
            style: TextStyle(fontFamily: 'JetBrainsMono', fontSize: 10, color: theme.onSurface),
          ),
          if (_lastSaved != null) ...[
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                _lastSaved!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontFamily: 'JetBrainsMono', fontSize: 9, color: theme.onSurfaceVariant),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
