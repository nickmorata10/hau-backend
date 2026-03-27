import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import '../widgets/responsive_body.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  Future<void> _register() async {
    if (_nameCtrl.text.isEmpty ||
        _usernameCtrl.text.isEmpty ||
        _passwordCtrl.text.isEmpty) {
      setState(() => _error = 'Please fill in all fields');
      return;
    }
    if (_passwordCtrl.text != _confirmCtrl.text) {
      setState(() => _error = 'Passwords do not match');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final res = await ApiService().register(
        _nameCtrl.text.trim(),
        _usernameCtrl.text.trim(),
        _passwordCtrl.text,
      );
      if (res['success'] == true || res['token'] != null) {
        if (res['token'] != null) {
          final isAdmin = res['is_admin'] == true || res['role'] == 'admin';
          ApiService().setAuth(
            res['token'],
            res['player_id'],
            isAdmin: isAdmin,
          );
          if (mounted) Navigator.pushReplacementNamed(context, '/dashboard');
        } else {
          if (mounted) Navigator.pushReplacementNamed(context, '/login');
        }
      } else {
        setState(() => _error = res['message'] ?? 'Registration failed');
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
              const SizedBox(height: 44),

              Center(
                child: SizedBox(
                  width: 104,
                  height: 104,
                  child: Image.asset(
                    'assets/images/charmander.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              const SizedBox(height: 18),

              Text(
                'Create Account',
                style: GoogleFonts.pressStart2p(
                  fontSize: 18,
                  color: AppTheme.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 8),

              Text(
                'Join the monster hunters',
                style: GoogleFonts.exo2(
                    fontSize: 13, color: AppTheme.textSecondary),
              ),

              const SizedBox(height: 30),

              TextField(
                controller: _nameCtrl,
                style: GoogleFonts.exo2(color: AppTheme.textPrimary),
                decoration: const InputDecoration(labelText: 'Name'),
              ),

              const SizedBox(height: 14),

              TextField(
                controller: _usernameCtrl,
                style: GoogleFonts.exo2(color: AppTheme.textPrimary),
                decoration: const InputDecoration(labelText: 'Username'),
              ),

              const SizedBox(height: 14),

              TextField(
                controller: _passwordCtrl,
                obscureText: true,
                style: GoogleFonts.exo2(color: AppTheme.textPrimary),
                decoration: const InputDecoration(labelText: 'Password'),
              ),

              const SizedBox(height: 14),

              TextField(
                controller: _confirmCtrl,
                obscureText: true,
                style: GoogleFonts.exo2(color: AppTheme.textPrimary),
                decoration:
                    const InputDecoration(labelText: 'Confirm Password'),
              ),

              if (_error != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.accentRed.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border:
                        Border.all(color: AppTheme.accentRed.withOpacity(0.3)),
                  ),
                  child: Text(_error!,
                      style: GoogleFonts.exo2(
                          color: AppTheme.accentRed, fontSize: 12)),
                ),
              ],

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _register,
                  child: _loading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : Text('Create Account',
                          style: GoogleFonts.pressStart2p(
                              fontSize: 10, color: Colors.white)),
                ),
              ),

              const SizedBox(height: 22),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Already have an account? ',
                      style: GoogleFonts.exo2(
                          color: AppTheme.textSecondary, fontSize: 12)),
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/login'),
                    child: Text('Sign In',
                        style: GoogleFonts.exo2(
                          color: AppTheme.accentBlueBright,
                          fontSize: 12,
                          decoration: TextDecoration.underline,
                          decorationColor: AppTheme.accentBlueBright,
                        )),
                  ),
                ],
              ),

              const SizedBox(height: 34),
            ],
            ),
          ),
        ),
      ),
    );
  }
}
