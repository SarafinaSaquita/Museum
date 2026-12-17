# Museum Explorer (UTS - tahap API)

Aplikasi galeri seni berbasis **Flutter dan Dart**. Pada tahap ini data
diambil dari **API** (Cleveland Museum of Art Open Access API:
`https://openaccess-api.clevelandart.org/api/artworks/`, tanpa API key).
Jika internet tidak tersedia, aplikasi otomatis memakai **data dummy lokal**
(`assets/data/artworks.json`) beserta gambar lokal sebagai cadangan.

## Tema dan Tujuan
Tema: galeri museum seni. Tujuan: menampilkan data karya secara terstruktur,
menerapkan layout, widget, navigasi, serta pengambilan data dari API.

## Daftar Halaman
| No | Halaman | Berkas | Fungsi |
|----|---------|--------|--------|
| 1 | Beranda | `lib/pages/home_page.dart` | Sapaan, pencarian, kategori, karya populer, karya terbaru, penanda sumber data. |
| 2 | Jelajah | `lib/pages/explore_page.dart` | Pencarian dan filter kategori (permintaan ke API), grid responsif. |
| 3 | Favorit | `lib/pages/favorites_page.dart` | Daftar karya favorit. |
| 4 | Detail | `lib/pages/detail_page.dart` | Gambar besar dan informasi lengkap. |
| 5 | Zoom | `lib/pages/detail_page.dart` (`ZoomPage`) | Gambar layar penuh, zoom 1x-5x. |

Navigasi: `BottomNavigationBar` dan `Navigator.push`.

## Alur Data
1. `ArtRepository.loadAll()` mengirim 5 permintaan paralel (satu per kategori,
   12 karya per kategori) ke API dengan parameter `has_image=1`.
2. JSON dipetakan menjadi objek `Artwork` lewat `Artwork.fromJson`.
3. Jika gagal (offline/server error), data dummy lokal dimuat sebagai cadangan.
4. Pencarian dan filter di halaman Jelajah dikirim ke API (`q`, `type`);
   bila gagal, disaring dari data yang sudah dimuat.

## Struktur Folder
```
assets/data/artworks.json   # data dummy cadangan
assets/images/              # gambar lokal untuk data dummy
lib/theme/                  # warna dan tema
lib/models/                 # Artwork, ArtCategory
lib/data/                   # ArtRepository (API + cadangan), FavoriteStore
lib/pages/                  # halaman aplikasi
lib/widgets/                # widget yang dipakai ulang
```

## Cara Menjalankan
```
flutter create --project-name museum_explorer_uts_api .
flutter pub get
flutter devices
flutter run
```
Pilih perangkat Android di VS Code (bukan Chrome), lalu tekan F5.
Untuk build APK release, tambahkan izin internet pada
`android/app/src/main/AndroidManifest.xml`:
`<uses-permission android:name="android.permission.INTERNET"/>`
