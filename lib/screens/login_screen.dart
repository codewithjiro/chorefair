import 'dart:ui'; // Required for ImageFilter
import 'package:flutter/cupertino.dart';
import 'package:chorefair/utils/storage.dart';
import 'package:chorefair/utils/validation.dart';
import 'signup_screen.dart';
import 'main_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final Storage _storage = Storage();

  bool _isLoading = false;
  String? _errorMessage;
  double _opacity = 0.0;

  // State for password visibility
  bool _showPassword = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) setState(() => _opacity = 1.0);
    });
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();

    if (!Validation.validateEmail(_emailController.text) ||
        !Validation.validatePassword(_passwordController.text)) {
      setState(() {
        _errorMessage = 'Please enter valid email and password (min 6 chars)';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    // UX delay for smoothness
    await Future.delayed(const Duration(milliseconds: 400));

    final success = await _storage.login(
      _emailController.text.trim(),
      _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      await _storage.setCurrentUser(_emailController.text.trim());
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        CupertinoPageRoute(builder: (context) => const MainScreen()),
      );
    } else {
      setState(() {
        _errorMessage = 'Invalid email or password';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = CupertinoTheme.of(context).textTheme;

    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemBackground,
      child: Stack(
        children: [
          // 1. MODERN BACKGROUND (Gradient Mesh)
          Positioned(
            top: -100,
            right: -100,
            child: _BlurBlob(color: CupertinoColors.systemBlue, size: 300),
          ),
          Positioned(
            bottom: 100,
            left: -50,
            child: _BlurBlob(color: CupertinoColors.systemIndigo, size: 250),
          ),
          // Glass effect over the blobs
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
            child: Container(color: CupertinoColors.transparent),
          ),

          // 2. MAIN CONTENT
          SafeArea(
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 600),
              opacity: _opacity,
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([

                        // --- HERO SECTION ---
                        Center(
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: CupertinoColors.white.withOpacity(0.5),
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: [
                                    BoxShadow(
                                      color: CupertinoColors.systemBlue.withOpacity(0.15),
                                      blurRadius: 20,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Image.asset(
                                    'assets/icons/logo.png',
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.contain,
                                    errorBuilder: (c, o, s) => const Icon(
                                      CupertinoIcons.house_fill,
                                      size: 40,
                                      color: CupertinoColors.activeBlue,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'ChoreFair',
                                style: textTheme.navLargeTitleTextStyle.copyWith(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Make chores fair, clear, and trackable.',
                                style: TextStyle(
                                  color: CupertinoColors.secondaryLabel,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 30),

                        // --- LOGIN FORM ---
                        _GlassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _SectionHeader(title: 'Sign In'),
                              const SizedBox(height: 16),
                              _ModernTextField(
                                controller: _emailController,
                                placeholder: 'Email',
                                icon: CupertinoIcons.mail,
                                keyboardType: TextInputType.emailAddress,
                              ),
                              const SizedBox(height: 12),

                              // PASSWORD FIELD WITH TOGGLE
                              _ModernTextField(
                                controller: _passwordController,
                                placeholder: 'Password',
                                icon: CupertinoIcons.lock,
                                isPassword: true,
                                isVisible: _showPassword,
                                onVisibilityToggle: () {
                                  setState(() {
                                    _showPassword = !_showPassword;
                                  });
                                },
                              ),

                              if (_errorMessage != null) ...[
                                const SizedBox(height: 16),
                                _ErrorBanner(message: _errorMessage!),
                              ],
                              const SizedBox(height: 20),
                              CupertinoButton.filled(
                                onPressed: _isLoading ? null : _login,
                                borderRadius: BorderRadius.circular(14),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                child: _isLoading
                                    ? const CupertinoActivityIndicator(color: CupertinoColors.white)
                                    : const Text(
                                        'Sign In',
                                        style: TextStyle(fontWeight: FontWeight.w700),
                                      ),
                              ),
                              const SizedBox(height: 12),
                              CupertinoButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    CupertinoPageRoute(builder: (context) => const SignupScreen()),
                                  );
                                },
                                child: const Text(
                                  'Create New Account',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 30),

                        // --- ABOUT SECTION ---
                        _SectionHeader(title: 'About ChoreFair'),
                        const SizedBox(height: 10),
                        _GlassCard(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'ChoreFair helps households assign chores, track completion, and keep responsibilities balanced.',
                                style: TextStyle(fontSize: 15, height: 1.4, fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: CupertinoColors.activeBlue.withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(CupertinoIcons.sparkles, size: 18, color: CupertinoColors.activeBlue),
                                  ),
                                  const SizedBox(width: 12),
                                  const Expanded(
                                    child: Text(
                                      'Less arguments, more clarity.',
                                      style: TextStyle(
                                        color: CupertinoColors.secondaryLabel,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 30),

                        // --- HOW TO USE SECTION ---
                        _SectionHeader(title: 'How to use'),
                        const SizedBox(height: 10),
                        _GlassCard(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                          child: Column(
                            children: [
                              _ModernStep(
                                number: '1',
                                icon: CupertinoIcons.person_badge_plus,
                                title: 'Add members',
                                subtitle: 'Create the people who will share chores.',
                                isLast: false,
                              ),
                              _ModernStep(
                                number: '2',
                                icon: CupertinoIcons.square_list,
                                title: 'Create chores',
                                subtitle: 'Set points, due dates, and assignments.',
                                isLast: false,
                              ),
                              _ModernStep(
                                number: '3',
                                icon: CupertinoIcons.chart_bar,
                                title: 'Check fairness',
                                subtitle: 'Balance the workload based on scores.',
                                isLast: true,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 40),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}

// -----------------------------------------------------------------------------
// UI HELPERS & WIDGETS
// -----------------------------------------------------------------------------

class _GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const _GlassCard({required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.of(context).brightness == Brightness.dark;
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        // Modern glass-like background
        color: isDark
          ? CupertinoColors.systemGrey6.withOpacity(0.5)
          : CupertinoColors.white.withOpacity(0.75),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: CupertinoColors.systemGrey4.withOpacity(0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: CupertinoColors.systemGrey.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _ModernTextField extends StatelessWidget {
  final TextEditingController controller;
  final String placeholder;
  final IconData icon;
  final TextInputType? keyboardType;

  // New properties for password toggle
  final bool isPassword;
  final bool isVisible;
  final VoidCallback? onVisibilityToggle;

  const _ModernTextField({
    required this.controller,
    required this.placeholder,
    required this.icon,
    this.keyboardType,
    this.isPassword = false,
    this.isVisible = false,
    this.onVisibilityToggle,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoTextField(
      controller: controller,
      placeholder: placeholder,
      // Logic to toggle obscureText
      obscureText: isPassword && !isVisible,
      keyboardType: keyboardType,
      padding: const EdgeInsets.all(16),
      prefix: Padding(
        padding: const EdgeInsets.only(left: 14),
        child: Icon(icon, size: 20, color: CupertinoColors.systemGrey),
      ),
      // Add the toggle button if it's a password field
      suffix: isPassword
          ? Padding(
              padding: const EdgeInsets.only(right: 8),
              child: CupertinoButton(
                padding: const EdgeInsets.all(4),
                minSize: 0,
                onPressed: onVisibilityToggle,
                child: Icon(
                  isVisible ? CupertinoIcons.eye_slash_fill : CupertinoIcons.eye_fill,
                  size: 20,
                  color: CupertinoColors.systemGrey2,
                ),
              ),
            )
          : null,
      decoration: BoxDecoration(
        color: CupertinoColors.tertiarySystemFill,
        borderRadius: BorderRadius.circular(14),
      ),
      style: const TextStyle(fontWeight: FontWeight.w500),
      placeholderStyle: TextStyle(
        color: CupertinoColors.secondaryLabel.withOpacity(0.6),
        fontWeight: FontWeight.w400,
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        color: CupertinoColors.secondaryLabel,
        letterSpacing: 1.0,
      ),
    );
  }
}

class _ModernStep extends StatelessWidget {
  final String number;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isLast;

  const _ModernStep({
    required this.number,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: CupertinoColors.systemBlue.withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(color: CupertinoColors.systemBlue.withOpacity(0.3)),
              ),
              child: Center(
                child: Text(
                  number,
                  style: const TextStyle(
                    color: CupertinoColors.systemBlue,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 40,
                color: CupertinoColors.systemGrey5,
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2, bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: CupertinoColors.secondaryLabel,
                    fontSize: 14,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BlurBlob extends StatelessWidget {
  final Color color;
  final double size;

  const _BlurBlob({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withOpacity(0.25),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: CupertinoColors.systemRed.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: CupertinoColors.systemRed.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(CupertinoIcons.exclamationmark_triangle_fill, color: CupertinoColors.systemRed, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: CupertinoColors.systemRed, fontWeight: FontWeight.w600, fontSize: 13.5),
            ),
          ),
        ],
      ),
    );
  }
}