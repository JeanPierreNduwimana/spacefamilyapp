import 'package:espace_famille/models/context_models.dart';
import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/models/posts_models.dart';
import 'package:espace_famille/screens/household_screens/no_household_screen.dart';
import 'package:espace_famille/screens/household_screens/household_profile_screen.dart';
import 'package:espace_famille/screens/posts_screens/dialog_create_edit_post.dart';
import 'package:espace_famille/screens/posts_screens/post_card.dart';
import 'package:espace_famille/screens/posts_screens/post_comments_screen.dart';
import 'package:espace_famille/screens/screen_manager.dart';
import 'package:espace_famille/services/posts_services.dart';
import 'package:espace_famille/utils/navigation_service.dart';
import 'package:espace_famille/widgets/image_display.dart';
import 'package:espace_famille/widgets/shared_app_bar.dart';
import 'package:espace_famille/widgets/shimmers_loading_state_handler.dart';
import 'package:espace_famille/widgets/widget_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PostsScreen extends StatefulWidget {
  const PostsScreen({super.key});

  @override
  State<PostsScreen> createState() => _PostsScreenState();
}

class _PostsScreenState extends State<PostsScreen> {
  List<Post> _postsListToShow = [];
  bool _isPostsListloading = false;
  final MaterialColor _screenColor = Colors.red;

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
    return PostsScreenManager(
      screenToBuild: (screenContext) {
        screenContext.currentHousehold ??= screenContext.households[0];
        return Scaffold(
          appBar: _getAppBar(screenContext),
          body: _widgetStreamBuilder(screenContext),
          bottomNavigationBar: WidgetService().navigationBar(context, 2, setState),
          floatingActionButton: FloatingActionButton(
            backgroundColor: _isPostsListloading ? Colors.grey : _screenColor.shade400,
            foregroundColor: Colors.white,
            onPressed: () {
              if (!_isPostsListloading) {
                DialogCreateEditPost(screenContext: ScreenContext.getFrom(screenContext)).show();
              }
            },
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  Widget _widgetStreamBuilder(ScreenContextMultipleHouseholds screenContext) {
    return Container(
      color: Colors.white,
      child: StreamBuilder<List<Post>>(
        stream: PostsService().streamPosts(screenContext.currentHousehold!.id),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Erreur: ${snapshot.error}'));
          }

          _isPostsListloading = snapshot.connectionState == ConnectionState.waiting;

          _postsListToShow = snapshot.data ?? [];

          if (_isPostsListloading) {
            return Center(child: ShimmerLoadingState.shimmerPostsScreen(context));
          }

          if (_postsListToShow.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.chat_bubble_outline, color: _screenColor.shade400, size: 48),
                  const SizedBox(height: 12),
                  Text(
                    'Rien à partager pour le moment',
                    style: TextStyle(color: Colors.grey.shade800, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  const Text('Commencez une conversation familiale pour voir vos posts ici.'),
                ],
              ),
            );
          }

          return buildBody(screenContext);
        },
      ),
    );
  }

  Widget buildBody(ScreenContextMultipleHouseholds screenContext) {
    return RefreshIndicator(
      onRefresh: _onRefresh,
      color: _screenColor,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 12),
        separatorBuilder: (_, __) => const SizedBox(height: 4),
        itemCount: _postsListToShow.length,
        itemBuilder: (BuildContext context, int index) {
          final post = _postsListToShow[index];
          return GestureDetector(
            onTap: () => NavigationService.navigateTo(
              PostCommentsScreen(postId: post.id, screenContext: ScreenContext.getFrom(screenContext)),
            ),
            child: PostCard(
              isDarkMode: Theme.of(context).brightness == Brightness.dark,
              post: post,
              screenContext: ScreenContext.getFrom(screenContext),
            ),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _getAppBar(ScreenContextMultipleHouseholds screenContext) {
    return SharedAppBar(
      backgroundColor: _screenColor,
      widgetTitle: PopupMenuButton<Household>(
        onSelected: (selected) {
          if (screenContext.currentHousehold! != selected) {
            setState(() {
              screenContext.currentHousehold = selected;
            });
          }
        },
        itemBuilder: (context) {
          List<PopupMenuEntry<Household>> entries = [];
          for (var household in screenContext.households) {
            entries.add(
              PopupMenuItem(
                value: household,
                child: Row(
                  children: [
                    ImageDisplay(imageUrl: household.imgUrl, ovalShaped: true, size: 24),
                    SizedBox(width: 10),
                    Text(household.name),
                  ],
                ),
              ),
            );
          }

          //adding the last popUpMenu option
          entries.add(
            PopupMenuItem(
              onTap: () {
                NavigationService.navigateTo(NoHouseholdScreen());
              },
              child: Row(
                children: [
                  Icon(Icons.join_full, color: _screenColor),
                  SizedBox(width: 10),
                  Text('Join a household', style: TextStyle(color: _screenColor)),
                ],
              ),
            ),
          );
          return entries;
        },
        icon: Row(
          children: [
            ImageDisplay(imageUrl: screenContext.currentHousehold!.imgUrl, ovalShaped: true, size: 24),
            SizedBox(width: 6),
            Text(
              'Family Space',
              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Icon(Icons.arrow_drop_down, color: Colors.white),
          ],
        ),
      ),
      currentMember: screenContext.member,
      connectionState: screenContext.connectionCheck,
      extraActions: [
        IconButton(
          onPressed: () {
            NavigationService.navigateTo(
              HouseholdProfileScreen(household: screenContext.currentHousehold ?? screenContext.households.first),
            );
          },
          icon: const Icon(Icons.home_work_outlined, color: Colors.white),
        ),
      ],
    );
  }
}
