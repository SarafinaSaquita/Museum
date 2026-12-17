import 'package:flutter/material.dart';

import '../models/artwork.dart';
import '../pages/detail_page.dart';
import '../theme/app_theme.dart';
import 'art_image.dart';
import 'favorite_button.dart';

/// Kartu karya untuk tampilan grid/carousel: gambar penuh dengan teks
/// judul dan seniman di atas lapisan gradien gelap.
class ArtGridCard extends StatelessWidget {
  final Artwork art;

  /// Tag Hero harus unik per posisi kartu di layar agar animasi tidak bentrok.
  final String heroTag;
  const ArtGridCard({super.key, required this.art, required this.heroTag});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => openDetail(context, art, heroTag),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Hero(tag: heroTag, child: ArtImage(url: art.imageUrl)),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 28, 10, 10),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, AppColors.overlay],
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      art.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      art.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 2,
              right: 2,
              child: FavoriteButton(artId: art.id, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}
