import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ShimmerLoadingState extends StatelessWidget {
  final bool loadingTriggerValue;
  final ShimmerToShow shimmerToShow;
  final Widget Function() widgetToShow;
  const ShimmerLoadingState(
      {super.key,
      required this.loadingTriggerValue,
      required this.shimmerToShow,
      required this.widgetToShow});

  @override
  Widget build(BuildContext context) {
    if (loadingTriggerValue) {
      return getShimmerToShow(context);
    }
    return widgetToShow();
  }

  Widget getShimmerToShow(BuildContext context) {
    switch (shimmerToShow) {
      case ShimmerToShow.homePageShimmer:
        return shimmerHomePageScreen(context);
      case ShimmerToShow.postsShimmer:
        return shimmerPostsScreen(context);
      case ShimmerToShow.postCommentsShimmer:
        return shimmerPostCommentsScreen(context);
      case ShimmerToShow.groceriesShimmer:
        return shimmerGroceriesScreen(context);
      case ShimmerToShow.tasksShimmer:
        return shimmerTasksScreen(context);
      case ShimmerToShow.memberProfileShimmer:
        return shimmerMemberProfileScreen(context);
      case ShimmerToShow.tasksRatingsShimmer:
        return shimmerTasksRatingsScreen(context);
    }
  }

  Widget shimmerHomePageScreen(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Shimmer.fromColors(
      baseColor: isDarkMode ? Colors.black54 : Colors.grey.shade300,
      highlightColor: isDarkMode ? Colors.black : Colors.grey.shade100,
      enabled: true,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              // Exemple de titre shimmer
              Container(
                margin: const EdgeInsets.only(top: 32, bottom: 4),
                height: 28,
                width: double.infinity,
                color: Colors.grey[300],
              ),
              // Exemple de bloc shimmer
              Container(
                height: 400,
                margin: const EdgeInsets.only(top: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.grey[300],
                ),
              ),
              // Un autre titre shimmer
              Container(
                margin: const EdgeInsets.only(top: 32, bottom: 16),
                height: 28,
                width: double.infinity,
                color: Colors.grey[300],
              ),
              // Deux colonnes shimmer
              SizedBox(
                height: 200,
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: Colors.grey[300],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: Colors.grey[300],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Exemple d'une autre section shimmer
              Container(
                height: 200,
                margin: const EdgeInsets.only(top: 32, bottom: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.grey[300],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget generate({required Widget child}) {
    return Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        enabled: true,
        child: child);
  }

  static Widget shimmerPostsScreen(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Shimmer.fromColors(
      baseColor: isDarkMode ? Colors.black54 : Colors.grey.shade300,
      highlightColor: isDarkMode ? Colors.black : Colors.grey.shade100,
      enabled: true,
      child: ListView.builder(
        itemCount: 5,
        itemBuilder: (context, index) {
          return Container(
            height: 200,
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(10),
            ),
          );
        },
      ),
    );
  }

  Widget shimmerPostCommentsScreen(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Shimmer.fromColors(
      baseColor: isDarkMode ? Colors.black54 : Colors.grey.shade300,
      highlightColor: isDarkMode ? Colors.black : Colors.grey.shade100,
      enabled: true,
      child: Column(
        children: [
          Container(
            height: 200,
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          )
        ],
      ),
    );
  }

  static Widget shimmerGroceriesScreen(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDarkMode ? Colors.black54 : Colors.grey.shade300,
      highlightColor: isDarkMode ? Colors.black : Colors.grey.shade100,
      enabled: true,
      child: ListView.builder(
        itemCount: 6,
        itemBuilder: (context, index) {
          return index == 0
              ? const SizedBox(
                  height: 210,
                )
              : Container(
                  height: 90,
                  margin:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                );
        },
      ),
    );
  }

  Widget shimmerTasksScreen(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Shimmer.fromColors(
      baseColor: isDarkMode ? Colors.black54 : Colors.grey.shade300,
      highlightColor: isDarkMode ? Colors.black : Colors.grey.shade100,
      enabled: true,
      child: ListView.builder(
        itemCount: 6,
        itemBuilder: (context, index) {
          return index == 0
              ? const SizedBox(
                  height: 210,
                )
              : Container(
                  height: 150,
                  margin:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                );
        },
      ),
    );
  }

  Widget shimmerMemberProfileScreen(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Shimmer.fromColors(
      baseColor: isDarkMode ? Colors.black54 : Colors.grey.shade300,
      highlightColor: isDarkMode ? Colors.black : Colors.grey.shade100,
      enabled: true,
      child: ListView.builder(
        itemCount: 6,
        itemBuilder: (context, index) {
          return index == 0
              ? Container(
                  height: 240,
                  margin: const EdgeInsets.only(
                      top: 24, left: 8, right: 8, bottom: 40),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                )
              : Container(
                  height: 100,
                  margin:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                );
        },
      ),
    );
  }

  Widget shimmerTasksRatingsScreen(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Shimmer.fromColors(
      baseColor: isDarkMode ? Colors.black54 : Colors.grey.shade300,
      highlightColor: isDarkMode ? Colors.black : Colors.grey.shade100,
      enabled: true,
      child: ListView.builder(
        itemCount: 6,
        itemBuilder: (context, index) {
          return index == 0
              ? const SizedBox(
                  height: 180,
                )
              : Container(
                  height: 150,
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                );
        },
      ),
    );
  }
}

enum ShimmerToShow {
  homePageShimmer,
  postsShimmer,
  postCommentsShimmer,
  groceriesShimmer,
  tasksShimmer,
  memberProfileShimmer,
  tasksRatingsShimmer
}
