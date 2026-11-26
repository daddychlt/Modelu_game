import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class TutorialOverlay extends StatefulWidget {
  final GlobalKey targetKey;
  final String title;
  final String text;
  final VoidCallback onNext;
  final VoidCallback onSkip;
  final int step;
  final int totalSteps;

  const TutorialOverlay({
    super.key,
    required this.targetKey,
    required this.title,
    required this.text,
    required this.onNext,
    required this.onSkip,
    required this.step,
    required this.totalSteps,
  });

  @override
  State<TutorialOverlay> createState() => _TutorialOverlayState();
}

class _TutorialOverlayState extends State<TutorialOverlay> {
  Rect? _targetRect;

  @override
  void initState() {
    super.initState();
    // On attend que le widget cible soit dessiné pour récupérer sa position
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateTargetRect();
    });
  }

  @override
  void didUpdateWidget(TutorialOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.step != widget.step || oldWidget.targetKey != widget.targetKey) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _updateTargetRect();
      });
    }
  }

  void _updateTargetRect() {
    if (!mounted) return;
    final context = widget.targetKey.currentContext;
    if (context != null) {
      final RenderBox box = context.findRenderObject() as RenderBox;
      final Offset position = box.localToGlobal(Offset.zero);
      setState(() {
        _targetRect = position & box.size;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_targetRect == null) return const SizedBox.shrink();

    final screenSize = MediaQuery.of(context).size;
    // On agrandit un peu la zone cible pour que ce soit joli
    final highlightRect = _targetRect!.inflate(12);

    // Calcul de la position de la bulle (au-dessus ou en dessous de la cible)
    final isTargetInTopHalf = highlightRect.center.dy < screenSize.height / 2;
    final bubbleTop = isTargetInTopHalf 
        ? highlightRect.bottom + 20 
        : highlightRect.top - 200; // 200 est une estimation de la hauteur de la bulle

    return Stack(
      children: [
        // 1. L'ombre avec le trou
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _OverlayPainter(targetRect: highlightRect),
            ),
          ),
        ),
        
        // 2. La bulle explicative
        Positioned(
          top: bubbleTop.clamp(20.0, screenSize.height - 220),
          left: 20,
          right: 20,
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: AppTextStyles.title.copyWith(
                      fontSize: 20,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.text,
                    style: AppTextStyles.subtitle.copyWith(
                      fontSize: 15,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Bouton Passer
                      TextButton(
                        onPressed: widget.onSkip,
                        child: Text(
                          'Passer',
                          style: AppTextStyles.subtitle.copyWith(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                      // Bouton Suivant / Terminer
                      GestureDetector(
                        onTap: widget.onNext,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.secondary,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0xFFD49A00),
                                offset: Offset(0, 4),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                          child: Text(
                            widget.step == widget.totalSteps ? 'TERMINER' : 'SUIVANT',
                            style: AppTextStyles.buttonText.copyWith(
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// =====================================================================
// PAINTER : DESSINE UNE OMBRE NOIRE AVEC UN TROU
// =====================================================================
class _OverlayPainter extends CustomPainter {
  final Rect targetRect;
  _OverlayPainter({required this.targetRect});

  @override
  void paint(Canvas canvas, Size size) {
    final backgroundPath = Path()..addRect(Offset.zero & size);
    final cutoutPath = Path()..addRRect(RRect.fromRectAndRadius(targetRect, const Radius.circular(16)));

    // On soustrait la zone cible du fond noir
    final path = Path.combine(PathOperation.difference, backgroundPath, cutoutPath);
    final paint = Paint()..color = Colors.black.withOpacity(0.75);

    canvas.drawPath(path, paint);

    // On dessine un contour jaune autour du trou
    final borderPaint = Paint()
      ..color = AppColors.secondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(targetRect, const Radius.circular(16)),
      borderPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _OverlayPainter oldDelegate) {
    return oldDelegate.targetRect != targetRect;
  }
}