import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:espace_famille/models/food_transfer.dart';
import 'package:espace_famille/services/request_handler.dart';
import 'package:espace_famille/services/shared_service.dart';
import 'package:espace_famille/utils/firebase_collections.dart';
import 'package:espace_famille/widgets/message_display.dart';
import 'package:flutter/cupertino.dart';
import 'package:espace_famille/models/context_models.dart';

class GroceriesService {
  GroceriesService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late final FirebaseCollections _col = FirebaseCollections(_firestore);

  /*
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
  } */

  Stream<List<SavedFood>> streamUserSavedFood(String memberId) {
    return _col.getUserSavedFoodsQuery(memberId: memberId).snapshots().map((
      snapshot,
    ) {
      return snapshot.docs.map((doc) {
        return SavedFood.fromJson(doc.data());
      }).toList();
    });
  }

  Stream<List<SavedFood>> streamHouseholdSavedFood(String household) {
    return _col
        .getHouseholdSavedFoodsQuery(householdId: household)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return SavedFood.fromJson(doc.data());
          }).toList();
        });
  }

  Stream<List<Food>> streamUserFoods(String memberId) {
    return _col.getUserFoodsQuery(memberId: memberId).snapshots().map((
      snapshot,
    ) {
      return snapshot.docs.map((doc) {
        return Food.fromJson(doc.data());
      }).toList()..sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
    });
  }

  Stream<List<Food>> streamHouseholdFoods(String currentHouseholdId) {
    return _firestore
        .collection(FirebaseCollections.colHouseholds)
        .doc(currentHouseholdId)
        .collection('Groceries')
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
  }) async {
    await RequestHandler.run(() async {
      String? url;
      if (foodImageFile != null) {
        url = await SharedService().uploadImage(
          FirebaseCollections.storageGroceryImagesPath,
          foodImageFile,
        );
      }

      food.imgUrl = url ?? '';

      food.foodId = _col.getFoodsRef().doc().id;

      await _col.getFoodsRef().doc(food.foodId).set(food.toJson());
    });
  }

  Future<void> updateFoodImage({
    required Food food,
    required File? foodImageFile,
    required GroceryContextMultipleHouseholds groceryContext,
  }) async {
    await RequestHandler.run(() async {
      String? url;
      if (foodImageFile != null) {
        url = await SharedService().uploadImage(
          FirebaseCollections.storageGroceryImagesPath,
          foodImageFile,
        );
      }

      if (url != null) {
        food.imgUrl = url;
        await updateFood(food);
      }
    });
  }

  Future<void> updateFood(Food food) async {
    await RequestHandler.run(() async {
      await _col.getFoodsRef().doc(food.foodId).update(food.toJson());
    });
  }

  Future<void> updateSavedFood(SavedFood savedFood) async {
    await RequestHandler.run(() async {
      await _col
          .getSavedFoodsRef()
          .doc(savedFood.id)
          .update(savedFood.toJson());
    });
  }

  /// Request for registration of a food
  Future<void> addFoodFromSavedFood({
    required SavedFood savedFood,
    required GroceryContextMultipleHouseholds groceryContext,
  }) async {
    await RequestHandler.run(() async {
      if (!savedFood.addedToGrocery) {
        // create an id for the new food
        String newFoodId = _col.getFoodsRef().doc().id;
        // change the foodId of the savedFood to make the relation
        savedFood.foodId = newFoodId;
        // change the addedToGrocery state of savedFood
        savedFood.addedToGrocery = true;

        //TODO: Verifier le householdId ici
        Food foodToAdd = Food.fromSavedFood(
          savedFood: savedFood,
          addedBy: groceryContext.member.id,
          houseHoldId: groceryContext.households.id,
        );
        await _col.getFoodsRef().doc(newFoodId).set(foodToAdd.toJson());
        await updateSavedFood(savedFood);
      }
    });
  }

  /// Request to add a food item saved in the grocery store
  Future<void> addSavedFoodFromFood({
    required Food food,
    required GroceryContextMultipleHouseholds groceryContext,
    required BuildContext context,
  }) async {
    return await RequestHandler.run(() async {
      bool foodAlreadySaved = await isFoodSaved(groceryContext, food);
      if (foodAlreadySaved) {
        MessageDisplay.showDialogMessage(
          context,
          'This food is already saved 🍎\nTo delete it, go to saved food',
        );
        return;
      }
      String newSavedfoodDocId = _col.getSavedFoodsRef().doc().id;
      SavedFood savedFood = SavedFood.fromFood(
        food: food,
        newSavedFoodId: newSavedfoodDocId,
        addedToGrocery: true,
      );
      await _col
          .getSavedFoodsRef()
          .doc(newSavedfoodDocId)
          .set(savedFood.toJson());
    });
  }

  Future<bool> isFoodExists({required String foodId}) async {
    final food = await _col.getFoodsRef().doc(foodId).get();
    return food.exists;
  }

  Future<bool> isFoodSaved(
    GroceryContextMultipleHouseholds groceryContext,
    Food food,
  ) async {
    bool isFoodSaved = false;
    if (groceryContext.typeOfGroceryList == TypeOfGroceryList.userGrocery) {
      final relatedUserSavedFoods = await _col
          .getUserSavedFoodsQuery(memberId: groceryContext.member.id)
          .where('foodId', isEqualTo: food.foodId)
          .limit(1)
          .get();
      isFoodSaved = relatedUserSavedFoods.docs.isEmpty;
    } else {
      final relatedUserSavedFoods = await _col
          .getHouseholdFoodsQuery(householdId: groceryContext.households.id)
          .where('foodId', isEqualTo: food.foodId)
          .limit(1)
          .get();
      isFoodSaved = relatedUserSavedFoods.docs.isEmpty;
    }

    return isFoodSaved;
  }

  /// request that deletes a food item in the grocery
  Future<void> deleteFood({
    required Food food,
    required GroceryContextMultipleHouseholds groceryContext,
  }) async {
    await RequestHandler.run(() async {
      await _col.getFoodsRef().doc(food.foodId).delete();
      if (food.imgUrl != '') {
        await SharedService().deleteImage(food.imgUrl);
      }
      final foodSaved = await isFoodSaved(groceryContext, food);
      if (foodSaved) {
        final savedFood = SavedFood.fromFood(
          food: food,
          newSavedFoodId: '',
          addedToGrocery: false,
        );
        await updateSavedFood(savedFood);
      }
    });
  }

  /// Query that deletes a food from the list of saved foods
  Future<void> deletesavedFood({
    required SavedFood savedfood,
    required GroceryContextMultipleHouseholds groceryContext,
  }) async {
    await RequestHandler.run(() async {
      await _col.getSavedFoodsRef().doc(savedfood.id).delete();
    });
  }
}

enum TypeOfGroceryList { housholdGrocery, userGrocery }
