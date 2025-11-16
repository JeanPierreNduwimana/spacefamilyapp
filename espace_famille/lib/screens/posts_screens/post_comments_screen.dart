import 'package:espace_famille/models/context_models.dart';
import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/screens/posts_screens/posts_screen.dart';
import 'package:espace_famille/screens/posts_screens/posts_widget_comment_card.dart';
import 'package:espace_famille/screens/posts_screens/posts_widget_post_card.dart';
import 'package:espace_famille/services/posts_services.dart';
import 'package:espace_famille/utils/navigation_service.dart';
import 'package:espace_famille/widgets/shared_app_bar.dart';
import 'package:espace_famille/widgets/shimmers_loading_state_handler.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:espace_famille/widgets/widget_service.dart';

WidgetService _designService = WidgetService();
bool isloading = false;

class PostCommentsScreen extends StatefulWidget {
  final String postId;
  final ScreenContext screenContext;
  const PostCommentsScreen({
    super.key,
    required this.postId,
    required this.screenContext,
  });

  @override
  State<PostCommentsScreen> createState() => _PostCommentsScreenState();
}

class _PostCommentsScreenState extends State<PostCommentsScreen> {
  final ScrollController _scrollController = ScrollController();
  List<Comment> _commentsListToShow = [];

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: SharedAppBar(title: 'Commentaires', titleColor: Colors.cyan),
      body: ShimmerLoadingState(
        loadingTriggerValue: isloading,
        shimmerToShow: ShimmerToShow.postCommentsShimmer,
        widgetToShow: () => buildBody(),
      ),
      bottomNavigationBar: _designService.navigationBar(context, 2, setState),
    );
  }

  Widget buildBody() {
    return StreamBuilder<Post>(
      stream: PostsService().streamSinglePost(
        widget.screenContext.households.id,
        widget.postId,
      ),
      builder: (context, snapshot) {
        final streamedPost = snapshot.data;
        if (snapshot.hasError || streamedPost == null) {
          return _message(
            'Chargement... \n \n'
            'Si le chargement persiste, il se pourrait que ce post soit supprimer \n'
            ' Si ce n\'est pas le cas, veuillez revenir en arrière et recharger le post.',
          );
        }
        return _buildPostCommentScreen(streamedPost);
      },
    );
  }

  Widget _buildPostCommentScreen(Post streamedPost) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        PostCard(
          post: streamedPost,
          isDarkMode: isDarkMode,
          onPostDeleted: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              NavigationService.navigateTo(
                PostsScreen(),
                navType: NavType.pushReplacement,
              );
            }
          },
          screenContext: widget.screenContext,
        ),
        Expanded(
          child: StreamBuilder<List<Comment>>(
            stream: PostsService().streamComments(
              widget.screenContext.households.id,
              widget.postId,
            ),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return _message(
                  'Chargement des commentaires... \n \n'
                  'Si le chargement persiste, veuillez revenir en arrière et recharger le post.',
                );
              }
              final streamedComments = snapshot.data ?? [];

              _commentsListToShow =
                  streamedComments
                      .where((c) => c.replyingTo == widget.postId)
                      .toList()
                    ..sort((a, b) => a.date.compareTo(b.date));

              for (Comment comment in _commentsListToShow) {
                comment.replies =
                    streamedComments
                        .where((c) => c.replyingTo == comment.id)
                        .toList()
                      ..sort((a, b) => a.date.compareTo(b.date));
                comment.replyCount = comment.replies.length;
              }

              return _buildCommentsList(isDarkMode);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCommentsList(bool isDarkMode) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.black26 : Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: isDarkMode ? Colors.black87 : Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 3,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            '${_commentsListToShow.length} Commentaires',
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          MediaQuery.of(context).viewInsets.bottom > 0
              ? const SizedBox()
              : Divider(thickness: 1, color: Colors.grey[400], height: 20),
          Expanded(
            child: ListView.builder(
              shrinkWrap: true,
              controller: _scrollController,
              itemCount: _commentsListToShow.length,
              itemBuilder: (BuildContext context, int index) {
                final comment = _commentsListToShow[index];
                return BuildComment(
                  comment: comment,
                  relatedPostId: widget.postId,
                  screenContext: widget.screenContext,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _message(String message) {
    return FutureBuilder(
      future: Future.delayed(const Duration(seconds: 2)),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Center(
            child: WidgetService().loadingCircle(color: Colors.cyan),
          );
        }
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 40),
              WidgetService().loadingCircle(),
              SizedBox(height: 20),
              Text(message),
              SizedBox(height: 20),
              FloatingActionButton.extended(
                icon: Icon(Icons.arrow_back),
                label: Text('Retour'),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void afficheSousCommentaire(int index) {
    setState(() {
      _commentsListToShow[index].showReplies =
          !_commentsListToShow[index].showReplies;
    });
  }
}
