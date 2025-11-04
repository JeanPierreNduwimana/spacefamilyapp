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

class GroceryListByTypeScreen extends StatefulWidget {
  const GroceryListByTypeScreen({super.key});

  @override
  State<GroceryListByTypeScreen> createState() =>
      _GroceryListByTypeScreenState();
}

class _GroceryListByTypeScreenState extends State<GroceryListByTypeScreen> {
  @override
  Widget build(BuildContext context) {
    return ScreenManagerMultipleHouseholds(
        screenToBuild: (screenManager) => buildBody(screenManager),
        applyGroceryListCase: true);
  }

  Future<void> _refreshGroceryScreen() async {
    setState(() {});
  }

  Widget buildBody(ScreenContextMultipleHouseholds screenManager) {
    return Scaffold(
      body: FutureBuilder<List<List<Food>>>(
          future: GroceriesService().getGroceryListByType(screenManager),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done ||
                !snapshot.hasData) {
              return Center(
                  child: WidgetService().loadingCircle(color: Colors.cyan));
            }

            if (snapshot.hasError) {
              return Center(child: Text('Error Error'));
            }

            return RefreshIndicator(
              onRefresh: () => _refreshGroceryScreen(),
              color: Colors.redAccent,
              child: Padding(
                padding: EdgeInsets.only(top: 24),
                child: ListView.builder(
                    itemCount: snapshot.data!.length,
                    itemBuilder: (_, i) {
                      final currentHousehold = i > 0
                          ? screenManager.households[i - 1]
                          : screenManager.households[0];

                      return _groceryListInfoCard(
                          i == 0 ? 'My Grocery' : currentHousehold.name,
                          snapshot.data![i].take(3).toList(),
                          screenManager.user.uid,
                          currentHousehold.id);
                    }),
              ),
            );
          }),
      bottomNavigationBar: WidgetService().navigationBar(context, 1, setState),
    );
  }

  Widget _groceryListInfoCard(String cardTitle, List<Food> groceryList,
      String userId, String currentHouseholdId) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16), // coins arrondis
        ),
        margin: const EdgeInsets.all(16),
        color: isDarkMode ? Colors.grey.withOpacity(0.1) : Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      cardTitle,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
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
                        : SizedBox.shrink(),
                  ],
                ),
              ),
              SizedBox(width: 16),
              Icon(Icons.arrow_forward_ios)
            ],
          ),
        ),
      ),
      onTap: () {
        if (cardTitle == 'My Grocery') {
          NavigationService.navigateTo(GroceryListScreen(
            grocetyToStream: GroceriesService().streamUserGrocery(userId),
            typeOfGroceryList: TypeOfGroceryList.userGrocery,
          ));
        } else {
          NavigationService.navigateTo(GroceryListScreen(
              grocetyToStream: GroceriesService()
                  .streamHouseholdGrocery(userId, currentHouseholdId),
              typeOfGroceryList: TypeOfGroceryList.housholdGrocery));
        }
      },
    );
  }

  Widget _buildFoodCard(Food food) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: isDarkMode ? Colors.black : Colors.grey.withOpacity(0.1),
      ),
      child: Row(
        children: [
          ImageDisplay(imageUrl: food.imgUrl, size: 40),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  food.name,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(Helpers().displayTimeDuration(food.dateAdded)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              //border: ,
              color: food.isPurchased
                  ? Colors.grey.withOpacity(0.3)
                  : Colors.red.withOpacity(0.6),
              shape: BoxShape.circle,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  food.quantity.toString(),
                  style: TextStyle(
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
