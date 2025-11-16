import 'dart:async';
import 'package:espace_famille/models/food_transfer.dart';
import 'package:espace_famille/screens/grocery_screens/grocery_add_food_dialog.dart';
import 'package:espace_famille/screens/household_screens/no_household_screen.dart';
import 'package:espace_famille/screens/screen_manager.dart';
import 'package:espace_famille/utils/error_handling.dart';
import 'package:espace_famille/utils/form_controllers.dart';
import 'package:espace_famille/utils/helpers.dart';
import 'package:espace_famille/utils/navigation_service.dart';
import 'package:espace_famille/widgets/image_display.dart';
import 'package:espace_famille/widgets/message_display.dart';
import 'package:espace_famille/widgets/shimmers_loading_state_handler.dart';
import 'package:flutter/material.dart';
import 'package:espace_famille/generated/l10n.dart';
import 'package:espace_famille/widgets/widget_service.dart';
import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/services/groceries_service.dart';
import 'package:flutter/services.dart';
import 'grocery_food_detail_dialog.dart';
import 'package:espace_famille/widgets/clickable_image_display.dart';
import 'package:espace_famille/models/context_models.dart';

class GroceryListScreen extends StatefulWidget {
  final GroceryListModel groceryListModel;
  const GroceryListScreen({super.key, required this.groceryListModel});

  @override
  State<GroceryListScreen> createState() => _GroceryListScreenState();
}

bool _isGroceriesLoading = false;
bool _listIsDescendingByDate = false;
bool? _listAscendingByPurchased;
bool _multipleSelectActivated = false;
bool _multipleDeleteLoadingState = false;
bool _multipleValidateLoadingState = false;
List<Food> _selectedFoodList = [];
Timer? _timer;
GroceryListByType? _groceryListToSwitchTo;

class _GroceryListScreenState extends State<GroceryListScreen> {
  @override
  void initState() {
    super.initState();
    _groceryListToSwitchTo = null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final groceryListToShow = widget.groceryListModel.currentGroceryList;

    if (groceryListToShow.typeOfGroceryList == TypeOfGroceryList.userGrocery) {
      return UserOnlyScreenManager(
        screenToBuild: (baseContext) => buildScafford(
          GroceryContextMultipleHouseholds(
            ScreenContext(
              member: baseContext.member,
              households: [],
              context: context,
              connectionCheck: baseContext.connectionCheck,
            ),
            groceryListToShow.typeOfGroceryList,
          ),
          groceryListToShow,
        ),
      );
    } else {
      return ScreenManager(
        screenToBuild: (screenContext) => buildScafford(
          GroceryContextMultipleHouseholds(
            screenContext,
            groceryListToShow.typeOfGroceryList,
          ),
          groceryListToShow,
        ),
      );
    }
  }

  Widget buildScafford(
    GroceryContextMultipleHouseholds groceryContext,
    GroceryListByType groceryToShow,
  ) {
    return Scaffold(
      appBar: _groceryListAppBar(groceryContext, groceryToShow),
      body: _bodyStreamBuilder(groceryContext, groceryToShow),
      bottomNavigationBar: WidgetService().navigationBar(context, 1, setState),
      floatingActionButton: _multipleSelectActivated
          ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FloatingActionButton.small(
                  onPressed: () async {
                    if (!_multipleDeleteLoadingState &&
                        _selectedFoodList.isNotEmpty) {
                      setState(() {
                        _multipleDeleteLoadingState = true;
                      });
                      for (final food in _selectedFoodList) {
                        await GroceriesService().deleteFood(
                          food: food,
                          groceryContext: groceryContext,
                        );
                      }
                      setState(() {
                        _selectedFoodList = [];
                        _multipleSelectActivated = false;
                        _multipleDeleteLoadingState = false;
                      });
                    }
                  },
                  backgroundColor: Colors.redAccent.shade200,
                  child: _multipleDeleteLoadingState
                      ? WidgetService().loadingCircle()
                      : Icon(Icons.delete, color: Colors.white),
                ),
                SizedBox(width: 24),
                FloatingActionButton.small(
                  onPressed: () async {
                    if (!_multipleValidateLoadingState &&
                        _selectedFoodList.isNotEmpty) {
                      setState(() {
                        _multipleValidateLoadingState = true;
                      });
                      for (final food in _selectedFoodList) {
                        food.isPurchased = !food.isPurchased;

                        await GroceriesService().updateFood(food);
                      }
                      setState(() {
                        _selectedFoodList = [];
                        _multipleSelectActivated = false;
                        _multipleValidateLoadingState = false;
                      });
                    }
                  },
                  backgroundColor: Colors.green.shade200,
                  child: _multipleDeleteLoadingState
                      ? WidgetService().loadingCircle()
                      : Icon(Icons.check_circle, color: Colors.white),
                ),
                SizedBox(width: 24),
                FloatingActionButton.small(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.redAccent,
                  child: Icon(Icons.cancel_outlined),
                  onPressed: () {
                    setState(() {
                      _selectedFoodList = [];
                      _multipleSelectActivated = false;
                    });
                  },
                ),
              ],
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _bodyStreamBuilder(
    GroceryContextMultipleHouseholds groceryContext,
    GroceryListByType groceryToShow,
  ) {
    return StreamBuilder<List<Food>>(
      stream: groceryToShow.groceryToStream,
      builder: (context, snapshot) {
        _isGroceriesLoading =
            snapshot.connectionState == ConnectionState.waiting;

        if (snapshot.hasError) {
          return Center(child: Text('Erreur: ${snapshot.error}'));
        }
        final groceryList = snapshot.data ?? [];

        if (_isGroceriesLoading) {
          return Center(
            child: ShimmerLoadingState.shimmerGroceriesScreen(context),
          );
        }

        final sortedGroceryList = _sortFoodList(groceryList);

        return buildBody(groceryContext, sortedGroceryList);
      },
    );
  }

  Widget buildBody(
    GroceryContextMultipleHouseholds groceryContext,
    List<Food> groceryList,
  ) {
    Future<void> onRefresh() async {
      _timer?.cancel();
      _timer = null;
      setState(() {});
    }

    final allFoodSelected = _selectedFoodList.length == groceryList.length;

    return RefreshIndicator(
      onRefresh: onRefresh,
      color: Colors.redAccent,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _headerOfGroceryList()),
          SliverToBoxAdapter(
            child: _multipleSelectActivated
                ? Padding(
                    padding: EdgeInsets.only(left: 100, right: 100),
                    child: TextButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: allFoodSelected
                            ? Colors.white
                            : Colors.redAccent,
                        foregroundColor: allFoodSelected
                            ? Colors.redAccent
                            : Colors.white,
                      ),
                      onPressed: () {
                        _selectedFoodList = [];

                        if (!allFoodSelected) {
                          _selectedFoodList.addAll(groceryList);
                        }

                        setState(() {});
                      },
                      child: Text(
                        allFoodSelected
                            ? 'Déselectionner tout'
                            : 'Selectionner tout',
                      ),
                    ),
                  )
                : SizedBox.shrink(),
          ),
          SliverList(
            key: ValueKey(groceryList.hashCode),
            delegate: SliverChildBuilderDelegate((context, index) {
              return _multipleSelectActivated
                  ? _grocerySelectMultipleItem(groceryList[index])
                  : _buildGroceryFoodItem(groceryList[index], groceryContext);
            }, childCount: groceryList.length),
          ),
          SliverToBoxAdapter(
            child: _quickAddGroceryFoodItem(
              groceryList.isEmpty,
              groceryContext,
            ),
          ),
          SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _headerOfGroceryList() {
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
          Text(
            S.of(context).groceriePageSubTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _quickAddGroceryFoodItem(
    bool isGroceryEmpty,
    GroceryContextMultipleHouseholds groceryContext,
  ) {
    bool quickAddLoadingState = false;
    bool quickAddActive = false;
    int secondsRemaining = 20;
    _timer = null;
    final groceryFoodNameFormKey = GlobalKey<FormState>();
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
            isGroceryEmpty
                ? Column(
                    children: [
                      const Center(
                        child: Text('Votre liste d\'épicerie est vide.'),
                      ),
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
                  boxShadow: [
                    BoxShadow(
                      color: Colors.redAccent.withOpacity(0.2),
                      blurRadius: 4,
                      spreadRadius: 6,
                    ),
                  ],
                ),
                child: AnimatedSwitcher(
                  duration: Duration(milliseconds: 800),
                  transitionBuilder: (child, animation) {
                    return RotationTransition(
                      turns: child.key == ValueKey(Icons.add)
                          ? Tween<double>(
                              begin: 1,
                              end: 0.75,
                            ).animate(animation)
                          : Tween<double>(
                              begin: 0.75,
                              end: 1,
                            ).animate(animation),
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
                    margin: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 12,
                    ),
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Form(
                              key: groceryFoodNameFormKey,
                              child: TextFormField(
                                controller:
                                    FormController.nom_aliment_controller,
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
                                    borderSide: BorderSide(
                                      color: Colors.cyan,
                                      width: 2.0,
                                    ),
                                  ),
                                ),
                                validator: (value) =>
                                    ErrorHandling.errorEmptyField(
                                      FormController
                                          .nom_aliment_controller
                                          .text,
                                    ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Row(
                              children: [
                                IconButton(
                                  onPressed: () {
                                    final currentValue =
                                        int.tryParse(
                                          FormController
                                              .quantite_aliment_controller
                                              .text,
                                        ) ??
                                        0;
                                    if (currentValue > 0) {
                                      FormController
                                          .quantite_aliment_controller
                                          .text = (currentValue - 1)
                                          .toString();
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.remove,
                                    color: Colors.redAccent,
                                  ),
                                ),
                                Expanded(
                                  child: TextField(
                                    controller: FormController
                                        .quantite_aliment_controller,
                                    cursorColor: Colors.redAccent,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          signed: false,
                                          decimal: false,
                                        ),
                                    maxLength: 2,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    textAlign: TextAlign.center,
                                    decoration: InputDecoration(
                                      hintText: '0',
                                      focusedBorder: const UnderlineInputBorder(
                                        borderSide: BorderSide(
                                          color: Colors.cyan,
                                          width: 2.0,
                                        ),
                                      ),
                                      counterText: '',
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    final currentValue =
                                        int.tryParse(
                                          FormController
                                              .quantite_aliment_controller
                                              .text,
                                        ) ??
                                        0;
                                    if (currentValue < 99) {
                                      FormController
                                          .quantite_aliment_controller
                                          .text = (currentValue + 1)
                                          .toString();
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.add,
                                    color: Colors.redAccent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () async {
                              if (groceryFoodNameFormKey.currentState!
                                  .validate()) {
                                FocusScope.of(context).unfocus();
                                quickAddState(() {
                                  quickAddLoadingState = true;
                                });
                                final foodToAdd = Food(
                                  addedBy: groceryContext.member.id,
                                  dateAdded: DateTime.now(),
                                  description: '',
                                  imgUrl: '',
                                  foodId: '',
                                  isPurchased: false,
                                  name: FormController
                                      .nom_aliment_controller
                                      .text,
                                  quantity: int.parse(
                                    FormController
                                        .quantite_aliment_controller
                                        .text,
                                  ),
                                );
                                await GroceriesService().addFoodToGrocery(
                                  food: foodToAdd,
                                  foodImageFile: null,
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
                                borderRadius: BorderRadius.all(
                                  Radius.circular(8),
                                ),
                              ),
                            ),
                            icon: quickAddLoadingState
                                ? WidgetService().loadingCircle()
                                : Icon(Icons.add),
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

  Widget _buildGroceryFoodItem(
    Food food,
    GroceryContextMultipleHouseholds groceryContext,
  ) {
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
          await GroceriesService().addSavedFoodFromFood(
            food: food,
            groceryContext: groceryContext,
            context: context,
          );

          return false;
        } else if (direction == DismissDirection.endToStart) {
          // Action quand l'utilisateur glisse vers la gauche
          bool? result = await MessageDisplay.showYesOrNoDialog(
            context,
            'Supprimer cette aliment',
          );
          if (result != null && result) {
            return true;
          }
        }
        return null;
      },
      onDismissed: (direction) async {
        await GroceriesService().deleteFood(
          food: food,
          groceryContext: groceryContext,
        );
      },
      child: _groceryFoodItem(food, groceryContext),
    );
  }

  Widget _groceryFoodItem(
    Food food,
    GroceryContextMultipleHouseholds groceryContext,
  ) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        GroceryFoodDetailDialog(
          food: food,
          groceryContext: groceryContext,
        ).show();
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
                    GroceriesService().updateFoodImage(
                      food: food,
                      foodImageFile: foodImageFile,
                      groceryContext: groceryContext,
                    ),
                connectionState: groceryContext.connectionCheck,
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
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        ImageDisplay(
                          imageUrl: food.imgUrl,
                          size: 20,
                          ovalShaped: true,
                        ),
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
                    food.isPurchased = !food.isPurchased;

                    await GroceriesService().updateFood(food);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: food.isPurchased
                          ? Colors.green.shade600
                          : Colors.red.withOpacity(0.6),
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
                                food.quantity == 0
                                    ? '-'
                                    : food.quantity.toString(),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                S.of(context).labelQuantityShorted,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.white,
                                ),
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

  Widget _grocerySelectMultipleItem(Food food) {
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
                  _selectedFoodList.removeWhere((f) => f.foodId == food.foodId);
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
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ImageDisplay(
                        imageUrl: food.imgUrl,
                        size: 20,
                        ovalShaped: true,
                      ),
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
                      food.quantity == 0 ? '-' : food.quantity.toString(),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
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

  PreferredSizeWidget _groceryListAppBar(
    GroceryContextMultipleHouseholds groceryContext,
    GroceryListByType groceryToShow,
  ) {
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
                  widget.groceryListModel.currentGroceryList = widget
                      .groceryListModel
                      .groceryList
                      .firstWhere(
                        (g) => g.householdOrUserId == selected,
                        orElse: () {
                          return widget.groceryListModel.currentGroceryList;
                        },
                      );

                  setState(() {});
                }
              },
              itemBuilder: (context) {
                List<PopupMenuEntry<String>> entries = [];
                for (var groceryList in widget.groceryListModel.groceryList) {
                  entries.add(
                    PopupMenuItem(
                      value: groceryList.householdOrUserId,
                      child: Row(
                        children: [
                          ImageDisplay(
                            imageUrl: groceryList.relatedImgUrl,
                            ovalShaped: true,
                            size: 24,
                          ),
                          SizedBox(width: 10),
                          Text(groceryList.groceryTitleName),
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
                        Text(
                          'Join a household',
                          style: TextStyle(color: Colors.cyan),
                        ),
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
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Builder(
                        builder: (_) {
                          if (groceryToShow.typeOfGroceryList ==
                              TypeOfGroceryList.userGrocery) {
                            return groceryTypeLabel("for me");
                          } else {
                            return groceryTypeLabel(
                              groceryToShow.groceryTitleName,
                            );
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
                    GroceryAddFoodDialog(
                      context: context,
                      groceryContext: groceryContext,
                    ).show();
                  }
                },
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: _isGroceriesLoading
                        ? Colors.grey
                        : Colors.red.withOpacity(0.8),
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
                        _listAscendingByPurchased =
                            _listAscendingByPurchased == null
                            ? true
                            : !_listAscendingByPurchased!;
                      });
                    }
                  }
                },
                itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                  PopupMenuItem(
                    enabled: false,
                    child: Text(
                      S.of(context).labelSortBy,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  ),
                  //const PopupMenuDivider(),
                  const PopupMenuItem<String>(
                    value: 'Date',
                    child: Text(
                      'Date',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'Achat',
                    child: Text(
                      S.of(context).labelAchat,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
                icon: Row(
                  children: [
                    Text(
                      S.of(context).labelSort,
                      style: TextStyle(
                        fontSize: 14,
                        color: _isGroceriesLoading
                            ? Colors.grey
                            : Colors.redAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Icon(
                      Icons.sort,
                      color: _isGroceriesLoading
                          ? Colors.grey
                          : Colors.redAccent,
                    ),
                  ],
                ), // Icône à trois points
              ),
              const SizedBox(width: 32),
              GestureDetector(
                onTap: () {
                  if (!_isGroceriesLoading) {
                    Navigator.pushNamed(context, '/app_options');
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

  List<Food> _sortFoodList(List<Food> groceryList) {
    groceryList = Helpers().sortThisList(
      groceryList,
      sortBy: (g) => g.dateAdded,
      ascending: _listIsDescendingByDate,
    );

    if (_listAscendingByPurchased != null) {
      groceryList = Helpers().sortThisList(
        groceryList,
        sortBy: (g) => g.isPurchased,
        ascending: _listAscendingByPurchased!,
      );
    }

    return groceryList;
  }

  Widget groceryTypeLabel(String label) {
    return Row(
      children: [
        Icon(Icons.fastfood, color: Colors.redAccent, size: 12),
        SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.redAccent,
            fontSize: 12,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
