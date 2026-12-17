import 'package:flutter/material.dart';

import '../models/artwork.dart';
import '../models/category.dart';
import '../theme/app_theme.dart';
import '../widgets/art_grid_card.dart';
import '../widgets/art_list_tile.dart';
import 'main_shell.dart';

/// Halaman 1 - Beranda: sapaan, pencarian, kategori, karya populer,
/// dan karya terbaru.
class HomePage extends StatelessWidget {
  final List<Artwork> artworks;
  final bool fromApi;
  final OpenExplore onOpenExplore;
  final VoidCallback onReload;
  const HomePage({
    super.key,
    required this.artworks,
    required this.fromApi,
    required this.onOpenExplore,
    required this.onReload,
  });

  @override
  Widget build(BuildContext context) {
    final popular = artworks.where((a) => a.featured).toList();
    // Karya terbaru = ID terbesar (5 teratas).
    final latest = (List<Artwork>.from(artworks)
          ..sort((a, b) => b.id.compareTo(a.id)))
        .take(5)
        .toList();

    // Ukuran kartu carousel menyesuaikan lebar layar (responsif).
    final width = MediaQuery.of(context).size.width;
    final cardW = (width * 0.62).clamp(180.0, 300.0).toDouble();

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Header(
              fromApi: fromApi,
              onReload: onReload,
              onSubmit: (q) => onOpenExplore(query: q),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: kCategories
                    .map((c) => Expanded(
                          child: _CategoryItem(
                            category: c,
                            onTap: () => onOpenExplore(type: c.type),
                          ),
                        ))
                    .toList(),
              ),
            ),
            const SizedBox(height: 8),
            _SectionTitle(
              title: 'Karya Populer',
              onMore: () => onOpenExplore(),
            ),
            SizedBox(
              height: cardW * 1.25,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: popular.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, i) => SizedBox(
                  width: cardW,
                  child: ArtGridCard(
                    art: popular[i],
                    heroTag: 'home-pop-${popular[i].id}',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            _SectionTitle(title: 'Karya Terbaru'),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Column(
                children: latest
                    .map((a) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: ArtListTile(
                            art: a,
                            heroTag: 'home-new-${a.id}',
                          ),
                        ))
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final bool fromApi;
  final VoidCallback onReload;
  final ValueChanged<String> onSubmit;
  const _Header({
    required this.fromApi,
    required this.onReload,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 16, 20, 24),
      decoration: const BoxDecoration(
        color: AppColors.header,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Selamat Datang',
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w800)),
                    SizedBox(height: 4),
                    Text('Karya seni apa yang ingin kamu lihat?',
                        style: TextStyle(
                            fontSize: 13, color: AppColors.textMuted)),
                  ],
                ),
              ),
              const CircleAvatar(
                backgroundColor: AppColors.gold,
                child: Icon(Icons.museum, color: AppColors.background),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Penanda sumber data: API (online) atau data dummy (offline).
          Row(
            children: [
              Icon(fromApi ? Icons.cloud_done : Icons.cloud_off,
                  size: 15, color: AppColors.gold),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  fromApi
                      ? 'Data dari Cleveland Museum of Art API'
                      : 'Mode offline: menampilkan data dummy',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textFaint),
                ),
              ),
              if (!fromApi)
                TextButton(
                  onPressed: onReload,
                  style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact),
                  child: const Text('Muat ulang'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            textInputAction: TextInputAction.search,
            onSubmitted: onSubmit,
            decoration: InputDecoration(
              hintText: 'Cari judul, seniman, atau teknik...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryItem extends StatelessWidget {
  final ArtCategory category;
  final VoidCallback onTap;
  const _CategoryItem({required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.gold, width: 1.2),
              ),
              child: Icon(category.icon, color: AppColors.gold),
            ),
            const SizedBox(height: 6),
            Text(category.label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final VoidCallback? onMore;
  const _SectionTitle({required this.title, this.onMore});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(title,
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          ),
          if (onMore != null)
            TextButton(onPressed: onMore, child: const Text('Lihat semua')),
        ],
      ),
    );
  }
}
