import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class LevelInfoModal extends StatelessWidget {
  final int worldId;
  final int levelId;
  final int starsEarned;
  final bool isCurrentLevel;

  const LevelInfoModal({
    super.key,
    required this.worldId,
    required this.levelId,
    required this.starsEarned,
    required this.isCurrentLevel,
  });

  @override
  Widget build(BuildContext context) {
    final bool isReplay = starsEarned > 0;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Material(
          type: MaterialType.transparency,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              // Ce flou s'applique à la carte derrière le modal
              filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.8),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 30,
                      offset: const Offset(0, 15),
                    ),
                  ],
                ),
                child: ClipRRect(
                  // Clip intérieur pour que l'image floutée ne dépasse pas des coins
                  borderRadius: BorderRadius.circular(26), 
                  child: Stack(
                    children: [
                      // 👇 1. L'IMAGE DE FOND FLOUTÉE 👇
                      Positioned.fill(
                        child: ImageFiltered(
                          imageFilter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                          child: Image.asset(
                            'assets/images/victory_background.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),

                      // 👇 2. LE CONTENU DU MODAL 👇
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // --- BADGE DU NIVEAU ---
                            Container(
                              width: 90,
                              height: 90,
                              decoration: BoxDecoration(
                                color: isCurrentLevel
                                    ? AppColors.secondary
                                    : const Color(0xFFE53935),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: Colors.white, width: 4),
                                boxShadow: [
                                  BoxShadow(
                                    color: (isCurrentLevel
                                            ? AppColors.secondary
                                            : const Color(0xFFE53935))
                                        .withOpacity(0.4),
                                    blurRadius: 20,
                                    spreadRadius: 2,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '$levelId',
                                style: const TextStyle(
                                  fontSize: 40,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            // --- TITRE ---
                            Text(
                              isReplay ? 'Niveau $levelId' : 'Continuer',
                              style: AppTextStyles.title.copyWith(
                                fontSize: 22,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w900,
                              ),
                            ),

                            const SizedBox(height: 4),

                            // --- SOUS-TITRE MONDE ---
                            Text(
                              'Monde $worldId',
                              style: AppTextStyles.subtitle.copyWith(
                                fontSize: 14,
                                color: AppColors.primary.withOpacity(0.6),
                                fontWeight: FontWeight.w800,
                              ),
                            ),

                            const SizedBox(height: 18),

                            // --- ÉTOILES ---
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(3, (index) {
                                final filled = index < starsEarned;
                                return Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                  child: Icon(
                                    Icons.star_rounded,
                                    size: 44,
                                    color: filled
                                        ? AppColors.secondary
                                        : Colors.white.withOpacity(0.6),
                                    shadows: [
                                      Shadow(
                                        color: filled
                                            ? AppColors.secondary.withOpacity(0.5)
                                            : Colors.black.withOpacity(0.1),
                                        blurRadius: 10,
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ),

                            const SizedBox(height: 24),

                            // --- BOUTONS ---
                            Row(
                              children: [
                                // Fermer
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => Navigator.of(context).pop(false),
                                    child: Container(
                                      height: 55,
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.7),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 1.5,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        'FERMER',
                                        style: AppTextStyles.buttonText.copyWith(
                                          fontSize: 15,
                                          color: AppColors.primary.withOpacity(0.7),
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // Jouer
                                Expanded(
                                  flex: 2,
                                  child: GestureDetector(
                                    onTap: () => Navigator.of(context).pop(true),
                                    child: Container(
                                      height: 55,
                                      decoration: BoxDecoration(
                                        color: AppColors.secondary,
                                        borderRadius: BorderRadius.circular(16),
                                        boxShadow: const [
                                          BoxShadow(
                                            color: Color(0xFFD49A00),
                                            offset: Offset(0, 4),
                                            blurRadius: 0,
                                          ),
                                        ],
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        isReplay ? 'REJOUER' : 'JOUER',
                                        style: AppTextStyles.buttonText.copyWith(
                                          fontSize: 16,
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// HELPER : Ouvre le modal et retourne true si "Jouer"
// =====================================================================
Future<bool> showLevelInfoModal(
  BuildContext context, {
  required int worldId,
  required int levelId,
  required int starsEarned,
  required bool isCurrentLevel,
}) async {
  final result = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Fermer',
    barrierColor: Colors.black.withOpacity(0.5),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (context, animation, secondaryAnimation) {
      return LevelInfoModal(
        worldId: worldId,
        levelId: levelId,
        starsEarned: starsEarned,
        isCurrentLevel: isCurrentLevel,
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
      );
      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(scale: curved, child: child),
      );
    },
  );
  return result ?? false;
}