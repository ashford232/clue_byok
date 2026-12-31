import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:clue_byok/app/workflow/logics/clue_model.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ClueService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  new({required this._auth, required this._firestore});

  Future<void> createClue(ClueModel clue) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return;
    }

    final ref = _firestore
        .collection('users')
        .doc(uid)
        .collection('clues')
        .doc(clue.id);
    final doc = await ref.get();
    if (!doc.exists) {
      await ref.set(clue.copyWith(createdAt: Timestamp.now().toDate()).toMap());
    }
  }

  Future<void> deleteClue(String id) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return;
    }

    final ref = _firestore
        .collection('users')
        .doc(uid)
        .collection('clues')
        .doc(id);
    final doc = await ref.get();
    if (doc.exists) {
      await ref.delete();
    }
  }

  Future<ClueModel?> getClue(String id) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return null;
    }

    final res = await _firestore
        .collection("users")
        .doc(uid)
        .collection('clues')
        .doc(id)
        .get();
    if (res.exists) {
      return ClueModel.fromMap(res.data()!);
    }
    return null;
  }

  Future<List<ClueModel>> getAllClues() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return [];
    }

    final res = await _firestore
        .collection('users')
        .doc(uid)
        .collection('clues').orderBy("createdAt", descending: true)
        .get();
    return res.docs
        .where((d) => d.exists)
        .map((c) => ClueModel.fromMap(c.data()))
        .toList();
  }
}
