import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/app_colors.dart';
import '../../models/app_user.dart';
import '../admin/admin_login_screen.dart';
import 'preference_picker_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isSignup = true;

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _pass2Ctrl = TextEditingController();

  String? nameError;
  String? emailError;
  String? passError;
  String? pass2Error;

  final _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _pass2Ctrl.dispose();
    super.dispose();
  }

  void _toggleMode() {
    setState(() {
      isSignup = !isSignup;
      nameError = null;
      emailError = null;
      passError = null;
      pass2Error = null;
    });
  }

  void _handleAuth() {
    setState(() {
      final email = _emailCtrl.text.trim();
      final pass = _passCtrl.text;

      emailError = _emailRegex.hasMatch(email) ? null : 'Enter a valid email address.';
      passError = pass.length >= 6 ? null : 'Password must be at least 6 characters.';

      if (isSignup) {
        final name = _nameCtrl.text.trim();
        nameError = name.isEmpty ? 'Enter your name.' : null;

        final pass2 = _pass2Ctrl.text;
        pass2Error = (pass == pass2 && pass2.isNotEmpty) ? null : "Passwords don't match.";
      } else {
        nameError = null;
        pass2Error = null;
      }
    });

    final ok = emailError == null &&
        passError == null &&
        (!isSignup || (nameError == null && pass2Error == null));

    if (!ok) return;

    final user = AppUser(
      name: isSignup ? _nameCtrl.text.trim() : 'Aaki Prajapati',
      email: _emailCtrl.text.trim(),
    );

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => PreferencePickerScreen(user: user)),
    );
  }

  InputDecoration _decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.line),
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.inkSoft,
        ),
      ),
    );
  }

  Widget _errorText(String? msg) {
    if (msg == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(msg, style: const TextStyle(color: AppColors.danger, fontSize: 11)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isSignup ? 'Create your account' : 'Welcome back',
                style: GoogleFonts.lora(fontSize: 24, color: AppColors.ink),
              ),
              const SizedBox(height: 4),
              Text(
                isSignup
                    ? "A few small details, then we'll ask what lifts you up."
                    : 'Log in to continue your streak.',
                style: const TextStyle(fontSize: 13, color: AppColors.inkSoft, height: 1.4),
              ),

              if (isSignup) ...[
                _fieldLabel('Name'),
                TextField(controller: _nameCtrl, decoration: _decoration('Asha Gurung')),
                _errorText(nameError),
              ],

              _fieldLabel('Email'),
              TextField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: _decoration('you@email.com'),
              ),
              _errorText(emailError),

              _fieldLabel('Password'),
              TextField(
                controller: _passCtrl,
                obscureText: true,
                decoration: _decoration('At least 6 characters'),
              ),
              _errorText(passError),

              if (isSignup) ...[
                _fieldLabel('Confirm password'),
                TextField(
                  controller: _pass2Ctrl,
                  obscureText: true,
                  decoration: _decoration('Repeat password'),
                ),
                _errorText(pass2Error),
              ],

              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _handleAuth,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.moss,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(isSignup ? 'Create account' : 'Log in'),
                ),
              ),

              const SizedBox(height: 16),
              Center(
                child: RichText(
                  text: TextSpan(
                    style: const TextStyle(fontSize: 13, color: AppColors.inkSoft),
                    children: [
                      TextSpan(
                        text: isSignup
                            ? 'Already have an account? '
                            : 'New here? ',
                      ),
                      TextSpan(
                        text: isSignup ? 'Log in' : 'Create an account',
                        style: const TextStyle(
                          color: AppColors.moss,
                          fontWeight: FontWeight.bold,
                        ),
                        recognizer: TapGestureRecognizer()..onTap = _toggleMode,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),
              Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
                    );
                  },
                  child: const Text(
                    'Admin panel →',
                    style: TextStyle(color: AppColors.inkSoft, fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}