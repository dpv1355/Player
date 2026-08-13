import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

/// نمایش کاور آهنگ با گوشه‌های گرد و جایگزین پیش‌فرض در صورت نبود کاور
class SongArtwork extends StatelessWidget {
  final String? coverUrl;
  final double size;
  final double borderRadius;
  final double placeholderIconSize;

  const SongArtwork({
    super.key,
    required this.coverUrl,
    required this.size,
    this.borderRadius = 8,
    this.placeholderIconSize = 24,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: coverUrl != null
          ? CachedNetworkImage(
              imageUrl: coverUrl!,
              width: size,
              height: size,
              fit: BoxFit.cover,
            )
          : Container(
              width: size,
              height: size,
              color: Colors.white10,
              child: Icon(Icons.music_note, size: placeholderIconSize),
            ),
    );
  }
}
