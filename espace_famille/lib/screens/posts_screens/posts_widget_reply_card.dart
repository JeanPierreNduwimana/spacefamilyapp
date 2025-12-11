import 'package:espace_famille/models/context_models.dart';
import 'package:espace_famille/services/posts_services.dart';
import 'package:espace_famille/utils/firebase_collections.dart';
import 'package:espace_famille/utils/helpers.dart';
import 'package:espace_famille/widgets/image_display.dart';
import 'package:espace_famille/widgets/widget_service.dart';
import 'package:flutter/material.dart';
import 'package:espace_famille/models/posts_models.dart';

class BuildReply extends StatefulWidget {
  final Comment reply;
  final ScreenContext screenContext;
  final String relatedPostId;
  const BuildReply({super.key, required this.reply, required this.relatedPostId, required this.screenContext});

  @override
  State<BuildReply> createState() => _BuildReplyState();
}

class _BuildReplyState extends State<BuildReply> {
  bool _replyLikedByUser = false;
  bool _likeManagerIsLoading = false;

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
    return ListTile(
      leading: ImageDisplay(imageUrl: widget.reply.ownerImgUrl, ovalShaped: true, size: 46),
      title: Text(widget.reply.ownerName),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.reply.content),
          Row(
            children: [
              IconButton(
                icon: _likeManagerIsLoading
                    ? WidgetService().loadingCircle(color: Colors.orange)
                    : Icon(
                        _replyLikedByUser ? Icons.favorite : Icons.favorite_outline,
                        color: Colors.deepOrange[400],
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
              Text('${widget.reply.likesCount}'),
            ],
          ),
        ],
      ),
      trailing: Text(Helpers().displayTimeDuration(widget.reply.date)),
    );
  }
}
