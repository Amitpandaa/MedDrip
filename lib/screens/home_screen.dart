import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import '../models/patient.dart';
import 'dashboard_screen.dart';
import 'alerts_screen.dart';
import 'settings_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  final String role;
  const HomeScreen({super.key, required this.role});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  List<Patient> patients = List.from(samplePatients);
  Timer? _updateTimer;

  @override
  void initState() {
    super.initState();
    _startUpdates();
  }

  void _startUpdates() {
    _updateTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      setState(() {
        final rand = Random();
        for (var p in patients) {
          p.salineLevel = (p.salineLevel - 0.3 - rand.nextDouble() * 0.5).clamp(0, 100);
          p.salineLevel = double.parse(p.salineLevel.toStringAsFixed(1));
          p.dripRate = (p.dripRate + (rand.nextDouble() - 0.5) * 3).round().clamp(20, 90);
          p.temperature = (p.temperature + (rand.nextDouble() - 0.5) * 0.1);
          p.temperature = double.parse(p.temperature.toStringAsFixed(1));
          p.dripHistory.add(p.dripRate.toDouble());
          if (p.dripHistory.length > 10) p.dripHistory.removeAt(0);
        }
      });
    });
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(patients: patients),
      AlertsScreen(patients: patients),
      SettingsScreen(
        role: widget.role,
        onLogout: () {
          _updateTimer?.cancel();
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
        },
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE2E8F0), width: 0.5)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: const Color(0xFF2563EB),
          unselectedItemColor: Colors.black87,
          selectedLabelStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
          unselectedLabelStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), activeIcon: Icon(Icons.dashboard), label: 'Dashboard'),
            BottomNavigationBarItem(icon: Icon(Icons.notifications_outlined), activeIcon: Icon(Icons.notifications), label: 'Alerts'),
            BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), activeIcon: Icon(Icons.settings), label: 'Settings'),
          ],
        ),
      ),
    );
  }
}
