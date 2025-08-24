import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _pawController;
  late AnimationController _rippleController;
  late AnimationController _fadeController;

  late Animation<double> _pawScale;
  late Animation<double> _pawRotation;
  late Animation<double> _pawBounce;
  late Animation<double> _rippleScale;
  late Animation<double> _fadeAnimation;

  late Animation<Offset> _pawSlide;
  late Animation<Color?> _backgroundColor;

  @override
  void initState() {
    super.initState();

    // Controlador para a pata
    _pawController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    // Controlador para as ondas
    _rippleController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    // Controlador para fade out
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // Animação de escala da pata (pesa na tela)
    _pawScale = Tween<double>(
      begin: 0.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pawController,
      curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
    ));

    // Animação de rotação da pata
    _pawRotation = Tween<double>(
      begin: -0.3,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _pawController,
      curve: const Interval(0.0, 0.8, curve: Curves.elasticOut),
    ));

    // Animação de bounce da pata
    _pawBounce = Tween<double>(
      begin: 1.2,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _pawController,
      curve: const Interval(0.6, 1.0, curve: Curves.bounceOut),
    ));

    // Animação de deslizamento da pata
    _pawSlide = Tween<Offset>(
      begin: const Offset(0, -0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _pawController,
      curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
    ));

    // Animação das ondas (ripple effect)
    _rippleScale = Tween<double>(
      begin: 0.0,
      end: 2.0,
    ).animate(CurvedAnimation(
      parent: _rippleController,
      curve: Curves.easeOut,
    ));

    // Animação de fade out
    _fadeAnimation = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    // Animação de cor de fundo
    _backgroundColor = ColorTween(
      begin: const Color(0xFF4F46E5), // Azul
      end: const Color(0xFF7C3AED), // Roxo
    ).animate(CurvedAnimation(
      parent: _pawController,
      curve: const Interval(0.0, 1.0, curve: Curves.easeInOut),
    ));

    // Iniciar animações
    _startAnimations();
  }

  void _startAnimations() async {
    // Iniciar animação da pata
    await _pawController.forward();

    // Aguardar um pouco
    await Future.delayed(const Duration(milliseconds: 500));

    // Iniciar ondas
    _rippleController.forward();

    // Aguardar ondas terminarem
    await Future.delayed(const Duration(milliseconds: 1000));

    // Fade out
    _fadeController.forward();

    // Aguardar fade out e navegar
    await Future.delayed(const Duration(milliseconds: 800));

    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const HomeScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    }
  }

  @override
  void dispose() {
    _pawController.dispose();
    _rippleController.dispose();
    _fadeController.dispose();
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
              const Color(0xFFEC4899), // Rosa
            ],
          ),
        ),
        child: Stack(
          children: [
            // Ondas de impacto (ripple effect)
            ...List.generate(3, (index) {
              final delay = index * 0.15;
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
                      scale: _rippleScale.value * (1.0 - index * 0.2),
                      child: Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(
                              (1.0 - animation.value) * 0.3,
                            ),
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            }),

            // Pata de cachorro animada
            Center(
              child: AnimatedBuilder(
                animation: _pawController,
                builder: (context, child) {
                  return Transform.translate(
                    offset: _pawSlide.value * 100,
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

            // Texto do app com fade
            Positioned(
              bottom: 100,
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
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2.0,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Identificador de Raças Caninas',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 16,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Indicador de carregamento
            Positioned(
              bottom: 50,
              left: 0,
              right: 0,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    strokeWidth: 3,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPawIcon() {
    return Container(
      width: 120,
      height: 120,
      child: CustomPaint(
        painter: PawPainter(),
      ),
    );
  }
}

class PawPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 3;

    // Pata principal
    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: radius * 2,
        height: radius * 1.4,
      ),
      paint,
    );

    // Dedos da pata
    final toeRadius = radius * 0.4;

    // Dedo esquerdo
    canvas.drawCircle(
      Offset(center.dx - radius - toeRadius * 0.5, center.dy - radius * 0.7),
      toeRadius,
      paint,
    );

    // Dedo central
    canvas.drawCircle(
      Offset(center.dx, center.dy - radius - toeRadius),
      toeRadius,
      paint,
    );

    // Dedo direito
    canvas.drawCircle(
      Offset(center.dx + radius + toeRadius * 0.5, center.dy - radius * 0.7),
      toeRadius,
      paint,
    );

    // Almofada central
    final padRadius = radius * 0.5;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + radius * 0.3),
        width: padRadius * 2,
        height: padRadius * 1.4,
      ),
      paint,
    );

    // Detalhes da pata (sombras)
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.1)
      ..style = PaintingStyle.fill;

    // Sombras nos dedos
    canvas.drawCircle(
      Offset(center.dx - radius - toeRadius * 0.5 + 2,
          center.dy - radius * 0.7 + 2),
      toeRadius * 0.3,
      shadowPaint,
    );

    canvas.drawCircle(
      Offset(center.dx + 2, center.dy - radius - toeRadius + 2),
      toeRadius * 0.3,
      shadowPaint,
    );

    canvas.drawCircle(
      Offset(center.dx + radius + toeRadius * 0.5 + 2,
          center.dy - radius * 0.7 + 2),
      toeRadius * 0.3,
      shadowPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
