import 'package:espace_famille/models/context_models.dart';
import 'package:espace_famille/models/posts_models.dart';
import 'package:espace_famille/screens/posts_screens/dialog_reply_to.dart';
import 'package:espace_famille/screens/posts_screens/posts_widget_reply_card.dart';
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
  final _screenColor = Colors.red;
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
    return Column(
      children: [
        ListTile(
          leading: ImageDisplay(imageUrl: widget.comment.ownerImgUrl, ovalShaped: true, size: 46),
          title: Text(widget.comment.ownerName),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.comment.content),
              Row(
                children: [
                  IconButton(
                    icon: _likeManagerIsLoading
                        ? WidgetService().loadingCircle(color: Colors.orange)
                        : Icon(
                            _commentLikedByUser ? Icons.favorite : Icons.favorite_outline,
                            color: Colors.deepOrange[400],
                            size: 20,
                          ),
                    onPressed: () async {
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
                  ),
                  Text('${widget.comment.likesCount}'),
                  const SizedBox(width: 16),
                  TextButton(
                    child: Text(
                      widget.comment.showReplies ? 'Cacher' : '${widget.comment.replyCount} réponses',
                      style: TextStyle(color: widget.comment.showReplies ? Colors.grey : _screenColor),
                    ),
                    onPressed: () {
                      setState(() {
                        widget.comment.showReplies = !widget.comment.showReplies;
                      });
                    },
                  ),
                ],
              ),
            ],
          ),
          trailing: Text(Helpers().displayTimeDuration(widget.comment.date)),
        ),
        if (widget.comment.showReplies && widget.comment.replies.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 16.0),
            child: Column(
              children: widget.comment.replies
                  .map(
                    (reply) =>
                        BuildReply(reply: reply, relatedPostId: widget.relatedPostId, screenContext: widget.screenContext),
                  )
                  .toList(),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                child: Text('Répondre', style: TextStyle(color: _screenColor)),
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
        ),
      ],
    );
  }
}
