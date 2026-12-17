import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;

import '../models/artwork.dart';
import '../models/category.dart';
import 'favorite_store.dart';

/// Hasil pemuatan data awal: daftar karya dan asal datanya.
class LoadResult {
  final List<Artwork> items;
  final bool fromApi; // true = dari API, false = data dummy (offline)
  const LoadResult(this.items, this.fromApi);
}

/// Satu halaman hasil dari API (dipakai untuk paginasi / infinite scroll).
class ArtPage {
  /// Karya yang sudah disaring (hanya yang punya gambar).
  final List<Artwork> items;

  /// Jumlah data mentah dari API sebelum disaring. Dipakai untuk menghitung
  /// nilai `skip` berikutnya agar halaman tidak tumpang tindih atau terlewat.
  final int rawCount;

  /// Masih ada data berikutnya atau tidak.
  final bool hasMore;

  const ArtPage(this.items, this.rawCount, this.hasMore);
}

/// Sumber data aplikasi.
///
/// Data utama diambil dari Cleveland Museum of Art Open Access API.
/// Jika permintaan awal gagal (mis. tidak ada internet), aplikasi otomatis
/// memakai data dummy lokal (`assets/data/artworks.json`) sebagai cadangan.
class ArtRepository {
  // Singleton: `ArtRepository()` selalu mengembalikan objek yang sama,
  // sehingga halaman Detail/Seniman berbagi data dengan halaman lain
  // tanpa perlu mengoper repo lewat konstruktor.
  static final ArtRepository _instance = ArtRepository._();
  factory ArtRepository() => _instance;
  ArtRepository._();

  static const String _host = 'openaccess-api.clevelandart.org';
  static const String _apiPath = '/api/artworks/';
  static const String _dummyPath = 'assets/data/artworks.json';

  List<Artwork> _all = [];
  bool _fromApi = false;

  /// Daftar semua karya yang pernah dimuat, dicari berdasarkan ID
  /// (dipakai halaman Favorit).
  final Map<int, Artwork> _known = {};

  Artwork? byId(int id) => _known[id];

  void _remember(List<Artwork> list) {
    for (final a in list) {
      _known[a.id] = a;
    }
  }

  /// Memuat data awal. Mengambil 12 karya untuk tiap kategori (5 permintaan
  /// paralel), lalu menggabungkannya secara bergantian agar tampil beragam.
  Future<LoadResult> loadAll() async {
    try {
      final lists = await Future.wait(
        kCategories.map((c) => _fetchApi(type: c.type, limit: 12)),
      );
      final items = <Artwork>[];
      for (var i = 0; i < 12; i++) {
        for (final l in lists) {
          if (i < l.length) {
            // Dua karya pertama tiap kategori ditandai sebagai "populer".
            items.add(i < 2 ? l[i].copyWith(featured: true) : l[i]);
          }
        }
      }
      if (items.isEmpty) throw Exception('Respons API kosong');
      _all = items;
      _fromApi = true;
    } catch (_) {
      _all = await _loadDummy();
      _fromApi = false;
    }
    _remember(_all);
    await _restoreFavorites();
    return LoadResult(_all, _fromApi);
  }

  /// Pencarian/penyaringan tanpa paginasi (versi lama, tetap dipertahankan
  /// supaya kode lain yang memakainya tidak rusak).
  Future<List<Artwork>> search({String query = '', String type = ''}) async {
    if (query.trim().isEmpty && type.isEmpty) return _all;
    if (_fromApi) {
      try {
        final result = await _fetchApi(query: query, type: type, limit: 40);
        _remember(result);
        return result;
      } catch (_) {
        // jatuh ke penyaringan lokal di bawah
      }
    }
    return filter(_all, query: query, type: type);
  }

  /// Mengambil satu halaman karya untuk halaman Jelajah (infinite scroll).
  ///
  /// - Mode API: mengirim `skip` dan `limit` ke API. Bila gagal, exception
  ///   DILEMPAR (tidak diam-diam jatuh ke data lokal) supaya antarmuka bisa
  ///   menampilkan pesan error dan tombol "Coba lagi".
  /// - Mode offline: disaring secara lokal dari data dummy, tanpa halaman
  ///   berikutnya.
  Future<ArtPage> searchPage({
    String query = '',
    String type = '',
    int skip = 0,
    int limit = 20,
  }) async {
    if (!_fromApi) {
      if (skip > 0) return const ArtPage([], 0, false);
      final r = filter(_all, query: query, type: type);
      return ArtPage(r, r.length, false);
    }
    final page = await _fetchPage(
      query: query,
      type: type,
      skip: skip,
      limit: limit,
    );
    _remember(page.items);
    return page;
  }

  /// Mengambil karya-karya dari satu seniman (halaman Seniman).
  /// Melempar exception bila gagal agar FutureBuilder menampilkan error.
  Future<List<Artwork>> artworksByArtist(String name) async {
    final n = name.trim();
    if (!_fromApi) {
      return filter(_all, query: n)
          .where((a) => a.artist.toLowerCase().contains(n.toLowerCase()))
          .toList();
    }
    final result = await _fetchApi(query: n, limit: 40);
    _remember(result);
    return result
        .where((a) => a.artist.toLowerCase().contains(n.toLowerCase()))
        .toList();
  }

  /// Favorit yang tersimpan permanen hanya berisi ID. Setelah aplikasi dibuka
  /// ulang, data karyanya diambil lagi dari API per ID agar halaman Favorit
  /// tetap bisa menampilkan judul dan gambar.
  Future<void> _restoreFavorites() async {
    if (!_fromApi) return;
    final missing = FavoriteStore.instance.ids.value
        .where((id) => !_known.containsKey(id))
        .toList();
    if (missing.isEmpty) return;
    await Future.wait(missing.map((id) async {
      try {
        final a = await _fetchById(id);
        if (a != null) _known[a.id] = a;
      } catch (_) {
        // dilewati; karya ini tidak tampil di Favorit sampai berhasil dimuat
      }
    }));
  }

  /// Mengambil satu karya berdasarkan ID: GET /api/artworks/{id}.
  Future<Artwork?> _fetchById(int id) async {
    final uri = Uri.https(_host, '$_apiPath$id');
    final res = await http
        .get(uri, headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) return null;
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final data = body['data'];
    if (data is! Map<String, dynamic>) return null;
    final art = Artwork.fromJson(data);
    return art.imageUrl.isEmpty ? null : art;
  }

  /// Versi sederhana: hanya mengembalikan daftar karya.
  Future<List<Artwork>> _fetchApi({
    String query = '',
    String type = '',
    int limit = 20,
  }) async {
    final page = await _fetchPage(query: query, type: type, limit: limit);
    return page.items;
  }

  /// Permintaan HTTP GET ke API dan konversi JSON menjadi [ArtPage].
  Future<ArtPage> _fetchPage({
    String query = '',
    String type = '',
    int skip = 0,
    int limit = 20,
  }) async {
    final params = <String, String>{
      'has_image': '1',
      'limit': '$limit',
      'skip': '$skip',
    };
    if (query.trim().isNotEmpty) params['q'] = query.trim();
    if (type.isNotEmpty) params['type'] = type;

    final uri = Uri.https(_host, _apiPath, params);
    final res = await http
        .get(uri, headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 15));

    if (res.statusCode != 200) {
      throw Exception('Server error ${res.statusCode}');
    }

    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final data = (body['data'] as List?) ?? [];
    final items = data
        .whereType<Map<String, dynamic>>()
        .map(Artwork.fromJson)
        .where((a) => a.imageUrl.isNotEmpty) // buang data tanpa gambar
        .toList();
    return ArtPage(items, data.length, data.length == limit);
  }

  /// Membaca data dummy dari berkas JSON lokal (cadangan).
  Future<List<Artwork>> _loadDummy() async {
    final raw = await rootBundle.loadString(_dummyPath);
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final data = (json['data'] as List?) ?? [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(Artwork.fromJson)
        .toList();
  }

  /// Menyaring daftar karya secara lokal berdasarkan kata kunci dan jenis.
  static List<Artwork> filter(
    List<Artwork> all, {
    String query = '',
    String type = '',
  }) {
    final q = query.trim().toLowerCase();
    return all.where((a) {
      if (type.isNotEmpty && a.type != type) return false;
      if (q.isEmpty) return true;
      final haystack =
          '${a.title} ${a.artist} ${a.technique} ${a.culture} ${a.description}'
              .toLowerCase();
      return haystack.contains(q);
    }).toList();
  }
}