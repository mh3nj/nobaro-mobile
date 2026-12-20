import 'package:flutter/foundation.dart';
import '../core/models/player.dart';
import '../core/models/note.dart';
import '../core/models/achievement.dart';
import '../core/models/template.dart';
import '../core/models/letter.dart';
import '../core/models/custom_art.dart';
import '../core/utils/player_logic.dart';
import '../core/utils/date_utils.dart';
import '../core/utils/id_generator.dart';
import '../core/utils/sound_manager.dart';
import '../core/constants/strings.dart';
import 'repositories/note_repository.dart';
import 'repositories/player_repository.dart';
import 'repositories/achievement_repository.dart';
import 'repositories/template_repository.dart';
import 'repositories/ascii_art_repository.dart';
import 'repositories/letters_repository.dart';

class SessionState {
  static final SessionState _instance = SessionState._();
  factory SessionState() => _instance;
  SessionState._();

  final NoteRepository noteRepo = NoteRepository();
  final PlayerRepository playerRepo = PlayerRepository();
  final AchievementRepository achievRepo = AchievementRepository();
  final TemplateRepository templateRepo = TemplateRepository();
  final AsciiArtRepository asciiArtRepo = AsciiArtRepository();
  final LettersRepository lettersRepo = LettersRepository();

  /// Incremented whenever shared state changes so app-level widgets
  /// (theme, pet overlay, etc.) can rebuild.
  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  /// Incremented when the pet should react with "SAVED! ♥".
  final ValueNotifier<int> petReaction = ValueNotifier<int>(0);

  Player _player = Player();
  List<Achievement> _achievements = [];
  List<Template> _templates = [];
  List<CustomArt> _customArts = [];
  List<Letter> _letters = [];
  bool _initialized = false;
  List<String> lastNewAchievements = [];

  Player get player => _player;
  List<Achievement> get achievements => _achievements;
  List<Template> get templates => _templates;
  List<CustomArt> get customArts => _customArts;
  List<Letter> get letters => _letters;
  bool get initialized => _initialized;

  List<Letter> get dueLetters => _letters
      .where((l) =>
          !l.isRead &&
          l.letterType == 'future' &&
          l.unlockDate.isNotEmpty &&
          l.unlockDate.compareTo(DateHelper.today()) <= 0)
      .toList();

  void notifyChanged() {
    // Keep the global retro-sound gate and the active UI language in sync
    // with the player record, exactly like desktop App.tsx does on every
    // player patch (setSoundEnabled + lang = player.ui_language).
    SoundManager.enabled = _player.soundEnabled;
    Strings.lang = Strings.supported.contains(_player.uiLanguage) ? _player.uiLanguage : 'en';
    revision.value++;
  }

  Future<void> initialize() async {
    if (_initialized) return;
    _player = await playerRepo.load();
    _achievements = await achievRepo.load();
    _templates = await templateRepo.load();
    _customArts = await asciiArtRepo.load();
    _letters = await lettersRepo.load();
    _initialized = true;
    notifyChanged();
  }

  Future<void> savePlayer() async {
    await playerRepo.save(_player);
    notifyChanged();
  }

  Future<void> updatePlayer(void Function(Player p) change) async {
    change(_player);
    await savePlayer();
  }

  Future<int> awardXp(int amount, {bool checkLevelUp = true}) async {
    final oldLevel = PlayerLogic.getLevelIndex(_player.xp);
    _player.xp += amount;
    _player.level = PlayerLogic.getLevelIndex(_player.xp);
    await playerRepo.save(_player);
    notifyChanged();
    if (checkLevelUp && _player.level > oldLevel) return _player.level;
    return -1;
  }

  Future<List<String>> checkNewAchievements() async {
    final notes = await noteRepo.normalNotes();
    final newlyUnlocked = PlayerLogic.checkAchievements(notes, _achievements, _player);
    if (newlyUnlocked.isNotEmpty) {
      await achievRepo.save(_achievements);
    }
    await playerRepo.save(_player);
    notifyChanged();
    return newlyUnlocked;
  }

  /// Mirrors desktop handleSaveNote(isNew=true): saves the note, awards XP,
  /// recalculates streaks/achievements, applies streak bonus, checks level up.
  Future<int> onNoteCreated(Note note) async {
    final oldLevelIdx = PlayerLogic.getLevelIndex(_player.xp);
    final xp = PlayerLogic.calcNoteXp(
      note.content,
      hasMedia: note.media.isNotEmpty,
      usedFormatting: note.formatting.isNotEmpty,
    );
    note.xpEarned = xp;
    _player.xp += xp;
    await noteRepo.saveNote(note);

    final all = await noteRepo.loadAll();
    final newly = PlayerLogic.checkAchievements(all, _achievements, _player);
    lastNewAchievements = newly;
    if (newly.isNotEmpty) await achievRepo.save(_achievements);

    if (_player.currentStreak >= 3) {
      final bonus = PlayerLogic.calcStreakBonus(_player.currentStreak);
      if (bonus > 0) {
        _player.xp += bonus;
        SoundManager.playStreak(_player.currentStreak);
      }
    }

    if (newly.isNotEmpty) SoundManager.playAchievement();

    _player.level = PlayerLogic.getLevelIndex(_player.xp);
    final leveledTo = _player.level > oldLevelIdx ? _player.level : -1;
    _player.lastOpen = DateHelper.today();
    await playerRepo.save(_player);
    notifyChanged();
    petReaction.value++;
    return leveledTo;
  }

  /// Mirrors desktop editing an existing note: no XP or streak bonus.
  Future<List<String>> onNoteUpdated(Note note) async {
    await noteRepo.saveNote(note);
    final all = await noteRepo.loadAll();
    final newly = PlayerLogic.checkAchievements(all, _achievements, _player);
    lastNewAchievements = newly;
    if (newly.isNotEmpty) {
      await achievRepo.save(_achievements);
      SoundManager.playAchievement();
    }
    _player.lastOpen = DateHelper.today();
    await playerRepo.save(_player);
    notifyChanged();
    return newly;
  }

  /// Unlocks a one-off event achievement and optionally awards XP.
  Future<void> unlockEventAchievement(String achievementId, {int xp = 0}) async {
    bool changed = false;
    for (final a in _achievements) {
      if (a.id == achievementId && !a.unlocked) {
        a.unlocked = true;
        a.unlockedDate = DateHelper.today();
        changed = true;
      }
    }
    if (xp > 0) {
      _player.xp += xp;
      _player.level = PlayerLogic.getLevelIndex(_player.xp);
    }
    if (changed) await achievRepo.save(_achievements);
    if (xp > 0 || changed) {
      await playerRepo.save(_player);
      notifyChanged();
    }
  }

  /// Desktop seal handler: creates a Letter, saves it, awards +50 XP and
  /// unlocks FUTURE_LETTER.
  Future<Letter> sealLetter({
    required String content,
    required String unlockDate,
    required String toName,
  }) async {
    final letter = Letter(
      id: IdGenerator.generateNoteId(),
      writtenDate: DateHelper.today(),
      unlockDate: unlockDate,
      toName: toName.trim().isEmpty ? 'Future Me' : toName.trim(),
      content: content,
      isRead: false,
      letterType: 'future',
    );
    _letters.add(letter);
    await lettersRepo.save(_letters);
    _player.xp += PlayerLogic.xpFutureLetter;
    _player.level = PlayerLogic.getLevelIndex(_player.xp);
    for (final a in _achievements) {
      if (a.id == 'FUTURE_LETTER' && !a.unlocked) {
        a.unlocked = true;
        a.unlockedDate = DateHelper.today();
      }
    }
    await achievRepo.save(_achievements);
    await playerRepo.save(_player);
    notifyChanged();
    return letter;
  }

  Future<void> markLettersRead(Iterable<String> ids) async {
    final idSet = ids.toSet();
    for (final l in _letters) {
      if (idSet.contains(l.id)) l.isRead = true;
    }
    await lettersRepo.save(_letters);
    notifyChanged();
  }

  /// Desktop cassette attach XP: +10 XP and level refresh (no immediate
  /// MEDIA_STAR unlock — that happens on the next save's achievement scan).
  Future<void> awardMediaAttachXp() async {
    const attachXp = PlayerLogic.xpMediaAttach;
    _player.xp += attachXp;
    _player.level = PlayerLogic.getLevelIndex(_player.xp);
    await playerRepo.save(_player);
    notifyChanged();
  }

  /// Desktop focus sprint completion: +15 XP, pomodoro count +1,
  /// returns new level index if leveled up, else -1.
  Future<int> completeFocusSession() async {
    final oldLevelIdx = PlayerLogic.getLevelIndex(_player.xp);
    _player.xp += PlayerLogic.xpFocusSession;
    _player.level = PlayerLogic.getLevelIndex(_player.xp);
    _player.pomodoroCount = _player.pomodoroCount + 1;
    await playerRepo.save(_player);
    notifyChanged();
    petReaction.value++;
    if (_player.level > oldLevelIdx) return _player.level;
    return -1;
  }

  /// Desktop onMergeSyncPack: conflict-free ID merge + XP/streak reconcile.
  Future<int> mergeSyncPack(
    List<dynamic> incomingNotes,
    List<dynamic> incomingLetters,
    List<dynamic> incomingTemplates,
  ) async {
    final existingNoteIds = _allNoteIdsCache ?? await _loadAllNoteIds();
    final newNotes = <Note>[];
    for (final raw in incomingNotes) {
      if (raw is! Map) continue;
      final n = Note.fromJson(Map<String, dynamic>.from(raw));
      if (n.id.isNotEmpty && !existingNoteIds.contains(n.id)) {
        existingNoteIds.add(n.id);
        newNotes.add(n);
      }
    }
    final existingLetterIds = _letters.map((l) => l.id).toSet();
    final newLetters = <Letter>[];
    for (final raw in incomingLetters) {
      if (raw is! Map) continue;
      final l = Letter.fromJson(Map<String, dynamic>.from(raw));
      if (l.id.isNotEmpty && !existingLetterIds.contains(l.id)) {
        existingLetterIds.add(l.id);
        newLetters.add(l);
      }
    }
    final existingTmplIds = _templates.map((t) => t.id).toSet();
    final newTmpls = <Template>[];
    for (final raw in incomingTemplates) {
      if (raw is! Map) continue;
      final t = Template.fromJson(Map<String, dynamic>.from(raw));
      if (t.id.isNotEmpty && !existingTmplIds.contains(t.id)) {
        existingTmplIds.add(t.id);
        newTmpls.add(t);
      }
    }

    if (newNotes.isNotEmpty) {
      for (final n in newNotes) {
        await noteRepo.saveNote(n);
      }
      final merged = await noteRepo.loadAll();
      PlayerLogic.checkAchievements(merged, _achievements, _player);
      await achievRepo.save(_achievements);
      await playerRepo.save(_player);
    }
    if (newLetters.isNotEmpty) {
      _letters.addAll(newLetters);
      await lettersRepo.save(_letters);
    }
    if (newTmpls.isNotEmpty) {
      _templates.addAll(newTmpls);
      await templateRepo.save(_templates);
    }
    _allNoteIdsCache = null;
    notifyChanged();
    return newNotes.length + newLetters.length + newTmpls.length;
  }

  Set<String>? _allNoteIdsCache;

  Future<Set<String>> _loadAllNoteIds() async {
    final notes = await noteRepo.loadAll();
    final ids = notes.map((n) => n.id).toSet();
    _allNoteIdsCache = ids;
    return ids;
  }
}
