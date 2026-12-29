import 'package:flutter/material.dart';
import 'splash_screen.dart';
import 'tema.dart';

void main() {
  runApp(const MyApp());
}

// Widget utama aplikasi Warung Kevin
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Warung Kevin',
      debugShowCheckedModeBanner: false,
      theme: temaWarung(),
      home: const SplashScreen(),
    );
  }
}
