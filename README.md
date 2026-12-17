# Museum Explorer 🎨

**Museum Explorer** adalah aplikasi mobile berbasis Flutter dan Dart yang memungkinkan pengguna menjelajahi berbagai koleksi karya seni dari **Cleveland Museum of Art (CMA)**. Aplikasi ini menggunakan Cleveland Museum of Art Open Access API untuk mengambil data karya seni, termasuk gambar, informasi seniman, kategori, tahun pembuatan, teknik, dan deskripsi karya.

Project ini dikembangkan sebagai bagian dari **Ujian Akhir Semester (UAS) mata kuliah Pemrograman Mobile**, dengan melanjutkan dan mengembangkan aplikasi yang telah dibuat pada tahap Ujian Tengah Semester (UTS).

## ✨ Fitur Aplikasi

### 1. Beranda (Home)
- Menampilkan ringkasan koleksi karya seni.
- Menampilkan karya populer dan karya terbaru.
- Menyediakan kolom pencarian.
- Menampilkan ikon kategori karya seni.
- Mengarahkan pengguna ke halaman Jelajah berdasarkan kategori atau kata kunci yang dipilih.

### 2. Jelajah (Explore)
- Menampilkan koleksi karya seni dalam bentuk grid.
- Pencarian berdasarkan nama seniman, objek, atau tema.
- Filter kategori karya seni, seperti lukisan, patung, gambar, tekstil, dan cetak.
- Infinite scroll untuk memuat karya secara bertahap.
- Pull-to-refresh untuk memperbarui data.
- Menampilkan indikator loading, pesan error, dan kondisi data kosong.

### 3. Detail Karya Seni
- Menampilkan gambar karya dalam ukuran besar.
- Menampilkan judul dan nama seniman.
- Menampilkan informasi jenis karya, departemen, budaya, tahun, teknik, kredit, dan deskripsi.
- Menyediakan akses zoom gambar hingga 5 kali.
- Nama seniman dapat diketuk untuk membuka halaman Seniman.

### 4. Halaman Seniman (Artist)
- Menampilkan kumpulan karya dari seniman yang dipilih.
- Data diambil melalui Cleveland Museum of Art Open Access API.
- Menggunakan FutureBuilder untuk menangani proses loading, success, dan error.
- Menyediakan tombol Coba Lagi ketika terjadi kesalahan pengambilan data.

### 5. Favorit
- Menyimpan karya seni yang disukai pengguna.
- Menggunakan ikon hati untuk menambah atau menghapus favorit.
- Data favorit tetap tersimpan meskipun aplikasi ditutup.
- Menggunakan shared_preferences untuk penyimpanan ID karya.
- Data karya favorit dipulihkan kembali dari API ketika aplikasi dibuka.

### 6. Mode Offline
- Menyediakan data dummy lokal sebagai alternatif ketika API tidak dapat diakses.
- Menggunakan file JSON dan gambar lokal.
- Membantu aplikasi tetap menampilkan koleksi karya seni tanpa koneksi internet.

## 🛠️ Teknologi yang Digunakan

| Teknologi | Keterangan |
|---|---|
| Flutter | Framework pengembangan aplikasi mobile |
| Dart | Bahasa pemrograman |
| Cleveland Museum of Art Open Access API | Sumber data karya seni |
| HTTP | Mengirim permintaan dan menerima data dari API |
| shared_preferences | Menyimpan data favorit secara lokal |
| JSON | Format penyimpanan dan pertukaran data |
| Material Design 3 | Desain antarmuka aplikasi |
| Visual Studio Code | Code editor |

## 📦 Dependencies

Package yang digunakan dalam project ini:

```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.2.0
  shared_preferences: ^2.2.0
```

## 🌐 API yang Digunakan

Aplikasi menggunakan **Cleveland Museum of Art Open Access API** sebagai sumber data utama.

API:
https://openaccess-api.clevelandart.org/api/artworks/

Beberapa parameter yang digunakan:

| Parameter | Fungsi |
|---|---|
| has_image | Mengambil karya yang memiliki gambar |
| limit | Menentukan jumlah data yang diambil |
| skip | Mengatur pemuatan data bertahap |
| q | Pencarian berdasarkan kata kunci |
| type | Filter berdasarkan jenis karya |

API ini dapat digunakan secara gratis dan tidak memerlukan API Key.

## 📁 Struktur Project

```text
Museum/
│
├── assets/
│   ├── data/
│   │   └── artworks.json
│   │
│   └── images/
│
├── lib/
│   ├── data/
│   │   ├── art_repository.dart
│   │   └── favorite_store.dart
│   │
│   ├── pages/
│   │   ├── main_shell.dart
│   │   ├── home_page.dart
│   │   ├── explore_page.dart
│   │   ├── favorites_page.dart
│   │   ├── detail_page.dart
│   │   └── artist_page.dart
│   │
│   └── main.dart
│
├── pubspec.yaml
└── README.md
```

## 🚀 Cara Menjalankan Project

Pastikan perangkat sudah memiliki:
- Flutter SDK
- Dart SDK
- Visual Studio Code
- Ekstensi Flutter dan Dart
- Android Emulator atau perangkat Android fisik

### 1. Clone Repository

```bash
git clone https://github.com/SarafinaSaquita/Museum.git
```

### 2. Masuk ke Folder Project

```bash
cd Museum
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Periksa Perangkat

```bash
flutter devices
```

### 5. Jalankan Aplikasi

```bash
flutter run
```

## 🎨 Desain Antarmuka

Museum Explorer menggunakan tema gelap dengan aksen warna emas untuk memberikan kesan elegan seperti suasana galeri museum.

Konsep warna:
- Background: `#1A1613`
- Header: `#241E1A`
- Card dan Search: `#2A2522`
- Accent Gold: `#E0B25C`
- Favorite Active: `#FF5252`

Antarmuka menggunakan Material Design 3 dengan font Roboto dan komponen berdesain sudut membulat.

## 👩‍💻 Pengembang

**Sarafina Saquita**

- NIM: 240605110145
- Kelas: A
- Program Studi: Teknik Informatika
- Fakultas Sains dan Teknologi
- Universitas Islam Negeri Maulana Malik Ibrahim Malang

**Mata Kuliah:** Pemrograman Mobile  
**Tugas:** Ujian Akhir Semester (UAS)  
**Tahun:** 2026

## 📚 Referensi

- [Cleveland Museum of Art Open Access API](https://openaccess-api.clevelandart.org/)
- [Flutter Documentation](https://docs.flutter.dev/)
- [Dart Documentation](https://dart.dev/guides)
- [HTTP Package](https://pub.dev/packages/http)
- [Shared Preferences Package](https://pub.dev/packages/shared_preferences)

---

**Museum Explorer — Explore Art, Discover Stories.**