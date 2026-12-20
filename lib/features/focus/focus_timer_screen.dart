import 'dart:async';
import 'package:flutter/material.dart';
import '../../design/desktop_colors.dart';
import '../../design/retro_modal.dart';
import '../../design/theme_provider.dart';
import '../../core/constants/strings.dart';
import '../../core/utils/player_logic.dart';
import '../../core/utils/sound_manager.dart';
import '../../data/session_state.dart';

class FocusTimerScreen extends StatefulWidget {
  const FocusTimerScreen({super.key});

  @override
  State<FocusTimerScreen> createState() => _FocusTimerScreenState();
}

class _FocusTimerScreenState extends State<FocusTimerScreen> {
  final SessionState _session = SessionState();
  int _durationMins = 25;
  int _secondsLeft = 25 * 60;
  bool _running = false;
  String _doneMsg = '';
  int _completedSessions = 0;
  Timer? _timer;
  bool _completing = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await _session.initialize();
    if (mounted) {
      setState(() => _completedSessions = _session.player.pomodoroCount);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_secondsLeft <= 1) {
        _timer?.cancel();
        setState(() {
          _secondsLeft = 0;
          _running = false;
        });
        _completeSession();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  Future<void> _completeSession() async {
    if (_completing) return;
    _completing = true;
    SoundManager.playSave();
    setState(() => _doneMsg = Strings.t('focus_done'));
    final leveledTo = await _session.completeFocusSession();
    if (!mounted) return;
    setState(() => _completedSessions = _session.player.pomodoroCount);
    if (leveledTo >= 0 && mounted) {
      SoundManager.playLevelUp();
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: p_bg(context),
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          title: Text(
            Strings.t('level_up_title'),
            style: TextStyle(
              fontFamily: kMono,
              fontWeight: FontWeight.bold,
              color: DesktopColors.of(NobaroTheme.of(context).name).accent,
            ),
          ),
          content: Text(
            '${PlayerLogic.getLevelName(_session.player.xp)}\n\n${Strings.t('xp')}: ${_session.player.xp}',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: kMono,
              fontSize: 12,
              color: DesktopColors.of(NobaroTheme.of(context).name).fg,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'OK',
                style: TextStyle(
                  fontFamily: kMono,
                  color: DesktopColors.of(NobaroTheme.of(context).name).accent,
                ),
              ),
            ),
          ],
        ),
      );
    }
    _completing = false;
  }

  Color p_bg(BuildContext context) =>
      DesktopColors.of(NobaroTheme.of(context).name).bg;

  void _toggleRunning() {
    setState(() {
      _doneMsg = '';
      _running = !_running;
    });
    if (_running) {
      if (_secondsLeft <= 0) _secondsLeft = _durationMins * 60;
      _startTimer();
    } else {
      _timer?.cancel();
    }
  }

  void _selectDuration(int mins) {
    _timer?.cancel();
    setState(() {
      _running = false;
      _durationMins = mins;
      _secondsLeft = mins * 60;
      _doneMsg = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = DesktopColors.of(NobaroTheme.of(context).name);
    final mm = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final ss = (_secondsLeft % 60).toString().padLeft(2, '0');
    final total = _durationMins * 60 < 1 ? 1 : _durationMins * 60;
    final pct = (((total - _secondsLeft) * 100) / total).round().clamp(0, 100);

    return RetroModal(
      title: Strings.t('focus_title'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final m in [5, 15, 25, 45]) ...[
                  RetroButton(
                    label: '${m}m',
                    active: _durationMins == m,
                    borderColor: _durationMins == m ? p.accent : p.border,
                    onTap: () => _selectDuration(m),
                  ),
                  if (m != 45) const SizedBox(width: 8),
                ],
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: p.bgEdit,
                border: Border.all(color: p.border),
              ),
              child: Column(
                children: [
                  Text(
                    '$mm:$ss',
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                      fontFamily: kMono,
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 4,
                      color: p.accent,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 10,
                    decoration: BoxDecoration(
                      color: p.bg,
                      border: Border.all(color: p.border),
                    ),
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: pct / 100.0,
                      child: Container(color: p.accent),
                    ),
                  ),
                ],
              ),
            ),
            if (_doneMsg.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                _doneMsg,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: kMono,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF55FF55),
                ),
              ),
            ],
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                RetroButton(
                  label: _running ? Strings.t('focus_pause') : Strings.t('focus_start'),
                  primary: true,
                  onTap: _toggleRunning,
                ),
                const SizedBox(width: 8),
                RetroButton(
                  label: Strings.t('focus_reset'),
                  onTap: () => _selectDuration(_durationMins),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  Strings.t('focus_sessions'),
                  style: TextStyle(fontFamily: kMono, fontSize: 11, color: p.fgDim),
                ),
                const SizedBox(width: 6),
                Text(
                  '$_completedSessions',
                  style: TextStyle(
                    fontFamily: kMono,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: p.accent,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
