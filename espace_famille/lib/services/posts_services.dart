import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:espace_famille/services/shared_service.dart';
import 'package:espace_famille/services/services_manager.dart';
import 'package:espace_famille/utils/shared_static_values.dart';
import 'package:flutter/material.dart';
import 'package:espace_famille/models/transfer_models.dart';

class PostsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<Annonce>> getPosts(String householdId) async {
    final fetchedPosts = await _firestore
        .collection(SharedStaticValues.organisationCollectionName)
        .doc(householdId)
        .collection(SharedStaticValues.postCollectionName)
        .get();
    return fetchedPosts.docs.map((doc) {
      final data = doc.data();
      return Annonce.fromJson({...data, 'id': doc.id});
    }).toList();
  }

  Stream<List<Annonce>> streamPosts(String householdId) {
    return _firestore
        .collection(SharedStaticValues.organisationCollectionName)
        .doc(householdId)
        .collection(SharedStaticValues.postCollectionName)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Annonce.fromJson({...data, 'id': doc.id});
      }).toList()
        ..sort((a, b) => b.date.compareTo(a.date));
    });
  }

  Stream<Annonce> streamSinglePost(String householdId, String postId) {
    final docRef = _firestore
        .collection(SharedStaticValues.organisationCollectionName)
        .doc(householdId)
        .collection(SharedStaticValues.postCollectionName)
        .doc(postId);

    return docRef.snapshots().map((docSnap) {
      final data = docSnap.data()!;
      return Annonce.fromJson({
        ...data,
        'id': docSnap.id,
      });
    });
  }

  // Crée une nouvelle annonce
  Future<void> createPost({
    required String content,
    required ScreenContext screenContext,
    String? imageUrl,
  }) async {
    await ServicesManager.run(() async {
      await _firestore
          .collection(SharedStaticValues.organisationCollectionName)
          .doc(screenContext.householdId)
          .collection(SharedStaticValues.postCollectionName)
          .add({
        'content': content,
        'date': Timestamp.now(),
        'likesCount': 0,
        'commentCount': 0,
        'owner': screenContext.user.uid,
        'imgUrl': imageUrl ?? '',
      });
    });
  }

  // Met à jour une annonce existante
  Future<void> updatePost({
    required String householdId,
    required Annonce post,
    required String newContent,
    required String imgUrl,
  }) async {
    bool newImageUpdate = imgUrl != '';
    bool postHasImageAlready = post.imgUrl != '';

    if (newImageUpdate) {
      if (postHasImageAlready) {
        await SharedService().deleteImage(post.imgUrl);
      }
      post.imgUrl = imgUrl;
    }

    await ServicesManager.run(() async {
      await _firestore
          .collection(SharedStaticValues.organisationCollectionName)
          .doc(householdId)
          .collection(SharedStaticValues.postCollectionName)
          .doc(post.id)
          .update({'imgUrl': post.imgUrl, 'content': newContent});
    });
  }

  // Gestion des likes
  Future<bool> toggleLikeManager({
    required ScreenContext screenContext,
    required String contentId,
    required String relatedPostId,
    required String contentCollection,
  }) async {
    final likesCollection = _firestore
        .collection(SharedStaticValues.organisationCollectionName)
        .doc(screenContext.householdId)
        .collection('LikesManager');

    final likeRef =
        likesCollection.doc('${contentId}_${screenContext.user.uid}');

    final contentRef = _firestore
        .collection(SharedStaticValues.organisationCollectionName)
        .doc(screenContext.householdId)
        .collection(contentCollection)
        .doc(contentId);

    final result = await ServicesManager.runWithResult<bool>(() async {
      return await _firestore.runTransaction<bool>((transaction) async {
        final likeSnap = await transaction.get(likeRef);
        if (likeSnap.exists) {
          transaction.delete(likeRef);
          transaction.update(contentRef, {
            'likesCount': FieldValue.increment(-1),
          });
          return false; // like removed
        } else {
          transaction.set(likeRef, {
            'contentId': contentId,
            'memberId': screenContext.user.uid,
            'relatedPostId': relatedPostId
          });
          transaction.update(contentRef, {
            'likesCount': FieldValue.increment(1),
          });
          return true; // new like added
        }
      });
    }, defaultValue: false);

    return result;
  }

  // Ajoute un commentaire
  Future<void> addComment({
    required ScreenContext screenContext,
    required String annonceOrCommentId,
    required String relatedPostId,
    required String content,
    required Function() onSuccess,
  }) async {
    final batch = _firestore.batch();

    await ServicesManager.run(() async {
      // Ajouter le commentaire
      final commentRef = _firestore
          .collection(SharedStaticValues.organisationCollectionName)
          .doc(screenContext.householdId)
          .collection('Comments')
          .doc();
      batch.set(commentRef, {
        'content': content,
        'owner': screenContext.user.uid,
        'date': Timestamp.now(),
        'likesCount': 0,
        'replyingTo': annonceOrCommentId,
        'relatedPostId': relatedPostId
      });
      await batch.commit();
      onSuccess();
    });
  }

  Future<void> increaseCommentCount(String postId, String householdId) async {
    await ServicesManager.run(() async {
      await _firestore
          .collection(SharedStaticValues.organisationCollectionName)
          .doc(householdId)
          .collection('Announces')
          .doc(postId)
          .update({'commentCount': FieldValue.increment(1)});
    });
  }

  Stream<List<Comment>> streamComments(
    String householdId,
    String annonceOrCommentId,
  ) {
    return _firestore
        .collection(SharedStaticValues.organisationCollectionName)
        .doc(householdId)
        .collection('Comments')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Comment.fromJson({...data, 'id': doc.id});
      }).toList();
    });
  }

  Future<bool> isContentLikedByUser(
      {required ScreenContext screenContext, required String contentId}) async {
    return await ServicesManager.runWithResult<bool>(() async {
      final likeref = _firestore
          .collection(SharedStaticValues.organisationCollectionName)
          .doc(screenContext.householdId)
          .collection('LikesManager')
          .doc('${contentId}_${screenContext.user.uid}');
      final like = await likeref.get();
      return like.exists;
    }, defaultValue: false);
  }

  Future<void> deletePost(
      BuildContext context, Annonce post, String householdId) async {
    await ServicesManager.run(() async {
      await _firestore
          .collection(SharedStaticValues.organisationCollectionName)
          .doc(householdId)
          .collection('Announces')
          .doc(post.id)
          .delete();

      // Also delete associated comments
      final comments = await _firestore
          .collection(SharedStaticValues.organisationCollectionName)
          .doc(householdId)
          .collection('Comments')
          .where('relatedPostId', isEqualTo: post.id)
          .get();

      for (var commmentDoc in comments.docs) {
        await commmentDoc.reference.delete();
      }

      // Also delete associated likes
      final likes = await _firestore
          .collection(SharedStaticValues.organisationCollectionName)
          .doc(householdId)
          .collection('LikesManager')
          .where('relatedPostId', isEqualTo: post.id)
          .get();

      for (var doc in likes.docs) {
        await doc.reference.delete();
      }
      if (post.imgUrl != '') {
        await SharedService().deleteImage(post.imgUrl);
      }
    });
  }
}
