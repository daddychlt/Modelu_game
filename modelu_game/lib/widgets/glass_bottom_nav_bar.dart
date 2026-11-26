import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'pulsing_notification_dot.dart'; // 👈 NOUVEAU

class GlassBottomNavBar extends StatelessWidget {
  final Function(int) onTap;
  final bool showQuestsNotification; // 👈 NOUVEAU

  const GlassBottomNavBar({
    super.key,
    required this.onTap,
    this.showQuestsNotification = false, // 👈 NOUVEAU (valeur par défaut)
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
      height: 75,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(35),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.25),
              borderRadius: BorderRadius.circular(35),
              border: Border.all(
                color: Colors.white.withOpacity(0.4),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _PressableNavItem(
                  imagePath: 'assets/images/icon_quetes.png',
                  label: 'Quêtes',
                  onTap: () => onTap(0),
                  showNotification: showQuestsNotification, // 👈
                ),
                _PressableNavItem(
                  imagePath: 'assets/images/icon_boutique.png',
                  label: 'Boutique',
                  onTap: () => onTap(1),
                ),
                _PressableNavItem(
                  imagePath: 'assets/images/icon_collection.png',
                  label: 'Collection',
                  onTap: () => onTap(2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// --- WIDGET INTERNE POUR L'EFFET DE PRESSION ---
class _PressableNavItem extends StatefulWidget {
  final String imagePath;
  final String label;
  final VoidCallback onTap;
  final bool showNotification; // 👈 NOUVEAU

  const _PressableNavItem({
    required this.imagePath,
    required this.label,
    required this.onTap,
    this.showNotification = false, // 👈 NOUVEAU
  });

  @override
  State<_PressableNavItem> createState() => _PressableNavItemState();
}

class _PressableNavItemState extends State<_PressableNavItem> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: _isPressed ? 0.85 : 1.0,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeInOut,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 👇 Stack pour superposer le dot clignotant à l'icône
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Image.asset(
                    widget.imagePath,
                    width: 28,
                    height: 28,
                    fit: BoxFit.contain,
                  ),
                  if (widget.showNotification)
                    Positioned(
                      top: -10,
                      right: -14,
                      child: const PulsingNotificationDot(size: 8),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                widget.label,
                style: AppTextStyles.subtitle.copyWith(
                  fontSize: 12,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}