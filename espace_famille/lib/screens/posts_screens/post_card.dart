import 'package:espace_famille/generated/l10n.dart';
import 'package:espace_famille/models/context_models.dart';
import 'package:espace_famille/models/posts_models.dart';
import 'package:espace_famille/screens/member_screens/member_profile_screen.dart';
import 'package:espace_famille/screens/posts_screens/dialog_create_edit_post.dart';
import 'package:espace_famille/screens/posts_screens/dialog_reply_to.dart';
import 'package:espace_famille/services/posts_services.dart';
import 'package:espace_famille/utils/firebase_collections.dart';
import 'package:espace_famille/utils/helpers.dart';
import 'package:espace_famille/utils/navigation_service.dart';
import 'package:espace_famille/widgets/buttons.dart';
import 'package:espace_famille/widgets/clickable_image_display.dart';
import 'package:espace_famille/widgets/message_display.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class PostCard extends StatefulWidget {
  final bool isDarkMode;
  final Post post;
  final ScreenContext screenContext;
  final VoidCallback? onPostDeleted;
  const PostCard({super.key, required this.isDarkMode, required this.post, this.onPostDeleted, required this.screenContext});

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  bool _postLikedByUser = false;
  final MaterialColor _screenColor = Colors.blueGrey;

  Future<void> _initPostCard() async {
    bool result = await PostsService().isContentLikedByUser(screenContext: widget.screenContext, contentId: widget.post.id);
    if (!mounted) return;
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
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: widget.isDarkMode ? Colors.black26 : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(widget.isDarkMode ? 0.4 : 0.05),
            spreadRadius: 1,
            blurRadius: 12,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClickableImageDisplay(
                imageUrl: widget.post.ownerImgUrl,
                connectionState: widget.screenContext.connectionCheck,
                onTap: () => NavigationService.navigateTo(MemberProfileScreen(memberId: widget.post.ownerId)),
                ovalShaped: true,
                size: 56,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.post.ownerName,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, overflow: TextOverflow.ellipsis),
                          ),
                        ),
                        if (widget.post.ownerId == FirebaseAuth.instance.currentUser?.uid)
                          Row(
                            children: [
                              SmallButton(
                                onPressed: () => DialogCreateEditPost(
                                  screenContext: widget.screenContext,
                                  currentImage: widget.post.postImgUrl != '' ? Image.network(widget.post.postImgUrl) : null,
                                  postToBeEdited: widget.post,
                                ).show(),
                                iconData: Icons.edit,
                                foregroundColor: Colors.teal,
                                secondaryButton: true,
                                elevation: 0,
                              ),
                              SmallButton(
                                onPressedAsync: () async {
                                  final bool? result = await MessageDisplay.showYesOrNoDialog(
                                    context,
                                    S.of(context).messageDeletePost,
                                  );
                                  if (result == true) {
                                    await PostsService().deletePost(context, widget.post, widget.screenContext.household.id);
                                    widget.onPostDeleted?.call();
                                  }
                                },
                                iconData: Icons.delete_outlined,
                                foregroundColor: _screenColor,
                                secondaryButton: true,
                                elevation: 0,
                              ),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.access_time_filled, color: _screenColor.shade400, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          Helpers().displayTimeDuration(widget.post.date),
                          style: TextStyle(color: _screenColor.shade500, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              widget.post.content,
              style: const TextStyle(fontSize: 15, height: 1.4),
            ),
          ),
          if (widget.post.postImgUrl != '')
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: ClickableImageDisplay(
                  imageUrl: widget.post.postImgUrl,
                  size: 200,
                  connectionState: widget.screenContext.connectionCheck,
                ),
              ),
            ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            decoration: BoxDecoration(
              color: widget.isDarkMode ? Colors.black12 : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(30),
                  onTap: () async {
                    bool isliked = await PostsService().toggleLikeManager(
                      contentId: widget.post.id,
                      relatedPostId: widget.post.id,
                      postOrCommentCollectionName: FirebaseCollections.colPosts,
                      screenContext: widget.screenContext,
                    );
                    setState(() {
                      _postLikedByUser = isliked;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    child: Row(
                      children: [
                        Icon(
                          _postLikedByUser ? Icons.favorite : Icons.favorite_outline,
                          color: _screenColor.shade400,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          widget.post.likesCount.toString(),
                          style: TextStyle(color: _screenColor.shade600, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                InkWell(
                  borderRadius: BorderRadius.circular(30),
                  onTap: () => DialogReplyTo(
                    screenContext: widget.screenContext,
                    contentOwnerName: widget.post.ownerName,
                    contentOwnerImgUrl: widget.post.ownerImgUrl,
                    contentDescr: widget.post.content,
                    contentDate: widget.post.date,
                    relatedPostId: widget.post.id,
                    postOrCommentId: widget.post.id,
                  ).show(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    child: Row(
                      children: [
                        Icon(Icons.mode_comment_outlined, color: _screenColor.shade600),
                        const SizedBox(width: 6),
                        Text(
                          widget.post.commentCount.toString(),
                          style: TextStyle(color: _screenColor.shade700, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: _screenColor.shade100,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.group, color: _screenColor.shade700, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        'Famille',
                        style: TextStyle(color: _screenColor.shade700, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
