import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:clue_byok/auth/logic/google_auth.dart';
import 'package:clue_byok/auth/models/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/rendering.dart';

class AuthService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleAuth _googleAuth;

  new({
    required this._auth,
    required this._firestore,
    required this._googleAuth,
  });

  //
  DocumentReference<Map<String, dynamic>> getUserDoc(String uid) {
    return _firestore.collection('users').doc(uid);
  }

  Stream<UserModel?> watchUserDoc(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return UserModel.fromMap(doc.data()!);
    });
  }

  Stream<UserModel?> watchAuthUser() {
    return _auth.authStateChanges().asyncExpand((user) {
      if (user == null) return Stream.value(null);
      return watchUserDoc(user.uid);
    });
  }

  Future<UserModel?> getUser(String? uid) async {
    final userId = uid ?? _auth.currentUser?.uid;

    if (userId == null) return null;

    try {
      final userDoc = await getUserDoc(userId).get();

      if (!userDoc.exists) return null;

      return UserModel.fromMap(userDoc.data()!);
    } catch (err) {
      debugPrint('getUser: $err');
      rethrow;
    }
  }

  Future<void> continueWithGoogle() async {
    final oAuthCredential = await _googleAuth.signInWithGoogle();
    final userCredential = await _auth.signInWithCredential(oAuthCredential);
    final user = userCredential.user;
    if (user == null) {
      return;
    }

    if (!await userExist(user.uid)) {
      final now = Timestamp.now().toDate();
      await createUser(
        UserModel(
          id: user.uid,
          name: user.displayName ?? "",
          email: user.email ?? "",
          avatar: '',
          phone: user.phoneNumber,
          tokens: 0,
          age: null,
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
  }

  Future<void> createUser(UserModel user) async {
    if (await userExist(user.id)) {
      return;
    }
    final now = Timestamp.now().toDate();
    getUserDoc(user.id)
        .set(user.copyWith(createdAt: now, updatedAt: now).toMap());
  }

  Future<void> updateUser(UserModel user) async {
    if (await userExist(user.id) == false) {
      return;
    }
    final now = Timestamp.now().toDate();
    getUserDoc(user.id).update(user.copyWith(updatedAt: now).toMap());
  }

  Future<void> updateUserField({
    required String key,
    required dynamic value,
  }) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) {
      return;
    }
    if (!await userExist(userId)) return;

    await getUserDoc(userId).update({
      key: value,
      'updatedAt': Timestamp.now().toDate().millisecondsSinceEpoch,
    });
  }

  Future<bool> userExist(String uid) async {
    final doc = await getUserDoc(uid).get();
    return doc.exists;
  }

  Future<void> logout() async {
    return _auth.signOut();
  }

  Future<void> deleteAccountSafely({AuthCredential? credential}) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final uid = user.uid;
    final userDoc = _firestore.collection('users').doc(uid);

    Future<void> deleteDocThenAuth() async {
      await userDoc.delete();
      try {
        await user.delete();
      } catch (_) {
        // Best-effort recovery: mark doc so backend/support knows cleanup failed
        await userDoc.set({
          'deletionFailed': true,
          'deletionRequestedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        rethrow;
      }
    }

    try {
      await deleteDocThenAuth();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login' && credential != null) {
        await user.reauthenticateWithCredential(credential);
        await deleteDocThenAuth();
      } else {
        rethrow;
      }
    }
  }
}
