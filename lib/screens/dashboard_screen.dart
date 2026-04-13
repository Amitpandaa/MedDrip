import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../models/patient.dart';
import 'home_screen.dart';
import 'patient_detail_screen.dart';

class DashboardScreen extends StatelessWidget {
  final List<Patient> patients;
  final ValueChanged<String> onValveChanged;
  final ValueListenable<int> patientRefreshTick;
  final RealtimeStatus realtimeStatus;
  final DateTime? lastUpdated;
  const DashboardScreen({
    super.key,
    required this.patients,
    required this.onValveChanged,
    required this.patientRefreshTick,
    required this.realtimeStatus,
    required this.lastUpdated,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      body: Column(
        children: [
          // Top bar
          Container(
            color: const Color(0xFF0B1628),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('MedDrip',
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white)),
                          const SizedBox(height: 2),
                          Text(
                            'Ward B — ${patients.length} ${patients.length == 1 ? 'patient' : 'patients'} online',
                            style: const TextStyle(
                                fontSize: 12, color: Color(0xFF7B9CBF)),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A2E4A),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: _RealtimeStatusIndicator(
                        status: realtimeStatus,
                        lastUpdated: lastUpdated,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Patient cards
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(top: 4, bottom: 12),
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 14, 16, 6),
                  child: Text('PATIENTS',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF64748B),
                          letterSpacing: 0.8)),
                ),
                ...patients.map((p) => _PatientCard(
                    patient: p,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PatientDetailScreen(
                            patient: p,
                            refreshTick: patientRefreshTick,
                            onValveChanged: onValveChanged,
                          ),
                        ),
                      );
                    })),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RealtimeStatusIndicator extends StatelessWidget {
  final RealtimeStatus status;
  final DateTime? lastUpdated;

  const _RealtimeStatusIndicator({
    required this.status,
    required this.lastUpdated,
  });

  @override
  Widget build(BuildContext context) {
    final color = status == RealtimeStatus.connected
        ? const Color(0xFF22C55E)
        : status == RealtimeStatus.connecting
            ? const Color(0xFFF59E0B)
            : status == RealtimeStatus.noData
                ? const Color(0xFF94A3B8)
                : const Color(0xFFEF4444);

    final label = status == RealtimeStatus.connected
        ? 'Live'
        : status == RealtimeStatus.connecting
            ? 'Connecting'
            : status == RealtimeStatus.noData
                ? 'No Data'
                : 'Error';

    final updateText = lastUpdated == null
        ? '--:--:--'
        : '${lastUpdated!.hour.toString().padLeft(2, '0')}:${lastUpdated!.minute.toString().padLeft(2, '0')}:${lastUpdated!.second.toString().padLeft(2, '0')}';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          '$label · $updateText',
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFFBFD3EA),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _PatientCard extends StatelessWidget {
  final Patient patient;
  final VoidCallback onTap;
  const _PatientCard({required this.patient, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final status = patient.status;
    final borderColor = status == PatientStatus.critical
        ? const Color(0xFFFECACA)
        : status == PatientStatus.warning
            ? const Color(0xFFFDE68A)
            : const Color(0xFFE2E8F0);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                      child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(patient.name,
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF0F172A))),
                      const SizedBox(height: 2),
                      Text('Bed ${patient.bed}',
                          style: const TextStyle(
                              fontSize: 11, color: Color(0xFF94A3B8))),
                    ],
                  )),
                  _StatusBadge(status: status),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: patient.salineLevel / 100,
                  minHeight: 5,
                  backgroundColor: const Color(0xFFE2E8F0),
                  valueColor:
                      AlwaysStoppedAnimation(_levelColor(patient.salineLevel)),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _StatBox(
                      value:
                          '${(patient.salineVolumeMl ?? 0).toStringAsFixed(0)} mL',
                      label: 'Saline'),
                  const SizedBox(width: 6),
                  _StatBox(value: '${patient.dripRate}', label: 'drops/min'),
                  const SizedBox(width: 6),
                  _StatBox(
                      value: '${patient.temperature.toStringAsFixed(1)}°',
                      label: 'Temp°C'),
                ],
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Bottle load: ${(patient.bottleWeightGrams ?? 0).toStringAsFixed(0)} g',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _levelColor(double level) {
    if (level <= 15) return const Color(0xFFEF4444);
    if (level <= 30) return const Color(0xFFF59E0B);
    return const Color(0xFF22C55E);
  }
}

class _StatBox extends StatelessWidget {
  final String value;
  final String label;
  const _StatBox({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
        child: Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(10)),
      child: Column(children: [
        Text(value,
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Color(0xFF0B1628))),
        const SizedBox(height: 2),
        Text(label,
            style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8))),
      ]),
    ));
  }
}

class _StatusBadge extends StatelessWidget {
  final PatientStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final bg = status == PatientStatus.critical
        ? const Color(0xFFFEE2E2)
        : status == PatientStatus.warning
            ? const Color(0xFFFEF3C7)
            : const Color(0xFFDCFCE7);
    final fg = status == PatientStatus.critical
        ? const Color(0xFF991B1B)
        : status == PatientStatus.warning
            ? const Color(0xFF92400E)
            : const Color(0xFF166534);
    final label = status == PatientStatus.critical
        ? 'Critical'
        : status == PatientStatus.warning
            ? 'Warning'
            : 'Normal';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(label,
          style:
              TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: fg)),
    );
  }
}
