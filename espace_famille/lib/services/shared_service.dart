import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/services/services_manager.dart';
import 'package:espace_famille/utils/form_controllers.dart';
import 'package:espace_famille/utils/navigation_service.dart';
import 'package:espace_famille/utils/shared_static_values.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../screens/home_page_screen.dart';

class SharedService {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  SharedService();

  /// Authentification par inscription
  Future<void> signUp(SignUpRequest signUpRequest, BuildContext context) async {
    //1: Concatenation qui crée un email d'authentification pour l'utilisateur
    String email = '${signUpRequest.username.trim()}@espacefamille.com';

    final member = await ServicesManager.runWithResult<Member?>(() async {
      // Requête d'authentification
      final userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
              email: email, password: signUpRequest.password);

      if (userCredential.user != null) {
        // Instantiation d'un membre relié à l'utilisateur
        String memberId = userCredential.user!.uid;
        return Member(DateFormat('d/M/yyyy').parse(signUpRequest.birthday), 5,
            '', memberId, '', '', signUpRequest.username);
      }
      return null;
    }, defaultValue: null);

    if (member != null) {
      final success = await ServicesManager.runWithResult<bool>(() async {
        await _db.collection('Members').doc(member.id).set(member.toJson());
        return true; // succès
      }, defaultValue: false);

      // 4. Login seulement si l’ajout DB a marché
      if (success) {
        final logInRequest =
            LogInRequest(signUpRequest.username, signUpRequest.password);
        await logIn(logInRequest);
      }
    }
  }

  /// Authentification par connection
  Future<void> logIn(LogInRequest logInRequest) async {
    // Concatenation qui crée un email d'authentification pour l'utilisateur
    String logInEmail = '${logInRequest.username.trim()}@espacefamille.com';

    final result = await ServicesManager.runWithResult(() async {
      // Requête d'authentification
      return await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: logInEmail,
        password: logInRequest.password,
      );
    }, defaultValue: null);

    if (result != null) {
      FormController().clearAllControllers();
      NavigationService.navigateTo(HomePageScreen(),
          navType: NavType.pushRemoveUntil);
    }
  }

  /// Déconnection
  Future<void> signOut() async {
    await ServicesManager.run(() async {
      await auth.signOut();
    });
  }

  Future<List<Household>> getUserhouseholds(
      {required String userId, bool includeUser = false}) async {
    return await ServicesManager.runWithResult<List<Household>>(() async {
      List<Household> houseHolds = [];

      if (includeUser) {
        final userDoc = await FirebaseFirestore.instance
            .collection('Members')
            .doc(userId)
            .get();

        if (userDoc.data() != null) {
          Member member =
              Member.fromJson({...userDoc.data()!, 'id': userDoc.id});
          houseHolds.add(
              Household(member.id, member.username, '', member.profileImgUrl));
        } else {
          return houseHolds;
        }
      }

      final querySnapshot = await FirebaseFirestore.instance
          .collection('Members')
          .doc(userId)
          .collection('Households')
          .get();

      if (querySnapshot.docs.isEmpty) {
        return houseHolds;
      }

      for (final querysnap in querySnapshot.docs) {
        final houseHoldSnap = await FirebaseFirestore.instance
            .collection(SharedStaticValues.organisationCollectionName)
            .doc(querysnap.id)
            .get();
        final householdData = houseHoldSnap.data();

        if (householdData != null) {
          houseHolds.add(
              Household.fromJson({...householdData, 'id': houseHoldSnap.id}));
        }
      }

      return houseHolds;
    }, defaultValue: []);
  }

  Future<String?> getLastSelectedHouseholdId(String userId) {
    return ServicesManager.runWithResult(() async {
      final doc = await FirebaseFirestore.instance
          .collection('Members')
          .doc(userId)
          .get();
      if (doc.exists) {
        Member.fromJson({...doc.data()!, 'id': doc.id});
      }
    }, defaultValue: null);
  }

  Future<String?> uploadImage(
    String path,
    File imageFile,
  ) async {
    // Crée un chemin unique (par exemple avec timestamp)
    final fileName = DateTime.now().millisecondsSinceEpoch.toString();
    final ref = FirebaseStorage.instance.ref().child('$path/$fileName.jpg');

    final url = await ServicesManager.runWithResult<String?>(() async {
      // Upload du fichier
      await ref.putFile(imageFile);

      // Récupérer l’URL publique
      final url = await ref.getDownloadURL();

      return url;
    }, defaultValue: null);

    return url;
  }

  Future<void> deleteImage(String url) async {
    final ref = FirebaseStorage.instance.refFromURL(url);
    await ServicesManager.run(() async {
      await ref.delete();
    });
  }
}
