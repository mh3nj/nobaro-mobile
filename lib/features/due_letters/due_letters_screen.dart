import 'package:flutter/material.dart';
import '../../design/desktop_colors.dart';
import '../../design/retro_modal.dart';
import '../../design/theme_provider.dart';
import '../../core/constants/strings.dart';
import '../../core/models/letter.dart';
import '../../core/utils/sound_manager.dart';
import '../../data/session_state.dart';

class DueLettersScreen extends StatefulWidget {
  const DueLettersScreen({super.key});

  @override
  State<DueLettersScreen> createState() => _DueLettersScreenState();
}

class _DueLettersScreenState extends State<DueLettersScreen> {
  final SessionState _session = SessionState();
  bool _loading = true;
  List<Letter> _letters = [];
  int _idx = 0;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await _session.initialize();
    final due = _session.dueLetters;
    if (mounted) {
      setState(() {
        _letters = due;
        _loading = false;
      });
    }
    if (due.isNotEmpty) SoundManager.playLetterOpen();
  }

  Future<void> _handleClose() async {
    if (_closing) return;
    _closing = true;
    await _session.markLettersRead(_letters.map((l) => l.id));
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final p = DesktopColors.of(NobaroTheme.of(context).name);
    if (_loading) {
      return RetroModal(title: Strings.t('letter_opened'), child: const RetroLoading());
    }
    if (_letters.isEmpty) {
      return RetroModal(
        title: Strings.t('letter_opened'),
        child: Center(
          child: Text(
            Strings.t('no_notes'),
            style: TextStyle(fontFamily: kMono, fontSize: 12, color: p.fgDim),
          ),
        ),
      );
    }
    final current = _letters[_idx.clamp(0, _letters.length - 1)];

    return RetroModal(
      title: '${Strings.t('letter_opened')} — ${current.toName}',
      onClose: _handleClose,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '[ ${current.writtenDate} → ${current.unlockDate} ] — ${current.toName}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: kMono,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: p.accent,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              constraints: const BoxConstraints(maxHeight: 380),
              decoration: BoxDecoration(
                color: p.bgEdit,
                border: Border.all(color: p.border),
              ),
              child: SingleChildScrollView(
                child: Text(
                  current.content,
                  style: TextStyle(fontFamily: kMono, fontSize: 12, height: 1.5, color: p.fg),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  '${_idx + 1} / ${_letters.length}',
                  style: TextStyle(fontFamily: kMono, fontSize: 11, color: p.fgDim),
                ),
                const Spacer(),
                if (_idx < _letters.length - 1) ...[
                  RetroButton(
                    label: Strings.t('next'),
                    onTap: () => setState(() => _idx++),
                  ),
                  const SizedBox(width: 8),
                ],
                RetroButton(
                  label: Strings.t('due_carry_forward'),
                  primary: true,
                  onTap: _handleClose,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
