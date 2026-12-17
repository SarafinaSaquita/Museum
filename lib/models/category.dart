import 'package:flutter/material.dart';

/// Kategori karya seni. [type] sama dengan nilai field "type" pada JSON/API.
class ArtCategory {
  final String label;
  final String type;
  final IconData icon;
  const ArtCategory(this.label, this.type, this.icon);
}

const List<ArtCategory> kCategories = [
  ArtCategory('Lukisan', 'Painting', Icons.palette),
  ArtCategory('Patung', 'Sculpture', Icons.account_balance),
  ArtCategory('Gambar', 'Drawing', Icons.draw),
  ArtCategory('Tekstil', 'Textile', Icons.checkroom),
  ArtCategory('Cetak', 'Print', Icons.print),
];

/// Mengubah nilai type (bahasa Inggris) menjadi label bahasa Indonesia.
String labelForType(String type) {
  for (final c in kCategories) {
    if (c.type == type) return c.label;
  }
  return type;
}
