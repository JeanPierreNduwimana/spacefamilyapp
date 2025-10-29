import 'dart:io';
import 'package:espace_famille/generated/l10n.dart';
import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/screens/grocery_screens/grocery_food_detail_dialog.dart';
import 'package:espace_famille/services/groceries_service.dart';
import 'package:espace_famille/utils/error_handling_service.dart';
import 'package:espace_famille/utils/form_controllers.dart';
import 'package:espace_famille/utils/shared_helpers.dart';
import 'package:espace_famille/widgets/custom_network_image.dart';
import 'package:espace_famille/widgets/widget_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

///* This class has a [DefaultTabController] that contains a [TabBarView] that shows two tabs.
/// 1st tab: [_showAddFoodForm] shows a form to add a food
/// 2nd tab: [_showSavedFoodList] shows a list of saved food in order to make a quick add *///

class GroceryAddFoodDialog {
  final BuildContext context;
  final String householdId;
  final String userId;
  final TypeOfGroceryList typeOfGroceryList;
  GroceryAddFoodDialog(
      {required this.context,
      required this.householdId,
      required this.userId,
      required this.typeOfGroceryList});

  File? _imageToUpload;
  Image? _uploadedImage;
  final _foodNameFormKey = GlobalKey<FormState>();
  bool _addFoodButtonLoadingState = false;
  List<SavedFood> _savedFoodList = [];

  void show() {
    _uploadedImage = null;
    FormController.nom_aliment_controller.text = '';
    FormController.descr_aliment_controller.text = '';
    FormController.quantite_aliment_controller.text = '';

    final saveFoodListToStream =
        GroceriesService().getSavedFood(userId, householdId, typeOfGroceryList);

    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (context) {
          return SizedBox(
            height: MediaQuery.of(context).size.height *
                0.9, // takes 90% of the height,
            child: StatefulBuilder(
                builder: (BuildContext context, StateSetter setState) {
              return Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: DefaultTabController(
                        length: 2, // Nombre d'onglets
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Column(
                            mainAxisSize: MainAxisSize
                                .min, // Adapte la hauteur au contenu
                            children: [
                              // Onglets (TabBar)
                              Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                decoration: const BoxDecoration(
                                  borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(20)),
                                ),
                                child: const TabBar(
                                  labelColor: Colors.redAccent,
                                  unselectedLabelColor: Colors.grey,
                                  indicatorColor: Colors.redAccent,
                                  tabs: [
                                    Tab(icon: Icon(Icons.add)),
                                    Tab(icon: Icon(Icons.tips_and_updates)),
                                  ],
                                ),
                              ),

                              SizedBox(
                                height: 600, // Hauteur du contenu
                                child: TabBarView(
                                  children: [
                                    /// Here is the first tab that shows the form to add food
                                    _showAddFoodForm(setState),

                                    /// Here is the second tab that shows the list of saved food
                                    _showSavedFoodList(
                                        saveFoodListToStream, setState)
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                    child: Container(
                      height: 60,
                      color: Colors.grey.withOpacity(0.2),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.close,
                            color: Colors.black,
                          )
                        ],
                      ),
                    ),
                  )
                ],
              );
            }),
          );
        });
  }

  Widget _showAddFoodForm(StateSetter setState) {
    return Column(
      children: [
        Form(
          key: _foodNameFormKey,
          child: TextFormField(
            controller: FormController.nom_aliment_controller,
            cursorColor: Colors.redAccent,
            keyboardType: TextInputType.name,
            maxLength: 48,
            decoration: InputDecoration(
                hintText: S.of(context).labelFoodName,
                focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(
                  color: Colors.cyan,
                  width: 2.0,
                ))),
            validator: (value) => ErrorHandling()
                .errorEmptyField(FormController.nom_aliment_controller.text),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: FormController.quantite_aliment_controller,
                cursorColor: Colors.redAccent,
                keyboardType: const TextInputType.numberWithOptions(
                  signed: false,
                  decimal: false,
                ),
                maxLength: 2,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                decoration: InputDecoration(
                  hintText:
                      '${S.of(context).labelQuantityLong} ${S.of(context).labelOptionnal}',
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.cyan,
                      width: 2.0,
                    ),
                  ),
                  counterText: '', // Cache l'affichage "0/2"
                ),
              ),
            ),
            RawMaterialButton(
              onPressed: () {
                final currentValue = int.tryParse(
                        FormController.quantite_aliment_controller.text) ??
                    0;
                if (currentValue > 0) {
                  FormController.quantite_aliment_controller.text =
                      (currentValue - 1).toString();
                }
              },
              elevation: 0,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              shape: const CircleBorder(),
              fillColor: Colors.white,
              child: const Icon(
                Icons.remove,
                color: Colors.redAccent,
              ),
            ),
            const SizedBox(width: 4),
            RawMaterialButton(
              onPressed: () {
                final currentValue = int.tryParse(
                        FormController.quantite_aliment_controller.text) ??
                    0;
                if (currentValue < 99) {
                  FormController.quantite_aliment_controller.text =
                      (currentValue + 1).toString();
                }
              },
              elevation: 0,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              shape: const CircleBorder(),
              fillColor: Colors.redAccent,
              child: const Icon(
                Icons.add,
                color: Colors.white,
              ),
            ),
          ],
        ),
        TextField(
          controller: FormController.descr_aliment_controller,
          cursorColor: Colors.redAccent,
          keyboardType: TextInputType.text,
          maxLength: 100,
          maxLines: 3,
          decoration: InputDecoration(
              hintText: S.of(context).labelDescriptionOptional,
              focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(
                color: Colors.cyan, // Change border color here
                width: 2.0, // Border width
              ))),
        ),
        _uploadedImage != null
            ? Container(
                height: 120,
                width: 120,
                margin: const EdgeInsets.only(bottom: 8),
                child: _uploadedImage!)
            : const SizedBox(),
        ElevatedButton(
            style: ElevatedButton.styleFrom(
                foregroundColor: Colors.red,
                backgroundColor: Colors.white,
                elevation: 0,
                side: BorderSide(width: 1, color: Colors.red.withOpacity(0.2))),
            onPressed: () async {
              var result = await SharedHelpers().getImage();
              if (result != null) {
                setState(() {
                  _imageToUpload = result;
                  _uploadedImage = Image.file(
                    result,
                    fit: BoxFit.cover,
                  );
                });
              }
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.upload_outlined),
                const SizedBox(width: 4),
                Text(S.of(context).buttonUploadImage)
              ],
            )),
        _uploadedImage != null
            ? ElevatedButton(
                style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                    backgroundColor: Colors.red.shade50),
                onPressed: () {
                  SharedHelpers().removeImage(setState);
                },
                child: Row(
                  children: [
                    const Icon(Icons.delete_outlined),
                    const SizedBox(
                      width: 5,
                    ),
                    Text(S.of(context).buttonDeleteImage),
                  ],
                ))
            : const SizedBox(),
        const SizedBox(height: 12),
        ElevatedButton(
            style: ElevatedButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.red,
            ),
            onPressed: () async {
              setState(() {
                _addFoodButtonLoadingState = true;
              });
              await addFoodButton(
                  context, householdId, userId, typeOfGroceryList);
              setState(() {
                _addFoodButtonLoadingState = false;
              });
            },
            child: _addFoodButtonLoadingState
                ? Row(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [WidgetService().loadingCircle()])
                : Row(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.add),
                      const SizedBox(width: 4),
                      Text(S.of(context).buttonAddFood),
                    ],
                  )),
      ],
    );
  }

  Widget _showSavedFoodList(
      Stream<List<SavedFood>> savedFoodToStream, StateSetter setState) {
    return StreamBuilder<List<SavedFood>>(
        stream: savedFoodToStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
                child: WidgetService().loadingCircle(color: Colors.cyan));
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error Error'));
          }

          _savedFoodList = snapshot.data ?? [];

          if (snapshot.data!.isEmpty) {
            return Center(
                child: Text('Vous n\'avez pas d\'aliment enregistré'));
          }

          return ListView.builder(
            itemCount: _savedFoodList.length,
            itemBuilder: (context, index) {
              return _buildSavedFoodCard(index);
            },
          );
        });
  }

  Widget _buildSavedFoodCard(int index) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final isaddedToGrocery = _savedFoodList[index].addedToGrocery;
    bool isAddButtonLoading = false;

    return StatefulBuilder(builder: (context, foodCardSetState) {
      return Card(
        margin: const EdgeInsets.all(8),
        color: isDarkMode ? Colors.black26 : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                  margin: const EdgeInsets.only(right: 12),
                  child: GestureDetector(
                      onTap: () async {
                        await GroceriesService().deletesavedFood(
                            savedfood: _savedFoodList[index],
                            householdId: householdId,
                            userId: userId,
                            typeOfGroceryList: typeOfGroceryList);
                      },
                      child: const Icon(Icons.delete_outlined,
                          color: Colors.redAccent))),
              ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CustomNetworkImage(
                      imageUrl: _savedFoodList[index].imgUrl)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(left: 16, top: 4),
                      child: Text(
                        _savedFoodList[index].name,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            overflow: TextOverflow.ellipsis),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        IconButton(
                          onPressed: () {
                            if (_savedFoodList[index].quantity > 0) {
                              foodCardSetState(() {
                                _savedFoodList[index].quantity--;
                              });
                            }
                          },
                          icon: const Icon(Icons.remove_circle_outline),
                          color: Colors.grey,
                        ),
                        Text(
                          '${_savedFoodList[index].quantity}',
                          style: const TextStyle(fontSize: 16),
                        ),
                        IconButton(
                          onPressed: () {
                            if (_savedFoodList[index].quantity < 99) {
                              foodCardSetState(() {
                                _savedFoodList[index].quantity++;
                              });
                            }
                          },
                          icon: const Icon(Icons.add_circle_outline),
                          color: Colors.green,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              IconButton(
                onPressed: () async {
                  if (!isaddedToGrocery) {
                    foodCardSetState(() {
                      isAddButtonLoading = true;
                    });
                    await GroceriesService().addSavedFoodToGrocery(
                        savedFood: _savedFoodList[index],
                        householdId: householdId,
                        userId: userId,
                        typeOfGroceryList: typeOfGroceryList);
                    foodCardSetState(() {
                      isAddButtonLoading = false;
                    });
                  }
                },
                style: IconButton.styleFrom(
                  backgroundColor:
                      isaddedToGrocery ? Colors.green[800] : Colors.redAccent,
                  foregroundColor: Colors.white,
                  elevation: isaddedToGrocery ? 0 : null,
                  shape: RoundedRectangleBorder(
                    // forme carrée
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                  ),
                ),
                icon: isAddButtonLoading
                    ? WidgetService().loadingCircle(size: 30)
                    : isaddedToGrocery
                        ? Icon(
                            Icons.done,
                            color: Colors.white,
                            size: 24,
                          )
                        : Icon(
                            Icons.add,
                            color: Colors.white,
                          ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Future<void> addFoodButton(BuildContext context, String householdId,
      String userId, TypeOfGroceryList typeOfGroceryList) async {
    if (_foodNameFormKey.currentState!.validate()) {
      try {
        Member member = Member(DateTime.now(), 5, 'A1AU6adC6H9d3777lIO1',
            'KkWXYpXzoPYhKVfwmAn56duScUr2', '', '', '');

        final stringQuantity = FormController.quantite_aliment_controller.text;
        int quantity = 0;
        if (stringQuantity != '') {
          quantity = int.parse(stringQuantity);
        }

        Food food = Food(
            addedBy: member.id,
            dateAdded: DateTime.now().toUtc(),
            description: FormController.descr_aliment_controller.text,
            id: '', //this field is treated later in GroceryService
            imgUrl: '', //this field is treated later in GroceryService
            isPurchased: false,
            name: FormController.nom_aliment_controller.text,
            quantity: quantity);
        // in this case: typeOfGroceryList is userGrocery
        await GroceriesService().addFoodToGrocery(
            food: food,
            foodImage: _imageToUpload,
            userId: userId,
            householdId: householdId,
            typeOfGroceryList: typeOfGroceryList);
      } finally {
        Navigator.of(context).pop(true);
      }
    }
  }
}
