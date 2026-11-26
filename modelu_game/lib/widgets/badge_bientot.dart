import 'package:flutter/material.dart';

class BadgeBientot extends StatelessWidget {
  final String text;
  final Widget icone;
  final BoxDecoration card;

  const BadgeBientot({
    super.key,
    required this.text,
    required this.icone,
    required this.card,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.centerRight, // centre l'icône verticalement sur la pastille
      children: [
        // 1. La pastille dégradée avec le texte (donne la taille du Stack)
        Container(
          padding: const EdgeInsets.only(left: 10, right: 21, top: 4, bottom: 4),
          decoration: card,
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              fontFamily: 'Nunito',
            ),
          ),
        ),

        // 2. L'icône : uniquement `right`, pas de top/bottom
        Positioned(
          right: -14,
          child: icone,
        ),
      ],
    );
  }
}