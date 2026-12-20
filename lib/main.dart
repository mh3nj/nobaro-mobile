import 'package:flutter/material.dart';
import 'design/theme_provider.dart';
import 'design/nobaro_theme.dart';
import 'design/theme_definitions.dart';
import 'design/pixel_pet_widgets.dart';
import 'design/crt_overlay.dart';
import 'core/constants/lang_options.dart';
import 'core/constants/strings.dart';
import 'features/settings/password_gate.dart';
import 'features/splash/splash_screen.dart';
import 'features/today/today_screen.dart';
import 'features/timeline/timeline_screen.dart';
import 'features/editor/editor_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/ascii_art/ascii_gallery_screen.dart';
import 'features/screensaver/screensaver_screen.dart';
import 'features/templates/templates_screen.dart';
import 'features/help/help_screen.dart';
import 'features/search/advanced_search_screen.dart';
import 'features/history/history_screen.dart';
import 'features/stats/stats_screen.dart';
import 'features/calendar/calendar_screen.dart';
import 'features/word_freq/word_freq_screen.dart';
import 'features/month_view/month_view_screen.dart';
import 'features/year_pixels/year_pixels_screen.dart';
import 'features/due_letters/due_letters_screen.dart';
import 'features/export/export_screen.dart';
import 'features/cassette/cassette_screen.dart';
import 'features/focus/focus_timer_screen.dart';
import 'features/link_thread/link_thread_screen.dart';
import 'features/theme_gallery/theme_gallery_screen.dart';
import 'features/hotsync/hotsync_screen.dart';
import 'features/pixel_pet/pixel_pet_screen.dart';
import 'core/models/note.dart';
import 'router/app_router.dart';
import 'data/session_state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NobaroApp());
}

class NobaroApp extends StatefulWidget {
  const NobaroApp({super.key});

  @override
  State<NobaroApp> createState() => _NobaroAppState();
}

class _NobaroAppState extends State<NobaroApp> {
  NobaroThemeData _currentTheme = ThemeDefinitions.all['QBasic Classic']!;
  final SessionState _session = SessionState();
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();
  bool _unlocked = false;

  @override
  void initState() {
    super.initState();
    _session.revision.addListener(_onRevision);
    _loadSavedTheme();
  }

  @override
  void dispose() {
    _session.revision.removeListener(_onRevision);
    super.dispose();
  }

  void _onRevision() {
    final name = ThemeDefinitions.normalizeThemeName(_session.player.theme);
    final saved = ThemeDefinitions.all[name];
    if (saved != null && saved.name != _currentTheme.name && mounted) {
      setState(() => _currentTheme = saved);
    } else if (mounted) {
      setState(() {});
    }
  }

  Future<void> _loadSavedTheme() async {
    await _session.initialize();
    final saved = ThemeDefinitions.all[
        ThemeDefinitions.normalizeThemeName(_session.player.theme)];
    if (saved != null && mounted) {
      setState(() => _currentTheme = saved);
    }
  }

  void _changeTheme(String name) {
    final key = ThemeDefinitions.normalizeThemeName(name);
    final theme = ThemeDefinitions.all[key];
    if (theme != null) {
      setState(() => _currentTheme = theme);
      _session.player.theme = key;
      _session.playerRepo.save(_session.player);
      _session.notifyChanged();
    }
  }

  void _openPetStudio() {
    _navKey.currentState?.pushNamed(AppRouter.pixelPet).then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return NobaroTheme(
      data: _currentTheme,
      lang: Strings.lang,
      child: MaterialApp(
        title: 'Nobaro',
        debugShowCheckedModeBanner: false,
        navigatorKey: _navKey,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: _currentTheme.background,
          colorScheme: ColorScheme(
            brightness: Brightness.dark,
            primary: _currentTheme.primary,
            onPrimary: _currentTheme.onPrimary,
            primaryContainer: _currentTheme.primaryContainer,
            onPrimaryContainer: _currentTheme.onPrimaryContainer,
            secondary: _currentTheme.secondary,
            onSecondary: _currentTheme.onSecondary,
            secondaryContainer: _currentTheme.secondaryContainer,
            onSecondaryContainer: _currentTheme.onSecondaryContainer,
            tertiary: _currentTheme.tertiary,
            onTertiary: _currentTheme.onTertiary,
            tertiaryContainer: _currentTheme.tertiaryContainer,
            onTertiaryContainer: _currentTheme.onTertiaryContainer,
            error: _currentTheme.error,
            onError: _currentTheme.onError,
            errorContainer: _currentTheme.errorContainer,
            onErrorContainer: _currentTheme.onErrorContainer,
            surface: _currentTheme.surface,
            onSurface: _currentTheme.onSurface,
            outline: _currentTheme.outline,
            outlineVariant: _currentTheme.outlineVariant,
            inverseSurface: _currentTheme.inverseSurface,
            inversePrimary: _currentTheme.primary,
          ),
          textTheme: const TextTheme(
            displayLarge: TextStyle(fontFamily: 'JetBrainsMono', fontWeight: FontWeight.w700),
            displayMedium: TextStyle(fontFamily: 'JetBrainsMono', fontWeight: FontWeight.w700),
            displaySmall: TextStyle(fontFamily: 'JetBrainsMono', fontWeight: FontWeight.w700),
            headlineLarge: TextStyle(fontFamily: 'JetBrainsMono', fontWeight: FontWeight.w600),
            headlineMedium: TextStyle(fontFamily: 'JetBrainsMono', fontWeight: FontWeight.w600),
            headlineSmall: TextStyle(fontFamily: 'JetBrainsMono', fontWeight: FontWeight.w600),
            titleLarge: TextStyle(fontFamily: 'JetBrainsMono', fontWeight: FontWeight.w600),
            titleMedium: TextStyle(fontFamily: 'JetBrainsMono', fontWeight: FontWeight.w500),
            titleSmall: TextStyle(fontFamily: 'JetBrainsMono', fontWeight: FontWeight.w500),
            bodyLarge: TextStyle(fontFamily: 'JetBrainsMono'),
            bodyMedium: TextStyle(fontFamily: 'JetBrainsMono'),
            bodySmall: TextStyle(fontFamily: 'JetBrainsMono'),
            labelLarge: TextStyle(fontFamily: 'JetBrainsMono', fontWeight: FontWeight.w500),
            labelMedium: TextStyle(fontFamily: 'JetBrainsMono', fontWeight: FontWeight.w500),
            labelSmall: TextStyle(fontFamily: 'JetBrainsMono', fontWeight: FontWeight.w500),
          ),
        ),
        builder: (context, child) {
          return ValueListenableBuilder<int>(
            valueListenable: _session.revision,
            builder: (context, _, __) {
              final p = _session.player;
              final showPet = _session.initialized && p.petEnabled;
              final locked = _session.initialized && p.hasPassword && !_unlocked;
              // Desktop sets dir={isRtlLang(lang) ? 'rtl' : 'ltr'} on the
              // whole app root; default_rtl is the editor/caret direction.
              final dir = LangOptions.isRtl(p.uiLanguage)
                  ? TextDirection.rtl
                  : TextDirection.ltr;
              return MediaQuery.withClampedTextScaling(
                minScaleFactor: 1.0,
                maxScaleFactor: 1.3,
                child: Directionality(
                  textDirection: dir,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Column(
                        children: [
                          Expanded(child: child ?? const SizedBox.shrink()),
                          if (showPet)
                            ValueListenableBuilder<int>(
                              valueListenable: _session.petReaction,
                              builder: (context, reaction, __) => PixelPetRoamer(
                                petType: p.petType,
                                petSize: p.petSize,
                                petSpeed: p.petSpeed,
                                reactionSignal: reaction,
                                onOpenStudio: _openPetStudio,
                              ),
                            ),
                        ],
                      ),
                      if (locked)
                        PasswordGate(
                          expectedHash: p.passwordHash,
                          onUnlock: () => setState(() => _unlocked = true),
                        ),
                      // Mirrors desktop stacking order: gate z-200, CRT z-9000.
                      if (_session.initialized && p.crtScanlines)
                        const Positioned.fill(child: CrtOverlay()),
                    ],
                  ),
                ),
              );
            },
          );
        },
        home: const SplashScreen(),
        routes: {
          AppRouter.onboarding: (context) => const OnboardingScreen(),
          AppRouter.today: (context) => const TodayScreen(),
          AppRouter.timeline: (context) => const TimelineScreen(),
          AppRouter.editor: (context) {
            final note = ModalRoute.of(context)?.settings.arguments;
            return EditorScreen(note: note as Note?);
          },
          AppRouter.settings: (context) => const SettingsScreen(),
          AppRouter.asciiGallery: (context) => const AsciiGalleryScreen(),
          AppRouter.templates: (context) => const TemplatesScreen(),
          AppRouter.screensaver: (context) => const ScreensaverScreen(),
          AppRouter.help: (context) => const HelpScreen(),
          AppRouter.advancedSearch: (context) => const AdvancedSearchScreen(),
          AppRouter.history: (context) => const HistoryScreen(),
          AppRouter.stats: (context) => const StatsScreen(),
          AppRouter.calendar: (context) => const CalendarScreen(),
          AppRouter.wordFreq: (context) => const WordFreqScreen(),
          AppRouter.monthView: (context) => const MonthViewScreen(),
          AppRouter.yearPixels: (context) => const YearPixelsScreen(),
          AppRouter.dueLetters: (context) => const DueLettersScreen(),
          AppRouter.exportAll: (context) {
            final mode = ModalRoute.of(context)?.settings.arguments;
            return ExportScreen(initialMode: mode is String ? mode : 'plain');
          },
          AppRouter.cassette: (context) => const CassetteScreen(),
          AppRouter.focusTimer: (context) => const FocusTimerScreen(),
          AppRouter.linkThread: (context) {
            final args = ModalRoute.of(context)?.settings.arguments;
            final map = args is Map ? args : const <String, String>{};
            return LinkThreadScreen(
              currentNoteId: map['currentNoteId'] as String?,
              currentLinkedId: map['currentLinkedId'] as String?,
            );
          },
          AppRouter.themeGallery: (context) => ThemeGalleryScreen(onThemeChanged: _changeTheme),
          AppRouter.hotsync: (context) => const HotSyncScreen(),
          AppRouter.pixelPet: (context) => const PixelPetScreen(),
        },
      ),
    );
  }
}
