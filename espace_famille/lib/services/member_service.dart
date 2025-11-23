import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/services/request_handler.dart';
import 'package:espace_famille/utils/firebase_collections.dart';

class MemberService {
  MemberService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<Member?> getMember(String userId) async {
    if (userId.isEmpty) return null;

    return await RequestHandler.runWithResult<Member?>(() async {
      final doc = await _firestore
          .collection(FirebaseCollections.colMembers)
          .doc(userId)
          .get();

      if (doc.exists && doc.data() != null) {
        Member member = Member.fromJson({...doc.data()!, 'id': doc.id});
        return member;
      } else {
        return null;
      }
    }, defaultValue: null);
  }
}
