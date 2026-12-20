import 'package:flutter/material.dart';
import '../../design/desktop_colors.dart';
import '../../design/retro_modal.dart';
import '../../design/theme_provider.dart';
import '../../core/constants.dart';
import '../../core/constants/strings.dart';
import '../../core/models/note.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/pahlavi_calendar.dart';
import '../../data/session_state.dart';
import '../../router/app_router.dart';

class YearPixelsScreen extends StatefulWidget {
  const YearPixelsScreen({super.key});

  @override
  State<YearPixelsScreen> createState() => _YearPixelsScreenState();
}

class _YearPixelsScreenState extends State<YearPixelsScreen> {
  final SessionState _session = SessionState();
  bool _loading = true;
  bool _usePahlavi = false;
  List<Note> _notes = [];
  String? _hoveredDate;
  Note? _hoveredNote;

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
        _usePahlavi = _session.player.usePahlavi;
        _loading = false;
      });
    }
  }

  void _select(String ds, Note? note) {
    setState(() {
      _hoveredDate = ds;
      _hoveredNote = note;
    });
    if (note != null) {
      Navigator.of(context).pushReplacementNamed(AppRouter.editor, arguments: note);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = DesktopColors.of(NobaroTheme.of(context).name);
    if (_loading) {
      return RetroModal(title: Strings.t('pixels_title'), child: const RetroLoading());
    }

    final dateMap = <String, Note>{};
    for (final n in _notes) {
      dateMap[n.date] = n;
    }
    final today = DateTime.now();
    final days = List.generate(365, (i) {
      final d = DateTime(today.year, today.month, today.day - (364 - i));
      final ds = DateHelper.formatDateISO(d);
      return MapEntry(ds, dateMap[ds]);
    });

    return RetroModal(
      title: Strings.t('pixels_title'),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '[ ${Strings.t('pixels_header')} ]',
                  style: TextStyle(
                    fontFamily: kMono,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: p.accent,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    for (final symbol in AppConstants.moodSymbols)
                      Text(
                        '█ $symbol ${DesktopColors.moodLabel(symbol)}',
                        style: TextStyle(
                          fontFamily: kMono,
                          fontSize: 10,
                          color: DesktopColors.mood(symbol),
                        ),
                      ),
                    Text(
                      '░ ${Strings.t('pixels_empty')}',
                      style: TextStyle(fontFamily: kMono, fontSize: 10, color: p.fgDim),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 14),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: p.bgEdit,
                border: Border.all(color: p.border),
              ),
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 17,
                  mainAxisExtent: 16,
                  crossAxisSpacing: 3,
                  mainAxisSpacing: 3,
                ),
                itemCount: days.length,
                itemBuilder: (context, i) {
                  final entry = days[i];
                  final note = entry.value;
                  final color = note != null ? DesktopColors.mood(note.mood) : p.bgBtn;
                  return GestureDetector(
                    onTap: () => _select(entry.key, note),
                    onLongPress: () => setState(() {
                      _hoveredDate = entry.key;
                      _hoveredNote = note;
                    }),
                    child: Center(
                      child: Text(
                        note != null ? '█' : '░',
                        style: TextStyle(fontFamily: kMono, fontSize: 12, height: 1, color: color),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.all(14),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            constraints: const BoxConstraints(minHeight: 42),
            decoration: BoxDecoration(
              color: p.bgHeader,
              border: Border.all(color: p.border),
            ),
            child: _hoveredDate == null
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      Strings.t('pixels_hint'),
                      style: TextStyle(fontFamily: kMono, fontSize: 11, color: p.fgDim),
                    ),
                  )
                : Row(
                    children: [
                      Text(
                        _usePahlavi
                            ? '${PahlaviCalendar.isoToPahlaviString(_hoveredDate!)} ($_hoveredDate)'
                            : '${DateHelper.friendlyDate(_hoveredDate!)} ($_hoveredDate)',
                        style: TextStyle(
                          fontFamily: kMono,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: p.accent,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _hoveredNote != null
                              ? '${_hoveredNote!.mood}  ${_hoveredNote!.content.replaceAll('\n', ' ').substring(0, _hoveredNote!.content.length > 70 ? 70 : _hoveredNote!.content.length)}'
                              : Strings.t('pixels_no_entry'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: kMono,
                            fontSize: 11,
                            color: _hoveredNote != null
                                ? DesktopColors.mood(_hoveredNote!.mood)
                                : p.fgDim,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
