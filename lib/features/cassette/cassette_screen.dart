import 'dart:async';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import '../../design/desktop_colors.dart';
import '../../design/retro_modal.dart';
import '../../design/theme_provider.dart';
import '../../core/constants/strings.dart';
import '../../core/models/note.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/id_generator.dart';
import '../../core/utils/sound_manager.dart';
import '../../data/database/app_paths.dart';

const String _cassetteArt = ''' ____________________________________
/|..................................|\\
||  NOBARO TDK-90   %STATUS%  ||
||  %REEL%═══════════════%REEL%   %TIME%        ||
||__________/:::::::::::::\\_________|''';

class CassetteScreen extends StatefulWidget {
  const CassetteScreen({super.key});

  @override
  State<CassetteScreen> createState() => _CassetteScreenState();
}

class _CassetteScreenState extends State<CassetteScreen> {
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();
  bool _recording = false;
  int _halfSeconds = 0;
  int _tick = 0;
  String? _audioPath;
  String _error = '';
  String _capturedAt = '';
  bool _playing = false;
  Timer? _timer;
  StreamSubscription<void>? _completeSub;

  @override
  void initState() {
    super.initState();
    _completeSub = _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playing = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _completeSub?.cancel();
    if (_recording) {
      _recorder.cancel();
    }
    _recorder.dispose();
    _player.dispose();
    super.dispose();
  }

  Future<void> _startRec() async {
    setState(() => _error = '');
    try {
      final has = await _recorder.hasPermission();
      if (!has) {
        if (mounted) {
          setState(() => _error = 'Microphone permission unavailable in this browser context.');
        }
        return;
      }
      final dir = await getTemporaryDirectory();
      final stamp = DateHelper.nowTime().replaceAll(':', '');
      _capturedAt = stamp;
      final path = p.join(dir.path, 'nobaro_cassette_$stamp.m4a');
      await _recorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: path,
      );
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(milliseconds: 500), (_) {
        if (!mounted) return;
        setState(() {
          _halfSeconds++;
          _tick++;
        });
      });
      if (mounted) {
        setState(() {
          _recording = true;
          _halfSeconds = 0;
          _tick = 0;
          _audioPath = null;
          _playing = false;
        });
      }
      await _player.stop();
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Microphone permission unavailable in this browser context.');
      }
    }
  }

  Future<void> _stopRec() async {
    _timer?.cancel();
    String? path;
    try {
      path = await _recorder.stop();
    } catch (_) {
      path = null;
    }
    if (mounted) {
      setState(() {
        _recording = false;
        if (path != null && path.isNotEmpty) _audioPath = path;
      });
    }
  }

  Future<void> _togglePlay() async {
    final path = _audioPath;
    if (path == null) return;
    if (_playing) {
      await _player.stop();
      if (mounted) setState(() => _playing = false);
    } else {
      try {
        await _player.play(DeviceFileSource(path));
        if (mounted) setState(() => _playing = true);
      } catch (_) {
        if (mounted) setState(() => _playing = false);
      }
    }
  }

  Future<void> _attachToNote() async {
    final path = _audioPath;
    if (path == null) return;
    final elapsedSec = _halfSeconds ~/ 2;
    final stamp = _capturedAt.isNotEmpty
        ? _capturedAt
        : DateHelper.nowTime().replaceAll(':', '');
    // Move the recording out of the temp dir so the attached tape persists.
    String storedPath = path;
    try {
      final mediaDir = await AppPaths().mediaPath();
      final dest = p.join(mediaDir, 'cassette_$stamp.m4a');
      final copied = await File(path).copy(dest);
      storedPath = copied.path;
    } catch (_) {}
    final media = MediaRef(
      id: IdGenerator.generateNoteId(),
      name: 'cassette_$stamp.m4a',
      path: storedPath,
      mediaType: 'audio',
      mimeType: 'audio/mp4',
      caption: 'Voice Tape (${elapsedSec}s)',
    );
    SoundManager.playAttach();
    if (mounted) Navigator.of(context).pop(media);
  }

  @override
  Widget build(BuildContext context) {
    final p = DesktopColors.of(NobaroTheme.of(context).name);
    final elapsedSec = _halfSeconds ~/ 2;
    final mm = (elapsedSec ~/ 60).toString().padLeft(2, '0');
    final ss = (elapsedSec % 60).toString().padLeft(2, '0');
    const reels = ['◐', '◓', '◑', '◒'];
    final reel = _recording ? reels[_tick % 4] : '◉';
    final art = _cassetteArt
        .replaceAll('%STATUS%', _recording ? '[ ● REC ]' : '[  IDLE ]')
        .replaceAll('%REEL%', reel)
        .replaceAll('%TIME%', '$mm:$ss');

    return RetroModal(
      title: Strings.t('cassette_title'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.bgEdit,
                border: Border.all(color: p.border),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  art,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    fontFamily: kMono,
                    fontSize: 11,
                    height: 1.2,
                    color: p.accent,
                  ),
                ),
              ),
            ),
            if (_error.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                _error,
                style: const TextStyle(fontFamily: kMono, fontSize: 11, color: Color(0xFFFF5555)),
              ),
            ],
            if (_audioPath != null && !_recording) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  RetroButton(
                    label: _playing ? '■ STOP' : '▶ PLAY',
                    onTap: _togglePlay,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${_capturedAt.isEmpty ? 'cassette_rec.m4a' : 'cassette_$_capturedAt.m4a'}  ($_capturedAt)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontFamily: kMono, fontSize: 10, color: p.fgDim),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                if (!_recording)
                  RetroButton(
                    label: Strings.t('cassette_rec'),
                    background: p.bgBtnSel,
                    borderColor: const Color(0xFFFF5555),
                    textColor: const Color(0xFFFF5555),
                    onTap: _startRec,
                  )
                else
                  RetroButton(
                    label: Strings.t('cassette_stop'),
                    primary: true,
                    onTap: _stopRec,
                  ),
                const Spacer(),
                RetroButton(
                  label: Strings.t('cancel'),
                  onTap: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 8),
                RetroButton(
                  label: Strings.t('cassette_attach'),
                  primary: true,
                  onTap: _audioPath != null ? _attachToNote : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
