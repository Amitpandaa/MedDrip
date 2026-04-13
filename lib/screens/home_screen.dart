import 'package:flutter/material.dart';
import 'dart:async';
import '../models/patient.dart';
import '../services/esp001_realtime_service.dart';
import 'dashboard_screen.dart';
import 'alerts_screen.dart';
import 'settings_screen.dart';
import 'login_screen.dart';

enum RealtimeStatus { connecting, connected, noData, error }

class HomeScreen extends StatefulWidget {
  final String role;
  const HomeScreen({super.key, required this.role});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  late final List<Patient> patients;
  final Esp001RealtimeService _realtimeService = Esp001RealtimeService();
  final ValueNotifier<int> _patientRefreshTick = ValueNotifier<int>(0);
  StreamSubscription<Esp001RealtimeData>? _espSubscription;
  RealtimeStatus _realtimeStatus = RealtimeStatus.connecting;
  DateTime? _lastUpdate;

  @override
  void initState() {
    super.initState();
    final rahul = samplePatients.firstWhere((p) => p.id == 'ESP-001');
    patients = [
      Patient(
        id: rahul.id,
        name: rahul.name,
        bed: rahul.bed,
        ward: rahul.ward,
        salineLevel: rahul.salineLevel,
        dripRate: 0,
        temperature: 0,
        valveMode: 'Auto',
        dripHistory: List<double>.from(rahul.dripHistory),
      ),
    ];
    _listenToEsp001();
  }

  void _listenToEsp001() {
    debugPrint('[HOME] Starting ESP001 listener...');
    _espSubscription = _realtimeService.watchData().listen(
      (realtime) {
        debugPrint(
            '[HOME] ✓ Stream event received: dripRate=${realtime.dripRate}, temp=${realtime.temperature}, valve=${realtime.valveMode}, weight=${realtime.bottleWeightGrams} g, volume=${realtime.salineVolumeMl} mL');
        if (!mounted) {
          debugPrint('[HOME] Widget not mounted, skipping update');
          return;
        }
        if (patients.isEmpty) {
          debugPrint('[HOME] No patients, skipping update');
          return;
        }
        setState(() {
          final patient = patients.first;
          debugPrint('[HOME] Updating patient: ${patient.name}');
          patient.dripRate = realtime.dripRate;
          patient.temperature = realtime.temperature;
          patient.valveMode = realtime.valveMode;
          patient.bottleWeightGrams = realtime.bottleWeightGrams;
          patient.salineVolumeMl = realtime.salineVolumeMl;
          patient.salineLevel = ((patient.salineVolumeMl ?? 0) / 500 * 100)
              .clamp(0, 100)
              .toDouble();
          _lastUpdate = DateTime.now();
          _realtimeStatus = RealtimeStatus.connected;
          patient.dripHistory.add(realtime.dripRate.toDouble());
          if (patient.dripHistory.length > 10) {
            patient.dripHistory.removeAt(0);
          }
          debugPrint('[HOME] ✓ Patient updated and UI setState called');
        });
        _patientRefreshTick.value++;
      },
      onError: (error, stack) {
        debugPrint('[HOME] ✗ Stream error: $error\n$stack');
        if (!mounted) return;
        setState(() {
          _realtimeStatus = RealtimeStatus.error;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Firebase realtime error: $error')),
        );
      },
      onDone: () {
        debugPrint('[HOME] Stream completed/closed');
      },
    );
    debugPrint('[HOME] Listener subscribed');
  }

  Future<void> _setValveMode(String mode) async {
    if (patients.isEmpty) {
      debugPrint('[HOME] No patients to update');
      return;
    }
    debugPrint('[HOME] 🔄 User tapped valve: $mode');
    // Optimistic UI update
    setState(() => patients.first.valveMode = mode);
    // Write to Firebase and wait
    try {
      await _realtimeService.setValveMode(mode);
      debugPrint('[HOME] ✓ Valve mode written successfully');
    } catch (e) {
      debugPrint('[HOME] ✗ Error writing valve mode: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update valve: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _espSubscription?.cancel();
    _patientRefreshTick.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(
        patients: patients,
        onValveChanged: _setValveMode,
        patientRefreshTick: _patientRefreshTick,
        realtimeStatus: _realtimeStatus,
        lastUpdated: _lastUpdate,
      ),
      AlertsScreen(patients: patients),
      SettingsScreen(
        role: widget.role,
        onLogout: () {
          _espSubscription?.cancel();
          Navigator.pushReplacement(
              context, MaterialPageRoute(builder: (_) => const LoginScreen()));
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
          selectedLabelStyle:
              const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
          unselectedLabelStyle:
              const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.dashboard_outlined),
                activeIcon: Icon(Icons.dashboard),
                label: 'Dashboard'),
            BottomNavigationBarItem(
                icon: Icon(Icons.notifications_outlined),
                activeIcon: Icon(Icons.notifications),
                label: 'Alerts'),
            BottomNavigationBarItem(
                icon: Icon(Icons.settings_outlined),
                activeIcon: Icon(Icons.settings),
                label: 'Settings'),
          ],
        ),
      ),
    );
  }
}
