import 'dart:io';

import 'package:espace_famille/generated/l10n.dart';
import 'package:espace_famille/models/context_models.dart';
import 'package:espace_famille/models/posts_models.dart';
import 'package:espace_famille/services/posts_services.dart';
import 'package:espace_famille/services/shared_service.dart';
import 'package:espace_famille/utils/firebase_collections.dart';
import 'package:espace_famille/utils/form_controllers.dart';
import 'package:espace_famille/widgets/buttons.dart';
import 'package:espace_famille/widgets/buttons_busy_gate.dart';
import 'package:espace_famille/widgets/image_display.dart';
import 'package:espace_famille/widgets/image_uploader.dart';
import 'package:espace_famille/widgets/message_display.dart';
import 'package:espace_famille/widgets/widget_service.dart';
import 'package:flutter/material.dart';

class DialogCreateEditPost {
  final ScreenContext screenContext;
  final Post? postToBeEdited;
  final Image? currentImage;
  DialogCreateEditPost({required this.screenContext, this.postToBeEdited, this.currentImage});
  File? _uploadedImageFile;
  bool _removeExistingImage = false;
  final MaterialColor _screenColor = Colors.red;

  void show() {
    final bool isDarkMode = Theme.of(screenContext.context).brightness == Brightness.dark;
    bool isEditing = postToBeEdited != null;
    FormController.controllerPostContent.text = isEditing ? postToBeEdited!.content : '';
    _removeExistingImage = false;
    _uploadedImageFile = null;
    ButtonsBusyGate _gate = ButtonsBusyGate();

    showModalBottomSheet(
      context: screenContext.context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        bool isCreateOrEditButtonLoading = false;

        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return AnimatedPadding(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: SingleChildScrollView(
                child: SafeArea(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: !isDarkMode ? Colors.white : Theme.of(context).colorScheme.surface,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 18, offset: const Offset(0, -4)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: ImageDisplay(imageUrl: screenContext.member.profileImgUrl, ovalShaped: true, size: 46),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isEditing ? 'Mettre à jour le post' : 'Créer un nouveau post',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: _screenColor.shade700,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text('Partagez vos moments du foyer', style: TextStyle(color: _screenColor.shade500)),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: Icon(Icons.close, color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: TextField(
                            controller: FormController.controllerPostContent,
                            cursorColor: _screenColor,
                            keyboardType: TextInputType.multiline,
                            textInputAction: TextInputAction.newline,
                            minLines: 5,
                            maxLines: 10,
                            maxLength: 200,
                            autofocus: true,
                            decoration: InputDecoration(
                              hintText: S.of(context).labelHintWhatsUp,
                              counterStyle: TextStyle(color: _screenColor.shade500),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: _screenColor, width: 1.5),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: MainButton(
                                busyGate: _gate,
                                onPressed: () async {
                                  File? result = await ImageUploader.getImage();
                                  if (result != null) {
                                    setState(() {
                                      _uploadedImageFile = result;
                                    });
                                  }
                                },
                                buttonLabel: S.of(context).buttonUploadImage,
                                icon: const Icon(Icons.upload_outlined),
                                backgroundColor: Colors.grey.shade100,
                                foregroundColor: _screenColor,
                              ),
                            ),
                            const SizedBox(width: 10),
                            if (_uploadedImageFile != null)
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    _uploadedImageFile = null;
                                  });
                                },
                                icon: Icon(Icons.delete_outline, color: Colors.grey.shade500),
                              ),
                          ],
                        ),
                        if (_uploadedImageFile != null || (currentImage != null && !_removeExistingImage))
                          Container(
                            margin: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            clipBehavior: Clip.hardEdge,
                            child: _uploadedImageFile != null
                                ? Image.file(_uploadedImageFile!, height: 220, width: double.infinity, fit: BoxFit.cover)
                                : currentImage,
                          ),
                        if (currentImage != null && !_removeExistingImage && isEditing)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () {
                                setState(() {
                                  _removeExistingImage = true;
                                  _uploadedImageFile = null;
                                });
                              },
                              icon: const Icon(Icons.delete_outline),
                              style: TextButton.styleFrom(foregroundColor: Colors.grey.shade700),
                              label: const Text('Retirer l\'image'),
                            ),
                          ),
                        const SizedBox(height: 6),
                        MainButton(
                          busyGate: _gate,
                          onPressed: isCreateOrEditButtonLoading
                              ? null
                              : () async {
                                  setState(() => isCreateOrEditButtonLoading = true);
                                  await _createEditPostActionButton(
                                    context,
                                    isEditing,
                                    screenContext.household.id,
                                    postToBeEdited,
                                    setState,
                                  );
                                  setState(() => isCreateOrEditButtonLoading = false);
                                },
                          buttonLabel: isEditing ? 'Modifier' : 'Envoyer',
                          icon: isCreateOrEditButtonLoading
                              ? WidgetService().loadingCircle(color: Colors.white, size: 18)
                              : Icon(isEditing ? Icons.edit : Icons.send),
                          foregroundColor: isEditing ? Colors.orange : _screenColor,
                          backgroundColor: isEditing ? Colors.orange.shade50 : _screenColor.shade50,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _createEditPostActionButton(
    BuildContext context,
    bool isEditing,
    String famId,
    Post? postToBeEdited,
    StateSetter setState,
  ) async {
    if (FormController.controllerPostContent.text.trim() == '') {
      MessageDisplay.showDialogMessage(context, S.of(context).labelErrorFieldEmpty);
      return;
    }

    if (isEditing && postToBeEdited == null) {
      return;
    }

    if (isEditing && postToBeEdited != null && _uploadedImageFile == null && !_removeExistingImage) {
      if (postToBeEdited.content == FormController.controllerPostContent.text) {
        Navigator.pop(context);
        return;
      }
    }

    try {
      String? uploadedImageUrl;
      if (_uploadedImageFile != null) {
        uploadedImageUrl =
            await SharedService().uploadImage(FirebaseCollections.storagePostsImagesPath, _uploadedImageFile!) ?? '';
      }
      if (isEditing) {
        await PostsService().updatePost(
          householdId: famId,
          post: postToBeEdited!,
          newContent: FormController.controllerPostContent.text,
          newImageUrl: uploadedImageUrl,
          removeExistingImage: _removeExistingImage,
        );
      } else {
        await PostsService().createPost(
          content: FormController.controllerPostContent.text,
          imageUrl: uploadedImageUrl,
          screenContext: screenContext,
        );
      }

      FormController().clearAllControllers();
      setState(() {
        _uploadedImageFile = null;
      });
      Navigator.pop(context);
    } catch (e) {
      MessageDisplay.showDialogMessage(context, 'Error: ${e.toString()}');
    }
  }
}
