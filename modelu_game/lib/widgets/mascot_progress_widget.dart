import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class MascotProgressWidget extends StatefulWidget {
  final Widget mascotte;
  final double progression; // Valeur entre 0.0 et 1.0

  const MascotProgressWidget({
    super.key,
    required this.mascotte,
    required this.progression,
  });

  @override
  State<MascotProgressWidget> createState() => _MascotProgressWidgetState();
}

class _MascotProgressWidgetState extends State<MascotProgressWidget> with SingleTickerProviderStateMixin {
  late AnimationController _floatController;
  late Animation<double> _floatAnimation;

  @override
  void initState() {
    super.initState();
    // Animation de flottement pour la mascotte
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: -5.0, end: 5.0).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 1. L'anneau de progression (Custom Painter)
          SizedBox(
            width: 190,
            height: 190,
            child: CustomPaint(
              painter: _ProgressRingPainter(progression: widget.progression),
            ),
          ),

          // 2. La mascotte animée
          AnimatedBuilder(
            animation: _floatAnimation,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, _floatAnimation.value),
                child: widget.mascotte,
              );
            },
          ),

          // 3. Le badge de pourcentage (en bas)
          Positioned(
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                '${(widget.progression * 100).toInt()}%',
                style: AppTextStyles.subtitle.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- CUSTOM PAINTER POUR L'ANNEAU ---
class _ProgressRingPainter extends CustomPainter {
  final double progression;

  _ProgressRingPainter({required this.progression});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width / 2, size.height / 2) - 10;
    
    // Paramètres de l'arc (on laisse un trou en bas pour le badge)
    const startAngle = 135 * (pi / 180); // Commence en bas à gauche
    const sweepAngle = 270 * (pi / 180); // Fait 3/4 de tour

    // 1. Dessiner le fond de l'anneau (bleu foncé)
    final bgPaint = Paint()
      ..color = const Color(0xFF1D4C4C) // Un bleu/vert très foncé
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      bgPaint,
    );

    // 2. Dessiner la progression avec un dégradé
    final progressPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round
      ..shader = const SweepGradient(
        startAngle: startAngle,
        endAngle: startAngle + sweepAngle,
        colors: [
          Color(0xFF00E5FF), // Cyan
          Color(0xFF00E676), // Vert clair
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle * progression,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ProgressRingPainter oldDelegate) {
    return oldDelegate.progression != progression;
  }
}