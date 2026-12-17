import 'category.dart';

/// Model satu karya seni.
///
/// Struktur JSON sengaja dibuat sama dengan respons Cleveland Museum of Art
/// Open Access API, sehingga data dummy dapat diganti dengan data API
/// tanpa mengubah model ini.
class Artwork {
  final int id;
  final String title;
  final String date;
  final String artist;
  final String type;
  final String department;
  final String technique;
  final String culture;
  final String description;
  final String creditLine;
  final String imageUrl; // path asset lokal (atau URL jika memakai API)
  final String detailImageUrl;
  final bool featured; // tampil di bagian "Karya Populer"

  const Artwork({
    required this.id,
    required this.title,
    required this.date,
    required this.artist,
    required this.type,
    required this.department,
    required this.technique,
    required this.culture,
    required this.description,
    required this.creditLine,
    required this.imageUrl,
    required this.detailImageUrl,
    required this.featured,
  });

  /// Label jenis dalam bahasa Indonesia, mis. "Painting" -> "Lukisan".
  String get typeLabel => labelForType(type);

  static String _s(dynamic v) => v == null ? '' : v.toString().trim();

  /// Deskripsi dari API bisa berisi tag HTML; dibersihkan agar tampil rapi.
  static String _stripHtml(String s) => s
      .replaceAll(RegExp(r'<[^>]*>'), '')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .trim();

  /// Salinan objek dengan nilai [featured] yang diubah.
  Artwork copyWith({bool? featured}) => Artwork(
        id: id,
        title: title,
        date: date,
        artist: artist,
        type: type,
        department: department,
        technique: technique,
        culture: culture,
        description: description,
        creditLine: creditLine,
        imageUrl: imageUrl,
        detailImageUrl: detailImageUrl,
        featured: featured ?? this.featured,
      );

  factory Artwork.fromJson(Map<String, dynamic> json) {
    // Ambil URL gambar dengan aman (bisa saja struktur tidak lengkap).
    String web = '';
    String print = '';
    final images = json['images'];
    if (images is Map) {
      web = _s((images['web'] as Map?)?['url']);
      print = _s((images['print'] as Map?)?['url']);
    }

    // Nama seniman diambil dari elemen pertama larik "creators".
    String artist = 'Seniman tidak diketahui';
    final creators = json['creators'];
    if (creators is List && creators.isNotEmpty && creators.first is Map) {
      final d = _s((creators.first as Map)['description']);
      if (d.isNotEmpty) artist = d;
    }

    // "culture" berupa larik; digabung menjadi satu teks.
    String culture = '';
    final c = json['culture'];
    if (c is List && c.isNotEmpty) {
      culture = c.map((e) => e.toString()).join(', ');
    }

    return Artwork(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: _s(json['title']).isEmpty ? 'Tanpa judul' : _s(json['title']),
      date: _s(json['creation_date']),
      artist: artist,
      type: _s(json['type']),
      department: _s(json['department']),
      technique: _s(json['technique']),
      culture: culture,
      description: _stripHtml(_s(json['description'])),
      creditLine: _s(json['creditline']),
      imageUrl: web,
      detailImageUrl: print.isNotEmpty ? print : web,
      featured: json['featured'] == true,
    );
  }
}
