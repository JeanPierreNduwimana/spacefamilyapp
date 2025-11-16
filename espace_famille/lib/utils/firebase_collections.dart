import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseCollections {
  //FireStore collections
  static String colHouseholds = 'households';
  static String colMembers = 'members';
  static String colFoods = 'foods';
  static String colSavedFoods = 'foods';
  static String colPosts = 'posts';
  static String colComments = 'comments';

  //Storage Collections
  static String storagePostsImagesPath = 'posts_images';
  static String storageGroceryImagesPath = 'groceryImages';

  //Some properties used for Queries
  final String _householdId = 'householdId';
  final String _addedBy = 'addedBy';
  final String _emptyField = '';

  final FirebaseFirestore _firestore;
  FirebaseCollections(this._firestore);

  Query<Map<String, dynamic>> getUserFoodsQuery({required String memberId}) {
    return _firestore
        .collection(colFoods)
        .where(_addedBy, isEqualTo: memberId)
        .where(_householdId, isEqualTo: _emptyField);
  }

  Query<Map<String, dynamic>> getHouseholdFoodsQuery({
    required String householdId,
  }) {
    return _firestore
        .collection(colFoods)
        .where(_householdId, isEqualTo: householdId);
  }

  Query<Map<String, dynamic>> getHouseholdSavedFoodsQuery({
    required String householdId,
  }) {
    return _firestore
        .collection(colSavedFoods)
        .where(_householdId, isEqualTo: householdId);
  }

  Query<Map<String, dynamic>> getUserSavedFoodsQuery({
    required String memberId,
  }) {
    return _firestore
        .collection(colSavedFoods)
        .where(_addedBy, isEqualTo: memberId);
  }

  CollectionReference getFoodsRef() {
    return _firestore.collection(colFoods);
  }

  CollectionReference getSavedFoodsRef() {
    return _firestore.collection(colSavedFoods);
  }

  CollectionReference getMemberRef() {
    return _firestore.collection(colMembers);
  }
}
