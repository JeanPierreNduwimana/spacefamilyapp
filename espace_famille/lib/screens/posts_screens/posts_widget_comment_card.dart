import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/screens/posts_screens/post_widget_dialogs.dart';
import 'package:espace_famille/screens/posts_screens/posts_widget_reply_card.dart';
import 'package:espace_famille/services/member_service.dart';
import 'package:espace_famille/services/posts_services.dart';
import 'package:espace_famille/utils/shared_helpers.dart';
import 'package:espace_famille/utils/shared_static_values.dart';
import 'package:espace_famille/widgets/widget_service.dart';
import 'package:flutter/material.dart';

class BuildComment extends StatefulWidget {
  final Comment comment;
  final String famId;
  final String relatedPostId;
  final String currentUserId;
  const BuildComment(
      {super.key,
      required this.comment,
      required this.famId,
      required this.relatedPostId,
      required this.currentUserId});

  @override
  State<BuildComment> createState() => _BuildCommentState();
}

class _BuildCommentState extends State<BuildComment> {
  bool _commentLikedByUser = false;
  bool _likeManagerIsLoading = false;
  String _commentOwnerName = '';

  Future<void> _initCommentCard() async {
    bool result = await PostsService().isContentLikedByUser(
        widget.famId, widget.comment.id, widget.currentUserId);
    final member = await MemberService().getMember(widget.comment.owner);
    if (member != null) {
      _commentOwnerName = member.username;
    } else {
      _commentOwnerName = 'Name Not Found';
    }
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
          leading: CircleAvatar(
            backgroundImage: AssetImage('assets/images/cat_profile_img.jpg'),
          ),
          title: Text(_commentOwnerName),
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
                            _commentLikedByUser
                                ? Icons.favorite
                                : Icons.favorite_outline,
                            color: Colors.deepOrange[400],
                            size: 20,
                          ),
                    onPressed: () async {
                      setState(() {
                        _likeManagerIsLoading = true;
                      });
                      bool isliked = await PostsService().toggleLikeManager(
                          householdId: widget.famId,
                          contentId: widget.comment.id,
                          relatedPostId: widget.relatedPostId,
                          contentCollection:
                              SharedStaticValues.commentsCollectionName,
                          currentUserId: widget.currentUserId);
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
                      widget.comment.showReplies
                          ? 'Cacher'
                          : '${widget.comment.replyCount} réponses',
                      style: TextStyle(
                          color: widget.comment.showReplies
                              ? Colors.grey
                              : Colors.cyan),
                    ),
                    onPressed: () {
                      setState(() {
                        widget.comment.showReplies =
                            !widget.comment.showReplies;
                      });
                    },
                  ),
                ],
              ),
            ],
          ),
          trailing: Text(SharedHelpers().formatDate(widget.comment.date)),
        ),
        if (widget.comment.showReplies && widget.comment.replies.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 16.0),
            child: Column(
              children: widget.comment.replies
                  .map((reply) => BuildReply(
                        reply: reply,
                        famId: widget.famId,
                        relatedPostId: widget.relatedPostId,
                        currentUserId: widget.currentUserId,
                      ))
                  .toList(),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                child: Text(
                  'Répondre',
                  style: TextStyle(color: Colors.cyan),
                ),
                onPressed: () => PostWidgetDialogs(widget.currentUserId)
                    .dialogReplyComment(
                        postOrCommentId: widget.comment.id,
                        memberName: _commentOwnerName,
                        contentDescr: widget.comment.content,
                        contentDate:
                            SharedHelpers().formatDate(widget.comment.date),
                        context: context,
                        famId: widget.famId,
                        relatedPostId: widget.relatedPostId),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
