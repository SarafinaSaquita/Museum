import 'package:flutter/material.dart';

import '../models/artwork.dart';
import '../pages/detail_page.dart';
import '../theme/app_theme.dart';
import 'art_image.dart';

/// Kartu karya untuk tampilan daftar (gambar kecil di kiri, info di kanan).
class ArtListTile extends StatelessWidget {
  final Artwork art;
  final String heroTag;
  final Widget? trailing;
  const ArtListTile({
    super.key,
    required this.art,
    required this.heroTag,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => openDetail(context, art, heroTag),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 68,
                  height: 68,
                  child: Hero(tag: heroTag, child: ArtImage(url: art.imageUrl)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      art.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      art.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${art.typeLabel}  •  ${art.date}',
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textFaint),
                    ),
                  ],
                ),
              ),
              trailing ??
                  FilledButton.tonal(
                    onPressed: () => openDetail(context, art, heroTag),
                    style: FilledButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    child: const Text('Lihat'),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
