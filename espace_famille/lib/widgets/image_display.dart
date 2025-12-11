import 'package:espace_famille/widgets/widget_service.dart';
import 'package:flutter/material.dart';

class ImageDisplay extends StatelessWidget {
  final String imageUrl;
  final double size;
  final bool ovalShaped;
  final bool withBorder;

  const ImageDisplay({
    super.key,
    required this.imageUrl,
    this.size = 80, // default size
    this.ovalShaped = false,
    this.withBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget child = _basicImage();

    if (ovalShaped) {
      child = ClipOval(child: child);
    }

    if (withBorder) {
      child = _imageWithBorder(child: child);
    }

    return child;
  }

  Widget _basicImage() {
    return ClipRRect(borderRadius: BorderRadius.circular(8), child: _buildImageDisplay());
  }

  Widget _imageWithBorder({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.7)),
      ),
      child: child,
    );
  }

  Widget _buildImageDisplay() {
    return SizedBox(width: size, height: size, child: imageUrl == '' ? _brokenImage() : renderImage());
  }

  Widget renderImage() {
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return _brokenImage();
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Center(
          child: WidgetService().loadingCircle(color: Colors.redAccent, size: size),
        );
      },
    );
  }

  Widget _brokenImage() {
    return Container(
      color: Colors.grey[200],
      child: Icon(Icons.broken_image, size: size * 0.5, color: Colors.grey[400]),
    );
  }
}
