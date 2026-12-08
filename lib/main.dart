import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart'; 

// --- SERVICES ---
import 'services/database_helper.dart';
import 'theme_manager.dart';
import 'language_manager.dart';

// --- SCREENS ---
import 'screens/home_screen.dart';
import 'screens/news_screen.dart';
import 'screens/bible_book_list_screen.dart';
import 'screens/prayer_list_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  runApp(const SageChurchApp());
}

class SageChurchApp extends StatefulWidget {
  const SageChurchApp({super.key});

  @override
  State<SageChurchApp> createState() => _SageChurchAppState();
}

class _SageChurchAppState extends State<SageChurchApp> {
  late Future _dailyDataFuture;

  @override
  void initState() {
    super.initState();
    _dailyDataFuture = DatabaseHelper.instance.getTodayContent();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _dailyDataFuture,
      builder: (context, snapshot) {
        Map<String, dynamic>? dailyData;

        if (snapshot.hasData && snapshot.data != null) {
          dailyData = snapshot.data as Map<String, dynamic>?;
        }

        String? colorName = dailyData?['color'];
        Color dynamicAppColor = getLiturgicalColor(colorName);

        return ValueListenableBuilder<ThemeMode>(
          valueListenable: ThemeManager.themeMode,
          builder: (context, mode, _) {
            return ValueListenableBuilder<bool>(
              valueListenable: LanguageManager.isTamilNotifier,
              builder: (context, isTamil, _) {
                return MaterialApp(
                  title: 'Anbin Kaditham',
                  debugShowCheckedModeBanner: false,
                  themeMode: mode,
                  theme: ThemeData(
                    brightness: Brightness.light,
                    primaryColor: dynamicAppColor,
                    colorScheme: ColorScheme.fromSeed(seedColor: dynamicAppColor, brightness: Brightness.light),
                    scaffoldBackgroundColor: const Color(0xFFF5F6FA),
                    useMaterial3: true,
                    appBarTheme: AppBarTheme(backgroundColor: dynamicAppColor, foregroundColor: Colors.white),
                  ),
                  darkTheme: ThemeData(
                    brightness: Brightness.dark,
                    primaryColor: dynamicAppColor,
                    colorScheme: ColorScheme.fromSeed(seedColor: dynamicAppColor, brightness: Brightness.dark),
                    scaffoldBackgroundColor: const Color(0xFF121212),
                    cardColor: const Color(0xFF1E1E1E),
                    useMaterial3: true,
                    appBarTheme: AppBarTheme(backgroundColor: dynamicAppColor, foregroundColor: Colors.white),
                  ),
                  home: MainLayout(
                    dailyData: dailyData, 
                    isTamil: isTamil, 
                    liturgicalColor: dynamicAppColor
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class MainLayout extends StatefulWidget {
  final Map<String, dynamic>? dailyData;
  final bool isTamil; 
  final Color liturgicalColor;
  
  const MainLayout({
    super.key, 
    this.dailyData, 
    required this.isTamil,
    required this.liturgicalColor,
  });

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    Color themeColor = widget.liturgicalColor;

    final List<Widget> pages = [
      HomeScreen(
        isTamil: widget.isTamil, 
        onTabChange: (index) => setState(() => _currentIndex = index),
        dailyData: widget.dailyData 
      ), 
      BibleBookListScreen(isTamil: widget.isTamil, liturgicalColor: themeColor), 
      PrayerListScreen(isTamil: widget.isTamil, liturgicalColor: themeColor), 
      NewsScreen(isTamil: widget.isTamil, liturgicalColor: themeColor),
    ];

    return PopScope(
      canPop: false, 
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_currentIndex != 0) {
          setState(() => _currentIndex = 0);
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        body: pages[_currentIndex], 
        bottomNavigationBar: NavigationBar(
          backgroundColor: Theme.of(context).cardColor, 
          indicatorColor: themeColor.withValues(alpha: 0.2),
          selectedIndex: _currentIndex,
          onDestinationSelected: (int index) => setState(() => _currentIndex = index),
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.home_outlined, color: _currentIndex == 0 ? themeColor : null), 
              label: widget.isTamil ? 'முகப்பு' : 'Home'
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book, color: _currentIndex == 1 ? themeColor : null), 
              label: widget.isTamil ? 'திருவிவிலியம்' : 'Bible'
            ),
            NavigationDestination(
              icon: Icon(Icons.favorite_outline, color: _currentIndex == 2 ? themeColor : null), 
              label: widget.isTamil ? 'ஜெபங்கள்' : 'Prayers'
            ),
            NavigationDestination(
              icon: Icon(Icons.newspaper_outlined, color: _currentIndex == 3 ? themeColor : null), 
              label: widget.isTamil ? 'செய்திகள்' : 'News'
            ),
          ],
        ),
      ),
    );
  }
}

Color getLiturgicalColor(String? colorName) {
  String safeName = (colorName ?? 'green').toLowerCase().trim();
  switch (safeName) {
    case 'green': return Colors.green.shade800;
    case 'red': return Colors.red.shade900;
    case 'white': 
    case 'gold': return const Color(0xFFD4AF37); 
    case 'violet': 
    case 'purple': return Colors.purple.shade700;
    case 'rose': return Colors.pinkAccent;
    default: return Colors.green.shade800; 
  }
}