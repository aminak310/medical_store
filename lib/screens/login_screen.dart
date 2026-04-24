import 'dart:io';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {

  final _emailController    = TextEditingController();
  final _passwordController = TextEditingController();

  bool    _isLoading       = false;
  bool    _obscurePassword = true;
  String? _errorMessage;
  bool    _showResend      = false;

  late AnimationController _animController;
  late Animation<double>   _fadeAnim;
  late Animation<Offset>   _slideAnim;

  // ── Colors ────────────────────────────────────────────────
  static const _tealDark    = Color(0xFF085041);
  static const _tealMid     = Color(0xFF0F6E56);
  static const _tealLight   = Color(0xFF5DCAA5);
  static const _tealPale    = Color(0xFFE1F5EE);
  static const _tealBorder  = Color(0xFF9FE1CB);
  static const _errorBg     = Color(0xFFFCEBEB);
  static const _errorBorder = Color(0xFFF7C1C1);
  static const _errorText   = Color(0xFFA32D2D);
  static const _errorDot    = Color(0xFFE24B4A);
  static const _warnBg      = Color(0xFFFAEEDA);
  static const _warnBorder  = Color(0xFFFAC775);
  static const _warnText    = Color(0xFF633806);

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    ));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ── Login ─────────────────────────────────────────────────
  Future<void> _login() async {
    final email    = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      setState(() { _errorMessage = 'Please fill all fields'; _showResend = false; });
      return;
    }
    if (!email.contains('@')) {
      setState(() { _errorMessage = 'Enter a valid email address'; _showResend = false; });
      return;
    }

    setState(() { _isLoading = true; _errorMessage = null; _showResend = false; });

    try {
      // ✅ Direct Supabase — AuthService bypass karke
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.session == null || response.user == null) {
        setState(() { _errorMessage = 'Login failed — no session returned'; });
        return;
      }

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/home');

    } on SocketException {
      setState(() { _errorMessage = 'No internet connection'; _showResend = false; });

    } on AuthException catch (e) {
      // ✅ Exact error screen par dikhao — debugging ke liye
      debugPrint('🔴 AuthException: ${e.message} | code: ${e.statusCode}');
      final msg = e.message.toLowerCase();

      if (msg.contains('email not confirmed') || msg.contains('email_not_confirmed')) {
        setState(() { _errorMessage = 'Email not confirmed — check your inbox'; _showResend = true; });
      } else if (msg.contains('invalid login credentials') || msg.contains('invalid_credentials')) {
        setState(() { _errorMessage = 'Wrong email or password'; _showResend = false; });
      } else if (msg.contains('too many requests') || msg.contains('rate_limit')) {
        setState(() { _errorMessage = 'Too many attempts — try again later'; _showResend = false; });
      } else if (msg.contains('user not found')) {
        setState(() { _errorMessage = 'No account found with this email'; _showResend = false; });
      } else {
        // ✅ Exact Supabase message dikhao taake pata chale kya ho raha hai
        setState(() { _errorMessage = '${e.message}'; _showResend = false; });
      }

    } catch (e) {
      debugPrint('🔴 Unknown: $e');
      setState(() { _errorMessage = '$e'; _showResend = false; });

    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Resend confirmation ───────────────────────────────────
  Future<void> _resendConfirmation() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) return;
    try {
      await Supabase.instance.client.auth.resend(
        type: OtpType.signup,
        email: email,
      );
      if (!mounted) return;
      setState(() { _errorMessage = null; _showResend = false; });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Confirmation email sent! Check your inbox.'),
        backgroundColor: _tealMid,
        behavior: SnackBarBehavior.floating,
      ));
    } catch (e) {
      setState(() => _errorMessage = 'Could not resend: $e');
    }
  }

  // ── Forgot password ───────────────────────────────────────
  Future<void> _forgotPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) { setState(() => _errorMessage = 'Enter your email first'); return; }
    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Password reset email sent!'),
        backgroundColor: _tealMid,
        behavior: SnackBarBehavior.floating,
      ));
    } catch (e) {
      setState(() => _errorMessage = 'Failed: $e');
    }
  }

  // ── Widgets ───────────────────────────────────────────────

  Widget _buildLogo() {
    return Column(children: [
      Container(
        width: 72, height: 72,
        decoration: BoxDecoration(
          color: Colors.white, shape: BoxShape.circle,
          border: Border.all(color: _tealLight, width: 2),
        ),
        child: Center(
          child: SizedBox(width: 32, height: 32,
            child: Stack(alignment: Alignment.center, children: [
              Container(width: 32, height: 6,
                  decoration: BoxDecoration(color: _tealMid, borderRadius: BorderRadius.circular(3))),
              Container(width: 6, height: 32,
                  decoration: BoxDecoration(color: _tealMid, borderRadius: BorderRadius.circular(3))),
            ]),
          ),
        ),
      ),
      const SizedBox(height: 14),
      const Text('MediStore',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: _tealDark)),
      const SizedBox(height: 4),
      const Text('Medical store management',
          style: TextStyle(fontSize: 13, color: _tealMid)),
    ]);
  }

  Widget _buildErrorBanner() {
    if (_errorMessage == null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: _errorBg,
        border: Border.all(color: _errorBorder, width: 0.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 6, height: 6,
              decoration: const BoxDecoration(color: _errorDot, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Expanded(child: Text(_errorMessage!,
              style: const TextStyle(fontSize: 13, color: _errorText))),
        ]),
        if (_showResend) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _warnBg, borderRadius: BorderRadius.circular(8),
              border: Border.all(color: _warnBorder, width: 0.5),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Check your email and click the confirmation link.',
                  style: TextStyle(fontSize: 12, color: _warnText)),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: _resendConfirmation,
                child: const Text('Resend confirmation email →',
                    style: TextStyle(
                      fontSize: 12, color: _tealMid, fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline, decorationColor: _tealMid,
                    )),
              ),
            ]),
          ),
        ],
      ]),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label.toUpperCase(),
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
              color: _tealMid, letterSpacing: 0.8)),
      const SizedBox(height: 6),
      Container(
        decoration: BoxDecoration(
          color: _tealPale, borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _tealBorder, width: 0.5),
        ),
        child: TextField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: isPassword ? _obscurePassword : false,
          style: const TextStyle(fontSize: 14, color: _tealDark),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: _tealLight, fontSize: 14),
            prefixIcon: Icon(icon, color: _tealLight, size: 18),
            suffixIcon: isPassword
                ? IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                color: _tealLight, size: 18,
              ),
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
            )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          ),
        ),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _tealPale,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: Column(children: [
                  _buildLogo(),
                  const SizedBox(height: 32),

                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _tealBorder, width: 0.5),
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                      const Center(child: Text('Welcome back',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: _tealDark))),
                      const SizedBox(height: 20),

                      _buildErrorBanner(),

                      _buildField(
                        label: 'Email', controller: _emailController,
                        icon: Icons.mail_outline_rounded, hint: 'you@example.com',
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 14),

                      _buildField(
                        label: 'Password', controller: _passwordController,
                        icon: Icons.lock_outline_rounded, hint: '••••••••',
                        isPassword: true,
                      ),
                      const SizedBox(height: 6),

                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _forgotPassword,
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero, minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text('Forgot password?',
                              style: TextStyle(fontSize: 12, color: _tealMid)),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Login button
                      SizedBox(
                        width: double.infinity, height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _tealMid,
                            disabledBackgroundColor: _tealMid.withOpacity(0.6),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: _isLoading
                              ? const SizedBox(width: 20, height: 20,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                              : Row(mainAxisAlignment: MainAxisAlignment.center, children: const [
                            Icon(Icons.login_rounded, color: _tealPale, size: 18),
                            SizedBox(width: 8),
                            Text('Sign in',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: _tealPale)),
                          ]),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Divider
                      Row(children: [
                        Expanded(child: Container(height: 0.5, color: _tealBorder)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text('or', style: TextStyle(fontSize: 13, color: _tealLight)),
                        ),
                        Expanded(child: Container(height: 0.5, color: _tealBorder)),
                      ]),
                      const SizedBox(height: 14),

                      // Signup link
                      Center(
                        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          const Text('New here? ',
                              style: TextStyle(fontSize: 13, color: _tealMid)),
                          GestureDetector(
                            onTap: () => Navigator.pushNamed(context, '/signup'),
                            child: const Text('Create account',
                                style: TextStyle(
                                  fontSize: 13, color: _tealDark,
                                  fontWeight: FontWeight.w600,
                                  decoration: TextDecoration.underline,
                                  decorationColor: _tealDark,
                                )),
                          ),
                        ]),
                      ),

                    ]),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}