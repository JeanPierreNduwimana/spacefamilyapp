import 'package:espace_famille/generated/l10n.dart';
import 'package:espace_famille/models/context_models.dart';
import 'package:espace_famille/models/food_models.dart';
import 'package:espace_famille/services/food_service.dart';
import 'package:espace_famille/utils/form_controllers.dart';
import 'package:espace_famille/widgets/clickable_image_display.dart';
import 'package:espace_famille/widgets/widget_service.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class FoodDetailDialog {
  final Food food;
  final FoodsContext foodsContext;
  bool enableTextfield = false;
  bool descriptionLoading = false;

  FoodDetailDialog({required this.food, required this.foodsContext});

  void show() {
    showModalBottomSheet(
      context: foodsContext.context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        bool isAddingToSavedFood = false;
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 8,
                bottom: MediaQuery.of(context).viewInsets.bottom, // Ajustement pour le clavier
              ),
              //padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 50,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(Icons.local_grocery_store, color: Colors.redAccent),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          food.name,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _showDescription(setState),
                  const SizedBox(height: 16),
                  Center(
                    child: ClickableImageDisplay(
                      imageUrl: food.imgUrl,
                      onImageSave: (foodImageFile) => FoodService().updateFoodImage(
                        food: food,
                        foodImageFile: foodImageFile,
                        foodsContext: foodsContext,
                      ),
                      connectionState: foodsContext.connectionCheck,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.redAccent.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Quantité: ${food.quantity}',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey[900]),
                        ),
                      ),
                      SizedBox(
                        height: 36,
                        width: 36,
                        child: FutureBuilder(
                          future: FoodService().isFoodExists(
                            foodName: food.name,
                            foodsContext: foodsContext,
                            isSavedfoodsRef: true,
                          ),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState != ConnectionState.done ||
                                !snapshot.hasData ||
                                isAddingToSavedFood) {
                              return WidgetService().loadingCircle(color: Colors.redAccent, size: 30);
                            }

                            if (snapshot.hasError) {
                              return const Center(child: Text('X'));
                            }

                            return DecoratedBox(
                              decoration: BoxDecoration(color: Colors.redAccent.withOpacity(0.08), shape: BoxShape.circle),
                              child: IconButton(
                                onPressed: () async {
                                  setState(() {
                                    isAddingToSavedFood = true;
                                  });
                                  await FoodService().addToSavedFoodList(
                                    food: food,
                                    context: context,
                                    foodsContext: foodsContext,
                                  );
                                  setState(() {
                                    isAddingToSavedFood = false;
                                  });
                                },
                                icon: Icon(
                                  snapshot.data! ? Icons.bookmark : Icons.bookmark_outline,
                                  color: Colors.redAccent,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _showDescription(StateSetter setstate) {
    FormController.descr_aliment_controller.text = food.description;

    textfieldSetState() async {
      if (FormController.descr_aliment_controller.text != food.description) {
        FocusScope.of(foodsContext.context).unfocus();
        setstate(() {
          descriptionLoading = true;
        });
        food.description = FormController.descr_aliment_controller.text;
        await FoodService().updateFood(foodsContext, food);
      }
      setstate(() {
        descriptionLoading = false;
        FormController.descr_aliment_controller.text = food.description;
        enableTextfield = !enableTextfield;
      });
    }

    if (descriptionLoading) {
      return Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Container(color: Colors.red, width: 200, height: 30),
      );
    }

    if (enableTextfield) {
      return TextField(
        autofocus: true,
        controller: FormController.descr_aliment_controller,
        cursorColor: Colors.redAccent,
        keyboardType: TextInputType.text,
        maxLength: 100,
        onTapOutside: (e) => textfieldSetState(),
        onEditingComplete: textfieldSetState,
        decoration: InputDecoration(
          hintText: S.of(foodsContext.context).labelDescriptionOptional,
          enabledBorder: const OutlineInputBorder(
            borderSide: BorderSide(
              color: Colors.grey, // Change border color here
              width: 2.0, // Border width
            ),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(
              color: Colors.cyan, // Change border color here
              width: 2.0, // Border width
            ),
          ),
        ),
      );
    }

    if (food.description == "") {
      return GestureDetector(
        onTap: textfieldSetState,
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(6)),
              child: Row(
                children: [
                  Text(
                    'Ajoutez une description',
                    style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey[900]),
                  ),
                  SizedBox(width: 12),
                  Icon(Icons.edit, color: Colors.redAccent),
                ],
              ),
            ),
            const Flexible(child: SizedBox.shrink()),
          ],
        ),
      );
    }

    return GestureDetector(
      onLongPress: textfieldSetState,
      child: Text(food.description, style: TextStyle(fontSize: 16, color: Colors.grey.shade700)),
    );
  }
}
