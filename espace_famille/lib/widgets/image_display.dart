import 'dart:io';

import 'package:espace_famille/widgets/widget_service.dart';
import 'package:flutter/material.dart';

class ImageDisplay extends StatelessWidget {
  final String? imageUrl;
  final File? imageFromStorage;
  final String? imageFromProject;
  final double size;
  final bool ovalShaped;
  final bool withBorder;

  const ImageDisplay({
    super.key,
    this.imageUrl,
    this.imageFromStorage,
    this.imageFromProject,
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
    Image? imageToRender;
    loadingbuilder(child, loadingProgress) {
      if (loadingProgress == null) return child;
      return Center(
        child: WidgetService().loadingCircle(color: Colors.redAccent, size: size),
      );
    }

    if (imageUrl != null) {
      imageToRender = Image.network(
        imageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _brokenImage(),
        loadingBuilder: (_, child, loadingProgress) => loadingbuilder(child, loadingProgress),
      );
    }

    if (imageFromStorage != null) {
      imageToRender = Image.file(imageFromStorage!, fit: BoxFit.cover, errorBuilder: (_, _, _) => _brokenImage());
    }

    if (imageFromProject != null) {
      imageToRender = Image.asset(imageFromProject!, fit: BoxFit.contain, errorBuilder: (_, _, _) => _brokenImage());
    }

    if (imageToRender == null) {
      return _brokenImage();
    }

    return imageToRender;
  }

  Widget _brokenImage() {
    return Container(
      color: Colors.grey[200],
      child: Icon(Icons.broken_image, size: size * 0.5, color: Colors.grey[400]),
    );
  }
}
