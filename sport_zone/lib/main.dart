// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/store_provider.dart';
import 'screens/main_navigation_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SportZoneStoreApp());
}

class SportZoneStoreApp extends StatelessWidget {
  const SportZoneStoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    const electricBlue = Color(0xFF0066FF);
    const darkCarbon = Color(0xFF111318);

    return ChangeNotifierProvider(
      create: (_) => StoreProvider()..loadProducts(),
      child: MaterialApp(
        title: 'Sport Zone',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: electricBlue,
            primary: electricBlue,
            onPrimary: Colors.white,
            secondary: darkCarbon,
            onSecondary: Colors.white,
            surface: const Color(0xFFF6F8FC),
            onSurface: darkCarbon,
            brightness: Brightness.light,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: darkCarbon,
            foregroundColor: Colors.white,
          ),
        ),
        home: const MainNavigationScreen(),
      ),
    );
  }
}