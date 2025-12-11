import 'package:espace_famille/models/context_models.dart';
import 'package:espace_famille/models/posts_models.dart';
import 'package:espace_famille/screens/posts_screens/post_card.dart';
import 'package:espace_famille/screens/posts_screens/posts_screen.dart';
import 'package:espace_famille/screens/posts_screens/comment_card.dart';
import 'package:espace_famille/services/posts_services.dart';
import 'package:espace_famille/utils/navigation_service.dart';
import 'package:espace_famille/widgets/shared_app_bar.dart';
import 'package:espace_famille/widgets/shimmers_loading_state_handler.dart';
import 'package:espace_famille/widgets/widget_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

WidgetService _designService = WidgetService();
bool isloading = false;

class PostCommentsScreen extends StatefulWidget {
  final String postId;
  final ScreenContext screenContext;
  const PostCommentsScreen({super.key, required this.postId, required this.screenContext});

  @override
  State<PostCommentsScreen> createState() => _PostCommentsScreenState();
}

class _PostCommentsScreenState extends State<PostCommentsScreen> {
  final MaterialColor _sreenColor = Colors.red;
  final ScrollController _scrollController = ScrollController();
  List<Comment> _mainCommentsToShow = [];

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: SharedAppBar(title: 'Commentaires', titleColor: _sreenColor),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.red.shade50, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ShimmerLoadingState(
          loadingTriggerValue: isloading,
          shimmerToShow: ShimmerToShow.postCommentsShimmer,
          widgetToShow: () => buildBody(),
        ),
      ),
      bottomNavigationBar: _designService.navigationBar(context, 2, setState),
    );
  }

  Widget buildBody() {
    return StreamBuilder<Post>(
      stream: PostsService().streamSinglePost(widget.screenContext.household.id, widget.postId),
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

    return RefreshIndicator(
      onRefresh: _onRefresh,
      color: _sreenColor,
      child: StreamBuilder<List<Comment>>(
        stream: PostsService().streamComments(householdId: widget.screenContext.household.id, relatedPostId: widget.postId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return CustomScrollView(
              controller: _scrollController,
              slivers: [
                SliverToBoxAdapter(
                  child: PostCard(
                    post: streamedPost,
                    isDarkMode: isDarkMode,
                    onPostDeleted: () {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      } else {
                        NavigationService.navigateTo(PostsScreen(), navType: NavType.pushReplacement);
                      }
                    },
                    screenContext: widget.screenContext,
                  ),
                ),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _message(
                    'Chargement des commentaires... \n \n'
                    'Si le chargement persiste, veuillez revenir en arrière et recharger le post.',
                  ),
                ),
              ],
            );
          }

          final streamedComments = snapshot.data ?? [];

          //adding the main comments only, so we can replies comments to every comment related
          _mainCommentsToShow = streamedComments.where((c) => c.replyingTo == widget.postId).toList();

          //adding replies on every related comment
          for (Comment mainComment in _mainCommentsToShow) {
            mainComment.replies = streamedComments.where((c) => c.replyingTo == mainComment.id).toList();
            mainComment.replyCount = mainComment.replies.length;
          }

          return CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: PostCard(
                    post: streamedPost,
                    isDarkMode: isDarkMode,
                    onPostDeleted: () {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      } else {
                        NavigationService.navigateTo(PostsScreen(), navType: NavType.pushReplacement);
                      }
                    },
                    screenContext: widget.screenContext,
                  ),
                ),
              ),

              // Bloc de commentaires en dessous (design conservé)
              SliverToBoxAdapter(child: _buildCommentsList(isDarkMode)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCommentsList(bool isDarkMode) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.black26 : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12, offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.chat_bubble_outline, color: _sreenColor.shade300),
              const SizedBox(width: 8),
              Text(
                '${_getCommentCount()} Commentaires',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _sreenColor.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('Espace famille', style: TextStyle(color: _sreenColor.shade600)),
              ),
            ],
          ),
          if (MediaQuery.of(context).viewInsets.bottom == 0)
            Divider(thickness: 1, color: Colors.grey[300], height: 20),

          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _mainCommentsToShow.length,
            itemBuilder: (BuildContext context, int index) {
              final comment = _mainCommentsToShow[index];
              return CommentCard(comment: comment, relatedPostId: widget.postId, screenContext: widget.screenContext);
            },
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
          return Center(child: WidgetService().loadingCircle(color: _sreenColor));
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

  int _getCommentCount() {
    int count = _mainCommentsToShow.length;
    for (final c in _mainCommentsToShow) {
      count += c.replies.length;
    }

    return count;
  }

  void afficheSousCommentaire(int index) {
    setState(() {
      _mainCommentsToShow[index].showReplies = !_mainCommentsToShow[index].showReplies;
    });
  }

  Future<void> _onRefresh() async {
    setState(() {});
  }
}
