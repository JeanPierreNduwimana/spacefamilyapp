import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/screens/posts_screens/post_comments_screen.dart';
import 'package:espace_famille/screens/posts_screens/post_widget_dialogs.dart';
import 'package:espace_famille/screens/posts_screens/posts_widget_post_card.dart';
import 'package:espace_famille/screens/screen_manager.dart';
import 'package:espace_famille/services/posts_services.dart';
import 'package:espace_famille/utils/navigation_service.dart';
import 'package:espace_famille/widgets/shared_app_bar.dart';
import 'package:espace_famille/widgets/shimmers_loading_state_handler.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:espace_famille/generated/l10n.dart';
import 'package:espace_famille/widgets/widget_service.dart';

class PostsScreen extends StatefulWidget {
  const PostsScreen({super.key});

  @override
  State<PostsScreen> createState() => _PostsScreenState();
}

class _PostsScreenState extends State<PostsScreen> {
  List<Annonce> _postsListToShow = [];
  bool _isPostsListloading = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _onRefresh() async {
    if (!_isPostsListloading) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScreenManager(
      screenToBuild: (user, householdId) => Scaffold(
        appBar: SharedAppBar(
            title: S.of(context).appBarHomePageTitle, titleColor: Colors.cyan),
        body: StreamBuilder<List<Annonce>>(
          stream: PostsService().streamPosts(householdId),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(child: Text('Erreur: ${snapshot.error}'));
            }

            _isPostsListloading =
                snapshot.connectionState == ConnectionState.waiting;

            _postsListToShow = snapshot.data ?? [];

            if (_isPostsListloading) {
              return Center(
                child: ShimmersLoadingStateHandler.shimmerPostsScreen(context),
              );
            }

            if (_postsListToShow.isEmpty) {
              return const Center(child: Text('Aucun produit trouvé.'));
            }

            return buildBody(householdId, user.uid);
          },
        ),
        bottomNavigationBar:
            WidgetService().navigationBar(context, 2, setState),
        floatingActionButton: FloatingActionButton(
          backgroundColor:
              _isPostsListloading ? Colors.grey : Colors.cyan.shade400,
          foregroundColor: Colors.white,
          onPressed: () {
            if (!_isPostsListloading) {
              PostWidgetDialogs(user.uid)
                  .dialogCreateOrEditPost(context, null, null, householdId);
            }
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Widget buildBody(String householdId, currentUserId) {
    return RefreshIndicator(
      onRefresh: _onRefresh,
      color: Colors.cyan,
      child: ListView.builder(
        itemCount: _postsListToShow.length,
        itemBuilder: (BuildContext context, int index) {
          final post = _postsListToShow[index];
          return GestureDetector(
            onTap: () => NavigationService.navigateTo(PostCommentsScreen(
                annonceId: post.id,
                householdId: householdId,
                currentUserId: currentUserId)),
            child: PostCard(
                isDarkMode: Theme.of(context).brightness == Brightness.dark,
                annonce: post,
                householdId: householdId,
                currentUserId: currentUserId),
          );
        },
      ),
    );
  }
}
