import 'package:flutter/material.dart';

class FadePageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  FadePageRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: const Duration(seconds: 1), // Durée du fondu
          reverseTransitionDuration: const Duration(seconds: 1), // Durée au retour
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            // On utilise une courbe pour un effet plus naturel (démarre doucement, accélère, ralentit)
            final curvedAnimation = CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            );

            // L'effet de fondu
            return FadeTransition(
              opacity: curvedAnimation,
              child: child,
            );
          },
        );
}