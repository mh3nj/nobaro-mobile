import 'package:flutter/material.dart';
import '../../design/desktop_colors.dart';
import '../../design/retro_modal.dart';
import '../../design/theme_provider.dart';
import '../../core/constants.dart';
import '../../core/constants/strings.dart';
import '../../core/models/achievement.dart';
import '../../core/models/note.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/player_logic.dart';
import '../../data/session_state.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  final SessionState _session = SessionState();
  bool _loading = true;
  String _tab = 'overview';
  List<Note> _notes = [];
  List<Achievement> _achievements = [];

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
        _achievements = _session.achievements;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = DesktopColors.of(NobaroTheme.of(context).name);
    if (_loading) {
      return RetroModal(title: Strings.t('stats'), child: const RetroLoading());
    }

    final totalNotes = _notes.length;
    final totalWords = _notes.fold<int>(0, (s, n) => s + n.wordCount);
    final avgWords = totalNotes > 0 ? totalWords ~/ totalNotes : 0;
    final level = PlayerLogic.getLevelName(_session.player.xp);
    final xpNext = PlayerLogic.xpForNextLevel(_session.player.xp);
    final moodCounts = <String, int>{};
    for (final m in AppConstants.moodSymbols) {
      moodCounts[m] = 0;
    }
    for (final n in _notes) {
      if (moodCounts.containsKey(n.mood)) moodCounts[n.mood] = moodCounts[n.mood]! + 1;
    }
    final maxMood = moodCounts.values.fold<int>(1, (a, b) => a > b ? a : b);
    Note? longestNote;
    for (final n in _notes) {
      if (longestNote == null || n.wordCount > longestNote.wordCount) longestNote = n;
    }
    final unlockedCount = _achievements.where((a) => a.unlocked).length;

    return RetroModal(
      title: Strings.t('stats'),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: p.bgHeader,
              border: Border(bottom: BorderSide(color: p.border)),
            ),
            child: Row(
              children: [
                RetroButton(
                  label: Strings.t('overview_tab'),
                  active: _tab == 'overview',
                  onTap: () => setState(() => _tab = 'overview'),
                ),
                const SizedBox(width: 8),
                RetroButton(
                  label: '${Strings.t('achievements')} ($unlockedCount/${_achievements.length})',
                  active: _tab == 'achievements',
                  onTap: () => setState(() => _tab = 'achievements'),
                ),
              ],
            ),
          ),
          Expanded(
            child: _tab == 'overview'
                ? ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      RetroBracketHeader(Strings.t('overview_tab').toUpperCase()),
                      const SizedBox(height: 10),
                      _statRow(p, Strings.t('total_notes'), '$totalNotes'),
                      _statRow(p, Strings.t('total_words'), _thousands(totalWords)),
                      _statRow(p, Strings.t('avg_words'), '$avgWords'),
                      _statRow(p, Strings.t('current_streak'), '${_session.player.currentStreak}'),
                      _statRow(p, Strings.t('longest_streak'), '${_session.player.longestStreak}'),
                      _statRow(p, '${Strings.t('level')}:', level, accent: true),
                      _statRow(p, '${Strings.t('xp')}:', '${_session.player.xp} / $xpNext'),
                      if (longestNote != null)
                        _statRow(
                          p,
                          Strings.t('longest_note'),
                          '${longestNote.wordCount} (${DateHelper.friendlyDate(longestNote.date, usePahlavi: _session.player.usePahlavi)})',
                        ),
                      const SizedBox(height: 22),
                      RetroBracketHeader(Strings.t('mood_breakdown')),
                      const SizedBox(height: 10),
                      for (final symbol in AppConstants.moodSymbols) ...[
                        _moodBar(
                          p,
                          symbol,
                          moodCounts[symbol] ?? 0,
                          totalNotes,
                          maxMood,
                        ),
                        const SizedBox(height: 9),
                      ],
                      const SizedBox(height: 12),
                      Text(
                        '${Strings.t('xp_progress')} (${_session.player.xp} / $xpNext → $level)',
                        style: TextStyle(fontFamily: kMono, fontSize: 11, color: p.fgDim),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        height: 14,
                        decoration: BoxDecoration(
                          color: p.bgBtn,
                          border: Border.all(color: p.border),
                        ),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: (_session.player.xp * 100 / (xpNext <= 0 ? 1 : xpNext) / 100).clamp(0.0, 1.0),
                          child: Container(color: p.accent),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  )
                : ListView(
                    padding: const EdgeInsets.all(14),
                    children: [
                      Text(
                        '[ ${Strings.t('achievements').toUpperCase()} — $unlockedCount / ${_achievements.length} ]',
                        style: TextStyle(
                          fontFamily: kMono,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: p.accent,
                        ),
                      ),
                      const SizedBox(height: 8),
                      for (final a in _achievements)
                        Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: p.bgEdit,
                            border: Border.all(
                              color: a.unlocked ? p.border : p.border.withValues(alpha: 0.27),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  a.unlocked
                                      ? (AppConstants.achievementNames[a.id] ?? a.id)
                                      : '[ ] ??? (${a.id})',
                                  style: TextStyle(
                                    fontFamily: kMono,
                                    fontSize: 11,
                                    color: a.unlocked ? p.accent : p.fgDim,
                                  ),
                                ),
                              ),
                              if (a.unlocked)
                                Text(
                                  a.unlockedDate,
                                  style: TextStyle(fontFamily: kMono, fontSize: 10, color: p.fgDim),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  String _thousands(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  Widget _statRow(DesktopColors p, String label, String value, {bool accent = false}) {
    return Container(
      padding: const EdgeInsets.only(bottom: 4),
      margin: const EdgeInsets.only(bottom: 7),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: p.border.withValues(alpha: 0.33))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: TextStyle(fontFamily: kMono, fontSize: 12, color: p.fgDim)),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: kMono,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: accent ? p.accent : p.fg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _moodBar(DesktopColors p, String symbol, int cnt, int total, int maxMood) {
    final moodColor = DesktopColors.mood(symbol);
    final pct = total > 0 ? (cnt * 100 / total).round() : 0;
    final wPct = (cnt * 100 / (maxMood <= 0 ? 1 : maxMood)).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '$symbol ${DesktopColors.moodLabel(symbol)}',
                style: TextStyle(fontFamily: kMono, fontSize: 11, color: moodColor),
              ),
            ),
            Text(
              '$cnt ($pct%)',
              style: TextStyle(fontFamily: kMono, fontSize: 11, color: moodColor),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Container(
          height: 12,
          color: p.bgEdit,
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: (wPct / 100).clamp(0.0, 1.0),
            child: Container(color: moodColor),
          ),
        ),
      ],
    );
  }
}
