// ignore_for_file: avoid_print

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';

class Esp001RealtimeData {
  final int dripRate;
  final double temperature;
  final String valveMode;
  final double bottleWeightGrams;

  // For saline, 1 g ~= 1 mL at room temperature.
  static const double salineDensityGPerMl = 1.0;

  double get salineVolumeMl => bottleWeightGrams / salineDensityGPerMl;

  const Esp001RealtimeData({
    required this.dripRate,
    required this.temperature,
    required this.valveMode,
    required this.bottleWeightGrams,
  });
}

class Esp001RealtimeService {
  DatabaseReference? _deviceRef;
  FirebaseDatabase? _db;
  bool _firebaseReady = false;
  Object? _initError;

  Esp001RealtimeService() {
    print('[ESP001] Service constructor starting...');
    _initializeFirebase();
  }

  void _initializeFirebase() {
    try {
      print('[ESP001] Getting FirebaseDatabase instance...');
      _db = FirebaseDatabase.instance;
      print('[ESP001] ✓ Got FirebaseDatabase instance');

      if (_db != null) {
        print('[ESP001] Firebase instance URL: ${_db!.databaseURL}');

        // Persistence is not supported on web
        if (!_isWeb()) {
          print('[ESP001] Enabling persistence...');
          try {
            _db!.setPersistenceEnabled(true);
            print('[ESP001] ✓ Persistence enabled');
          } catch (e) {
            print('[ESP001] ⚠️  Persistence not available: $e');
          }
        } else {
          print('[ESP001] ℹ️  Web platform detected - skipping persistence');
        }

        print('[ESP001] Creating reference to ESP001...');
        _deviceRef = _db!.ref('ESP001');
        print('[ESP001] ✓ Reference created');
        print('[ESP001] Device ref path: ${_deviceRef!.path}');
        print('[ESP001] Full ref: $_deviceRef');

        _firebaseReady = true;
        print('[ESP001] ✓✓✓ SERVICE INITIALIZATION COMPLETE ✓✓✓');

        // Verify connection with one-time read
        print('[ESP001] Attempting verification read...');
        _deviceRef!.get().then((snapshot) {
          print('[ESP001] *** VERIFY READ SUCCESS ***');
          print('[ESP001] snapshot.value=${snapshot.value}');
          print('[ESP001] snapshot type=${snapshot.value.runtimeType}');
          if (snapshot.value is Map) {
            final data = Map<String, dynamic>.from(snapshot.value as Map);
            print(
                '[ESP001] *** DATA: DripRate=${data["DripRate"]}, Temp=${data["Temp"]}, Valve=${data["Valve"]}');
          }
        }).catchError((err) {
          print('[ESP001] *** VERIFY READ FAILED: $err');
        });
      } else {
        throw Exception('FirebaseDatabase instance is null');
      }
    } catch (e, stack) {
      print('[ESP001] *** CRITICAL ERROR in initialization: $e');
      print('[ESP001] Stack: $stack');
      _initError = e;
      _firebaseReady = false;
    }
  }

  bool _isWeb() {
    return kIsWeb;
  }

  Stream<Esp001RealtimeData> watchData() {
    print('[ESP001] watchData() called');
    print(
        '[ESP001] _firebaseReady=$_firebaseReady, _deviceRef=$_deviceRef, _initError=$_initError');

    if (!_firebaseReady || _deviceRef == null || _initError != null) {
      print('[ESP001] ⚠️  Firebase NOT ready! Returning error stream');
      print(
          '[ESP001] Reason: ready=$_firebaseReady, ref=$_deviceRef, error=$_initError');
      return Stream<Esp001RealtimeData>.error(
        'Firebase is not initialized. Check Firebase config and Realtime Database rules.',
      );
    }

    print('[ESP001] Starting Firebase stream...');

    return _deviceRef!.onValue.timeout(
      const Duration(seconds: 10),
      onTimeout: (sink) {
        print('[ESP001] ⚠️  Stream timeout after 10s');
        sink.addError('Firebase connection timeout');
      },
    ).map((event) {
      try {
        final raw = event.snapshot.value;
        print(
            '[ESP001] Raw snapshot received: $raw (type: ${raw.runtimeType})');

        if (raw == null) {
          print('[ESP001] Snapshot is null, returning empty data');
          return const Esp001RealtimeData(
            dripRate: 0,
            temperature: 0,
            valveMode: 'Auto',
            bottleWeightGrams: 0,
          );
        }

        // Handle if raw is already the expected structure
        if (raw is Map) {
          final data = Map<String, dynamic>.from(raw);
          print('[ESP001] Parsed map data: $data');

          final result = Esp001RealtimeData(
            dripRate: _toInt(data['DripRate']),
            temperature: _toDouble(data['Temp']),
            valveMode: _toValveMode(data['Valve']),
            bottleWeightGrams: _extractBottleWeightGrams(data),
          );
          print(
              '[ESP001] ✓ Converted: dripRate=${result.dripRate}, temp=${result.temperature}, valve=${result.valveMode}, bottleWeight=${result.bottleWeightGrams} g, volume=${result.salineVolumeMl} mL');
          return result;
        }

        print(
            '[ESP001] ERROR: Unexpected data type: ${raw.runtimeType}, value=$raw');
        return const Esp001RealtimeData(
          dripRate: 0,
          temperature: 0,
          valveMode: 'Auto',
          bottleWeightGrams: 0,
        );
      } catch (e, stack) {
        print('[ESP001] ERROR parsing data: $e\n$stack');
        rethrow;
      }
    }).handleError((error, stack) {
      print('[ESP001] Stream error: $error\n$stack');
      // Return fallback data on error but keep stream alive
      return const Esp001RealtimeData(
        dripRate: 0,
        temperature: 0,
        valveMode: 'Auto',
        bottleWeightGrams: 0,
      );
    });
  }

  Future<void> setValveMode(String mode) async {
    if (_deviceRef == null || !_firebaseReady) {
      print('[ESP001] Cannot write valve - Firebase not ready');
      throw Exception('Firebase not initialized');
    }
    try {
      final valveValue = _toValveMode(mode);
      print('[ESP001] 🔄 Writing valve: $valveValue');
      await _deviceRef!.child('Valve').set(valveValue);
      print('[ESP001] ✓ Valve written: $valveValue');
    } catch (e, stack) {
      print('[ESP001] ERROR writing valve: $e\n$stack');
      rethrow;
    }
  }

  int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is num) return value.toInt();
    final parsed = int.tryParse('$value');
    print('[ESP001] _toInt($value) = ${parsed ?? 0}');
    return parsed ?? 0;
  }

  double _toDouble(dynamic value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is num) return value.toDouble();
    final parsed = double.tryParse('$value');
    print('[ESP001] _toDouble($value) = ${parsed ?? 0.0}');
    return parsed ?? 0.0;
  }

  String _toValveMode(dynamic value) {
    if (value == null) return 'Auto';
    final normalized = '$value'.trim().toLowerCase();
    if (normalized == 'open') return 'Open';
    if (normalized == 'close' || normalized == 'closed') return 'Close';
    return 'Auto';
  }

  double _extractBottleWeightGrams(Map<String, dynamic> data) {
    const possibleKeys = [
      'Weight',
      'weight',
      'Load',
      'load',
      'BottleWeight',
      'bottleWeight',
      'BottleWeightGrams',
      'bottleWeightGrams',
      'salineWeight',
    ];

    for (final key in possibleKeys) {
      if (data.containsKey(key)) {
        return _toDouble(data[key]);
      }
    }

    return 0;
  }
}
