import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Menampilkan gambar karya. Path yang diawali "http" dimuat dari internet
/// (data API), selain itu dimuat dari asset lokal (data dummy cadangan).
class ArtImage extends StatelessWidget {
  final String url;
  final BoxFit fit;
  const ArtImage({super.key, required this.url, this.fit = BoxFit.cover});

  // Header agar server gambar menerima permintaan dari aplikasi mobile.
  static const Map<String, String> _headers = {
    'User-Agent': 'Mozilla/5.0 (Linux; Android 13; Pixel 7) AppleWebKit/537.36 '
        '(KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
  };

  Widget _error(BuildContext context, Object error, StackTrace? stack) {
    return Container(
      color: AppColors.surface,
      child: const Center(
        child: Icon(Icons.broken_image_outlined,
            color: AppColors.textFaint, size: 36),
      ),
    );
  }

  Widget _loading(BuildContext context, Widget child, ImageChunkEvent? p) {
    if (p == null) return child;
    final v = p.expectedTotalBytes != null
        ? p.cumulativeBytesLoaded / p.expectedTotalBytes!
        : null;
    return Container(
      color: AppColors.surface,
      child: Center(
        child: SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(strokeWidth: 2, value: v),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (url.startsWith('http')) {
      return Image.network(
        url,
        fit: fit,
        headers: kIsWeb ? null : _headers,
        webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
        loadingBuilder: _loading,
        errorBuilder: _error,
      );
    }
    return Image.asset(url, fit: fit, errorBuilder: _error);
  }
}
