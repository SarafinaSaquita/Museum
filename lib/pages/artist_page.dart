import 'package:flutter/material.dart';

import '../data/art_repository.dart';
import '../models/artwork.dart';
import '../theme/app_theme.dart';
import '../widgets/art_grid_card.dart';

/// Halaman 6 (baru di UAS) - Seniman: daftar karya dari satu seniman.
/// Dibuka dengan Navigator.push dari nama seniman di halaman Detail.
/// Data diambil dari API dan ditangani dengan FutureBuilder
/// (loading, success, error).
class ArtistPage extends StatefulWidget {
  /// Nama seniman tanpa keterangan kebangsaan/tahun, mis. "Claude Monet".
  final String name;

  /// Teks lengkap dari API, mis. "Claude Monet (French, 1840–1926)".
  final String fullLabel;

  const ArtistPage({super.key, required this.name, required this.fullLabel});

  @override
  State<ArtistPage> createState() => _ArtistPageState();
}

class _ArtistPageState extends State<ArtistPage> {
  late Future<List<Artwork>> _future;

  @override
  void initState() {
    super.initState();
    _future = ArtRepository().artworksByArtist(widget.name);
  }

  /// Mengulang permintaan (tombol "Coba lagi").
  void _retry() {
    setState(() {
      _future = ArtRepository().artworksByArtist(widget.name);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.name)),
      body: FutureBuilder<List<Artwork>>(
        future: _future,
        builder: (context, snapshot) {
          // 1) Loading
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2) Error
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wifi_off, size: 40),
                    const SizedBox(height: 12),
                    const Text(
                      'Gagal memuat karya seniman. Periksa koneksi internet kamu.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _retry,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          // 3) Success
          final items = snapshot.data ?? const <Artwork>[];
          if (items.isEmpty) {
            return const Center(
                child: Text('Tidak ada karya lain dari seniman ini.'));
          }
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.fullLabel,
                          style: const TextStyle(
                              color: AppColors.gold, fontSize: 15)),
                      const SizedBox(height: 4),
                      Text('${items.length} karya ditemukan',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textFaint)),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverGrid(
                  gridDelegate:
                      const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 210,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.72,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => ArtGridCard(
                      art: items[i],
                      heroTag: 'artist-${items[i].id}',
                    ),
                    childCount: items.length,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}