import 'package:flutter/material.dart';
import '../../design/desktop_colors.dart';
import '../../design/retro_modal.dart';
import '../../design/theme_provider.dart';
import '../../core/constants/strings.dart';
import '../../core/models/note.dart';
import '../../core/utils/date_utils.dart';
import '../../data/session_state.dart';

class LinkThreadScreen extends StatefulWidget {
  final String? currentNoteId;
  final String? currentLinkedId;
  const LinkThreadScreen({super.key, this.currentNoteId, this.currentLinkedId});

  @override
  State<LinkThreadScreen> createState() => _LinkThreadScreenState();
}

class _LinkThreadScreenState extends State<LinkThreadScreen> {
  final SessionState _session = SessionState();
  final TextEditingController _filter = TextEditingController();
  bool _loading = true;
  List<Note> _all = [];
  bool _usePahlavi = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _filter.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    await _session.initialize();
    final notes = await _session.noteRepo.normalNotes();
    if (mounted) {
      setState(() {
        _all = notes;
        _usePahlavi = _session.player.usePahlavi;
        _loading = false;
      });
    }
  }

  List<Note> get _filtered {
    final f = _filter.text;
    return _all
        .where((n) => n.noteType == 'normal' && n.id != widget.currentNoteId)
        .where((n) =>
            f.trim().isEmpty ||
            n.content.toLowerCase().contains(f.toLowerCase()) ||
            n.date.contains(f.trim()))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  @override
  Widget build(BuildContext context) {
    final p = DesktopColors.of(NobaroTheme.of(context).name);
    if (_loading) {
      return RetroModal(title: Strings.t('link_modal_title'), child: const RetroLoading());
    }
    final notes = _filtered;
    return RetroModal(
      title: Strings.t('link_modal_title'),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: RetroInput(
                    controller: _filter,
                    placeholder: Strings.t('link_filter_placeholder'),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                if (widget.currentLinkedId != null && widget.currentLinkedId!.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  RetroButton(
                    label: Strings.t('unlink_btn'),
                    textColor: const Color(0xFFFF5555),
                    onTap: () => Navigator.of(context).pop(''),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              itemCount: notes.length,
              separatorBuilder: (_, __) => const SizedBox(height: 5),
              itemBuilder: (context, i) {
                final n = notes[i];
                final selected = n.id == widget.currentLinkedId;
                final color = selected ? p.selectFg : DesktopColors.mood(n.mood);
                return GestureDetector(
                  onTap: () => Navigator.of(context).pop(n.id),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected ? p.selectBg : p.bgEdit,
                      border: Border.all(color: p.border),
                    ),
                    child: Row(
                      children: [
                        Text(
                          DateHelper.friendlyDate(n.date, usePahlavi: _usePahlavi),
                          style: TextStyle(
                            fontFamily: kMono,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(n.mood, style: TextStyle(fontFamily: kMono, fontSize: 11, color: color)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            n.content.replaceAll('\n', ' '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: kMono,
                              fontSize: 11,
                              color: color.withValues(alpha: 0.85),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
