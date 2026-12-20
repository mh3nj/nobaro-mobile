import 'package:flutter/material.dart';
import '../../design/desktop_colors.dart';
import '../../design/retro_modal.dart';
import '../../design/theme_provider.dart';
import '../../core/constants/strings.dart';
import '../../data/session_state.dart';

const Set<String> _stopWords = {
  'i', 'a', 'the', 'and', 'to', 'of', 'in', 'is', 'it', 'was', 'that', 'my', 'me',
  'he', 'she', 'we', 'you', 'they', 'this', 'on', 'at', 'for', 'with', 'are', 'be',
  'as', 'had', 'so', 'but', 'not', 'or', 'an', 'his', 'her', 'have', 'has', 'do',
  'did', 'from', 'by', 'up', 'if', 'just', 'like', 'one', 'all', 'can', 'get', 'out',
  'no', 'its', 'about', 'into', 'then',
};

class WordFreqScreen extends StatefulWidget {
  const WordFreqScreen({super.key});

  @override
  State<WordFreqScreen> createState() => _WordFreqScreenState();
}

class _WordFreqScreenState extends State<WordFreqScreen> {
  final SessionState _session = SessionState();
  bool _loading = true;
  List<MapEntry<String, int>> _top = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await _session.initialize();
    final notes = await _session.noteRepo.normalNotes();
    final counts = <String, int>{};
    final regex = RegExp(r'[\p{L}]{2,}', unicode: true);
    for (final n in notes) {
      if (n.noteType != 'normal') continue;
      final words = regex.allMatches(n.content.toLowerCase()).map((m) => m.group(0)!).toList();
      for (final w in words) {
        if (_stopWords.contains(w)) continue;
        counts[w] = (counts[w] ?? 0) + 1;
      }
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (mounted) {
      setState(() {
        _top = sorted.take(20).toList();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = DesktopColors.of(NobaroTheme.of(context).name);
    if (_loading) {
      return RetroModal(title: Strings.t('word_freq'), child: const RetroLoading());
    }
    final maxCnt = _top.isNotEmpty ? _top.first.value : 1;
    return RetroModal(
      title: Strings.t('word_freq'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              Strings.t('word_freq'),
              style: TextStyle(
                fontFamily: kMono,
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: p.accent,
              ),
            ),
            const SizedBox(height: 12),
            if (_top.isEmpty)
              Expanded(
                child: Center(
                  child: Text(
                    Strings.t('no_notes'),
                    style: TextStyle(fontFamily: kMono, fontSize: 12, color: p.fgDim),
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.separated(
                  itemCount: _top.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 6),
                  itemBuilder: (context, i) {
                    final e = _top[i];
                    final pct = (e.value * 100 / (maxCnt <= 0 ? 1 : maxCnt)).round();
                    return Row(
                      children: [
                        SizedBox(
                          width: 112,
                          child: Text(
                            '${(i + 1).toString().padLeft(2, ' ')}. ${e.key}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontFamily: kMono, fontSize: 11, color: p.fg),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            height: 16,
                            color: p.bgEdit,
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: (pct / 100).clamp(0.0, 1.0),
                              child: Container(color: p.border),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 32,
                          child: Text(
                            '${e.value}',
                            textAlign: TextAlign.right,
                            style: TextStyle(fontFamily: kMono, fontSize: 11, color: p.fgDim),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
