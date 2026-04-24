import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen>
    with SingleTickerProviderStateMixin {
  final _nameController     = TextEditingController();
  final _emailController    = TextEditingController();
  final _passwordController = TextEditingController();

  bool    _isLoading       = false;
  bool    _obscurePassword = true;
  String? _errorMessage;
  int     _passwordStrength = 0; // 0-4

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
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ── Password strength calculator ─────────────────────────
  int _calcStrength(String password) {
    if (password.isEmpty) return 0;
    int score = 0;
    if (password.length >= 6)  score++;
    if (password.length >= 10) score++;
    if (RegExp(r'[A-Z]').hasMatch(password) &&
        RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) score++;
    return score;
  }

  Color _strengthColor(int strength) {
    if (strength <= 1) return const Color(0xFFE24B4A);
    if (strength <= 2) return const Color(0xFFEF9F27);
    return const Color(0xFF1D9E75);
  }

  String _strengthLabel(int strength) {
    switch (strength) {
      case 1: return 'Weak';
      case 2: return 'Fair';
      case 3: return 'Good';
      case 4: return 'Strong';
      default: return '';
    }
  }

  // ── Signup ────────────────────────────────────────────────
  Future<void> _signup() async {
    final name     = _nameController.text.trim();
    final email    = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      setState(() => _errorMessage = 'Please fill all fields');
      return;
    }
    if (!email.contains('@')) {
      setState(() => _errorMessage = 'Enter a valid email address');
      return;
    }
    if (password.length < 6) {
      setState(() => _errorMessage = 'Password must be at least 6 characters');
      return;
    }

    setState(() { _isLoading = true; _errorMessage = null; });

    try {
      final supabase = Supabase.instance.client;

      final response = await supabase.auth.signUp(
        email: email,
        password: password,
      );

      final user = response.user;
      if (user == null) throw Exception('Signup failed');

      await supabase.from('profiles').insert({
        'id':              user.id,
        'name':            name,
        'secondary_email': email,
        'phone':           '',
      });

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/login');
    } catch (e) {
      setState(() => _errorMessage = 'Signup failed. Please try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Widgets ───────────────────────────────────────────────

  Widget _buildLogo() {
    return Column(
      children: [
        Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: _tealLight, width: 2),
          ),
          child: Center(
            child: SizedBox(
              width: 30, height: 30,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 30, height: 5,
                    decoration: BoxDecoration(
                      color: _tealMid,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  Container(
                    width: 5, height: 30,
                    decoration: BoxDecoration(
                      color: _tealMid,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'MediStore',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w600,
            color: _tealDark,
          ),
        ),
        const SizedBox(height: 3),
        const Text(
          'Create your account',
          style: TextStyle(fontSize: 13, color: _tealMid),
        ),
      ],
    );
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
      child: Row(
        children: [
          Container(
            width: 6, height: 6,
            decoration: const BoxDecoration(
              color: _errorDot, shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _errorMessage!,
              style: const TextStyle(fontSize: 13, color: _errorText),
            ),
          ),
        ],
      ),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: _tealMid,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: _tealPale,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _tealBorder, width: 0.5),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            obscureText: isPassword ? _obscurePassword : false,
            style: const TextStyle(fontSize: 14, color: _tealDark),
            onChanged: isPassword
                ? (v) => setState(() => _passwordStrength = _calcStrength(v))
                : null,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: _tealLight, fontSize: 14),
              prefixIcon: Icon(icon, color: _tealLight, size: 18),
              suffixIcon: isPassword
                  ? IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: _tealLight, size: 18,
                ),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12, vertical: 13,
              ),
            ),
          ),
        ),
        // Password strength bar
        if (isPassword && _passwordController.text.isNotEmpty) ...[
          const SizedBox(height: 8),
          Row(
            children: List.generate(4, (i) {
              final filled = i < _passwordStrength;
              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: i < 3 ? 4 : 0),
                  height: 3,
                  decoration: BoxDecoration(
                    color: filled
                        ? _strengthColor(_passwordStrength)
                        : const Color(0xFFD3D1C7),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 4),
          if (_passwordStrength > 0)
            Text(
              _strengthLabel(_passwordStrength),
              style: TextStyle(
                fontSize: 11,
                color: _strengthColor(_passwordStrength),
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildSignupButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _signup,
        style: ElevatedButton.styleFrom(
          backgroundColor: _tealMid,
          disabledBackgroundColor: _tealMid.withOpacity(0.6),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
          width: 20, height: 20,
          child: CircularProgressIndicator(
            color: Colors.white, strokeWidth: 2.5,
          ),
        )
            : Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.person_add_rounded, color: _tealPale, size: 18),
            SizedBox(width: 8),
            Text(
              'Create account',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _tealPale,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(child: Container(height: 0.5, color: _tealBorder)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text('or',
              style: TextStyle(fontSize: 13, color: _tealLight)),
        ),
        Expanded(child: Container(height: 0.5, color: _tealBorder)),
      ],
    );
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
                child: Column(
                  children: [
                    _buildLogo(),
                    const SizedBox(height: 28),

                    // ── Card ────────────────────────────
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: _tealBorder, width: 0.5),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Center(
                            child: Text(
                              'Join MediStore',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                color: _tealDark,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          _buildErrorBanner(),

                          _buildField(
                            label: 'Full name',
                            controller: _nameController,
                            icon: Icons.person_outline_rounded,
                            hint: 'Your full name',
                          ),
                          const SizedBox(height: 14),

                          _buildField(
                            label: 'Email',
                            controller: _emailController,
                            icon: Icons.mail_outline_rounded,
                            hint: 'you@example.com',
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 14),

                          _buildField(
                            label: 'Password',
                            controller: _passwordController,
                            icon: Icons.lock_outline_rounded,
                            hint: 'Min. 6 characters',
                            isPassword: true,
                          ),
                          const SizedBox(height: 20),

                          _buildSignupButton(),
                          const SizedBox(height: 18),

                          _buildDivider(),
                          const SizedBox(height: 14),

                          Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'Already have an account? ',
                                  style: TextStyle(
                                    fontSize: 13, color: _tealMid,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => Navigator.pushReplacementNamed(
                                    context, '/login',
                                  ),
                                  child: const Text(
                                    'Sign in',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: _tealDark,
                                      fontWeight: FontWeight.w600,
                                      decoration: TextDecoration.underline,
                                      decorationColor: _tealDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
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