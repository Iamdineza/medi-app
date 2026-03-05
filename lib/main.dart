import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/app_providers.dart';
import 'screens/add_medication_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const ProviderScope(child: EyeDropApp()));
}

class EyeDropApp extends StatefulWidget {
  const EyeDropApp({super.key});

  @override
  State<EyeDropApp> createState() => _EyeDropAppState();
}

class _EyeDropAppState extends State<EyeDropApp> {
  int _index = 0;

  static const _pages = [
    HomeScreen(),
    HistoryScreen(),
    AnalyticsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EyeDrop AI',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0A84FF),
          brightness: Brightness.dark,
        ).copyWith(
          primary: const Color(0xFF0A84FF),
          error: const Color(0xFFFF453A),
          tertiary: const Color(0xFF30D158),
        ),
      ),
      home: Consumer(
        builder: (context, ref, _) {
          ref.watch(appControllerProvider);
          return Scaffold(
            body: _pages[_index],
            floatingActionButton: _index == 0
                ? FloatingActionButton.extended(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AddMedicationScreen(),
                        ),
                      );
                    },
                    label: const Text('Add Medication'),
                  )
                : null,
            bottomNavigationBar: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (index) => setState(() => _index = index),
              destinations: const [
                NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
                NavigationDestination(icon: Icon(Icons.history), label: 'History'),
                NavigationDestination(
                    icon: Icon(Icons.bar_chart_rounded), label: 'Analytics'),
              ],
            ),
          );
        },
      ),
    );
  }
}
