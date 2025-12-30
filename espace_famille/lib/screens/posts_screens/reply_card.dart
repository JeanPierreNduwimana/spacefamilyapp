import 'package:espace_famille/models/context_models.dart';
import 'package:espace_famille/services/posts_services.dart';
import 'package:espace_famille/utils/firebase_collections.dart';
import 'package:espace_famille/utils/helpers.dart';
import 'package:espace_famille/widgets/image_display.dart';
import 'package:espace_famille/widgets/loading_circle.dart';
import 'package:flutter/material.dart';
import 'package:espace_famille/models/posts_models.dart';

class ReplyCard extends StatefulWidget {
  final Comment reply;
  final ScreenContext screenContext;
  final String relatedPostId;
  const ReplyCard({super.key, required this.reply, required this.relatedPostId, required this.screenContext});

  @override
  State<ReplyCard> createState() => _ReplyCardState();
}

class _ReplyCardState extends State<ReplyCard> {
  bool _replyLikedByUser = false;
  bool _likeManagerIsLoading = false;
  final MaterialColor _screenColor = Colors.red;

  Future<void> _initReplyComment() async {
    bool result = await PostsService().isContentLikedByUser(screenContext: widget.screenContext, contentId: widget.reply.id);
    _replyLikedByUser = result;
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _initReplyComment();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ImageDisplay(imageUrl: widget.reply.ownerImgUrl, ovalShaped: true, size: 40),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(widget.reply.ownerName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    Text(
                      Helpers().displayTimeDuration(widget.reply.date),
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(widget.reply.content),
                const SizedBox(height: 6),
                Row(
                  children: [
                    IconButton(
                      icon: _likeManagerIsLoading
                          ? LoadingCircle(color: _screenColor.shade400, size: 18)
                          : Icon(
                              _replyLikedByUser ? Icons.favorite : Icons.favorite_outline,
                              color: _screenColor.shade400,
                              size: 20,
                            ),
                      onPressed: () async {
                        setState(() {
                          _likeManagerIsLoading = true;
                        });
                        bool isliked = await PostsService().toggleLikeManager(
                          screenContext: widget.screenContext,
                          contentId: widget.reply.id,
                          relatedPostId: widget.relatedPostId,
                          postOrCommentCollectionName: FirebaseCollections.colComments,
                        );
                        setState(() {
                          _replyLikedByUser = isliked;
                          _likeManagerIsLoading = false;
                        });
                      },
                    ),
                    Text(
                      '${widget.reply.likesCount}',
                      style: TextStyle(color: _screenColor.shade700, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
