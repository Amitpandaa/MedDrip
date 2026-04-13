// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/login_screen.dart';

String? _firebaseError;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    print('[MAIN] Initializing Firebase...');

    // Firebase options for web and other platforms
    const firebaseOptions = FirebaseOptions(
      apiKey: 'AIzaSyDY3dxM0t3al-bYZtElmPR7mmDd0JvaBqA',
      appId: '1:642566833151:android:49d013250dc5dd43c45dca',
      messagingSenderId: '642566833151',
      projectId: 'meddrip18',
      databaseURL:
          'https://meddrip18-default-rtdb.asia-southeast1.firebasedatabase.app',
      storageBucket: 'meddrip18.firebasestorage.app',
    );

    print('[MAIN] Firebase options configured');
    print('[MAIN] Project ID: meddrip18');
    print(
        '[MAIN] Database URL: https://meddrip18-default-rtdb.asia-southeast1.firebasedatabase.app');

    await Firebase.initializeApp(options: firebaseOptions);
    print('[MAIN] ✓ Firebase initialized successfully');
  } catch (e, stack) {
    print('[MAIN] ✗ Firebase initialization FAILED: $e');
    print('[MAIN] Stack trace: $stack');
    _firebaseError = 'Firebase Error: $e';
  }
  runApp(const MedDripApp());
}

class MedDripApp extends StatelessWidget {
  const MedDripApp({super.key});

  @override
  Widget build(BuildContext context) {
    if (_firebaseError != null) {
      return MaterialApp(
        title: 'MedDrip',
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, color: Colors.red, size: 64),
                  const SizedBox(height: 16),
                  Text(
                    'Firebase Configuration Error',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _firebaseError!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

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
