import 'package:flutter/material.dart';
import 'screens/fetch_data_screen.dart';

// MainApp - Flutter application ning entry point
// Bu file clean architecture ning asosiy kirish nuqtasi

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fetch Data Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const FetchDataScreen(),
    );
  }
}
