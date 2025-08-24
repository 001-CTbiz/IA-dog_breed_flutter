import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'home_screen.dart';

class SplashScreenAdvanced extends StatefulWidget {
  const SplashScreenAdvanced({super.key});

  @override
  State<SplashScreenAdvanced> createState() => _SplashScreenAdvancedState();
}

class _SplashScreenAdvancedState extends State<SplashScreenAdvanced>
    with TickerProviderStateMixin {
  late AnimationController _pawController;
  late AnimationController _rippleController;
  late AnimationController _fadeController;
  late AnimationController _particleController;

  late Animation<double> _pawScale;
  late Animation<double> _pawRotation;
  late Animation<double> _pawBounce;
  late Animation<double> _rippleScale;
  late Animation<double> _fadeAnimation;
  late Animation<double> _particleAnimation;

  late Animation<Offset> _pawSlide;
  late Animation<Color?> _backgroundColor;

  final List<Particle> _particles = [];
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();

    // Inicializar partículas
    _initializeParticles();

    // Controladores de animação
    _pawController = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    );

    _rippleController = AnimationController(
      duration: const Duration(milliseconds: 1800),
      vsync: this,
    );

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _particleController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    );

    // Animações da pata
    _pawScale = Tween<double>(
      begin: 0.0,
      end: 1.3,
    ).animate(CurvedAnimation(
      parent: _pawController,
      curve: const Interval(0.0, 0.7, curve: Curves.elasticOut),
    ));

    _pawRotation = Tween<double>(
      begin: -0.5,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _pawController,
      curve: const Interval(0.0, 0.8, curve: Curves.elasticOut),
    ));

    _pawBounce = Tween<double>(
      begin: 1.3,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _pawController,
      curve: const Interval(0.7, 1.0, curve: Curves.bounceOut),
    ));

    _pawSlide = Tween<Offset>(
      begin: const Offset(0, -0.8),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _pawController,
      curve: const Interval(0.0, 0.7, curve: Curves.elasticOut),
    ));

    // Animações das ondas
    _rippleScale = Tween<double>(
      begin: 0.0,
      end: 2.5,
    ).animate(CurvedAnimation(
      parent: _rippleController,
      curve: Curves.easeOut,
    ));

    // Animações de fade
    _fadeAnimation = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    // Animações de partículas
    _particleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _particleController,
      curve: Curves.easeInOut,
    ));

    // Animações de cor
    _backgroundColor = ColorTween(
      begin: const Color(0xFF4F46E5),
      end: const Color(0xFF7C3AED),
    ).animate(CurvedAnimation(
      parent: _pawController,
      curve: const Interval(0.0, 1.0, curve: Curves.easeInOut),
    ));

    _startAnimations();
  }

  void _initializeParticles() {
    for (int i = 0; i < 20; i++) {
      _particles.add(Particle(
        x: _random.nextDouble() * 400 - 200,
        y: _random.nextDouble() * 400 - 200,
        size: _random.nextDouble() * 4 + 2,
        speed: _random.nextDouble() * 2 + 1,
        angle: _random.nextDouble() * 2 * math.pi,
        color: _getRandomColor(),
      ));
    }
  }

  Color _getRandomColor() {
    final colors = [
      Colors.white,
      Colors.blue.shade200,
      Colors.purple.shade200,
      Colors.pink.shade200,
    ];
    return colors[_random.nextInt(colors.length)];
  }

  void _startAnimations() async {
    // Iniciar partículas
    _particleController.repeat();

    // Iniciar pata
    await _pawController.forward();

    // Aguardar
    await Future.delayed(const Duration(milliseconds: 600));

    // Iniciar ondas
    _rippleController.forward();

    // Aguardar ondas
    await Future.delayed(const Duration(milliseconds: 1200));

    // Fade out
    _fadeController.forward();

    // Aguardar e navegar
    await Future.delayed(const Duration(milliseconds: 1000));

    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const HomeScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 600),
        ),
      );
    }
  }

  @override
  void dispose() {
    _pawController.dispose();
    _rippleController.dispose();
    _fadeController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _backgroundColor.value ?? const Color(0xFF4F46E5),
              const Color(0xFFEC4899),
              const Color(0xFF8B5CF6),
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Partículas flutuantes
            ..._particles.map((particle) => _buildParticle(particle)),

            // Ondas de impacto
            ...List.generate(4, (index) {
              final delay = index * 0.1;
              final animation = Tween<double>(
                begin: 0.0,
                end: 1.0,
              ).animate(CurvedAnimation(
                parent: _rippleController,
                curve: Interval(delay, delay + 0.7, curve: Curves.easeOut),
              ));

              return AnimatedBuilder(
                animation: animation,
                builder: (context, child) {
                  return Center(
                    child: Transform.scale(
                      scale: _rippleScale.value * (1.0 - index * 0.15),
                      child: Container(
                        width: 250,
                        height: 250,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(
                              (1.0 - animation.value) * 0.4,
                            ),
                            width: 3,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            }),

            // Pata animada
            Center(
              child: AnimatedBuilder(
                animation: _pawController,
                builder: (context, child) {
                  return Transform.translate(
                    offset: _pawSlide.value * 120,
                    child: Transform.scale(
                      scale: _pawScale.value * _pawBounce.value,
                      child: Transform.rotate(
                        angle: _pawRotation.value,
                        child: _buildPawIcon(),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Texto do app
            Positioned(
              bottom: 120,
              left: 0,
              right: 0,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  children: [
                    const Text(
                      'Dog Breeds',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 3.0,
                        shadows: [
                          Shadow(
                            offset: Offset(2, 2),
                            blurRadius: 4,
                            color: Colors.black26,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Identificador de Raças Caninas',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 18,
                        fontWeight: FontWeight.w300,
                        letterSpacing: 1.0,
                        shadows: [
                          Shadow(
                            offset: Offset(1, 1),
                            blurRadius: 2,
                            color: Colors.black26,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Indicador de carregamento
            Positioned(
              bottom: 60,
              left: 0,
              right: 0,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: const SizedBox(
                  width: 50,
                  height: 50,
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    strokeWidth: 4,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildParticle(Particle particle) {
    return AnimatedBuilder(
      animation: _particleController,
      builder: (context, child) {
        final progress = _particleAnimation.value;
        final x = particle.x +
            math.cos(particle.angle) * particle.speed * progress * 100;
        final y = particle.y +
            math.sin(particle.angle) * particle.speed * progress * 100;

        return Positioned(
          left: 200 + x,
          top: 200 + y,
          child: Opacity(
            opacity: (1.0 - progress) * 0.6,
            child: Container(
              width: particle.size,
              height: particle.size,
              decoration: BoxDecoration(
                color: particle.color,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: particle.color.withOpacity(0.5),
                    blurRadius: 4,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPawIcon() {
    return Container(
      width: 140,
      height: 140,
      child: CustomPaint(
        painter: PawPainterAdvanced(),
      ),
    );
  }
}

class PawPainterAdvanced extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 3.5;

    // Pata principal com sombra
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.3)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx + 4, center.dy + 4),
        width: radius * 2,
        height: radius * 1.4,
      ),
      shadowPaint,
    );

    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: radius * 2,
        height: radius * 1.4,
      ),
      paint,
    );

    // Dedos da pata
    final toeRadius = radius * 0.45;

    // Dedo esquerdo
    canvas.drawCircle(
      Offset(center.dx - radius - toeRadius * 0.4, center.dy - radius * 0.6),
      toeRadius,
      paint,
    );

    // Dedo central
    canvas.drawCircle(
      Offset(center.dx, center.dy - radius - toeRadius * 0.8),
      toeRadius,
      paint,
    );

    // Dedo direito
    canvas.drawCircle(
      Offset(center.dx + radius + toeRadius * 0.4, center.dy - radius * 0.6),
      toeRadius,
      paint,
    );

    // Almofada central
    final padRadius = radius * 0.55;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + radius * 0.25),
        width: padRadius * 2,
        height: padRadius * 1.4,
      ),
      paint,
    );

    // Detalhes da pata
    final detailPaint = Paint()
      ..color = Colors.blue.shade100.withOpacity(0.3)
      ..style = PaintingStyle.fill;

    // Detalhes nos dedos
    canvas.drawCircle(
      Offset(center.dx - radius - toeRadius * 0.4 + 3,
          center.dy - radius * 0.6 + 3),
      toeRadius * 0.25,
      detailPaint,
    );

    canvas.drawCircle(
      Offset(center.dx + 3, center.dy - radius - toeRadius * 0.8 + 3),
      toeRadius * 0.25,
      detailPaint,
    );

    canvas.drawCircle(
      Offset(center.dx + radius + toeRadius * 0.4 + 3,
          center.dy - radius * 0.6 + 3),
      toeRadius * 0.25,
      detailPaint,
    );

    // Detalhe na almofada central
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx + 3, center.dy + radius * 0.25 + 3),
        width: padRadius * 1.6,
        height: padRadius * 1.0,
      ),
      detailPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class Particle {
  final double x;
  final double y;
  final double size;
  final double speed;
  final double angle;
  final Color color;

  Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.angle,
    required this.color,
  });
}
