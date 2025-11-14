import 'dart:io';
import 'package:espace_famille/generated/l10n.dart';
import 'package:espace_famille/models/context_models.dart';
import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/services/posts_services.dart';
import 'package:espace_famille/services/shared_service.dart';
import 'package:espace_famille/utils/form_controllers.dart';
import 'package:espace_famille/utils/shared_static_values.dart';
import 'package:espace_famille/widgets/image_uploader.dart';
import 'package:espace_famille/widgets/message_display.dart';
import 'package:espace_famille/widgets/widget_service.dart';
import 'package:flutter/material.dart';

class PostWidgetDialogs {
  final ScreenContext screenContext;
  PostWidgetDialogs(this.screenContext);

  File? _uploadedImageFile;

  void dialogCreateOrEditPost(
      BuildContext context, Post? postToBeEdited, Image? currentImage) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    bool isEditing = postToBeEdited != null;
    FormController.controllerPostContent.text =
        isEditing ? postToBeEdited.content : '';

    showModalBottomSheet(
      context: context,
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
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20.0),
                    ),
                  ),
                  child: Center(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 4, right: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              GestureDetector(
                                  onTap: (() {
                                    Navigator.pop(context);
                                  }),
                                  child: Text(
                                    S.of(context).buttonCancel,
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold),
                                  )),
                              ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                      foregroundColor: isEditing
                                          ? Colors.orangeAccent
                                          : Colors.cyan,
                                      backgroundColor: isEditing
                                          ? Colors.orange.shade50
                                          : Colors.cyan.shade50),
                                  onPressed: () async {
                                    if (!isCreateOrEditButtonLoading) {
                                      setState(() {
                                        isCreateOrEditButtonLoading = true;
                                      });
                                      await _dialogCreatePostActionButton(
                                          context,
                                          isEditing,
                                          screenContext.household.id,
                                          postToBeEdited,
                                          setState);
                                      setState(() {
                                        isCreateOrEditButtonLoading = false;
                                      });
                                    }
                                  },
                                  child: isCreateOrEditButtonLoading == true
                                      ? WidgetService().loadingCircle(
                                          color: isEditing
                                              ? Colors.orange
                                              : Colors.cyan)
                                      : isEditing
                                          ? const Icon(
                                              Icons.mode_edit_outlined,
                                              color: Colors.deepOrange,
                                            )
                                          : const Icon(
                                              Icons.send,
                                              color: Colors.cyan,
                                            )),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 40,
                          width: 40,
                          child: ClipOval(
                            child: Image.asset(
                              'assets/images/cat_profile_img.jpg',
                              semanticLabel: 'Image du profil',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.only(top: 12),
                          height: 200,
                          child: TextField(
                            controller: FormController.controllerPostContent,
                            cursorColor: Colors.cyan,
                            keyboardType: TextInputType.multiline,
                            textInputAction: TextInputAction.newline,
                            minLines: null,
                            maxLines: null,
                            expands: true,
                            maxLength: 200,
                            autofocus: true,
                            decoration: InputDecoration(
                              hintText: S.of(context).labelHintWhatsUp,
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              focusedBorder: const UnderlineInputBorder(
                                borderSide: BorderSide(
                                  color:
                                      Colors.cyan, // Change border color here
                                  width: 2.0, // Border width
                                ),
                              ),
                            ),
                          ),
                        ),
                        ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              foregroundColor: Colors.cyan,
                              backgroundColor: isDarkMode
                                  ? Colors.black
                                  : Colors.cyan.shade50,
                            ),
                            onPressed: () async {
                              File? result = await ImageUploader.getImage();
                              if (result != null) {
                                setState(() {
                                  _uploadedImageFile = result;
                                });
                              }
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.upload_outlined,
                                  color: Colors.cyan,
                                ),
                                const SizedBox(width: 4),
                                Text(S.of(context).buttonUploadImage)
                              ],
                            )),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            (_uploadedImageFile != null || currentImage != null)
                                ? Container(
                                    margin: const EdgeInsets.symmetric(
                                        vertical: 12),
                                    height: 200,
                                    width: 200,
                                    child: _uploadedImageFile != null
                                        ? Image.file(
                                            _uploadedImageFile!,
                                            fit: BoxFit.cover,
                                          )
                                        : currentImage,
                                  )
                                : const SizedBox(height: 12)
                          ],
                        ),
                        _uploadedImageFile != null
                            ? ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    foregroundColor: Colors.redAccent,
                                    backgroundColor: Colors.red.shade50),
                                onPressed: () {
                                  setState(() {
                                    _uploadedImageFile = null;
                                  });
                                },
                                child: Row(
                                  children: [
                                    const Icon(Icons.delete_outlined),
                                    const SizedBox(
                                      width: 5,
                                    ),
                                    Text(S.of(context).buttonDeleteImage),
                                  ],
                                ))
                            : const SizedBox(),
                        ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              foregroundColor:
                                  isEditing ? Colors.orange : Colors.cyan,
                              backgroundColor: isDarkMode
                                  ? Colors.black
                                  : isEditing
                                      ? Colors.orange.shade50
                                      : Colors.cyan.shade50,
                            ),
                            onPressed: () async {
                              setState(() {
                                isCreateOrEditButtonLoading = true;
                              });
                              await _dialogCreatePostActionButton(
                                  context,
                                  isEditing,
                                  screenContext.household.id,
                                  postToBeEdited,
                                  setState);
                              setState(() {
                                isCreateOrEditButtonLoading = false;
                              });
                            },
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                isCreateOrEditButtonLoading == true
                                    ? WidgetService().loadingCircle(
                                        color: isEditing
                                            ? Colors.orange
                                            : Colors.cyan)
                                    : Row(
                                        children: [
                                          Icon(
                                              isEditing
                                                  ? Icons.edit
                                                  : Icons.send,
                                              color: isEditing
                                                  ? Colors.orange
                                                  : Colors.cyan),
                                          const SizedBox(width: 4),
                                          Text(isEditing
                                              ? 'Modifier'
                                              : 'Envoyer'),
                                        ],
                                      ),
                              ],
                            ))
                      ],
                    ),
                  )),
            );
          },
        );
      },
    );
  }

  void dialogReplyComment(
      {required BuildContext context,
      required String memberName,
      required String contentDescr,
      required String contentDate,
      required String relatedPostId,
      required String postOrCommentId}) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Permet de s'ajuster au clavier
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context)
                    .viewInsets
                    .bottom, // Ajustement pour le clavier
              ),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: !isDarkMode ? Colors.white : null,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Column(
                  mainAxisSize:
                      MainAxisSize.min, // Ajuste la hauteur au contenu
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  SizedBox(
                                    height: 30,
                                    width: 30,
                                    child: ClipOval(
                                      child: Image.asset(
                                        'assets/images/cat_profile_img.jpg',
                                        semanticLabel: 'Image du profil',
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    memberName,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    contentDate,
                                    style: TextStyle(fontSize: 14),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Container(
                                margin: const EdgeInsets.only(left: 4),
                                child: Text(
                                  contentDescr,
                                  textAlign: TextAlign.left,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller:
                                FormController.controllercommentRepondre,
                            cursorColor: Colors.cyan,
                            maxLines: 8, // Makes the TextField multiline
                            keyboardType: TextInputType.multiline,
                            //autofocus: true,
                            decoration: InputDecoration(
                              hintText: S.of(context).labelYourAnswer,
                              focusedBorder: const OutlineInputBorder(
                                  borderSide: BorderSide(
                                      color: Colors.cyan, width: 1.0)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              foregroundColor: Colors.white,
                              backgroundColor: Colors.cyan),
                          onPressed: () async {
                            final contenu =
                                FormController.controllercommentRepondre.text;
                            if (contenu.trim().isNotEmpty) {
                              await PostsService().addComment(
                                  screenContext: screenContext,
                                  postOrCommentId: postOrCommentId,
                                  content: contenu,
                                  onSuccess: () => Navigator.pop(context),
                                  relatedPostId: relatedPostId);
                              await PostsService().increaseCommentCount(
                                  relatedPostId, screenContext.household.id);
                            }

                            FormController().clearAllControllers();
                          },
                          child: const Icon(Icons.send),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _dialogCreatePostActionButton(
      BuildContext context,
      bool isEditing,
      String famId,
      Post? postToBeEdited,
      StateSetter setState) async {
    if (FormController.controllerPostContent.text.trim() == '') {
      MessageDisplay.showDialogMessage(
          context, S.of(context).labelErrorFieldEmpty);
      return;
    }

    if (isEditing && postToBeEdited == null) {
      return;
    }

    try {
      String uploadedImageUrl = '';
      if (_uploadedImageFile != null) {
        uploadedImageUrl = await SharedService().uploadImage(
                SharedStaticValues.storagePostsImagesPath,
                _uploadedImageFile!) ??
            '';
      }
      if (isEditing) {
        await PostsService().updatePost(
            householdId: famId,
            post: postToBeEdited!,
            newContent: FormController.controllerPostContent.text,
            imgUrl: uploadedImageUrl);
      } else {
        await PostsService().createPost(
            content: FormController.controllerPostContent.text,
            imageUrl: uploadedImageUrl,
            screenContext: screenContext);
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
