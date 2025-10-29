import 'package:espace_famille/generated/l10n.dart';
import 'package:espace_famille/services/groceries_service.dart';
import 'package:espace_famille/utils/form_controllers.dart';
import 'package:espace_famille/widgets/custom_network_image.dart';
import 'package:flutter/material.dart';
import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/widgets/widget_service.dart';

class GroceryFoodDetailDialog {
  final BuildContext context;
  final Food food;
  final String householdId;
  final String userId;
  final TypeOfGroceryList typeOfGroceryList;
  final bool withSaveFoodButton;
  bool enableTextfield = false;

  GroceryFoodDetailDialog(
      {required this.context,
      required this.food,
      required this.householdId,
      required this.userId,
      required this.typeOfGroceryList,
      this.withSaveFoodButton = true});

  void show() {
    showModalBottomSheet(
      context: context,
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
              bottom: MediaQuery.of(context)
                  .viewInsets
                  .bottom, // Ajustement pour le clavier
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
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                _showDescription(setState),
                const SizedBox(height: 16),
                Center(child: CustomNetworkImage(imageUrl: food.imgUrl)),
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
                      child: withSaveFoodButton
                          ? FutureBuilder(
                              future: GroceriesService().isFoodExists(
                                  foodName: food.name,
                                  householdId: householdId,
                                  userId: userId,
                                  typeOfGroceryList: typeOfGroceryList,
                                  isSavedGroceryRef: true),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState !=
                                        ConnectionState.done ||
                                    !snapshot.hasData ||
                                    isAddingToSavedFood) {
                                  return WidgetService()
                                      .loadingCircle(color: Colors.redAccent);
                                }

                                if (snapshot.hasError) {
                                  return Center(child: Text('X'));
                                }

                                return IconButton(
                                    onPressed: () async {
                                      setState(() {
                                        isAddingToSavedFood = true;
                                      });
                                      await GroceriesService()
                                          .addToSavedFoodList(
                                              food: food,
                                              householdId: householdId,
                                              context: context,
                                              userId: userId,
                                              typeOfGroceryList:
                                                  typeOfGroceryList);
                                      setState(() {
                                        isAddingToSavedFood = false;
                                      });
                                    },
                                    icon: Icon(
                                        snapshot.data!
                                            ? Icons.bookmark
                                            : Icons.bookmark_outline,
                                        color: Colors.redAccent));
                              })
                          : null,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        });
      },
    );
  }

  Widget _showDescription(StateSetter setstate) {
    FormController.descr_aliment_controller.text = food.description;
    Function() textfieldSetState = () {
      setstate(() {
        enableTextfield = !enableTextfield;
      });
    };

    if (enableTextfield) {
      return TextField(
        autofocus: true,
        controller: FormController.descr_aliment_controller,
        cursorColor: Colors.redAccent,
        keyboardType: TextInputType.text,
        maxLength: 100,
        //onTapUpOutside: ,
        onTapOutside: (e) => textfieldSetState(),
        onEditingComplete: textfieldSetState,
        decoration: InputDecoration(
            hintText: S.of(context).labelDescriptionOptional,
            enabledBorder: const OutlineInputBorder(
                borderSide: BorderSide(
              color: Colors.grey, // Change border color here
              width: 2.0, // Border width
            )),
            focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide(
              color: Colors.cyan, // Change border color here
              width: 2.0, // Border width
            ))),
      );
    }

    if (food.description == "") {
      return IconButton(
          onPressed: textfieldSetState,
          icon: Icon(Icons.add_comment, color: Colors.cyan));
    }

    return GestureDetector(
      onLongPress: textfieldSetState,
      child: Text(
        food.description,
        style: TextStyle(
          fontSize: 16,
          color: Colors.grey,
        ),
      ),
    );
  }
}
