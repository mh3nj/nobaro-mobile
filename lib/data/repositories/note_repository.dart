import 'dart:io';
import 'dart:convert';
import 'package:path/path.dart' as p;
import '../../core/constants.dart';
import '../../core/models/note.dart';
import '../../core/utils/crypto_utils.dart';
import '../../core/utils/date_utils.dart';
import '../database/app_paths.dart';

class NoteRepository {
  final AppPaths _paths = AppPaths();

  Future<List<Note>> loadAll() async {
    final dir = Directory(await _paths.notesPath());
    if (!await dir.exists()) return [];
    final notes = <Note>[];
    await for (final f in dir.list()) {
      if (f is File && f.path.endsWith('.json')) {
        try {
          final content = await f.readAsString();
          notes.add(Note.fromJson(Map<String, dynamic>.from(
              (content.isEmpty ? {} : jsonDecode(content)) as Map)));
        } catch (_) {}
      }
    }
    notes.sort((a, b) {
      final c = a.date.compareTo(b.date);
      if (c != 0) return c;
      return a.timeWritten.compareTo(b.timeWritten);
    });
    return notes;
  }

  Future<void> saveNote(Note note) async {
    final dir = Directory(await _paths.notesPath());
    if (!await dir.exists()) await dir.create(recursive: true);
    final file = File(p.join(dir.path, '${note.id}.json'));
    await file.writeAsString(jsonEncode(note.toJson()));
  }

  Future<void> deleteNote(Note note) async {
    final file = File(p.join(await _paths.notesPath(), '${note.id}.json'));
    if (await file.exists()) await file.delete();
  }

  Future<List<Note>> findTodayNotes() async {
    final today = DateHelper.today();
    return (await normalNotes()).where((n) => n.date == today).toList();
  }

  Future<Note?> findToday() async {
    final list = await findTodayNotes();
    return list.isNotEmpty ? list.first : null;
  }

  Future<Note?> findById(String id) async {
    for (final n in await loadAll()) {
      if (n.id == id) return n;
    }
    return null;
  }

  Future<Note?> findByDate(String date) async {
    for (final n in await loadAll()) {
      if (n.noteType == 'normal' && n.date == date) return n;
    }
    return null;
  }

  Future<List<Note>> normalNotes() async {
    return (await loadAll()).where((n) => n.noteType == 'normal').toList();
  }

  Future<List<Note>> findSealedReady() async {
    final now = DateTime.now();
    return (await loadAll()).where((n) {
      if (n.noteType != 'sealed' && n.noteType != 'future') return false;
      if (n.sealedUntil.isEmpty) return false;
      return n.sealedUntil.compareTo(DateHelper.formatDateISO(now)) <= 0;
    }).toList();
  }

  Future<List<Note>> search(String term) async {
    final notes = await normalNotes();
    final t = term.toLowerCase();
    return notes.where((n) =>
      n.content.toLowerCase().contains(t) ||
      n.tags.toLowerCase().contains(t)).toList();
  }

  Future<String> writeExportFile(String filename, String content) async {
    final exportsDir = await _paths.exportsPath();
    final file = File(p.join(exportsDir, filename));
    await file.writeAsString(content);
    return file.path;
  }

  String _plainText(List<Note> normals) {
    final nowTime = DateHelper.nowTime();
    final today = DateHelper.today();
    final lines = <String>[
      '=' * 64,
      '  ${AppConstants.appName} v${AppConstants.appVersion} — ${AppConstants.appTagline}',
      '  Exported: $today at $nowTime',
      '  Total notes: ${normals.length}',
      '=' * 64,
      '',
    ];
    for (final n in normals) {
      lines.add('---[ ${n.date} | ${n.mood} ]---');
      if (n.tags.isNotEmpty) lines.add('Tags: ${n.tags}');
      lines.add('');
      lines.add(n.content);
      lines.add('');
      lines.add('-' * 60);
      lines.add('');
    }
    lines.add('[ END — ${normals.length} notes exported ]');
    return lines.join('\n');
  }

  String buildPlainText(List<Note> notes) {
    final normals = notes.where((n) => n.noteType == 'normal').toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return _plainText(normals);
  }

  Future<String> exportPlainText() async {
    final normals = await normalNotes();
    normals.sort((a, b) => a.date.compareTo(b.date));
    final filename = 'nobaro_notes_${DateHelper.today()}.txt';
    return writeExportFile(filename, _plainText(normals));
  }

  String buildMarkdown(List<Note> notes) {
    final normals = notes.where((n) => n.noteType == 'normal').toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final lines = <String>[
      '# ${AppConstants.appName} — ${AppConstants.appTagline}',
      '',
      '> Exported ${DateHelper.today()} at ${DateHelper.nowTime()} · ${normals.length} notes',
      '',
    ];
    for (final n in normals) {
      lines.add('## ${n.date} ${n.timeWritten.isNotEmpty ? '(${n.timeWritten})' : ''} — `${n.mood}`');
      lines.add('');
      if (n.tags.isNotEmpty) {
        lines.add('**Tags:** ${n.tags}');
        lines.add('');
      }
      lines.add(n.content);
      lines.add('');
      lines.add('---');
      lines.add('');
    }
    return lines.join('\n');
  }

  Future<String> exportMarkdown() async {
    final notes = await normalNotes();
    final filename = 'nobaro_notes_${DateHelper.today()}.md';
    return writeExportFile(filename, buildMarkdown(notes));
  }

  String buildAnnual(String year, List<Note> notes) {
    final normals = notes.where((n) => n.noteType == 'normal').toList();
    final yearNotes = normals.where((n) => n.date.startsWith(year)).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    if (yearNotes.isEmpty) {
      throw StateError('No notes found for $year.');
    }
    final wordCount = yearNotes.fold<int>(0, (s, n) => s + n.wordCount);
    final avgWords = wordCount ~/ yearNotes.length;
    final moodCounts = <String, int>{};
    for (final m in AppConstants.moodSymbols) {
      moodCounts[m] = 0;
    }
    final monthly = <int, int>{};
    for (final n in yearNotes) {
      if (moodCounts.containsKey(n.mood)) moodCounts[n.mood] = moodCounts[n.mood]! + 1;
      final m = int.tryParse(n.date.length >= 7 ? n.date.substring(5, 7) : '') ?? 0;
      monthly[m] = (monthly[m] ?? 0) + 1;
    }
    var longest = yearNotes.first;
    for (final n in yearNotes) {
      if (n.wordCount > longest.wordCount) longest = n;
    }
    String thousands(int n) {
      final s = n.toString();
      final buf = StringBuffer();
      for (int i = 0; i < s.length; i++) {
        if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
        buf.write(s[i]);
      }
      return buf.toString();
    }

    final lines = <String>[
      '=' * 64,
      '  NOBARO — Annual Review for $year',
      '=' * 64,
      '',
      'STATS',
      '-' * 30,
      'Total notes:     ${yearNotes.length}',
      'Total words:     ${thousands(wordCount)}',
      'Avg words/note:  $avgWords',
      '',
      'MOOD BREAKDOWN',
      '-' * 30,
    ];
    for (int i = 0; i < AppConstants.moodSymbols.length; i++) {
      final symbol = AppConstants.moodSymbols[i];
      final name = AppConstants.moodNames[i];
      final cnt = moodCounts[symbol] ?? 0;
      final pct = (cnt * 100) ~/ yearNotes.length;
      lines.add('${name.padRight(12)} $symbol: ${cnt.toString().padLeft(3)} (${pct.toString().padLeft(2)}%)  ${'*' * (cnt > 30 ? 30 : cnt)}');
    }
    lines.addAll(['', 'ENTRIES BY MONTH', '-' * 30]);
    for (int m = 1; m <= 12; m++) {
      final cnt = monthly[m] ?? 0;
      lines.add('${DateHelper.monthName(m).padRight(12)} ${cnt.toString().padLeft(3)}  ${'*' * (cnt > 40 ? 40 : cnt)}');
    }
    lines.addAll([
      '',
      'RECORDS',
      '-' * 30,
      'Longest note: ${longest.wordCount} words on ${DateHelper.friendlyDate(longest.date)}',
      '',
      '=' * 64,
      'FULL ENTRIES',
      '=' * 64,
      '',
    ]);
    for (final n in yearNotes) {
      lines.add('[ ${n.date} | ${n.mood} ]');
      if (n.tags.isNotEmpty) lines.add('  ${n.tags}');
      lines.add(n.content);
      lines.add('-' * 40);
      lines.add('');
    }
    return lines.join('\n');
  }

  Future<String> exportAnnual(String year) async {
    final yr = year.trim();
    final notes = await normalNotes();
    final content = buildAnnual(yr, notes);
    return writeExportFile('nobaro_review_$yr.txt', content);
  }

  String buildEncrypted(String password, List<Note> notes) {
    final normals = notes.where((n) => n.noteType == 'normal').toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final lines = <String>['NOBARO_EXPORT_V1|${DateHelper.today()}'];
    for (final n in normals) {
      lines.addAll([
        '---NOTE---',
        n.date,
        n.mood,
        n.content.replaceAll('\n', '\\n'),
        n.tags,
        '---END---',
      ]);
    }
    final pwHash = CryptoUtils.hashPassword(password);
    final ciphered = CryptoUtils.xorCipher(lines.join('\n'), password);
    return 'NOBARO_ENCRYPTED_V1\n$pwHash\n$ciphered';
  }

  Future<String> exportEncrypted(String password) async {
    final notes = await normalNotes();
    final filename = 'nobaro_backup_${DateHelper.today()}.lne';
    return writeExportFile(filename, buildEncrypted(password, notes));
  }

  Future<void> createBackup() async {
    final backupDir = await _paths.backupsPath();
    final ts = DateTime.now().toIso8601String().replaceAll(':', '-').substring(0, 19);
    final dest = Directory(p.join(backupDir, 'backup_$ts'));
    await dest.create(recursive: true);

    final notesDir = await _paths.notesPath();
    final srcDir = Directory(notesDir);
    if (await srcDir.exists()) {
      await for (final f in srcDir.list()) {
        if (f is File) {
          await f.copy(p.join(dest.path, p.basename(f.path)));
        }
      }
    }
  }
}
