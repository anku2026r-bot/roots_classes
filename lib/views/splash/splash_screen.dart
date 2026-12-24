import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_tokens.dart';
import '../auth/login_screen.dart';
import '../home/home_screen.dart';

/// Signature Roots Classes splash screen.
/// Deep royal-blue gradient with subtle sculptural glass arcs, a double-framed
/// frosted emblem with a one-time light sheen, confident typography, and a
/// sleek bottom progress bar.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entrance;
  late final AnimationController _loader;

  late final Animation<double> _bgFade;
  late final Animation<double> _emblemFade;
  late final Animation<double> _emblemScale;
  late final Animation<double> _sheen;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _metaFade;

  bool _minDelayElapsed = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _loader = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1350),
    );

    _bgFade = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
    );
    _emblemFade = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    );
    _emblemScale = Tween<double>(begin: 0.86, end: 1.0).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOutCubic),
      ),
    );
    _sheen = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.32, 0.92, curve: Curves.easeInOutCubic),
    );
    _titleFade = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.22, 0.68, curve: Curves.easeOut),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.18),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(0.22, 0.72, curve: Curves.easeOutCubic),
      ),
    );
    _metaFade = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.45, 0.95, curve: Curves.easeOut),
    );

    _entrance.forward();

    Future.delayed(const Duration(milliseconds: 1850), () {
      if (!mounted) return;
      _minDelayElapsed = true;
      _tryNavigate();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _loader.stop();
    } else if (!_loader.isAnimating) {
      _loader.repeat();
    }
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
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          ),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  void dispose() {
    _entrance.dispose();
    _loader.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    if (_minDelayElapsed && !auth.isCheckingSession && !_navigated) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _tryNavigate());
    }

    final isDark = context.isDark;
    final bgGradient = isDark
        ? const [Color(0xFF0E2F6E), Color(0xFF091B3D), Color(0xFF050D1C)]
        : const [Color(0xFF0066E6), Color(0xFF004DB8), Color(0xFF082A66)];

    const overlay = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: Scaffold(
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: bgGradient,
              stops: const [0.0, 0.52, 1.0],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Sculptural translucent corner arcs for depth
              FadeTransition(
                opacity: _bgFade,
                child: const _SculpturalBackdrop(),
              ),

              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl),
                  child: Column(
                    children: [
                      const Spacer(flex: 4),

                      // Double-framed frosted emblem with a diagonal light sheen
                      FadeTransition(
                        opacity: _emblemFade,
                        child: ScaleTransition(
                          scale: _emblemScale,
                          child: _FrostedLogoEmblem(sheen: _sheen),
                        ),
                      ),

                      const SizedBox(height: AppSpace.xl),

                      // Bold brand wordmark & tagline
                      FadeTransition(
                        opacity: _titleFade,
                        child: SlideTransition(
                          position: _titleSlide,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text.rich(
                                  const TextSpan(
                                    children: [
                                      TextSpan(
                                        text: 'ROOTS ',
                                        style: TextStyle(color: Colors.white),
                                      ),
                                      TextSpan(
                                        text: 'CLASSES',
                                        style: TextStyle(
                                          color: Color(0xFFFFD166),
                                        ),
                                      ),
                                    ],
                                  ),
                                  style: const TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.6,
                                    height: 1.1,
                                    shadows: [
                                      Shadow(
                                        color: Color(0x40000000),
                                        blurRadius: 12,
                                        offset: Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpace.sm),
                              Text(
                                AppStrings.appTagline,
                                textAlign: TextAlign.center,
                                style: context.body.copyWith(
                                  fontSize: 13,
                                  color: Colors.white.withValues(alpha: 0.78),
                                  letterSpacing: 0.25,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: AppSpace.xl),

                      // Subtle three-pillar strip
                      FadeTransition(
                        opacity: _metaFade,
                        child: const _PillarsRow(),
                      ),

                      const Spacer(flex: 5),

                      // Sleek bottom progress shimmer
                      FadeTransition(
                        opacity: _metaFade,
                        child: _ShimmerProgressTrack(animation: _loader),
                      ),
                      const SizedBox(height: AppSpace.xxl),
                    ],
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

/// Soft layered curved shapes in opposite corners to frame the blue canvas.
class _SculpturalBackdrop extends StatelessWidget {
  const _SculpturalBackdrop();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -120,
            right: -100,
            child: Container(
              width: 340,
              height: 340,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF3B95FF).withValues(alpha: 0.30),
                    const Color(0xFF3B95FF).withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: -80,
            right: -95,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.08),
                  width: 36,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -140,
            left: -120,
            child: Container(
              width: 360,
              height: 360,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFFFD166).withValues(alpha: 0.16),
                    const Color(0xFFFFD166).withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -95,
            left: -105,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.06),
                  width: 32,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FrostedLogoEmblem extends StatelessWidget {
  final Animation<double> sheen;

  const _FrostedLogoEmblem({required this.sheen});

  @override
  Widget build(BuildContext context) {
    const outerRadius = BorderRadius.all(Radius.circular(36));
    const innerRadius = BorderRadius.all(Radius.circular(26));

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.11),
        borderRadius: outerRadius,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.24),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0078FF).withValues(alpha: 0.35),
            blurRadius: 40,
            spreadRadius: 2,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: innerRadius,
        child: Stack(
          children: [
            Container(
              width: 98,
              height: 98,
              color: Colors.white,
              padding: const EdgeInsets.all(10),
              child: Image.asset(
                'assets/images/roots_logo.png',
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.school_rounded,
                  color: AppColors.primary,
                  size: 52,
                ),
              ),
            ),
            // One-time subtle diagonal light sheen across the emblem card
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: sheen,
                  builder: (_, _) {
                    if (sheen.value <= 0.0 || sheen.value >= 1.0) {
                      return const SizedBox.shrink();
                    }
                    final slide = -1.6 + (sheen.value * 3.2);
                    return FractionalTranslation(
                      translation: Offset(slide, 0),
                      child: Transform.rotate(
                        angle: 0.35,
                        child: Center(
                          child: Container(
                            width: 32,
                            height: 160,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withValues(alpha: 0.0),
                                  Colors.white.withValues(alpha: 0.55),
                                  Colors.white.withValues(alpha: 0.0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PillarsRow extends StatelessWidget {
  const _PillarsRow();

  @override
  Widget build(BuildContext context) {
    Widget item(String label) => Text(
          label,
          style: context.caption.copyWith(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: Colors.white.withValues(alpha: 0.90),
          ),
        );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: AppRadii.pillAll,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.16),
          width: 0.7,
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            item('JEE'),
            _divider(),
            item('NEET'),
            _divider(),
            item('BOARDS'),
          ],
        ),
      ),
    );
  }

  Widget _divider() => Container(
        width: 1,
        height: 11,
        margin: const EdgeInsets.symmetric(horizontal: 10),
        color: Colors.white.withValues(alpha: 0.22),
      );
}

class _ShimmerProgressTrack extends StatelessWidget {
  final Animation<double> animation;

  const _ShimmerProgressTrack({required this.animation});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 132,
      height: 3.5,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: AppRadii.pillAll,
      ),
      child: AnimatedBuilder(
        animation: animation,
        builder: (_, _) {
          final x = -0.45 + (animation.value * 1.45);
          return FractionalTranslation(
            translation: Offset(x, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: 0.45,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: AppRadii.pillAll,
                    gradient: const LinearGradient(
                      colors: [
                        Color(0x00FFFFFF),
                        Color(0xFFFFD166),
                        Colors.white,
                        Color(0x00FFFFFF),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
