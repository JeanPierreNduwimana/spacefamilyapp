import 'dart:io';
import 'package:espace_famille/widgets/image_uploader.dart';
import 'package:espace_famille/widgets/widget_service.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';

class ImageDisplay extends StatelessWidget {
  final String imageUrl;
  final double size;
  final bool ovalShaped;

  const ImageDisplay(
      {super.key,
      required this.imageUrl,
      this.size = 80, // default size
      this.ovalShaped = false});

  @override
  Widget build(BuildContext context) {
    return ovalShaped
        ? ClipOval(child: _buildImageDisplay())
        : _buildImageDisplay();
  }

  Widget _buildImageDisplay() {
    return SizedBox(
        width: size,
        height: size,
        child: imageUrl == '' ? _brokenImage() : renderImage());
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
          child: WidgetService()
              .loadingCircle(color: Colors.redAccent, size: size),
        );
      },
    );
  }

  Widget _brokenImage() {
    return Container(
      color: Colors.grey[200],
      child: Icon(
        Icons.broken_image,
        size: size * 0.5,
        color: Colors.grey[400],
      ),
    );
  }
}
