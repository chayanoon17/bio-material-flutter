import 'package:flutter/material.dart';
import '../service/bio_auth_service.dart';
import 'home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  bool _isAuthenticating = false;
  bool _showPinMode = false;
  bool _biometricSupported = true;
  bool _hasFace = false;
  String? _statusMessage;
  final _pinController = TextEditingController();
  static const String _demoPin = '1234'; // PIN สำหรับ demo

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _checkCapability();
  }

  Future<void> _checkCapability() async {
    final supported = await BioAuthService.isDeviceSupported();
    final hasFace = supported ? await BioAuthService.hasFaceAuth() : false;
    if (mounted) {
      setState(() {
        _biometricSupported = supported;
        _hasFace = hasFace;
        // ถ้าไม่รองรับ biometric ให้เปิด PIN mode ทันที
        if (!supported) _showPinMode = true;
      });
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _authenticateBiometric() async {
    if (_isAuthenticating) return;
    setState(() {
      _isAuthenticating = true;
      _statusMessage = null;
    });

    final result = await BioAuthService.authenticateWithFace();

    if (!mounted) return;

    if (result.success) {
      _navigateHome();
    } else {
      setState(() {
        _isAuthenticating = false;
        _statusMessage = result.error ?? 'การยืนยันตัวตนไม่สำเร็จ';
      });
    }
  }

  void _authenticatePin() {
    if (_pinController.text == _demoPin) {
      _navigateHome();
    } else {
      setState(() {
        _statusMessage = 'PIN ไม่ถูกต้อง กรุณาลองใหม่';
        _pinController.clear();
      });
    }
  }

  void _navigateHome() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const HomePage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0D0D1A), Color(0xFF12123A), Color(0xFF0A2463)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ===== App Icon =====
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0x14FFFFFF),
                      border: Border.all(
                        color: const Color(0xFF4CC9F0),
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.biotech_rounded,
                      size: 46,
                      color: Color(0xFF4CC9F0),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Biomaterial',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'ระบบจัดการวัสดุชีวภาพ',
                    style: TextStyle(fontSize: 14, color: Color(0x80FFFFFF)),
                  ),
                  const SizedBox(height: 48),

                  // ===== Toggle Tabs =====
                  if (_biometricSupported)
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0x1AFFFFFF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _tabButton(
                            icon: Icons.face_retouching_natural,
                            label: 'ใบหน้า',
                            active: !_showPinMode,
                            onTap: () => setState(() => _showPinMode = false),
                          ),
                          _tabButton(
                            icon: Icons.pin_outlined,
                            label: 'PIN',
                            active: _showPinMode,
                            onTap: () => setState(() => _showPinMode = true),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 40),

                  // ===== FACE MODE =====
                  if (!_showPinMode) ...[
                    ScaleTransition(
                      scale: _isAuthenticating
                          ? _pulseAnimation
                          : const AlwaysStoppedAnimation(1.0),
                      child: GestureDetector(
                        onTap: _isAuthenticating
                            ? null
                            : _authenticateBiometric,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 150,
                              height: 150,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _isAuthenticating
                                      ? const Color(0x707209B7)
                                      : const Color(0x554CC9F0),
                                  width: 2,
                                ),
                              ),
                            ),
                            Container(
                              width: 124,
                              height: 124,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: _isAuthenticating
                                      ? const [
                                          Color(0xFF7209B7),
                                          Color(0xFF3A0CA3),
                                        ]
                                      : const [
                                          Color(0xFF4361EE),
                                          Color(0xFF4CC9F0),
                                        ],
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x604361EE),
                                    blurRadius: 40,
                                    spreadRadius: 4,
                                  ),
                                ],
                              ),
                              child: Icon(
                                _isAuthenticating
                                    ? Icons.face_retouching_natural
                                    : (_hasFace
                                          ? Icons.face_retouching_natural
                                          : Icons.face_unlock_outlined),
                                size: 62,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _isAuthenticating
                          ? const Column(
                              key: ValueKey('scanning'),
                              children: [
                                SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Color(0xFF4CC9F0),
                                  ),
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'กำลังสแกนใบหน้า...',
                                  style: TextStyle(
                                    color: Color(0xCCFFFFFF),
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              key: const ValueKey('idle'),
                              children: [
                                const Text(
                                  'แตะเพื่อสแกนใบหน้า',
                                  style: TextStyle(
                                    color: Color(0xE6FFFFFF),
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _hasFace
                                      ? 'Face ID พร้อมใช้งาน ✓'
                                      : 'ใช้ลายนิ้วมือหรือ PIN แทนได้',
                                  style: TextStyle(
                                    color: _hasFace
                                        ? const Color(0xFF4CC9F0)
                                        : const Color(0x66FFFFFF),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ],

                  // ===== PIN MODE =====
                  if (_showPinMode) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 24,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0x14FFFFFF),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0x334CC9F0)),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.lock_outline_rounded,
                            color: Color(0xFF4CC9F0),
                            size: 40,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'ใส่ PIN เพื่อเข้าสู่ระบบ',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 20),
                          TextField(
                            controller: _pinController,
                            keyboardType: TextInputType.number,
                            obscureText: true,
                            maxLength: 6,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              letterSpacing: 12,
                            ),
                            decoration: InputDecoration(
                              counterText: '',
                              hintText: '••••',
                              hintStyle: const TextStyle(
                                color: Color(0x40FFFFFF),
                                fontSize: 28,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0x334CC9F0),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFF4CC9F0),
                                  width: 2,
                                ),
                              ),
                              filled: true,
                              fillColor: const Color(0x0DFFFFFF),
                            ),
                            onSubmitted: (_) => _authenticatePin(),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _authenticatePin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF4361EE),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'เข้าสู่ระบบ',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Demo hint
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0x1A4CC9F0),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              '🔑 Demo PIN: 1234',
                              style: TextStyle(
                                color: Color(0xFF4CC9F0),
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // ===== Error =====
                  if (_statusMessage != null) ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0x26F72585),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0x55F72585)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            color: Color(0xFFF72585),
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _statusMessage!,
                              style: const TextStyle(
                                color: Color(0xFFF72585),
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabButton({
    required IconData icon,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF4361EE) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: active ? Colors.white : const Color(0x80FFFFFF),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: active ? Colors.white : const Color(0x80FFFFFF),
                fontSize: 13,
                fontWeight: active ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
