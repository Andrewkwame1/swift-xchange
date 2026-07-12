import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/api_service.dart';
import 'services/storage_service.dart';
import 'repositories/currency_repository.dart';
import 'repositories/conversion_repository.dart';
import 'viewmodels/converter_viewmodel.dart';
import 'viewmodels/history_viewmodel.dart';
import 'viewmodels/trend_viewmodel.dart';
import 'screens/home_screen.dart';
import 'screens/history_screen.dart';
import 'screens/trend_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Services (stateless external wrappers)
  final apiService = ApiService();
  final storageService = StorageService();
  await storageService.init();

  // Repositories (SSOT — consume Services, transform to domain models)
  final currencyRepository = CurrencyRepository(apiService: apiService);
  final conversionRepository =
      ConversionRepository(storageService: storageService);

  runApp(SwitXchangeApp(
    currencyRepository: currencyRepository,
    conversionRepository: conversionRepository,
  ));
}

class SwitXchangeApp extends StatelessWidget {
  final CurrencyRepository currencyRepository;
  final ConversionRepository conversionRepository;

  const SwitXchangeApp({
    super.key,
    required this.currencyRepository,
    required this.conversionRepository,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // ViewModels (consume Repositories, expose immutable state to UI)
        ChangeNotifierProvider(
          create: (_) => ConverterViewModel(
            currencyRepository: currencyRepository,
            conversionRepository: conversionRepository,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => HistoryViewModel(
            conversionRepository: conversionRepository,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => TrendViewModel(
            currencyRepository: currencyRepository,
          ),
        ),
      ],
      child: MaterialApp(
        title: 'SwitXchange',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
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

  final _screens = const [
    HomeScreen(),
    HistoryScreen(),
    TrendScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF1E2B36),
          border: Border(
            top: BorderSide(color: Color(0xFF2A3B47), width: 1),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() => _currentIndex = index);
            if (index == 1) {
              context.read<HistoryViewModel>().loadHistory();
            }
          },
          backgroundColor: const Color(0xFF1E2B36),
          indicatorColor: const Color(0xFFEAF3EC).withValues(alpha: 0.1),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          height: 72,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.currency_exchange_rounded,
                  color: Color(0xFF8CA3AE), size: 26),
              selectedIcon:
                  Icon(Icons.currency_exchange_rounded, size: 26),
              label: 'Converter',
            ),
            NavigationDestination(
              icon: Icon(Icons.history_rounded,
                  color: Color(0xFF8CA3AE), size: 26),
              selectedIcon: Icon(Icons.history_rounded, size: 26),
              label: 'History',
            ),
            NavigationDestination(
              icon: Icon(Icons.show_chart_rounded,
                  color: Color(0xFF8CA3AE), size: 26),
              selectedIcon: Icon(Icons.show_chart_rounded, size: 26),
              label: 'Trends',
            ),
          ],
        ),
      ),
    );
  }
}
