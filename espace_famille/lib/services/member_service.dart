import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/services/request_handler.dart';
import 'package:espace_famille/utils/firebase_collections.dart';
import 'package:firebase_storage/firebase_storage.dart';

class MemberService {
  MemberService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<Member?> getMember(String userId) async {
    if (userId.isEmpty) return null;

    return await RequestHandler.runWithResult<Member?>(() async {
      final doc = await _firestore.collection(FirebaseCollections.colMembers).doc(userId).get();

      if (doc.exists && doc.data() != null) {
        Member member = Member.fromJson({...doc.data()!, 'id': doc.id});
        return member;
      } else {
        return null;
      }
    }, defaultValue: null);
  }

  Future<void> updateMemberProfile({required Member updatedMember, required String currentImgUrl}) async {
    await RequestHandler.run(() async {
      await _firestore.collection(FirebaseCollections.colMembers).doc(updatedMember.id).update(updatedMember.toJson());

      if (updatedMember.profileImgUrl != currentImgUrl && currentImgUrl.isNotEmpty) {
        await FirebaseStorage.instance.refFromURL(currentImgUrl).delete();
      }
    });
  }

  Stream<List<Member>> streamHouseholdMembers(String householdId) {
    return _firestore
        .collection(FirebaseCollections.colMembers)
        .where('householdId', isEqualTo: householdId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Member.fromJson({...doc.data(), 'id': doc.id})).toList();
    });
  }
}
