import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/services/request_handler.dart';
import 'package:espace_famille/utils/firebase_collections.dart';
import 'package:firebase_storage/firebase_storage.dart';

class MemberService {
  MemberService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late final FirebaseCollections _col = FirebaseCollections(firestore: _firestore);

  void _checkConnection(bool connectionState) {
    if (connectionState) {
      _firestore.enableNetwork();
    } else {
      _firestore.disableNetwork();
    }
  }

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

  Stream<List<HouseholdMembers>> streamHouseholdMembers(String householdId) {
    return _firestore
        .collection(FirebaseCollections.colHouseHoldsMembers)
        .where('householdId', isEqualTo: householdId)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) => HouseholdMembers.fromJson(doc.data())).toList();
        });
  }

  Future<List<Member>> getHouseholdMembers(List<HouseholdMembers> householdMembers) async {
    final List<Member> members = [];

    for (final hm in householdMembers) {
      final doc = await _col.getMembers().doc(hm.memberId).get();
      if (doc.data() != null) {
        members.add(Member.fromJson(doc.data()!));
      }
    }

    return members;
  }
}
