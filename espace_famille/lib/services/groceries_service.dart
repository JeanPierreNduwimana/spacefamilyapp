import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:espace_famille/services/request_handler.dart';
import 'package:espace_famille/services/shared_service.dart';
import 'package:espace_famille/utils/shared_static_values.dart';
import 'package:espace_famille/widgets/message_display.dart';
import 'package:flutter/cupertino.dart';
import '../models/transfer_models.dart';
import 'package:espace_famille/models/context_models.dart';

class GroceriesService {
  GroceriesService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  void _checkConnection(bool connectionState) {
    if (connectionState) {
      _firestore.enableNetwork();
    } else {
      _firestore.disableNetwork();
    }
  }

  /// Request of Grocery List
  Future<List<GroceryListByType>> getGroceryListByType(
    ScreenContextMultipleHouseholds screenManager,
  ) async {
    return RequestHandler.runWithResult<List<GroceryListByType>>(() async {
      List<GroceryListByType> result = [];

      for (int i = 0; i < screenManager.households.length; i++) {
        var household = screenManager.households[i];

        if (i == 0) {
          result.add(
            GroceryListByType(
              householdOrUserId: household.id,
              groceryTitleName: "My Grocery",
              isUserGrocery: true,
              groceryList: await _getUserGroceryList(
                household.id,
                screenManager.connectionCheck,
              ),
              groceryToStream: streamUserGrocery(screenManager.member.id),
              typeOfGroceryList: TypeOfGroceryList.userGrocery,
              relatedImgUrl: household.imgUrl,
            ),
          );
        } else {
          result.add(
            GroceryListByType(
              householdOrUserId: household.id,
              groceryTitleName: household.name,
              groceryList: await _getHouseholdGroceryList(
                household.id,
                screenManager.connectionCheck,
              ),
              groceryToStream: streamHouseholdGrocery(
                screenManager.member.id,
                household.id,
              ),
              typeOfGroceryList: TypeOfGroceryList.housholdGrocery,
              relatedImgUrl: household.imgUrl,
            ),
          );
        }
      }
      return result;
    }, defaultValue: []);
  }

  /// this method is called by [getGroceryListByType] to get user's grocery list
  Future<List<Food>> _getUserGroceryList(
    String userId,
    bool connectionState,
  ) async {
    _checkConnection(connectionState);

    QuerySnapshot taskSnapshot = await _firestore
        .collection(SharedStaticValues.colMembers)
        .doc(userId)
        .collection(SharedStaticValues.colFoods)
        .get();
    return taskSnapshot.docs.map((doc) {
      return Food.fromJson(doc.data() as Map<String, dynamic>);
    }).toList()..sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
  }

  /// this method is called by [getGroceryListByType] to get household's grocery list
  Future<List<Food>> _getHouseholdGroceryList(
    String householdId,
    bool connectionState,
  ) async {
    _checkConnection(connectionState);
    QuerySnapshot taskSnapshot = await _firestore
        .collection(SharedStaticValues.colHouseholds)
        .doc(householdId)
        .collection(SharedStaticValues.colFoods)
        .get();

    return taskSnapshot.docs.map((doc) {
      return Food.fromJson(doc.data() as Map<String, dynamic>);
    }).toList()..sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
  }

  Stream<List<SavedFood>> getSavedFood(GroceryContext groceryContext) {
    final groceryRef = getGroceryReference(
      groceryContext: groceryContext,
      isSavedGroceryRef: true,
    );

    return groceryRef.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return SavedFood.fromJson(doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  Stream<List<Food>> streamUserGrocery(String userId) {
    return _firestore
        .collection(SharedStaticValues.colMembers)
        .doc(userId)
        .collection(SharedStaticValues.colFoods)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return Food.fromJson(doc.data());
          }).toList()..sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
        });
  }

  Stream<List<Food>> streamHouseholdGrocery(
    String userId,
    String currentHouseholdId,
  ) {
    return _firestore
        .collection(SharedStaticValues.colHouseholds)
        .doc(currentHouseholdId)
        .collection(SharedStaticValues.colFoods)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return Food.fromJson(doc.data());
          }).toList()..sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
        });
  }

  /// Request to add a food item to the grocery list
  Future<void> addFoodToGrocery({
    required Food food,
    required File? foodImageFile,
    required GroceryContext groceryContext,
  }) async {
    await RequestHandler.run(() async {
      String? url;
      if (foodImageFile != null) {
        url = await SharedService().uploadImage(
          SharedStaticValues.storageGroceryImagesPath,
          foodImageFile,
        );
      }

      food.imgUrl = url ?? '';

      CollectionReference groceryList = getGroceryReference(
        groceryContext: groceryContext,
      );

      food.id = groceryList.doc().id;
      await groceryList.doc(food.id).set(food.toJson());
    });
  }

  Future<void> updateFoodImage({
    required Food food,
    required File? foodImageFile,
    required GroceryContext groceryContext,
  }) async {
    await RequestHandler.run(() async {
      String? url;
      if (foodImageFile != null) {
        url = await SharedService().uploadImage(
          SharedStaticValues.storageGroceryImagesPath,
          foodImageFile,
        );
      }

      if (url != null) {
        food.imgUrl = url;
        await updateFood(groceryContext, food);
      }
    });
  }

  Future<void> updateFood(GroceryContext groceryContext, Food food) async {
    await RequestHandler.run(() async {
      final groceryRef = getGroceryReference(groceryContext: groceryContext);
      await groceryRef.doc(food.id).update(food.toJson());
    });
  }

  /// Request for registration of a food
  Future<void> addSavedFoodToGrocery({
    required SavedFood savedFood,
    required GroceryContext groceryContext,
  }) async {
    await RequestHandler.run(() async {
      CollectionReference groceryList = getGroceryReference(
        groceryContext: groceryContext,
      );
      String foodDocId = groceryList.doc().id;
      Food foodToAdd = Food(
        addedBy: groceryContext.member.id,
        dateAdded: DateTime.now(),
        description: '',
        imgUrl: savedFood.imgUrl,
        id: foodDocId,
        isPurchased: false,
        name: savedFood.name,
        quantity: savedFood.quantity,
      );

      await groceryList.doc(foodDocId).set(foodToAdd.toJson());

      await _changeStateSavedFoodAddedToGrocery(
        food: foodToAdd,
        groceryContext: groceryContext,
        newStateValue: true,
      );
    });
  }

  /// Request to add a food item saved in the grocery store
  Future<void> addToSavedFoodList({
    required Food food,
    required GroceryContext groceryContext,
    required BuildContext context,
  }) async {
    return await RequestHandler.run(() async {
      CollectionReference groceryList = getGroceryReference(
        groceryContext: groceryContext,
        isSavedGroceryRef: true,
      );

      bool isFoodAlreadySaved = await isFoodExists(
        foodName: food.name,
        groceryContext: groceryContext,
        isSavedGroceryRef: true,
      );

      if (isFoodAlreadySaved) {
        MessageDisplay.showDialogMessage(
          context,
          'This food is already saved 🍎\nTo delete it, go to saved food',
        );
        return;
      }
      String foodDocId = groceryList.doc().id;
      SavedFood savedFood = SavedFood(
        imgUrl: food.imgUrl,
        id: foodDocId,
        name: food.name,
        dateAdded: DateTime.now(),
        addedToGrocery: false,
      );
      await groceryList.doc(foodDocId).set(savedFood.toJson());
      await _changeStateSavedFoodAddedToGrocery(
        food: food,
        groceryContext: groceryContext,
        newStateValue: true,
      );
    });
  }

  Future<bool> isFoodExists({
    required String foodName,
    required GroceryContext groceryContext,
    bool isSavedGroceryRef = false,
  }) async {
    CollectionReference groceryList = getGroceryReference(
      groceryContext: groceryContext,
      isSavedGroceryRef: isSavedGroceryRef,
    );

    QuerySnapshot existingFoods = await groceryList
        .where('name', isEqualTo: foodName)
        .limit(1)
        .get();

    return existingFoods.docs.isNotEmpty;
  }

  /// Query that changes the status of a food (purchased / not purchased)
  Future<Food?> setPurchasedFood({
    required Food food,
    required GroceryContext groceryContext,
  }) async {
    return await RequestHandler.runWithResult<Food?>(() async {
      final groceryRef = getGroceryReference(groceryContext: groceryContext);
      DocumentReference foodDoc = groceryRef.doc(food.id);
      foodDoc.update({'isPurchased': !food.isPurchased});
      DocumentSnapshot updatedFood = await foodDoc.get();

      return Food.fromJson(updatedFood.data() as Map<String, dynamic>);
    }, defaultValue: null);
  }

  /// Query that deletes a food item in the grocery store
  Future<void> deleteFoodFromGrocery({
    required Food food,
    required GroceryContext groceryContext,
  }) async {
    await RequestHandler.run(() async {
      final groceryRef = getGroceryReference(groceryContext: groceryContext);
      await groceryRef.doc(food.id).delete();
      if (food.imgUrl != '') {
        await SharedService().deleteImage(food.imgUrl);
      }

      await _changeStateSavedFoodAddedToGrocery(
        food: food,
        groceryContext: groceryContext,
        newStateValue: false,
      );
    });
  }

  Future<void> _changeStateSavedFoodAddedToGrocery({
    required Food food,
    required GroceryContext groceryContext,
    required bool newStateValue,
  }) async {
    final groceryRef = await getGroceryReference(
      groceryContext: groceryContext,
      isSavedGroceryRef: true,
    ).where('name', isEqualTo: food.name).get();

    if (groceryRef.docs.isNotEmpty) {
      for (final savedFoodDoc in groceryRef.docs) {
        await savedFoodDoc.reference.update({'addedToGrocery': newStateValue});
      }
    }
  }

  /// Query that deletes a food from the list of saved foods
  Future<void> deletesavedFood({
    required SavedFood savedfood,
    required GroceryContext groceryContext,
  }) async {
    await RequestHandler.run(() async {
      final groceryRef = getGroceryReference(
        groceryContext: groceryContext,
        isSavedGroceryRef: true,
      );
      await groceryRef.doc(savedfood.id).delete();
    });
  }

  CollectionReference getGroceryReference({
    required GroceryContext groceryContext,
    isSavedGroceryRef = false,
  }) {
    if (groceryContext.typeOfGroceryList == TypeOfGroceryList.housholdGrocery) {
      return _firestore
          .collection(SharedStaticValues.colHouseholds)
          .doc(groceryContext.household.id)
          .collection(
            isSavedGroceryRef ? 'SavedGroceries' : SharedStaticValues.colFoods,
          );
    } else {
      return _firestore
          .collection(SharedStaticValues.colMembers)
          .doc(groceryContext.member.id)
          .collection(
            isSavedGroceryRef ? 'SavedGroceries' : SharedStaticValues.colFoods,
          );
    }
  }
}

enum TypeOfGroceryList { housholdGrocery, userGrocery }
