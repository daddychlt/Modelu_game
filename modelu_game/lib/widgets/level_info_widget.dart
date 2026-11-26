import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class LevelInfoWidget extends StatelessWidget {
  final Widget icone;
  final String monde;
  final String niveau;

  const LevelInfoWidget({
    super.key,
    required this.icone,
    required this.monde,
    required this.niveau,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // 1. L'image de l'épingle
        icone,
        
        const SizedBox(width: 12), // Espace entre l'image et le texte
        
        // 2. Les textes (Monde et Niveau)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Texte du monde (plus petit et grisé)
            Text(
              monde,
              style: AppTextStyles.subtitle.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF5A6C8E), // Un bleu/gris
              ),
            ),
            // Texte du niveau (plus grand, gras, avec lueur blanche)
            Text(
              niveau,
              style: AppTextStyles.title.copyWith(
                fontSize: 38,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF1A2530), // Bleu très foncé
                height: 1.1,
                shadows: [
                  // Effet de lueur (glow) blanche autour du texte
                  Shadow(
                    color: Colors.white.withOpacity(0.8),
                    blurRadius: 10,
                  ),
                  Shadow(
                    color: Colors.white,
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}