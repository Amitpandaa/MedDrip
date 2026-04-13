import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import 'screens/login_screen.dart';

void main() {
  runApp(const MedDripApp());
}

class MedDripApp extends StatelessWidget {
  const MedDripApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MedDrip',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
          brightness: Brightness.light,
        ),
        fontFamily: 'Roboto',
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}
