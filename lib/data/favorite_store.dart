import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Penyimpan daftar ID karya favorit.
///
/// Daftar disimpan permanen dengan shared_preferences sehingga tetap ada
/// setelah aplikasi ditutup. Memakai ValueNotifier agar semua halaman
/// otomatis diperbarui saat berubah.
class FavoriteStore {
  FavoriteStore._();
  static final FavoriteStore instance = FavoriteStore._();

  static const String _key = 'favorite_ids';

  final ValueNotifier<Set<int>> ids = ValueNotifier<Set<int>>({});

  /// Memuat favorit tersimpan. Panggil sekali di main() sebelum runApp().
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(_key) ?? const <String>[];
      ids.value = saved.map(int.tryParse).whereType<int>().toSet();
    } catch (_) {
      // Bila gagal membaca, mulai dengan daftar kosong.
    }
  }

  bool isFavorite(int id) => ids.value.contains(id);

  /// Menambah ke favorit jika belum ada, menghapus jika sudah ada,
  /// lalu menyimpannya secara permanen.
  void toggle(int id) {
    final next = Set<int>.from(ids.value);
    if (!next.remove(id)) next.add(id);
    ids.value = next;
    _save(next);
  }

  Future<void> _save(Set<int> value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_key, value.map((e) => '$e').toList());
    } catch (_) {
      // Gagal menyimpan tidak boleh membuat aplikasi berhenti.
    }
  }
}