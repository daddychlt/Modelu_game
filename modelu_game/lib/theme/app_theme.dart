import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// --- 1. DÉFINITION DES COULEURS ---
class AppColors {
  // Couleur principale (Bleu nuit)
  static const Color primary = Color(0xFF1D2D50);
  
  // Couleur secondaire (Jaune/Doré pour les boutons)
  static const Color secondary = Color(0xFFF4B41A);
  
  // Fond de l'application (Gris/Bleu très clair)
  static const Color background = Color(0xFFF4F7FB);
  
  // Couleurs de base
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  
  // Couleur d'erreur (Rouge du message "Ce n'est pas ça")
  static const Color error = Color(0xFFD32F2F);
  static const Color errorLight = Color(0xFFFFEBEE);
  
  // Couleurs pour le clavier
  static const Color keyboardKey = Colors.white;
  static const Color keyboardKeyUsed = Color(0xFFE0E0E0);
  static const Color keyboardText = Color(0xFF1D2D50);
  static const Color keyboardTextUsed = Color(0xFF9E9E9E);
  
  // Couleur pour les cases de réponse (slots)
  static const Color slotBackground = Color(0xFFE8EDF5);
  static const Color slotBorder = Color(0xFF1D2D50);

  // --- COULEURS SPÉCIFIQUES AU SPLASH SCREEN ---
  static const Color gradientStart = Color(0xFFFF8A00); // Orange
  static const Color gradientEnd = Color(0xFFFFD54F);   // Jaune clair
  static const Color loadingBarBg = Color(0xFF0F1C36);  // Bleu très sombre
  static const Color loadingBarBorder = Color(0xFF2D4270); // Bleu moyen
}

// --- 2. DÉFINITION DES TYPOGRAPHIES ---
class AppTextStyles {
  // Titres (Niveau, Bravo, etc.)
  static TextStyle title = GoogleFonts.nunito(
    fontSize: 28,
    fontWeight: FontWeight.w800, // ExtraBold
    color: AppColors.primary,
  );

  // Sous-titres (Monde 1, etc.)
  static TextStyle subtitle = GoogleFonts.nunito(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: AppColors.primary.withOpacity(0.7),
  );

  // Texte des boutons principaux (JOUER, SUIVANT)
  static TextStyle buttonText = GoogleFonts.nunito(
    fontSize: 24,
    fontWeight: FontWeight.w900, // Black
    color: AppColors.primary,
  );

  // Lettres du clavier
  static TextStyle keyboardLetter = GoogleFonts.nunito(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: AppColors.keyboardText,
  );

  // Lettres dans les cases de réponse
  static TextStyle slotLetter = GoogleFonts.nunito(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.primary,
  );
}

// --- 3. THÈME GLOBAL DE L'APPLICATION ---
class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      
      // Configuration de la ColorScheme
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.white,
        error: AppColors.error,
      ),

      // Configuration de la barre du haut (AppBar)
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.primary,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.white),
        titleTextStyle: GoogleFonts.nunito(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppColors.white,
        ),
      ),

      // Configuration des boutons principaux (ElevatedButton)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.secondary,
          foregroundColor: AppColors.primary,
          elevation: 4,
          shadowColor: AppColors.secondary.withOpacity(0.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
          textStyle: AppTextStyles.buttonText,
        ),
      ),

      // Configuration des cartes (pour le menu, les stats, etc.)
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.05),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}