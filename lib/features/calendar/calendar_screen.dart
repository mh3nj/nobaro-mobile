import 'package:flutter/material.dart';
import '../../design/desktop_colors.dart';
import '../../design/retro_modal.dart';
import '../../design/theme_provider.dart';
import '../../core/constants/strings.dart';
import '../../core/models/note.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/pahlavi_calendar.dart';
import '../../data/session_state.dart';
import '../../router/app_router.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final SessionState _session = SessionState();
  bool _loading = true;
  List<Note> _notes = [];
  bool _isPahlavi = false;
  late int _year;
  late int _month;
  late int _pYear;
  late int _pMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _year = now.year;
    _month = now.month;
    final p = PahlaviCalendar.gregorianToPahlavi(now.year, now.month, now.day);
    _pYear = p[0];
    _pMonth = p[1];
    _load();
  }

  Future<void> _load() async {
    await _session.initialize();
    final notes = await _session.noteRepo.normalNotes();
    if (mounted) {
      setState(() {
        _notes = notes;
        _isPahlavi = _session.player.usePahlavi;
        _loading = false;
      });
    }
  }

  void _prev() {
    setState(() {
      if (_isPahlavi) {
        if (_pMonth == 1) {
          _pMonth = 12;
          _pYear--;
        } else {
          _pMonth--;
        }
      } else if (_month == 1) {
        _month = 12;
        _year--;
      } else {
        _month--;
      }
    });
  }

  void _next() {
    setState(() {
      if (_isPahlavi) {
        if (_pMonth == 12) {
          _pMonth = 1;
          _pYear++;
        } else {
          _pMonth++;
        }
      } else if (_month == 12) {
        _month = 1;
        _year++;
      } else {
        _month++;
      }
    });
  }

  void _open(Note n) {
    Navigator.of(context).pushReplacementNamed(AppRouter.editor, arguments: n);
  }

  @override
  Widget build(BuildContext context) {
    final p = DesktopColors.of(NobaroTheme.of(context).name);
    if (_loading) {
      return RetroModal(title: Strings.t('calendar'), child: const RetroLoading());
    }

    int startOffset;
    int totalDays;
    String heading;
    if (_isPahlavi) {
      final g = PahlaviCalendar.pahlaviToGregorian(_pYear, _pMonth, 1);
      startOffset = DateHelper.dayOfWeekIso(g[0], g[1], g[2]);
      totalDays = PahlaviCalendar.daysInMonth(_pYear, _pMonth);
      heading = '${PahlaviCalendar.monthName(_pMonth)} $_pYear';
    } else {
      startOffset = DateHelper.dayOfWeekIso(_year, _month, 1);
      totalDays = DateHelper.daysInMonth(_year, _month);
      heading = '${DateHelper.monthName(_month)} $_year';
    }

    final todayStr = DateHelper.today();
    final dateNotes = <String, List<Note>>{};
    for (final n in _notes) {
      dateNotes.putIfAbsent(n.date, () => []).add(n);
    }

    final cells = <int?>[
      ...List<int?>.filled(startOffset, null),
      ...List<int>.generate(totalDays, (i) => i + 1),
    ];

    return RetroModal(
      title: Strings.t('calendar'),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: p.border)),
            ),
            child: Row(
              children: [
                RetroButton(label: Strings.t('prev'), onTap: _prev),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        heading,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: kMono,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: p.accent,
                        ),
                      ),
                      const SizedBox(height: 4),
                      GestureDetector(
                        onTap: () => setState(() => _isPahlavi = !_isPahlavi),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: _isPahlavi ? p.bgBtnSel : p.bgBtn,
                            border: Border.all(color: p.border),
                          ),
                          child: Text(
                            _isPahlavi ? Strings.t('pahlavi_label') : Strings.t('gregorian_label'),
                            style: TextStyle(
                              fontFamily: kMono,
                              fontSize: 10,
                              color: _isPahlavi ? p.accent : p.fgDim,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                RetroButton(label: Strings.t('next'), onTap: _next),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    children: [
                      for (final d in ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'])
                        Expanded(
                          child: Text(
                            d,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontFamily: kMono, fontSize: 11, color: p.fgDim),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: GridView.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 7,
                        mainAxisExtent: 56,
                        crossAxisSpacing: 5,
                        mainAxisSpacing: 5,
                      ),
                      itemCount: cells.length,
                      itemBuilder: (context, idx) {
                        final day = cells[idx];
                        if (day == null) return const SizedBox.shrink();
                        String ds;
                        if (_isPahlavi) {
                          final g = PahlaviCalendar.pahlaviToGregorian(_pYear, _pMonth, day);
                          ds = '${g[0]}-${g[1].toString().padLeft(2, '0')}-${g[2].toString().padLeft(2, '0')}';
                        } else {
                          ds = '$_year-${_month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
                        }
                        final dayNotes = dateNotes[ds] ?? const <Note>[];
                        final first = dayNotes.isNotEmpty ? dayNotes.first : null;
                        final mood = first?.mood ?? '';
                        final moodColor = mood.isNotEmpty ? DesktopColors.mood(mood) : p.fgDim;
                        final isToday = ds == todayStr;
                        return GestureDetector(
                          onTap: first == null ? null : () => _open(first),
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: first != null ? p.bgBtn : p.bgEdit,
                              border: Border.all(
                                color: isToday ? p.accent : p.border.withValues(alpha: 0.4),
                                width: isToday ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '$day',
                                  style: TextStyle(
                                    fontFamily: kMono,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: moodColor,
                                  ),
                                ),
                                const Spacer(),
                                if (mood.isNotEmpty)
                                  Row(
                                    children: [
                                      Text(
                                        mood,
                                        style: TextStyle(fontFamily: kMono, fontSize: 10, color: moodColor),
                                      ),
                                      const Spacer(),
                                      if (dayNotes.length > 1)
                                        Text(
                                          '×${dayNotes.length}',
                                          style: TextStyle(fontFamily: kMono, fontSize: 9, color: p.fgDim),
                                        ),
                                    ],
                                  ),
                                if (mood.isNotEmpty)
                                  Container(height: 4, width: double.infinity, color: moodColor),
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
        ],
      ),
    );
  }
}
