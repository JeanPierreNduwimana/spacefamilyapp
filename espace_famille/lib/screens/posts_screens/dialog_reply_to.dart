import 'package:espace_famille/generated/l10n.dart';
import 'package:espace_famille/models/context_models.dart';
import 'package:espace_famille/services/posts_services.dart';
import 'package:espace_famille/utils/form_controllers.dart';
import 'package:flutter/material.dart';

class DialogReplyTo {
  final ScreenContext screenContext;
  final String contentDescr;
  final String contentDate;
  final String relatedPostId;
  final String postOrCommentId;
  DialogReplyTo({
    required this.screenContext,
    required this.contentDescr,
    required this.contentDate,
    required this.relatedPostId,
    required this.postOrCommentId,
  });

  void show() {
    final bool isDarkMode = Theme.of(screenContext.context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: screenContext.context,
      isScrollControlled: true, // Permet de s'ajuster au clavier
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom, // Ajustement pour le clavier
              ),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: !isDarkMode ? Colors.white : null,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min, // Ajuste la hauteur au contenu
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
                                    screenContext.member.username,
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(contentDate, style: TextStyle(fontSize: 14)),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Container(
                                margin: const EdgeInsets.only(left: 4),
                                child: Text(contentDescr, textAlign: TextAlign.left),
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
                            controller: FormController.controllercommentRepondre,
                            cursorColor: Colors.cyan,
                            maxLines: 8, // Makes the TextField multiline
                            keyboardType: TextInputType.multiline,
                            //autofocus: true,
                            decoration: InputDecoration(
                              hintText: S.of(context).labelYourAnswer,
                              focusedBorder: const OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.cyan, width: 1.0),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(foregroundColor: Colors.white, backgroundColor: Colors.cyan),
                          onPressed: () async {
                            final contenu = FormController.controllercommentRepondre.text;
                            if (contenu.trim().isNotEmpty) {
                              await PostsService().addComment(
                                screenContext: screenContext,
                                postOrCommentId: postOrCommentId,
                                content: contenu,
                                onSuccess: () => Navigator.pop(context),
                                relatedPostId: relatedPostId,
                              );
                              await PostsService().increaseCommentCount(relatedPostId, screenContext.household.id);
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
}
