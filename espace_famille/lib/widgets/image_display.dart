import 'dart:io';

import 'package:espace_famille/widgets/image_uploader.dart';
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
  final Future<void> Function(File image)? onImageSave;

  const ClickableImageDisplay(
      {super.key, required super.imageUrl, super.size, this.onImageSave});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: () {
          if (super.imageUrl != '') {
            _displayImageSizeLarge(context, super.imageUrl);
          } else {
            _uploadImage(context, onImageSave);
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

  void _uploadImage(
      BuildContext context, Future<void> Function(File image)? onImageSave) {
    ImageUploader.uploadedImage = null;
    File? selectedImage;

    showDialog(
        context: context,
        builder: (context) {
          return StatefulBuilder(builder: (context, setState) {
            return Dialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Ajouter un souvenir',
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 12),
                      if (ImageUploader.uploadedImage == null) ...[
                        const Text(
                          'Téléversez une image pour la partager avec toute la famille.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            OutlinedButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('Annuler')),
                            ElevatedButton(
                                onPressed: () async {
                                  final file = await ImageUploader.getImage();
                                  if (file != null) {
                                    selectedImage = file;
                                    ImageUploader.uploadedImage =
                                        Image.file(file, fit: BoxFit.cover);
                                    setState(() {});
                                  }
                                },
                                child: const Text('Téléverser')),
                          ],
                        )
                      ] else ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: AspectRatio(
                            aspectRatio: 1,
                            child: FittedBox(
                              fit: BoxFit.cover,
                              child: SizedBox(
                                width: 200,
                                height: 200,
                                child: ImageUploader.uploadedImage,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            OutlinedButton(
                              onPressed: () {
                                ImageUploader.removeImage(setState);
                                selectedImage = null;
                              },
                              child: const Text('Supprimer l\'image'),
                            ),
                            ElevatedButton(
                              onPressed: selectedImage != null &&
                                      onImageSave != null
                                  ? () async {
                                      await onImageSave(selectedImage!);
                                      Navigator.of(context).pop();
                                    }
                                  : null,
                              child: const Text('Enregistrer'),
                            )
                          ],
                        )
                      ]
                    ],
                  ),
                ));
          });
        });
  }
}
