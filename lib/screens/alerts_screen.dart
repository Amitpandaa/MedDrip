import 'package:flutter/material.dart';
import '../models/patient.dart';

class AlertsScreen extends StatefulWidget {
  final List<Patient> patients;
  const AlertsScreen({super.key, required this.patients});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  final List<Map<String, String>> _alerts = [
    {'type': 'crit', 'text': 'Critical: Low saline level', 'sub': 'Arjun Mehta — B-103 — 14%', 'time': '2 min ago'},
    {'type': 'warn', 'text': 'Warning: Saline below 30%', 'sub': 'Priya Patel — B-102 — 28%', 'time': '8 min ago'},
    {'type': 'warn', 'text': 'High temperature detected', 'sub': 'Arjun Mehta — B-103 — 25.8°C', 'time': '15 min ago'},
    {'type': 'info', 'text': 'Device reconnected', 'sub': 'ESP-002 back online', 'time': '22 min ago'},
    {'type': 'info', 'text': 'Valve auto-adjusted', 'sub': 'Rahul Sharma — B-101', 'time': '35 min ago'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      body: Column(
        children: [
          Container(
            color: const Color(0xFF0B1628),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                child: Row(children: [
                  const Expanded(child: Text('Alerts', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500, color: Colors.white))),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(color: const Color(0xFFFEE2E2), borderRadius: BorderRadius.circular(20)),
                    child: Text('${_alerts.length} active', style: const TextStyle(fontSize: 11, color: Color(0xFF991B1B), fontWeight: FontWeight.w500)),
                  ),
                ]),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(top: 4, bottom: 12),
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 14, 16, 6),
                  child: Text('RECENT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF64748B), letterSpacing: 0.8)),
                ),
                ..._alerts.asMap().entries.map((entry) => _AlertItem(
                  alert: entry.value,
                  onResolve: () => setState(() => _alerts.removeAt(entry.key)),
                )),
                if (_alerts.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(40),
                    child: Column(children: [
                      Icon(Icons.check_circle_outline, size: 48, color: Color(0xFF22C55E)),
                      SizedBox(height: 12),
                      Text('All clear!', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFF334155))),
                      SizedBox(height: 4),
                      Text('No active alerts', style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8))),
                    ]),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertItem extends StatelessWidget {
  final Map<String, String> alert;
  final VoidCallback onResolve;
  const _AlertItem({required this.alert, required this.onResolve});

  @override
  Widget build(BuildContext context) {
    final type = alert['type']!;
    final dotColor = type == 'crit' ? const Color(0xFFEF4444) : type == 'warn' ? const Color(0xFFF59E0B) : const Color(0xFF3B82F6);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE2E8F0), width: 0.5)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 10, height: 10, margin: const EdgeInsets.only(top: 3), decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(alert['text']!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF0F172A))),
            const SizedBox(height: 2),
            Text('${alert['sub']} · ${alert['time']}', style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
          ])),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onResolve,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(8)),
              child: const Text('Resolve', style: TextStyle(fontSize: 11, color: Color(0xFF475569))),
            ),
          ),
        ]),
      ),
    );
  }
}
