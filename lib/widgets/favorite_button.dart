import 'package:flutter/material.dart';

import '../data/favorite_store.dart';

/// Tombol hati untuk menambah/menghapus karya dari favorit.
class FavoriteButton extends StatelessWidget {
  final int artId;
  final double size;
  const FavoriteButton({super.key, required this.artId, this.size = 22});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<int>>(
      valueListenable: FavoriteStore.instance.ids,
      builder: (context, ids, _) {
        final fav = ids.contains(artId);
        return IconButton(
          tooltip: fav ? 'Hapus dari favorit' : 'Tambah ke favorit',
          onPressed: () => FavoriteStore.instance.toggle(artId),
          icon: Icon(
            fav ? Icons.favorite : Icons.favorite_border,
            color: fav ? Colors.redAccent : Colors.white70,
            size: size,
          ),
        );
      },
    );
  }
}
