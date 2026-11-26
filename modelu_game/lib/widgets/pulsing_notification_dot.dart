import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Petit point rouge avec animation d'ondes concentriques.
/// Parfait pour signaler une nouvelle notification.
class PulsingNotificationDot extends StatefulWidget {
  final double size;

  const PulsingNotificationDot({
    super.key,
    this.size = 8,
  });

  @override
  State<PulsingNotificationDot> createState() => _PulsingNotificationDotState();
}

class _PulsingNotificationDotState extends State<PulsingNotificationDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  // Nombre de ripples simultanées (2 crée un effet continu fluide)
  static const int _rippleCount = 2;
  static const int _durationMs = 1800;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _durationMs),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Le conteneur doit être assez grand pour contenir les ripples
    final maxRippleSize = widget.size * 2.5;

    return SizedBox(
      width: maxRippleSize,
      height: maxRippleSize,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              // Ripples (ondes qui se propagent)
              for (int i = 0; i < _rippleCount; i++)
                _buildRipple(
                  (_controller.value + i / _rippleCount) % 1.0,
                ),
              // Point central
              Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  color: AppColors.error,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.error.withOpacity(0.6),
                      blurRadius: 4,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildRipple(double t) {
    // La taille grandit de 1x à 2.5x
    final rippleSize = widget.size * (1 + t * 1.5);
    // L'opacité diminue au fur et à mesure
    final opacity = (1 - t) * 0.6;

    return Container(
      width: rippleSize,
      height: rippleSize,
      decoration: BoxDecoration(
        color: AppColors.error.withOpacity(opacity),
        shape: BoxShape.circle,
      ),
    );
  }
}