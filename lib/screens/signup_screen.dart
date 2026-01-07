import 'dart:ui'; // Required for blur effects
import 'package:flutter/cupertino.dart';
import 'package:chorefair/utils/storage.dart';
import 'package:chorefair/utils/validation.dart';
import 'login_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  final Storage _storage = Storage();

  bool _isLoading = false;
  String? _errorMessage;
  double _opacity = 0.0; // For fade-in animation

  bool _showPassword = false;
  bool _showConfirmPassword = false;

  @override
  void initState() {
    super.initState();
    // Trigger fade-in animation
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) setState(() => _opacity = 1.0);
    });
  }

  Future<void> _showSuccessDialog() async {
    if (!mounted) return;

    await showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Account Created 🎉'),
        content: const Text('Your account was created successfully. Please sign in to continue.'),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () {
              Navigator.pop(context); // Close dialog
            },
            child: const Text('Go to Login'),
          ),
        ],
      ),
    );
  }

  Future<void> _signup() async {
    FocusScope.of(context).unfocus();

    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmPasswordController.text;

    // Basic Validation
    if (!Validation.validateEmail(email) || !Validation.validatePassword(password)) {
      setState(() {
        _errorMessage = 'Please enter a valid email and password (min 6 characters).';
      });
      return;
    }

    if (password != confirm) {
      setState(() {
        _errorMessage = 'Passwords do not match.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Simulate network delay for smooth UX
      await Future.delayed(const Duration(milliseconds: 500));

      final success = await _storage.signUp(email, password);

      if (!mounted) return;

      if (success) {
        setState(() => _isLoading = false);
        await _showSuccessDialog();

        if (!mounted) return;
        // Navigate back to login
        Navigator.pushReplacement(
          context,
          CupertinoPageRoute(builder: (_) => const LoginScreen()),
        );
      } else {
        setState(() {
          _errorMessage = 'Email already exists.';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Something went wrong. Please try again.';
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
          // 1. BACKGROUND DECORATION (Slightly different positions than Login for variety)
          Positioned(
            top: -50,
            left: -100,
            child: _BlurBlob(color: CupertinoColors.systemPurple, size: 300),
          ),
          Positioned(
            bottom: -50,
            right: -50,
            child: _BlurBlob(color: CupertinoColors.systemBlue, size: 280),
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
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
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([

                        // Custom Back Button (since we removed standard Nav Bar)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: CupertinoButton(
                            padding: EdgeInsets.zero,
                            onPressed: () => Navigator.pop(context),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(CupertinoIcons.back, size: 24),
                                const SizedBox(width: 4),
                                Text(
                                  'Back',
                                  style: textTheme.textStyle.copyWith(
                                    fontSize: 17,
                                    color: CupertinoColors.activeBlue,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Header
                        Text(
                          'Create Account',
                          style: textTheme.navLargeTitleTextStyle.copyWith(
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Join ChoreFair to start organizing your household today.',
                          style: TextStyle(
                            color: CupertinoColors.secondaryLabel,
                            fontSize: 16,
                            height: 1.4,
                          ),
                        ),

                        const SizedBox(height: 30),

                        // Form Card
                        _GlassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Email
                              _ModernTextField(
                                controller: _emailController,
                                placeholder: 'Email Address',
                                icon: CupertinoIcons.mail,
                                keyboardType: TextInputType.emailAddress,
                              ),

                              const SizedBox(height: 16),

                              // Password Group
                              _ModernTextField(
                                controller: _passwordController,
                                placeholder: 'Password',
                                icon: CupertinoIcons.lock,
                                isPassword: true,
                                isVisible: _showPassword,
                                onVisibilityToggle: () {
                                  setState(() => _showPassword = !_showPassword);
                                },
                              ),

                              const SizedBox(height: 12),

                              _ModernTextField(
                                controller: _confirmPasswordController,
                                placeholder: 'Confirm Password',
                                icon: CupertinoIcons.lock_fill, // Slight variation to distinguish
                                isPassword: true,
                                isVisible: _showConfirmPassword,
                                onVisibilityToggle: () {
                                  setState(() => _showConfirmPassword = !_showConfirmPassword);
                                },
                              ),

                              // Error Message
                              if (_errorMessage != null) ...[
                                const SizedBox(height: 16),
                                _ErrorBanner(message: _errorMessage!),
                              ],

                              const SizedBox(height: 24),

                              // Sign Up Button
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(
                                      color: CupertinoColors.activeBlue.withOpacity(0.3),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: CupertinoButton.filled(
                                  onPressed: _isLoading ? null : _signup,
                                  borderRadius: BorderRadius.circular(14),
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  child: _isLoading
                                      ? const CupertinoActivityIndicator(color: CupertinoColors.white)
                                      : const Text(
                                          'Create Account',
                                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 30),

                        // Footer
                        Center(
                          child: CupertinoButton(
                            onPressed: () => Navigator.pop(context),
                            child: RichText(
                              text: const TextSpan(
                                style: TextStyle(color: CupertinoColors.secondaryLabel, fontSize: 15),
                                children: [
                                  TextSpan(text: "Already have an account? "),
                                  TextSpan(
                                    text: "Sign In",
                                    style: TextStyle(
                                      color: CupertinoColors.activeBlue,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),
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
    _confirmPasswordController.dispose();
    super.dispose();
  }
}

// -----------------------------------------------------------------------------
// SHARED UI COMPONENTS (Ideally, move these to a separate widgets.dart file)
// -----------------------------------------------------------------------------

class _GlassCard extends StatelessWidget {
  final Widget child;
  const _GlassCard({required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark
          ? CupertinoColors.systemGrey6.withOpacity(0.6)
          : CupertinoColors.white.withOpacity(0.7),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: CupertinoColors.systemGrey5.withOpacity(0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: CupertinoColors.black.withOpacity(0.05),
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
      obscureText: isPassword && !isVisible,
      keyboardType: keyboardType,
      padding: const EdgeInsets.all(16),
      prefix: Padding(
        padding: const EdgeInsets.only(left: 14),
        child: Icon(icon, size: 20, color: CupertinoColors.systemGrey),
      ),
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