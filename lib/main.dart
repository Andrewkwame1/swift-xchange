import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/api_service.dart';
import 'services/storage_service.dart';
import 'repositories/currency_repository.dart';
import 'repositories/conversion_repository.dart';
import 'viewmodels/converter_viewmodel.dart';
import 'viewmodels/history_viewmodel.dart';
import 'viewmodels/trend_viewmodel.dart';
import 'viewmodels/theme_viewmodel.dart';
import 'theme/app_colors.dart';
import 'screens/home_screen.dart';
import 'screens/history_screen.dart';
import 'screens/trend_screen.dart';

/// Composition root: the one place in the app where concrete dependencies are
/// constructed. Everything below receives its collaborators through its
/// constructor and never news up its own, which is what allows tests to
/// substitute fakes at any level of the stack.
void main() async {
  // Required before any plugin call — storageService.init() below touches
  // platform channels to find the app's documents directory.
  WidgetsFlutterBinding.ensureInitialized();

  final apiService = ApiService();
  final storageService = StorageService();

  // Awaited before runApp() because ThemeViewModel reads the saved theme
  // synchronously in its constructor. Without this the first frame would
  // paint in the default dark theme and then visibly snap to the user's
  // choice.
  await storageService.init();

  // Services are wrapped in repositories here, so no widget ever holds a
  // reference to a service directly.
  final currencyRepository = CurrencyRepository(apiService: apiService);
  final conversionRepository = ConversionRepository(
    storageService: storageService,
  );

  runApp(
    SwitXchangeApp(
      currencyRepository: currencyRepository,
      conversionRepository: conversionRepository,
      storageService: storageService,
    ),
  );
}

class SwitXchangeApp extends StatelessWidget {
  final CurrencyRepository currencyRepository;
  final ConversionRepository conversionRepository;
  final StorageService storageService;

  const SwitXchangeApp({
    super.key,
    required this.currencyRepository,
    required this.conversionRepository,
    required this.storageService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // ThemeViewModel is listed first and consumed outside MaterialApp,
        // because a theme change has to rebuild MaterialApp itself — not just
        // the screens inside it.
        ChangeNotifierProvider(
          create: (_) => ThemeViewModel(storageService: storageService),
        ),
        ChangeNotifierProvider(
          create: (_) => ConverterViewModel(
            currencyRepository: currencyRepository,
            conversionRepository: conversionRepository,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              HistoryViewModel(conversionRepository: conversionRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => TrendViewModel(currencyRepository: currencyRepository),
        ),
      ],
      child: Consumer<ThemeViewModel>(
        builder: (context, themeVm, _) {
          return MaterialApp(
            title: 'SwiftXchange',
            debugShowCheckedModeBanner: false,
            themeMode: themeVm.flutterThemeMode,
            theme: ThemeData(
              brightness: Brightness.light,
              scaffoldBackgroundColor: const Color(0xFFF5F7F5),
              fontFamily: 'Poppins',
              colorScheme: const ColorScheme.light(
                primary: Color(0xFF1C2B21),
                secondary: Color(0xFF5A7060),
                surface: Color(0xFFFFFFFF),
              ),
            ),
            darkTheme: ThemeData(
              brightness: Brightness.dark,
              scaffoldBackgroundColor: const Color(0xFF1E2B36),
              fontFamily: 'Poppins',
              colorScheme: const ColorScheme.dark(
                primary: Color(0xFFEAF3EC),
                secondary: Color(0xFF8CA3AE),
                surface: Color(0xFF2A3B47),
              ),
            ),
            home: const MainNavigation(),
          );
        },
      ),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  // Held as const instances and indexed rather than rebuilt on each tap, so
  // switching tabs does not discard and recreate the screens.
  final _screens = const [HomeScreen(), HistoryScreen(), TrendScreen()];

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: colors.scaffold,
          border: Border(top: BorderSide(color: colors.border, width: 1)),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          // Reloading history on tab select is the seam that keeps the two
          // screens in sync: a conversion saved on the Converter screen shows
          // up here without either screen referencing the other.
          //
          // read() not watch() — this is a one-off action in a callback, and
          // watch() outside build() would throw.
          onDestinationSelected: (index) {
            setState(() => _currentIndex = index);
            if (index == 1) {
              context.read<HistoryViewModel>().loadHistory();
            }
          },
          backgroundColor: colors.scaffold,
          indicatorColor: colors.accent.withValues(alpha: 0.1),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          height: 72,
          destinations: [
            NavigationDestination(
              icon: Icon(
                Icons.currency_exchange_rounded,
                color: colors.textSecondary,
                size: 26,
              ),
              selectedIcon: Icon(Icons.currency_exchange_rounded, size: 26),
              label: 'Converter',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.history_rounded,
                color: colors.textSecondary,
                size: 26,
              ),
              selectedIcon: Icon(Icons.history_rounded, size: 26),
              label: 'History',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.show_chart_rounded,
                color: colors.textSecondary,
                size: 26,
              ),
              selectedIcon: Icon(Icons.show_chart_rounded, size: 26),
              label: 'Trends',
            ),
          ],
        ),
      ),
    );
  }
}
