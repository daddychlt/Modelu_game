import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class DailyChallengeCard extends StatelessWidget {
  final Widget icone;
  final String titre;
  final String? titreSecondaire;
  final Widget? complement;

  const DailyChallengeCard({
    super.key,
    required this.icone,
    required this.titre,
    this.titreSecondaire,
    this.complement,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // --- LA CARTE PRINCIPALE ---
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 30),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.65),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.8), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  icone,
                  const SizedBox(width: 12),
                  Text(
                    titre,
                    style: AppTextStyles.subtitle.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1D2D50),
                    ),
                  ),
                ],
              ),
              if (titreSecondaire != null)
                Text(
                  titreSecondaire!,
                  style: AppTextStyles.subtitle.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF1D2D50),
                  ),
                ),
            ],
          ),
        ),

        // --- LE BADGE QUI DÉBORDE ---
        if (complement != null)
          Positioned(
            top: -11, // Remonte un peu plus le badge
            right: 35, // Ajusté pour être aligné avec "Bientôt"
            child: complement!,
          ),
      ],
    );
  }
}