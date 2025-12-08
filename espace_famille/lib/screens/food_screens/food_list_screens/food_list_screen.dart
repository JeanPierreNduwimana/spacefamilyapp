import 'dart:async';
import 'package:espace_famille/generated/l10n.dart';
import 'package:espace_famille/models/context_models.dart';
import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/models/food_models.dart';
import 'package:espace_famille/screens/food_screens/add_food_dialog.dart';
import 'package:espace_famille/screens/food_screens/food_list_screens/dismissible_food_item.dart';
import 'package:espace_famille/screens/food_screens/food_list_screens/food_item.dart';
import 'package:espace_famille/screens/food_screens/food_list_screens/quick_add_food_item.dart';
import 'package:espace_famille/screens/food_screens/food_list_screens/selectable_food_item.dart';
import 'package:espace_famille/screens/household_screens/no_household_screen.dart';
import 'package:espace_famille/screens/member_screens/member_profile_screen.dart';
import 'package:espace_famille/screens/screen_manager.dart';
import 'package:espace_famille/services/food_service.dart';
import 'package:espace_famille/utils/helpers.dart';
import 'package:espace_famille/utils/navigation_service.dart';
import 'package:espace_famille/widgets/buttons.dart';
import 'package:espace_famille/widgets/image_display.dart';
import 'package:espace_famille/widgets/message_display.dart';
import 'package:espace_famille/widgets/shimmers_loading_state_handler.dart';
import 'package:espace_famille/widgets/widget_service.dart';
import 'package:flutter/material.dart';
import '../food_detail_dialog.dart';

class FoodListScreen extends StatefulWidget {
  final List<FoodListByType> foodListByType;
  final FoodListByType currentFoodList;
  const FoodListScreen({super.key, required this.foodListByType, required this.currentFoodList});

  @override
  State<FoodListScreen> createState() => _FoodListScreenState();
}

bool _isGroceriesLoading = false;
bool _listIsDescendingByDate = false;
bool? _listAscendingByPurchased;
bool _multipleSelectActivated = false;
bool _multipleSelectActionLoading = false;
List<Food> _selectedFoodList = [];
FoodListByType? _foodListToSwitchTo;

class _FoodListScreenState extends State<FoodListScreen> {
  @override
  void initState() {
    super.initState();
    _foodListToSwitchTo = null;
  }

  @override
  Widget build(BuildContext context) {
    final foodListToShow = _foodListToSwitchTo ?? widget.currentFoodList;

    if (foodListToShow.isUserFoodList) {
      return UserOnlyScreenManager(
        screenToBuild: (baseContext) {
          final foodContext = FoodsContext(
            ScreenContext(
              member: baseContext.member,
              // We use userId as householdId to show user's grocery list
              // Can be improved if there is a better way to solve this case
              household: Household(baseContext.member.id, 'name', 'code', 'imgUrl'),
              context: context,
              connectionCheck: baseContext.connectionCheck,
            ),
            foodListToShow.typeOfFoodList,
          );
          return buildScafford(foodContext, foodListToShow);
        },
      );
    } else {
      return ScreenManager(
        screenToBuild: (screenContext) =>
            buildScafford(FoodsContext(screenContext, foodListToShow.typeOfFoodList), foodListToShow),
      );
    }
  }

  Future<void> _setfoodPurchasedState({required FoodsContext foodsContext, required bool setToPurchased}) async {
    if (_selectedFoodList.isNotEmpty) {
      for (final food in _selectedFoodList) {
        if (food.isPurchased != setToPurchased) {
          await FoodService().setPurchasedFood(food: food, foodsContext: foodsContext);
        }
      }

      setState(() {
        _selectedFoodList = [];
        _multipleSelectActivated = false;
      });
    }
  }

  Widget buildScafford(FoodsContext foodsContext, FoodListByType foodListToShow) {
    return Scaffold(
      appBar: _foodListAppBar(foodsContext, foodListToShow),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.red.shade50, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: _bodyStreamBuilder(foodsContext, foodListToShow),
      ),
      bottomNavigationBar: WidgetService().navigationBar(context, 1, setState),
      floatingActionButton: _multipleSelectActivated
          ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _smallFAB(
                  onPressed: () async {
                    for (final food in _selectedFoodList) {
                      await FoodService().deleteFood(food: food, foodsContext: foodsContext);
                    }
                  },
                  foodsContext: foodsContext,
                  iconData: Icons.delete,
                  backgroundColor: Colors.redAccent.shade200,
                  foregroundColor: Colors.white,
                ),
                SizedBox(width: 24),
                _smallFAB(
                  onPressed: () async => _setfoodPurchasedState(foodsContext: foodsContext, setToPurchased: true),
                  foodsContext: foodsContext,
                  iconData: Icons.check,
                  backgroundColor: Colors.green.shade200,
                  foregroundColor: Colors.white,
                ),
                SizedBox(width: 24),
                _smallFAB(
                  onPressed: () async => _setfoodPurchasedState(foodsContext: foodsContext, setToPurchased: false),
                  foodsContext: foodsContext,
                  iconData: Icons.remove,
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.redAccent,
                ),
                SizedBox(width: 24),
                _smallFAB(
                  onPressed: () async {
                    setState(() {
                      _selectedFoodList = [];
                      _multipleSelectActionLoading = false;
                      _multipleSelectActivated = false;
                    });
                  },
                  foodsContext: foodsContext,
                  iconData: Icons.undo,
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.redAccent,
                ),
              ],
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _smallFAB({
    required Future<void> Function() onPressed,
    required FoodsContext foodsContext,
    required IconData iconData,
    required Color backgroundColor,
    required Color foregroundColor,
  }) {
    return FloatingActionButton.small(
      onPressed: _multipleSelectActionLoading
          ? null
          : () async {
              setState(() {
                _multipleSelectActionLoading = true;
              });
              await onPressed();
              setState(() {
                _selectedFoodList = [];
                _multipleSelectActivated = false;
                _multipleSelectActionLoading = false;
              });
            },
      backgroundColor: backgroundColor,
      child: _multipleSelectActionLoading ? WidgetService().loadingCircle(size: 20) : Icon(iconData, color: foregroundColor),
    );
  }

  Widget _bodyStreamBuilder(FoodsContext fooodsContext, FoodListByType foodListToShow) {
    return StreamBuilder<List<Food>>(
      stream: foodListToShow.foodListToStream,
      builder: (context, snapshot) {
        _isGroceriesLoading = snapshot.connectionState == ConnectionState.waiting;

        if (snapshot.hasError) {
          return Center(child: Text('Erreur: ${snapshot.error}'));
        }
        final foodList = snapshot.data ?? [];

        if (_isGroceriesLoading) {
          return Center(child: ShimmerLoadingState.shimmerGroceriesScreen(context));
        }

        final sortedfoodList = _sortFoodList(foodList);

        return _buildBody(fooodsContext, sortedfoodList, foodListToShow);
      },
    );
  }

  Widget _buildBody(FoodsContext foodsContext, List<Food> foodList, FoodListByType foodListToShow) {
    Future<void> onRefresh() async {
      setState(() {});
    }

    final allFoodSelected = _selectedFoodList.length == foodList.length;

    return RefreshIndicator(
      onRefresh: onRefresh,
      color: Colors.redAccent,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _foodListHeader(foodListToShow, foodList)),
          SliverToBoxAdapter(
            child: _multipleSelectActivated
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 6),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(color: Colors.red.withOpacity(0.12), blurRadius: 20, offset: const Offset(0, 10)),
                        ],
                        border: Border.all(color: Colors.redAccent.withOpacity(0.2)),
                      ),
                      child: MainButton(
                        backgroundColor: allFoodSelected ? Colors.white : Colors.redAccent,
                        foregroundColor: allFoodSelected ? Colors.redAccent : Colors.white,
                        onPressed: () async {
                          _selectedFoodList = [];

                          if (!allFoodSelected) {
                            _selectedFoodList.addAll(foodList);
                          }

                          setState(() {});
                        },
                        buttonLabel: allFoodSelected ? 'Déselectionner tout' : 'Selectionner tout',
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          SliverList(
            key: ValueKey(foodList.hashCode),
            delegate: SliverChildBuilderDelegate((context, index) {
              return _multipleSelectActivated
                  ? /*_selectableFoodItem(foodList[index])*/ SelectableFoodItem(
                      food: foodList[index],
                      selectedFoodList: _selectedFoodList,
                      onChangeSelect: (newValue) {
                        if (newValue != null) {
                          if (newValue) {
                            // if food card is selected we add it to the list
                            _selectedFoodList.add(foodList[index]);
                          } else {
                            // if food card is not selected we remove it to the list
                            // Here we are removing using a test to prevent
                            // scenarios where item is not found
                            _selectedFoodList.removeWhere((f) => f.id == foodList[index].id);
                          }
                          setState(() {});
                        }
                      },
                    )
                  : DismissibleFoodItem(
                      food: foodList[index],
                      foodsContext: foodsContext,
                      onLongPress: () {
                        setState(() {
                          _multipleSelectActivated = true;
                        });
                      },
                    );
            }, childCount: foodList.length),
          ),
          SliverToBoxAdapter(
            child: QuickAddFoodItem(isFoodListEmpty: foodList.isEmpty, foodsContext: foodsContext),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _foodListHeader(FoodListByType foodListToShow, List<Food> foodList) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final purchasedCount = foodList.where((element) => element.isPurchased).length;
    final DateTime? lastUpdated = foodList.isNotEmpty
        ? foodList.map((element) => element.dateAdded).reduce((a, b) => a.isAfter(b) ? a : b)
        : null;
    final String lastUpdatedLabel = lastUpdated != null ? Helpers().displayTimeDuration(lastUpdated) : S.of(context).groceriePageTitle;

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
      child: Container(
        decoration: BoxDecoration(
          color: isDarkMode ? Colors.black.withOpacity(0.4) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: Colors.red.withOpacity(0.12), blurRadius: 20, offset: const Offset(0, 12))],
          border: Border.all(color: Colors.redAccent.withOpacity(isDarkMode ? 0.3 : 0.16)),
        ),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Colors.red.shade600, Colors.redAccent.shade200]),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.16), shape: BoxShape.circle),
                    child: const Icon(Icons.restaurant_menu, color: Colors.white),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          foodListToShow.foodListTitleName,
                          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          S.of(context).groceriePageSubTitle,
                          style: TextStyle(color: Colors.white.withOpacity(0.9)),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.22),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.favorite, color: Colors.white, size: 18),
                        const SizedBox(width: 6),
                        Text(foodListToShow.isUserFoodList ? 'Famille' : 'Foyer', style: const TextStyle(color: Colors.white)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${foodList.length} éléments',
                          style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          purchasedCount == 0 ? S.of(context).groceriePageTitle : '$purchasedCount déjà achetés',
                          style: TextStyle(color: Colors.red.withOpacity(0.7)),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(isDarkMode ? 0.22 : 0.08),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.schedule, color: Colors.redAccent.shade200, size: 18),
                        const SizedBox(width: 8),
                        Text(lastUpdatedLabel, style: TextStyle(color: Colors.red.shade700)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _foodListAppBar(FoodsContext fooodsContext, FoodListByType foodListToShow) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.red,
      foregroundColor: Colors.white,
      automaticallyImplyLeading: false,
      titleSpacing: 12,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: PopupMenuButton<String>(
              onSelected: (selected) {
                if (selected == 'joinHousehold') {
                  NavigationService.navigateTo(NoHouseholdScreen());
                } else {
                  _foodListToSwitchTo = widget.foodListByType.firstWhere(
                    (g) => g.householdOrUserId == selected,
                    orElse: () {
                      return widget.currentFoodList;
                    },
                  );

                  setState(() {});
                }
              },
              itemBuilder: (context) {
                List<PopupMenuEntry<String>> entries = [];
                for (var foodList in widget.foodListByType) {
                  entries.add(
                    PopupMenuItem(
                      value: foodList.householdOrUserId,
                      child: Row(
                        children: [
                          ImageDisplay(imageUrl: foodList.relatedImgUrl, ovalShaped: true, size: 24),
                          const SizedBox(width: 10),
                          Text(foodList.foodListTitleName),
                        ],
                      ),
                    ),
                  );
                }

                //adding the last popUpMenu option
                entries.add(
                  PopupMenuItem(
                    value: 'joinHousehold',
                    child: Row(
                      children: const [
                        Icon(Icons.join_full, color: Colors.cyan),
                        SizedBox(width: 10),
                        Text('Join a household', style: TextStyle(color: Colors.cyan)),
                      ],
                    ),
                  ),
                );
                return entries;
              },
              icon: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        S.of(context).appBarGroceriePageTitle,
                        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      Builder(
                        builder: (_) {
                          if (foodListToShow.isUserFoodList) {
                            return _foodListTypeLabel("for me", color: Colors.white70);
                          } else {
                            return _foodListTypeLabel(foodListToShow.foodListTitleName, color: Colors.white70);
                          }
                        },
                      ),
                    ],
                  ),
                  const Icon(Icons.arrow_drop_down, color: Colors.white),
                ],
              ),
            ),
          ),
          Row(
            children: [
              GestureDetector(
                onTap: () async {
                  if (!_isGroceriesLoading) {
                    AddFoodDialog(context: context, foodsContext: fooodsContext).show();
                  }
                },
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: _isGroceriesLoading ? Colors.grey : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.add, color: _isGroceriesLoading ? Colors.white : Colors.red, size: 20),
                ),
              ),
              const SizedBox(width: 12),
              PopupMenuButton<String>(
                surfaceTintColor: Colors.white,
                onSelected: (value) {
                  // Action à exécuter selon l'option sélectionnée
                  if (!_isGroceriesLoading) {
                    if (value == 'Date') {
                      setState(() {
                        _listIsDescendingByDate = !_listIsDescendingByDate;
                      });
                    } else if (value == 'Achat') {
                      setState(() {
                        _listAscendingByPurchased = _listAscendingByPurchased == null ? true : !_listAscendingByPurchased!;
                      });
                    }
                  }
                },
                itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                  PopupMenuItem(
                    enabled: false,
                    child: Text(S.of(context).labelSortBy, style: const TextStyle(color: Colors.redAccent)),
                  ),
                  const PopupMenuItem<String>(
                    value: 'Date',
                    child: Text('Date', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  PopupMenuItem<String>(
                    value: 'Achat',
                    child: Text(S.of(context).labelAchat, style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
                icon: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Text(
                        S.of(context).labelSort,
                        style: TextStyle(
                          fontSize: 14,
                          color: _isGroceriesLoading ? Colors.white54 : Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Icon(Icons.sort, color: _isGroceriesLoading ? Colors.white54 : Colors.white),
                    ],
                  ),
                ), // Icône à trois points
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: () {
                  if (!_isGroceriesLoading) {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const MemberProfileScreen()));
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withOpacity(0.7)),
                  ),
                  child: SizedBox(
                    height: 34,
                    width: 34,
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/cat_profile_img.jpg',
                        semanticLabel: 'Image du profil',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Food> _sortFoodList(List<Food> foodList) {
    foodList = Helpers().sortThisList(foodList, sortBy: (g) => g.dateAdded, ascending: _listIsDescendingByDate);

    if (_listAscendingByPurchased != null) {
      foodList = Helpers().sortThisList(foodList, sortBy: (g) => g.isPurchased, ascending: _listAscendingByPurchased!);
    }

    return foodList;
  }

  Widget _foodListTypeLabel(String label, {Color? color}) {
    return Row(
      children: [
        Icon(Icons.fastfood, color: color ?? Colors.redAccent, size: 12),
        SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(color: color ?? Colors.redAccent, fontSize: 12, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}
