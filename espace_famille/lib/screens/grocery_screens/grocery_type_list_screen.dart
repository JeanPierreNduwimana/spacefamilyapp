import 'package:espace_famille/generated/l10n.dart';
import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/screens/grocery_screens/grocery_list_screen.dart';
import 'package:espace_famille/screens/screen_manager.dart';
import 'package:espace_famille/services/groceries_service.dart';
import 'package:espace_famille/utils/navigation_service.dart';
import 'package:espace_famille/utils/helpers.dart';
import 'package:espace_famille/widgets/image_display.dart';
import 'package:espace_famille/widgets/widget_service.dart';
import 'package:flutter/material.dart';

/// This class shows a liste of types of groceries
///  the first type is is the user's grocery
///  the second is the household's grocery
///  those types are showed using [_groceryListInfoCard]
/// *

class GroceryTypeListScreen extends StatefulWidget {
  const GroceryTypeListScreen({super.key});

  @override
  State<GroceryTypeListScreen> createState() => _GroceryTypeListScreenState();
}

class _GroceryTypeListScreenState extends State<GroceryTypeListScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return ScreenManagerMultipleHouseholds(
        screenToBuild: (user, currentHousehold, households) =>
            buildBody(user.uid, households, isDarkMode));
  }

  Future<void> _refreshGroceryScreen() async {
    setState(() {});
  }

  Widget buildBody(
      String userId, List<Household> households, bool isDarkMode) {
    return Scaffold(
      backgroundColor: isDarkMode ? Colors.black : Colors.grey.shade50,
      body: FutureBuilder<List<List<Food>>>(
        future: GroceriesService().getGroceryList(userId, households),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done ||
              !snapshot.hasData) {
            return Center(
                child: WidgetService().loadingCircle(color: Colors.redAccent));
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error Error'));
          }

          return SafeArea(
            child: RefreshIndicator(
              onRefresh: () => _refreshGroceryScreen(),
              color: Colors.redAccent,
              child: ListView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                children: [
                  _buildHeaderSection(),
                  const SizedBox(height: 18),
                  ...List.generate(snapshot.data!.length, (i) {
                    final currentHousehold =
                        i > 0 ? households[i - 1] : households[0];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _groceryListInfoCard(
                          i == 0 ? 'My Grocery' : currentHousehold.name,
                          snapshot.data![i].take(3).toList(),
                          userId,
                          currentHousehold.id,
                          isDarkMode),
                    );
                  }),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: WidgetService().navigationBar(context, 1, setState),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Colors.red, Colors.redAccent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.redAccent.withOpacity(0.2),
              blurRadius: 18,
              offset: const Offset(0, 8),
            )
          ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Icon(Icons.family_restroom, color: Colors.white70, size: 28),
              Icon(Icons.favorite, color: Colors.white70, size: 22),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Listes de courses',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Retrouve rapidement tes listes personnelles et celles de la famille.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _groceryListInfoCard(String cardTitle, List<Food> groceryList,
      String userId, String householdId, bool isDarkMode) {
    final cardColor = isDarkMode ? Colors.white10 : Colors.white;
    final titleColor = isDarkMode ? Colors.white : Colors.black87;
    final emptyColor = isDarkMode ? Colors.white70 : Colors.black54;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        if (cardTitle == 'My Grocery') {
          NavigationService.navigateTo(GroceryListScreen(
            grocetyToStream: GroceriesService().streamUserGrocery(userId),
            typeOfGroceryList: TypeOfGroceryList.userGrocery,
          ));
        } else {
          NavigationService.navigateTo(GroceryListScreen(
              grocetyToStream: GroceriesService()
                  .streamHouseholdGrocery(userId, householdId),
              typeOfGroceryList: TypeOfGroceryList.housholdGrocery));
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.redAccent.withOpacity(0.08),
              blurRadius: 14,
              offset: const Offset(0, 8),
            )
          ],
          border: Border.all(
            color: Colors.redAccent.withOpacity(0.35),
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Colors.red, Colors.redAccent],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.redAccent.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    )
                  ],
                ),
                child: const Icon(
                  Icons.shopping_basket_rounded,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                      child: Text(
                        cardTitle,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: titleColor,
                        ),
                      ),
                    ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: Colors.redAccent.withOpacity(0.4),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.group,
                                color: Colors.redAccent.shade100,
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${groceryList.length} items',
                                style: const TextStyle(
                                    color: Colors.redAccent,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                    groceryList.isNotEmpty
                        ? Column(
                            children: [
                              const SizedBox(height: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 12,
                                children: groceryList
                                    .map((element) => _buildFoodCard(element))
                                    .toList(),
                              )
                            ],
                          )
                        : const Padding(
                            padding: EdgeInsets.only(top: 10),
                            child: Text(
                              'Aucun élément pour le moment.',
                              style: TextStyle(
                                color: emptyColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              const Icon(Icons.chevron_right, color: Colors.redAccent),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFoodCard(Food food) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final foodTitleColor = isDarkMode ? Colors.white : Colors.black87;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.white10 : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.redAccent.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.redAccent.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: Row(
        children: [
          ImageDisplay(imageUrl: food.imgUrl, size: 42),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  food.name,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: foodTitleColor),
                ),
                const SizedBox(height: 4),
                Text(
                  Helpers().displayTimeDuration(food.dateAdded),
                  style: TextStyle(
                    color: Colors.redAccent.withOpacity(0.8),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  food.isPurchased
                      ? Colors.red.withOpacity(0.25)
                      : Colors.red,
                  food.isPurchased
                      ? Colors.redAccent.withOpacity(0.3)
                      : Colors.redAccent,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  food.quantity.toString(),
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
                Text(
                  S.of(context).labelQuantityShorted,
                  style: const TextStyle(fontSize: 8, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
