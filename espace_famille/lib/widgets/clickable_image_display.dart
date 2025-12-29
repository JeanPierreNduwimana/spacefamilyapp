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
      await _uploadImageDialog(context, onImageSave!);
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
        await _uploadImageDialog(context, onImageSave!);
      }
    } else {
      MessageDisplay.showDialogMessage(context, 'Failed to display the image');
    }
  }

  Future<void> _uploadImageDialog(BuildContext context, Future<void> Function(File image) onImageSave) async {
    ImageUploader.uploadedImage = null;
    bool uploading = false;
    File? selectedImage;
    ButtonsBusyGate gate = ButtonsBusyGate();

    try {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return StatefulBuilder(
            builder: (context, setState) {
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
                      if (ImageUploader.uploadedImage == null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Téléversez une image pour pour mieux illustrer aux autres',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                Expanded(
                                  child: MainButton(
                                    busyGate: gate,
                                    onPressed: () async => Navigator.of(context).pop(),
                                    buttonLabel: 'Annuler',
                                    foregroundColor: Colors.redAccent,
                                    mainButton: false,
                                    bordered: true,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: MainButton(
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
                                ),
                              ],
                            ),
                          ],
                        )
                      else ...[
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
                            SmallButton(
                              busyGate: gate,
                              onPressedAsync: () async {
                                if (uploading) return;
                                Navigator.of(context).pop();
                              },
                              iconData: Icons.close,
                              size: 40,
                              iconSize: 18,
                              backgroundColor: uploading ? Colors.grey : Colors.redAccent,
                            ),
                            SmallButton(
                              busyGate: gate,
                              onPressedAsync: () async {
                                if (uploading) return;
                                ImageUploader.removeImage(setState);
                                selectedImage = null;
                              },
                              iconData: Icons.delete_outlined,
                              size: 40,
                              iconSize: 18,
                              backgroundColor: Colors.white,
                              foregroundColor: uploading ? Colors.grey : Colors.redAccent,
                            ),
                            SizedBox(
                              width: 140,
                              child: MainButton(
                                busyGate: gate,
                                buttonLabel: 'Enregistrer',
                                onPressed: selectedImage != null
                                    ? () async {
                                        setState(() {
                                          uploading = true;
                                        });
                                        await onImageSave(selectedImage!);
                                        Navigator.of(context).pop();
                                      }
                                    : null,
                                backgroundColor: Colors.redAccent,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                icon: uploading ? WidgetService().loadingCircle(color: Colors.white, size: 20) : null,
                                iconAlignment: IconAlignment.end,
                              ),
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
    } finally {
      gate.dispose();
    }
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
