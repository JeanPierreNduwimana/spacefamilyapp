import 'package:espace_famille/models/context_models.dart';
import 'package:espace_famille/models/posts_models.dart';
import 'package:espace_famille/screens/posts_screens/dialog_reply_to.dart';
import 'package:espace_famille/screens/posts_screens/reply_card.dart';
import 'package:espace_famille/services/posts_services.dart';
import 'package:espace_famille/utils/firebase_collections.dart';
import 'package:espace_famille/utils/helpers.dart';
import 'package:espace_famille/widgets/image_display.dart';
import 'package:espace_famille/widgets/widget_service.dart';
import 'package:flutter/material.dart';

class CommentCard extends StatefulWidget {
  final Comment comment;
  final String relatedPostId;
  final ScreenContext screenContext;
  const CommentCard({super.key, required this.comment, required this.screenContext, required this.relatedPostId});

  @override
  State<CommentCard> createState() => _CommentCardState();
}

class _CommentCardState extends State<CommentCard> {
  final _screenColor = Colors.blueGrey;
  bool _commentLikedByUser = false;
  bool _likeManagerIsLoading = false;

  Future<void> _initCommentCard() async {
    bool result = await PostsService().isContentLikedByUser(
      screenContext: widget.screenContext,
      contentId: widget.comment.id,
    );
    _commentLikedByUser = result;
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _initCommentCard();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ImageDisplay(imageUrl: widget.comment.ownerImgUrl, ovalShaped: true, size: 46),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.comment.ownerName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Text(
                          Helpers().displayTimeDuration(widget.comment.date),
                          style: TextStyle(color: _screenColor.shade500, fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6)],
                      ),
                      child: Text(widget.comment.content),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        InkWell(
                          borderRadius: BorderRadius.circular(24),
                          onTap: () async {
                            setState(() {
                              _likeManagerIsLoading = true;
                            });
                            bool isliked = await PostsService().toggleLikeManager(
                              screenContext: widget.screenContext,
                              contentId: widget.comment.id,
                              relatedPostId: widget.relatedPostId,
                              postOrCommentCollectionName: FirebaseCollections.colComments,
                            );
                            setState(() {
                              _commentLikedByUser = isliked;
                              _likeManagerIsLoading = false;
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                            child: Row(
                              children: [
                                _likeManagerIsLoading
                                    ? WidgetService().loadingCircle(color: _screenColor.shade400, size: 18)
                                    : Icon(
                                        _commentLikedByUser ? Icons.favorite : Icons.favorite_outline,
                                        color: _screenColor.shade400,
                                        size: 20,
                                      ),
                                const SizedBox(width: 6),
                                Text('${widget.comment.likesCount}', style: TextStyle(color: _screenColor.shade600)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        TextButton(
                          child: Text(
                            widget.comment.showReplies ? 'Cacher' : '${widget.comment.replyCount} réponses',
                            style: TextStyle(color: widget.comment.showReplies ? Colors.grey : _screenColor.shade700),
                          ),
                          onPressed: () {
                            setState(() {
                              widget.comment.showReplies = !widget.comment.showReplies;
                            });
                          },
                        ),
                        const Spacer(),
                        TextButton(
                          child: Text('Répondre', style: TextStyle(color: _screenColor.shade700)),
                          onPressed: () => DialogReplyTo(
                            screenContext: widget.screenContext,
                            contentOwnerName: widget.comment.ownerName,
                            contentOwnerImgUrl: widget.comment.ownerImgUrl,
                            contentDescr: widget.comment.content,
                            contentDate: widget.comment.date,
                            relatedPostId: widget.relatedPostId,
                            postOrCommentId: widget.comment.id,
                          ).show(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (widget.comment.showReplies && widget.comment.replies.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 54.0, top: 10),
              child: Column(
                children: widget.comment.replies
                    .map(
                      (reply) => ReplyCard(
                        reply: reply,
                        relatedPostId: widget.relatedPostId,
                        screenContext: widget.screenContext,
                      ),
                    )
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }
}
