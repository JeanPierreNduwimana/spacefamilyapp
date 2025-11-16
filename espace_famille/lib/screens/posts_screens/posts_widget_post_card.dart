import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/screens/member_screens/member_profile_screen.dart';
import 'package:espace_famille/screens/posts_screens/post_widget_dialogs.dart';
import 'package:espace_famille/services/member_service.dart';
import 'package:espace_famille/utils/navigation_service.dart';
import 'package:espace_famille/utils/firebase_collections.dart';
import 'package:espace_famille/widgets/clickable_image_display.dart';
import 'package:espace_famille/widgets/message_display.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:espace_famille/generated/l10n.dart';
import 'package:espace_famille/services/posts_services.dart';
import 'package:espace_famille/utils/helpers.dart';
import 'package:espace_famille/widgets/widget_service.dart';
import 'package:espace_famille/models/context_models.dart';

class PostCard extends StatefulWidget {
  final bool isDarkMode;
  final Post post;
  final ScreenContext screenContext;
  final VoidCallback? onPostDeleted;
  const PostCard({
    super.key,
    required this.isDarkMode,
    required this.post,
    this.onPostDeleted,
    required this.screenContext,
  });

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  String _postOwnerName = '';
  bool _postLikedByUser = false;
  bool _likeManagerIsLoading = false;

  Future<void> _initPostCard() async {
    bool result = await PostsService().isContentLikedByUser(
      screenContext: widget.screenContext,
      contentId: widget.post.id,
    );
    final member = await MemberService().getMember(widget.post.owner);

    if (!mounted) return;

    if (member == null) {
      _postOwnerName = 'Owner not found';
    } else {
      _postOwnerName = member.username;
    }
    _postLikedByUser = result;
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _initPostCard();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: widget.isDarkMode ? Colors.black26 : Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: widget.isDarkMode
                ? Colors.black87
                : Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 3,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  GestureDetector(
                    child: SizedBox(
                      height: 40,
                      width: 40,
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/cat_profile_img.jpg', // TODO: Replace with actual profile image from Firestore
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    onTap: () =>
                        NavigationService.navigateTo(MemberProfileScreen()),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _postOwnerName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              if (widget.post.owner == FirebaseAuth.instance.currentUser?.uid)
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => PostWidgetDialogs(widget.screenContext)
                          .dialogCreateOrEditPost(
                            context,
                            widget.post,
                            widget.post.imgUrl != ''
                                ? Image.network(widget.post.imgUrl)
                                : null,
                          ),
                      child: const Icon(Icons.edit, color: Colors.orangeAccent),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () async {
                        final bool? result =
                            await MessageDisplay.showYesOrNoDialog(
                              context,
                              S.of(context).messageDeletePost,
                            );
                        if (result == true) {
                          await PostsService().deletePost(
                            context,
                            widget.post,
                            widget.screenContext.households.id,
                          );
                          widget.onPostDeleted?.call();
                        }
                      },
                      child: const Icon(
                        Icons.delete_outlined,
                        color: Colors.redAccent,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(widget.post.content)),
              if (widget.post.imgUrl != '')
                ClickableImageDisplay(
                  imageUrl: widget.post.imgUrl,
                  size: 60,
                  connectionState: widget.screenContext.connectionCheck,
                ),
            ],
          ),
          Column(
            children: [
              Divider(thickness: 1, color: Colors.cyan[200], height: 20),
              Row(
                children: [
                  IconButton(
                    icon: _likeManagerIsLoading
                        ? WidgetService().loadingCircle(color: Colors.orange)
                        : Icon(
                            _postLikedByUser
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
                        contentId: widget.post.id,
                        relatedPostId: widget.post.id,
                        contentCollection: FirebaseCollections.colPosts,
                        screenContext: widget.screenContext,
                      );
                      setState(() {
                        _postLikedByUser = isliked;
                        _likeManagerIsLoading = false;
                      });
                    },
                  ),
                  Text(
                    widget.post.likesCount.toString(),
                    style: TextStyle(
                      color: Colors.deepOrange[400],
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(width: 24),
                  IconButton(
                    icon: Icon(
                      Icons.comment,
                      color: Colors.cyan[600],
                      size: 20,
                    ),
                    onPressed: () => PostWidgetDialogs(widget.screenContext)
                        .dialogReplyComment(
                          context: context,
                          contentDate: Helpers().displayTimeDuration(
                            widget.post.date,
                          ),
                          contentDescr: widget.post.content,
                          memberName: _postOwnerName,
                          postOrCommentId: widget.post.id,
                          relatedPostId: widget.post.id,
                        ),
                  ),
                  Text(
                    widget.post.commentCount.toString(),
                    style: TextStyle(color: Colors.cyan[600], fontSize: 16),
                  ),
                  const Spacer(),
                  Text(
                    Helpers().displayTimeDuration(widget.post.date),
                    style: const TextStyle(fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
