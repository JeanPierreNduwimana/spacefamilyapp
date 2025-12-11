import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:espace_famille/models/context_models.dart';
import 'package:espace_famille/models/posts_models.dart';
import 'package:espace_famille/services/request_handler.dart';
import 'package:espace_famille/services/shared_service.dart';
import 'package:espace_famille/utils/firebase_collections.dart';
import 'package:flutter/material.dart';

enum PostImageUpdateAction {
  keep,
  remove,
  replace,
}

class PostImageUpdate {
  final PostImageUpdateAction action;
  final String newUrl;

  const PostImageUpdate._(this.action, this.newUrl);

  const PostImageUpdate.keep() : this._(PostImageUpdateAction.keep, '');

  const PostImageUpdate.remove() : this._(PostImageUpdateAction.remove, '');

  const PostImageUpdate.replace(String newUrl)
      : this._(PostImageUpdateAction.replace, newUrl);
}

class PostsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late final FirebaseCollections _col = FirebaseCollections(firestore: _firestore);

  Future<List<Post>> getPosts(String householdId) async {
    final fetchedPosts = await _col.getPosts(householdId: householdId).get();
    return fetchedPosts.docs.map((doc) {
      final data = doc.data();
      return Post.fromJson({...data, 'id': doc.id});
    }).toList();
  }

  Stream<List<Post>> streamPosts(String householdId) {
    return _col.getPosts(householdId: householdId).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Post.fromJson({...data, 'id': doc.id});
      }).toList()..sort((a, b) => b.date.compareTo(a.date));
    });
  }

  Stream<Post> streamSinglePost(String householdId, String postId) {
    final docRef = _col.getPosts(householdId: householdId).doc(postId);
    return docRef.snapshots().map((docSnap) {
      final data = docSnap.data()!;
      return Post.fromJson({...data, 'id': docSnap.id});
    });
  }

  Future<void> createPost({required String content, required ScreenContext screenContext, String? imageUrl}) async {
    await RequestHandler.run(() async {
      final postsRef = _col.getPosts(householdId: screenContext.household.id);
      final postNewID = postsRef.doc().id;
      final postToCreate = Post(
        id: postNewID,
        ownerId: screenContext.member.id,
        ownerName: screenContext.member.username,
        ownerImgUrl: screenContext.member.profileImgUrl,
        content: content,
        date: DateTime.now(),
        postImgUrl: imageUrl ?? '',
      );
      await postsRef.doc(postNewID).set(postToCreate.toJson());
    });
  }

  Future<void> updatePost({
    required String householdId,
    required Post post,
    required String newContent,
    required PostImageUpdate imageUpdate,
  }) async {
    final bool postHasImageAlready = post.postImgUrl.isNotEmpty;

    switch (imageUpdate.action) {
      case PostImageUpdateAction.keep:
        break;
      case PostImageUpdateAction.remove:
        if (postHasImageAlready) {
          await SharedService().deleteImage(post.postImgUrl);
          post.postImgUrl = '';
        }
        break;
      case PostImageUpdateAction.replace:
        if (postHasImageAlready) {
          await SharedService().deleteImage(post.postImgUrl);
        }
        post.postImgUrl = imageUpdate.newUrl;
        break;
    }

    post.content = newContent;

    await RequestHandler.run(() async {
      await _col.getPosts(householdId: householdId).doc(post.id).update(post.toJson());
    });
  }

  // Gestion des likes
  Future<bool> toggleLikeManager({
    required ScreenContext screenContext,
    required String contentId,
    required String relatedPostId,
    required String postOrCommentCollectionName,
  }) async {
    final likeRef = _col
        .getPostsLikes(householdId: screenContext.household.id)
        .doc('${contentId}_${screenContext.member.id}');

    // the [contentRef] here can either contain comments or posts
    final contentRef = _firestore
        .collection(FirebaseCollections.colHouseholds)
        .doc(screenContext.household.id)
        .collection(postOrCommentCollectionName)
        .doc(contentId);

    final result = await RequestHandler.runWithResult<bool>(() async {
      return await _firestore.runTransaction<bool>((transaction) async {
        final likeSnap = await transaction.get(likeRef);
        if (likeSnap.exists) {
          transaction.delete(likeRef);
          transaction.update(contentRef, {'likesCount': FieldValue.increment(-1)});
          return false; // like removed
        } else {
          transaction.set(likeRef, {
            'contentId': contentId,
            'memberId': screenContext.member.id,
            'relatedPostId': relatedPostId,
          });
          transaction.update(contentRef, {'likesCount': FieldValue.increment(1)});
          return true; // new like added
        }
      });
    }, defaultValue: false /* no like added or removed (maybe an error) */);
    return result;
  }

  // Ajoute un commentaire
  Future<void> addComment({
    required ScreenContext screenContext,
    required String postOrCommentId,
    required String relatedPostId,
    required String content,
    required Function() onSuccess,
  }) async {
    await RequestHandler.run(() async {
      // add comment
      final commentRef = _col.getComments(householdId: screenContext.household.id);
      final commentNewID = commentRef.doc().id;
      final commentToAdd = Comment(
        id: commentNewID,
        replyingTo: postOrCommentId,
        relatedPostId: relatedPostId,
        ownerId: screenContext.member.id,
        ownerName: screenContext.member.username,
        ownerImgUrl: screenContext.member.profileImgUrl,
        content: content,
        date: DateTime.now(),
      );

      await commentRef.doc(commentNewID).set(commentToAdd.toJson());
      onSuccess();
    });
  }

  Future<void> increaseCommentCount(String postId, String householdId) async {
    await RequestHandler.run(() async {
      await _col.getPosts(householdId: householdId).doc(postId).update({'commentCount': FieldValue.increment(1)});
    });
  }

  Stream<List<Comment>> streamComments({required String householdId, required String relatedPostId}) {
    return _col
        .getComments(householdId: householdId)
        .where('relatedPostId', isEqualTo: relatedPostId)
        .orderBy('date')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return Comment.fromJson(doc.data());
          }).toList();
        });
  }

  Future<bool> isContentLikedByUser({required ScreenContext screenContext, required String contentId}) async {
    return await RequestHandler.runWithResult<bool>(() async {
      final likeref = _col
          .getPostsLikes(householdId: screenContext.household.id)
          .doc('${contentId}_${screenContext.member.id}');
      final like = await likeref.get();
      return like.exists;
    }, defaultValue: false);
  }

  Future<void> deletePost(BuildContext context, Post post, String householdId) async {
    await RequestHandler.run(() async {
      await _col.getPosts(householdId: householdId).doc(post.id).delete();

      // Also delete associated comments
      final comments = await _col.getComments(householdId: householdId).where('relatedPostId', isEqualTo: post.id).get();

      for (var commmentDoc in comments.docs) {
        await commmentDoc.reference.delete();
      }

      // Also delete associated likes
      final likes = await _col.getPostsLikes(householdId: householdId).where('relatedPostId', isEqualTo: post.id).get();

      for (var doc in likes.docs) {
        await doc.reference.delete();
      }
      if (post.postImgUrl != '') {
        await SharedService().deleteImage(post.postImgUrl);
      }
    });
  }
}
