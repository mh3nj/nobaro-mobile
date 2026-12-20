import 'package:flutter/material.dart';
import '../../design/desktop_colors.dart';
import '../../design/retro_modal.dart';
import '../../design/theme_provider.dart';
import '../../core/constants/strings.dart';
import '../../core/utils/date_utils.dart';

class SealResult {
  final String unlockDate;
  final String toName;
  const SealResult({required this.unlockDate, required this.toName});
}

/// Desktop SealLetterModal: default unlock date = today + 30 days,
/// default recipient "Future Me", future-date validation.
class SealLetterDialog extends StatefulWidget {
  const SealLetterDialog({super.key});

  @override
  State<SealLetterDialog> createState() => _SealLetterDialogState();
}

class _SealLetterDialogState extends State<SealLetterDialog> {
  late final TextEditingController _date;
  late final TextEditingController _to;
  String _err = '';

  @override
  void initState() {
    super.initState();
    _date = TextEditingController(
      text: DateHelper.addDays(DateHelper.today(), 30),
    );
    _to = TextEditingController(text: 'Future Me');
  }

  @override
  void dispose() {
    _date.dispose();
    _to.dispose();
    super.dispose();
  }

  void _submit() {
    final unlock = _date.text.trim();
    if (!DateHelper.isValidIsoDate(unlock) || unlock.compareTo(DateHelper.today()) <= 0) {
      setState(() => _err = Strings.t('seal_future_err'));
      return;
    }
    final name = _to.text.trim().isEmpty ? 'Future Me' : _to.text.trim();
    Navigator.of(context).pop(SealResult(unlockDate: unlock, toName: name));
  }

  @override
  Widget build(BuildContext context) {
    final p = DesktopColors.of(NobaroTheme.of(context).name);
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 60),
      child: Container(
        decoration: BoxDecoration(
          color: p.bg,
          border: Border.all(color: p.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: p.bgHeader,
                border: Border(bottom: BorderSide(color: p.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      Strings.t('seal_title'),
                      style: TextStyle(
                        fontFamily: kMono,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: p.accent,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: p.bgBtn,
                        border: Border.all(color: p.border),
                      ),
                      child: Text('[X]', style: TextStyle(fontFamily: kMono, fontSize: 11, color: p.fg)),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    Strings.t('seal_until_date'),
                    style: TextStyle(fontFamily: kMono, fontSize: 11, color: p.fgDim),
                  ),
                  const SizedBox(height: 5),
                  RetroInput(
                    controller: _date,
                    placeholder: 'YYYY-MM-DD',
                    onChanged: (_) => setState(() => _err = ''),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    Strings.t('seal_to_label'),
                    style: TextStyle(fontFamily: kMono, fontSize: 11, color: p.fgDim),
                  ),
                  const SizedBox(height: 5),
                  RetroInput(controller: _to),
                  if (_err.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      _err,
                      style: const TextStyle(fontFamily: kMono, fontSize: 11, color: Color(0xFFFF5555)),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      RetroButton(label: Strings.t('cancel'), onTap: () => Navigator.of(context).pop()),
                      const SizedBox(width: 8),
                      RetroButton(
                        label: Strings.t('seal_btn'),
                        primary: true,
                        onTap: _submit,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

