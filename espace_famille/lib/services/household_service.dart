import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/services/member_service.dart';
import 'package:espace_famille/services/request_handler.dart';
import 'package:espace_famille/utils/firebase_collections.dart';
import 'package:firebase_storage/firebase_storage.dart';

class HouseholdService {
  HouseholdService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<bool> joinHouseholdWithCode(String codeRequested, String userId) async {
    return RequestHandler.runWithResult<bool>(() async {
      final currentMember = await MemberService().getMember(userId);

      if (currentMember == null) {
        return false; // join failed
      }

      final querySnapshot = await _firestore
          .collection(FirebaseCollections.colHouseholds)
          .where('code', isEqualTo: codeRequested)
          .get();

      if (querySnapshot.docs.isEmpty) {
        return false; // join failed
      }

      if (querySnapshot.size > 1) {
        throw FirebaseException(
          plugin: 'HouseHold Similar Code Error',
          code: 'more-than-1-hoousehold-with-same-code',
          message: '${querySnapshot.size} households has the same codes',
        );
      }
      final doc = querySnapshot.docs.first;

      await _firestore.collection(FirebaseCollections.colMembers).doc(userId).update({'householdId': doc.id});

      return true; //join succesfully
    }, defaultValue: false);
  }

  Future<Household?> getHouseldById(String householdId) {
    return RequestHandler.runWithResult<Household?>(() async {
      final householdDoc = await _firestore.collection(FirebaseCollections.colHouseholds).doc(householdId).get();

      if (householdDoc.data() == null) {
        return null;
      }
      return Household.fromJson({...householdDoc.data()!, 'id': householdDoc.id});
    }, defaultValue: null);
  }

  Stream<Household?> streamHousehold(String householdId) {
    return _firestore.collection(FirebaseCollections.colHouseholds).doc(householdId).snapshots().map((snapshot) {
      if (snapshot.data() == null) return null;
      return Household.fromJson({...snapshot.data()!, 'id': snapshot.id});
    });
  }

  Future<void> updateHouseholdProfile({required Household updatedHousehold, required String currentImgUrl}) async {
    await RequestHandler.run(() async {
      await _firestore.collection(FirebaseCollections.colHouseholds).doc(updatedHousehold.id).update(updatedHousehold.toJson());

      if (updatedHousehold.imgUrl != currentImgUrl && currentImgUrl.isNotEmpty) {
        await FirebaseStorage.instance.refFromURL(currentImgUrl).delete();
      }
    });
  }
}
