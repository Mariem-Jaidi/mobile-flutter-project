import 'package:flutter/material.dart';

/// Affiche la note sur 5 étoiles d'un produit (ou un texte si pas encore noté).
class RatingStars extends StatelessWidget {
  final double? rating;
  final double iconSize;

  const RatingStars({
    super.key,
    required this.rating,
    this.iconSize = 14,
  });

  @override
  Widget build(BuildContext context) {
    final r = rating;
    if (r == null) {
      return Text(
        'Pas encore noté',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: Colors.grey[600],
          fontSize: 11,
          fontStyle: FontStyle.italic,
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 5; i++)
          Icon(
            i < r.round() ? Icons.star_rounded : Icons.star_outline_rounded,
            color: const Color(0xFFD9A441),
            size: iconSize,
          ),
        const SizedBox(width: 4),
        Text(
          r.toStringAsFixed(1),
          style: const TextStyle(
            color: Color(0xFF7D666C),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
