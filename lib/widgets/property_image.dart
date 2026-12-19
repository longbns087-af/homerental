import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class PropertyImage extends StatelessWidget {
  const PropertyImage({
    super.key,
    required this.imageUrl,
    this.title = '',
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  final String imageUrl;
  final String title;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final image = Image.network(
      imageUrl,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          color: AppColors.surfaceMuted,
          alignment: Alignment.center,
          child: const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: AppColors.accent,
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final isCompact =
                constraints.maxHeight < 100 || constraints.maxWidth < 100;
            return Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0F172A),
                    Color(0xFF1E3A5F),
                    Color(0xFF0D9488),
                  ],
                ),
              ),
              padding: EdgeInsets.all(isCompact ? 6 : 16),
              alignment: Alignment.center,
              child: isCompact
                  ? const Icon(
                      Icons.home_work_rounded,
                      color: Colors.white70,
                      size: 22,
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.home_work_rounded,
                          color: Colors.white70,
                          size: 36,
                        ),
                        if (title.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
            );
          },
        );
      },
    );

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: image,
      );
    }
    return image;
  }
}

class ImageGalleryLightbox extends StatefulWidget {
  const ImageGalleryLightbox({
    super.key,
    required this.imageUrls,
    required this.initialIndex,
    required this.propertyTitle,
  });

  final List<String> imageUrls;
  final int initialIndex;
  final String propertyTitle;

  @override
  State<ImageGalleryLightbox> createState() => _ImageGalleryLightboxState();
}

class _ImageGalleryLightboxState extends State<ImageGalleryLightbox> {
  late final PageController _controller;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _controller = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          '${_currentIndex + 1} / ${widget.imageUrls.length} · ${widget.propertyTitle}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.imageUrls.length,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        itemBuilder: (context, index) {
          return InteractiveViewer(
            minScale: 1.0,
            maxScale: 4.0,
            child: Center(
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: PropertyImage(
                  imageUrl: widget.imageUrls[index],
                  title: widget.propertyTitle,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
