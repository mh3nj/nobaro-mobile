import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../design/desktop_colors.dart';
import '../../design/retro_modal.dart';
import '../../design/theme_provider.dart';
import '../../core/constants.dart';
import '../../core/constants/strings.dart';
import '../../core/utils/crypto_utils.dart';
import '../../core/utils/date_utils.dart';
import '../../data/session_state.dart';

class ExportScreen extends StatefulWidget {
  final String initialMode;
  const ExportScreen({super.key, this.initialMode = 'plain'});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  final SessionState _session = SessionState();
  late String _mode;
  final _pw1 = TextEditingController();
  final _pw2 = TextEditingController();
  final _decryptPw = TextEditingController();
  late final TextEditingController _year;
  String _decryptedText = '';
  String _msg = '';
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    _year = TextEditingController(text: '${DateTime.now().year}');
  }

  @override
  void dispose() {
    _pw1.dispose();
    _pw2.dispose();
    _decryptPw.dispose();
    _year.dispose();
    super.dispose();
  }

  Future<void> _doPlainExport() async {
    final notes = await _session.noteRepo.normalNotes();
    notes.sort((a, b) => a.date.compareTo(b.date));
    final filename = 'nobaro_notes_${DateHelper.today()}.txt';
    await _session.noteRepo.writeExportFile(
      filename,
      _session.noteRepo.buildPlainText(notes),
    );
    if (mounted) setState(() => _msg = 'Exported ${notes.length} notes to .txt');
  }

  Future<void> _doMarkdownExport() async {
    final notes = await _session.noteRepo.normalNotes();
    notes.sort((a, b) => a.date.compareTo(b.date));
    final filename = 'nobaro_notes_${DateHelper.today()}.md';
    await _session.noteRepo.writeExportFile(
      filename,
      _session.noteRepo.buildMarkdown(notes),
    );
    if (mounted) setState(() => _msg = '✓ ${notes.length} (.md)');
  }

  Future<void> _doEncryptedExport() async {
    if (_pw1.text.isEmpty) {
      setState(() => _msg = 'Enter a password.');
      return;
    }
    if (_pw1.text != _pw2.text) {
      setState(() => _msg = 'Passwords do not match.');
      return;
    }
    final notes = await _session.noteRepo.normalNotes();
    notes.sort((a, b) => a.date.compareTo(b.date));
    final filename = 'nobaro_backup_${DateHelper.today()}.lne';
    await _session.noteRepo.writeExportFile(
      filename,
      _session.noteRepo.buildEncrypted(_pw1.text, notes),
    );
    if (mounted) {
      setState(() => _msg = 'Encrypted ${notes.length} notes (.lne). Keep your password safe!');
    }
  }

  Future<void> _handleDecryptFile() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        withData: true,
        type: FileType.any,
      );
      if (result == null || result.files.isEmpty) {
        if (mounted) setState(() => _busy = false);
        return;
      }
      final f = result.files.single;
      String text;
      if (f.bytes != null) {
        text = utf8.decode(f.bytes!, allowMalformed: true);
      } else if (f.path != null) {
        text = await File(f.path!).readAsString();
      } else {
        if (mounted) setState(() {
          _msg = 'Invalid .lne file format.';
          _busy = false;
        });
        return;
      }
      final dec = CryptoUtils.decryptLne(text, _decryptPw.text);
      if (!mounted) return;
      setState(() {
        _busy = false;
        if (dec.error != null) {
          _msg = dec.error!;
        } else {
          _decryptedText = dec.text ?? '';
          _msg = 'Decrypted successfully!';
        }
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _msg = 'Invalid .lne file format.';
        });
      }
    }
  }

  String _thousands(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  Future<void> _doAnnualReview() async {
    final yr = _year.text.trim();
    final notes = await _session.noteRepo.normalNotes();
    final yearNotes = notes.where((n) => n.date.startsWith(yr)).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    if (yearNotes.isEmpty) {
      setState(() => _msg = 'No notes found for $yr.');
      return;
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
    final lines = <String>[
      '=' * 64,
      '  NOBARO — Annual Review for $yr',
      '=' * 64,
      '',
      'STATS',
      '-' * 30,
      'Total notes:     ${yearNotes.length}',
      'Total words:     ${_thousands(wordCount)}',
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
    await _session.noteRepo.writeExportFile('nobaro_review_$yr.txt', lines.join('\n'));
    if (mounted) setState(() => _msg = 'Annual review for $yr downloaded!');
  }

  @override
  Widget build(BuildContext context) {
    final p = DesktopColors.of(NobaroTheme.of(context).name);
    const tabs = [
      ['plain', 'export_plain'],
      ['markdown', 'export_md'],
      ['encrypted', 'export_encrypted'],
      ['decrypt', 'export_decrypt'],
      ['annual', 'annual_review'],
    ];

    return RetroModal(
      title: Strings.t('export'),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: p.bgHeader,
              border: Border(bottom: BorderSide(color: p.border)),
            ),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final tab in tabs)
                  RetroButton(
                    label: Strings.t(tab[1]),
                    active: _mode == tab[0],
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    onTap: () => setState(() {
                      _mode = tab[0];
                      _msg = '';
                    }),
                  ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_mode == 'plain') ...[
                    _desc(p, Strings.t('export_plain_desc')),
                    const SizedBox(height: 12),
                    RetroButton(label: Strings.t('dl_plain_btn'), primary: true, onTap: _doPlainExport),
                  ],
                  if (_mode == 'markdown') ...[
                    _desc(p, Strings.t('export_md_desc')),
                    const SizedBox(height: 12),
                    RetroButton(label: Strings.t('dl_md_btn'), primary: true, onTap: _doMarkdownExport),
                  ],
                  if (_mode == 'encrypted') ...[
                    _desc(p, Strings.t('export_enc_desc')),
                    const SizedBox(height: 10),
                    RetroInput(
                      controller: _pw1,
                      obscureText: true,
                      placeholder: Strings.t('password_new'),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 8),
                    RetroInput(
                      controller: _pw2,
                      obscureText: true,
                      placeholder: Strings.t('password_confirm'),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 12),
                    RetroButton(label: Strings.t('dl_enc_btn'), primary: true, onTap: _doEncryptedExport),
                  ],
                  if (_mode == 'decrypt') ...[
                    _desc(p, Strings.t('export_dec_desc')),
                    const SizedBox(height: 10),
                    RetroInput(
                      controller: _decryptPw,
                      obscureText: true,
                      placeholder: Strings.t('password_prompt'),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 10),
                    RetroButton(
                      label: _busy ? '...' : 'Choose .lne file',
                      onTap: _busy ? null : _handleDecryptFile,
                    ),
                    if (_decryptedText.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        constraints: const BoxConstraints(maxHeight: 220),
                        decoration: BoxDecoration(
                          color: p.bgEdit,
                          border: Border.all(color: p.border),
                        ),
                        child: SingleChildScrollView(
                          child: Text(
                            _decryptedText,
                            style: TextStyle(fontFamily: kMono, fontSize: 11, color: p.fg),
                          ),
                        ),
                      ),
                    ],
                  ],
                  if (_mode == 'annual') ...[
                    _desc(p, Strings.t('export_ann_label')),
                    const SizedBox(height: 8),
                    RetroInput(controller: _year, width: 120, keyboardType: TextInputType.number),
                    const SizedBox(height: 12),
                    RetroButton(label: Strings.t('dl_ann_btn'), primary: true, onTap: _doAnnualReview),
                  ],
                  if (_msg.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      _msg,
                      style: TextStyle(fontFamily: kMono, fontSize: 11, color: p.accent),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _desc(DesktopColors p, String text) => Text(
        text,
        style: TextStyle(fontFamily: kMono, fontSize: 11, height: 1.4, color: p.fgDim),
      );
}
