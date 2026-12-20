import 'package:flutter/material.dart';
import '../../design/desktop_colors.dart';
import '../../design/retro_modal.dart';
import '../../design/theme_provider.dart';
import '../../core/constants/strings.dart';
import '../../core/models/note.dart';
import '../../core/utils/date_utils.dart';
import '../../data/session_state.dart';
import '../../router/app_router.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final SessionState _session = SessionState();
  List<Note> _notes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await _session.initialize();
    final notes = await _session.noteRepo.normalNotes();
    notes.sort((a, b) {
      final ka = '${b.date} ${b.timeWritten}';
      final kb = '${a.date} ${a.timeWritten}';
      return ka.compareTo(kb);
    });
    if (mounted) {
      setState(() {
        _notes = notes;
        _loading = false;
      });
    }
  }

  void _open(Note n) {
    Navigator.of(context).pushReplacementNamed(AppRouter.editor, arguments: n);
  }

  @override
  Widget build(BuildContext context) {
    final p = DesktopColors.of(NobaroTheme.of(context).name);
    return RetroModal(
      title: Strings.t('history'),
      child: _loading
          ? const RetroLoading()
          : _notes.isEmpty
              ? Center(
                  child: Text(
                    Strings.t('no_notes'),
                    style: TextStyle(fontFamily: kMono, fontSize: 12, color: p.fgDim),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: _notes.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 6),
                  itemBuilder: (context, i) {
                    final n = _notes[i];
                    return GestureDetector(
                      onTap: () => _open(n),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: p.bgEdit,
                          border: Border.all(color: p.border),
                        ),
                        child: Row(
                          children: [
                            Text(
                              DateHelper.friendlyDate(n.date),
                              style: TextStyle(
                                fontFamily: kMono,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: DesktopColors.mood(n.mood),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              n.mood,
                              style: TextStyle(fontFamily: kMono, fontSize: 12, color: DesktopColors.mood(n.mood)),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                n.content.replaceAll('\n', ' '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: kMono,
                                  fontSize: 12,
                                  color: DesktopColors.mood(n.mood).withValues(alpha: 0.85),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
