import 'package:espace_famille/widgets/widget_service.dart';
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
        child: imageUrl == '' ? _brokenImage() : _renderImage());
  }

  Widget _renderImage() {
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

class ClickableImageDisplay extends ImageDisplay {
  const ClickableImageDisplay({super.key, required super.imageUrl, super.size});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: () {
          if (super.imageUrl != '') {
            _displayImageSizeLarge(context, super.imageUrl);
          } else {
            _uploadImage(context);
          }
        },
        child: super.build(context));
  }

  void _displayImageSizeLarge(BuildContext context, String image) {
    showDialog(
        context: context,
        builder: (context) {
          return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: super._renderImage());
        });
  }

  void _uploadImage(BuildContext context) {
    showDialog(
        context: context,
        builder: (context) {
          return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: null);
        });
  }
}
