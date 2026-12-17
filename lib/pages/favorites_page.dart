import 'package:flutter/material.dart';

import '../data/art_repository.dart';
import '../data/favorite_store.dart';
import '../models/artwork.dart';
import '../theme/app_theme.dart';
import '../widgets/art_list_tile.dart';
import '../widgets/favorite_button.dart';

/// Halaman 3 - Favorit: daftar karya yang ditandai pengguna.
class FavoritesPage extends StatelessWidget {
  final ArtRepository repo;
  const FavoritesPage({super.key, required this.repo});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Karya Favorit')),
      body: ValueListenableBuilder<Set<int>>(
        valueListenable: FavoriteStore.instance.ids,
        builder: (context, ids, _) {
          // Ambil data karya berdasarkan ID favorit (termasuk hasil pencarian).
          final favs = ids
              .map(repo.byId)
              .whereType<Artwork>()
              .toList();
          if (favs.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.favorite_border,
                        size: 56, color: AppColors.textFaint),
                    SizedBox(height: 12),
                    Text(
                      'Belum ada karya favorit.\nKetuk ikon hati pada karya untuk menyimpannya.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: favs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) => ArtListTile(
              art: favs[i],
              heroTag: 'fav-${favs[i].id}',
              trailing: FavoriteButton(artId: favs[i].id),
            ),
          );
        },
      ),
    );
  }
}
