import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/constants.dart';
import '../../core/constants/strings.dart';
import '../../core/utils/crypto_utils.dart';
import '../../core/utils/sound_manager.dart';
import '../../design/desktop_colors.dart';
import '../../design/theme_provider.dart';

/// Desktop `PasswordGate` (ToolModals.tsx): full-screen opaque lock screen
/// shown above the whole app while `player.has_password` is true and the
/// session has not been unlocked yet. Opened via djb2 hash match.
class PasswordGate extends StatefulWidget {
  final int expectedHash;
  final VoidCallback onUnlock;

  const PasswordGate({
    super.key,
    required this.expectedHash,
    required this.onUnlock,
  });

  @override
  State<PasswordGate> createState() => _PasswordGateState();
}

class _PasswordGateState extends State<PasswordGate> {
  final TextEditingController _pw = TextEditingController();
  String _err = '';

  @override
  void dispose() {
    _pw.dispose();
    super.dispose();
  }

  void _submit() {
    if (CryptoUtils.hashPassword(_pw.text) == widget.expectedHash) {
      SoundManager.playPasswordOk();
      widget.onUnlock();
    } else {
      SoundManager.playPasswordFail();
      setState(() {
        _err = Strings.t('password_wrong');
        _pw.text = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = DesktopColors.of(NobaroTheme.of(context).name);
    return Positioned.fill(
      child: ColoredBox(
        color: p.bg,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: p.bgHeader,
                  border: Border.all(color: p.border),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        SvgPicture.asset(
                          'assets/logo.svg',
                          width: 38,
                          height: 38,
                          colorFilter: ColorFilter.mode(p.accent, BlendMode.srcIn),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${Strings.t('app_name')} v${AppConstants.appVersion}',
                                style: TextStyle(
                                  fontFamily: kMono,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: p.accent,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                Strings.t('app_tagline'),
                                style: TextStyle(
                                  fontFamily: kMono,
                                  fontSize: 11,
                                  color: p.fgDim,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      Strings.t('password_prompt'),
                      style: TextStyle(
                        fontFamily: kMono,
                        fontSize: 11,
                        color: p.fg,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _pw,
                      obscureText: true,
                      autofocus: true,
                      cursorColor: p.accent,
                      onChanged: (_) {
                        if (_err.isNotEmpty) setState(() => _err = '');
                      },
                      onSubmitted: (_) => _submit(),
                      style: TextStyle(
                        fontFamily: kMono,
                        fontSize: 12,
                        color: p.fg,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        filled: true,
                        fillColor: p.bgEdit,
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.zero,
                          borderSide: BorderSide(color: p.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.zero,
                          borderSide: BorderSide(color: p.accent),
                        ),
                        border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
                      ),
                    ),
                    if (_err.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        _err,
                        style: const TextStyle(
                          fontFamily: kMono,
                          fontSize: 11,
                          color: Color(0xFFFF5555),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: _submit,
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: p.bgBtnSel,
                          border: Border.all(color: p.accent),
                        ),
                        child: Text(
                          Strings.t('unlock_btn'),
                          style: TextStyle(
                            fontFamily: kMono,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: p.accent,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
