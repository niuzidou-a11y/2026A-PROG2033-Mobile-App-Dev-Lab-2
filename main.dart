import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() => runApp(const FairApp());

class FairApp extends StatelessWidget {
  const FairApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SUC Education & Job Fair Navigator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto', // Waze uses clean sans-serif fonts
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF33CCFF), // Waze Blue
          primary: const Color(0xFF33CCFF),
          secondary: const Color(0xFF83EAF1),
        ),
      ),
      home: const HomeScreen(title: 'Fair Navigation'),
    );
  }
}