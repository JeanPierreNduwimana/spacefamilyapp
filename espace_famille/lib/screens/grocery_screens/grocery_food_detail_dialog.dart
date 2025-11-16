import 'package:espace_famille/generated/l10n.dart';
import 'package:espace_famille/models/food_transfer.dart';
import 'package:espace_famille/services/groceries_service.dart';
import 'package:espace_famille/utils/form_controllers.dart';
import 'package:espace_famille/models/context_models.dart';
import 'package:espace_famille/widgets/clickable_image_display.dart';
import 'package:flutter/material.dart';
import 'package:espace_famille/widgets/widget_service.dart';
import 'package:shimmer/shimmer.dart';

class GroceryFoodDetailDialog {
  final Food food;
  final GroceryContextMultipleHouseholds groceryContext;
  bool enableTextfield = false;
  bool descriptionLoading = false;

  GroceryFoodDetailDialog({required this.food, required this.groceryContext});

  void show() {
    showModalBottomSheet(
      context: groceryContext.context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        bool isAddingToSavedFood = false;
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 8,
                bottom: MediaQuery.of(
                  context,
                ).viewInsets.bottom, // Ajustement pour le clavier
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
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    food.name,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  _showDescription(setState),
                  const SizedBox(height: 16),
                  Center(
                    child: ClickableImageDisplay(
                      imageUrl: food.imgUrl,
                      onImageSave: (foodImageFile) =>
                          GroceriesService().updateFoodImage(
                            food: food,
                            foodImageFile: foodImageFile,
                            groceryContext: groceryContext,
                          ),
                      connectionState: groceryContext.connectionCheck,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Quantité: ${food.quantity}',
                        style: TextStyle(fontSize: 16),
                      ),
                      SizedBox(
                        height: 30,
                        width: 30,
                        child: FutureBuilder(
                          future: GroceriesService().isFoodSaved(
                            groceryContext,
                            food,
                          ),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState !=
                                    ConnectionState.done ||
                                !snapshot.hasData ||
                                isAddingToSavedFood) {
                              return WidgetService().loadingCircle(
                                color: Colors.redAccent,
                                size: 30,
                              );
                            }

                            if (snapshot.hasError) {
                              return Center(child: Text('X'));
                            }

                            return IconButton(
                              onPressed: () async {
                                setState(() {
                                  isAddingToSavedFood = true;
                                });
                                await GroceriesService().addSavedFoodFromFood(
                                  food: food,
                                  context: context,
                                  groceryContext: groceryContext,
                                );
                                setState(() {
                                  isAddingToSavedFood = false;
                                });
                              },
                              icon: Icon(
                                snapshot.data!
                                    ? Icons.bookmark
                                    : Icons.bookmark_outline,
                                color: Colors.redAccent,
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
        FocusScope.of(groceryContext.context).unfocus();
        setstate(() {
          descriptionLoading = true;
        });
        food.description = FormController.descr_aliment_controller.text;
        await GroceriesService().updateFood(food);
      }
      setstate(() {
        descriptionLoading = false;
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
          hintText: S.of(groceryContext.context).labelDescriptionOptional,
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
      return IconButton(
        onPressed: textfieldSetState,
        icon: Icon(Icons.add_comment, color: Colors.cyan),
      );
    }

    return GestureDetector(
      onLongPress: textfieldSetState,
      child: Text(
        food.description,
        style: TextStyle(fontSize: 16, color: Colors.grey),
      ),
    );
  }
}
