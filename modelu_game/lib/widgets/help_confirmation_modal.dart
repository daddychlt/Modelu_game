import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/user_repository.dart';
import '../blocs/game_bloc.dart'; // 👈 IMPORTANT : pour HelpType

// =====================================================================
// CONFIGURATION CENTRALISÉE DES AIDES
// =====================================================================
class HelpConfig {
  final String imagePath;
  final String title;
  final String description;
  final int cost;

  const HelpConfig({
    required this.imagePath,
    required this.title,
    required this.description,
    required this.cost,
  });
}

final Map<HelpType, HelpConfig> helpConfigs = {
  HelpType.revealLetter: const HelpConfig(
    imagePath: 'assets/images/icon_reveler_lettre.png',
    title: 'Révéler une lettre',
    description: 'La première lettre vide sera remplie automatiquement.',
    cost: 50,
  ),
  HelpType.removeUnused: const HelpConfig(
    imagePath: 'assets/images/icon_supprimer_lettres_inutiles.png',
    title: 'Supprimer les lettres inutiles',
    description: 'Les lettres qui ne font pas partie du mot seront grisées.',
    cost: 80,
  ),
  HelpType.nameImage: const HelpConfig(
    imagePath: 'assets/images/icon_nommer_image.png',
    title: 'Nommer une image',
    description: 'Un indice textuel te sera donné pour comprendre une image.',
    cost: 30,
  ),
  HelpType.revealWord: const HelpConfig(
    imagePath: 'assets/images/icon_reveler_mot.png',
    title: 'Révéler le mot',
    description: 'Le mot complet sera rempli. Tu n\'auras qu\'une étoile.',
    cost: 150,
  ),
};

// =====================================================================
// HELPER : Ouvre le modal et retourne true si confirmé
// =====================================================================
Future<bool> showHelpConfirmationDialog(
  BuildContext context, {
  required HelpType type,
}) async {
  final config = helpConfigs[type]!;
  final currentCoins = UserRepository.getProfile().coins;

  final result = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Fermer',
    barrierColor: Colors.black.withOpacity(0.5),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (context, animation, secondaryAnimation) {
      return _HelpConfirmationContent(
        config: config,
        currentCoins: currentCoins,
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

// =====================================================================
// CONTENU DU MODAL
// =====================================================================
class _HelpConfirmationContent extends StatelessWidget {
  final HelpConfig config;
  final int currentCoins;

  const _HelpConfirmationContent({
    required this.config,
    required this.currentCoins,
  });

  @override
  Widget build(BuildContext context) {
    final canAfford = currentCoins >= config.cost;
    final missingCoins = config.cost - currentCoins;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Material(
          type: MaterialType.transparency,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.9),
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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // --- ICÔNE DE L'AIDE ---
                    Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.secondary.withOpacity(0.2),
                        border: Border.all(
                          color: AppColors.secondary,
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.secondary.withOpacity(0.3),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(15),
                      child: Image.asset(
                        config.imagePath,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Icon(
                          Icons.help_outline_rounded,
                          color: AppColors.primary,
                          size: 40,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // --- TITRE ---
                    Text(
                      config.title,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.title.copyWith(
                        fontSize: 22,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w900,
                      ),
                    ),

                    const SizedBox(height: 10),

                    // --- DESCRIPTION ---
                    Text(
                      config.description,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.subtitle.copyWith(
                        fontSize: 14,
                        color: AppColors.primary.withOpacity(0.7),
                        height: 1.4,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // --- BLOC DE PRIX ---
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: canAfford
                            ? AppColors.secondary.withOpacity(0.15)
                            : Colors.red.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: canAfford
                              ? AppColors.secondary
                              : Colors.red.shade300,
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                'assets/images/coin_icon.png',
                                width: 28,
                                height: 28,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.monetization_on,
                                  color: Color(0xFFF4B41A),
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${config.cost}',
                                style: AppTextStyles.title.copyWith(
                                  fontSize: 24,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            canAfford
                                ? 'Tu as $currentCoins pièces'
                                : 'Il te manque $missingCoins pièces',
                            style: AppTextStyles.subtitle.copyWith(
                              fontSize: 13,
                              color: canAfford
                                  ? AppColors.primary.withOpacity(0.6)
                                  : Colors.red.shade700,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // --- BOUTONS ---
                    Row(
                      children: [
                        // Annuler
                        Expanded(
                          child: GestureDetector(
                            onTap: () => Navigator.of(context).pop(false),
                            child: Container(
                              height: 52,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'ANNULER',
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
                        // Confirmer
                        Expanded(
                          child: GestureDetector(
                            onTap: canAfford
                                ? () => Navigator.of(context).pop(true)
                                : null,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              height: 52,
                              decoration: BoxDecoration(
                                color: canAfford
                                    ? AppColors.secondary
                                    : Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: canAfford
                                    ? const [
                                        BoxShadow(
                                          color: Color(0xFFD49A00),
                                          offset: Offset(0, 4),
                                          blurRadius: 0,
                                        ),
                                      ]
                                    : [],
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'CONFIRMER',
                                style: AppTextStyles.buttonText.copyWith(
                                  fontSize: 15,
                                  color: canAfford
                                      ? AppColors.primary
                                      : Colors.grey.shade500,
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
            ),
          ),
        ),
      ),
    );
  }
}