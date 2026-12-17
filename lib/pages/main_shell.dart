import 'package:flutter/material.dart';

import '../data/art_repository.dart';
import '../theme/app_theme.dart';
import 'explore_page.dart';
import 'favorites_page.dart';
import 'home_page.dart';

/// Callback untuk membuka tab Jelajah dengan filter tertentu.
typedef OpenExplore = void Function({String? type, String? query});

/// Kerangka utama aplikasi: memuat data (API, cadangan dummy) sekali, lalu
/// menampilkan tiga tab dengan BottomNavigationBar.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final ArtRepository _repo = ArtRepository();
  late Future<LoadResult> _future = _repo.loadAll();

  int _index = 0;
  final ValueNotifier<ExploreFilter> _filter =
      ValueNotifier<ExploreFilter>(const ExploreFilter());

  /// Dipanggil dari Beranda: pindah ke tab Jelajah dengan filter tertentu.
  void _openExplore({String? type, String? query}) {
    _filter.value = ExploreFilter(type: type ?? '', query: query ?? '');
    setState(() => _index = 1);
  }

  /// Memuat ulang data dari API (mis. setelah internet kembali).
  void _reload() => setState(() => _future = _repo.loadAll());

  @override
  void dispose() {
    _filter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<LoadResult>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Memuat koleksi dari API...'),
                ],
              ),
            ),
          );
        }
        if (snap.hasError || snap.data == null) {
          return const Scaffold(
            body: Center(child: Text('Gagal memuat data karya.')),
          );
        }
        final res = snap.data!;
        return Scaffold(
          body: IndexedStack(
            index: _index,
            children: [
              HomePage(
                artworks: res.items,
                fromApi: res.fromApi,
                onOpenExplore: _openExplore,
                onReload: _reload,
              ),
              ExplorePage(
                repo: _repo,
                artworks: res.items,
                fromApi: res.fromApi,
                filter: _filter,
              ),
              FavoritesPage(repo: _repo),
            ],
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _index,
            onTap: (i) => setState(() => _index = i),
            items: const [
              BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined),
                  activeIcon: Icon(Icons.home),
                  label: 'Beranda'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.explore_outlined),
                  activeIcon: Icon(Icons.explore),
                  label: 'Jelajah'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.favorite_border),
                  activeIcon: Icon(Icons.favorite),
                  label: 'Favorit'),
            ],
          ),
          backgroundColor: AppColors.background,
        );
      },
    );
  }
}
