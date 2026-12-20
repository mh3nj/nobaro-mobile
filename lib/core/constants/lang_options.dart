// Ported from desktop assets/lang.ts LANG_OPTIONS (7 UI languages).
class LangOption {
  final String code;
  final String label;
  final String native;
  final String short;
  final bool rtl;
  const LangOption({
    required this.code,
    required this.label,
    required this.native,
    required this.short,
    this.rtl = false,
  });
}

class LangOptions {
  LangOptions._();

  static const List<LangOption> all = [
    LangOption(code: 'en', label: 'English', native: 'English', short: 'EN'),
    LangOption(code: 'fa', label: 'Farsi', native: 'فارسی', short: 'FA', rtl: true),
    LangOption(code: 'de', label: 'German', native: 'Deutsch', short: 'DE'),
    LangOption(code: 'ko', label: 'Korean', native: '한국어', short: 'KO'),
    LangOption(code: 'zh', label: 'Chinese', native: '中文', short: 'ZH'),
    LangOption(code: 'ja', label: 'Japanese', native: '日本語', short: 'JA'),
    LangOption(code: 'ar', label: 'Arabic', native: 'العربية', short: 'AR', rtl: true),
  ];

  static bool isRtl(String code) =>
      all.any((o) => o.code == code && o.rtl);
}
