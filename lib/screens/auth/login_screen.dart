// lib/screens/auth/login_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/resume_provider.dart';
import '../../theme/app_theme.dart';
import '../home/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey      = GlobalKey<FormState>();
  final _userCtrl     = TextEditingController();
  final _passCtrl     = TextEditingController();
  bool  _obscure      = true;
  String? _errorBanner;

  // ── Prefill hint: tap the credential card to auto-fill ─────────
  void _autofill() {
    _userCtrl.text = 'admin';
    _passCtrl.text = 'admin123';
    setState(() => _errorBanner = null);
  }

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() => _errorBanner = null);
    if (!_formKey.currentState!.validate()) return;

    final auth    = context.read<AuthProvider>();
    final success = await auth.login(_userCtrl.text, _passCtrl.text);

    if (!mounted) return;

    if (success) {
      // Load saved resume from SQLite after login
      await context.read<ResumeProvider>().loadResume();
      if (!mounted) return;
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const HomeScreen()));
    } else {
      setState(() => _errorBanner = auth.errorMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F2FF),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [

                  // ── App Logo ──────────────────────────────────
                  Center(
                    child: Column(children: [
                      Container(
                        width: 90, height: 90,
                        decoration: BoxDecoration(
                          color: AppTheme.primary,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [BoxShadow(
                            color: AppTheme.primary.withOpacity(0.4),
                            blurRadius: 24, offset: const Offset(0, 10),
                          )],
                        ),
                        child: const Icon(Icons.description_rounded,
                            color: Colors.white, size: 50),
                      ),
                      const SizedBox(height: 16),
                      Text('Resume Builder',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold,
                                  color: const Color(0xFF1A1A2E))),
                      const SizedBox(height: 4),
                      const Text('AI-Powered · MAD Project',
                          style: TextStyle(color: Colors.grey, fontSize: 13)),
                    ]),
                  ),

                  const SizedBox(height: 32),

                  // ── Credential Hint Card (tap to auto-fill) ───
                  GestureDetector(
                    onTap: _autofill,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppTheme.primary.withOpacity(0.12),
                            const Color(0xFF03DAC6).withOpacity(0.10),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: AppTheme.primary.withOpacity(0.3)),
                      ),
                      child: Row(children: [
                        const Icon(Icons.key_rounded,
                            color: AppTheme.primary, size: 22),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Login Credentials',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: AppTheme.primary)),
                              const SizedBox(height: 4),
                              RichText(text: const TextSpan(
                                style: TextStyle(fontSize: 13,
                                    color: Color(0xFF333333)),
                                children: [
                                  TextSpan(text: 'Username: ',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w600)),
                                  TextSpan(text: 'admin\n'),
                                  TextSpan(text: 'Password: ',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w600)),
                                  TextSpan(text: 'admin123'),
                                ],
                              )),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppTheme.primary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text('TAP TO FILL',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold)),
                        ),
                      ]),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Error Banner ──────────────────────────────
                  if (_errorBanner != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.error_outline,
                              color: Colors.red.shade600, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(_errorBanner!,
                                style: TextStyle(
                                    color: Colors.red.shade800,
                                    fontSize: 13)),
                          ),
                        ],
                      ),
                    ),

                  // ── Username ──────────────────────────────────
                  const Text('Username',
                      style: TextStyle(fontWeight: FontWeight.w600,
                          fontSize: 14)),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _userCtrl,
                    textInputAction: TextInputAction.next,
                    decoration: _inputDeco(
                        hint: 'Enter username',
                        icon: Icons.person_outline),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty)
                            ? 'Username is required'
                            : null,
                  ),

                  const SizedBox(height: 16),

                  // ── Password ──────────────────────────────────
                  const Text('Password',
                      style: TextStyle(fontWeight: FontWeight.w600,
                          fontSize: 14)),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _passCtrl,
                    obscureText: _obscure,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => isLoading ? null : _login(),
                    decoration: _inputDeco(
                      hint: 'Enter password',
                      icon: Icons.lock_outline,
                    ).copyWith(
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: Colors.grey,
                        ),
                        onPressed: () =>
                            setState(() => _obscure = !_obscure),
                      ),
                    ),
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'Password is required' : null,
                  ),

                  const SizedBox(height: 28),

                  // ── Login Button ──────────────────────────────
                  SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : _login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        elevation: 4,
                        shadowColor: AppTheme.primary.withOpacity(0.4),
                        disabledBackgroundColor:
                            AppTheme.primary.withOpacity(0.5),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              width: 24, height: 24,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2.5))
                          : const Text('Login',
                              style: TextStyle(fontSize: 17,
                                  fontWeight: FontWeight.bold)),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Footer ────────────────────────────────────
                  Center(
                    child: Text('COMSATS University Islamabad, Wah Campus\n'
                        'BS Artificial Intelligence · MAD Project',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey[500])),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDeco(
      {required String hint, required IconData icon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.grey),
      prefixIcon: Icon(icon, color: Colors.grey[600], size: 20),
      filled: true,
      fillColor: Colors.white,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFDDE1E7))),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFDDE1E7))),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.primary, width: 2)),
      errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.red.shade400)),
      focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.red.shade400, width: 2)),
    );
  }
}
