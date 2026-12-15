import 'dart:io';

import '../config/material.dart';

import '../config/app_colors.dart';
import '../config/app_text_styles.dart';

/// Shows a bundled asset or a photo taken on the phone (a file path).
class AppImage extends StatelessWidget {
  const AppImage(this.path,
      {super.key, this.fit = BoxFit.cover, this.width, this.height, this.alignment = Alignment.center});

  final String path;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Alignment alignment;

  static bool isAsset(String path) => path.startsWith('assets/');

  @override
  Widget build(BuildContext context) {
    if (isAsset(path)) {
      return Image.asset(path, fit: fit, width: width, height: height, alignment: alignment);
    }
    // photos stored on the server come back as signed links
    if (path.startsWith('http')) {
      return Image.network(path, fit: fit, width: width, height: height, alignment: alignment, errorBuilder: _broken);
    }
    return Image.file(File(path), fit: fit, width: width, height: height, alignment: alignment, errorBuilder: _broken);
  }

  Widget _broken(BuildContext context, Object error, StackTrace? stack) => Container(
        width: width,
        height: height,
        color: AppColors.field,
        child: const Icon(Icons.broken_image_outlined, color: AppColors.muted),
      );
}

/// Photo or initials avatar with an optional green online dot.
class Avatar extends StatelessWidget {
  const Avatar({super.key, this.image, this.name = '', this.size = 56, this.circle = false, this.online = false});

  final String? image;
  final String name;
  final double size;
  final bool circle;
  final bool online;

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final radius = circle ? size / 2 : size * 0.26;
    final box = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: size,
        height: size,
        child: image != null
            ? AppImage(image!)
            : DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF1E7BFF), Color(0xFF0057CC)]),
                ),
                child: Center(
                  child: Text(_initials,
                      style: AppTextStyles.h2
                          .copyWith(color: Colors.white, fontSize: size * 0.36, fontWeight: FontWeight.w600)),
                ),
              ),
      ),
    );
    if (!online) return box;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        box,
        Positioned(
          right: -2,
          bottom: -2,
          child: Container(
            width: size * 0.22,
            height: size * 0.22,
            decoration: BoxDecoration(
              color: AppColors.sparkGreen,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.5),
            ),
          ),
        ),
      ],
    );
  }
}

/// Rounded photo with an optional caption below ("Before", "After").
class PhotoTile extends StatelessWidget {
  const PhotoTile({super.key, required this.image, this.caption, this.height = 104, this.onTap, this.onRemove});

  final String image;
  final String? caption;
  final double height;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: AppImage(image, height: height, width: double.infinity),
              ),
              if (onRemove != null)
                Positioned(
                  top: 6,
                  right: 6,
                  child: InkWell(
                    onTap: onRemove,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.55), shape: BoxShape.circle),
                      child: const Icon(Icons.close_rounded, size: 16, color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (caption != null) ...[
          const SizedBox(height: 6),
          Text(caption!, style: AppTextStyles.caption.copyWith(color: AppColors.slate)),
        ],
      ],
    );
  }
}

/// Dashed-looking "Add" tile next to photos.
class AddPhotoTile extends StatelessWidget {
  const AddPhotoTile(
      {super.key, required this.onTap, this.height = 104, this.label = 'Add', this.icon = Icons.add_a_photo_outlined});

  final VoidCallback onTap;
  final double height;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.field,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFC9D3E0), width: 1.4),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppColors.blue, size: 24),
              const SizedBox(height: 4),
              Text(label, style: AppTextStyles.small.copyWith(color: AppColors.blue, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Grid of photos with an add tile at the end. Three per row.
class PhotoGrid extends StatelessWidget {
  const PhotoGrid(
      {super.key,
      required this.images,
      required this.onAdd,
      this.onRemove,
      this.max = 6,
      this.height = 104,
      this.columns = 3});

  final List<String> images;
  final VoidCallback onAdd;
  final ValueChanged<int>? onRemove;
  final int max;
  final double height;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final tiles = <Widget>[
      for (var i = 0; i < images.length; i++)
        PhotoTile(image: images[i], height: height, onRemove: onRemove == null ? null : () => onRemove!(i)),
      if (images.length < max) AddPhotoTile(onTap: onAdd, height: height),
    ];
    return LayoutBuilder(builder: (context, c) {
      final w = (c.maxWidth - 12 * (columns - 1)) / columns;
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [for (final t in tiles) SizedBox(width: w, child: t)],
      );
    });
  }
}

/// Wide photo with a dark chip on it ("AI analysed 1 photo", "Customer photo").
class PhotoBanner extends StatelessWidget {
  const PhotoBanner(
      {super.key, required this.image, this.chip, this.chipIcon = Icons.auto_awesome, this.height = 120, this.onTap});

  final String image;
  final String? chip;
  final IconData chipIcon;
  final double height;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AppImage(image),
              if (chip != null)
                Positioned(
                  left: 12,
                  bottom: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                        color: AppColors.navy.withValues(alpha: 0.72), borderRadius: BorderRadius.circular(20)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(chipIcon, size: 14, color: Colors.white),
                        const SizedBox(width: 6),
                        Text(chip!,
                            style: AppTextStyles.caption
                                .copyWith(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 13)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

enum MapMode { pin, route, radius, dot }

/// Simple block map from the Figma frames (no real map SDK yet).
/// [mode] decides what is drawn on top: a green pin, a route from the pro
/// to the home, a coverage circle or a single blue dot.
class MapPreview extends StatelessWidget {
  const MapPreview(
      {super.key,
      this.mode = MapMode.pin,
      this.chip,
      this.chipIcon = Icons.location_on_outlined,
      this.height = 180,
      this.radiusFactor = 0.5});

  final MapMode mode;
  final String? chip;
  final IconData chipIcon;
  final double height;
  final double radiusFactor;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: SizedBox(
        height: height,
        child: LayoutBuilder(builder: (context, c) {
          final w = c.maxWidth;
          return Stack(
            children: [
              Positioned.fill(child: Container(color: Colors.white)),
              ..._blocks(w, height),
              if (mode == MapMode.radius) _radius(w),
              if (mode == MapMode.route) ..._route(w),
              if (mode == MapMode.pin)
                Positioned(
                    left: w * 0.5 - 26,
                    top: height * 0.5 - 26,
                    child: _pin(Icons.location_on_outlined, AppColors.green)),
              if (mode == MapMode.dot) Positioned(left: w * 0.5 - 10, top: 8, child: _dot()),
              if (chip != null)
                Positioned(
                  left: 14,
                  top: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration:
                        BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: const [
                      BoxShadow(color: Color(0x1A011C3C), blurRadius: 10, offset: Offset(0, 3)),
                    ]),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(chipIcon, size: 16, color: AppColors.blue),
                        const SizedBox(width: 6),
                        Text(chip!,
                            style: AppTextStyles.caption
                                .copyWith(color: AppColors.navy, fontWeight: FontWeight.w600, fontSize: 13)),
                      ],
                    ),
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }

  List<Widget> _blocks(double w, double h) {
    const gap = 14.0;
    final cols = [0.0, w * 0.26, w * 0.62, w];
    final rows = [0.0, h * 0.3, h * 0.68, h];
    final out = <Widget>[];
    for (var r = 0; r < 3; r++) {
      for (var col = 0; col < 3; col++) {
        final green = mode != MapMode.pin && ((r == 0 && col == 1) || (r == 1 && col == 2));
        out.add(Positioned(
          left: cols[col] + (col == 0 ? 0 : gap / 2),
          top: rows[r] + (r == 0 ? 0 : gap / 2),
          width: cols[col + 1] - cols[col] - (col == 0 || col == 2 ? gap / 2 : gap),
          height: rows[r + 1] - rows[r] - (r == 0 || r == 2 ? gap / 2 : gap),
          child: Container(
            decoration: BoxDecoration(
              color: green ? const Color(0xFFD5EADF) : const Color(0xFFDDE9F8),
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ));
      }
    }
    return out;
  }

  Widget _radius(double w) {
    final r = height * radiusFactor * 0.9;
    return Positioned(
      left: w * 0.5 - r,
      top: height * 0.5 - r,
      child: Container(
        width: r * 2,
        height: r * 2,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.blue.withValues(alpha: 0.16),
          border: Border.all(color: AppColors.blue.withValues(alpha: 0.7), width: 1.5),
        ),
        alignment: Alignment.center,
        child: _dot(),
      ),
    );
  }

  List<Widget> _route(double w) {
    final start = Offset(w * 0.25, height * 0.35);
    final end = Offset(w * 0.68, height * 0.72);
    return [
      Positioned(
          left: start.dx,
          top: start.dy - 2,
          width: end.dx - start.dx,
          height: 4,
          child: Container(color: AppColors.blue)),
      Positioned(
          left: end.dx - 2,
          top: start.dy,
          width: 4,
          height: end.dy - start.dy,
          child: Container(color: AppColors.blue)),
      Positioned(left: start.dx - 22, top: start.dy - 22, child: _pin(Icons.build_outlined, AppColors.blue, 44)),
      Positioned(left: end.dx - 22, top: end.dy - 22, child: _pin(Icons.home_outlined, AppColors.green, 44)),
    ];
  }

  Widget _pin(IconData icon, Color color, [double size = 52]) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Icon(icon, color: Colors.white, size: size * 0.45),
    );
  }

  Widget _dot() {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: AppColors.blue,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const [BoxShadow(color: Color(0x33006DFC), blurRadius: 8)],
      ),
    );
  }
}
