class Patient {
  final String id;
  final String name;
  final String bed;
  final String ward;
  double salineLevel;
  double? bottleWeightGrams;
  double? salineVolumeMl;
  int dripRate;
  double temperature;
  String valveMode;
  List<double> dripHistory;

  Patient({
    required this.id,
    required this.name,
    required this.bed,
    required this.ward,
    required this.salineLevel,
    this.bottleWeightGrams = 0,
    this.salineVolumeMl = 0,
    required this.dripRate,
    required this.temperature,
    required this.valveMode,
    required this.dripHistory,
  });

  PatientStatus get status {
    if (salineLevel <= 15 || temperature > 25.5) {
      return PatientStatus.critical;
    }
    if (salineLevel <= 30 || dripRate < 30 || dripRate > 70) {
      return PatientStatus.warning;
    }
    return PatientStatus.normal;
  }
}

enum PatientStatus { normal, warning, critical }

final List<Patient> samplePatients = [
  Patient(
    id: 'ESP-001',
    name: 'Rahul Sharma',
    bed: 'B-101',
    ward: 'B',
    salineLevel: 72,
    dripRate: 45,
    temperature: 23.4,
    valveMode: 'Auto',
    dripHistory: [43, 45, 44, 46, 45, 47, 45, 46, 44, 45],
  ),
  Patient(
    id: 'ESP-002',
    name: 'Priya Patel',
    bed: 'B-102',
    ward: 'B',
    salineLevel: 28,
    dripRate: 38,
    temperature: 24.1,
    valveMode: 'Auto',
    dripHistory: [55, 50, 45, 42, 40, 38, 36, 38, 37, 38],
  ),
  Patient(
    id: 'ESP-003',
    name: 'Arjun Mehta',
    bed: 'B-103',
    ward: 'B',
    salineLevel: 14,
    dripRate: 62,
    temperature: 25.8,
    valveMode: 'Auto',
    dripHistory: [60, 62, 65, 63, 64, 62, 61, 63, 62, 62],
  ),
  Patient(
    id: 'ESP-004',
    name: 'Sunita Rao',
    bed: 'B-104',
    ward: 'B',
    salineLevel: 55,
    dripRate: 51,
    temperature: 23.9,
    valveMode: 'Auto',
    dripHistory: [50, 51, 52, 50, 51, 52, 51, 50, 51, 51],
  ),
];
