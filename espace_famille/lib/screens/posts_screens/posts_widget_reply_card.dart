import 'package:espace_famille/services/member_service.dart';
import 'package:espace_famille/services/posts_services.dart';
import 'package:espace_famille/utils/helpers.dart';
import 'package:espace_famille/utils/shared_static_values.dart';
import 'package:espace_famille/widgets/widget_service.dart';
import 'package:flutter/material.dart';
import '../../models/transfer_models.dart';
import 'package:espace_famille/models/context_models.dart';

class BuildReply extends StatefulWidget {
  final Comment reply;
  final ScreenContext screenContext;
  final String relatedPostId;
  const BuildReply({
    super.key,
    required this.reply,
    required this.relatedPostId,
    required this.screenContext,
  });

  @override
  State<BuildReply> createState() => _BuildReplyState();
}

class _BuildReplyState extends State<BuildReply> {
  bool _replyLikedByUser = false;
  bool _likeManagerIsLoading = false;
  String _ownerName = '';

  Future<void> _initReplyComment() async {
    bool result = await PostsService().isContentLikedByUser(
      screenContext: widget.screenContext,
      contentId: widget.reply.id,
    );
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
                    screenContext: widget.screenContext,
                    contentId: widget.reply.id,
                    relatedPostId: widget.relatedPostId,
                    contentCollection: SharedStaticValues.colComments,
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
      trailing: Text(Helpers().formatDate(widget.reply.date)),
    );
  }
}
