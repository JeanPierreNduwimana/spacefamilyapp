import 'dart:io';

import 'package:espace_famille/generated/l10n.dart';
import 'package:espace_famille/models/context_models.dart';
import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/services/food_service.dart';
import 'package:espace_famille/utils/error_handling.dart';
import 'package:espace_famille/utils/form_controllers.dart';
import 'package:espace_famille/widgets/buttons.dart';
import 'package:espace_famille/widgets/image_display.dart';
import 'package:espace_famille/widgets/image_uploader.dart';
import 'package:espace_famille/widgets/widget_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

///* This class has a [DefaultTabController] that contains a [TabBarView] that shows two tabs.
/// 1st tab: [_showAddFoodForm] shows a form to add a food
/// 2nd tab: [_showSavedFoodList] shows a list of saved food in order to make a quick add *///

class AddFoodDialog {
  final BuildContext context;
  final FoodsContext foodsContext;

  AddFoodDialog({required this.context, required this.foodsContext});

  File? _imageToUpload;
  final _foodNameFormKey = GlobalKey<FormState>();
  List<SavedFood> _savedFoodList = [];

  Future<void> _runWithLoading(LoadingController controller, Future<void> Function() task) async {
    WidgetsBinding.instance.addPostFrameCallback((_) => controller.startLoading());
    try {
      await task();
    } finally {
      WidgetsBinding.instance.addPostFrameCallback((_) => controller.stopLoading());
    }
  }

  void show() {
    final formLoadingController = LoadingController();
    final savedFoodLoadingController = LoadingController();

    ImageUploader.uploadedImage = null;
    FormController.nom_aliment_controller.text = '';
    FormController.descr_aliment_controller.text = '';
    FormController.quantite_aliment_controller.text = '';

    final saveFoodListToStream = FoodService().streamSavedFood(foodsContext);

    final bottomSheetFuture = showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (dialogContext) {
        return SizedBox(
          height: MediaQuery.of(dialogContext).size.height * 0.9, // takes 90% of the height,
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
                            mainAxisSize: MainAxisSize.min, // Adapte la hauteur au contenu
                            children: [
                              // Onglets (TabBar)
                              Container(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                decoration: const BoxDecoration(
                                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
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
                                    _showAddFoodForm(setState, formLoadingController),

                                    /// Here is the second tab that shows the list of saved food
                                    _showSavedFoodList(
                                      saveFoodListToStream,
                                      setState,
                                      savedFoodLoadingController,
                                    ),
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
                      Navigator.of(dialogContext).pop();
                    },
                    child: Container(
                      height: 60,
                      color: Colors.grey.withOpacity(0.2),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [Icon(Icons.close, color: Colors.black)],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );

    bottomSheetFuture.whenComplete(() {
      formLoadingController.dispose();
      savedFoodLoadingController.dispose();
    });
  }

  Widget _showAddFoodForm(StateSetter setState, LoadingController formLoadingController) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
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
              focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.cyan, width: 2.0)),
            ),
            validator: (value) => ErrorHandling.errorEmptyField(FormController.nom_aliment_controller.text),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: FormController.quantite_aliment_controller,
                cursorColor: Colors.redAccent,
                keyboardType: const TextInputType.numberWithOptions(signed: false, decimal: false),
                maxLength: 2,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  hintText: '${S.of(context).labelQuantityLong} ${S.of(context).labelOptionnal}',
                  focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.cyan, width: 2.0)),
                  counterText: '', // Cache l'affichage "0/2"
                ),
              ),
            ),
          SmallButton(
            onPressed: () {
              final currentValue = int.tryParse(FormController.quantite_aliment_controller.text) ?? 0;
              if (currentValue > 0) {
                FormController.quantite_aliment_controller.text = (currentValue - 1).toString();
              }
            },
            iconData: Icons.remove,
            secondaryButton: true,
            loadingController: formLoadingController,
          ),
          const SizedBox(width: 4),

          SmallButton(
            onPressed: () {
              final currentValue = int.tryParse(FormController.quantite_aliment_controller.text) ?? 0;
              if (currentValue < 99) {
                FormController.quantite_aliment_controller.text = (currentValue + 1).toString();
              }
            },
            iconData: Icons.add,
            loadingController: formLoadingController,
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
              ),
            ),
          ),
        ),
        ImageUploader.uploadedImage != null
            ? Container(
                height: 150,
                padding: EdgeInsets.symmetric(horizontal: 80),
                margin: const EdgeInsets.only(bottom: 16),
                child: ImageUploader.uploadedImage!,
              )
            : const SizedBox(),
        MainButton(
          buttonLabel: S.of(context).buttonUploadImage,
          icon: Icon(Icons.upload_outlined),
          mainButton: false,
          bordered: true,
          onPressed: () async {
            await _runWithLoading(formLoadingController, () async {
              var result = await ImageUploader.getImage();
              if (result != null && context.mounted) {
                setState(() {
                  _imageToUpload = result;
                  ImageUploader.uploadedImage = Image.file(result, fit: BoxFit.cover);
                });
              }
            });
          },
          elevation: 0,
          foregroundColor: Colors.red,
          loadingController: formLoadingController,
        ),
        ImageUploader.uploadedImage != null
            ? Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: MainButton(
                  buttonLabel: S.of(context).buttonDeleteImage,
                  icon: const Icon(Icons.delete_outlined),
                  onPressed: () async {
                    await _runWithLoading(formLoadingController, () async {
                      await ImageUploader.removeImage(setState);
                    });
                  },
                  elevation: 0,
                  backgroundColor: Colors.red.shade50,
                  foregroundColor: Colors.red,
                  loadingController: formLoadingController,
                ),
              )
            : const SizedBox(),
        const SizedBox(height: 20),

        MainButton(
          buttonLabel: S.of(context).buttonAddFood,
          icon: const Icon(Icons.add),
          onPressed: () async => _runWithLoading(formLoadingController, () => _addFoodButtonRequest(context)),
          backgroundColor: Colors.red,
          loadingController: formLoadingController,
        ),
      ],
    );
  }

  Widget _showSavedFoodList(
    Stream<List<SavedFood>> savedFoodToStream,
    StateSetter setState,
    LoadingController savedFoodLoadingController,
  ) {
    return StreamBuilder<List<SavedFood>>(
      stream: savedFoodToStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: WidgetService().loadingCircle(color: Colors.cyan));
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error Error'));
        }

        _savedFoodList = snapshot.data ?? [];

        if (snapshot.data!.isEmpty) {
          return Center(child: Text('Vous n\'avez pas d\'aliment enregistré'));
        }

        return ListView.builder(
          itemCount: _savedFoodList.length,
          itemBuilder: (context, index) {
            return _buildSavedFoodCard(index, savedFoodLoadingController);
          },
        );
      },
    );
  }

  Widget _buildSavedFoodCard(int index, LoadingController savedFoodLoadingController) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final isaddedToFoodList = _savedFoodList[index].addedToFoodList;

    return StatefulBuilder(
      builder: (context, foodCardSetState) {
        return Card(
          margin: const EdgeInsets.all(8),
          color: isDarkMode ? Colors.black26 : null,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SmallButton(
                  iconData: Icons.delete_outlined,
                  secondaryButton: true,
                  onPressedAsync: () async {
                    await _runWithLoading(
                      savedFoodLoadingController,
                      () => FoodService().deletesavedFood(savedfood: _savedFoodList[index], foodsContext: foodsContext),
                    );
                  },
                  elevation: 0,
                  backgroundColor: Colors.transparent,
                  loadingController: savedFoodLoadingController,
                ),
                ImageDisplay(imageUrl: _savedFoodList[index].imgUrl),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(left: 16, top: 4),
                        child: Text(
                          _savedFoodList[index].name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, overflow: TextOverflow.ellipsis),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          SmallButton(
                            onPressed: () {
                              if (_savedFoodList[index].quantity > 0) {
                                if (context.mounted) {
                                  foodCardSetState(() {
                                    _savedFoodList[index].quantity--;
                                  });
                                }
                              }
                            },
                            iconData: Icons.remove,
                            foregroundColor: Colors.grey,
                            secondaryButton: true,
                            size: 30,
                            loadingController: savedFoodLoadingController,
                          ),
                          Text(
                            '${_savedFoodList[index].quantity}',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey.shade700),
                          ),
                          SmallButton(
                            onPressed: () {
                              if (_savedFoodList[index].quantity < 99) {
                                if (context.mounted) {
                                  foodCardSetState(() {
                                    _savedFoodList[index].quantity++;
                                  });
                                }
                              }
                            },
                            iconData: Icons.add,
                            foregroundColor: Colors.green,
                            secondaryButton: true,
                            size: 30,
                            loadingController: savedFoodLoadingController,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),

                SmallButton(
                  onPressedAsync: () async {
                    if (!isaddedToFoodList) {
                      await _runWithLoading(
                        savedFoodLoadingController,
                        () => FoodService().addSavedFoodToFoodList(
                          savedFood: _savedFoodList[index],
                          foodsContext: foodsContext,
                        ),
                      );
                    }
                  },
                  iconData: isaddedToFoodList ? Icons.done : Icons.add,
                  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
                  elevation: isaddedToFoodList ? 0 : 2,
                  backgroundColor: isaddedToFoodList ? Colors.green[800] : Colors.redAccent,
                  loadingController: savedFoodLoadingController,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _addFoodButtonRequest(BuildContext context) async {
    if (_foodNameFormKey.currentState!.validate()) {
      try {
        final stringQuantity = FormController.quantite_aliment_controller.text;
        int quantity = 0;
        if (stringQuantity != '') {
          quantity = int.parse(stringQuantity);
        }

        Food food = Food(
          addedBy: foodsContext.member.id,
          dateAdded: DateTime.now().toUtc(),
          description: FormController.descr_aliment_controller.text,
          id: '', //this field is treated later in GroceryService
          imgUrl: '', //this field is treated later in GroceryService
          isPurchased: false,
          name: FormController.nom_aliment_controller.text,
          quantity: quantity,
        );
        // in this case: typeOfGroceryList is userGrocery
        await FoodService().addFood(food: food, foodImageFile: _imageToUpload, foodsContext: foodsContext);
      } finally {
        Navigator.of(context).pop(true);
      }
    }
  }
}
