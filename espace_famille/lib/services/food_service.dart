import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:espace_famille/models/context_models.dart';
import 'package:espace_famille/services/request_handler.dart';
import 'package:espace_famille/services/shared_service.dart';
import 'package:espace_famille/utils/firebase_collections.dart';
import 'package:espace_famille/widgets/message_display.dart';
import 'package:flutter/cupertino.dart';
import 'package:espace_famille/models/food_models.dart';

class FoodService {
  FoodService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late final FirebaseCollections _col = FirebaseCollections(firestore: _firestore);

  void _checkConnection(bool connectionState) {
    if (connectionState) {
      _firestore.enableNetwork();
    } else {
      _firestore.disableNetwork();
    }
  }

  /// Request of Grocery List
  Future<List<FoodListByType>> getFoodListByType(ScreenContextMultipleHouseholds screenManager) async {
    return RequestHandler.runWithResult<List<FoodListByType>>(() async {
      List<FoodListByType> result = [];

      for (int i = 0; i < screenManager.households.length; i++) {
        var household = screenManager.households[i];

        if (i == 0) {
          result.add(
            FoodListByType(
              householdOrUserId: household.id,
              foodListTitleName: "My Grocery",
              isUserFoodList: true,
              foodList: await _get3UnpurchasedMemberFoods(household.id, screenManager.connectionCheck),
              foodListToStream: streamMemberFoods(screenManager.member.id),
              typeOfFoodList: TypeOfFoodList.memberFoods,
              relatedImgUrl: household.imgUrl,
            ),
          );
        } else {
          result.add(
            FoodListByType(
              householdOrUserId: household.id,
              foodListTitleName: household.name,
              foodList: await _get3UnpurchasedHouseholdFoods(household.id, screenManager.connectionCheck),
              foodListToStream: streamHouseholdFoods(household.id),
              typeOfFoodList: TypeOfFoodList.householdFoods,
              relatedImgUrl: household.imgUrl,
            ),
          );
        }
      }
      return result;
    }, defaultValue: []);
  }

  /// this method is called by [getFoodListByType] to get a user's 3Unpurchased food list
  Future<List<Food>> _get3UnpurchasedMemberFoods(String memberId, bool connectionState) async {
    _checkConnection(connectionState);

    final taskSnapshot = await _col
        .getMemberFoods(memberId: memberId)
        .where('isPurchased', isEqualTo: false)
        .orderBy('dateAdded', descending: true)
        .limit(3)
        .get();

    return taskSnapshot.docs.map((doc) {
      return Food.fromJson(doc.data());
    }).toList()..sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
  }

  /// this method is called by [getFoodListByType] to get a household's 3 Unpurchased food list
  Future<List<Food>> _get3UnpurchasedHouseholdFoods(String householdId, bool connectionState) async {
    _checkConnection(connectionState);
    final foodsSnap = await _col
        .getHouseholdFoods(householdId: householdId)
        .where('isPurchased', isEqualTo: false)
        .orderBy('dateAdded', descending: true)
        .limit(3)
        .get();

    return foodsSnap.docs.map((doc) {
      return Food.fromJson(doc.data());
    }).toList()..sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
  }

  Stream<List<SavedFood>> streamSavedFood(FoodsContext foodsContext) {
    final foodListRef = _getFoodsReference(foodsContext: foodsContext, isSavedfoodsRef: true);

    return foodListRef.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return SavedFood.fromJson(doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  Stream<List<Food>> streamMemberFoods(String memberId) {
    return _col.getMemberFoods(memberId: memberId).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Food.fromJson(doc.data());
      }).toList()..sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
    });
  }

  Stream<List<Food>> streamHouseholdFoods(String householdId) {
    return _col.getHouseholdFoods(householdId: householdId).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Food.fromJson(doc.data());
      }).toList()..sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
    });
  }

  /// Request to add a food item to the grocery list
  Future<void> addFood({required Food food, required File? foodImageFile, required FoodsContext foodsContext}) async {
    await RequestHandler.run(() async {
      String? url;
      if (foodImageFile != null) {
        url = await SharedService().uploadImage(FirebaseCollections.storageFoodImagesPath, foodImageFile);
      }

      food.imgUrl = url ?? '';

      CollectionReference foodListRef = _getFoodsReference(foodsContext: foodsContext);

      food.id = foodListRef.doc().id;
      await foodListRef.doc(food.id).set(food.toJson());
    });
  }

  Future<void> updateFoodImage({
    required Food food,
    required File? foodImageFile,
    required FoodsContext foodsContext,
  }) async {
    await RequestHandler.run(() async {
      String? url;
      if (foodImageFile != null) {
        url = await SharedService().uploadImage(FirebaseCollections.storageFoodImagesPath, foodImageFile);
      }

      if (url != null) {
        food.imgUrl = url;
        await updateFood(foodsContext, food);
      }
    });
  }

  Future<void> updateFood(FoodsContext foodsContext, Food food) async {
    await RequestHandler.run(() async {
      final foodsRef = _getFoodsReference(foodsContext: foodsContext);
      await foodsRef.doc(food.id).update(food.toJson());
    });
  }

  // Request to add a food from saved food
  Future<void> addSavedFoodToFoodList({required SavedFood savedFood, required FoodsContext foodsContext}) async {
    await RequestHandler.run(() async {
      CollectionReference foodListRef = _getFoodsReference(foodsContext: foodsContext);
      String foodDocId = foodListRef.doc().id;
      Food foodToAdd = Food(
        ownerId: foodsContext.member.id,
        dateAdded: DateTime.now(),
        description: '',
        imgUrl: savedFood.imgUrl,
        id: foodDocId,
        isPurchased: false,
        name: savedFood.name,
        quantity: savedFood.quantity,
        ownerUserName: foodsContext.member.username,
      );

      await addFood(food: foodToAdd, foodImageFile: null, foodsContext: foodsContext);

      //await foodListRef.doc(foodDocId).set(foodToAdd.toJson());

      await _setSavedFoodIsAddedToFoodList(food: foodToAdd, foodsContext: foodsContext, currentStateValue: true);
    });
  }

  /// Request to add a food item saved in the grocery store
  Future<void> addToSavedFoodList({
    required Food food,
    required FoodsContext foodsContext,
    required BuildContext context,
  }) async {
    return await RequestHandler.run(() async {
      CollectionReference foodListRef = _getFoodsReference(foodsContext: foodsContext, isSavedfoodsRef: true);

      bool foodNameAlreadySaved = await isFoodExists(foodName: food.name, foodsContext: foodsContext, isSavedfoodsRef: true);

      if (foodNameAlreadySaved) {
        MessageDisplay.showDialogMessage(context, 'This food is already saved 🍎\nTo delete it, go to saved food');
        return;
      }
      String foodDocId = foodListRef.doc().id;
      SavedFood savedFood = SavedFood(
        imgUrl: food.imgUrl,
        id: foodDocId,
        name: food.name,
        dateAdded: DateTime.now(),
        addedToFoodList: false,
      );
      await foodListRef.doc(foodDocId).set(savedFood.toJson());
      await _setSavedFoodIsAddedToFoodList(food: food, foodsContext: foodsContext, currentStateValue: true);
    });
  }

  Future<bool> isFoodExists({
    required String foodName,
    required FoodsContext foodsContext,
    bool isSavedfoodsRef = false,
  }) async {
    CollectionReference foodListRef = _getFoodsReference(foodsContext: foodsContext, isSavedfoodsRef: isSavedfoodsRef);

    QuerySnapshot existingFoods = await foodListRef.where('name', isEqualTo: foodName).limit(1).get();

    return existingFoods.docs.isNotEmpty;
  }

  /// Query that changes the status of a food (purchased / not purchased)
  Future<Food?> setPurchasedFood({required Food food, required FoodsContext foodsContext}) async {
    return await RequestHandler.runWithResult<Food?>(() async {
      final foodsRef = _getFoodsReference(foodsContext: foodsContext);
      DocumentReference foodDoc = foodsRef.doc(food.id);
      foodDoc.update({'isPurchased': !food.isPurchased});
      DocumentSnapshot updatedFood = await foodDoc.get();

      return Food.fromJson(updatedFood.data() as Map<String, dynamic>);
    }, defaultValue: null);
  }

  /// Query that deletes a food item in the grocery store
  Future<void> deleteFood({required Food food, required FoodsContext foodsContext}) async {
    await RequestHandler.run(() async {
      final foodsRef = _getFoodsReference(foodsContext: foodsContext);
      await foodsRef.doc(food.id).delete();
      if (food.imgUrl != '') {
        await SharedService().deleteImage(food.imgUrl);
      }

      await _setSavedFoodIsAddedToFoodList(food: food, foodsContext: foodsContext, currentStateValue: false);
    });
  }

  Future<void> _setSavedFoodIsAddedToFoodList({
    required Food food,
    required FoodsContext foodsContext,
    required bool currentStateValue,
  }) async {
    final foodListRef = await _getFoodsReference(
      foodsContext: foodsContext,
      isSavedfoodsRef: true,
    ).where('name', isEqualTo: food.name).get();

    if (foodListRef.docs.isNotEmpty) {
      for (final savedFoodDoc in foodListRef.docs) {
        await savedFoodDoc.reference.update({'addedToGrocery': currentStateValue});
      }
    }
  }

  /// Query that deletes a food from the list of saved foods
  Future<void> deletesavedFood({required SavedFood savedfood, required FoodsContext foodsContext}) async {
    await RequestHandler.run(() async {
      final foodsRef = _getFoodsReference(foodsContext: foodsContext, isSavedfoodsRef: true);
      await foodsRef.doc(savedfood.id).delete();
    });
  }

  CollectionReference _getFoodsReference({required FoodsContext foodsContext, isSavedfoodsRef = false}) {
    if (foodsContext.typeOfFoodList == TypeOfFoodList.householdFoods) {
      if (isSavedfoodsRef) {
        return _col.getHouseholdSavedFoods(householdId: foodsContext.household.id);
      } else {
        return _col.getHouseholdFoods(householdId: foodsContext.household.id);
      }
    } else {
      if (isSavedfoodsRef) {
        return _col.getMemberSavedFoods(memberId: foodsContext.member.id);
      } else {
        return _col.getMemberFoods(memberId: foodsContext.member.id);
      }
    }
  }
}

enum TypeOfFoodList { householdFoods, memberFoods }
