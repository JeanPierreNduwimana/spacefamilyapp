import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/services/member_service.dart';
import 'package:espace_famille/services/services_manager.dart';
import 'package:espace_famille/utils/shared_static_values.dart';

class HouseholdService {
  HouseholdService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<bool> joinHouseholdWithCode(
      String codeRequested, String userId) async {
    return ServicesManager.runWithResult<bool>(() async {
      final currentMember = await MemberService().getMember(userId);

      if (currentMember == null) {
        return false; // join failed
      }

      final querySnapshot = await _firestore
          .collection(SharedStaticValues.organisationCollectionName)
          .where('code', isEqualTo: codeRequested)
          .get();

      if (querySnapshot.docs.isEmpty) {
        return false; // join failed
      }

      if (querySnapshot.size > 1) {
        throw FirebaseException(
            plugin: 'HouseHold Similar Code Error',
            code: 'more-than-1-hoousehold-with-same-code',
            message: '${querySnapshot.size} households has the same codes');
      }
      final doc = querySnapshot.docs.first;

      await _firestore
          .collection(SharedStaticValues.membersCollectionName)
          .doc(userId)
          .update({'householdId': doc.id});

      return true; //join succesfully
    }, defaultValue: false);
  }

  Future<Household?> getHouseldById(String householdId) {
    return ServicesManager.runWithResult<Household?>(() async {
      final householdDoc = await _firestore
          .collection(SharedStaticValues.organisationCollectionName)
          .doc(householdId)
          .get();

      if (householdDoc.data() == null) {
        return null;
      }
      return Household.fromJson(householdDoc.data()!);
    }, defaultValue: null);
  }
}
