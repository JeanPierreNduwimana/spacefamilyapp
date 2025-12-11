import 'dart:io';

import 'package:espace_famille/generated/l10n.dart';
import 'package:espace_famille/models/context_models.dart';
import 'package:espace_famille/models/posts_models.dart';
import 'package:espace_famille/services/posts_services.dart';
import 'package:espace_famille/services/shared_service.dart';
import 'package:espace_famille/utils/firebase_collections.dart';
import 'package:espace_famille/utils/form_controllers.dart';
import 'package:espace_famille/widgets/buttons.dart';
import 'package:espace_famille/widgets/image_display.dart';
import 'package:espace_famille/widgets/image_uploader.dart';
import 'package:espace_famille/widgets/message_display.dart';
import 'package:flutter/material.dart';

class DialogCreateEditPost {
  final ScreenContext screenContext;
  final Post? postToBeEdited;
  final Image? currentImage;
  DialogCreateEditPost({required this.screenContext, this.postToBeEdited, this.currentImage});
  File? _uploadedImageFile;
  final MaterialColor _screenColor = Colors.red;

  void show() {
    final bool isDarkMode = Theme.of(screenContext.context).brightness == Brightness.dark;
    bool isEditing = postToBeEdited != null;
    FormController.controllerPostContent.text = isEditing ? postToBeEdited!.content : '';

    showModalBottomSheet(
      context: screenContext.context,
      isScrollControlled: true,
      builder: (context) {
        bool isCreateOrEditButtonLoading = false;

        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.all(8),
                height: 800,
                decoration: BoxDecoration(
                  color: !isDarkMode ? Colors.white : null,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20.0)),
                ),
                child: Center(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 4, right: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SmallTextButton(onPressed: () => Navigator.pop(context), label: S.of(context).buttonCancel),
                            SmallButton(
                              onPressedAsync: () async {
                                await _createEditPostActionButton(
                                  context,
                                  isEditing,
                                  screenContext.household.id,
                                  postToBeEdited,
                                  setState,
                                );
                              },
                              iconData: isEditing ? Icons.mode_edit_outlined : Icons.send,
                              foregroundColor: isEditing ? Colors.orangeAccent : _screenColor,
                              backgroundColor: isEditing ? Colors.orange.shade50 : _screenColor.shade50,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          Flexible(
                            flex: 1,
                            child: ImageDisplay(imageUrl: screenContext.member.profileImgUrl, ovalShaped: true, size: 50),
                          ),
                          Flexible(flex: 5, child: SizedBox.shrink()),
                        ],
                      ),
                      Container(
                        margin: const EdgeInsets.only(top: 12),
                        height: 200,
                        child: TextField(
                          controller: FormController.controllerPostContent,
                          cursorColor: _screenColor,
                          keyboardType: TextInputType.multiline,
                          textInputAction: TextInputAction.newline,
                          minLines: null,
                          maxLines: null,
                          expands: true,
                          maxLength: 200,
                          autofocus: true,
                          decoration: InputDecoration(
                            hintText: S.of(context).labelHintWhatsUp,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                            focusedBorder: UnderlineInputBorder(
                              borderSide: BorderSide(
                                color: _screenColor, // Change border color here
                                width: 2.0, // Border width
                              ),
                            ),
                          ),
                        ),
                      ),

                      MainButton(
                        onPressed: () async {
                          File? result = await ImageUploader.getImage();
                          if (result != null) {
                            setState(() {
                              _uploadedImageFile = result;
                            });
                          }
                        },
                        buttonLabel: S.of(context).buttonUploadImage,
                        icon: Icon(Icons.upload_outlined),
                        backgroundColor: _screenColor.shade50,
                        foregroundColor: _screenColor,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          (_uploadedImageFile != null || currentImage != null)
                              ? Container(
                                  margin: const EdgeInsets.symmetric(vertical: 12),
                                  height: 200,
                                  width: 200,
                                  child: _uploadedImageFile != null
                                      ? Image.file(_uploadedImageFile!, fit: BoxFit.cover)
                                      : currentImage,
                                )
                              : const SizedBox(height: 12),
                        ],
                      ),
                      _uploadedImageFile != null
                          ? Container(
                              margin: EdgeInsets.only(bottom: 10),
                              child: MainButton(
                                onPressed: () async {
                                  setState(() {
                                    _uploadedImageFile = null;
                                  });
                                },
                                buttonLabel: S.of(context).buttonDeleteImage,
                                icon: Icon(Icons.delete_outlined),
                                backgroundColor: Colors.red.shade50,
                                foregroundColor: Colors.redAccent,
                              ),
                            )
                          : const SizedBox(),

                      MainButton(
                        onPressed: () => _createEditPostActionButton(
                          context,
                          isEditing,
                          screenContext.household.id,
                          postToBeEdited,
                          setState,
                        ),
                        buttonLabel: isEditing ? 'Modifier' : 'Envoyer',
                        icon: Icon(isEditing ? Icons.edit : Icons.send),
                        foregroundColor: isEditing ? Colors.orange : _screenColor,
                        backgroundColor: isEditing ? Colors.orange.shade50 : _screenColor.shade50,
                      ),
                    ],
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

    if (isEditing && postToBeEdited != null && _uploadedImageFile == null) {
      if (postToBeEdited.content == FormController.controllerPostContent.text) {
        Navigator.pop(context);
        return;
      }
    }

    try {
      String uploadedImageUrl = '';
      if (_uploadedImageFile != null) {
        uploadedImageUrl =
            await SharedService().uploadImage(FirebaseCollections.storagePostsImagesPath, _uploadedImageFile!) ?? '';
      }
      if (isEditing) {
        await PostsService().updatePost(
          householdId: famId,
          post: postToBeEdited!,
          newContent: FormController.controllerPostContent.text,
          newImgUrl: uploadedImageUrl,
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
