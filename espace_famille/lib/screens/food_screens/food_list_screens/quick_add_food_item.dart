import 'dart:async';

import 'package:espace_famille/generated/l10n.dart';
import 'package:espace_famille/models/context_models.dart';
import 'package:espace_famille/models/food_models.dart';
import 'package:espace_famille/services/food_service.dart';
import 'package:espace_famille/utils/error_handling.dart';
import 'package:espace_famille/utils/form_controllers.dart';
import 'package:espace_famille/widgets/loading_circle.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class QuickAddFoodItem extends StatefulWidget {
  final bool isFoodListEmpty;
  final FoodsContext foodsContext;
  const QuickAddFoodItem({super.key, required this.isFoodListEmpty, required this.foodsContext});

  @override
  State<QuickAddFoodItem> createState() => _QuickAddFoodItemState();
}

class _QuickAddFoodItemState extends State<QuickAddFoodItem> {
  bool _quickAddLoadingState = false;
  bool _quickAddActive = false;
  int _secondsRemaining = 20;
  Timer? _timer;
  final _foodNameFormKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StatefulBuilder(
      builder: (context, quickAddState) {
        if (_quickAddActive) {
          if (_timer == null) {
            _timer = Timer.periodic(const Duration(seconds: 1), (tick) {
              if (_secondsRemaining > 0) {
                quickAddState(() {
                  _secondsRemaining--;
                });
              } else {
                tick.cancel();
                _timer?.cancel();
                quickAddState(() {
                  _timer = null;
                  _quickAddActive = false;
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
            widget.isFoodListEmpty
                ? Column(
                    children: [
                      const Center(child: Text('Votre liste d\'épicerie est vide.')),
                      SizedBox(height: 20),
                    ],
                  )
                : SizedBox.shrink(),
            GestureDetector(
              onTap: () {
                _quickAddActive = !_quickAddActive;
                if (_quickAddActive) {
                  _secondsRemaining = 20;
                  FormController.clearQuickAddControllers();
                }
                quickAddState(() {});
              },
              child: Container(
                padding: EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.redAccent, width: 1.6),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.redAccent.withOpacity(0.12),
                      blurRadius: 10,
                      spreadRadius: 3,
                      offset: Offset(0, 4),
                    ),
                  ],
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
                    _quickAddActive ? Icons.close : Icons.add,
                    key: ValueKey(_quickAddActive ? Icons.close : Icons.add),
                    color: Colors.redAccent,
                  ),
                ),
              ),
            ),
            SizedBox(height: 10),
            _quickAddActive
                ? Card(
                    margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: Colors.redAccent.withOpacity(0.15)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Form(
                              key: _foodNameFormKey,
                              child: TextFormField(
                                controller: FormController.nom_aliment_controller,
                                cursorColor: Colors.redAccent,
                                keyboardType: TextInputType.name,
                                maxLength: 48,
                                onChanged: (a) {
                                  quickAddState(() {
                                    _secondsRemaining = 20;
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
                              if (_foodNameFormKey.currentState!.validate()) {
                                FocusScope.of(context).unfocus();
                                quickAddState(() {
                                  _quickAddLoadingState = true;
                                });
                                final foodToAdd = Food(
                                  ownerId: widget.foodsContext.member.id,
                                  ownerUserName: widget.foodsContext.member.username,
                                  ownerImgUrl: widget.foodsContext.member.profileImgUrl,
                                  dateAdded: DateTime.now(),
                                  id: '',
                                  isPurchased: false,
                                  name: FormController.nom_aliment_controller.text,
                                  quantity: int.parse(FormController.quantite_aliment_controller.text),
                                );
                                await FoodService().addFood(
                                  food: foodToAdd,
                                  foodImageFile: null,
                                  foodsContext: widget.foodsContext,
                                );
                                quickAddState(() {
                                  _quickAddLoadingState = false;
                                  _quickAddActive = false;
                                  FormController.clearQuickAddControllers();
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
                            icon: _quickAddLoadingState ? LoadingCircle() : Icon(Icons.add),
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
}
