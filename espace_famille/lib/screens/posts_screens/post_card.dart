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
  final LoadingController _loadingController = LoadingController();

  Future<void> _withLoading(Future<void> Function() task) async {
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadingController.startLoading());
    try {
      await task();
    } finally {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadingController.stopLoading());
    }
  }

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
  void dispose() {
    _loadingController.dispose();
    super.dispose();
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
            color: widget.isDarkMode ? Colors.black87 : Colors.grey.withOpacity(0.1),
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
                  ClickableImageDisplay(
                    imageUrl: widget.post.ownerImgUrl,
                    connectionState: widget.screenContext.connectionCheck,
                    onTap: () => NavigationService.navigateTo(MemberProfileScreen()),
                    ovalShaped: true,
                    size: 46,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    widget.post.ownerName,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, overflow: TextOverflow.ellipsis),
                  ),
                ],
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
                      foregroundColor: Colors.orangeAccent,
                      secondaryButton: true,
                      elevation: 0,
                      loadingController: _loadingController,
                    ),
                    SmallButton(
                      onPressedAsync: () async {
                        await _withLoading(() async {
                          final bool? result = await MessageDisplay.showYesOrNoDialog(
                            context,
                            S.of(context).messageDeletePost,
                          );
                          if (result == true) {
                            await PostsService().deletePost(context, widget.post, widget.screenContext.household.id);
                            widget.onPostDeleted?.call();
                          }
                        });
                      },
                      iconData: Icons.delete_outlined,
                      foregroundColor: Colors.redAccent,
                      secondaryButton: true,
                      elevation: 0,
                      loadingController: _loadingController,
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
              if (widget.post.postImgUrl != '')
                ClickableImageDisplay(
                  imageUrl: widget.post.postImgUrl,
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
                  SmallButton(
                    onPressedAsync: () async {
                      await _withLoading(() async {
                        bool isliked = await PostsService().toggleLikeManager(
                          contentId: widget.post.id,
                          relatedPostId: widget.post.id,
                          postOrCommentCollectionName: FirebaseCollections.colPosts,
                          screenContext: widget.screenContext,
                        );
                        _postLikedByUser = isliked;
                        if (mounted) {
                          setState(() {});
                        }
                      });
                    },
                    iconData: _postLikedByUser ? Icons.favorite : Icons.favorite_outline,
                    foregroundColor: Colors.deepOrange[400],
                    secondaryButton: true,
                    //elevation: _postLikedByUser ? 0 : 2,
                    loadingController: _loadingController,
                  ),
                  Text(
                    widget.post.likesCount.toString(),
                    style: TextStyle(color: Colors.deepOrange[400], fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 24),

                  SmallButton(
                    onPressed: () => DialogReplyTo(
                      screenContext: widget.screenContext,
                      contentOwnerName: widget.post.ownerName,
                      contentOwnerImgUrl: widget.post.ownerImgUrl,
                      contentDescr: widget.post.content,
                      contentDate: widget.post.date,
                      relatedPostId: widget.post.id,
                      postOrCommentId: widget.post.id,
                    ).show(),
                    iconData: Icons.mode_comment_outlined,
                    foregroundColor: Colors.cyan[600],
                    secondaryButton: true,
                    loadingController: _loadingController,
                  ),
                  Text(
                    widget.post.commentCount.toString(),
                    style: TextStyle(color: Colors.cyan[600], fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  Text(Helpers().displayTimeDuration(widget.post.date), style: const TextStyle(fontStyle: FontStyle.italic)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
