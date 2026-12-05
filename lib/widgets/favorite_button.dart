import 'package:flutter/material.dart';

/// Bouton cœur contrôlé par son parent (l'état des favoris est partagé dans toute l'app).
class FavoriteButton extends StatelessWidget {
  final bool isFavorite;
  final VoidCallback onPressed;
  final bool hasBackground;

  const FavoriteButton({
    super.key,
    required this.isFavorite,
    required this.onPressed,
    this.hasBackground = false,
  });

  @override
  Widget build(BuildContext context) {
    final icon = Icon(
      isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
      color: isFavorite ? const Color(0xFFD63B5C) : const Color(0xFF7D666C),
      size: 20,
    );

    if (!hasBackground) {
      return IconButton(
        onPressed: onPressed,
        icon: icon,
        tooltip: isFavorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
      );
    }

    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      elevation: 1,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(7),
          child: icon,
        ),
      ),
    );
  }
}
