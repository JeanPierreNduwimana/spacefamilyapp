import 'package:espace_famille/generated/l10n.dart';
import 'package:espace_famille/models/context_models.dart';
import 'package:espace_famille/services/posts_services.dart';
import 'package:espace_famille/utils/form_controllers.dart';
import 'package:espace_famille/utils/helpers.dart';
import 'package:espace_famille/widgets/buttons.dart';
import 'package:espace_famille/widgets/buttons_busy_gate.dart';
import 'package:espace_famille/widgets/image_display.dart';
import 'package:flutter/material.dart';

class DialogReplyTo {
  final ScreenContext screenContext;
  final String contentOwnerName;
  final String contentOwnerImgUrl;
  final String contentDescr;
  final DateTime contentDate;
  final String relatedPostId;
  final String postOrCommentId;
  DialogReplyTo({
    required this.screenContext,
    required this.contentOwnerName,
    required this.contentOwnerImgUrl,
    required this.contentDescr,
    required this.contentDate,
    required this.relatedPostId,
    required this.postOrCommentId,
  });

  void show() {
    final bool isDarkMode = Theme.of(screenContext.context).brightness == Brightness.dark;
    final MaterialColor _screenColor = Colors.red;
    final ButtonsBusyGate gate = ButtonsBusyGate();
    showModalBottomSheet(
      context: screenContext.context,
      isScrollControlled: true, // Permet de s'ajuster au clavier
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return AnimatedPadding(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: SafeArea(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: !isDarkMode ? Colors.white : Theme.of(context).colorScheme.surface,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 16, offset: const Offset(0, -2)),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 45,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Répondre à ${contentOwnerName.split(' ').first}',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: _screenColor.shade800),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ImageDisplay(imageUrl: contentOwnerImgUrl, ovalShaped: true, size: 40),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          contentOwnerName,
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                      Text(
                                        Helpers().displayTimeDuration(contentDate),
                                        style: TextStyle(color: _screenColor.shade500, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(contentDescr, textAlign: TextAlign.left),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: FormController.controllercommentRepondre,
                        cursorColor: _screenColor,
                        maxLines: 6,
                        minLines: 3,
                        keyboardType: TextInputType.multiline,
                        decoration: InputDecoration(
                          labelText: S.of(context).labelYourAnswer,
                          alignLabelWithHint: true,
                          filled: true,
                          fillColor: isDarkMode ? Colors.black26 : Colors.grey.shade100,
                          focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: _screenColor, width: 1.0), borderRadius: BorderRadius.circular(14)),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: MainButton(
                              busyGate: gate,
                              onPressed: () async {
                                Navigator.pop(context);
                              },
                              icon: const Icon(Icons.close),
                              buttonLabel: 'Fermer',
                              mainButton: false,
                              backgroundColor: Colors.grey.shade200,
                              foregroundColor: _screenColor.shade800,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              borderRadius: 12,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: MainButton(
                              busyGate: gate,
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
                              icon: const Icon(Icons.send),
                              buttonLabel: S.of(context).buttonSend,
                              backgroundColor: _screenColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              borderRadius: 12,
                            ),
                          ),
                        ],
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
}
