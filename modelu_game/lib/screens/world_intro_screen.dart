import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class WorldIntroScreen extends StatefulWidget {
  final int chapterNumber;
  final String worldName;
  final String description;
  final String illustrationPath;
  final String backgroundImagePath;
  final VoidCallback onStart;

  const WorldIntroScreen({
    super.key,
    required this.chapterNumber,
    required this.worldName,
    required this.description,
    required this.illustrationPath,
    required this.backgroundImagePath,
    required this.onStart,
  });

  @override
  State<WorldIntroScreen> createState() => _WorldIntroScreenState();
}

class _WorldIntroScreenState extends State<WorldIntroScreen> with TickerProviderStateMixin {
  late AnimationController _bgController;
  late AnimationController _entryController;

  @override
  void initState() {
    super.initState();
    
    // 1. Animation du fond (zoom lent infini)
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat(reverse: true);

    // 2. Animation d'entrée des éléments
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..forward();
  }

  @override
  void dispose() {
    _bgController.dispose();
    _entryController.dispose();
    super.dispose();
  }

  // Helper pour l'animation d'apparition (Fade + Slide)
  Widget _buildAnimatedItem({
    required Widget child,
    required double start,
    required double end,
    bool isBounce = false,
  }) {
    final animation = CurvedAnimation(
      parent: _entryController,
      curve: Interval(
        start, 
        end, 
        curve: isBounce ? Curves.elasticOut : Curves.easeOutCubic,
      ),
    );
    
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: isBounce ? const Offset(0, 0.3) : const Offset(0, 0.15), 
          end: Offset.zero,
        ).animate(animation),
        child: isBounce 
            ? ScaleTransition(scale: animation, child: child)
            : child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        children: [
          // --- 1. FOND FLOUTÉ ANIMÉ ---
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _bgController,
              builder: (context, child) {
                final scale = 1.0 + (Curves.easeInOut.transform(_bgController.value) * 0.1);
                return Transform.scale(
                  scale: scale,
                  child: ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                    child: Image.asset(
                      widget.backgroundImagePath,
                      fit: BoxFit.cover,
                      // Un filtre sombre pour faire ressortir le texte
                      color: Colors.black.withOpacity(0.4),
                      colorBlendMode: BlendMode.darken,
                    ),
                  ),
                );
              },
            ),
          ),

          // --- 2. CONTENU ---
          SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 2),

                // --- CHAPITRE X ---
                _buildAnimatedItem(
                  start: 0.0,
                  end: 0.3,
                  child: Text(
                    'CHAPITRE ${widget.chapterNumber}',
                    style: AppTextStyles.subtitle.copyWith(
                      color: AppColors.secondary,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3.0,
                    ),
                  ),
                ),
                
                const SizedBox(height: 20),

                // --- ILLUSTRATION / MASCOTTE ---
                _buildAnimatedItem(
                  start: 0.2,
                  end: 0.7,
                  isBounce: true,
                  child: Container(
                    height: 220,
                    width: 220,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.1),
                      border: Border.all(color: Colors.white.withOpacity(0.2), width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.secondary.withOpacity(0.2),
                          blurRadius: 40,
                          spreadRadius: 10,
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Image.asset(
                      widget.illustrationPath,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // --- TITRE DU MONDE ---
                _buildAnimatedItem(
                  start: 0.4,
                  end: 0.8,
                  child: Text(
                    widget.worldName,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.title.copyWith(
                      color: Colors.white,
                      fontSize: 38,
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                      shadows: [
                        Shadow(
                          color: Colors.black.withOpacity(0.5),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // --- DESCRIPTION ---
                _buildAnimatedItem(
                  start: 0.6,
                  end: 0.9,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      widget.description,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.subtitle.copyWith(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 16,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),

                const Spacer(flex: 3),

                // --- BOUTON COMMENCER ---
                _buildAnimatedItem(
                  start: 0.8,
                  end: 1.0,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
                    child: GestureDetector(
                      onTap: widget.onStart,
                      child: Container(
                        width: double.infinity,
                        height: 65,
                        decoration: BoxDecoration(
                          color: AppColors.secondary,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0xFFD49A00),
                              offset: Offset(0, 5),
                              blurRadius: 0,
                            ),
                            BoxShadow(
                              color: Colors.black26,
                              offset: Offset(0, 8),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'COMMENCER L\'AVENTURE',
                          style: AppTextStyles.buttonText.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }
}