import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../auth/login_screen.dart';
import '../home/home_screen.dart';
import '../widgets/app_logo.dart';

/// Branded animated splash screen for Roots Classes.
/// Displays the logo, wordmark, and tagline with a smooth entrance animation,
/// then fades into [HomeScreen] or [LoginScreen] once session check completes.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  late final Animation<Offset> _slideAnimation;

  bool _minDelayElapsed = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.75, curve: Curves.easeOut),
    );

    _scaleAnimation = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.75, curve: Curves.easeOutBack),
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.2, 0.85, curve: Curves.easeOutCubic),
      ),
    );

    _controller.forward();

    Future.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      _minDelayElapsed = true;
      _tryNavigate();
    });
  }

  void _tryNavigate() {
    if (_navigated || !_minDelayElapsed || !mounted) return;
    final auth = context.read<AuthController>();
    if (auth.isCheckingSession) return;

    _navigated = true;
    final destination =
        auth.isAuthenticated ? const HomeScreen() : const LoginScreen();

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, _, _) => destination,
        transitionsBuilder: (_, animation, _, child) => FadeTransition(
          opacity: animation,
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    if (_minDelayElapsed && !auth.isCheckingSession && !_navigated) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _tryNavigate());
    }

    final isDark = context.isDark;
    final bgTop = isDark ? const Color(0xFF0D1422) : const Color(0xFFF6F9FF);
    final bgBottom = isDark ? const Color(0xFF080D16) : Colors.white;
    final glowColor = AppColors.primary.withValues(alpha: isDark ? 0.16 : 0.08);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [bgTop, bgBottom],
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Subtle ambient brand glow behind logo
            Positioned(
              top: MediaQuery.sizeOf(context).height * 0.24,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      glowColor,
                      glowColor.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),

            // Center animated logo + wordmark + tagline
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl),
                child: Column(
                  children: [
                    const Spacer(flex: 3),
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: ScaleTransition(
                        scale: _scaleAnimation,
                        child: SlideTransition(
                          position: _slideAnimation,
                          child: const AppLogo(
                            iconSize: 88,
                            showTagline: true,
                          ),
                        ),
                      ),
                    ),
                    const Spacer(flex: 3),

                    // Bottom loading indicator
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.primary.withValues(alpha: 0.85),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpace.md),
                          Text(
                            'Preparing your learning space...',
                            style: context.caption.copyWith(
                              color: context.palette.textSecondary,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpace.xxl),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
