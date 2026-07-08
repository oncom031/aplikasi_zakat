import 'package:flutter/material.dart';

class ZakatBackground extends StatelessWidget {
  final Widget child;

  const ZakatBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final ColorFilter darkWatermarkFilter = ColorFilter.matrix(<double>[
       0.0,    0.0,    0.0, 0.0, 255.0, // Red
       0.0,    0.0,    0.0, 0.0, 255.0, // Green
       0.0,    0.0,    0.0, 0.0, 255.0, // Blue
      -0.333, -0.333, -0.333, 0.0, 255.0, // Alpha (membuat latar putih transparan, garis abu-abu menjadi putih)
    ]);

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        image: DecorationImage(
          image: const AssetImage('assets/images/zakat_pattern_bg.png'),
          fit: BoxFit.cover,
          opacity: isDark ? 0.08 : 0.20, // 8% di mode gelap sudah terlihat sangat jelas dan elegan
          colorFilter: isDark
              ? darkWatermarkFilter
              : ColorFilter.mode(
                  Theme.of(context).scaffoldBackgroundColor,
                  BlendMode.multiply,
                ),
          onError: (exception, stackTrace) {
            // Tangani error dengan diam (silently fallback)
          },
        ),
      ),
      child: child,
    );
  }
}
