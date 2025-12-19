import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseCollections {
  static String colHouseholds = 'households';
  static String colMembers = 'members';
  static String colPosts = 'posts';
  static String colComments = 'comments';
  static String colPostsLikes = 'postsLikes';
  static String colFoods = 'foods';
  static String colSavedFoods = 'savedFoods';
  static String colHouseHoldsMembers = 'households_members';

  static String storagePostsImagesPath = 'posts_images';
  static String storageFoodImagesPath = 'groceryImages';
  static String storageProfileImagesPath = 'profile_images';
  static String storageHouseholdImagesPath = 'household_images';

  final FirebaseFirestore firestore;

  FirebaseCollections({required this.firestore});

  CollectionReference<Map<String, dynamic>> getHouseholds() {
    return firestore.collection(colHouseholds);
  }

  CollectionReference<Map<String, dynamic>> getMembers() {
    return firestore.collection(colMembers);
  }

  CollectionReference<Map<String, dynamic>> getHouseholdMembers() {
    return firestore.collection(colHouseHoldsMembers);
  }

  CollectionReference<Map<String, dynamic>> getMemberFoods({required String memberId}) {
    return firestore.collection(colMembers).doc(memberId).collection(colFoods);
  }

  CollectionReference<Map<String, dynamic>> getHouseholdFoods({required String householdId}) {
    return firestore.collection(colHouseholds).doc(householdId).collection(colFoods);
  }

  CollectionReference<Map<String, dynamic>> getMemberSavedFoods({required String memberId}) {
    return firestore.collection(colMembers).doc(memberId).collection(colSavedFoods);
  }

  CollectionReference<Map<String, dynamic>> getHouseholdSavedFoods({required String householdId}) {
    return firestore.collection(colHouseholds).doc(householdId).collection(colSavedFoods);
  }

  CollectionReference<Map<String, dynamic>> getPostsLikes({required String householdId}) {
    return firestore.collection(colHouseholds).doc(householdId).collection(colPostsLikes);
  }

  CollectionReference<Map<String, dynamic>> getPosts({required String householdId}) {
    return firestore.collection(FirebaseCollections.colHouseholds).doc(householdId).collection(FirebaseCollections.colPosts);
  }

  CollectionReference<Map<String, dynamic>> getComments({required String householdId}) {
    return firestore
        .collection(FirebaseCollections.colHouseholds)
        .doc(householdId)
        .collection(FirebaseCollections.colComments);
  }
}
