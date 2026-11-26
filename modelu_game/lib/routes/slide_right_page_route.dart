import 'package:flutter/material.dart';

class SlideRightPageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  SlideRightPageRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: const Duration(milliseconds: 350), // Durée de l'entrée
          reverseTransitionDuration: const Duration(milliseconds: 300), // Durée de la sortie
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            // La page part de la droite (x = 1.0) vers le centre (x = 0.0)
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            const curve = Curves.easeOutCubic;

            var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
            var offsetAnimation = animation.drive(tween);

            return SlideTransition(
              position: offsetAnimation,
              child: child,
            );
          },
        );
}