class Player {
  int xp;
  int level;
  bool hasPassword;
  int passwordHash;
  String theme;
  String defaultFont;
  int defaultFontSize;
  String lastOpen;
  int totalWords;
  int longestStreak;
  int currentStreak;
  int autoSaveSecs;
  bool showDailyQuote;
  bool showLastYear;
  String uiLanguage;
  bool defaultRtl;
  bool soundEnabled;
  bool crtScanlines;
  bool keystrokeBeeps;
  bool usePahlavi;
  bool petEnabled;
  String petType;
  int petSize;
  int petSpeed;
  int dailyWordGoal;
  int pomodoroCount;

  Player({
    this.xp = 0,
    this.level = 0,
    this.hasPassword = false,
    this.passwordHash = 0,
    this.theme = 'QBasic Classic',
    this.defaultFont = 'Courier New',
    this.defaultFontSize = 11,
    this.lastOpen = '',
    this.totalWords = 0,
    this.longestStreak = 0,
    this.currentStreak = 0,
    this.autoSaveSecs = 120,
    this.showDailyQuote = true,
    this.showLastYear = true,
    this.uiLanguage = 'en',
    this.defaultRtl = false,
    this.soundEnabled = true,
    this.crtScanlines = false,
    this.keystrokeBeeps = false,
    this.usePahlavi = false,
    this.petEnabled = true,
    this.petType = 'cat',
    this.petSize = 2,
    this.petSpeed = 2,
    this.dailyWordGoal = 200,
    this.pomodoroCount = 0,
  });

  Map<String, dynamic> toJson() => {
        'xp': xp,
        'level': level,
        'has_password': hasPassword,
        'password_hash': passwordHash,
        'theme': theme,
        'default_font': defaultFont,
        'default_font_size': defaultFontSize,
        'last_open': lastOpen,
        'total_words': totalWords,
        'longest_streak': longestStreak,
        'current_streak': currentStreak,
        'auto_save_secs': autoSaveSecs,
        'show_daily_quote': showDailyQuote,
        'show_last_year': showLastYear,
        'ui_language': uiLanguage,
        'default_rtl': defaultRtl,
        'sound_enabled': soundEnabled,
        'crt_scanlines': crtScanlines,
        'keystroke_beeps': keystrokeBeeps,
        'use_pahlavi': usePahlavi,
        'pet_enabled': petEnabled,
        'pet_type': petType,
        'pet_size': petSize,
        'pet_speed': petSpeed,
        'daily_word_goal': dailyWordGoal,
        'pomodoro_count': pomodoroCount,
      };

  factory Player.fromJson(Map<String, dynamic> json) => Player(
        xp: (json['xp'] as num?)?.toInt() ?? 0,
        level: (json['level'] as num?)?.toInt() ?? 0,
        hasPassword: json['has_password'] as bool? ?? false,
        passwordHash: (json['password_hash'] as num?)?.toInt() ?? 0,
        theme: json['theme'] as String? ?? 'QBasic Classic',
        defaultFont: json['default_font'] as String? ?? 'Courier New',
        defaultFontSize: (json['default_font_size'] as num?)?.toInt() ?? 11,
        lastOpen: json['last_open'] as String? ?? '',
        totalWords: (json['total_words'] as num?)?.toInt() ?? 0,
        longestStreak: (json['longest_streak'] as num?)?.toInt() ?? 0,
        currentStreak: (json['current_streak'] as num?)?.toInt() ?? 0,
        autoSaveSecs: (json['auto_save_secs'] as num?)?.toInt() ?? 120,
        showDailyQuote: json['show_daily_quote'] as bool? ?? true,
        showLastYear: json['show_last_year'] as bool? ?? true,
        uiLanguage: json['ui_language'] as String? ?? 'en',
        defaultRtl: json['default_rtl'] as bool? ?? false,
        soundEnabled: json['sound_enabled'] as bool? ?? true,
        crtScanlines: json['crt_scanlines'] as bool? ?? false,
        keystrokeBeeps: json['keystroke_beeps'] as bool? ?? false,
        usePahlavi: json['use_pahlavi'] as bool? ?? false,
        petEnabled: json['pet_enabled'] as bool? ?? true,
        petType: json['pet_type'] as String? ?? 'cat',
        petSize: (json['pet_size'] as num?)?.toInt() ?? 2,
        petSpeed: (json['pet_speed'] as num?)?.toInt() ?? 2,
        dailyWordGoal: (json['daily_word_goal'] as num?)?.toInt() ?? 200,
        pomodoroCount: (json['pomodoro_count'] as num?)?.toInt() ?? 0,
      );
}
