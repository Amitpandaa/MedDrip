import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  final String role;
  final VoidCallback onLogout;
  const SettingsScreen({super.key, required this.role, required this.onLogout});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  double _salineWarn = 30;
  double _salineCrit = 15;
  double _dripMin = 25;
  double _dripMax = 80;
  bool _pushNotif = true;
  bool _inAppAlerts = true;
  bool _buzzer = false;

  String get _name => widget.role == 'Nurse'
      ? 'Riya Desai'
      : widget.role == 'Doctor'
          ? 'Dr. Verma'
          : 'Admin User';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      body: Column(
        children: [
          Container(
            color: const Color(0xFF0B1628),
            child: const SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 14, 20, 16),
                child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Settings',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w500,
                            color: Colors.white))),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 20),
              children: [
                _sectionLabel('ACCOUNT'),
                _card(children: [
                  _infoRow('Name', _name),
                  _divider(),
                  _infoRow('Role', widget.role),
                  _divider(),
                  _infoRow('Ward', 'Ward B', isLast: true),
                ]),
                _sectionLabel('ALERT THRESHOLDS'),
                _card(children: [
                  _sliderRow(
                      'Saline warn below',
                      '${_salineWarn.round()}%',
                      _salineWarn,
                      10,
                      50,
                      (v) => setState(() => _salineWarn = v)),
                  _divider(),
                  _sliderRow(
                      'Critical below',
                      '${_salineCrit.round()}%',
                      _salineCrit,
                      5,
                      25,
                      (v) => setState(() => _salineCrit = v)),
                ]),
                _card(children: [
                  _sliderRow('Min drip rate', '${_dripMin.round()}', _dripMin,
                      10, 40, (v) => setState(() => _dripMin = v)),
                  _divider(),
                  _sliderRow('Max drip rate', '${_dripMax.round()}', _dripMax,
                      60, 120, (v) => setState(() => _dripMax = v),
                      isLast: true),
                ]),
                _sectionLabel('NOTIFICATIONS'),
                _card(children: [
                  _toggleRow('Push Notifications', _pushNotif,
                      (v) => setState(() => _pushNotif = v)),
                  _divider(),
                  _toggleRow('In-App Alerts', _inAppAlerts,
                      (v) => setState(() => _inAppAlerts = v)),
                  _divider(),
                  _toggleRow('Buzzer (device)', _buzzer,
                      (v) => setState(() => _buzzer = v),
                      isLast: true),
                ]),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: ElevatedButton(
                    onPressed: () => _confirmLogout(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFEE2E2),
                      foregroundColor: const Color(0xFF991B1B),
                      elevation: 0,
                      minimumSize: const Size(double.infinity, 46),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Log Out',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w500)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
        context: context,
        builder: (_) => AlertDialog(
              title: const Text('Log Out'),
              content: const Text('Are you sure you want to log out?'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel')),
                TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      widget.onLogout();
                    },
                    child: const Text('Log Out',
                        style: TextStyle(color: Color(0xFFEF4444)))),
              ],
            ));
  }

  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
        child: Text(text,
            style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Color(0xFF64748B),
                letterSpacing: 0.8)),
      );

  Widget _card({required List<Widget> children}) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
        child: Container(
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0), width: 0.5)),
          child: Column(children: children),
        ),
      );

  Widget _divider() => const Divider(
      height: 0, thickness: 0.5, indent: 16, color: Color(0xFFF1F5F9));

  Widget _infoRow(String label, String value, {bool isLast = false}) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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

  Widget _toggleRow(String label, bool value, Function(bool) onChanged,
          {bool isLast = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(children: [
          Text(label,
              style: const TextStyle(fontSize: 13, color: Color(0xFF334155))),
          const Spacer(),
          Switch(
              value: value,
              onChanged: onChanged,
              activeThumbColor: const Color(0xFF2563EB),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap),
        ]),
      );

  Widget _sliderRow(String label, String display, double value, double min,
          double max, Function(double) onChanged,
          {bool isLast = false}) =>
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(label,
                style: const TextStyle(fontSize: 13, color: Color(0xFF334155))),
            const Spacer(),
            Text(display,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF2563EB))),
          ]),
          SliderTheme(
            data: const SliderThemeData(
                thumbShape: RoundSliderThumbShape(enabledThumbRadius: 8),
                overlayShape: RoundSliderOverlayShape(overlayRadius: 16),
                trackHeight: 3),
            child: Slider(
                value: value,
                min: min,
                max: max,
                onChanged: onChanged,
                activeColor: const Color(0xFF2563EB),
                inactiveColor: const Color(0xFFE2E8F0)),
          ),
        ]),
      );
}
