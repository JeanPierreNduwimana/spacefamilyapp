import 'package:espace_famille/services/member_service.dart';
import 'package:espace_famille/services/posts_services.dart';
import 'package:espace_famille/utils/shared_helpers.dart';
import 'package:espace_famille/widgets/widget_service.dart';
import 'package:flutter/material.dart';
import '../../models/transfer_models.dart';

class BuildReply extends StatefulWidget {
  final Comment reply;
  final String famId;
  final String relatedPostId;
  final String currentUserId;
  const BuildReply(
      {super.key,
      required this.reply,
      required this.famId,
      required this.relatedPostId,
      required this.currentUserId});

  @override
  State<BuildReply> createState() => _BuildReplyState();
}

class _BuildReplyState extends State<BuildReply> {
  bool _replyLikedByUser = false;
  bool _likeManagerIsLoading = false;
  String _ownerName = '';

  Future<void> _initReplyComment() async {
    bool result = await PostsService().isContentLikedByUser(
        widget.famId, widget.reply.id, widget.currentUserId);
    final member = await MemberService().getMember(widget.reply.owner);
    if (member != null) {
      _ownerName = member.username;
    } else {
      _ownerName = 'Name not found';
    }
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
      leading: CircleAvatar(
        backgroundImage: AssetImage('assets/images/cat_profile_img.jpg'),
      ),
      title: Text(_ownerName),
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
                        _replyLikedByUser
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
                      contentId: widget.reply.id,
                      relatedPostId: widget.relatedPostId,
                      contentCollection: 'Comments',
                      currentUserId: widget.currentUserId);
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
      trailing: Text(SharedHelpers().formatDate(widget.reply.date)),
    );
  }
}
