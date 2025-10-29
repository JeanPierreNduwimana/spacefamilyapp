import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:espace_famille/services/services_manager.dart';
import 'package:espace_famille/services/shared_service.dart';
import 'package:espace_famille/utils/shared_static_values.dart';
import 'package:espace_famille/widgets/widget_service.dart';
import 'package:flutter/cupertino.dart';
import '../models/transfer_models.dart';

class GroceriesService {
  GroceriesService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Request of Grocery List
  Future<List<List<Food>>> getGroceryList(
      String userId, List<Household> households) async {
    return ServicesManager.runWithResult<List<List<Food>>>(() async {
      List<List<Food>> result = [];
      result.add(await _getUserGroceryList(userId));
      for (final household in households) {
        result.add(await _getHouseholdGroceryList(household.id));
      }
      return result;
    }, defaultValue: []);
  }

  /// this method is called by [getGroceryList] to get user's grocery list
  Future<List<Food>> _getUserGroceryList(String userId) async {
    QuerySnapshot taskSnapshot = await _firestore
        .collection(SharedStaticValues.membersCollectionName)
        .doc(userId)
        .collection('Groceries')
        .get();
    return taskSnapshot.docs.map((doc) {
      return Food.fromJson(doc.data() as Map<String, dynamic>);
    }).toList()
      ..sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
  }

  /// this method is called by [getGroceryList] to get household's grocery list
  Future<List<Food>> _getHouseholdGroceryList(String householdId) async {
    QuerySnapshot taskSnapshot = await _firestore
        .collection(SharedStaticValues.organisationCollectionName)
        .doc(householdId)
        .collection('Groceries')
        .get();

    return taskSnapshot.docs.map((doc) {
      return Food.fromJson(doc.data() as Map<String, dynamic>);
    }).toList()
      ..sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
  }

  Stream<List<SavedFood>> getSavedFood(
      String userId, String householdId, TypeOfGroceryList typeOfGroceryList) {
    final groceryRef = getGroceryReference(
        typeOfGroceryList: typeOfGroceryList,
        householdId: householdId,
        userId: userId,
        isSavedGroceryRef: true);

    return groceryRef.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return SavedFood.fromJson(doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  Stream<List<Food>> streamUserGrocery(String userId) {
    return _firestore
        .collection(SharedStaticValues.membersCollectionName)
        .doc(userId)
        .collection('Groceries')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Food.fromJson(doc.data());
      }).toList()
        ..sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
    });
  }

  Stream<List<Food>> streamHouseholdGrocery(String userId, String householdId) {
    return _firestore
        .collection(SharedStaticValues.organisationCollectionName)
        .doc(householdId)
        .collection('Groceries')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Food.fromJson(doc.data());
      }).toList()
        ..sort((a, b) => b.dateAdded.compareTo(a.dateAdded));
    });
  }

  /// Request to add a food item to the grocery list
  Future<void> addFoodToGrocery(
      {required Food food,
      required File? foodImage,
      required String householdId,
      required String userId,
      required TypeOfGroceryList typeOfGroceryList}) async {
    await ServicesManager.run(() async {
      String? url;
      if (foodImage != null) {
        url = await SharedService().uploadImage(
            SharedStaticValues.storageGroceryImagesPath, foodImage);
      }

      food.imgUrl = url ?? '';

      CollectionReference groceryList = getGroceryReference(
          typeOfGroceryList: typeOfGroceryList,
          householdId: householdId,
          userId: userId);

      food.id = groceryList.doc().id;
      await groceryList.doc(food.id).set(food.toJson());
    });
  }

  /// Request for registration of a food
  Future<void> addSavedFoodToGrocery(
      {required SavedFood savedFood,
      required String householdId,
      required userId,
      required TypeOfGroceryList typeOfGroceryList}) async {
    await ServicesManager.run(() async {
      CollectionReference groceryList = getGroceryReference(
          typeOfGroceryList: typeOfGroceryList,
          householdId: householdId,
          userId: userId);
      String foodDocId = groceryList.doc().id;
      Food foodToAdd = Food(
          addedBy: userId,
          dateAdded: DateTime.now(),
          description: '',
          imgUrl: savedFood.imgUrl,
          id: foodDocId,
          isPurchased: false,
          name: savedFood.name,
          quantity: savedFood.quantity);

      await groceryList.doc(foodDocId).set(foodToAdd.toJson());

      await _changeStateSavedFoodAddedToGrocery(
          food: foodToAdd,
          householdId: householdId,
          userId: userId,
          typeOfGroceryList: typeOfGroceryList,
          newStateValue: true);
    });
  }

  /// Request to add a food item saved in the grocery store
  Future<void> addToSavedFoodList(
      {required Food food,
      required String householdId,
      required String userId,
      required TypeOfGroceryList typeOfGroceryList,
      required BuildContext context}) async {
    return await ServicesManager.run(() async {
      CollectionReference groceryList = getGroceryReference(
          typeOfGroceryList: typeOfGroceryList,
          householdId: householdId,
          userId: userId,
          isSavedGroceryRef: true);

      bool isFoodAlreadySaved = await isFoodExists(
          foodName: food.name,
          householdId: householdId,
          userId: userId,
          typeOfGroceryList: typeOfGroceryList,
          isSavedGroceryRef: true);

      if (isFoodAlreadySaved) {
        WidgetService.showDialogMessage(context,
            'This food is already saved 🍎\nTo delete it, go to saved food');
        return;
      }
      String foodDocId = groceryList.doc().id;
      SavedFood savedFood = SavedFood(
          imgUrl: food.imgUrl,
          id: foodDocId,
          name: food.name,
          dateAdded: DateTime.now(),
          addedToGrocery: false);
      await groceryList.doc(foodDocId).set(savedFood.toJson());
      await _changeStateSavedFoodAddedToGrocery(
          food: food,
          householdId: householdId,
          userId: userId,
          typeOfGroceryList: typeOfGroceryList,
          newStateValue: true);
    });
  }

  Future<bool> isFoodExists(
      {required String foodName,
      required String householdId,
      required String userId,
      required TypeOfGroceryList typeOfGroceryList,
      bool isSavedGroceryRef = false}) async {
    CollectionReference groceryList = getGroceryReference(
        typeOfGroceryList: typeOfGroceryList,
        householdId: householdId,
        userId: userId,
        isSavedGroceryRef: isSavedGroceryRef);

    QuerySnapshot existingFoods =
        await groceryList.where('name', isEqualTo: foodName).limit(1).get();

    return existingFoods.docs.isNotEmpty;
  }

  /// Query that changes the status of a food (purchased / not purchased)
  Future<Food?> setPurchasedFood(
      {required Food food,
      required String householdId,
      required String userId,
      required TypeOfGroceryList typeOfGroceryList}) async {
    return await ServicesManager.runWithResult<Food?>(() async {
      final groceryRef = getGroceryReference(
          typeOfGroceryList: typeOfGroceryList,
          householdId: householdId,
          userId: userId);
      DocumentReference foodDoc = groceryRef.doc(food.id);
      foodDoc.update({'isPurchased': !food.isPurchased});
      DocumentSnapshot updatedFood = await foodDoc.get();

      return Food.fromJson(updatedFood.data() as Map<String, dynamic>);
    }, defaultValue: null);
  }

  /// Query that deletes a food item in the grocery store
  Future<void> deleteFoodFromGrocery(
      {required Food food,
      required String householdId,
      required String userId,
      required TypeOfGroceryList typeOfGroceryList}) async {
    await ServicesManager.run(() async {
      final groceryRef = getGroceryReference(
          typeOfGroceryList: typeOfGroceryList,
          householdId: householdId,
          userId: userId);
      await groceryRef.doc(food.id).delete();
      if (food.imgUrl != '') {
        await SharedService().deleteImage(food.imgUrl);
      }

      await _changeStateSavedFoodAddedToGrocery(
          food: food,
          householdId: householdId,
          userId: userId,
          typeOfGroceryList: typeOfGroceryList,
          newStateValue: false);
    });
  }

  Future<void> _changeStateSavedFoodAddedToGrocery(
      {required Food food,
      required String householdId,
      required String userId,
      required TypeOfGroceryList typeOfGroceryList,
      required bool newStateValue}) async {
    final groceryRef = await getGroceryReference(
            typeOfGroceryList: typeOfGroceryList,
            householdId: householdId,
            userId: userId,
            isSavedGroceryRef: true)
        .where('name', isEqualTo: food.name)
        .get();

    if (groceryRef.docs.isNotEmpty) {
      for (final savedFoodDoc in groceryRef.docs) {
        await savedFoodDoc.reference.update({'addedToGrocery': newStateValue});
      }
    }
  }

  /// Query that deletes a food from the list of saved foods
  Future<void> deletesavedFood(
      {required SavedFood savedfood,
      required String householdId,
      required String userId,
      required TypeOfGroceryList typeOfGroceryList}) async {
    await ServicesManager.run(() async {
      final groceryRef = getGroceryReference(
          typeOfGroceryList: typeOfGroceryList,
          householdId: householdId,
          userId: userId,
          isSavedGroceryRef: true);
      await groceryRef.doc(savedfood.id).delete();
    });
  }

  CollectionReference getGroceryReference(
      {required TypeOfGroceryList typeOfGroceryList,
      required String householdId,
      required String userId,
      isSavedGroceryRef = false}) {
    if (typeOfGroceryList == TypeOfGroceryList.housholdGrocery) {
      return _firestore
          .collection(SharedStaticValues.organisationCollectionName)
          .doc(householdId)
          .collection(isSavedGroceryRef ? 'SavedGroceries' : 'Groceries');
    } else {
      return _firestore
          .collection(SharedStaticValues.membersCollectionName)
          .doc(userId)
          .collection(isSavedGroceryRef ? 'SavedGroceries' : 'Groceries');
    }
  }
}

enum TypeOfGroceryList { housholdGrocery, userGrocery }
