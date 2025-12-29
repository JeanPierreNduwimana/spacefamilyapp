import 'dart:io';
import 'package:espace_famille/widgets/buttons.dart';
import 'package:espace_famille/widgets/buttons_busy_gate.dart';
import 'package:espace_famille/widgets/message_display.dart';
import 'package:espace_famille/widgets/widget_service.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';

import 'image_display.dart';
import 'image_uploader.dart';

class ClickableImageDisplay extends ImageDisplay {
  final Future<void> Function(File image)? onImageSave;
  final void Function()? onTap;
  final bool connectionState;

  const ClickableImageDisplay({
    super.key,
    super.imageUrl,
    super.imageFromStorage,
    required this.connectionState,
    super.size,
    super.ovalShaped,
    super.withBorder,
    this.onImageSave,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap:
          onTap ??
          () async {
            if (imageFromStorage != null) {
              _displayImageSizeLarge(context);
            }

            if (connectionState) {
              // As we have network, we check the image before rendering.
              _displayImageSizeLargeVerifyBefore(context);
            } else {
              // As we don't have network, we render the image directly,
              // Minor errors may happen, as the user is offline.
              // Ex: Trying to render an image no longer on server or unavailable
              _displayImageSizeLarge(context);
            }
          },
      child: super.build(context),
    );
  }

  void _displayImageSizeLarge(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: super.renderImage(),
        );
      },
    );
  }

  void _displayImageSizeLargeVerifyBefore(BuildContext context) async {
    final imageUrl = super.imageUrl;

    // Case without image : redirect to upload
    if (imageUrl == null && super.imageFromStorage == null && onImageSave != null) {
      _uploadImageDialog(context, onImageSave!);
      return;
    }

    // show loading dialog during image verification
    final messageDialogContext = await MessageDisplay.showDialogMessage(context, 'Vérification de l’image…');

    bool isValid = false;
    isValid = await _isImageValid(imageUrl!);

    // closing the loading dialog
    if (messageDialogContext != null) {
      Navigator.of(messageDialogContext).pop();
    }

    // displaying the appropriate dialog depending on the result
    if (isValid) {
      _displayImageSizeLarge(context);
    } else if (onImageSave != null) {
      final getResult = await MessageDisplay.showYesOrNoDialog(
        context,
        'There was an error with this image \n Would you like to replace it?',
      );

      final result = getResult ?? false;

      if (result) {
        _uploadImageDialog(context, onImageSave!);
      }
    } else {
      MessageDisplay.showDialogMessage(context, 'Failed to display the image');
    }
  }

  void _uploadImageDialog(BuildContext context, Future<void> Function(File image) onImageSave) {
    ImageUploader.uploadedImage = null;
    bool uploading = false;
    File? selectedImage;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            ButtonsBusyGate gate = ButtonsBusyGate();
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Ajouter une image',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 12),
                    if (ImageUploader.uploadedImage == null) ...[
                      const Text('Téléversez une image pour pour mieux illustrer aux autres', textAlign: TextAlign.center),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          MainButton(
                            busyGate: gate,
                            onPressed: () async => Navigator.of(context).pop(),
                            buttonLabel: 'Annuler',
                            foregroundColor: Colors.redAccent,
                            mainButton: false,
                            bordered: true,
                          ),
                          /*
                          OutlinedButton(
                            style: ElevatedButton.styleFrom(
                              foregroundColor: Colors.redAccent,
                              backgroundColor: Colors.white,
                              side: BorderSide(color: Colors.redAccent),
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Annuler'),
                          ), */
                          MainButton(
                            busyGate: gate,
                            buttonLabel: 'Téléverser',
                            onPressed: () async {
                              final file = await ImageUploader.getImage();
                              if (file != null) {
                                selectedImage = file;
                                ImageUploader.uploadedImage = Image.file(file, fit: BoxFit.cover);
                                setState(() {});
                              }
                            },
                          ),
                          /*ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              foregroundColor: Colors.white,
                              backgroundColor: Colors.redAccent,
                            ),
                            onPressed: () async {
                              final file = await ImageUploader.getImage();
                              if (file != null) {
                                selectedImage = file;
                                ImageUploader.uploadedImage = Image.file(file, fit: BoxFit.cover);
                                setState(() {});
                              }
                            },
                            child: const Text('Téléverser'),
                          ), */
                        ],
                      ),
                    ] else ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: FittedBox(
                            fit: BoxFit.cover,
                            child: SizedBox(width: 200, height: 200, child: ImageUploader.uploadedImage),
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
                              backgroundColor: uploading ? Colors.grey : Colors.redAccent,
                            ),
                            onPressed: () => uploading ? null : Navigator.of(context).pop(),
                            icon: const Icon(Icons.close, size: 18),
                          ),
                          IconButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: uploading ? Colors.grey : Colors.redAccent,
                            ),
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
                              foregroundColor: Colors.white,
                            ),
                            onPressed: selectedImage != null
                                ? () async {
                                    setState(() {
                                      uploading = true;
                                    });
                                    await onImageSave(selectedImage!);
                                    Navigator.of(context).pop();
                                  }
                                : null,
                            child: uploading ? WidgetService().loadingCircle(size: 20) : Text('Enregistrer'),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<bool> _isImageValid(String url) async {
    try {
      await FirebaseStorage.instance.refFromURL(url).getDownloadURL();
      return true; // Le fichier existe
    } catch (_) {
      return false; // Fichier introuvable ou erreur
    }
  }
}
