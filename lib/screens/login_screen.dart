import 'package:flutter/material.dart';
import 'dart:math';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  String _selectedRole = 'Nurse';
  String? _emailError;
  String? _passwordError;

  late AnimationController _logoController;
  late AnimationController _cardController;
  late AnimationController _orbController;
  late AnimationController _shakeController;

  late Animation<double> _logoScale;
  late Animation<Offset> _cardSlide;
  late Animation<double> _cardFade;
  late Animation<double> _orbAnim;
  late Animation<double> _shakeAnim;

  final Map<String, Map<String, String>> _creds = {
    'Nurse': {'email': 'riya.desai@hospital.in', 'pw': 'nurse123'},
    'Doctor': {'email': 'dr.verma@hospital.in', 'pw': 'doc123'},
    'Admin': {'email': 'admin@hospital.in', 'pw': 'admin123'},
  };

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1800))
      ..repeat(reverse: true);
    _cardController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700))
      ..forward();
    _orbController =
        AnimationController(vsync: this, duration: const Duration(seconds: 5))
          ..repeat(reverse: true);
    _shakeController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));

    _logoScale = Tween<double>(begin: 1.0, end: 1.06).animate(
        CurvedAnimation(parent: _logoController, curve: Curves.easeInOut));
    _cardSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(
            parent: _cardController, curve: Curves.easeOutCubic));
    _cardFade = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _cardController, curve: Curves.easeOut));
    _orbAnim = Tween<double>(begin: 0, end: 1).animate(_orbController);
    _shakeAnim = Tween<double>(begin: 0, end: 1).animate(_shakeController);
  }

  @override
  void dispose() {
    _logoController.dispose();
    _cardController.dispose();
    _orbController.dispose();
    _shakeController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _doLogin() async {
    setState(() {
      _emailError = null;
      _passwordError = null;
    });

    if (_emailController.text.trim().isEmpty) {
      setState(() => _emailError = 'Please enter your email or staff ID');
      return;
    }

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 1400));

    final cred = _creds[_selectedRole]!;
    if (_passwordController.text.isNotEmpty &&
        _passwordController.text != cred['pw']) {
      setState(() {
        _passwordError = 'Incorrect password. Please try again.';
        _isLoading = false;
      });
      _shakeController.forward(from: 0);
      return;
    }

    setState(() => _isLoading = false);
    if (!mounted) return;
    _navigateToHome(_selectedRole);
  }

  void _loginAsGuest() {
    if (_isLoading || !mounted) return;
    _navigateToHome('Guest');
  }

  void _navigateToHome(String role) {
    if (!mounted) return;
    Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => HomeScreen(role: role),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 500),
        ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF060F1E),
      body: Stack(
        children: [
          // Animated orbs
          AnimatedBuilder(
            animation: _orbAnim,
            builder: (_, __) {
              final v = _orbAnim.value;
              return Stack(children: [
                Positioned(
                    top: -40 + v * 30,
                    left: -60 + v * 10,
                    child: _orb(200, const Color(0xFF2563EB), 0.18)),
                Positioned(
                    top: 100 - v * 20,
                    right: -40 + v * 5,
                    child: _orb(160, const Color(0xFF10B981), 0.12)),
                Positioned(
                    bottom: 200 + v * 15,
                    left: 20 + v * 8,
                    child: _orb(120, const Color(0xFF6366F1), 0.15)),
              ]);
            },
          ),

          SafeArea(
            child: Column(
              children: [
                // Top logo area
                Expanded(
                  flex: 4,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Logo
                        AnimatedBuilder(
                          animation: _logoScale,
                          builder: (_, child) => Transform.scale(
                              scale: _logoScale.value, child: child),
                          child: Stack(alignment: Alignment.center, children: [
                            _ring(80, const Color(0xFF2563EB), 0.3, 1.5),
                            _ring(64, const Color(0xFF2563EB), 0.15, 1.0),
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF1A2E4A),
                                      Color(0xFF0D1F35)
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                    color: const Color(0xFF2563EB)
                                        .withValues(alpha: 0.4)),
                                boxShadow: [
                                  BoxShadow(
                                      color: const Color(0xFF2563EB)
                                          .withValues(alpha: 0.3),
                                      blurRadius: 20)
                                ],
                              ),
                              child: const Icon(Icons.water_drop,
                                  color: Color(0xFF2563EB), size: 26),
                            ),
                          ]),
                        ),
                        const SizedBox(height: 16),
                        const Text('MedDrip',
                            style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                                letterSpacing: -0.5)),
                        const SizedBox(height: 6),
                        const Text('SMART IV SALINE MONITORING',
                            style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF4A6FA5),
                                letterSpacing: 1.5)),
                      ],
                    ),
                  ),
                ),

                // Login card
                AnimatedBuilder(
                  animation: _shakeAnim,
                  builder: (_, child) {
                    final shake = sin(_shakeAnim.value * pi * 5) * 8;
                    return Transform.translate(
                        offset: Offset(shake, 0), child: child);
                  },
                  child: SlideTransition(
                    position: _cardSlide,
                    child: FadeTransition(
                      opacity: _cardFade,
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Color(0xFF0D1A2D),
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(28)),
                          border: Border(
                              top: BorderSide(
                                  color: Color(0xFF2563EB), width: 0.5)),
                        ),
                        padding: const EdgeInsets.fromLTRB(24, 26, 24, 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Welcome back',
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFFE2E8F0))),
                            const SizedBox(height: 4),
                            const Text('Sign in to continue monitoring',
                                style: TextStyle(
                                    fontSize: 12, color: Color(0xFF3A557A))),
                            const SizedBox(height: 18),

                            // Role selector
                            const Text('SIGN IN AS',
                                style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF3A557A),
                                    letterSpacing: 1)),
                            const SizedBox(height: 8),
                            Row(
                              children: ['Nurse', 'Doctor', 'Admin']
                                  .map((role) => Expanded(
                                        child: Padding(
                                          padding: EdgeInsets.only(
                                              right: role != 'Admin' ? 6 : 0),
                                          child: GestureDetector(
                                            onTap: () => setState(() {
                                              _selectedRole = role;
                                              _emailController.clear();
                                            }),
                                            child: AnimatedContainer(
                                              duration: const Duration(
                                                  milliseconds: 200),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 9),
                                              decoration: BoxDecoration(
                                                color: _selectedRole == role
                                                    ? const Color(0xFF1D3560)
                                                    : Colors.transparent,
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                                border: Border.all(
                                                    color: _selectedRole == role
                                                        ? const Color(
                                                            0xFF2563EB)
                                                        : const Color(
                                                            0xFF1A2E4A)),
                                                boxShadow: _selectedRole == role
                                                    ? [
                                                        BoxShadow(
                                                            color: const Color(
                                                                    0xFF2563EB)
                                                                .withValues(
                                                                    alpha: 0.2),
                                                            blurRadius: 12)
                                                      ]
                                                    : [],
                                              ),
                                              child: Text(role,
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                      fontSize: 12,
                                                      color:
                                                          _selectedRole == role
                                                              ? const Color(
                                                                  0xFF60A5FA)
                                                              : const Color(
                                                                  0xFF4A6FA5),
                                                      fontWeight:
                                                          FontWeight.w500)),
                                            ),
                                          ),
                                        ),
                                      ))
                                  .toList(),
                            ),
                            const SizedBox(height: 16),

                            // Email field
                            _buildFieldLabel('EMAIL / STAFF ID'),
                            const SizedBox(height: 6),
                            _buildTextField(
                              controller: _emailController,
                              hint: _creds[_selectedRole]!['email']!,
                              error: _emailError,
                              onChanged: (_) =>
                                  setState(() => _emailError = null),
                            ),
                            if (_emailError != null) _errorText(_emailError!),
                            const SizedBox(height: 12),

                            // Password field
                            _buildFieldLabel('PASSWORD'),
                            const SizedBox(height: 6),
                            _buildTextField(
                              controller: _passwordController,
                              hint: '••••••••',
                              obscure: _obscurePassword,
                              error: _passwordError,
                              onChanged: (_) =>
                                  setState(() => _passwordError = null),
                              suffix: IconButton(
                                icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    color: const Color(0xFF3A557A),
                                    size: 18),
                                onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword),
                              ),
                            ),
                            if (_passwordError != null)
                              _errorText(_passwordError!),

                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                  onPressed: () {},
                                  child: const Text('Forgot password?',
                                      style: TextStyle(
                                          color: Color(0xFF2563EB),
                                          fontSize: 12))),
                            ),

                            // Sign In button
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(colors: [
                                    Color(0xFF1D4ED8),
                                    Color(0xFF2563EB)
                                  ]),
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(
                                        color: const Color(0xFF2563EB)
                                            .withValues(alpha: 0.35),
                                        blurRadius: 16,
                                        offset: const Offset(0, 6))
                                  ],
                                ),
                                child: ElevatedButton(
                                  onPressed: _isLoading ? null : _doLogin,
                                  style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.transparent,
                                      shadowColor: Colors.transparent,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(14))),
                                  child: _isLoading
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                              color: Colors.white,
                                              strokeWidth: 2))
                                      : const Text('Sign In',
                                          style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.white)),
                                ),
                              ),
                            ),

                            const SizedBox(height: 14),
                            const Row(children: [
                              Expanded(
                                  child: Divider(color: Color(0xFF112033))),
                              Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 10),
                                  child: Text('or continue with',
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: Color(0xFF1A2E4A)))),
                              Expanded(
                                  child: Divider(color: Color(0xFF112033))),
                            ]),
                            const SizedBox(height: 12),

                            // Biometric button
                            SizedBox(
                              width: double.infinity,
                              height: 46,
                              child: OutlinedButton.icon(
                                onPressed: _doLogin,
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                      color: Color(0xFF1A2E4A)),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14)),
                                  foregroundColor: const Color(0xFF4A6FA5),
                                ),
                                icon: const Icon(Icons.fingerprint, size: 18),
                                label: const Text('Biometric Login',
                                    style: TextStyle(fontSize: 13)),
                              ),
                            ),

                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              height: 44,
                              child: OutlinedButton.icon(
                                onPressed: _loginAsGuest,
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                      color: Color(0xFF2A436A)),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14)),
                                  foregroundColor: const Color(0xFF93C5FD),
                                ),
                                icon: const Icon(Icons.play_circle_outline,
                                    size: 18),
                                label: const Text('Demo Login as Guest',
                                    style: TextStyle(fontSize: 13)),
                              ),
                            ),

                            const SizedBox(height: 14),
                            const Center(
                                child: Text(
                                    'MedDrip v2.1  ·  HIPAA Compliant  ·  AES-256 Encrypted',
                                    style: TextStyle(
                                        fontSize: 10,
                                        color: Color(0xFF1E3A5F)))),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _orb(double size, Color color, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
          shape: BoxShape.circle, color: color.withValues(alpha: opacity)),
    );
  }

  Widget _ring(double size, Color color, double opacity, double width) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
              color: color.withValues(alpha: opacity), width: width)),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(label,
        style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: Color(0xFF3A557A),
            letterSpacing: 0.8));
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    bool obscure = false,
    String? error,
    Function(String)? onChanged,
    Widget? suffix,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      onChanged: onChanged,
      style: const TextStyle(color: Color(0xFFE2E8F0), fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF1E3A5F), fontSize: 13),
        filled: true,
        fillColor: const Color(0xFF071120),
        suffixIcon: suffix,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF1A2E4A))),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
                color: error != null ? Colors.red : const Color(0xFF1A2E4A))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5)),
      ),
    );
  }

  Widget _errorText(String msg) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(msg,
          style: const TextStyle(fontSize: 11, color: Color(0xFFF87171))),
    );
  }
}
