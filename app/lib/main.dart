import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'data/account/account_service.dart';
import 'data/app_state.dart';
import 'data/audio.dart';
import 'data/reminders.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/path_home.dart';
import 'screens/progress_screen.dart';
import 'screens/review_screen.dart';
import 'theme.dart';
import 'widgets/update_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Şriftlər app-ın içindədir (assets/google_fonts) — internetə ehtiyac yoxdur.
  GoogleFonts.config.allowRuntimeFetching = false;
  LicenseRegistry.addLicense(() async* {
    for (final (f, pkgs) in const [
      ('inter', ['Inter']),
      ('notonaskharabic', ['Noto Naskh Arabic']),
      ('amiriquran', ['Amiri Quran']),
    ]) {
      final text = await rootBundle.loadString(
        'assets/google_fonts/OFL-$f.txt',
      );
      yield LicenseEntryWithLineBreaks(pkgs, text);
    }
  });
  await AppAudio.instance.init();
  await appState.load();
  // Ön plana qayıdanda seriya/ürəklər yenilənir (gün dəyişə bilər).
  WidgetsBinding.instance.addObserver(appState);
  // Gündəlik xatırlatma: bildirişləri bu günün vəziyyətinə görə yenidən planlayır (arxada).
  await dailyReminder.init();
  // Hesab istəyə bağlıdır; backend URL-i yoxdursa söndürülüb. Sinxron arxada gedir, açılışı gözlətmir.
  await accountService.init();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  runApp(const ArabicApp());
}

class ArabicApp extends StatelessWidget {
  const ArabicApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Lisany',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    // Məcburi APK yeniləməsi bütün app-ı örtür (widgets/update_ui.dart).
    builder: (context, child) => UpdateGate(child: child!),
    // İlk açılışda: üstünlüklər → bildiriş → hesab → müəllim (screens/onboarding_screen.dart).
    home: ListenableBuilder(
      listenable: appState,
      builder: (_, _) => appState.onboarded
          ? const UpdatePrompter(child: Shell())
          : const OnboardingScreen(),
    ),
  );
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int get _tab => shellTab.value;
  void _go(int i) => shellTab.value = i;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: shellTab,
      builder: (context, _, _) => _scaffold(),
    );
  }

  Widget _scaffold() {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          ListenableBuilder(
            listenable: appState,
            builder: (_, _) => appState.playful
                ? const PathHome()
                : HomeScreen(onOpenReview: () => _go(1)),
          ),
          const ReviewScreen(),
          const ProgressScreen(),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: C.border)),
        ),
        child: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: _go,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book_rounded),
              label: 'Dərslər',
            ),
            NavigationDestination(
              icon: Icon(Icons.style_outlined),
              selectedIcon: Icon(Icons.style_rounded),
              label: 'Təkrar',
            ),
            NavigationDestination(
              icon: Icon(Icons.insights_outlined),
              selectedIcon: Icon(Icons.insights_rounded),
              label: 'İrəliləyiş',
            ),
          ],
        ),
      ),
    );
  }
}
