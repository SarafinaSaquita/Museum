import 'package:flutter/material.dart';

import '../models/artwork.dart';
import '../theme/app_theme.dart';
import '../widgets/art_image.dart';
import '../widgets/favorite_button.dart';
import 'artist_page.dart';

/// Membuka halaman detail dengan Navigator.push.
void openDetail(BuildContext context, Artwork art, String heroTag) {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => DetailPage(art: art, heroTag: heroTag)),
  );
}

/// Halaman 4 - Detail karya: gambar besar dan seluruh informasi karya.
class DetailPage extends StatelessWidget {
  final Artwork art;
  final String heroTag;
  const DetailPage({super.key, required this.art, required this.heroTag});

  static const String _unknownArtist = 'Seniman tidak diketahui';

  /// Mengambil nama saja dari "Claude Monet (French, 1840–1926)".
  String get _artistName {
    final i = art.artist.indexOf(' (');
    return (i > 0 ? art.artist.substring(0, i) : art.artist).trim();
  }

  bool get _artistKnown =>
      art.artist.isNotEmpty && art.artist != _unknownArtist;

  /// Navigasi ke halaman Seniman (halaman baru UAS).
  void _openArtist(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            ArtistPage(name: _artistName, fullLabel: art.artist),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 380,
            actions: [FavoriteButton(artId: art.id)],
            flexibleSpace: FlexibleSpaceBar(
              background: GestureDetector(
                // Ketuk gambar untuk membuka halaman zoom.
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => ZoomPage(art: art)),
                ),
                child: Hero(
                  tag: heroTag,
                  child: ArtImage(url: art.detailImageUrl),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            // Pada layar lebar, konten dibatasi agar tetap nyaman dibaca.
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(art.title,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 6),
                      // Nama seniman bisa diketuk -> halaman Seniman.
                      if (_artistKnown)
                        InkWell(
                          onTap: () => _openArtist(context),
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    art.artist,
                                    style: const TextStyle(
                                      color: AppColors.gold,
                                      fontSize: 15,
                                      decoration: TextDecoration.underline,
                                      decorationColor: AppColors.gold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.chevron_right,
                                    size: 18, color: AppColors.gold),
                              ],
                            ),
                          ),
                        )
                      else
                        Text(art.artist,
                            style: const TextStyle(
                                color: AppColors.gold, fontSize: 15)),
                      const SizedBox(height: 6),
                      Text(
                        _artistKnown
                            ? 'Ketuk gambar untuk memperbesar  •  '
                                'ketuk nama seniman untuk melihat karya lainnya'
                            : 'Ketuk gambar untuk memperbesar',
                        style: const TextStyle(
                            color: AppColors.textFaint, fontSize: 12),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (art.type.isNotEmpty) _Tag(art.typeLabel),
                          if (art.department.isNotEmpty) _Tag(art.department),
                          if (art.culture.isNotEmpty) _Tag(art.culture),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _InfoRow('Tahun', art.date),
                      _InfoRow('Teknik / Media', art.technique),
                      _InfoRow('Kredit', art.creditLine),
                      if (art.description.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        const Text('Deskripsi',
                            style: TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 16)),
                        const SizedBox(height: 6),
                        Text(art.description,
                            style: const TextStyle(height: 1.5)),
                      ],
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String text;
  const _Tag(this.text);

  @override
  Widget build(BuildContext context) => Chip(
        label: Text(text, style: const TextStyle(fontSize: 12)),
        visualDensity: VisualDensity.compact,
      );
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: const TextStyle(color: AppColors.textMuted)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

/// Halaman 5 - Zoom: gambar layar penuh yang bisa diperbesar dan digeser.
class ZoomPage extends StatelessWidget {
  final Artwork art;
  const ZoomPage({super.key, required this.art});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black, title: Text(art.title)),
      body: InteractiveViewer(
        minScale: 1,
        maxScale: 5,
        child: Center(
          child: ArtImage(url: art.detailImageUrl, fit: BoxFit.contain),
        ),
      ),
    );
  }
}