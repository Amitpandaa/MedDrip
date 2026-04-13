import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:math';
import '../models/patient.dart';

class PatientDetailScreen extends StatelessWidget {
  final Patient patient;
  final ValueListenable<int> refreshTick;
  final ValueChanged<String> onValveChanged;

  const PatientDetailScreen({
    super.key,
    required this.patient,
    required this.refreshTick,
    required this.onValveChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: refreshTick,
      builder: (context, _, __) {
        final status = patient.status;
        return Scaffold(
          backgroundColor: const Color(0xFFF0F4F8),
          body: Column(
            children: [
              Container(
                color: const Color(0xFF0B1628),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextButton.icon(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.arrow_back_ios,
                                size: 13, color: Color(0xFF7B9CBF)),
                            label: const Text('Back',
                                style: TextStyle(
                                    color: Color(0xFF7B9CBF), fontSize: 13)),
                            style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero,
                                tapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap),
                          ),
                          const SizedBox(height: 6),
                          Row(children: [
                            Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Text(patient.name,
                                      style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.white)),
                                  const SizedBox(height: 2),
                                  Text(
                                      'Bed ${patient.bed} · Ward ${patient.ward}',
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF7B9CBF))),
                                ])),
                            _StatusBadge(status: status),
                          ]),
                        ]),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    // Gauge
                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: const Color(0xFFE2E8F0), width: 0.5)),
                      child: Column(children: [
                        CustomPaint(
                            size: const Size(180, 110),
                            painter: _GaugePainter(
                                value: patient.salineLevel / 100)),
                        const SizedBox(height: 4),
                        Text(
                            '${patient.salineLevel.toStringAsFixed(0)}% Saline Level',
                            style: const TextStyle(
                                fontSize: 13, color: Color(0xFF64748B))),
                      ]),
                    ),

                    // Drip chart
                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: const Color(0xFFE2E8F0), width: 0.5)),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Drip Rate (last 10 readings)',
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF0F172A))),
                            const SizedBox(height: 10),
                            SizedBox(
                                height: 80,
                                child: CustomPaint(
                                    size: const Size(double.infinity, 80),
                                    painter: _ChartPainter(
                                        values: patient.dripHistory))),
                          ]),
                    ),

                    // Info rows
                    Container(
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: const Color(0xFFE2E8F0), width: 0.5)),
                      child: Column(children: [
                        _InfoRow(
                            label: 'Drip Rate',
                            value: '${patient.dripRate} drops/min'),
                        _InfoRow(
                            label: 'Temperature',
                            value:
                                '${patient.temperature.toStringAsFixed(1)}°C'),
                        _InfoRow(
                            label: 'Bottle Weight',
                            value:
                                '${(patient.bottleWeightGrams ?? 0).toStringAsFixed(0)} g'),
                        _InfoRow(
                            label: 'Saline Volume',
                            value:
                                '${(patient.salineVolumeMl ?? 0).toStringAsFixed(0)} mL'),
                        _InfoRow(label: 'Valve Mode', value: patient.valveMode),
                        _InfoRow(label: 'Device ID', value: patient.id),
                        _InfoRow(
                            label: 'Last Updated',
                            value: _now(),
                            isLast: true,
                            pulse: true),
                      ]),
                    ),

                    const SizedBox(height: 10),

                    // Valve control
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: const Color(0xFFE2E8F0), width: 0.5)),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Valve Control',
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF0F172A))),
                            const SizedBox(height: 10),
                            _ValveControl(
                              selected: patient.valveMode,
                              onChanged: onValveChanged,
                            ),
                          ]),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _now() {
    final n = DateTime.now();
    return '${n.hour}:${n.minute.toString().padLeft(2, '0')}:${n.second.toString().padLeft(2, '0')}';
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
            style: TextStyle(
                fontSize: 10, fontWeight: FontWeight.w500, color: fg)));
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isLast;
  final bool pulse;
  const _InfoRow(
      {required this.label,
      required this.value,
      this.isLast = false,
      this.pulse = false});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
          border: isLast
              ? null
              : const Border(
                  bottom: BorderSide(color: Color(0xFFF1F5F9), width: 0.5))),
      child: Row(children: [
        Text(label,
            style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
        const Spacer(),
        Text(value,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF0F172A))),
      ]),
    );
  }
}

class _ValveControl extends StatefulWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const _ValveControl({
    required this.selected,
    required this.onChanged,
  });

  @override
  State<_ValveControl> createState() => _ValveControlState();
}

class _ValveControlState extends State<_ValveControl> {
  @override
  Widget build(BuildContext context) {
    return Row(
        children: ['Auto', 'Open', 'Close'].map((mode) {
      final active = widget.selected == mode;
      return Expanded(
          child: Padding(
        padding: EdgeInsets.only(right: mode != 'Close' ? 8 : 0),
        child: GestureDetector(
          onTap: () => widget.onChanged(mode),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 9),
            decoration: BoxDecoration(
              color: active ? const Color(0xFF2563EB) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: active
                      ? const Color(0xFF2563EB)
                      : const Color(0xFFE2E8F0)),
            ),
            child: Text(mode,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 12,
                    color: active ? Colors.white : const Color(0xFF475569),
                    fontWeight: FontWeight.w500)),
          ),
        ),
      ));
    }).toList());
  }
}

class _GaugePainter extends CustomPainter {
  final double value;
  _GaugePainter({required this.value});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 0.88;
    const r = 70.0;

    final bgPaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    final fgPaint = Paint()
      ..color = value <= 0.15
          ? const Color(0xFFEF4444)
          : value <= 0.30
              ? const Color(0xFFF59E0B)
              : const Color(0xFF22C55E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: r), pi, pi,
        false, bgPaint);
    canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: r), pi,
        pi * value, false, fgPaint);

    final tp = TextPainter(
        text: TextSpan(
            text: '${(value * 100).round()}%',
            style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w500,
                color: Color(0xFF0F172A))),
        textDirection: TextDirection.ltr)
      ..layout();
    tp.paint(canvas, Offset(cx - tp.width / 2, cy - tp.height / 2 - 10));
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.value != value;
}

class _ChartPainter extends CustomPainter {
  final List<double> values;
  _ChartPainter({required this.values});

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) {
      return;
    }
    final mn = values.reduce(min) - 5;
    final mx = values.reduce(max) + 5;
    final paint = Paint()
      ..color = const Color(0xFF2563EB)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round;
    final dotPaint = Paint()
      ..color = const Color(0xFF2563EB)
      ..style = PaintingStyle.fill;

    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = (i / (values.length - 1)) * size.width;
      final y = size.height - ((values[i] - mn) / (mx - mn)) * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
      canvas.drawCircle(Offset(x, y), 3, dotPaint);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_ChartPainter old) => old.values != values;
}
