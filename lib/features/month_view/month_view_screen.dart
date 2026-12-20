import 'package:flutter/material.dart';
import '../../design/desktop_colors.dart';
import '../../design/retro_modal.dart';
import '../../design/theme_provider.dart';
import '../../core/constants/strings.dart';
import '../../core/models/note.dart';
import '../../core/utils/date_utils.dart';
import '../../data/session_state.dart';
import '../../router/app_router.dart';

class MonthViewScreen extends StatefulWidget {
  const MonthViewScreen({super.key});

  @override
  State<MonthViewScreen> createState() => _MonthViewScreenState();
}

class _MonthViewScreenState extends State<MonthViewScreen> {
  final SessionState _session = SessionState();
  bool _loading = true;
  List<Note> _matched = [];
  int _curMonth = 1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await _session.initialize();
    _curMonth = DateTime.now().month;
    final notes = await _session.noteRepo.normalNotes();
    final matched = notes.where((n) {
      if (n.date.length < 7) return false;
      return int.tryParse(n.date.substring(5, 7)) == _curMonth;
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    if (mounted) {
      setState(() {
        _matched = matched;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = DesktopColors.of(NobaroTheme.of(context).name);
    final title = '${Strings.t('on_this_month')} (${DateHelper.monthName(_curMonth)})';
    if (_loading) {
      return RetroModal(title: title, child: const RetroLoading());
    }
    return RetroModal(
      title: title,
      child: _matched.isEmpty
          ? Center(
              child: Text(
                Strings.t('no_notes'),
                style: TextStyle(fontFamily: kMono, fontSize: 12, color: p.fgDim),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(14),
              itemCount: _matched.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final n = _matched[i];
                final color = DesktopColors.mood(n.mood);
                return GestureDetector(
                  onTap: () => Navigator.of(context)
                      .pushReplacementNamed(AppRouter.editor, arguments: n),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: p.bgEdit,
                      border: Border.all(color: p.border),
                    ),
                    child: RichText(
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      text: TextSpan(
                        style: TextStyle(fontFamily: kMono, fontSize: 11, color: color),
                        children: [
                          TextSpan(
                            text: '${DateHelper.friendlyDate(n.date)} ${n.mood}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          TextSpan(
                            text: ' — ${n.content.length > 75 ? n.content.substring(0, 75) : n.content}'
                                .replaceAll('\n', ' '),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
