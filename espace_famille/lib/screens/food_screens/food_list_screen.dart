import 'dart:async';

import 'package:espace_famille/generated/l10n.dart';
import 'package:espace_famille/models/context_models.dart';
import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/models/food_models.dart';
import 'package:espace_famille/screens/food_screens/add_food_dialog.dart';
import 'package:espace_famille/screens/household_screens/no_household_screen.dart';
import 'package:espace_famille/screens/member_screens/member_profile_screen.dart';
import 'package:espace_famille/screens/screen_manager.dart';
import 'package:espace_famille/services/food_service.dart';
import 'package:espace_famille/utils/error_handling.dart';
import 'package:espace_famille/utils/form_controllers.dart';
import 'package:espace_famille/utils/helpers.dart';
import 'package:espace_famille/utils/navigation_service.dart';
import 'package:espace_famille/widgets/buttons.dart';
import 'package:espace_famille/widgets/clickable_image_display.dart';
import 'package:espace_famille/widgets/image_display.dart';
import 'package:espace_famille/widgets/message_display.dart';
import 'package:espace_famille/widgets/shimmers_loading_state_handler.dart';
import 'package:espace_famille/widgets/widget_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'food_detail_dialog.dart';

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
bool _multipleDeleteLoadingState = false;
bool _multipleValidateLoadingState = false;
List<Food> _selectedFoodList = [];
Timer? _timer;
FoodListByType? _foodListToSwitchTo;

class _FoodListScreenState extends State<FoodListScreen> {
  @override
  void initState() {
    super.initState();
    _foodListToSwitchTo = null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final foodListToShow = _foodListToSwitchTo ?? widget.currentFoodList;

    if (foodListToShow.isUserFoodList) {
      return UserOnlyScreenManager(
        screenToBuild: (baseContext) => buildScafford(
          FoodsContext(
            ScreenContext(
              member: baseContext.member,
              // We use userId as householdId to show user's grocery list
              // Can be improved if there is a better way to solve this case
              household: Household(baseContext.member.id, 'name', 'code', 'imgUrl'),
              context: context,
              connectionCheck: baseContext.connectionCheck,
            ),
            foodListToShow.typeOfFoodList,
          ),
          foodListToShow,
        ),
      );
    } else {
      return ScreenManager(
        screenToBuild: (screenContext) =>
            buildScafford(FoodsContext(screenContext, foodListToShow.typeOfFoodList), foodListToShow),
      );
    }
  }

  Future<void> _setfoodPurchasedState({required FoodsContext foodsContext, required bool setToPurchased}) async {
    if (!_multipleDeleteLoadingState && _selectedFoodList.isNotEmpty) {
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
      body: _bodyStreamBuilder(foodsContext, foodListToShow),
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
      onPressed: () async {
        setState(() {
          _multipleDeleteLoadingState = true;
        });
        await onPressed();
        setState(() {
          _selectedFoodList = [];
          _multipleSelectActivated = false;
          _multipleDeleteLoadingState = false;
        });
      },
      backgroundColor: backgroundColor,
      child: _multipleDeleteLoadingState ? WidgetService().loadingCircle(size: 20) : Icon(iconData, color: foregroundColor),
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

        return buildBody(fooodsContext, sortedfoodList);
      },
    );
  }

  Widget buildBody(FoodsContext fooodsContext, List<Food> foodList) {
    Future<void> onRefresh() async {
      _timer?.cancel();
      _timer = null;
      setState(() {});
    }

    final allFoodSelected = _selectedFoodList.length == foodList.length;

    return RefreshIndicator(
      onRefresh: onRefresh,
      color: Colors.redAccent,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _foodListHeader()),
          SliverToBoxAdapter(
            child: _multipleSelectActivated
                ? Padding(
                    padding: EdgeInsets.only(left: 100, right: 100, bottom: 10),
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
                  )
                : SizedBox.shrink(),
          ),
          SliverList(
            key: ValueKey(foodList.hashCode),
            delegate: SliverChildBuilderDelegate((context, index) {
              return _multipleSelectActivated
                  ? _selectableFoodItem(foodList[index])
                  : _dismissibleFoodItem(foodList[index], fooodsContext);
            }, childCount: foodList.length),
          ),
          SliverToBoxAdapter(child: _quickAddFoodItem(foodList.isEmpty, fooodsContext)),
          SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _foodListHeader() {
    return Container(
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          const SizedBox(height: 32),
          const Icon(Icons.dinner_dining, color: Colors.redAccent, size: 54),
          const SizedBox(height: 32),
          Text(
            S.of(context).groceriePageTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          Text(S.of(context).groceriePageSubTitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _quickAddFoodItem(bool isFoodListEmpty, FoodsContext foodsContext) {
    bool quickAddLoadingState = false;
    bool quickAddActive = false;
    int secondsRemaining = 20;
    _timer = null;
    final foodNameFormKey = GlobalKey<FormState>();
    FormController().clearAllControllers();
    FormController.quantite_aliment_controller.text = '0';

    return StatefulBuilder(
      builder: (context, quickAddState) {
        if (quickAddActive) {
          if (_timer == null) {
            _timer = Timer.periodic(const Duration(seconds: 1), (tick) {
              if (secondsRemaining > 0) {
                quickAddState(() {
                  secondsRemaining--;
                });
              } else {
                tick.cancel();
                _timer?.cancel();
                quickAddState(() {
                  _timer = null;
                  quickAddActive = false;
                });
              }
            });
          } else {
            quickAddState(() {});
          }
        }
        return Column(
          children: [
            SizedBox(height: 12),
            isFoodListEmpty
                ? Column(
                    children: [
                      const Center(child: Text('Votre liste d\'épicerie est vide.')),
                      SizedBox(height: 20),
                    ],
                  )
                : SizedBox.shrink(),
            GestureDetector(
              onTap: () {
                quickAddActive = !quickAddActive;
                if (quickAddActive) {
                  secondsRemaining = 20;
                }
                quickAddState(() {});
              },
              child: Container(
                padding: EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.redAccent, width: 2.0),
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.redAccent.withOpacity(0.2), blurRadius: 4, spreadRadius: 6)],
                ),
                child: AnimatedSwitcher(
                  duration: Duration(milliseconds: 800),
                  transitionBuilder: (child, animation) {
                    return RotationTransition(
                      turns: child.key == ValueKey(Icons.add)
                          ? Tween<double>(begin: 1, end: 0.75).animate(animation)
                          : Tween<double>(begin: 0.75, end: 1).animate(animation),
                      child: FadeTransition(opacity: animation, child: child),
                    );
                  },
                  child: Icon(
                    quickAddActive ? Icons.close : Icons.add,
                    key: ValueKey(quickAddActive ? Icons.close : Icons.add),
                    color: Colors.redAccent,
                  ),
                ),
              ),
            ),
            SizedBox(height: 10),
            quickAddActive
                ? Card(
                    margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Form(
                              key: foodNameFormKey,
                              child: TextFormField(
                                controller: FormController.nom_aliment_controller,
                                cursorColor: Colors.redAccent,
                                keyboardType: TextInputType.name,
                                maxLength: 48,
                                onChanged: (a) {
                                  quickAddState(() {
                                    secondsRemaining = 20;
                                  });
                                },
                                decoration: InputDecoration(
                                  counterText: '',
                                  hintText: S.of(context).labelFoodName,
                                  focusedBorder: const UnderlineInputBorder(
                                    borderSide: BorderSide(color: Colors.cyan, width: 2.0),
                                  ),
                                ),
                                validator: (value) =>
                                    ErrorHandling.errorEmptyField(FormController.nom_aliment_controller.text),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Row(
                              children: [
                                IconButton(
                                  onPressed: () {
                                    final currentValue = int.tryParse(FormController.quantite_aliment_controller.text) ?? 0;
                                    if (currentValue > 0) {
                                      FormController.quantite_aliment_controller.text = (currentValue - 1).toString();
                                    }
                                  },
                                  icon: const Icon(Icons.remove, color: Colors.redAccent),
                                ),
                                Expanded(
                                  child: TextField(
                                    controller: FormController.quantite_aliment_controller,
                                    cursorColor: Colors.redAccent,
                                    keyboardType: const TextInputType.numberWithOptions(signed: false, decimal: false),
                                    maxLength: 2,
                                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                    textAlign: TextAlign.center,
                                    decoration: InputDecoration(
                                      hintText: '0',
                                      focusedBorder: const UnderlineInputBorder(
                                        borderSide: BorderSide(color: Colors.cyan, width: 2.0),
                                      ),
                                      counterText: '',
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    final currentValue = int.tryParse(FormController.quantite_aliment_controller.text) ?? 0;
                                    if (currentValue < 99) {
                                      FormController.quantite_aliment_controller.text = (currentValue + 1).toString();
                                    }
                                  },
                                  icon: const Icon(Icons.add, color: Colors.redAccent),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () async {
                              if (foodNameFormKey.currentState!.validate()) {
                                FocusScope.of(context).unfocus();
                                quickAddState(() {
                                  quickAddLoadingState = true;
                                });
                                final foodToAdd = Food(
                                  ownerId: foodsContext.member.id,
                                  ownerUserName: foodsContext.member.username,
                                  ownerImgUrl: foodsContext.member.profileImgUrl,
                                  dateAdded: DateTime.now(),
                                  id: '',
                                  isPurchased: false,
                                  name: FormController.nom_aliment_controller.text,
                                  quantity: int.parse(FormController.quantite_aliment_controller.text),
                                );
                                await FoodService().addFood(
                                  food: foodToAdd,
                                  foodImageFile: null,
                                  foodsContext: foodsContext,
                                );
                                quickAddState(() {
                                  quickAddLoadingState = false;
                                  quickAddActive = false;
                                });
                              }
                            },
                            style: IconButton.styleFrom(
                              foregroundColor: Colors.white,
                              backgroundColor: Colors.redAccent,
                              shape: RoundedRectangleBorder(
                                // forme carrée
                                borderRadius: BorderRadius.all(Radius.circular(8)),
                              ),
                            ),
                            icon: quickAddLoadingState ? WidgetService().loadingCircle() : Icon(Icons.add),
                          ),
                        ],
                      ),
                    ),
                  )
                : SizedBox.shrink(),
          ],
        );
      },
    );
  }

  Widget _dismissibleFoodItem(Food food, FoodsContext fooodsContext) {
    return Dismissible(
      key: Key(food.name),
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 18),
        color: Colors.greenAccent,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 10.0),
        child: const Icon(Icons.bookmark, color: Colors.white, size: 36),
      ),
      secondaryBackground: Container(
        margin: const EdgeInsets.symmetric(vertical: 18),
        color: Colors.red.withOpacity(0.6),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20.0),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          // Item glissé vers la droite : Validation d'achat
          await FoodService().addToSavedFoodList(food: food, foodsContext: fooodsContext, context: context);

          return false;
        } else if (direction == DismissDirection.endToStart) {
          // Action quand l'utilisateur glisse vers la gauche
          bool? result = await MessageDisplay.showYesOrNoDialog(context, 'Supprimer cette aliment');
          if (result != null && result) {
            return true;
          }
        }
        return null;
      },
      onDismissed: (direction) async {
        await FoodService().deleteFood(food: food, foodsContext: fooodsContext);
      },
      child: _foodItem(food, fooodsContext),
    );
  }

  Widget _foodItem(Food food, FoodsContext fooodsContext) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        FoodDetailDialog(food: food, foodsContext: fooodsContext).show();
      },
      onLongPress: () {
        setState(() {
          _multipleSelectActivated = true;
        });
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        color: food.isPurchased
            ? (isDarkMode ? Colors.black : Colors.grey.withOpacity(0.1))
            : (isDarkMode ? Colors.grey.withOpacity(0.1) : Colors.white),
        elevation: food.isPurchased ? 0 : 1,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClickableImageDisplay(
                imageUrl: food.imgUrl,
                onImageSave: (foodImageFile) =>
                    FoodService().updateFoodImage(food: food, foodImageFile: foodImageFile, foodsContext: fooodsContext),
                connectionState: fooodsContext.connectionCheck,
              ),
              SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      food.name,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        ImageDisplay(imageUrl: food.ownerImgUrl, size: 20, ovalShaped: true),
                        const SizedBox(width: 8),
                        Text(Helpers().displayTimeDuration(food.dateAdded)),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () async {
                    await FoodService().setPurchasedFood(food: food, foodsContext: fooodsContext);
                  },

                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: food.isPurchased ? Colors.green.shade600 : Colors.red.withOpacity(0.6),
                      shape: BoxShape.circle,
                    ),
                    child: food.isPurchased
                        ? Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: Icon(Icons.check_sharp, color: Colors.white),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                food.quantity == 0 ? '-' : food.quantity.toString(),
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                              Text(
                                S.of(context).labelQuantityShorted,
                                style: const TextStyle(fontSize: 10, color: Colors.white),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _selectableFoodItem(Food food) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    bool isFoodCardSelected = _selectedFoodList.contains(food);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      color: food.isPurchased
          ? (isDarkMode ? Colors.black : Colors.grey.withOpacity(0.1))
          : (isDarkMode ? Colors.grey.withOpacity(0.1) : Colors.white),
      elevation: food.isPurchased ? 0 : 1,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            Checkbox(
              side: const BorderSide(color: Colors.redAccent, width: 2),
              activeColor: Colors.redAccent,
              checkColor: Colors.white, // color of the check mark
              value: isFoodCardSelected,
              onChanged: (bool? newValue) {
                isFoodCardSelected = !isFoodCardSelected;

                if (isFoodCardSelected) {
                  // if food card is selected we add it to the list
                  _selectedFoodList.add(food);
                } else {
                  // if food card is not selected we remove it to the list
                  // Here we are removing using a test to prevent
                  // scenarios where item is not found
                  _selectedFoodList.removeWhere((f) => f.id == food.id);
                }
                setState(() {});
              },
            ),
            ImageDisplay(imageUrl: food.imgUrl),
            SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    food.name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ImageDisplay(imageUrl: food.imgUrl, size: 20, ovalShaped: true),
                      const SizedBox(width: 8),
                      Text(Helpers().displayTimeDuration(food.dateAdded)),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: food.isPurchased ? Colors.green.shade600 : Colors.red.withOpacity(0.6),
                  shape: BoxShape.circle,
                ),
                child: food.isPurchased
                    ? Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Icon(Icons.check_sharp, color: Colors.white),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            food.quantity == 0 ? '-' : food.quantity.toString(),
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          Text(
                            S.of(context).labelQuantityShorted,
                            style: const TextStyle(fontSize: 10, color: Colors.white),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _foodListAppBar(FoodsContext fooodsContext, FoodListByType foodListToShow) {
    return AppBar(
      leading: null,
      automaticallyImplyLeading: false,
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
                          SizedBox(width: 10),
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
                      children: [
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
                        style: const TextStyle(color: Colors.redAccent, fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      Builder(
                        builder: (_) {
                          if (foodListToShow.isUserFoodList) {
                            return foodListTypeLabel("for me");
                          } else {
                            return foodListTypeLabel(foodListToShow.foodListTitleName);
                          }
                        },
                      ),
                    ],
                  ),
                  Icon(Icons.arrow_drop_down),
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
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: _isGroceriesLoading ? Colors.grey : Colors.red.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 18),
                ),
              ),
              const SizedBox(width: 18),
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
                  //const PopupMenuDivider(),
                  const PopupMenuItem<String>(
                    value: 'Date',
                    child: Text('Date', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  PopupMenuItem<String>(
                    value: 'Achat',
                    child: Text(S.of(context).labelAchat, style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
                icon: Row(
                  children: [
                    Text(
                      S.of(context).labelSort,
                      style: TextStyle(
                        fontSize: 14,
                        color: _isGroceriesLoading ? Colors.grey : Colors.redAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Icon(Icons.sort, color: _isGroceriesLoading ? Colors.grey : Colors.redAccent),
                  ],
                ), // Icône à trois points
              ),
              const SizedBox(width: 32),
              GestureDetector(
                onTap: () {
                  if (!_isGroceriesLoading) {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const MemberProfileScreen()));
                  }
                },
                child: SizedBox(
                  height: 32,
                  width: 32,
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/cat_profile_img.jpg',
                      semanticLabel: 'Image du profil',
                      fit: BoxFit.cover,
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

  Widget foodListTypeLabel(String label) {
    return Row(
      children: [
        Icon(Icons.fastfood, color: Colors.redAccent, size: 12),
        SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(color: Colors.redAccent, fontSize: 12, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}
