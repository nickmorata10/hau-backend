import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import '../widgets/responsive_body.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  Future<void> _login() async {
    if (_usernameCtrl.text.isEmpty || _passwordCtrl.text.isEmpty) {
      setState(() => _error = 'Please fill in all fields');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final res = await ApiService()
          .login(_usernameCtrl.text.trim(), _passwordCtrl.text);
      if (res['token'] != null) {
        final isAdmin = res['is_admin'] == true || res['role'] == 'admin';
        ApiService().setAuth(
          res['token'],
          res['player_id'],
          isAdmin: isAdmin,
        );
        if (mounted) Navigator.pushReplacementNamed(context, '/dashboard');
      } else {
        setState(() => _error = res['message'] ?? 'Invalid credentials');
      }
    } catch (e) {
      setState(() => _error = 'Connection failed. Check VPN.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      body: SafeArea(
        child: ResponsiveBody(
          maxWidth: 520,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: SingleChildScrollView(
            child: Column(
            children: [
              const SizedBox(height: 52),

              Center(
                child: SizedBox(
                  width: 104,
                  height: 104,
                  child: Image.asset(
                    'assets/images/pikachu.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              const SizedBox(height: 18),

              Text(
                'Welcome Back',
                style: GoogleFonts.pressStart2p(
                  fontSize: 20,
                  color: AppTheme.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 8),

              Text(
                'Sign in to your hunter account',
                style: GoogleFonts.exo2(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                ),
              ),

              const SizedBox(height: 34),

              // Username field
              TextField(
                controller: _usernameCtrl,
                style: GoogleFonts.exo2(color: AppTheme.textPrimary),
                decoration: const InputDecoration(labelText: 'Username'),
              ),

              const SizedBox(height: 16),

              // Password field
              TextField(
                controller: _passwordCtrl,
                obscureText: true,
                style: GoogleFonts.exo2(color: AppTheme.textPrimary),
                decoration: const InputDecoration(labelText: 'Password'),
                onSubmitted: (_) => _login(),
              ),

              if (_error != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.accentRed.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.accentRed.withOpacity(0.3)),
                  ),
                  child: Text(
                    _error!,
                    style: GoogleFonts.exo2(
                        color: AppTheme.accentRed, fontSize: 12),
                  ),
                ),
              ],

              const SizedBox(height: 26),

              // Sign In button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _login,
                  child: _loading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          'SIGN IN',
                          style: GoogleFonts.pressStart2p(
                              fontSize: 11, color: Colors.white),
                        ),
                ),
              ),

              const SizedBox(height: 30),

              Row(
                children: [
                  const Expanded(child: Divider(color: AppTheme.borderColor)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text('or',
                        style: GoogleFonts.exo2(
                            color: AppTheme.textMuted, fontSize: 12)),
                  ),
                  const Expanded(child: Divider(color: AppTheme.borderColor)),
                ],
              ),

              const SizedBox(height: 18),

              GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/register'),
                child: Text(
                  'Create new account',
                  style: GoogleFonts.exo2(
                    color: AppTheme.accentBlueBright,
                    fontSize: 13,
                    decoration: TextDecoration.underline,
                    decorationColor: AppTheme.accentBlueBright,
                  ),
                ),
              ),

              const SizedBox(height: 8),
              Text(
                'Admin test: admin / admin123',
                style: GoogleFonts.exo2(
                  color: AppTheme.textMuted,
                  fontSize: 10,
                ),
              ),

              const SizedBox(height: 36),
            ],
            ),
          ),
        ),
      ),
    );
  }
}
