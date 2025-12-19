import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/services/member_service.dart';
import 'package:espace_famille/services/request_handler.dart';
import 'package:espace_famille/utils/firebase_collections.dart';
import 'package:firebase_storage/firebase_storage.dart';

class HouseholdService {
  HouseholdService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late final FirebaseCollections _col = FirebaseCollections(firestore: _firestore);

  void _checkConnection(bool connectionState) {
    if (connectionState) {
      _firestore.enableNetwork();
    } else {
      _firestore.disableNetwork();
    }
  }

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

  Future<Household?> getHouseholdById(String householdId) {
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
      await _firestore
          .collection(FirebaseCollections.colHouseholds)
          .doc(updatedHousehold.id)
          .update(updatedHousehold.toJson());

      if (updatedHousehold.imgUrl != currentImgUrl && currentImgUrl.isNotEmpty) {
        await FirebaseStorage.instance.refFromURL(currentImgUrl).delete();
      }
    });
  }

  Future<List<Household>> getMemberHouseholds({required String memberId, bool includeUser = false}) async {
    return await RequestHandler.runWithResult<List<Household>>(() async {
      List<Household> households = [];

      if (includeUser) {
        final memberDoc = await _col.getMembers().doc(memberId).get();
        if (memberDoc.data() != null) {
          Member member = Member.fromJson({...memberDoc.data()!, 'id': memberDoc.id});
          households.add(Household(member.id, member.username, '', member.profileImgUrl));
        } else {
          return households;
        }
      }

      final householdsMembersSnap = await _col.getHouseholdMembers().where('memberId', isEqualTo: memberId).get();
      final householdsMembers = householdsMembersSnap.docs.map((doc) => HouseholdMembers.fromJson(doc.data())).toList();

      for (final hm in householdsMembers) {
        final household = await _col.getHouseholds().doc(hm.householdId).get();
        if (household.data() != null) {
          households.add(Household.fromJson(household.data()!));
        }
      }

      return households;
    }, defaultValue: []);
  }
}
