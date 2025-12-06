import 'package:espace_famille/generated/l10n.dart';
import 'package:espace_famille/models/context_models.dart';
import 'package:espace_famille/models/food_models.dart';
import 'package:espace_famille/screens/food_screens/food_list_screen.dart';
import 'package:espace_famille/screens/screen_manager.dart';
import 'package:espace_famille/services/food_service.dart';
import 'package:espace_famille/utils/helpers.dart';
import 'package:espace_famille/utils/navigation_service.dart';
import 'package:espace_famille/widgets/buttons.dart';
import 'package:espace_famille/widgets/image_display.dart';
import 'package:espace_famille/widgets/message_display.dart';
import 'package:espace_famille/widgets/widget_service.dart';
import 'package:flutter/material.dart';

/// This class shows a liste of types of groceries
///  the first type is is the user's grocery
///  the second is the household's grocery
///  those types are showed using [_foodListInfoCard]
/// *

class FoodListByTypeScreen extends StatefulWidget {
  const FoodListByTypeScreen({super.key});

  @override
  State<FoodListByTypeScreen> createState() => _FoodListByTypeScreenState();
}

class _FoodListByTypeScreenState extends State<FoodListByTypeScreen> {
  @override
  Widget build(BuildContext context) {
    return FoodListScreenManager(screenToBuild: (screenManager) => buildBody(screenManager));
  }

  Future<void> _refreshFoodsListScreen() async {
    if (mounted) {
      setState(() {});
    }
  }

  Widget buildBody(ScreenContextMultipleHouseholds screenManager) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes listes par type'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      body: FutureBuilder<List<FoodListByType>>(
        future: FoodService().getFoodListByType(screenManager),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done || !snapshot.hasData) {
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.red.shade50, Colors.white],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Center(child: WidgetService().loadingCircle(color: Colors.redAccent)),
            );
          }

          if (snapshot.hasError) {
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.red.shade50, Colors.white],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: const Center(
                child: Icon(Icons.cloud_off, size: 72, color: Colors.redAccent),
              ),
            );
          }

          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.red.shade50, Colors.white],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: RefreshIndicator(
              onRefresh: () => _refreshFoodsListScreen(),
              color: Colors.redAccent,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                itemCount: snapshot.data!.length,
                itemBuilder: (_, i) {
                  return _foodListInfoCard(foodListByType: snapshot.data!, currentfoodListByType: snapshot.data![i]);
                },
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: WidgetService().navigationBar(context, 1, setState),
      floatingActionButton: !screenManager.connectionCheck
          ? MessageDisplay.displayMessageWithFAB('You are in offline mode')
          : null,
    );
  }

  Widget _foodListInfoCard({required List<FoodListByType> foodListByType, required FoodListByType currentfoodListByType}) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final hasItems = currentfoodListByType.foodList.isNotEmpty;
    final Color surfaceColor = isDarkMode ? Colors.black.withOpacity(0.5) : Colors.white;
    return GestureDetector(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [BoxShadow(color: Colors.red.withOpacity(0.15), blurRadius: 20, offset: const Offset(0, 10))],
          border: Border.all(color: Colors.redAccent.withOpacity(isDarkMode ? 0.3 : 0.18)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Colors.red.shade600, Colors.redAccent.shade200]),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.18), shape: BoxShape.circle),
                    child: const Icon(Icons.shopping_basket_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentfoodListByType.foodListTitleName,
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          hasItems ? '${currentfoodListByType.foodList.length} éléments à gérer' : 'Liste complétée',
                          style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                  hasItems
                      ? const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 18)
                      : const Icon(Icons.check_circle, color: Colors.white, size: 22),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: hasItems
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ...currentfoodListByType.foodList.map((element) => _buildFoodCard(element)).toList(),
                      ],
                    )
                  : Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(isDarkMode ? 0.25 : 0.08),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.favorite_rounded, color: Colors.redAccent, size: 22),
                          SizedBox(width: 8),
                          Text('Tout est prêt', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
      onTap: () {
        if (currentfoodListByType.foodListTitleName == 'My Grocery') {
          NavigationService.navigateTo(
            FoodListScreen(foodListByType: foodListByType, currentFoodList: currentfoodListByType),
          );
        } else {
          NavigationService.navigateTo(
            FoodListScreen(foodListByType: foodListByType, currentFoodList: currentfoodListByType),
          );
        }
      },
    );
  }

  Widget _buildFoodCard(Food food) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: isDarkMode ? Colors.white.withOpacity(0.06) : Colors.white,
        border: Border.all(color: Colors.redAccent.withOpacity(0.2)),
        boxShadow: [BoxShadow(color: Colors.red.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 6))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ImageDisplay(imageUrl: food.imgUrl, size: 42),
          ),
          const SizedBox(width: 14),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  food.name,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.red),
                ),
                const SizedBox(height: 4),
                Text(
                  Helpers().displayTimeDuration(food.dateAdded),
                  style: TextStyle(color: Colors.red.withOpacity(0.75), fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              //border: ,
              color: food.isPurchased ? Colors.redAccent.withOpacity(0.35) : Colors.red.withOpacity(0.9),
              shape: BoxShape.circle,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  food.quantity.toString(),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                Text(S.of(context).labelQuantityShorted, style: const TextStyle(fontSize: 8, color: Colors.white)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
