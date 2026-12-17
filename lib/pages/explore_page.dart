import 'package:flutter/material.dart';

import '../data/art_repository.dart';
import '../models/artwork.dart';
import '../models/category.dart';
import '../theme/app_theme.dart';
import '../widgets/art_grid_card.dart';

/// Filter yang dikirim dari Beranda ke halaman Jelajah.
class ExploreFilter {
  final String type;
  final String query;
  const ExploreFilter({this.type = '', this.query = ''});
}

/// Halaman 2 - Jelajah: daftar karya per kategori. Pencarian dan filter
/// dikirim ke API. Mendukung infinite scroll, pull-to-refresh, serta
/// status loading / error (dengan tombol coba lagi) / data kosong / akhir.
class ExplorePage extends StatefulWidget {
  final ArtRepository repo;
  final List<Artwork> artworks;
  final bool fromApi;
  final ValueNotifier<ExploreFilter> filter;
  const ExplorePage({
    super.key,
    required this.repo,
    required this.artworks,
    required this.fromApi,
    required this.filter,
  });

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  static const int _pageSize = 20;

  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();

  final List<Artwork> _items = [];
  String _type = '';
  String _query = '';
  int _skip = 0; // jumlah data mentah yang sudah dilewati
  bool _hasMore = true;
  bool _loading = false;
  String? _error;
  int _gen = 0; // penanda generasi permintaan agar hasil lama diabaikan

  @override
  void initState() {
    super.initState();
    widget.filter.addListener(_onExternalFilter);
    _scroll.addListener(() {
      // Muat halaman berikutnya saat mendekati akhir daftar.
      if (_scroll.hasClients &&
          _scroll.position.pixels >= _scroll.position.maxScrollExtent - 400) {
        _load();
      }
    });
    Future.microtask(() {
      if (mounted) _load(reset: true);
    });
  }

  @override
  void dispose() {
    widget.filter.removeListener(_onExternalFilter);
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Menerapkan filter yang dikirim dari Beranda.
  void _onExternalFilter() {
    final f = widget.filter.value;
    _type = f.type;
    _query = f.query;
    _controller.text = f.query;
    _load(reset: true);
  }

  /// Memuat data. [reset] = true mengulang dari awal (ganti kata kunci,
  /// kategori, atau tarik untuk menyegarkan); false = memuat halaman berikutnya.
  Future<void> _load({bool reset = false}) async {
    if (reset) {
      setState(() {
        _gen++;
        _items.clear();
        _skip = 0;
        _hasMore = true;
        _error = null;
        _loading = false;
      });
    }
    if (_loading || !_hasMore) return;

    final gen = _gen;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await widget.repo.searchPage(
        query: _query,
        type: _type,
        skip: _skip,
        limit: _pageSize,
      );
      if (gen != _gen || !mounted) return;
      setState(() {
        _items.addAll(page.items);
        _skip += page.rawCount;
        _hasMore = page.hasMore;
      });
    } catch (_) {
      if (gen != _gen || !mounted) return;
      setState(() {
        _error = 'Gagal memuat data. Periksa koneksi internet kamu.';
      });
    } finally {
      if (gen == _gen && mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Jelajah Koleksi')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onChanged: (v) => setState(() => _query = v),
              onSubmitted: (_) => _load(reset: true),
              decoration: InputDecoration(
                hintText: 'Cari karya... (mis. monet, samurai)',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _controller.clear();
                          _query = '';
                          _load(reset: true);
                        },
                      ),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _chip('Semua', ''),
                ...kCategories.map((c) => _chip(c.label, c.type)),
              ],
            ),
          ),
          SizedBox(
            height: 4,
            child: _loading && _items.isEmpty
                ? const LinearProgressIndicator()
                : null,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${_items.length} karya  •  '
                '${widget.fromApi ? 'Sumber: API' : 'Sumber: data dummy (offline)'}',
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textFaint),
              ),
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  /// Memilih tampilan sesuai status: loading, error, kosong, atau data.
  Widget _buildBody() {
    if (_items.isEmpty) {
      if (_error != null) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.wifi_off, size: 40),
                const SizedBox(height: 12),
                Text(_error!, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => _load(reset: true),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        );
      }
      if (!_loading && !_hasMore) {
        return const Center(child: Text('Tidak ada karya yang ditemukan.'));
      }
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: () => _load(reset: true), // tarik untuk menyegarkan
      child: CustomScrollView(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverGrid(
              // maxCrossAxisExtent membuat jumlah kolom menyesuaikan
              // lebar layar secara otomatis (responsif).
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 210,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.72,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, i) => ArtGridCard(
                  art: _items[i],
                  heroTag: 'explore-${_items[i].id}',
                ),
                childCount: _items.length,
              ),
            ),
          ),
          SliverToBoxAdapter(child: _footer()),
        ],
      ),
    );
  }

  /// Bagian bawah daftar: indikator pemuatan, error, atau "Akhir koleksi".
  Widget _footer() {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            Text(_error!, textAlign: TextAlign.center),
            TextButton(
              onPressed: _load,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      );
    }
    if (!_hasMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: Text('Akhir koleksi',
              style: TextStyle(fontSize: 12, color: AppColors.textFaint)),
        ),
      );
    }
    return const SizedBox(height: 20);
  }

  Widget _chip(String label, String type) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(label),
        selected: _type == type,
        onSelected: (_) {
          _type = type;
          _load(reset: true);
        },
      ),
    );
  }
}