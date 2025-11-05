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
        onTap: () async {
          final result = await isImageValid(super.imageUrl);

          if (super.imageUrl != '' && result) {
            _displayImageSizeLarge(context, super.imageUrl);
          } else {
            if (onImageSave != null) {
              _uploadImageDialog(context, onImageSave!);
            }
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

  void _uploadImageDialog(
      BuildContext context, Future<void> Function(File image) onImageSave) {
    ImageUploader.uploadedImage = null;
    bool uploading = false;
    File? selectedImage;

    showDialog(
        context: context,
        barrierDismissible: false,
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
                        'Ajouter une image',
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 12),
                      if (ImageUploader.uploadedImage == null) ...[
                        const Text(
                          'Téléversez une image pour pour mieux illustrer aux autres',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            OutlinedButton(
                                style: ElevatedButton.styleFrom(
                                    foregroundColor: Colors.redAccent,
                                    backgroundColor: Colors.white,
                                    side: BorderSide(color: Colors.redAccent)),
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('Annuler')),
                            ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    backgroundColor: Colors.redAccent),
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
                            IconButton(
                                style: ElevatedButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    backgroundColor: uploading
                                        ? Colors.grey
                                        : Colors.redAccent),
                                onPressed: () => uploading
                                    ? null
                                    : Navigator.of(context).pop(),
                                icon: const Icon(
                                  Icons.close,
                                  size: 18,
                                )),
                            IconButton(
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: uploading
                                      ? Colors.grey
                                      : Colors.redAccent),
                              onPressed: () {
                                if (!uploading) {
                                  ImageUploader.removeImage(setState);
                                  selectedImage = null;
                                }
                              },
                              icon: const Icon(Icons.delete_outlined),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                  fixedSize: Size(120, 6),
                                  backgroundColor: Colors.redAccent,
                                  foregroundColor: Colors.white),
                              onPressed: selectedImage != null
                                  ? () async {
                                      setState(() {
                                        uploading = true;
                                      });
                                      await onImageSave(selectedImage!);
                                      Navigator.of(context).pop();
                                    }
                                  : null,
                              child: uploading
                                  ? WidgetService().loadingCircle(size: 20)
                                  : Text('Enregistrer'),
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

  Future<bool> isImageValid(String path) async {
    try {
      final ref = FirebaseStorage.instance.ref(path);
      await ref.getDownloadURL();
      return true; // Le fichier existe
    } catch (e) {
      return false; // Fichier introuvable ou erreur
    }
  }
}
