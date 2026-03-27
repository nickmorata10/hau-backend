import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/responsive_body.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;
  final ApiService _apiService = ApiService();
  bool _isCheckingVpn = true;
  bool _isVpnConnected = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));
    _fadeAnim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _ctrl.forward();
    _checkVpnOnStart();
  }

  Future<void> _checkVpnOnStart() async {
    final connected = await _apiService.checkVpnStatus();
    if (!mounted) return;
    setState(() {
      _isCheckingVpn = false;
      _isVpnConnected = connected;
    });
  }

  Future<void> _goWithVpnCheck(String route) async {
    setState(() => _isCheckingVpn = true);
    final connected = await _apiService.checkVpnStatus();
    if (!mounted) return;
    setState(() {
      _isCheckingVpn = false;
      _isVpnConnected = connected;
    });

    if (connected) {
      Navigator.pushNamed(context, route);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'VPN is not connected. Open Tailscale and connect before signing in.',
        ),
      ),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.3),
            radius: 1.2,
            colors: [Color(0xFF1A1F3A), AppTheme.bgDark],
          ),
        ),
        child: SafeArea(
          child: ResponsiveBody(
            maxWidth: 520,
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: Column(
                  children: [
                    const Spacer(flex: 2),

                    // Pokemon logo text styled
                    Text(
                      'Pokémon',
                      style: GoogleFonts.pressStart2p(
                        fontSize: 28,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            color: AppTheme.accentBlue.withOpacity(0.6),
                            blurRadius: 20,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // HAUPokémon title
                    Text(
                      'HAUPokémon',
                      style: GoogleFonts.pressStart2p(
                        fontSize: 22,
                        color: AppTheme.textPrimary,
                        letterSpacing: 1,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'MONSTER HUNTER',
                      style: GoogleFonts.exo2(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                        letterSpacing: 4,
                        fontWeight: FontWeight.w300,
                      ),
                    ),

                    const Spacer(flex: 2),

                    if (_isCheckingVpn)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(
                          'Checking secure connection...',
                          style: GoogleFonts.exo2(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                            letterSpacing: 1.2,
                          ),
                        ),
                      )
                    else if (!_isVpnConnected)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(
                          'Connect to Tailscale VPN to access AWS services.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.exo2(
                            fontSize: 12,
                            color: Colors.redAccent.shade100,
                            letterSpacing: 0.7,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                    // Get Started button
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed:
                            _isCheckingVpn ? null : () => _goWithVpnCheck('/register'),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                              color: AppTheme.textPrimary, width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text(
                          'GET STARTED',
                          style: GoogleFonts.exo2(
                            color: AppTheme.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Sign In button
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed:
                            _isCheckingVpn ? null : () => _goWithVpnCheck('/login'),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                              color: AppTheme.textPrimary, width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text(
                          'SIGN IN',
                          style: GoogleFonts.exo2(
                            color: AppTheme.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
